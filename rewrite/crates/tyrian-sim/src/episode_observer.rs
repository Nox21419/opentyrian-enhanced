//! Read-only coverage of the run fields used by episode-completion awards.
//! No profile, unlock queue, wall clock, score arithmetic or gameplay writes.

use crate::{episode_completion::EpisodeRunContext, Sim};

#[derive(Default)]
pub struct EpisodeObserver {
    token: u64,
    episode: u8,
    mutators: u8,
    tick: u64,
    was_alive: [bool; 2],
    level_deaths: u32,
    started_episode: u32,
    deaths: u32,
    had_mutator: bool,
    levels: u32,
    finished: bool,
    successful: bool,
    error: Option<&'static str>,
}

impl EpisodeObserver {
    pub fn error(&self) -> Option<&'static str> {
        self.error
    }

    fn fail<T>(&mut self, message: &'static str) -> Result<T, &'static str> {
        self.error = Some(message);
        Err(message)
    }

    fn supported(sim: &Sim) -> bool {
        let w = sim.world();
        w.two_player_mode && w.endless_lives.is_none() && w.demo.is_none() && (1..=5).contains(&w.episode)
    }

    pub fn begin_level(&mut self, token: u64, sim: &Sim) -> Result<(), &'static str> {
        if let Some(error) = self.error {
            return Err(error);
        }
        if token == 0
            || token == self.token
            || !Self::supported(sim)
            || sim.state().tick != 0
            || sim.state().level_ended
        {
            return self.fail("invalid_episode_observer_start");
        }
        if self.token != 0
            && (!self.finished
                || !self.successful
                || self.episode != sim.world().episode
                || self.mutators != sim.world().mode.mutators)
        {
            return self.fail("incomplete_episode_observer_history");
        }
        self.token = token;
        self.episode = sim.world().episode;
        self.mutators = sim.world().mode.mutators;
        self.tick = 0;
        // Match AchievementTracker::level_start, including a ship that begins
        // dead: the original tracker starts both previous-alive flags true.
        self.was_alive = [true; 2];
        self.level_deaths = 0;
        self.finished = false;
        self.successful = false;
        Ok(())
    }

    fn matches(&self, token: u64, sim: &Sim) -> bool {
        token != 0
            && token == self.token
            && Self::supported(sim)
            && sim.world().episode == self.episode
            && sim.world().mode.mutators == self.mutators
    }

    pub fn observe_tick(&mut self, token: u64, sim: &Sim) -> Result<(), &'static str> {
        if let Some(error) = self.error {
            return Err(error);
        }
        if !self.matches(token, sim) || self.finished || self.tick.checked_add(1) != Some(sim.state().tick) {
            return self.fail("episode_observer_tick_gap");
        }
        for (previous, player) in self.was_alive.iter_mut().zip(&sim.world().players) {
            if *previous && !player.is_alive {
                let Some(deaths) = self.level_deaths.checked_add(1) else {
                    return self.fail("episode_observer_death_overflow");
                };
                self.level_deaths = deaths;
            }
            *previous = player.is_alive;
        }
        self.tick = sim.state().tick;
        Ok(())
    }

    pub fn finish_level(&mut self, token: u64, sim: &Sim) -> Result<bool, &'static str> {
        if let Some(error) = self.error {
            return Err(error);
        }
        if !self.matches(token, sim) || self.tick == 0 || self.tick != sim.state().tick || !sim.state().level_ended {
            return self.fail("episode_observer_premature_finish");
        }
        if self.finished {
            return Ok(self.successful);
        }
        let w = sim.world();
        let successful = w.players.iter().any(|p| p.is_alive) || w.bonus_level_current;
        if successful {
            let before = if self.started_episode == u32::from(w.episode) { self.deaths } else { 0 };
            let Some(deaths) = before.checked_add(self.level_deaths) else {
                return self.fail("episode_observer_death_overflow");
            };
            let Some(levels) = self.levels.checked_add(1) else {
                return self.fail("episode_observer_level_overflow");
            };
            self.started_episode = u32::from(w.episode);
            self.deaths = deaths;
            self.had_mutator |= w.mode.mutators != 0;
            self.levels = levels;
        }
        self.finished = true;
        self.successful = successful;
        Ok(successful)
    }

    pub fn completed_levels(&self) -> u32 {
        self.levels
    }

    pub fn context(&self) -> Option<EpisodeRunContext> {
        (self.error.is_none() && self.finished && self.successful && self.levels > 0).then_some(EpisodeRunContext {
            finished_episode: self.episode,
            mutators: self.mutators,
            started_episode: self.started_episode,
            deaths: self.deaths,
            had_mutator: self.had_mutator,
        })
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::{
        achievements::AchievementTracker, modes::ModeSetup, GeneratorId, Loadout, PlayerInput, ShieldId, ShipId,
        SidekickId, SpecialId, WeaponId,
    };

    fn simulation(episode: u8, mutators: u8) -> Sim {
        let data = std::path::PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../../../data");
        let loadout = Loadout {
            ship: ShipId(11),
            front_weapon: WeaponId(1),
            front_power: 1,
            rear_weapon: WeaponId(0),
            rear_power: 3,
            shield: ShieldId(4),
            generator: GeneratorId(2),
            left_sidekick: SidekickId(0),
            right_sidekick: SidekickId(0),
            special: SpecialId(1),
            cash: 0,
        };
        let mut setup = crate::setup::load_level(&data, episode, 0, 1, 3, loadout, 73).unwrap();
        setup.modes = ModeSetup {
            two_player: true,
            loadout2: Some(Loadout { ship: ShipId(1), front_power: 3, rear_weapon: WeaponId(15), ..loadout }),
            mutators,
            ..Default::default()
        };
        Sim::new(setup)
    }

    #[test]
    fn real_ticks_and_context_reads_leave_core_and_both_generators_unchanged() {
        let mut sim = simulation(1, 0);
        let mut reference = simulation(1, 0);
        let mut observer = EpisodeObserver::default();
        let start = sim.network_diagnostic_bytes();
        observer.begin_level(1, &sim).unwrap();
        assert_eq!(sim.network_diagnostic_bytes(), start);
        for _ in 0..64 {
            sim.step([PlayerInput(16), PlayerInput(16)]);
            reference.step([PlayerInput(16), PlayerInput(16)]);
            let before = sim.network_diagnostic_bytes();
            observer.observe_tick(1, &sim).unwrap();
            assert!(observer.context().is_none());
            assert_eq!(sim.network_diagnostic_bytes(), before);
            assert_eq!(sim.snapshot(), reference.snapshot());
            assert_eq!(sim.world.rng.state(), reference.world.rng.state());
            assert_eq!(sim.world.mt.state_hash(), reference.world.mt.state_hash());
        }
    }

    #[test]
    fn controlled_deaths_respawns_and_adoption_match_the_original_tracker() {
        for episode in [1, 4, 5] {
            for mutators in [0, 0x80, 0xff] {
                let mut observer = EpisodeObserver::default();
                let mut reference = AchievementTracker::new([false; 100], false);
                for token in 1..=2 {
                    let mut sim = simulation(episode, mutators);
                    observer.begin_level(token, &sim).unwrap();
                    reference.level_start(&sim);
                    let lives = if token == 1 {
                        vec![[true, true], [false, true], [true, true], [true, false], [true, true]]
                    } else {
                        vec![[true, true]]
                    };
                    for alive in lives {
                        for (player, state) in sim.world.players.iter_mut().zip(alive) {
                            player.is_alive = state;
                        }
                        sim.state.tick += 1;
                        let before = sim.network_diagnostic_bytes();
                        observer.observe_tick(token, &sim).unwrap();
                        reference.after_tick(&sim);
                        assert_eq!(sim.network_diagnostic_bytes(), before);
                    }
                    sim.state.level_ended = true;
                    let before = sim.network_diagnostic_bytes();
                    assert!(observer.finish_level(token, &sim).unwrap());
                    reference.level_complete(&sim);
                    let context = observer.context().unwrap();
                    assert_eq!(context.started_episode, reference.episode_start_episode);
                    assert_eq!(context.deaths, reference.episode_death_count);
                    assert_eq!(context.had_mutator, reference.run_had_mutator);
                    assert_eq!(context.finished_episode, episode);
                    assert_eq!(observer.completed_levels(), token as u32);
                    assert_eq!(sim.network_diagnostic_bytes(), before);
                    assert!(observer.finish_level(token, &sim).unwrap());
                    assert_eq!(observer.completed_levels(), token as u32);
                }
            }
        }
    }

    #[test]
    fn source_bonus_not_result_bonus_controls_success_and_award_context() {
        for bonus in [false, true] {
            let mut sim = simulation(1, 0);
            sim.world.bonus_level_current = bonus;
            sim.world.ending.bonus_level = true;
            let mut observer = EpisodeObserver::default();
            observer.begin_level(1, &sim).unwrap();
            for player in &mut sim.world.players {
                player.is_alive = false;
            }
            sim.state.tick = 1;
            sim.state.level_ended = true;
            observer.observe_tick(1, &sim).unwrap();
            assert_eq!(observer.finish_level(1, &sim).unwrap(), bonus);
            assert_eq!(observer.context().is_some(), bonus);
            if bonus {
                assert_eq!(observer.context().unwrap().deaths, 2);
            } else {
                assert!(observer.begin_level(2, &simulation(1, 0)).is_err());
                assert!(observer.context().is_none());
            }
        }
    }

    #[test]
    fn tick_gaps_duplicates_foreign_nodes_and_missing_prefix_poison_history() {
        for fault in 0..5 {
            let mut sim = simulation(1, 0);
            let mut observer = EpisodeObserver::default();
            if fault == 0 {
                sim.state.tick = 1;
                assert!(observer.begin_level(1, &sim).is_err());
            } else {
                observer.begin_level(1, &sim).unwrap();
                sim.state.tick = if fault == 1 { 2 } else { 1 };
                if fault == 2 {
                    observer.observe_tick(1, &sim).unwrap();
                }
                if fault == 4 {
                    sim.world.mode.mutators = 1;
                }
                assert!(observer.observe_tick(if fault == 3 { 2 } else { 1 }, &sim).is_err());
            }
            assert!(observer.error().is_some());
            assert!(observer.context().is_none());
            assert!(observer.begin_level(3, &simulation(1, 0)).is_err());
        }
    }

    #[test]
    fn unfinished_levels_episode_changes_and_unsupported_modes_cannot_supply_context() {
        let mut observer = EpisodeObserver::default();
        let sim = simulation(1, 0);
        observer.begin_level(1, &sim).unwrap();
        assert!(observer.finish_level(1, &sim).is_err());
        let mut observer = EpisodeObserver::default();
        let mut sim = simulation(1, 0);
        observer.begin_level(1, &sim).unwrap();
        sim.state.tick = 1;
        sim.state.level_ended = true;
        observer.observe_tick(1, &sim).unwrap();
        observer.finish_level(1, &sim).unwrap();
        assert!(observer.begin_level(2, &simulation(2, 0)).is_err());
        let mut observer = EpisodeObserver::default();
        let mut sim = simulation(1, 0);
        sim.world.endless_lives = Some([3, 3]);
        assert!(observer.begin_level(1, &sim).is_err());
    }

    #[test]
    fn full_cash_bit_patterns_never_enter_unrelated_score_arithmetic() {
        let mut sim = simulation(1, 0);
        sim.world.players[0].cash = (1 << 63) - 1;
        sim.world.players[1].cash = u64::MAX;
        let mut observer = EpisodeObserver::default();
        observer.begin_level(1, &sim).unwrap();
        sim.world.players[0].cash = 1 << 63;
        sim.state.tick = 1;
        sim.state.level_ended = true;
        let before = sim.network_diagnostic_bytes();
        observer.observe_tick(1, &sim).unwrap();
        observer.finish_level(1, &sim).unwrap();
        assert_eq!(observer.context().unwrap().deaths, 0);
        assert_eq!(sim.network_diagnostic_bytes(), before);
    }
}
