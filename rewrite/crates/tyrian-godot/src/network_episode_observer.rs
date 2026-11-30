//! Owned episode-history observation; never touches the global achievement tracker.
use godot::prelude::*;
use sha2::{Digest, Sha256};
use tyrian_sim::{episode_observer::EpisodeObserver, Sim};

use crate::TyrianSim;

#[derive(GodotClass)]
#[class(base = RefCounted, init)]
pub struct TyrianNetworkEpisodeObserver {
    observer: EpisodeObserver,
    bound: Option<i64>,
    finished_core: Option<String>,
    error: String,
}

impl TyrianNetworkEpisodeObserver {
    fn fail(&mut self, error: &str) -> bool {
        self.error = error.to_owned();
        false
    }

    fn core(sim: &Sim) -> Option<String> {
        sim.network_diagnostic_bytes().map(|bytes| format!("{:x}", Sha256::digest(bytes)))
    }
}

#[godot_api]
impl TyrianNetworkEpisodeObserver {
    #[func]
    fn get_error(&self) -> GString {
        self.error.as_str().into()
    }

    #[func]
    fn begin_level(&mut self, native: Gd<TyrianSim>) -> bool {
        if !self.error.is_empty() {
            return false;
        }
        let id = native.instance_id().to_i64();
        let bound = native.bind();
        let Some(sim) = bound.sim.as_ref() else { return self.fail("observer_simulation_unavailable") };
        if bound.replay.is_some() || bound.recorder.is_some() {
            return self.fail("unsupported_episode_observer_mode");
        }
        if let Err(error) = self.observer.begin_level(id as u64, sim) {
            return self.fail(error);
        }
        self.bound = Some(id);
        self.finished_core = None;
        true
    }

    #[func]
    fn observe_tick(&mut self, native: Gd<TyrianSim>) -> bool {
        if !self.error.is_empty() {
            return false;
        }
        if self.bound != Some(native.instance_id().to_i64()) {
            return self.fail("episode_observer_native_changed");
        }
        let bound = native.bind();
        let Some(sim) = bound.sim.as_ref() else { return self.fail("observer_simulation_unavailable") };
        match self.observer.observe_tick(self.bound.unwrap() as u64, sim) {
            Ok(()) => true,
            Err(error) => self.fail(error),
        }
    }

    #[func]
    fn finish_level(&mut self, native: Gd<TyrianSim>) -> bool {
        if !self.error.is_empty() {
            return false;
        }
        if self.bound != Some(native.instance_id().to_i64()) {
            return self.fail("episode_observer_native_changed");
        }
        let bound = native.bind();
        let Some(sim) = bound.sim.as_ref() else { return self.fail("observer_simulation_unavailable") };
        if let Err(error) = self.observer.finish_level(self.bound.unwrap() as u64, sim) {
            return self.fail(error);
        }
        let Some(core) = Self::core(sim) else { return self.fail("invalid_episode_observer_diagnostic") };
        if self.finished_core.as_ref().is_some_and(|previous| previous != &core) {
            return self.fail("episode_observer_final_state_changed");
        }
        self.finished_core = Some(core);
        true
    }

    #[func]
    fn context(&mut self, native: Gd<TyrianSim>) -> VarDictionary {
        if !self.error.is_empty() || self.bound != Some(native.instance_id().to_i64()) {
            return VarDictionary::new();
        }
        let Some(context) = self.observer.context() else { return VarDictionary::new() };
        let bound = native.bind();
        let Some(sim) = bound.sim.as_ref() else { return VarDictionary::new() };
        if self.finished_core.is_none() || Self::core(sim) != self.finished_core {
            self.fail("episode_observer_final_state_changed");
            return VarDictionary::new();
        }
        vdict! {
            "finished_episode" => i32::from(context.finished_episode),
            "mutators" => i32::from(context.mutators),
            "started_episode" => i64::from(context.started_episode),
            "deaths" => i64::from(context.deaths),
            "had_mutator" => context.had_mutator,
            "completed_levels" => i64::from(self.observer.completed_levels()),
            "tick" => sim.state().tick as i64,
            "core" => self.finished_core.as_ref().unwrap().as_str()
        }
    }
}
