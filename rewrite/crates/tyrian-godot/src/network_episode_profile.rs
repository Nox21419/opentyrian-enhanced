//! Detached conflict-checked episode profile transaction. No live ending caller.
use std::{
    fs::{self, OpenOptions},
    io::{Read, Write},
    path::{Path, PathBuf},
    sync::atomic::{AtomicU64, Ordering},
};

use godot::prelude::*;
use sha2::{Digest, Sha256};
use tyrian_formats::achievements::AchievementBlock;
use tyrian_sim::episode_completion::{
    prepare_episode_completion, prepare_episode_completion_with_cache, EpisodeCompletion, EpisodeRunContext,
};

use crate::ach_api::{
    network_cache_generation, network_cache_origin_matches, network_cache_snapshot, network_install_cache,
    network_profile_cache,
};

const MAX_BYTES: u64 = 8 * 1024 * 1024;
static TEMP_SEQUENCE: AtomicU64 = AtomicU64::new(0);

fn read_profile(path: &Path) -> Result<Option<Vec<u8>>, &'static str> {
    let file = match fs::File::open(path) {
        Ok(file) => file,
        Err(error) if error.kind() == std::io::ErrorKind::NotFound => return Ok(None),
        Err(_) => return Err("profile_read_failed"),
    };
    if !file.metadata().is_ok_and(|metadata| metadata.is_file()) {
        return Err("invalid_profile_file");
    }
    let mut bytes = Vec::new();
    file.take(MAX_BYTES + 1).read_to_end(&mut bytes).map_err(|_| "profile_read_failed")?;
    if bytes.len() as u64 > MAX_BYTES {
        return Err("profile_too_large");
    }
    Ok(Some(bytes))
}

fn digest(bytes: Option<&[u8]>) -> String {
    bytes.map_or_else(|| "missing".into(), |bytes| format!("{:x}", Sha256::digest(bytes)))
}

struct Transaction {
    path: PathBuf,
    before: Option<Vec<u8>>,
    cache: Option<Vec<u8>>,
    generation: u64,
    reconciled: bool,
    proposal: EpisodeCompletion,
    committed: bool,
}

impl Transaction {
    fn prepare(path: PathBuf, context: EpisodeRunContext) -> Result<Self, &'static str> {
        Self::prepare_using(path, context, false)
    }

    fn prepare_using(path: PathBuf, context: EpisodeRunContext, reconciled: bool) -> Result<Self, &'static str> {
        if !path.is_absolute() || path.file_name().is_none() {
            return Err("invalid_profile_path");
        }
        let before = read_profile(&path)?;
        let mut proposal = prepare_episode_completion(before.as_deref(), context)?;
        let cache = network_cache_snapshot();
        if reconciled && cache.is_some() {
            if !network_cache_origin_matches(&path, before.as_deref()) {
                return Err("changed_profile_cache_origin");
            }
            let block = AchievementBlock::parse(cache.as_ref().unwrap()).map_err(|_| "invalid_profile_cache")?;
            proposal = prepare_episode_completion_with_cache(before.as_deref(), context, &block)?;
        } else if cache.as_ref().is_some_and(|cache| *cache != network_profile_cache(before.as_deref())) {
            return Err("unsaved_profile_cache");
        }
        Ok(Self { path, before, cache, generation: network_cache_generation(), reconciled, proposal, committed: false })
    }

    fn cache_unchanged(&self) -> bool {
        network_cache_generation() == self.generation
            && network_cache_snapshot() == self.cache
            && (!self.reconciled
                || self.cache.is_none()
                || network_cache_origin_matches(&self.path, self.before.as_deref()))
    }

    fn commit(&mut self) -> Result<(), &'static str> {
        if self.committed {
            if read_profile(&self.path)?.as_deref() != Some(self.proposal.profile.as_slice()) {
                return Err("changed_committed_profile");
            }
            // Do not overwrite any legitimate cache changes made after success.
            return Ok(());
        }
        if !self.cache_unchanged() {
            return Err("changed_profile_cache");
        }
        if read_profile(&self.path)? != self.before {
            return Err("changed_profile_source");
        }
        let mut temporary = self.path.as_os_str().to_os_string();
        temporary.push(format!(
            ".network-{}-{}.tmp",
            std::process::id(),
            TEMP_SEQUENCE.fetch_add(1, Ordering::Relaxed)
        ));
        let temporary = PathBuf::from(temporary);
        let mut file =
            OpenOptions::new().write(true).create_new(true).open(&temporary).map_err(|_| "profile_temporary_failed")?;
        let written = file.write_all(&self.proposal.profile).and_then(|()| file.sync_all());
        drop(file);
        let result = (|| {
            written.map_err(|_| "profile_write_failed")?;
            if read_profile(&self.path)? != self.before || !self.cache_unchanged() {
                return Err("changed_profile_source");
            }
            fs::rename(&temporary, &self.path).map_err(|_| "profile_replace_failed")
        })();
        if result.is_err() {
            let _ = fs::remove_file(&temporary);
            return result;
        }
        network_install_cache(&self.proposal.profile, &self.path);
        self.committed = true;
        Ok(())
    }
}

#[derive(GodotClass)]
#[class(base = RefCounted, init)]
pub struct TyrianNetworkEpisodeProfile {
    transaction: Option<Transaction>,
    error: String,
}

#[godot_api]
impl TyrianNetworkEpisodeProfile {
    #[func]
    fn get_error(&self) -> GString {
        self.error.as_str().into()
    }

    /// Detached explicit-context tool. Live callers must use verified run context.
    #[func]
    fn prepare(&mut self, path: GString, context: VarDictionary) -> bool {
        self.prepare_using(path, context, false)
    }

    #[func]
    fn prepare_reconciled(&mut self, path: GString, context: VarDictionary) -> bool {
        self.prepare_using(path, context, true)
    }

    fn prepare_using(&mut self, path: GString, context: VarDictionary, reconciled: bool) -> bool {
        if self.transaction.is_some() || !self.error.is_empty() {
            return false;
        }
        let integer = |key: &str, maximum: i64| {
            context
                .get(key)
                .filter(|value| value.get_type() == VariantType::INT)
                .and_then(|value| value.try_to::<i64>().ok())
                .filter(|value| (0..=maximum).contains(value))
        };
        let parsed = (|| {
            Some(EpisodeRunContext {
                finished_episode: integer("finished_episode", 5)? as u8,
                mutators: integer("mutators", 255)? as u8,
                started_episode: integer("started_episode", 5)? as u32,
                deaths: integer("deaths", i64::from(u32::MAX))? as u32,
                had_mutator: context
                    .get("had_mutator")
                    .filter(|value| value.get_type() == VariantType::BOOL)?
                    .try_to::<bool>()
                    .ok()?,
            })
        })();
        let result = parsed.ok_or("invalid_episode_context").and_then(|parsed| {
            if reconciled {
                Transaction::prepare_using(path.to_string().into(), parsed, true)
            } else {
                Transaction::prepare(path.to_string().into(), parsed)
            }
        });
        match result {
            Ok(transaction) => {
                self.transaction = Some(transaction);
                true
            }
            Err(error) => {
                self.error = error.into();
                false
            }
        }
    }

    #[func]
    fn commit(&mut self) -> bool {
        if !self.error.is_empty() {
            return false;
        }
        let result = self.transaction.as_mut().ok_or("episode_profile_not_prepared").and_then(Transaction::commit);
        match result {
            Ok(()) => true,
            Err(error) => {
                self.error = error.into();
                false
            }
        }
    }

    #[func]
    fn receipt(&self) -> VarDictionary {
        let Some(transaction) = self.transaction.as_ref().filter(|transaction| transaction.committed) else {
            return VarDictionary::new();
        };
        if !self.error.is_empty() {
            return VarDictionary::new();
        }
        if read_profile(&transaction.path).ok().flatten().as_deref() != Some(transaction.proposal.profile.as_slice()) {
            return VarDictionary::new();
        }
        let unlocked: PackedInt32Array = transaction.proposal.unlocked.iter().map(|id| *id as i32).collect();
        vdict! {
            "source" => digest(transaction.before.as_deref()).as_str(),
            "profile" => digest(Some(&transaction.proposal.profile)).as_str(),
            "unlocked" => &unlocked,
            "level_name" => transaction.proposal.level_name,
            "last_level_name" => transaction.proposal.last_level_name
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use tyrian_formats::save::{GameSave, OtDat};

    struct Fixture(PathBuf);
    impl Fixture {
        fn new() -> Self {
            let path = std::env::temp_dir().join(format!(
                "tyrian-episode-profile-{}-{}",
                std::process::id(),
                TEMP_SEQUENCE.fetch_add(1, Ordering::Relaxed)
            ));
            fs::create_dir(&path).unwrap();
            Self(path)
        }
        fn path(&self) -> PathBuf {
            self.0.join("profile.dat")
        }
    }
    impl Drop for Fixture {
        fn drop(&mut self) {
            fs::remove_dir_all(&self.0).unwrap();
        }
    }
    fn context() -> EpisodeRunContext {
        EpisodeRunContext { finished_episode: 1, mutators: 0, started_episode: 1, deaths: 0, had_mutator: false }
    }

    #[test]
    fn replacing_existing_profile_preserves_signed_sections_and_game_prefix() {
        let fixture = Fixture::new();
        let mut dat = OtDat::new();
        dat.set_section(b"XTRA", vec![9, 8, 7, 6], true);
        let mut game = GameSave::new_empty(&[0; 100]);
        game.extra[7] = 0xa5;
        let prefix = game.write();
        dat.set_section(b"GAME", prefix.clone(), true);
        let source = dat.write();
        fs::write(fixture.path(), &source).unwrap();
        let mut transaction = Transaction::prepare(fixture.path(), context()).unwrap();
        assert_eq!(fs::read(fixture.path()).unwrap(), source);
        transaction.commit().unwrap();
        let actual = fs::read(fixture.path()).unwrap();
        assert_eq!(actual, transaction.proposal.profile);
        let parsed = OtDat::parse(&actual).unwrap();
        assert_eq!(parsed.section(b"XTRA"), Some([9, 8, 7, 6].as_slice()));
        assert!(parsed.section(b"GAME").unwrap().starts_with(&prefix));
        transaction.commit().unwrap();
        assert_eq!(fs::read(fixture.path()).unwrap(), actual);
        assert_eq!(fs::read_dir(&fixture.0).unwrap().count(), 1);
    }

    #[test]
    fn two_prepared_writers_cannot_overwrite_each_other() {
        let fixture = Fixture::new();
        let mut first = Transaction::prepare(fixture.path(), context()).unwrap();
        let mut second = Transaction::prepare(fixture.path(), context()).unwrap();
        first.commit().unwrap();
        let output = fs::read(fixture.path()).unwrap();
        assert_eq!(second.commit(), Err("changed_profile_source"));
        assert_eq!(fs::read(fixture.path()).unwrap(), output);
        assert!(!second.committed);
        assert_eq!(fs::read_dir(&fixture.0).unwrap().count(), 1);
    }

    #[test]
    #[cfg(windows)]
    fn denied_replacement_keeps_source_and_removes_only_owned_temporary() {
        use std::os::windows::fs::OpenOptionsExt;
        let fixture = Fixture::new();
        let source = prepare_episode_completion(None, context()).unwrap().profile;
        fs::write(fixture.path(), &source).unwrap();
        let mut transaction = Transaction::prepare(fixture.path(), context()).unwrap();
        // Readers may open the source, but Windows must deny replacing it.
        let held = OpenOptions::new().read(true).share_mode(1).open(fixture.path()).unwrap();
        let result = transaction.commit();
        drop(held);
        assert_eq!(result, Err("profile_replace_failed"));
        assert_eq!(fs::read(fixture.path()).unwrap(), source);
        assert_eq!(fs::read_dir(&fixture.0).unwrap().count(), 1);
        assert!(!transaction.committed);
        assert!(network_cache_snapshot().is_none());
    }

    #[test]
    fn deleted_source_and_oversize_or_directory_input_are_not_missing_profiles() {
        let fixture = Fixture::new();
        fs::write(fixture.path(), prepare_episode_completion(None, context()).unwrap().profile).unwrap();
        let mut transaction = Transaction::prepare(fixture.path(), context()).unwrap();
        fs::remove_file(fixture.path()).unwrap();
        assert_eq!(transaction.commit(), Err("changed_profile_source"));
        assert!(!fixture.path().exists());
        let file = fs::File::create(fixture.path()).unwrap();
        file.set_len(MAX_BYTES + 1).unwrap();
        drop(file);
        assert_eq!(read_profile(&fixture.path()), Err("profile_too_large"));
        assert!(read_profile(&fixture.0).is_err());
    }
}
