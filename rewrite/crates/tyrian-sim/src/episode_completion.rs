//! Pure episode profile proposal, separate from simulation and persistence.
//!
//! Callers must supply observed run context. A final level result or a cached
//! local-play tracker is not evidence of an entire network episode's history.

use crate::achievements::{AchievementBlock, AchievementTracker};
use tyrian_formats::save::{GameSave, OtDat};

const MAX_PROFILE_BYTES: usize = 8 * 1024 * 1024;

// achievements::AchievementBlock's legacy counter prefix and tagged OTY2/OTY3
// layouts. Its general reader tolerates truncation; profile proposals must not
// silently replace those bytes with default counters.
fn valid_counter_tail(tail: &[u8]) -> bool {
    if tail.is_empty() {
        return true;
    }
    let mut position = 2 * 4 + 4 * 8;
    if tail.len() < position {
        return false;
    }
    for (magic, minimum) in [(b"OTY2", 32), (b"OTY3", 60)] {
        if tail.get(position..position + 4) != Some(magic.as_slice()) {
            continue;
        }
        let Some(header) = tail.get(position..position + 6) else {
            return false;
        };
        let length = u16::from_le_bytes([header[4], header[5]]) as usize;
        if length < minimum || tail.get(position..position + 6 + length).is_none() {
            return false;
        }
        position += 6 + length;
    }
    true
}

/// Explicit observer state needed by the maintained episode achievement rules.
#[derive(Clone, Copy, Debug)]
pub struct EpisodeRunContext {
    pub finished_episode: u8,
    pub mutators: u8,
    pub started_episode: u32,
    pub deaths: u32,
    pub had_mutator: bool,
}

/// Proposed effects only. The caller owns verification, writing and receipts.
#[derive(Debug)]
pub struct EpisodeCompletion {
    pub profile: Vec<u8>,
    pub unlocked: Vec<usize>,
    pub level_name: &'static str,
    pub last_level_name: &'static str,
}

/// Reuse the original rule order while preserving unrelated profile bytes.
/// No globals, filesystem, simulation state or random generators are accessed.
pub fn prepare_episode_completion(
    existing: Option<&[u8]>,
    context: EpisodeRunContext,
) -> Result<EpisodeCompletion, &'static str> {
    prepare_completion(existing, context, None)
}

/// The caller must verify that this cache originates from the supplied profile.
pub fn prepare_episode_completion_with_cache(
    existing: Option<&[u8]>,
    context: EpisodeRunContext,
    cache: &AchievementBlock,
) -> Result<EpisodeCompletion, &'static str> {
    prepare_completion(existing, context, Some(cache))
}

fn prepare_completion(
    existing: Option<&[u8]>,
    context: EpisodeRunContext,
    cache: Option<&AchievementBlock>,
) -> Result<EpisodeCompletion, &'static str> {
    if !(1..=5).contains(&context.finished_episode) || !(1..=5).contains(&context.started_episode) {
        return Err("invalid_episode_context");
    }
    if existing.is_some_and(|bytes| bytes.len() > MAX_PROFILE_BYTES) {
        return Err("profile_too_large");
    }
    let mut dat = match existing {
        Some(bytes) => OtDat::parse(bytes).map_err(|_| "invalid_profile")?,
        None => OtDat::new(),
    };
    for (index, section) in dat.sections.iter().enumerate() {
        if !section.is_valid() || dat.sections[..index].iter().any(|other| other.tag == section.tag) {
            return Err("invalid_profile_sections");
        }
    }
    // The general writer canonicalizes unused checksum words. Refuse such
    // inputs rather than changing a field outside the owned GAME effects.
    if existing.is_some_and(|bytes| dat.write() != bytes) {
        return Err("noncanonical_profile");
    }
    let flags = dat.sections.iter().find(|section| section.tag == *b"GAME").map(|section| section.flags);
    if flags.is_none() && dat.sections.len() >= 16 {
        return Err("profile_section_limit");
    }
    let mut payload = dat.section(b"GAME").map_or_else(|| GameSave::new_empty(&[0; 100]).write(), <[u8]>::to_vec);
    let save = GameSave::parse(&payload).map_err(|_| "invalid_game_section")?;
    let mut block = if save.tail.is_empty() {
        AchievementBlock::default()
    } else {
        AchievementBlock::parse(&save.tail).map_err(|_| "invalid_achievement_block")?
    };
    if block.version != 1 {
        return Err("unsupported_achievement_version");
    }
    if !valid_counter_tail(&block.trailing) {
        return Err("invalid_achievement_counters");
    }
    if let Some(cache) = cache {
        if cache.version != 1 || !valid_counter_tail(&cache.trailing) {
            return Err("invalid_profile_cache");
        }
        if block.unlocked.iter().zip(cache.unlocked).any(|(source, cached)| *source && !cached) {
            return Err("cache_lost_unlocks");
        }
        block.unlocked = cache.unlocked;
        block.set_counters(&cache.counters());
    }
    let mut tracker = AchievementTracker::new(block.unlocked, false);
    tracker.set_lifetime(&block.counters());
    tracker.episode_start_episode = context.started_episode;
    tracker.episode_death_count = context.deaths;
    tracker.run_had_mutator = context.had_mutator;
    let unlocked = tracker.episode_complete(context.finished_episode, context.mutators);
    block.unlocked = tracker.unlocked;
    block.set_counters(&tracker.lifetime());
    // Keep the encrypted save slots and embedded score tables byte-for-byte.
    payload.truncate(payload.len() - save.tail.len());
    payload.extend_from_slice(&block.write());
    dat.set_section(b"GAME", payload, flags.is_none_or(|value| value & 1 != 0));
    if let Some(flags) = flags {
        dat.sections.iter_mut().find(|section| section.tag == *b"GAME").unwrap().flags = flags;
    }
    let profile = dat.write();
    if profile.len() > MAX_PROFILE_BYTES {
        return Err("profile_too_large");
    }
    Ok(EpisodeCompletion { profile, unlocked, level_name: "Completed", last_level_name: "Completed" })
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::achievements::{achievement_index, LifetimeCounters};
    use crate::modes::MUT_ONE_LIFE;

    fn context() -> EpisodeRunContext {
        EpisodeRunContext { finished_episode: 1, mutators: 0, started_episode: 1, deaths: 0, had_mutator: false }
    }

    fn profile(block: &AchievementBlock) -> Vec<u8> {
        let mut save = GameSave::new_empty(&[0; 100]);
        save.extra[7] = 0xa5;
        save.tail = block.write();
        let mut dat = OtDat::new();
        dat.set_section(b"EXTR", vec![11, 22, 33, 44], false);
        dat.sections[0].flags = 0x80;
        dat.set_section(b"GAME", save.write(), true);
        dat.sections[1].flags |= 0x20;
        dat.write()
    }

    fn block(bytes: &[u8]) -> AchievementBlock {
        let dat = OtDat::parse(bytes).unwrap();
        let save = GameSave::parse(dat.section(b"GAME").unwrap()).unwrap();
        AchievementBlock::parse(&save.tail).unwrap()
    }

    #[test]
    fn fresh_profile_uses_explicit_context_and_original_completed_names() {
        let out = prepare_episode_completion(None, context()).unwrap();
        assert_eq!(out.level_name, "Completed");
        assert_eq!(out.last_level_name, "Completed");
        assert_eq!(
            out.unlocked,
            vec![achievement_index("EPISODE_CLEAR").unwrap(), achievement_index("FLAWLESS_EPISODE").unwrap()]
        );
        let counters = block(&out.profile).counters();
        assert_eq!(counters.episodes_completed_mask, 1);
        assert_eq!(counters.episode_start_episode, 0);
        assert_eq!(counters.episode_death_count, 0);
    }

    #[test]
    fn reconciled_cache_preserves_local_progress_and_unknown_source_bytes() {
        let mut source = AchievementBlock::default();
        source.set_counters(&LifetimeCounters::default());
        source.trailing.extend_from_slice(b"unknown future extension");
        let bytes = profile(&source);
        let mut cache = AchievementBlock::default();
        let arcade = achievement_index("ARCADE_ENTRY").unwrap();
        cache.unlocked[arcade] = true;
        cache.set_counters(&LifetimeCounters { screenshots_taken: 42, episode_start_episode: 1, ..Default::default() });
        let mut observed = context();
        observed.deaths = 1; // The cached deathless run must not authorize Flawless.
        let out = prepare_episode_completion_with_cache(Some(&bytes), observed, &cache).unwrap();
        let result = block(&out.profile);
        assert!(result.unlocked[arcade]);
        assert!(!out.unlocked.contains(&arcade));
        assert!(!result.unlocked[achievement_index("FLAWLESS_EPISODE").unwrap()]);
        assert_eq!(result.counters().screenshots_taken, 42);
        assert!(result.trailing.ends_with(b"unknown future extension"));
        let before = OtDat::parse(&bytes).unwrap();
        let after = OtDat::parse(&out.profile).unwrap();
        assert_eq!(before.section(b"XTRA"), after.section(b"XTRA"));
        let before_game = before.section(b"GAME").unwrap();
        let prefix = before_game.len() - GameSave::parse(before_game).unwrap().tail.len();
        assert_eq!(&before_game[..prefix], &after.section(b"GAME").unwrap()[..prefix]);
        let again = prepare_episode_completion_with_cache(Some(&out.profile), observed, &result).unwrap();
        assert!(again.unlocked.is_empty());
        assert_eq!(again.profile, out.profile);
    }

    #[test]
    fn reconciled_cache_cannot_remove_unlocks_or_use_unsupported_blocks() {
        let mut source = AchievementBlock::default();
        source.unlocked[0] = true;
        let bytes = profile(&source);
        let mut cache = AchievementBlock::default();
        assert_eq!(
            prepare_episode_completion_with_cache(Some(&bytes), context(), &cache).unwrap_err(),
            "cache_lost_unlocks"
        );
        cache.version = 2;
        assert_eq!(
            prepare_episode_completion_with_cache(Some(&bytes), context(), &cache).unwrap_err(),
            "invalid_profile_cache"
        );
    }

    #[test]
    fn context_is_required_and_does_not_borrow_stale_file_run_fields() {
        let mut b = AchievementBlock::default();
        b.set_counters(&LifetimeCounters { episode_start_episode: 1, episode_death_count: 0, ..Default::default() });
        let bytes = profile(&b);
        let mut c = context();
        c.deaths = 1;
        let out = prepare_episode_completion(Some(&bytes), c).unwrap();
        assert!(!out.unlocked.contains(&achievement_index("FLAWLESS_EPISODE").unwrap()));
        c.started_episode = 2;
        c.deaths = 0;
        assert!(!prepare_episode_completion(Some(&bytes), c)
            .unwrap()
            .unlocked
            .contains(&achievement_index("FLAWLESS_EPISODE").unwrap()));
        for invalid in [0, 6, u32::MAX] {
            c.started_episode = invalid;
            assert_eq!(prepare_episode_completion(Some(&bytes), c).unwrap_err(), "invalid_episode_context");
        }
        c = context();
        c.finished_episode = 0;
        assert!(prepare_episode_completion(Some(&bytes), c).is_err());
        c.finished_episode = 6;
        assert!(prepare_episode_completion(Some(&bytes), c).is_err());
    }

    #[test]
    fn all_episode_mutator_and_death_combinations_match_the_maintained_rule() {
        let mut b = AchievementBlock::default();
        b.set_counters(&LifetimeCounters {
            episodes_completed_mask: 0xe,
            chaos_episodes_mask: 0xe,
            ..Default::default()
        });
        let bytes = profile(&b);
        for finished_episode in 1..=5 {
            for started_episode in 1..=5 {
                for deaths in [0, 1, u32::MAX] {
                    for mutators in [0, MUT_ONE_LIFE, 0xff] {
                        for had_mutator in [false, true] {
                            let c =
                                EpisodeRunContext { finished_episode, mutators, started_episode, deaths, had_mutator };
                            let mut reference = AchievementTracker::new(b.unlocked, false);
                            reference.set_lifetime(&b.counters());
                            reference.episode_start_episode = started_episode;
                            reference.episode_death_count = deaths;
                            reference.run_had_mutator = had_mutator;
                            let expected = reference.episode_complete(finished_episode, mutators);
                            let out = prepare_episode_completion(Some(&bytes), c).unwrap();
                            let actual = block(&out.profile);
                            assert_eq!(out.unlocked, expected);
                            assert_eq!(actual.unlocked, reference.unlocked);
                            assert_eq!(actual.counters(), reference.lifetime());
                        }
                    }
                }
            }
        }
    }

    #[test]
    fn preserves_sections_flags_game_prefix_and_unknown_achievement_tail() {
        let mut b = AchievementBlock::default();
        let counters = LifetimeCounters {
            stats: [1234567890123; 7],
            screenshots_taken: 99,
            episodes_completed_mask: 8,
            ..Default::default()
        };
        b.set_counters(&counters);
        b.trailing.extend_from_slice(b"unknown future extension");
        let bytes = profile(&b);
        let original = bytes.clone();
        let before = OtDat::parse(&bytes).unwrap();
        let game = before.section(b"GAME").unwrap();
        let prefix = &game[..game.len() - b.write().len()];
        let out = prepare_episode_completion(Some(&bytes), context()).unwrap();
        let after = OtDat::parse(&out.profile).unwrap();
        assert_eq!(bytes, original);
        assert_eq!(before.sections[0], after.sections[0]);
        assert_eq!(before.sections[1].flags, after.sections[1].flags);
        assert!(after.section(b"GAME").unwrap().starts_with(prefix));
        let proposed = block(&out.profile);
        assert!(proposed.trailing.ends_with(b"unknown future extension"));
        // Some legacy counters are stored as u32; compare the values actually
        // representable in the input profile, not the wider fixture arguments.
        assert_eq!(proposed.counters().stats, b.counters().stats);
        assert_eq!(proposed.counters().screenshots_taken, 99);
    }

    #[test]
    fn repeated_application_has_identical_bytes_and_no_second_unlocks() {
        let first = prepare_episode_completion(None, context()).unwrap();
        let second = prepare_episode_completion(Some(&first.profile), context()).unwrap();
        assert!(second.unlocked.is_empty());
        assert_eq!(second.profile, first.profile);
    }

    #[test]
    fn corrupt_ambiguous_and_unsupported_profiles_fail_without_repairing_them() {
        let bytes = profile(&AchievementBlock::default());
        let mut cases = vec![vec![], b"corrupt".to_vec()];
        let mut corrupt = bytes.clone();
        corrupt[20] ^= 1;
        cases.push(corrupt);
        let mut dat = OtDat::parse(&bytes).unwrap();
        dat.sections.push(dat.sections[1].clone());
        cases.push(dat.write());
        dat = OtDat::parse(&bytes).unwrap();
        dat.set_section(b"GAME", b"unreadable save".to_vec(), true);
        cases.push(dat.write());
        let b = AchievementBlock { version: 2, ..Default::default() };
        cases.push(profile(&b));
        for trailing in
            [vec![9, 9], [vec![0; 40], b"OTY2".to_vec()].concat(), [vec![0; 40], b"OTY3\xff\xff".to_vec()].concat()]
        {
            cases.push(profile(&AchievementBlock { trailing, ..Default::default() }));
        }
        let mut save = GameSave::new_empty(&[0; 100]);
        save.tail = b"unknown tail".to_vec();
        dat.set_section(b"GAME", save.write(), true);
        cases.push(dat.write());
        for bytes in cases {
            let before = bytes.clone();
            assert!(prepare_episode_completion(Some(&bytes), context()).is_err());
            assert_eq!(bytes, before);
        }
    }

    #[test]
    fn invalid_section_digests_and_full_containers_cannot_lose_data() {
        // write() intentionally discards invalid sections, so corrupt the raw
        // section digest then recompute only the outer container checksum.
        let mut bytes = profile(&AchievementBlock::default());
        bytes[12 + 16 + 4 + 12] ^= 1;
        let last = bytes.len() - 4;
        let digest = tyrian_formats::ot_dat::fnv1a(0x9e3779b1, &bytes[..last]);
        bytes[last..].copy_from_slice(&digest.to_le_bytes());
        assert_eq!(prepare_episode_completion(Some(&bytes), context()).unwrap_err(), "invalid_profile_sections");
        let mut bytes = profile(&AchievementBlock::default());
        bytes[24..28].copy_from_slice(&123u32.to_le_bytes());
        let last = bytes.len() - 4;
        let digest = tyrian_formats::ot_dat::fnv1a(0x9e3779b1, &bytes[..last]);
        bytes[last..].copy_from_slice(&digest.to_le_bytes());
        assert_eq!(prepare_episode_completion(Some(&bytes), context()).unwrap_err(), "noncanonical_profile");
        let mut dat = OtDat::new();
        for index in 0..16u32 {
            dat.set_section(&index.to_le_bytes(), vec![42], true);
        }
        assert_eq!(prepare_episode_completion(Some(&dat.write()), context()).unwrap_err(), "profile_section_limit");
        let oversized = vec![0; MAX_PROFILE_BYTES + 1];
        assert_eq!(prepare_episode_completion(Some(&oversized), context()).unwrap_err(), "profile_too_large");
    }
}
