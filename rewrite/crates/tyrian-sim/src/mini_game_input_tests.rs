//! Test-only original mini-game input comparisons. No production injection API.
use crate::{campaign, modes::MouseInput, PlayerInput, Sim};
use std::path::PathBuf;
use tyrian_formats::episode::EpisodeScript;

fn mini(ep: u8, section: u16, devices: (u8, u8)) -> Sim {
    let data = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../../../data");
    let bytes = std::fs::read(data.join(format!("levels{ep}.dat"))).expect("mini-game input data");
    let script = EpisodeScript::parse(&bytes).unwrap();
    let ctx = campaign::ScriptContext {
        initial_difficulty: 2,
        all_players_alive: true,
        ship: 11,
        two_player_or_action: true,
        ..Default::default()
    };
    let (stop, fx) = campaign::run_script(&script, ep, section, &ctx, [true; 5]);
    let campaign::ScriptStop::Level { directive, .. } = stop else { panic!("mini-game level") };
    let mut setup =
        crate::setup::load_level(&data, ep, 0, directive.lvl_file_num as usize, 3, campaign::engage_loadout(), 73)
            .unwrap();
    setup.initial_difficulty = Some(2);
    setup.modes = campaign::mini_game_modes(&fx, 2).unwrap();
    setup.modes.devices = devices;
    let mut sim = Sim::new(setup);
    sim.set_fx_config(crate::fx::FxConfig { events: true, ..Default::default() });
    sim
}

fn same(a: &mut Sim, b: &mut Sim) {
    assert_eq!(a.snapshot(), b.snapshot());
    assert_eq!(a.frame_record(), b.frame_record());
    assert_eq!(a.mode_record(), b.mode_record());
    assert_eq!(a.world.rng.state(), b.world.rng.state());
    assert_eq!(a.take_fx_events(), b.take_fx_events());
}

fn ball(sim: &mut Sim) {
    let z = sim.world.enemy_avail.iter().position(|&a| a == 1).unwrap();
    let (x, y) = (sim.world.players[0].x, sim.world.players[0].y);
    sim.world.enemy_avail[z] = 0;
    let e = &mut sim.world.enemy[z];
    e.ex = x as i16;
    e.ey = y as i16;
    e.mapoffset = 0;
    e.evalue = 30000;
    sim.world.player_collide(0);
    assert!(sim.world.two_player_mode && sim.world.mode.two_player_linked);
}

#[test]
fn primary_pointing_input_matches_original_shared_path_for_all_mini_games() {
    for (ep, section) in [(1, 41), (4, 45), (4, 40)] {
        let (mut shared, mut routed) = (mini(ep, section, (0, 0)), mini(ep, section, (0, 0)));
        for tick in 0..240 {
            let mouse = MouseInput { mask: 0x10, dx: if tick % 40 < 20 { 8 } else { -8 }, dy: 0 };
            shared.set_mouse(mouse);
            routed.set_player_mice(Some([mouse, MouseInput::default()]));
            shared.step([PlayerInput(0); 2]);
            routed.step([PlayerInput(0); 2]);
            same(&mut shared, &mut routed);
        }
    }
}

#[test]
fn linked_galaga_guest_matches_original_isolated_device_path_through_loss() {
    for (ep, section) in [(1, 41), (4, 45)] {
        // Isolate P2's original shared mouse by keeping P1 on keyboard in both
        // references. Production retains its original all-device flags.
        let (mut shared, mut routed) = (mini(ep, section, (1, 2)), mini(ep, section, (1, 2)));
        for _ in 0..50 {
            shared.step([PlayerInput(0); 2]);
            routed.step([PlayerInput(0); 2]);
        }
        ball(&mut shared);
        ball(&mut routed);
        let before = routed.world.mode.link_gun_direc;
        for tick in 0..120 {
            let mouse = MouseInput { mask: 0x10, dx: if tick % 30 < 15 { 12 } else { -12 }, dy: 7 };
            shared.set_mouse(mouse);
            routed.set_player_mice(Some([MouseInput::default(), mouse]));
            shared.step([PlayerInput(0); 2]);
            routed.step([PlayerInput(0); 2]);
            same(&mut shared, &mut routed);
            assert!(routed.world.mode.two_player_linked);
        }
        assert_ne!(before, routed.world.mode.link_gun_direc);
        shared.world.players[1].armor = 0;
        routed.world.players[1].armor = 0;
        for _ in 0..10 {
            shared.step([PlayerInput(0); 2]);
            routed.step([PlayerInput(0); 2]);
            same(&mut shared, &mut routed);
            assert!(!routed.world.two_player_mode);
        }
    }
}

#[test]
fn inactive_guest_has_no_effect_and_held_input_does_not_accumulate_before_spawn() {
    for (ep, section) in [(1, 41), (4, 45), (4, 40)] {
        let (mut quiet, mut held) = (mini(ep, section, (0, 0)), mini(ep, section, (0, 0)));
        let guest = MouseInput { mask: 0x10, dx: 13, dy: -7 };
        for _ in 0..80 {
            quiet.set_player_mice(Some([MouseInput::default(); 2]));
            held.set_player_mice(Some([MouseInput::default(), guest]));
            quiet.step([PlayerInput(0); 2]);
            held.step([PlayerInput(0), PlayerInput(0xff)]);
            same(&mut quiet, &mut held);
        }
        if ep == 4 && section == 40 {
            continue;
        }
        ball(&mut quiet);
        ball(&mut held);
        for _ in 0..20 {
            for sim in [&mut quiet, &mut held] {
                sim.set_player_mice(Some([MouseInput::default(), guest]));
                sim.step([PlayerInput(0); 2]);
            }
            same(&mut quiet, &mut held);
        }
    }
}

#[test]
fn simultaneous_pointing_devices_match_existing_analog_and_fire_calculations() {
    for (ep, section) in [(1, 41), (4, 45)] {
        let (mut original, mut routed) = (mini(ep, section, (0, 0)), mini(ep, section, (0, 0)));
        for _ in 0..50 {
            original.step([PlayerInput(0); 2]);
            routed.step([PlayerInput(0); 2]);
        }
        ball(&mut original);
        ball(&mut routed);
        for tick in 0..160 {
            if tick == 120 {
                original.world.players[1].armor = 0;
                routed.world.players[1].armor = 0;
            }
            let mice = [
                MouseInput { mask: 0x10, dx: if tick % 40 < 20 { 8 } else { -8 }, dy: 0 },
                MouseInput { mask: 0x10, dx: 12, dy: if tick % 30 < 15 { 7 } else { -7 } },
            ];
            original.set_mouse(MouseInput::default());
            original.set_analog([(mice[0].dx, mice[0].dy), (mice[1].dx, mice[1].dy)]);
            routed.set_player_mice(Some(mice));
            original.step([PlayerInput(0x10); 2]);
            routed.step([PlayerInput(0); 2]);
            assert_eq!(original.snapshot(), routed.snapshot());
            let mut original_frame = original.frame_record();
            // This comparison deliberately uses keyboard fire versus mouse fire.
            // Only the recorded input-mask metadata differs; compare every state hash.
            original_frame.mask = routed.frame_record().mask;
            assert_eq!(original_frame, routed.frame_record());
            assert_eq!(original.mode_record(), routed.mode_record());
            assert_eq!(original.world.rng.state(), routed.world.rng.state());
            assert_eq!(original.take_fx_events(), routed.take_fx_events());
        }
    }
}
