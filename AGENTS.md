# Master repository context and documentation map

Reviewed 2026-11-17 against commit `516f2bb` and the documentation corrections in the working tree. This is the entry point for agents
working in this repository. Read this file first, then load the documents for
the task below. Keep detailed specifications in their source documents rather
than copying them into this file.

## Commit authorization

- **NEVER commit without the user's express direction to do so.** Completing
  work, passing checks, or being asked to fix or prepare changes does not
  authorize a commit.
- Each direction to commit authorizes **one commit only**. Once that commit
  is made, the authorization is spent; it does not carry forward to later
  changes or the rest of the session. Obtain fresh express direction before
  making any additional commit, including an amend.

## Frontend fidelity

- Before implementing or building any requested change that affects the
  frontend, present a few concrete design directions, explain the relevant
  tradeoffs and recommend one. Wait for the user to choose the direction before
  implementing or building it. This also applies when a frontend change is a
  consequence of a broader request. Read-only investigation may proceed first.
- Keep frontend changes as faithful to the original Tyrian 2000 as possible
  on every platform. Preserve its fonts, palette, artwork, outlines, selection
  highlights, sounds and navigation behavior wherever practical.
- For touch or other platform adaptations, first reposition or resize the
  original interface and its hit areas. Avoid replacing it with generic widgets
  or drawing a second interface over it when the original can be adapted.
- Keep platform-specific adaptations scoped to that platform and preserve
  existing desktop mouse, keyboard and gamepad functionality. Work on one menu
  screen at a time so the maintainer can test each change before the next.
- See [Frontend fidelity guidance](docs/setup-options.md#frontend-fidelity)
  for the accepted Android title-menu example.

## Android gameplay preservation

- While getting Android working, **do not modify game mechanics from the
  original Tyrian 2000**. Android platform and input adaptations must preserve
  gameplay rules, movement speed limits, simulation timing, collisions, damage,
  balance and gameplay RNG behavior. Existing intentional divergences are not
  permission to introduce further mechanics changes for Android.
- If a proposed change might affect game mechanics and its effect is uncertain,
  investigate the original behavior and the affected implementation first, then
  explain the findings and remaining uncertainty and **ask the user for express
  approval before implementing that change**. Do not treat an unverified
  assumption of equivalence as authorization.
- See [Android build instructions](docs/android-build.md#gameplay-preservation)
  for the accepted touch-control adaptation and the Android-specific policy.

## GitHub account

- Always use GitHub account **Nox21419** for this repository. The canonical
  remote is `https://github.com/Nox21419/opentyrian-enhanced.git`. Do not ask
  which account to use for each commit or push.
- Repository-local Git credentials use `gh auth git-credential` with username
  `Nox21419`. Reuse the stored login; request user action only if authentication
  actually fails and cannot be resolved with the existing credentials.
- The GitHub login is separate from Git commit author name/email; do not change
  the author's identity merely to match the GitHub username. The one-commit
  authorization rule above still applies.

## Reading order

1. At the start of a new task, read [README.md](README.md) for product scope and
   [docs/testing.md](docs/testing.md) for validation requirements. Check the
   working tree before editing; preserve unrelated local changes.
2. Choose the matching task row below and read its documents before changing
   that subsystem. Read relevant sections of long references, including later
   addenda, rather than rereading every document for every task.
3. Inspect the implementation, manifests and scripts named by those documents.
   Documentation contains historical snapshots; verify commands, defaults and
   claims about missing features against the current checkout.
4. Before completing work, run the checks appropriate to the change and report
   what actually ran. Before a push to `master` or handing over a game build,
   follow the exported-package gate in `docs/testing.md`.
5. When behavior or structure changes, update the affected source docs and this
   map if their routing or status changes. After context loss, start here again
   and reread the task-specific sources; this file is persistent context, not
   a claim that all source details remain in memory.

## Project facts to retain

- The maintained game is Godot 4 + Rust under `rewrite/`. The old C engine was
  removed; its reference checkout is tag `c-final` (ADR 0132). References to
  root `src/`, `Makefile`, C test commands and removed recording scripts are
  historical, not instructions to recreate them.
- `rewrite/Cargo.toml` currently lists **nine** crates: `tyrian-formats`,
  `tyrian-sim`, `tyrian-mods`, `tyrian-import`, `tyrian-golden`, `tyrian-godot`,
  `tyrian-robustness`, `tyrian-render`, and `tyrian-dodge-bot`. Historical ADR snapshots list
  five or eight. Use the manifest and lockfile for dependency versions.
- Gameplay belongs in `tyrian-sim`; Godot owns presentation, input, audio and
  editor integration. The bridge is `tyrian-godot`; palettized rendering is
  `tyrian-render`. Preserve deterministic ticks, integer/software IEEE-754
  arithmetic, and gameplay RNG consumption (ADR 0003). Normal Godot pacing is
  35 ticks/s; rendering and speed controls do not redefine a simulation step.
- Original data is in `data/`. Binary readers/writers preserve unread bytes for
  byte-exact round trips. Imported assets, native binaries, level scenes and HD
  outputs are generated; see `docs/build.md` before rebuilding or editing them.
- C golden masters prove parity only for their covered scenarios. Passing them
  does not prove menus, purchases, settings persistence or every gameplay path.
  Fix inherited defects deliberately; do not add a C-bug compatibility mode.
- Mods use the single `"format_version": 1` format, named content and strict
  validation. Do not revive C mod formats or numeric content identifiers.
- Five packs ship disabled and can be enabled together: 14 ships, 70 ship pose
  PNGs and 18 weapons. `_retired/` contains tested examples, not shipped content.
- Exported Windows/Linux player files normally live in adjacent `userdata/`,
  with a Godot user-folder fallback. Editor sessions use the Godot user folder.
  macOS uses `~/Library/Application Support/OpenTyrian2000 Enhanced/`; shipped
  resources are in the app's `Contents/Resources/`. Never assume repo-relative
  or executable-adjacent writable paths apply on every platform.

## Read these documents when doing this work

Paths in this table are relative to the repository root. ADR numbers link to
their full paths in the decision index below.

| Task / trigger | Read before editing | Read for details / verification |
|---|---|---|
| Network play, two-phone co-op, LAN or internet connections | [Network co-op plan, ledger and input audit](docs/network-coop.md), [Android build](docs/android-build.md), ADR 0003 | Host/Join, Episode, Difficulty, host-operated original Arcade Game Menu, Options and shared lobby Ready approved; original full two-player HUD chosen for both phones; detached original-HUD presentation approved; assigned touch capture tested; scoped session-effect timing approved; isolated effects and explicit clock tested; Android-only first-level player-menu handoff tested in source; no two-phone verification or APK handover; content freeze, catalog/rule checks, detached level preview and diagnostic comparison tested; original entry fade and two-view barrier implemented; synchronized host-operated original Pause menu implemented in source, guest sees PAUSED; focus/disconnect returns to lobby; original Statistics on both phones with host-only advance approved; completion/phase agreement source-tested; original Statistics handoff wired in source, host advances both and final fades precede agreed continuation; detached continuation proposals and host/guest digest agreement source-tested; scoped native carry/difficulty adaptation approved and detached loader source-tested; backend next-level load/activation agreement and explicit fresh-runner/context adoption source-tested; supported shop/direct-level scene flow source-tested; bonus-result Statistics gate source-tested; original story/ending views on both phones with host advance approved; detached original story renderer source-tested; story readiness/host-advance and receipt-accounted loading source-tested; session-owned original story routing before/after the shop source-tested; detached episode-ending ownership ledger and shared cosmetic hint derivation source-tested; original ending score/hint view and session-owned held checkpoint source-tested; high-score transaction, host-only profile writer and ENet stage agreement source-tested; detached original host/guest high-score name-entry view implemented with original input and guarded cleanup (network_high_score_name_view.gd, network_high_score_name_view_test.gd and network_high_score_name_connection_test.gd); detached original host/guest table view implemented with host advance, owned rows/context and guarded final fade (network_high_score_table_view.gd, network_high_score_table_view_test.gd and network_high_score_table_connection_test.gd); live name/table/done scene ownership and both-finish held checkpoint source-tested (network_high_score_owner.gd, network_high_score_owner_flow_test.gd and network_high_score_scene_connection_test.gd); isolated Rust completion/profile proposal and explicit achievement-context audit implemented (rewrite/crates/tyrian-sim/src/episode_completion.rs; see the completion-effect audit in docs/network-coop.md); read-only session episode observer implemented with exact tick coverage, original death/mutator rules and final diagnostic sealing (episode_observer.rs, network_episode_observer.rs, network_episode_observer_test.gd); detached conflict-checked episode profile writer and existing-cache synchronization implemented (network_episode_profile.rs, network_episode_profile_test.gd); detached unsaved-cache reconciliation with source provenance/generation guards implemented (network_episode_reconciliation_test.gd; see reconciliation plan/evidence in docs/network-coop.md); verified read-only episode effect descriptor and detached per-peer receipt/ACK agreement source/ENet-tested (network_episode_effects.gd, network_episode_effect_wire.gd, network_episode_effect_flow.gd, network_episode_effects_test.gd); backend-owned effect executor, packet routing and one-time banner claims implemented/tested (network_episode_effect_executor.gd, network_episode_effect_executor_test.gd); original-order Completed names/episode achievement/banner handoff implemented with approved black-frame wait before high scores (network_high_score_owner.gd; handoff plan/evidence in docs/network-coop.md); detached original credits descriptor/view and readiness/final-fade tests implemented with approved both-phone/host-skip flow (network_episode_credits.gd, network_episode_credits_view.gd, network_episode_credits_test.gd); session-owned conditional credits routing, separate packet domain and post-credits checkpoint implemented/tested (network_episode_credits_connection.gd, network_episode_credits_owner.gd, network_credits_protocol.gd, network_credits_connection_test.gd, network_credits_prerequisite_test.gd); source-bound agreed wrap-reward outcome/protocol/backend implemented under prior approval (network_episode_reward.gd, network_reward_protocol.gd, network_reward_agreement.gd, network_episode_reward_test.gd, network_reward_prerequisite_test.gd); detached owned next-episode entry/request builder and approved original both-phone host-advance announcement implemented/tested (network_next_episode.gd, network_next_episode_test.gd, network_episode_announcement.gd, network_episode_announcement_view.gd, network_episode_announcement_test.gd); explicit source-bound next-episode plan agreement/backend and bounded startup forwarding implemented/tested (network_next_episode_agreement.gd, network_next_episode_protocol.gd, network_next_episode_agreement_test.gd; see 2026-12-01 plan/evidence in docs/network-coop.md); explicit session-owned original announcement/OT2A readiness and both-fade receipt implemented/tested (network_episode_announcement_connection.gd, network_episode_announcement_owner.gd, network_announcement_protocol.gd, network_announcement_connection_test.gd; Android checkpoint entry is explicit); automatic Android post-ending reward/plan agreement and announcement scheduling implemented/tested with retained choices and deferred owner/backend/generation checks (network_episode_transition.gd, network_episode_transition_test.gd; see 2026-12-01 orchestration evidence in docs/network-coop.md); read-only announcement-receipt-gated next-episode entry ledger/request accessors implemented/tested (network_episode_entry.gd, network_episode_entry_test.gd; retains original effects and blocks unaccounted routes); session-owned original next-episode story flow implemented/tested with separate OT2I controls, bounded early readiness, frozen entry context and both-finish receipts (network_entry_story_connection.gd, network_entry_story_protocol.gd, network_entry_story_owner.gd, network_entry_story_connection_test.gd); detached source-bound original next-episode Arcade Start derivation and read-only receipt-gated backend preview implemented/tested (network_episode_shop.gd, network_episode_shop_test.gd; preserves both pre/post-shop story sources); explicit receipt-gated next-episode Start agreement/backend and bounded OT2S startup forwarding implemented/tested (network_episode_shop_agreement.gd, network_episode_shop_protocol.gd, network_episode_shop_agreement_test.gd); live owned next-episode host Arcade menu/guest lobby handoff implemented/tested, with original Options, exact cash/equipment/new-episode music and explicit Start agreement checkpoint (network_episode_shop_scene_test.gd; network_arcade_menu.gd/network_arcade_menu_test.gd); post-shop story ownership, loading and episode-transition adoption, network pending-banner playback, physical phones and internet pending; see the live high-score backend addendum in docs/network-coop.md and network_high_score_connection.gd/network_high_score_connection_test.gd/network_high_score_owner_test.gd; owned original post-shop story flow uses distinct OT2T controls, host advance and both-finish receipts (network_episode_after_shop.gd and network_after_shop_story_*); session-owned episode history and detached cross-episode load manifests implemented (network_episode_load.gd); independent target-episode content/native preparation and source-checked pending diagnostics implemented (network_preparation.gd and network_episode_preparation_test.gd); separate digest-only OT2L peer load agreement implemented (network_episode_load_protocol.gd, network_episode_load_agreement.gd and network_episode_load_connection_test.gd); explicit backend episode adoption swaps runner/history/fresh observer after receipt and detached-view checks, stages agreed future Ready and holds new ticks for both views (network_episode_adoption_test.gd); Android session direct-entry/shop checkpoints now route through owned load agreement/adoption into the existing original player view (network_episode_scene_test.gd); session-owned achievement notifications reuse the existing banner after exact-view/fade/both-Ready checks, with independent presentation clock and scoped indexed text (network_notification_test.gd); structural shipped-campaign route audit and zero-based music-accounting checks are in network_campaign_audit_test.gd, test/fixtures/network_campaign_audit.gd and network_story_music_test.gd; remaining unsupported routes and physical/internet validation remain pending; Windows shutdown crash traced to native audio bus effect lifetime and owner-exit cleanup verified; `network_continuation.gd`, `network_continuation_connection_test.gd`, `network_campaign_cursor.gd`, `network_campaign_cursor_test.gd`, `network_next_level.gd`, `network_continuation_load_test.gd`, `network_level_load.gd`, `network_level_load_test.gd`, `network_level_load_connection_test.gd`, `network_level_configuration.gd`, `network_continuation_adoption_test.gd`, `network_runner_adoption_connection_test.gd`, `network_campaign_flow_test.gd`, `network_campaign_scene_connection_test.gd`, `network_story_view.gd`, `network_story_view_test.gd`, `network_story_script.gd`, `network_story_pages.gd`, `network_story_pages_test.gd`, `network_story_connection_test.gd`, `network_story_owner.gd`, `network_story_owner_test.gd`, `network_story_scene_connection_test.gd`, `network_episode_end.gd`, `network_episode_end_test.gd`, `network_episode_end_connection_test.gd`, `network_episode_hint.gd`, `network_episode_hint_test.gd`, `network_episode_hint_connection_test.gd`, `network_episode_score.gd`, `network_episode_score_view.gd`, `network_episode_score_test.gd`, `network_episode_score_view_test.gd`, `network_episode_score_connection_test.gd`, `network_episode_score_owner.gd`, `network_episode_score_owner_test.gd`, `network_episode_score_flow_test.gd`, `network_episode_score_scene_connection_test.gd`, `story_screens.gd`, `network_player_completion_test.gd`, `network_completion.gd`, `network_completion_connection_test.gd`, `network_level_result.gd`, `network_debrief.gd`, `network_pause.gd`, `network_pause_menu.gd`, `network_pause_flow_test.gd`, `network_player.gd`, `network_level.gd`, `network_tick_clock.gd`, `network_tick_clock_test.gd`, `network_touch_view_test.gd`, `network_ready_lobby_test.gd`, `network_session.gd`, `network_gameplay_connection.gd`, `network_touch_runner.gd`, `network_touch_inputs.gd`, `network_options.gd`, `network_arcade_menu.gd`, `network_preparation.gd`, `network_content_snapshot.gd`, Rust `network_load.rs`, `network_state.rs`, `network_mice.rs` and network tests; diagnostics include observer state, not a live desync detector; review one frontend screen at a time |
| Network optional mini-game checkpoints / autosave ownership | [Network co-op plan](docs/network-coop.md), optional mini-game ownership plan, preparation and detached restore evidence | `network_campaign_checkpoint.gd`, `network_campaign_checkpoint_test.gd`, `network_mini_game_entry.gd`, `network_mini_game_entry_test.gd`, cursor `preview_shop_destination`, native `network_load.rs::prepare_network_mini_game`, `network_mini_game_load_test.gd`, `network_mini_game_result.gd`, `network_mini_game_restore.gd`, `network_mini_game_restore_test.gd`; detached checkpoint/entry/preparation/restore source-tested; scoped preparation and detached full-checkpoint carry policy approved, live handoff/input now approved and source-tested below; gameplay backend exposes a held restore proposal only after terminal agreement and retained-source revalidation; actual campaign restoration and optional shop/map selection remain pending; no live save/restore |
| First orientation or cross-cutting architecture | [Architecture](docs/01-architecture.md), ADRs 0002, 0003, 0131, 0132 | Current `rewrite/Cargo.toml`; architecture reflects the current workspace and rendering paths |
| Complete mini-game preparation peer comparison | [Network co-op plan](docs/network-coop.md), complete mini-game preparation agreement plan and evidence | `network_mini_game_load_protocol.gd`, `network_mini_game_load_agreement.gd`, `network_mini_game_load_agreement_test.gd`; explicit OT2B comparison binds full preparation/policy/seed/native state to OT2M entry receipt; receipts stay held and allocate no epoch/runner/restore authority |
| Complete mini-game restore proposal peer comparison | [Network co-op plan](docs/network-coop.md), held restore peer agreement plan and evidence | `network_mini_game_restore_protocol.gd`, `network_mini_game_restore_protocol_test.gd`, gameplay connection and `network_mini_game_handoff_test.gd`; explicit OT2Q comparison binds full local restore descriptor, terminal receipt and flight handoff; requires local preparation and grants no epoch/native/scene/restore authority |
| Mini-game return routing and original Statistics | [Network co-op plan](docs/network-coop.md), approved atomic restoration plan and return/Statistics API | `network_mini_game_return.gd`, `network_mini_game_debrief.gd`, `network_mini_game_return_test.gd`; live restoration and original both-phone host-advance Statistics approved; owned route preserves explicit native script inputs, saved checkpoint and separate terminal earnings; native alive TIME WAR reaches episode_end; dedicated one-player Statistics binding; OT2D screen coordination and held session checkpoint in `network_mini_game_screen_protocol.gd`, `network_mini_game_screen_test.gd` and `network_mini_game_screen_protocol_test.gd`; explicit saved-value application below; returned shop/ending ownership still pending |
| Atomic mini-game saved-campaign application | [Network co-op plan](docs/network-coop.md), saved-campaign application plan and evidence | `network_mini_game_campaign.gd`, `network_mini_game_campaign_test.gd`, `network_mini_game_campaign_connection_test.gd`, backend/session `apply_mini_game_campaign`; requires phase three, current native terminal and no view borrows; installs exact saved session values, frees temporary native, preserves source/observer and retires old input; retained mini-game control owners allow final duplicates, not flight; restored shop consumption below, episode-ending ownership and subsequent native load remain pending |
| Restored mini-game return shop and Start | [Network co-op plan](docs/network-coop.md), restored shop ownership/Start plan and evidence | `network_mini_game_shop.gd`, `network_mini_game_shop_protocol.gd`, `network_mini_game_shop_test.gd`, `network_mini_game_shop_connection_test.gd`; original host menu/guest wait consumes applied saved state; autosave bound to retained in-memory checkpoint without disk writes; OT2K default Start agreement stages a slower guest's early offer without forced application; retains complete native destination (death flag may lead to episode_end); matched choice remains held for route/loader ownership |
| Owned mini-game preparation / policy and native-state binding | [Network co-op plan](docs/network-coop.md), owned mini-game preparation plan and evidence | `network_mini_game_preparation.gd`, `network_mini_game_preparation_test.gd`; held intent binds checkpoint/entry/input policy/seed, separate captured content/native preview and source diagnostic; complete-preparation comparison and approved live adoption now source-tested below; this owner retains target lifetime after consume |
| Network mini-game input / conditional Galaga companion | [Network co-op plan](docs/network-coop.md), approved input and live handoff evidence | `network_mini_game_inputs.gd`, `network_mini_game_runner.gd`, `network_mini_game_inputs_test.gd`, `tyrian-sim/src/mini_game_input_tests.rs`; host/P1 primary and ending input, guest/P2 native-gated Galaga gun input; approved live adoption uses original mode HUD and dims inactive guest controls |
| Live network mini-game flight handoff | [Network co-op plan](docs/network-coop.md), approved live handoff API and implementation evidence | `network_mini_game_handoff_protocol.gd`, `network_mini_game_handoff_test.gd`, gameplay connection, level/player/session scripts; OT2F fresh-epoch adoption retains campaign owner/observer, consumes preflight, waits for both original fades/Ready and holds terminal frame; optional shop/map selection and actual campaign restoration remain pending; no phone verification |
| Network mini-game checkpoint / entry / terminal peer agreement | [Network co-op plan](docs/network-coop.md), mini-game identity peer agreement plan and evidence | `network_mini_game_protocol.gd`, `network_mini_game_connection.gd`, `network_mini_game_agreement_test.gd`, `network_mini_game_connection_test.gd`; explicit gameplay hooks agree three local identities over OT2M, with no activation/restore authority; episode-load agreement retains its default codec |
| Build, launch, imports, native DLL/.so or missing assets | [Build guide](docs/build.md) | Platform build scripts, `tyrian.gdextension`, `project.godot`, `export_presets.cfg`; ADR 0100 for HD assets |
| Android feasibility or phone build | [Android build](docs/android-build.md), [Android investigation](docs/android-feasibility.md), [Build guide](docs/build.md) | `build-android.py`, ARM64 GDExtension, private data extraction; A35 Android 16 title/demo/audio verified; uncompressed APK assets avoid slow seeks; `TouchFlight` steers/fires from one held finger; title, Players/Episode/Difficulty/Timed Battle, shop menus (including child screens), Setup and its children (including Jukebox and Mods; the five packs are bundled), High Scores, Replays, Load Game, Instructions/Help, Achievements, Side Modes, end-of-level Statistics and Pause/Quit adapted for touch; Save Game name entry opens the Android keyboard; Destruct intro/mode menu, pause text and Help footer accept touch; left-packed in-level manual sidekick/Mode touch controls (Mode hidden without alternate patterns/specials) and an equipped-only Special button above them (moves down when alone) (exclusive Android activation, dimmed during cooldown; replay v5) and top-right Android score implemented; all six difficulties shown by default and Setup > Secrets exposes the nine Super Arcade ships, both Super Tyrian difficulties and Destruct; Pause > More exposes achievements/statistics, campaign quick save/load, replay recording and secondary display/capture actions; Android Setup > Controls enables optional tilt flight with saved sensitivity, level-start neutral and Pause > Controls for shared settings/reset (A35 pause Controls checks verified); Destruct live rounds have two original-font touch banks (held directions/fire, release-to-switch vehicle/weapons), with New Map and both Human/Computer toggles in Pause; focus loss pauses and clears touch input |
| Gameplay, enemies, shots, collisions, arithmetic, RNG | [Parity](docs/parity.md), relevant entries in [Divergences](docs/divergences.md), ADRs 0003, 0006 | [Events](docs/events-spec.md) for scripts; [Robustness](docs/robustness.md); ADR 0040 for Zinglon ownership |
| Binary formats, import/export, sprite decoding, original tables | [Formats specification](docs/formats-spec.md), [formats crate README](rewrite/crates/tyrian-formats/README.md) | [Historical HDT notes](data/doc/tyrian.hdt.txt), ADR 0128 for generated original names; byte-exact round-trip tests |
| Menus, shop, mouse, overlays, UI rendering | [Setup options](docs/setup-options.md), relevant [Divergences](docs/divergences.md), ADRs 0020, 0120–0123 | [UI reference README](rewrite/golden/ui/README.md), player guide §§2–4; ADR 0110 is historical shop context |
| Controls, gamepads, shortcuts, help, Steam Deck | [Player guide §2](docs/PLAYER-GUIDE.md), ADRs 0051, 0120, 0133 | Divergences 21, 27b, 28b, 31, 33, 45, 54, 57; `controls.gd`, `level_hotkeys.gd` and Steam Deck config |
| Display, CRT, scaling, HD maps/sprites/UI | [Build guide HD section](docs/build.md), [Setup options](docs/setup-options.md), ADRs 0100, 0124 | Divergences graphics section and entries 41, 47, 55, 56, 58–60; read the later HD addenda |
| Particles, hitstop, modern explosions, damage numbers | [Setup options](docs/setup-options.md), [Divergences](docs/divergences.md) modern-explosion section and entries 7–8, 59a | ADRs 0003, 0020, 0122; separate presentation randomness from gameplay |
| Audio, OPL rendering, MIDI, sound settings | [Setup options](docs/setup-options.md), ADRs 0004, 0010, 0130 | Formats §§8,10; Divergences 23, 63; [Asset rights](docs/asset-rights.md); actual `music.gd` engine numbering; owner-exit bus cleanup in `audio_bus_lifetime.gd`, `audio_bus_lifetime_test.gd` and Windows `shutdown-check.py`/`shutdown_probe.gd` regression |
| Campaign, saves, profile migration, data paths | ADRs 0126, 0129, [Player guide §§3.2,6](docs/PLAYER-GUIDE.md) | Divergences 22, 24–26, 37, 40, 59b; [C save fixtures](rewrite/crates/tyrian-formats/tests/saves/README.md); `game_paths.gd`, `user_data.gd`, `c_profile.gd` |
| Endless, combos, anomalies, side modes, achievements | ADRs 0050, 0071, 0072, 0091; [Player guide §3](docs/PLAYER-GUIDE.md) | [Endless reference README](rewrite/golden/endless/README.md), Divergences 5–6, 29, 34–38; anomalies are opt-in tooling, not a normal shipped menu feature |
| Replays, demos, golden master generation/comparison | ADRs 0006, 0090, 0127, 0132; [Parity](docs/parity.md) | Divergences 27a, 30, 32; `.gm` inputs, `.rep` positions and UI frame hashes are different reference types |
| Mod loader/schema, install ZIPs, item names, limits, campaign weapon/ship stock | [MODDING.md](MODDING.md), [Weapon and ship progression](docs/mod-weapon-progression.md), ADRs 0083, 0128, 0134 | ADRs 0080–0082 for rationale only; `rewrite/mods/mod.schema.json`, `original-names.json`, [pack index](rewrite/mods/README.md) |
| Create/edit a level, editor dock, launch at scroll position | [First level tutorial](docs/FIRST_LEVEL_15_MIN.md), MODDING §§7–8,12; ADRs 0005, 0082, 0126, 0128 | [Event semantics](docs/events-spec.md), [mod template](rewrite/mod_template/README.md), [level template](rewrite/mod_template/levels/README.md); editor exports the complete event list |
| Create/balance pack art, weapons, ships or shot animations | [Mod art pipeline](docs/mod-art-pipeline.md), MODDING §§5–6; the affected pack README below | ADR 0134; Python art/balance/preview helpers; inspect references and in-game captures |
| Performance or projectile batching | [Performance](docs/performance.md), ADR 0060 | Separate native GPU timings from WSL software rendering; use current bench scripts, preserve simulation behavior |
| Crashes, invalid equipment, determinism stress tests | [Robustness](docs/robustness.md), [Testing](docs/testing.md) | Reproduce bot failures by ID, use robustness profile; mod resource bounds in MODDING §9 |
| Add/change Godot tests or UI references | [Testing](docs/testing.md), ADR 0084, [UI references](rewrite/golden/ui/README.md) | Suites under `rewrite/godot/test/`, `godot-tests.sh`, `ui_regression.sh`; intentional reference updates require review |
| Localization, menu labels, fonts or translated README copy | README and the affected language README; [Setup options](docs/setup-options.md), [font QA preview](data/reference/fonts/preview.html) | `data/locales/`, locale/glyph/width/cube checks in `utils/`, `utils/c_tables.json`, `utils/locale_same_as_english.txt`; six game languages, Russian README does not imply Russian gameplay |
| Packaging, release version, notices, clean install | [Build packaging sections](docs/build.md), [package README](rewrite/packaging/README.txt), [HD pack README](rewrite/packaging/HD-PACK-README.txt), [Asset rights](docs/asset-rights.md) | [Release notes](docs/release-notes-v1.0-rc1.md), all README translations, [Testing](docs/testing.md), current workflow; package version starts in `project.godot` |
| macOS build, paths, signing, QA | Build guide macOS section, [macOS test checklist](docs/macos-test-checklist.md), player guide §§1,6 | `package.sh`, `build-macos.sh`, `test-package-macos.sh`, export presets and workflow; resolve conflicting OS minimum/release claims from actual build configuration |
| Screenshots, trailer, public feature claims | [Marketing README](marketing/README.md), [README](README.md), player guide, release notes | Capture tools and actual media; verify feature claims against implementation |
| Asset redistribution or third-party notices | [Asset rights](docs/asset-rights.md), [COPYING](COPYING), [TimGM6mb license](rewrite/licenses/TimGM6mb-LICENSE.txt), [rustysynth license](rewrite/licenses/rustysynth-LICENSE.txt) | Formats §13, package-generated `DATA-NOTICES.txt`, addon/shader source notices; do not treat game data as covered by the code license |

## Validation at the right time

Restored mini-game episode endings now have a separate source-bound ledger and
OT2Z original story/score/hint owner (`network_mini_game_ending.gd`,
`network_mini_game_ending_protocol.gd`, `network_mini_game_ending_owner.gd`,
`network_mini_game_ending_test.gd`, `network_mini_game_ending_connection_test.gd`).
Direct applied TIME WAR endings and agreed restored-shop Start endings reuse
the original both-phone host-advance presentation. Both final fades produce a
held session checkpoint; profile effects, high scores, credits/reward/next episode
and restored level loading remain pending. See the 2026-12-04 implementation
evidence in `docs/network-coop.md`; physical presentation remains unverified.

Restored ending effect inputs are read-only and use the retained campaign
observer/result, separately from the mini-game terminal tick
(`network_mini_game_effects.gd`, `network_mini_game_effects_test.gd`, backend
`restored_episode_run_context` / `restored_episode_effect_descriptor`). Both
ending fades and current source validation are required; ordinary effect
descriptors reject this type. Real-native observer checks and the controlled
ENet gate are source-tested. Separate peer comparison, profile application and
subsequent high-score/episode routing remain pending; no writer or new screen
is entered by these accessors.

Explicit restored completion-input peer comparison uses fixed digest-only OT2O
controls (`network_mini_game_effect_protocol.gd`,
`network_mini_game_effect_agreement.gd`,
`network_mini_game_effect_agreement_test.gd`). Both peers must prepare locally;
matching receipts stay held without next-epoch/profile/scene authority. Backend
receive/settle/receipt boundaries revalidate the descriptor and revoke changed
inputs; startup forwarding is size-bounded. Real ENet routing is tested with
controlled descriptors, not an earned full campaign. Automatic preparation,
profile effects and high-score routing remain pending.

Explicit restored profile effects now reuse the reconciled native writer through
the ordinary executor/flow's narrow validation/codec seams, with OTE2 receipts
and a restored comparison/owner contract (`network_mini_game_effect_executor.gd`,
`network_mini_game_effect_receipts.gd`,
`network_mini_game_effect_receipt_wire.gd`,
`network_mini_game_effect_executor_test.gd`). Both Ready signals precede local
atomic writes; applied receipts/ACKs precede one-time metadata/banner publication.
Real isolated profile/cache and ENet tests use controlled run descriptors, not
earned campaign history. Automatic preparation/handoff, high scores and later
episode routes remain pending; no visible banner is played by these APIs.

Automatic restored-ending effects are coordinated by
`network_mini_game_effect_handoff.gd` and deferred session dispatch; see
`network_mini_game_effect_handoff_test.gd`. The owned original ending arms bounded
OT2O-offer/OTE2-Ready buffering after its local final fade; packets cannot prepare
a comparison or writer. Both shared ending fades, complete observation, matched
inputs and profile ACKs precede one-time publication and a separate local held
effect checkpoint. Source/scene/backend/generation, timeout and focus cleanup
are tested with controlled ending contracts and real ENet/files. High-score
routing remains pending; the approved black ending frame stays on screen.

Restored high scores now have separate source/model/flow/connection/owner routing
and bounded OTH2 controls (`network_mini_game_high_scores.gd`,
`network_mini_game_high_score_flow.gd`,
`network_mini_game_high_score_connection.gd`,
`network_mini_game_high_score_wire.gd`,
`network_mini_game_high_score_owner.gd`, `network_mini_game_high_score_test.gd`).
After published effects the session opens original shared name/table views; host
enters both names and saves locally, guest never creates a score writer. Both
final fades lead to a separate held checkpoint. Tests cover signed cash bits,
original ranking/cancel/mutators, late guest setup, profile conflict, premature
OPEN and guarded scene replacement with controlled ending authority and real
ENet/files. Credits/reward/next-episode routing remains pending for this source.

Restored post-score routing now has an explicit credits/no-credits ledger and
held shared checkpoint (`network_mini_game_post_scores.gd`,
`network_mini_game_credits_owner.gd`, `network_mini_game_credits_protocol.gd`,
`network_mini_game_post_scores_test.gd`). The existing credits connection accepts
an injected codec; ordinary OT2C defaults remain intact, restored controls use
OTC2. Both original credits views, host skip and both final fades are required
when the original wrap predicate selects credits. Current native mini-game return
endings take the no-credits path; eligible rendering/ENet/session tests explicitly
use a synthetic restored wrap contract. No reward/episode or native-load authority
is granted.

Restored reward and native next-episode planning now expose explicit held backend
APIs (`network_mini_game_reward.gd`, `network_mini_game_next_episode.gd`, their
`_agreement.gd` / `_protocol.gd` companions and
`network_mini_game_reward_test.gd`). OTR2/OTJ2 compare independently derived
outcomes bound to saved campaign, ending, completed high scores and accounted
credits. The host retains one wrap roll and one seed; saved difficulty, cash,
carry and explicit alive/cube inputs are preserved. Ordinary reward equipment
calculation is shared without changing its approved fields. Source loss revokes
held results. Automatic restored orchestration and the approved shared original
announcement now use `network_mini_game_transition.gd`,
`network_mini_game_announcement_owner.gd`, its scene and distinct OTA2 protocol;
`network_mini_game_transition_test.gd` covers production session polling with
controlled completed-return authority and real ENet/views. Ordinary announcement
codec/owner defaults remain intact. Both final fades produce a separate held
plan/receipt checkpoint. Restored next-episode entry now uses a separate held
ledger (`network_mini_game_episode_entry.gd`) and owned original shared story
(`network_mini_game_entry_story_owner.gd`, scene and OTI2 protocol), with narrow
ordinary entry-story codec/operation hooks preserving defaults. Android session
polling routes the completed announcement into that story and waits for both
final fades before holding shop/direct-level data; unsupported effects remain
blocked and no loader request is issued. Native plans plus controlled completed
announcement/script fixtures, real ENet/views and stale-source/early-readiness
checks are in `network_mini_game_episode_entry_test.gd`. Restored next-episode
shop data/native default Start now use `network_mini_game_episode_shop.gd` and
distinct OTS2 controls, with the existing ordinary shop agreement's injectable
codec/default unchanged. Android session entry opens the existing host Arcade
menu/Options and guest lobby, preserves exact rewarded equipment/cash/music and
holds matched Start data (`network_mini_game_episode_shop_test.gd`). The older
restored-return choice accessor cannot expose its choice during this new shop.
Restored post-shop ownership now uses `network_mini_game_episode_after_shop.gd`
and the original story view through `network_mini_game_after_shop_story_owner.gd`,
its scene and distinct OTT2 controls. The matched Start and completed entry ledger
remain independent prerequisites; initial cosmetic context comes from the entry
receipt. Android polling waits for both final fades and seals a held destination
with no loader request; unsupported effects stay blocked. Real matched Start,
native destination parsing, ENet/views and controlled prior completion/script
contracts are tested in `network_mini_game_after_shop_story_test.gd`. Restored
target load intent now uses `network_mini_game_episode_load.gd`, separate from
ordinary result/core identities. `network_mini_game_episode_preparation.gd`
recaptures target content and reuses the approved native continuation preparation
at tick zero, binding retained source content/configuration and restored owners.
Explicit backend prepare/diagnostic/discard/offer/receipt APIs use OTL2 with the
existing five-message agreement; source/target drift revokes held data and frees
the target. `network_mini_game_episode_load_test.gd` covers native equality,
receipt gates, real ENet and cleanup with controlled prior completion authority.
Explicit restored native adoption now consumes that target after current receipt
and detached-view checks, swaps runner/context/history/cursor/fresh observer and
holds ticks for both Ready views (`adopt_restored_episode`,
`network_mini_game_episode_adoption_test.gd`). The runner's restored-request entry
delegates to the unchanged continuation activation. Consumed preparations detach
old-source checks and refuse pending diagnostic/consume/re-prepare operations
without freeing the active native. Exact future Ready can stage during staggered
adoption. Android session polling now routes completed direct-entry/post-shop
level checkpoints through manifest/receipt checks, load agreement/adoption and
the existing original player entry fade/Ready barrier
(`network_mini_game_episode_scene_test.gd`). Retired restored progress resets
without stopping the adopted backend. A cheap load-complete hint schedules final
verification only; it grants no authority itself. Stale scene/generation, wait
timeout, disconnect and bind failure return safely to the lobby. Remaining
same-episode restored return loading, physical phones and internet bootstrap
remain pending.

For a documentation-only change, check links, coverage and `git diff --check`.
For code changes, choose the relevant Rust crate tests, gdUnit4 suites, strict
parity, UI regressions, mod checks, locale checks or robustness tests from the
task row. Read script help before assuming old command examples still work.

The existing gate in `docs/testing.md` requires these checks on the **exported
Linux package**, locally under WSL/Linux, before every push to `master`:

```bash
rewrite/scripts/package.sh --only=linux       # or use --build below
rewrite/scripts/player-journeys.sh --core
rewrite/scripts/player-smoke.sh
```

Run the full `player-journeys.sh` set before handing a build to the maintainer.
Smoke requires a successful journey run on the same HEAD **and working tree**;
it also calls `lint.sh`. A successful screenshot is not proof a purchase,
setting change or save took effect: journeys check state and written files.
Report unavailable checks explicitly rather than claiming the gate passed.
Do not run the game/package gate merely to add or edit documentation.

## Decision index: load by topic, follow supersession

All 39 ADRs are indexed here. Dates, evidence counts and unfinished-work lists
inside them describe their recording time, unless updated by an addendum.

| ADR | Read when / status note |
|---|---|
| [0001 — Oracle](docs/adr/0001-oracle-master.md) | Original C baseline selection; historical `master`, now frozen at `c-final` via 0132 |
| [0002 — Workspace](docs/adr/0002-workspace-layout.md) | Crate responsibilities; eight-crate count superseded by current nine-member manifest |
| [0003 — Fixed ticks](docs/adr/0003-fixed-tick-35hz.md) | Determinism, software float reproduction, clock and RNG boundaries |
| [0004 — Audio](docs/adr/0004-audio.md) | WAV/offline OPL rationale; MIDI exclusion superseded by 0130 |
| [0005 — Editor](docs/adr/0005-level-editor.md) | Godot scenes/TileMapLayer as editor substrate |
| [0006 — Golden masters](docs/adr/0006-golden-master-format.md) | Input/state reference format and C instrumentation provenance |
| [0010 — Music](docs/adr/0010-music.md) | Offline OPL loops, fades and simulation cue isolation; later sound options extend it |
| [0020 — VGA interface](docs/adr/0020-framebuffer-8-bit-interface.md) | Palette-index rendering, OTFR sequences, exact UI comparisons |
| [0040 — Zinglon](docs/adr/0040-zinglon-playernum-uninitialized.md) | Undefined ownership fixed, comparator exception removed |
| [0050 — Side modes](docs/adr/0050-side-modes-access.md) | Dedicated M screen; initial access gaps are historical |
| [0051 — Controls](docs/adr/0051-controls-inputmap.md) | Shared actions, devices, Steam Deck; current shortcuts/shoulders extend initial mappings |
| [0060 — Bench API](docs/adr/0060-bench-api-tyrian-sim.md) | Test-only shot capacity/injection without changing normal limits |
| [0070 — WIP evaluation](docs/adr/0070-wip-sept-2026-evaluation.md) | Historical branch/mod inventory and rejected imports; not a current pack list |
| [0071 — Endless](docs/adr/0071-endless-mode.md) | Rotation, armor, lives, saves; 0072 extends scope, E shortcut later removed |
| [0072 — Endless extensions](docs/adr/0072-endless-combos-anomalies-two-player.md) | Fixed-clock combos, anomaly deck, two players and resume choices |
| [0080 — Mod validation](docs/adr/0080-mod-format-and-validation.md) | Trust boundaries/bounds; format details superseded by 0083, 0128, 0134 |
| [0081 — Behaviors](docs/adr/0081-data-driven-behaviors.md) | Data-driven paths/tracking/turrets; old format fields superseded |
| [0082 — Creation kit](docs/adr/0082-creation-kit.md) | Template/dock/export rationale; 0083 and 0128 define current syntax |
| [0083 — Single mod format](docs/adr/0083-single-mod-format.md) | Required version, names, unknown-key errors; 0128 also names original content |
| [0084 — gdUnit4](docs/adr/0084-tests-godot-gdunit4.md) | Test framework, isolated profile, errors/orphans/no-tests must fail |
| [0090 — C replays](docs/adr/0090-c-replays-played-back.md) | Position-injection semantics; C playback is the reference, initial mode exclusions are historical |
| [0091 — Achievement clock](docs/adr/0091-achievement-clock.md) | Nominal deterministic game time versus wall time |
| [0100 — HD/packages](docs/adr/0100-hd-sprites-and-packages.md) | Read all relevant addenda: atlas experiments give way to whole maps and HD interface |
| [0110 — Shop VGA](docs/adr/0110-shop-vga-rendering.md) | Early shop rendering; incomplete-screen lists are historical |
| [0120 — Menu input](docs/adr/0120-menu-inputs-inputmap.md) | Shared actions, capture path, safe binding conflicts |
| [0121 — Menu engine](docs/adr/0121-single-menu-engine.md) | Shared models/styles/navigation; open menus in `_run`, not virtual `_draw` |
| [0122 — Interface layer](docs/adr/0122-shared-interface-layer.md) | Overlay providers and shared drawing helpers |
| [0123 — Shop engine](docs/adr/0123-shop-on-menu-engine.md) | Rust shop logic, external menu engine rendering; old remaining-work list is historical |
| [0124 — Display settings](docs/adr/0124-display-settings-single-file.md) | Unified persistence/application; later build/setup docs supersede early HD restriction |
| [0125 — Autopilot](docs/adr/0125-autopilot-outside-player-flow.md) | Assists only through explicit tools, outside ordinary player flow |
| [0126 — Level launch](docs/adr/0126-single-level-launch.md) | `Game.start_level_at`, editor request; addendum removes unused level-select screen |
| [0127 — Reference writer](docs/adr/0127-references-written-by-the-rewrite.md) | Recompute/check reference state from scenarios; 0132 limits claims of new C parity |
| [0128 — Original names](docs/adr/0128-original-content-names.md) | Named originals/events/damage, catalog generation and episode table differences |
| [0129 — Campaign saves](docs/adr/0129-native-campaign-save.md) | Versioned atomic per-slot JSON, strict reads, one-time C import |
| [0130 — MIDI](docs/adr/0130-midi-music-rustysynth.md) | rustysynth, loops, fallback; setup-options documents later three-engine numbering/default |
| [0131 — Rewrite replaces C](docs/adr/0131-the-rewrite-replaces-the-c-version.md) | Main product transition; removal schedule superseded by 0132 |
| [0132 — C removal](docs/adr/0132-removal-of-the-c-version.md) | Frozen references, `c-final`, retained OPL C code and tables; workflow triggers changed later |
| [0133 — Level shortcuts](docs/adr/0133-c-level-shortcuts.md) | In-level keys versus menu keys; Left Shift slow motion; later F8 mute in divergences 57 |
| [0134 — Pack limits](docs/adr/0134-mod-limits-for-the-shipped-packs.md) | Five simultaneous packs, ship poses, original sprite protection and shop capacities |

## Remaining documentation inventory

| Document(s) | Load when |
|---|---|
| [German](README.de.md), [Spanish](README.es.md), [French](README.fr.md), [Italian](README.it.md), [Portuguese](README.pt-BR.md), [Russian](README.ru.md) READMEs | Translating or changing public features, download instructions, controls and credits; keep aligned with English |
| [Alien ships](rewrite/mods/alien_ship_pack/README.md), [Bio ships](rewrite/mods/bio_ships_pack/README.md) | Ship prices/armor, five poses and pack-specific art recipes |
| [Alien weapons](rewrite/mods/alien_weapon_pack/README.md), [Bio weapons](rewrite/mods/bio_weapons_pack/README.md), [Elements weapons](rewrite/mods/elements_weapon_pack/README.md) | Roles, 11-level DPS/energy tables, shot frame naming and deterministic art regeneration |
| Retired [Alien Pack](rewrite/mods/_retired/alien_pack/README.md), [Alien Ships](rewrite/mods/_retired/alien_ships/README.md), [Nova Weapons](rewrite/mods/_retired/example_nova_weapons/README.md), [Behaviors](rewrite/mods/_retired/example_behaviors/README.md) | Worked examples/conversion tests only; not shipped or loaded by default |
| [Tyrian Codex](data/reference/codex.html) | Generated game/lore/equipment/bestiary/data-cube reference; inspect relevant records, validate mechanical/rights claims against current specs and data |
| [Weapons reference](data/reference/weapons_reference.html) | Generated weapon-to-shot visual catalog; embedded images/table rows are reference data, not engine/mod instructions |
| [gdUnit4 assertion guide](rewrite/godot/addons/gdUnit4/src/asserts/CLAUDE.md), [addon license](rewrite/godot/addons/gdUnit4/LICENSE) | Only when maintaining vendored assertion code or its notices; local addon guidance does not govern unrelated game code |

Review scope: repository Markdown guides/READMEs (including translations and all
ADRs), package text instructions, legacy HDT notes and license notices were read.
Generated HTML catalogs were inspected for structure and representative content;
their thousands of data records and embedded images are lookup material. Locale
strings, golden tick/frame/unlock text, formatter exclusion lists, schemas,
manifests and report HTML templates are data/configuration, not prose guides;
read relevant entries when their subsystem is touched. External wiki/web pages
linked by docs were not part of this repository review.

## Historical documentation and remaining reference limits

The 2026-11-17 correction pass updated the architecture, build/player guides,
Setup regression guidance, package instructions, release notes and mod examples.
It corrected shop purchase/hover behavior, restored Options settings, contextual
shortcuts, audio defaults, version-2/two-player save support, macOS minimums, data paths, wheel scrolling, license
notices and manual CI triggers. Historical ADRs now carry status notes where
later changes supersede their original scope or consequences.

Continue to apply these distinctions:

- **Historical ADRs:** read the current-status note and later addenda before
  treating an original decision's implementation limits as present behavior.
  In particular, ADRs 0100/0124 preserve the HD atlas experiments and temporary
  restriction; current HD uses whole maps and is offered with installed assets.
- **Reference evidence:** ADR 0127 can recompute existing scenarios, but output
  from the rewrite is not new independent C evidence. ADR 0132 requires a
  separate `c-final` checkout for new C recordings. Review intentional diffs;
  never regenerate blindly to hide a regression. Counts and image measurements
  in parity/ADR tables are dated evidence, not current coverage guarantees.
- **CI/releases:** `.github/workflows/rewrite.yml` enables only
  `workflow_dispatch`. Its release job is conditional on a `v*` tag ref during
  manual dispatch; pushes/tags alone do not start it. Check the actual workflow
  before relying on automation, and the release page before claiming which
  artifacts are available. Archive sizes in initial release notes are historical.
- **macOS:** export presets configure 10.13+ on Intel and 11+ on Apple Silicon.
  These are configured deployment targets, not proof of testing on every OS.
- **Generated/legacy references:** `data/doc/tyrian.hdt.txt` is explicitly marked
  historical; prefer `formats-spec.md` and round-trip tests. The HTML Codex and
  weapons catalog are lookup material with historical calculations/records,
  not current engine specifications. They now identify that limitation and
  point to current mechanics/mod/rights sources.
- **Missing historical material:** `docs/legacy/MODDING-c-version.md`, old C
  recording scripts and some screenshots/reports cited in ADRs are absent.
  Use `c-final`/history if needed; do not recreate removed engine files merely
  to satisfy a historical path. C source citations in format/event specs refer
  to that tag, not the current tree.

## Keeping this context useful

When adding a guide, add its trigger to the routing table or inventory. When
adding an ADR, index it and note what it supersedes. When resolving a stale
section, remove or revise the corresponding warning here. Recheck paths and
the review commit/date after a deliberate documentation audit. Keep this as
one routing file; do not turn it into another copy of every specification.


## Restored destination audit addendum (2026-12-07)

For mini-game return loading, read the restored destination ledger/native audit
in `docs/network-coop.md` and `network_mini_game_destination.gd` / its test.
All three shipped returned shops reach episode endings through original default
Start; optional map and direct-success destinations require a separate audit.
The detached ledger preserves pending effects and grants no load/epoch authority.


## Restored map/success audit addendum (2026-12-07)

`network_mini_game_route_audit_test.gd` asserts both native map choices for each
returned shop under death/abandonment: replay the mini-game or episode ending,
with no ordinary flight target. Supported successful TIME WAR also ends the
episode. Read its evidence/next replay-intent plan in `docs/network-coop.md`
before adding restored map selection or a same-episode loader.


## Restored replay intent addendum (2026-12-07)

For replaying a mini-game from the restored shop, read the detached replay intent
plan/evidence in `docs/network-coop.md`, `network_mini_game_replay.gd` and its test.
The distinct intent owns saved values and native map selection but grants no
checkpoint, peer agreement, load or epoch authority. Ordinary checkpoint capture
requires a real agreed ordinary result and must not be forged for this path.


## Restored replay agreement/checkpoint addendum (2026-12-07)

Detached OTR1 comparison and retained replay checkpoint ownership are source-tested
in `network_mini_game_replay_agreement.gd`, `network_mini_game_replay_protocol.gd`,
`network_mini_game_replay_checkpoint.gd` and `network_mini_game_replay_agreement_test.gd`.
Read their plan/evidence in `docs/network-coop.md`. Receipts remain held without
next_epoch; live backend routing, ENet, preparation/handoff/return consumers and
original map-selection UI remain pending. Never forge ordinary result provenance.


## Backend restored replay routing addendum (2026-12-07)

OTR1 explicit selection/proposal/held-checkpoint hooks are now wired through
`network_gameplay_connection.gd` and bounded RUNNING startup forwarding, with
`network_mini_game_replay_connection_test.gd` real ENet/native-terminal evidence.
Read the backend replay plan/evidence in `docs/network-coop.md`; preparation,
fresh-epoch handoff, replay-terminal restoration and original map-selection UI
remain pending. Matching replay receipts alone grant no native/epoch authority.


## Detached replay native preparation addendum (2026-12-07)

Read the replay native preparation/comparison plan/evidence in
`docs/network-coop.md` and `network_mini_game_replay_preparation.gd`,
`network_mini_game_replay_load.gd`, its OTR3 codec and native tests before replay
loading work. Independent tick-zero targets and full queued peer comparison are
source-tested; no consume/adopt or live OTR3 routing is implemented. Preparation
requires current retained-checkpoint callback ownership and an explicit seed.


## Backend replay prepared-state addendum (2026-12-07)

Replay native ownership/OTR3 comparison is now wired through gameplay/startup,
with real ENet evidence in `network_mini_game_replay_load_connection_test.gd`.
Read its plan/evidence in `docs/network-coop.md`. Preparation separates cheap
current-owner hints from full checkpoint/content verification; callback cleanup
is covered by `network_mini_game_replay_callback_test.gd`. Prepared receipts stay
held without next_epoch. Replay adoption, terminal restoration and original
map-selection UI remain pending; unproposed default Start is retired on replay
selection so its timer cannot close the retained replay flow.


## Detached replay terminal/return addendum (2026-12-07)

`network_mini_game_replay_return.gd` and its test retain local final native evidence,
original return scripts and exact saved campaign separately from mini-game earnings.
Read their plan/evidence in `docs/network-coop.md` before replay activation or
restoration. This owner grants no peer/epoch/restore authority; fresh handoff/native
binding, terminal agreement and actual restore application remain pending.


## Detached replay terminal agreement addendum (2026-12-07)

OTR4 terminal/complete-return comparison is source-tested in
`network_mini_game_replay_terminal_agreement.gd`, its codec and tests. Read the
plan/evidence in `docs/network-coop.md`. The pinned replay flight identity is a
local callback contract, currently a fixture: actual handoff/adoption/native
binding and live OTR4 backend routing remain pending. Receipts stay held without
next_epoch, restore or flight authority; original codecs remain unchanged.


## Replay handoff/retained flight addendum (2026-12-07)

Read the OTR5 handoff/retained flight plan/evidence in `docs/network-coop.md`,
`network_mini_game_replay_handoff.gd`, its codec, `network_mini_game_replay_flight.gd`
and native tests. Source-bound local one-time target/checkpoint transfer and
actual flight-identity terminal readback are tested with queued controls. Backend
fresh-epoch runner/Ready/view ownership, live OTR5/OTR4 routing and restoration
remain pending. Consumed preparation cannot be reverified/reprepared as preflight;
its active native stays owned until flight clear/destruction. Keep original
campaign source/observer ownership separate when integrating backend adoption.


## Backend replay adoption/Ready addendum (2026-12-07)

OTR5 backend handoff/adoption, retained replay MiniRunner and both-view Ready
barrier are ENet/native-tested in `network_mini_game_replay_adoption_test.gd`.
Read the plan/evidence in `docs/network-coop.md`. Original campaign source,
observer/history stay retained; ordinary restore APIs cannot consume replay
terminals. Replay final native evidence is local/held: live OTR4 routing,
Statistics/restore application and automatic session/map UI entry remain pending.
Handoff polling compares a current-owner receipt hint; full verification remains
at offer/final claim. The original input projection/start checks are shared.


## Live replay terminal agreement addendum (2026-12-07)

OTR4 now routes through RUNNING startup/backend from actual replay terminal and
retained flight owners; `network_mini_game_replay_terminal_connection_test.gd`
provides ENet/native evidence. Read its plan/evidence in `docs/network-coop.md`.
Guest local presentation is required even after an early offer. Agreed checkpoints
stay held without next_epoch/application authority. Original Statistics/host
elapsed-time coordination, both-fade receipt, saved-campaign application and
returned scene/session ownership remain pending; keep the target alive until
those prerequisites are satisfied. No ordinary Entry provenance is fabricated.


## Replay original Statistics coordination addendum (2026-12-07)

Replay Statistics uses the approved original one-player screen via
`network_mini_game_replay_debrief.gd`; OTR6 backend coordination agrees host elapsed
time and gates a held phase-three checkpoint on both final completions. Read the
plan/evidence in `docs/network-coop.md` and replay Statistics/screens tests.
Rendering and death-return ENet barriers are tested separately; automatic session
scene ownership and actual saved-campaign application are pending. Do not free
the replay target or apply retained state before the current both-finish checkpoint
and source/content/view-borrow validation. No new frontend layout was introduced.

## Replay saved-campaign application addendum (2026-12-07)

Read the application plan/evidence in `docs/network-coop.md`,
`network_mini_game_replay_campaign.gd` and its application/value tests. Explicit
backend application now requires current phase three, released view borrows,
exact terminal runner/native and unchanged retained campaign source/content.
It installs exact saved values, retires only the replay target/input and preserves
the original source/observer/history. Retained OTR4/OTR6 final controls cannot
revive flight; ordinary restore/route APIs reject replay provenance. ENet/native
death-return application is source-tested. Returned shop/ending and automatic
session scene ownership remain pending; no phone/internet/package verification.


## Applied replay return route ownership addendum (2026-12-07)

Read the plan/evidence in `docs/network-coop.md`,
`network_mini_game_replay_route.gd` and its route/application tests. Explicit
backend prepare/read APIs retain the original shop/default Start or direct
ending destination bound to the fully verified replay application. Source drift
and cleanup revoke access; saved values remain copied and held. Native-script
fixtures and actual ENet application ownership pass. Replay-specific peer Start,
original scene/session handoff and ending/effect ownership remain pending; this
ledger grants no ordinary return, peer, load, epoch or profile authority.


## Replay returned-shop Start agreement addendum (2026-12-07)

Read the OTR7 plan/evidence in `docs/network-coop.md`,
`network_mini_game_replay_shop_agreement.gd`, its codec and agreement/connection
tests before replay returned-shop integration. Explicit backend APIs compare the
current applied replay Route owner, complete saved state/menu/default Start.
Bounded phase-three early offers do not force guest application. Held receipts
bind application/route/menu/choice without next_epoch or scene/load/effect
authority. Queued controls, actual ENet/native slow-guest application and startup
regressions pass. Original host shop/guest-wait scene binding and replay ending/
effect/session ownership remain pending; ordinary OT2K is unchanged.


## Replay returned-shop original scene addendum (2026-12-07)

Read the scene plan/evidence in `docs/network-coop.md`, explicit session
`begin_restored_replay_shop` and `network_mini_game_replay_shop_scene_test.gd`.
Applied replay routes now enter the approved existing host Arcade/guest lobby,
reuse original menu/Options and agree touch Start over OTR7 into a held lobby
checkpoint. Idle menu/Options has no handshake deadline. Frame/render checks use
current-owner hints; full content verification stays at entry/Start/receipt.
Actual ENet/native scene and original menu/agreement regressions pass. Source
corruption/cleanup revoke ownership. Automatic replay return scheduling and
replay direct/post-shop ending/effect owners remain pending; no phone/package
verification or new load/epoch/profile authority is implied.


## Replay ending ledger/presentation addendum (2026-12-07)

Read the plan/evidence in `docs/network-coop.md`,
`network_mini_game_replay_ending.gd` and its ending/OTR7 tests. Explicit backend
ending plans/prepared original presentation bind actual replay Route ownership
and, after shop, the exact current OTR7 checkpoint; direct endings need no Start.
Copied saved values, original scripts/music and cosmetic hint/score presentation
are source-tested, including both-role original score rendering and actual ENet
backend agreement/source revocation. No ordinary completion provenance or effect
writer is granted. Replay live page/both-finish protocol, original ending scene/
session integration and observation-bound profile effects remain pending.


## Live replay ending coordination addendum (2026-12-08)

Read the OTR8 plan/evidence in `docs/network-coop.md`, replay ending codec/owner
scene and protocol/connection tests. Replay-specific backend page APIs reuse
original readiness/host advance/both-finish semantics, bind the current ending
ledger/context/background and export a held fully revalidated checkpoint.
Typed original scene adapters, delayed guest entry/final fade, real ENet and
startup forwarding pass. Same-process VGA captures are not per-phone visual
proof. No effect/load/epoch authority is granted; explicit session direct/post-
shop scene handoff and observation-bound profile effects remain pending.


## Replay ending Android session handoff addendum (2026-12-08)

Read the session plan/evidence in `docs/network-coop.md` and replay ending
scene/session tests. Explicit Android direct entry and guarded automatic entry
after replay shop Start now own the original coordinated ending scene and retain
its held both-finish checkpoint. Scene/backend/generation/source guards and
Back/replacement/failure cleanup are tested. A fully verified backend entry
binding avoids repeated filesystem checks during renderer bind; page/final
boundaries retain full validation. Native ENet post-shop and controlled direct
contracts pass. Observation-bound completion/profile effects and automatic
terminal/debrief/application scheduling remain pending; no ordinary effect or
phone/package authority is implied.


## Replay completion-effect provenance addendum (2026-12-08)

Read the plan/evidence in `docs/network-coop.md`,
`network_mini_game_replay_effects.gd`, its pure tests and replay ending scene test.
Separate read-only backend inputs bind actual Ending/OTR8/application ownership
to original saved campaign/result and retained observer. Replay terminal and
original observed ticks stay distinct; missing campaign coverage grants no
inputs despite completed screens. Pure lineage, native observer and actual ENet
rejection checks pass. No comparison/profile/cache/banner/reward authority is
added; replay-specific peer comparison and verified local profile application
remain pending. Shared terminal fixtures default to their prior tick 47.


## Replay completion-effect comparison addendum (2026-12-08)

Read the OTR9 plan/evidence in `docs/network-coop.md`, replay effect protocol/
agreement/connection tests and backend explicit comparison APIs. Current local
providers are revalidated through the five-message exchange; bounded locally
matching early offers require explicit guest preparation. Held receipts retain
input/ending/application/original checkpoint without next_epoch/write authority.
Descriptor queries perform one full ending boundary then immutable derivation
and owner/observer/source rechecks; structural snapshot helpers grant no
independent authority. Queued/real ENet, startup and native observer/ending
rejection regressions pass. Verified replay local profile/cache application,
per-peer write receipts and later presentation remain pending; ordinary OT2O
writers are unchanged.


## Verified replay local profile application addendum (2026-12-08)

Read the ORP1 application plan/evidence in `docs/network-coop.md`, replay profile
executor/flow/wire and executor/connection tests. Explicit backend persistence
requires the actual current replay source and held OTR9 comparison. Maintained
native reconciled profile/cache rules are reused; both Ready precede local
writes, and per-peer receipts/ACKs gate exported completion. Bounded early Ready
creates no writer/file. Isolated real native writes/cache/ENet and unobserved
native-ending refusal regressions pass. No normal profile or automatic session
write was exercised. Completion metadata/banner publication and replay high-score/
credits continuation remain pending; legitimate local commits are not rolled
back on later peer failure.


## Replay completion metadata publication addendum (2026-12-08)

Read the publication plan/evidence in docs/network-coop.md, replay profile
executor checkpoint, backend/session explicit publication APIs and
network_mini_game_replay_publication_test.gd. Current OTR9/ORP1/file receipts gate
one-time original Completed metadata and per-peer queued banner IDs. Exact session
ending/backend/scene/source ownership retains a separate held publication receipt;
revocation hides authority without rolling back legitimate local events. Existing
notification view/fade/Ready behavior is unchanged. Isolated real native profile/
ENet controlled-positive and actual native unobserved-ending rejection plus
original notification/executor regressions pass. No automatic persistence or
publication scheduling, high-score/credits continuation, epoch/load/flight or
phone/internet authority is added. Replay high-score/credits binding is next.


## Replay high-score input ownership addendum (2026-12-08)

Read the replay high-score input plan/evidence in docs/network-coop.md,
network_mini_game_replay_high_scores.gd and its test. The detached model binds
published OTR9/ORP1 evidence to the original ending checkpoint then reuses
maintained restored ranking rules. Backend replay_high_score_inputs requires
current executor/file and ending authority and returns copied snapshots. Isolated
profile/ENet controlled-positive and original ranking regressions pass. No new
score writer, wire/scene/session handoff, credits or automatic scheduling is
implemented. Replay peer-agreed name/table/host-file ownership is next.


## Replay high-score agreement and writer addendum (2026-12-08)

Read the agreement/writer plan and evidence in docs/network-coop.md,
network_mini_game_replay_high_score_{wire,flow,connection}.gd and
network_mini_game_replay_high_score_flow_test.gd. Detached ORS1 stages reuse
original name/table readiness and both-finish semantics; exact local provider
and host-file checks gate the host-only maintained score writer and copied
snapshots/checkpoints. Queued controlled-provider tests and real isolated host
transactions pass; positive cash is synthetic structural evidence, not earned
observer/live ENet proof. Explicit gameplay routing/current provider and real
ENet tests are next, then original screen/session ownership and credits. No
live forwarding, frontend/automatic scheduling or epoch/flight authority added.


## Live replay high-score backend routing addendum (2026-12-08)

Read the live replay score plan/evidence in docs/network-coop.md, backend
prepare_replay_high_scores/replay_high_scores_for_view/replay_high_score_action/
replay_high_score_checkpoint and network_mini_game_replay_high_score_connection_test.gd.
ORS1 startup/gameplay routing, explicit current-provider ownership, bounded
verified early guest Open and cleanup are implemented. Real ENet, isolated host
file transactions and startup size bounds pass; qualifying inputs remain
controlled synthetic contracts, not earned observer evidence. No auto-publication
or scene/session activation. Next is the approved original name/table scene and
both-fade ownership, then credits; protocol completion grants no fade/epoch/
flight authority. No phone/internet or exported-package handover.


## Replay original high-score scene ownership addendum (2026-12-08)

Read the scene ownership plan/evidence in docs/network-coop.md, replay score
adapter/owner scene and network_mini_game_replay_high_score_scene_test.gd.
Detached typed original name/table reuse now binds current replay publication
and source; guarded completion waits for both original final fades/finishes.
Host keyboard names and host-only files, guest fade hold, source/release/
disconnect cleanup and original pixel/input regressions pass over real ENet
with controlled qualifying provenance. Same-process VGA is not per-phone proof.
No session transition/automatic scheduling or credits yet; explicit Android
session ending-to-score ownership is next. No epoch/flight/device/build authority.


## Android replay score session handoff addendum (2026-12-09)

Read the session plan/evidence and staging investigation in docs/network-coop.md,
network_session.gd replay score APIs and network_mini_game_replay_high_score_session_test.gd.
Explicit Android ending/publication receipts now own the typed original score
scene and retained copied both-finish checkpoint, guarded by current scene/backend/
source/generation. Live guest staging also accepts at most 64 validated original
Ready/Edit/Finish controls after Open, without creating an owner/file; explicit
preparation consumes them, duplicates do not extend deadlines and cleanup clears
all retained inputs. Real ENet typed scene/session, host files, original fade and
bounded-queue regressions pass with controlled provenance; no earned observer or
physical-phone proof is claimed. Next is replay credits/post-score routing.
No automatic comparison/profile/publication/score entry scheduling, credits,
epoch/flight or exported-package authority added.


## Replay post-score credits route/agreement addendum (2026-12-09)

Read the route/agreement plan/evidence in docs/network-coop.md,
network_mini_game_replay_post_scores.gd, network_mini_game_replay_credits_protocol.gd
and network_mini_game_replay_credits_test.gd. Current replay input/score receipts
bind original credits eligibility and shared descriptor to explicit replay
lineage. ORC1 backend/startup routing reuses original Ready/host skip/both-finish
agreement with a bounded verified early Ready and safe source-revocation owner
checks. Actual ENet isolated controlled-wrap, startup and original frame/fade
regressions pass. No replay credits scene/session handoff or automatic scheduling,
reward/epoch/flight/device/build authority yet. Original replay credits scene
ownership then guarded score-to-credits session routing are next.


## Original replay credits scene ownership addendum (2026-12-09)

Read the original replay credits scene plan/evidence in docs/network-coop.md,
network_mini_game_replay_credits_owner.gd/tscn and its scene test. The typed owner
uses original rendering/input/fades through virtual hooks, binds one current
replay post-score route and exposes copied scene completion only after local fade
and both backend finish receipts. Actual ENet host skip/guest held fade, original
frame regressions, release/noneligible/source/disconnect cleanup pass with controlled
wrap provenance. No naturally earned observer or per-phone visual proof. Guarded
session score-to-credits/no-credits handoff is next; no automatic scheduling,
reward/epoch/flight or device/build authority added.


## Replay session credits/no-credits handoff addendum (2026-12-09)

Read the session handoff plan/evidence in docs/network-coop.md, network_session.gd
begin_replay_post_scores/replay_session_post_score_checkpoint and
network_mini_game_replay_credits_session_test.gd. Explicit Android routing consumes
current scene-owned score receipts; no-credits retains the original score scene,
credits owns the typed original view and both-fade checkpoint. Scene/backend/
source/generation guards, exact-once retry, stale callbacks and Back/disconnect/
stop cleanup pass over actual ENet with controlled score/wrap provenance. Previous
score session regressions pass; no naturally earned observer or per-phone proof.
Replay reward/next-episode continuation is next. No automatic scheduling, new
reward effect, epoch/flight or device/exported-package authority added.


## Replay reward provenance/proposal addendum (2026-12-09)

Read the reward audit/plan/evidence in docs/network-coop.md,
network_mini_game_replay_reward.gd and network_mini_game_replay_reward_test.gd.
Detached reward context validates replay application/state plus current score/
profile/credits lineage; a shared prerequisite separates common proposal identity
from local peer receipts. Supplied-roll outcomes reuse the approved maintained
original equipment rule without entropy draws or live application. Read-only
backend replay_reward_context refuses missing actual application/installed state.
Native-derived controlled/synthetic-wrap proposals and original reward regressions
pass; no new frozen c-final/earned observer proof. Replay-specific peer reward
agreement is next, then session binding/next-episode continuation. No new actual
reward draw/application, wire, profile, epoch/flight or device/build authority.


## Replay reward peer agreement addendum (2026-12-09)

Read the reward peer agreement plan/evidence in docs/network-coop.md,
network_mini_game_replay_reward_agreement.gd, replay reward protocol and agreement
test. ORR1/backend explicit preparation captures independent current local sources,
compares a common outcome and retains one host wrap choice using maintained unbiased
Crypto selection; guest/non-wrap draw nothing. Bounded verified early offer waits
for explicit guest preparation; source/send/context/timeout guards and cleanup are
tested over queued/actual ENet controlled contexts. Copied results/checkpoints stay
held; no live application/observer/UI proof or equipment/profile mutation. Session
post-score binding then next-episode continuation are next. No new frontend,
epoch/flight or device/build authority added.


## Session replay reward binding addendum (2026-12-09)

Read the session reward binding plan/evidence in docs/network-coop.md,
network_session.gd prepare_replay_session_reward/replay_session_reward_checkpoint
and network_mini_game_replay_reward_session_test.gd. Explicit Android preparation
requires current actual post-score scene/fade receipts and exact local reward
provenance. Deferred backend observation captures scene/backend/generation and
retains copied current agreement/outcome only; no frame hashing, reroll or scene
transition. Actual ENet/typed scene and earlier credits-session regressions pass
with controlled application/wrap evidence, not earned observer or physical-phone
proof. Replay next-episode proposal is next; no live reward/profile application,
automatic scheduling, epoch/flight or device/build authority added.


## Replay next-episode proposal addendum (2026-12-09)

Read the proposal audit/plan/evidence in docs/network-coop.md,
network_mini_game_replay_next_episode.gd and its pure/session tests. Supplied-seed
replay proposal reuses the unchanged maintained native projector through equivalent
canonical reward data and attaches shared replay lineage. Read-only backend and
current held-reward session previews revalidate source/result and copy output;
no seed draw, settings application or scene/load authority. All reward rolls,
actual native inputs/entry, peer-local receipt independence and ENet/session preview
guards pass with controlled application/observer provenance. Replay next-episode
peer seed/plan agreement is next, then original announcement/entry/loading. No
new epoch/flight, device/build or frozen-reference parity authority added.

## Replay next-episode seed/plan agreement addendum (2026-12-09)

Read the seed/plan agreement plan/evidence in docs/network-coop.md,
network_mini_game_replay_next_episode_agreement.gd, its ORJ1 protocol and agreement
test. Explicit backend preparation retains one host Crypto seed and independently
projects a common native plan from current local reward agreement evidence.
Bounded verified early offer waits for explicit guest preparation; source/send/
context/receipt/timeout guards and copied held checkpoints pass queued/actual ENet
checks. Five new plus eleven maintained regressions pass, with controlled reward/
application/observer provenance, not earned campaign/phone proof. Current session
binding is next, then approved original announcement/entry/loading; no settings,
profile, scene, epoch/flight or device/build authority added.

## Replay session next-episode agreement binding addendum (2026-12-09)

Read the session next-episode binding plan/evidence in docs/network-coop.md,
network_session.gd prepare_replay_session_next_episode/checkpoint and
network_mini_game_replay_next_episode_binding_test.gd. Explicit Android preparation
binds current held reward, scene/backend/generation and exact local agreement.
Deferred observation independently validates native plan and retains a copied held
checkpoint only. Two new actual ENet/typed-scene cases and three reward-session
regressions pass with controlled application/observer provenance. Public reads hide
stale source/ownership; retries retain one host seed; stop/late callbacks are guarded.
Validation is expensive in this harness: measure responsiveness before automatic
scheduling; production agreement timeout remains unchanged. Next is approved
original announcement ownership, then entry/loading. No scene/settings/profile,
epoch/flight or device/build authority added.

## Replay announcement control ownership addendum (2026-12-09)

Read the replay announcement control plan/evidence in docs/network-coop.md,
network_mini_game_replay_announcement_connection.gd, its ORA1 protocol and
network_mini_game_replay_announcement_test.gd. Independent current local reward/
next-plan receipts bind maintained original announcement controls. Explicit backend
preparation consumes bounded verified early READY; one shared page uses host advance
and both-finish receipts. Four new queued/native/ENet cases plus nine announcement/
startup regressions pass with controlled replay provenance; actual replay scene/
fade and phone performance proof remain pending. Stop/source guards and held copied
receipt add no settings/profile/epoch/load authority. Next attach the approved
original scene to the current session held plan, then entry/loading.

## Replay original announcement scene/session handoff addendum (2026-12-09)

Read the original announcement handoff plan/evidence in docs/network-coop.md,
network_mini_game_replay_announcement_owner.gd, its typed scene,
network_session.gd begin_replay_announcement/replay_session_announcement_checkpoint
and network_mini_game_replay_announcement_scene_test.gd. Explicit Android handoff
captures current held plan/source before releasing prior owners; original both-phone
host-advance view and both actual fades gate a copied held receipt. Four new actual
ENet/typed-scene cases plus two session binding regressions pass. Prior held plan/
owner contracts are supplied fixtures, not earned whole-campaign traversal. Source/
scene/backend/generation, Back/focus/disconnect/factory/stop cleanup are guarded.
Validation cost and timing still need investigation; production deadlines unchanged.
Next is source-bound entry/loading, then automatic orchestration/device validation.
No live settings/profile/equipment, epoch/runner/load authority added.

## Replay receipt-gated episode entry ledger addendum (2026-12-09)

Read the replay entry ledger plan/evidence in docs/network-coop.md,
network_mini_game_replay_episode_entry.gd, backend replay_episode_entry_preview and
network_mini_game_replay_episode_entry_test.gd. Full current reward/next agreement
and both-finish announcement bind read-only native-validated held routing. Restored
entry rules are shared through an internal domain helper with unchanged public
restored behavior. Replay local receipts differ, common destination remains shared;
requests stay empty. Four new plus eleven distinct restored/announcement regressions
pass (19 executions due four inherited repeats), with controlled provenance/forced
script fixtures explicitly limited. No live scene/settings/profile/epoch/runner/load
authority. Next owned entry story/shop/direct-level consumption and loading/adoption;
performance, earned campaign and device/internet validation still pending.

## Owned replay entry-story control addendum (2026-12-09)

Read the entry-story control plan/evidence in docs/network-coop.md,
network_mini_game_replay_entry_story_connection.gd, ORI1 protocol and
network_mini_game_replay_entry_story_test.gd. Explicit backend preparation freezes
full current source/announcement/context/background; maintained original page
agreement and both-finish receipt advance only a held destination. Bounded early
first READY waits for explicit captured-background validation. Five new controlled
native/ENet cases plus eleven restored/startup regressions pass, without a live
replay entry view or earned traversal claim. These fixtures must pin/restore Capture
rng-seed: wall-clock default high-score tables can otherwise differ between peers.
Timer-only polling, source/context/send/timeout/packet/stop guards add no frontend,
settings/profile/epoch/runner/load authority. Next original entry-story view/session
handoff, then shop/direct-level loading/adoption; device/performance proof pending.

## Replay original entry-story view/session handoff addendum (2026-12-09)

Read the original entry-story handoff plan/evidence in docs/network-coop.md,
network_mini_game_replay_entry_story_owner.gd/typed scene, network_session.gd
begin_replay_entry_story/replay_session_entry_story_checkpoint and
network_mini_game_replay_entry_story_scene_test.gd. Explicit Android handoff captures
current announcement/source/context before release; inherited original both-phone
host-advance story and both actual fades gate copied held destination. Four new
actual ENet/typed-scene cases and twelve control/restored regressions pass. Prior
announcement authority and synthetic native scripts are fixtures; host pixel
comparison is serialized because in-process VGA is shared, not phone-isolation proof.
Source/context/scene/backend/generation, stale callback/factory/Back/focus/disconnect/
stop guards add no settings/profile/epoch/runner/load authority. Next held original
shop/direct-level routing/loading/adoption; automatic/earned/device/performance
validation remains pending.

## Replay episode shop/Start derivation addendum (2026-12-11)

Read the completion assessment and replay shop derivation plan/evidence in
docs/network-coop.md, network_mini_game_replay_episode_shop.gd and its test.
Read-only native-validated menu/Start proposals preserve saved values/original map
policy and share common identity despite local entry receipts. Internal restored
data/projector helpers retain their public guards. Four new native/controlled ENet
cases plus seven restored regressions pass; no live replay shop/Start agreement or
loading is claimed. Current co-op remains LAN-source prototype; internet services,
automatic/end-to-end campaign acceptance and physical-device/release proof remain.
Next peer Start agreement/original shop handoff, then loading/adoption. No new
frontend/settings/profile/epoch/runner/load authority added.

## Replay shop Start peer agreement addendum (2026-12-11)

Read the current completion assessment and replay Start agreement plan/evidence in
docs/network-coop.md, network_mini_game_replay_episode_shop_agreement.gd, ORK1 codec
and its agreement test. Full local evidence/native candidate binds maintained
actual-send offer/ack/commit barriers; early host offer waits for explicit guest
preparation with source/candidate/deadline guards. Four new queued/native/ENet cases
plus eleven restored/startup regressions pass. Timer-only poll and guarded copied
result/local receipt grant no menu/settings/profile/epoch/runner/load authority.
Older replay-shop path remains separate. Prior entry contracts are supplied; no
live replay shop or earned/device proof. Next approved original shop session handoff,
then post-Start routing/loading/adoption; internet/end-to-end milestones remain.


## Replay episode original shop session handoff addendum (2026-12-11)

Read the current completion assessment and original replay shop session handoff
plan/evidence in docs/network-coop.md, network_session.gd
begin_replay_episode_shop/replay_session_episode_shop_checkpoint and
network_mini_game_replay_episode_shop_scene_test.gd. Explicit Android source-bound
entry reuses the approved original host Arcade/Options and guest lobby. Host Start
begins ORK1 timing; verified early Offer wakes deferred explicit guest preparation.
Idle browsing has no Start owner/deadline; frame checks remain native/hash-free.
Matched copied session receipt stays held in lobby. Four new scene/ENet cases plus
nineteen existing shop/startup/agreement cases pass, with supplied prior receipts
and placeholder guest lobby/Options, not naturally earned/device proof. Next is
post-Start route ownership/loading/adoption; automatic/end-to-end/internet and
release acceptance remain pending. New handoff grants no native/epoch/load authority.


## Replay post-Start route ledger addendum (2026-12-11)

Read the replay post-Start ledger plan/evidence in docs/network-coop.md,
network_mini_game_replay_episode_after_shop.gd, its test, and backend
replay_episode_after_shop_preview/replay_episode_after_shop APIs. Genuine native
Start comparison and exact local ORK1 receipt bind shared entry normalization and
copied replay provenance. Actual backend commitment gates held story/level/blocked
classification; no supplied story receipt or ordinary request/loader authority.
The restored public after-shop derive retains strict domains via an internal shared
helper. Four new native/data/ENet cases plus ten restored/ORK1 regressions pass.
Fixtures supply prior campaign authority; no earned/device proof. Next original
post-shop story controls/view, then receipt-gated loading/adoption; automatic,
end-to-end/internet and release acceptance remain pending. Canonical fixtures must
use string dictionary keys; newly added dot-syntax keys can become StringName and
are correctly refused by canonical hashing.


## Replay post-shop story coordination addendum (2026-12-11)

Read the replay post-shop story coordination plan/evidence in docs/network-coop.md,
network_mini_game_replay_after_shop_story_connection.gd, ORT1 protocol and its test.
Backend explicit prepare binds actual matched ORK1/local evidence and native story
to frozen captured background and inherited entry-story final context. Separate
page readiness/host advance/both-finish controls expose copied held routes only;
first READY waits boundedly for explicit preparation and cannot allocate authority.
Source/native/context/packet/deadline/send/stop guards retain original domains and
timer-only poll. Four new queued/ENet cases plus ten restored/startup regressions
pass, including actual ORK1 followed by ORT1 and original warning-colour inheritance.
Prior campaign/entry receipts/scripts are fixtures; no replay story view/fade or
earned/device proof. Next original post-shop view/session handoff under existing
both-phone/host-advance approval, then loading/adoption; automatic/end-to-end,
internet and release acceptance remain pending. No native/epoch/load authority.


## Replay original post-shop story view/session handoff addendum (2026-12-11)

Read the current completion assessment and post-shop story handoff plan/evidence in
docs/network-coop.md, typed network_mini_game_replay_after_shop_story_owner.gd/scene,
network_session.gd begin_replay_after_shop_story/replay_session_after_shop_story_checkpoint
and network_mini_game_replay_after_shop_story_scene_test.gd. Explicit Android entry
consumes a current held shop Start checkpoint, retains full source/backend/generation
and frozen inherited context, reuses original both-phone/host-advance/fade behavior,
and holds a copied sealed destination only after both actual fades/ORT1 receipt.
Source/owner/callback/factory/Back/focus/disconnect/stop guards grant no load authority.
Shop session checkpoint now seals compact component identities while retaining full
proof privately (full embedded proof exceeded canonical depth); global hashing limits
unchanged. Four new typed-view/ENet cases plus fourteen shop/entry/restored regressions
pass. Prior campaign/session receipts are fixtures; host pixels serialized because
VGA is shared, not independent phone/earned-flow proof. Next receipt-gated loading/
adoption, then automatic/end-to-end/device/internet and release acceptance.


## Replay episode load manifest addendum (2026-12-11)

Read the replay episode load manifest plan/evidence in docs/network-coop.md,
network_mini_game_replay_episode_load.gd, its test and backend
replay_episode_load_manifest. This is distinct from the older mini-game replay
preparation/load path. Genuine native entry/Start/after-shop receipts bind separate
replay request/load domains, exact saved values/scripts/presentation/history and
current source identity/configuration. Normalize only local proof lineage to one
shared manifest; grammar/seals alone grant no authority. Restored public grammar
stays strict through shared internal helpers. Four new intent/native/ENet cases
plus seven restored-load regressions pass, including actual ORK1/ORT1 and source
content capture. Restored agreement tests now wait on the existing completion hint,
then fully validate receipts/drift; production deadlines unchanged. Prior campaign/
script contracts remain fixtures. Next detached native target preparation, then
peer load agreement/adoption; no replay episode target runner/load/adoption or
phone/internet/release acceptance is claimed by this manifest-only step.


## Replay episode native loading/adoption addendum (2026-12-14)

Read the current completion assessment and native loading/agreement/adoption plan
and evidence in docs/network-coop.md, network_mini_game_replay_episode_preparation.gd,
network_mini_game_replay_episode_load_protocol.gd, backend replay_episode_level/load
and adopt_replay_episode APIs, and the new replay episode preparation/adoption tests.
Separate strict replay preparation reuses the approved native continuation loader;
ORL1 compares independently prepared target digests with explicit local preparation,
no remote target creation and unchanged deadlines. Current native/source/receipt
checks precede one-time consume and atomic runner/context/history/fresh-observer swap;
view borrows block adoption and both new views must Ready before ticks. Pending
notifications survive; source/target drift and malformed future Ready fail closed.
Seven new cases plus nine restored preparation/adoption regressions pass (16 total).
Prior campaign authority is supplied, not an earned full journey; heavy source/content
checks require normal transport turns between in-process fixture preparations. No
frontend/automatic session handoff, APK/device/internet/exported acceptance claimed.
Next consume actual held session view checkpoints and enter the existing original
player view through these explicit APIs, then automatic and earned acceptance work.


## Replay session loading/player handoff addendum (2026-12-14)

Read the current completion assessment and replay session loading evidence in
[docs/network-coop.md](docs/network-coop.md), network_session.gd replay player APIs,
backend replay_episode_load_snapshot, network_mini_game_replay_episode_view_load.gd,
network_mini_game_replay_episode_view_protocol.gd and
network_mini_game_replay_episode_load_agreement.gd. Actual held session checkpoints
now schedule explicit target preparation, send-accounted ORV1 readiness, ORL1 load
agreement/adoption and the original player entry fade/both-Ready barrier. Full private
source/receipt/view/backend/generation/fade ownership is checked; remote readiness
cannot allocate a target. Shared transport flush and campaign-only ENet loading grace
protect synchronous verification; defaults resume after both new views Ready. Replay
load progress/absolute bounds differ from ordinary/restored agreement; see source docs.
New replay_episode_scene/view_load tests plus existing LAN/startup/restored/story/
gameplay/manifest regressions pass (36 distinct cases); final timer cleanup reran the
four focused cases. Prior authority is supplied; shared-VGA source tests are not an
earned uninterrupted journey, performance, phone, APK or internet proof. Broader
automatic replay campaign orchestration and acceptance remain; this supersedes the
prior addendum's pending session handoff. No simulation/RNG changes.

## Automatic replay continuation (2026-12-14)

After explicit replay completion publication, network_session.gd now schedules
high scores, optional credits, reward and plan agreement, announcement, story,
Arcade and player loading from the current owner. See network_mini_game_replay_transition_test.gd
and the automatic continuation evidence in docs/network-coop.md for 22 passing
cases and a synchronous loading overrun. Earlier completion orchestration,
uninterrupted campaign, device and internet acceptance remain pending.

## Automatic replay completion (2026-12-14)

The current verified replay ending now schedules comparison, local profile
application, metadata publication and peer confirmation before original scores.
Both clients need the extended ORP1 published message. See network_session.gd,
network_gameplay_connection.gd, network_mini_game_replay_profile_flow.gd,
network_mini_game_replay_completion_session_test.gd and the latest evidence
in docs/network-coop.md. Missing observation history holds the ending.
22 distinct targeted cases passed. An earned uninterrupted campaign, loading
performance, physical devices and internet validation remain open.

## Replay load validation performance (2026-12-14)

See docs/network-coop.md for the before/after measurements, replay shop
project_start and agreement current_start, post-shop story receipt checks and
network_mini_game_replay_episode_load_test.gd. The post-shop fixture now runs
18 campaign projections per manifest instead of 108. The shared-process story
handoff stayed below the existing deadline in this run. Loading remains slow.
24 distinct targeted cases passed. Independent processes and phone performance
remain unverified.
