# Two-phone co-op: connection screen and implementation stages

## Completion assessment (2026-12-14)

The original internet two-phone co-op goal is **not nearly complete**. There is a
substantial source-tested LAN foundation, but no two-phone/internet acceptance yet.

- **LAN foundation:** ENet connection/startup, deterministic flight/input/pacing,
  pause and supported ordinary campaign/UI transitions are implemented in source.
  This is a prototype, not a verified Android release.
- **Campaign integration tail:** optional mini-game/replay continuation now reaches
  an explicitly owned original entry-story view/session checkpoint (826887b).
  Replay shop/default Start derivation and backend peer agreement are source-tested;
  explicit original host-shop/guest-wait handoff now holds an agreed Start checkpoint;
  the read-only post-Start ledger and ORT1 story coordination are source-tested.
  The original post-shop story view/session checkpoint is now source-tested.
  Native-validated replay load manifests, independent target preparation, ORL1 peer
  load agreement and explicit fresh-runner/history/observer adoption are source-tested.
  Session checkpoint consumption now automatically prepares, compares and adopts the
  target into the original player view, including post-shop story/fade completion.
  Automatic session routing now starts at the verified replay ending and includes
  comparison, local profile application and peer-confirmed publication.
  Many tail tests supply controlled prior-stage contracts;
  passing them is not proof of an uninterrupted naturally earned campaign run.
- **Internet milestone:** current transport is ENet/manual address. Native internet
  transport, signaling/rooms, NAT traversal and relay fallback remain unimplemented.
  No dedicated game-simulation server is planned; signaling/relay services are still
  operating dependencies for the planned internet design.
- **Acceptance/release:** independent-process multi-level/long/adverse-network and
  lifecycle journeys, performance measurements, physical Android phones, actual
  separate-network direct/relay sessions and exported-package checks remain pending.

Next implementation boundary: exercise an uninterrupted earned campaign through the
mini-game, replay and subsequent flight, including verified observation history.
Measure remaining content verification and target preparation costs in separate processes. End-to-end LAN
and internet acceptance remain separate milestones from the individual source tests.
Detailed dated plans/evidence below distinguish implemented and held-only stages.

## Prototype checkpoint (2026-11-30; historical detail)

**The source now includes an Android-only LAN co-op prototype with supported
level continuation. It has
not been verified on two phones.** New Game > Modem/Network Game opens a LAN
setup lobby. It has Host Game, Join Game and Back,
using the original picture-2 backdrop, bitmap fonts, palette and menu engine.
Android activates the wider invisible row targets on release; dragging off
cancels. Desktop mouse, keyboard and controller navigation remain available.
All text is localized in the six game languages.

The host Episode and Difficulty checkpoints are implemented and approved: while hosting,
Join Game becomes **Choose Episode**. It reuses the original Episode screen and
then opens the original Difficulty and two-player Arcade Game Menu screens.
Start records host intent and returns to the same live lobby with both choices
shown. It does not launch gameplay. Back preserves the host connection;
leaving the lobby stops it and clears both choices. No campaign save is written;
the host's original Options screen may save local audio preferences. Options
is approved along with the preceding host screens. The shared lobby Ready check
is also approved: both confirm the agreed configuration and only the host can
Start. The player-menu handoff now opens the original full two-player view,
finishes the original entry fade and waits for both views before advancing.
Assigned Android touch/tilt input and session-owned effects/pacing drive the
prototype clock. Source tests cover both roles at Normal/Turbo, matching 60
per-tick diagnostics, Back/focus exit and clock restoration. Either phone now
requests synchronized Pause using Back or the original touch pause target.
The host operates the original Pause menu; the guest sees PAUSED. Host-local
Music/Sound, Return and Quit work; negotiated settings and unsupported rows stay
dim. Host Return resumes both; guest Back while paused leaves. Focus loss,
disconnect closes this prototype session and returns to the lobby. On agreed
level completion, surviving players now see the original two-player debrief and
Statistics on both views, with host-only advancement. Both final fades finish
before agreeing a supported shop/direct-level continuation. The host reuses the
original Arcade menu while the guest waits, then both load/compare and adopt a
fresh level in a new epoch before their next views become ready. Normal all-dead
results exit after agreement without a successful debrief. Original story and
ending score/hint screens are implemented on both views with host advance.
The approved black-frame handoff now waits for verified episode-effect receipts,
publishes each phone's Completed names/pending awards once, then opens the original
host-operated high-score sequence; score names/tables save only on the host.
Eligible endings now route through original credits on both phones, with host
skip and both final fades/receipts before a held post-credits checkpoint.
The backend now supports a retained agreed wrap-reward outcome; automatic reward
application, next-episode adoption, autosave/retry routes,
naturally won multi-level/bonus-death and independent-process lifecycle journeys,
physical phone verification and internet integration remain unfinished. The final
post-high-score checkpoint stays held. Unsupported routes exit explicitly. Desktop networking remains a
diagnostic transport/backend profile, not a shipped desktop input profile.
The Windows shutdown access violation was traced to retained native audio bus
effects and fixed through owner-exit cleanup; see the
[shutdown evidence and regression command](testing.md#windows-shutdown-crash-investigation-2026-11-26).
No new APK or playable build has been handed over.

The maintainer approved this first screen on 2026-11-24 ("looks good, continue")
and required the entire implementation plan to be documented before more code.
That is visual approval, not a two-phone gameplay test. Do not interpret a successful connection as playable co-op,
simulation synchronization, matching mods, or Android device validation.
The screen now labels this as a first-level LAN test.

## Remaining work after synchronized Pause (2026-11-25)

The following work remains in addition to physical-device testing, in this order:

1. **Level completion and progression (started).** Both phones show the original
   two-player debrief/Statistics; the host advances and the guest waits (chosen
   by the maintainer on 2026-11-25). Follow with the already approved host-operated
   original Arcade menu. Preserve both players' money, earned equipment, lives,
   survivor state, difficulty adjustment and campaign-script routing. Cover
   ordinary/bonus/secret levels, game over/retry and episode endings. Two-player
   Arcade has no purchases. Each next level requires a fresh agreed input epoch
   and load/view-ready barrier. Work on one frontend screen per review.
2. **Internet bootstrap.** Implement the documented peer connection flow beyond
   literal LAN addresses, including signaling/NAT traversal and relay fallback
   where direct mobile-network connections fail. No dedicated game simulation
   server is required. Do not label the current LAN prototype internet-ready.
3. **Failure handling and lifecycle.** Complete timeouts, disconnects and clean
   exits at every transition; retain the fixed native-audio shutdown regression
   checks and expand independent-process transition coverage.
4. **Automated network verification.** Add separate-process, extended-session,
   multi-level and adverse-network journeys. Check resulting state and files,
   including no accidental local campaign/profile writes. Matching pictures
   alone do not prove progression or preserved equipment.
5. **Packaging.** Run the exported Linux package journeys and smoke gate when
   WSL/Linux is available; verify Android identity/native-library/assets packaging
   before handing over an APK. Internal source tests are not package validation.

### Level-completion implementation plan

1. Audit the original local completion path and native carry/load APIs before
   changing network behavior. Extract a detached, read-only result record at the
   final fully presented tick, including both players and the existing carry
   payload. Verify extraction does not change core diagnostics/RNG or Game.
2. Add bounded, role/epoch-bound result agreement separate from pause controls.
   Stop capture/stepping at natural completion; compare the exact final tick,
   complete diagnostic and canonical result digest before showing debrief.
   Tolerate valid duplicates/stale epochs and fail closed on conflicts/timeouts.
3. Reuse the original debrief and detailed Statistics renderer with explicit
   session inputs instead of assigning Game's local campaign globals. Both show
   the agreed result; host continuation controls the shared transition. Keep the
   original fonts, animation, two-player cash rows, artwork and touch footer.
   Define presentation-only elapsed time consistently without changing ticks.
4. Audit and implement a session-owned campaign cursor using existing script,
   difficulty and carried-state rules. Preserve secret/bonus branches and
   survivor/game-over behavior. Never loosen initial-start validation to accept
   arbitrary client-proposed progression or write local saves as a side effect.
   If carry/loading equivalence remains uncertain, explain the evidence and
   obtain express mechanics approval before implementing that adaptation.
5. Bind the original host Arcade menu to the agreed continuation, keep the guest
   waiting, validate the resulting next-level configuration/carry on both peers,
   prepare fresh owned simulations and cross the load/view barriers. Dispose old
   views before freeing their borrowed native nodes. Do not reset an active
   simulation or reuse old input packets across levels.
6. Test natural completions, duplicate/reordered controls, mismatched results,
   disconnect during debrief/loading, host-only advance, preserved carry/cash,
   special routes, retry/episode end and repeated level transitions. Compare to
   existing local rules and verify ordinary local debrief/campaign behavior.
   Record screen captures, process exit codes and unavailable checks explicitly.

## Check the first screen

Use two instances of the current source project on the same LAN, or two phones
with an APK built from this checkout. An older APK does not contain this screen.

1. Connect both devices to the same Wi-Fi or a phone hotspot. Guest Wi-Fi/client
   isolation may prevent devices from reaching each other.
2. Open New Game > Modem/Network Game on both devices.
3. Choose Host Game on one. Its local IPv4 addresses appear below the status.
   Use the address belonging to the shared Wi-Fi/hotspot network; a device with
   VPN or other adapters may have multiple addresses.
4. Choose Join Game on the other. Type the host's IP address, then press Enter
   on the keyboard. Android opens the system keyboard; the address stays near
   the top of the original screen. Tapping the address opens the keyboard again.
   Escape/controller Back cancels editing; tapping outside the address also
   cancels. Addresses are literal IPv4/IPv6, without a port or hostname.
5. Both screens should report connected.
   Disconnect, Stop Hosting or Back releases the connection. Back returns to
   Players. Suspending the Android application also closes the connection.

For the host Episode checkpoint, Host Game first, then Choose Episode. Choose
an available episode, then Difficulty, or Back; the connection remains open.
Reopening the screens restores selected rows. The host may make this preparation
choice before a guest connects. Arcade Start requests a configuration proposal
once a compatible guest is present. Both peers then validate/freeze content,
compare prepared simulations and explicitly confirm Ready. Host Start activates
the backend at tick zero, then opens the first-level player view on Android.
Both entry fades must finish and both views must acknowledge readiness before
either simulation advances. Hold a playfield finger to steer/fire (or use the
saved tilt option). Back closes the prototype session; synchronized pause and
later-level progression are not available yet. Accepted choices require
cancelling the session to change them. These are source-flow instructions,
not a claim of completed two-phone verification or an available new APK.

The LAN transport uses UDP port **26635**, one guest, and a reliable ENet hello
containing a lobby protocol version and application version. Socket creation,
bad addresses, connection/handshake timeout, disconnect and incompatible hello
errors are shown on the same screen. It does not use Godot scene/RPC replication,
deserialize objects, write player files, or change the simulation.

The hello is only a connection-protocol check. The application's release version
is not a source/content fingerprint; gameplay must not start on its evidence.
There is no discovery, room code, NAT traversal, relay or internet service yet.

## Complete implementation plan

Recorded **before further implementation on 2026-11-24**. This is the execution
plan and progress ledger for the entire requested feature, through working
internet co-op. Update it when implementation evidence changes a decision;
do not silently reduce the objective to a connection demo or LAN-only game.
Stages may share internal code, but their exit criteria remain separate.

### Target behavior and boundaries

- Two Android phones each display the game and control one original co-op ship.
  One phone creates the session, owns configuration/progression, and occupies
  player 1; the joining phone occupies player 2. Both run the Rust simulation.
- First playable milestone: a complete original two-player Arcade level over
  Wi-Fi/hotspot, then Arcade campaign progression and two-player Endless.
  Network co-op uses the existing two-player modes and their equipment/economy;
  it does not invent a two-player version of one-player Full Game rules.
- Final milestone: the same session works across separate internet connections,
  with direct traffic where possible and TURN fallback where necessary. No
  dedicated simulation/game server. Signaling and relay infrastructure are
  still required for dependable connectivity; do not label that server-free.
- Preserve local desktop play, keyboard/mouse/gamepads, Android touch/tilt,
  original linked-ship behavior, and the original game mechanics. Desktop peers
  are useful test clients; cross-platform compatibility is a tested capability,
  not something inferred from the presence of networking code.
- No account system, public matchmaking, spectators, voice chat, host migration,
  mid-level joining, automatic mod downloads or arbitrary remote file writes.
  Reconnection initially returns to a lobby/restart flow, not speculative resume.
  Rollback/prediction is deferred until measured latency justifies a separately
  reviewed design. LAN discovery is optional after manual-IP LAN play works.
- No commits without a fresh express request. No paid service signup or public
  service deployment is implied by implementing the feature. Prepare service
  code/configuration and local verification first; request any missing hosting
  choices/credentials only when needed for a concrete deployment.

### Architecture and ownership

| Component | Responsibility | Existing implementation to inspect |
|---|---|---|
| Transport adapters | Reliable connection/control traffic; bounded input packets; lifecycle events; direct/relayed route reporting | `lan_lobby.gd`, ENet; later native WebRTC data channels |
| Protocol and session coordinator | Versioned schema, peer roles, session epoch, compatibility, start barriers, timeouts and disconnect state | New transport-independent GDScript modules and session tests |
| Input frame buffer | Per-tick complete input frames for both players; bounded storage; duplicates/order validation; no prediction | New pure GDScript module, exercised without Godot scenes |
| Rust simulation bridge | Apply each player's exact digital/mouse/analog inputs; expose consistent state fingerprints | `tyrian-godot`, `tyrian-sim`; original mouse/device semantics need audit |
| Level integration | Sample local controls, submit future frames, step only complete ticks, display/audio once per executed tick | `level.gd`, `touch_flight.gd`, tilt/weapon controls, `level_hotkeys.gd` |
| Progression integration | Ordered host-owned choices and common resulting configuration at each scene boundary | `game.gd`, `new_game.gd`, `shop.gd`, debrief and Endless session scripts |
| Internet bootstrap | Room creation/join, expiring signaling sessions, STUN/TURN configuration, short-lived relay credentials | New local-testable signaling service and deployment documentation |

The LAN adapter must remain usable while internet integration is developed.
Transport replacement must not redefine tick numbering, player roles or inputs.
Use explicit bounded data messages, not scene/RPC replication or object
deserialization. Keep gameplay in Rust and network/session coordination outside
the simulation. New game-state hashing must be independent of presentation.

### Stage 0 — Document and preserve the baseline

- [x] Record this complete plan before further code implementation.
- [x] Record approval of the first screen and retain its existing tests/captures.
- [ ] Keep a ledger of each later stage's actual tests, remaining gaps and any
  required decisions. Existing uncommitted networking work belongs to this task;
  preserve unrelated changes if they appear during the work.

### Stage 1 — First connection screen (implemented; visually approved)

- [x] Original-style Host/Join/Back screen, Android release targets, original
  desktop navigation, localized errors and visible address entry/cursor.
- [x] One-guest LAN connection, bounded version hello, timeouts, cleanup and
  Android network permission. Automated real localhost ENet tests pass.
- [ ] Validate this on two Android devices as part of the phone milestone.

Exit evidence so far: 29 networking/Players/New Game tests passed; localization,
glyph, width, GDScript lint and framebuffer captures checked. No phone build
was delivered and no Android two-device test was claimed. The existing
`new_game.gd` gdformat failure also occurs on its HEAD baseline.

### Stage 2 — Define the shared protocol and buffered inputs

1. Define separate lobby-connection and gameplay protocol versions. Give every
   session and level a host-generated identity/epoch so stale packets cannot
   enter a replacement run. Require explicit player roles and message senders.
2. Define strict messages for compatibility/configuration, ready/start,
   tick inputs, state checks, pause/resume, progression and session termination.
   Include size/type/range limits; reject unknown fields/types, non-integral
   tick values, conflicting duplicates and out-of-window inputs. Disable object
   deserialization and cap both queued frames and work performed per poll.
3. Implement a transport-independent frame buffer: each player supplies one
   complete input frame per tick; only consume the next tick when both exist.
   Repeated identical frames are harmless; conflicting repeats fail the session.
   Out-of-order packets may fill future slots but never skip or repeat a tick.
4. Store digital masks, mouse buttons/deltas, analog axes and any simulation
   one-shot flags explicitly. Audit their actual bridge ranges before freezing
   the wire schema. Do not encode touch target screen coordinates as simulation
   state or reduce touch movement to approximate digital/analog movement.
5. Start with a small common input delay negotiated before a level. Prefill only
   the agreed neutral startup ticks. Each peer samples once per scheduled input
   tick; a stalled simulation must not resubmit different inputs for that tick.
   Tune the delay from measured RTT/jitter at later milestones, with a cap and
   a clear latency limit. Do not advertise a guessed value as phone-tested.

Exit: pure protocol/buffer tests cover order, delay/prefill, duplicate/conflict,
stale epoch, invalid/malformed data, bounds, empty waits and bounded retention.
These primitives alone do not enable gameplay or justify enabling Start.

### Stage 3 — Audit and preserve player-specific input semantics

1. Read current Android gameplay-preservation policy, parity/divergence sources,
   player movement/linking code and bridge setters. Inspect `c-final` where
   current code/documentation cannot establish the original behavior.
2. Trace digital, mouse, analog, fire/mode/sidekick/special inputs for both
   existing co-op players. Identify the shared mouse state and original player
   device assignments, special ownership, linked-ship behavior and edge flags.
3. Write down the smallest player-specific routing change and its equivalence
   evidence. If mechanics equivalence remains uncertain, present findings and
   obtain express approval before implementing the affected change (AGENTS.md).
4. Implement per-player input delivery with existing clamps, inertia, speed
   limits and action semantics. Leave the original local APIs/defaults intact.
   Each phone's touch/tilt and weapon controls target its assigned ship.
5. Verify equivalent old/new input paths tick for tick for each supported
   device assignment, both player roles, diagonal movement, boundaries, held
   fire, release/cancel, specials, linking/unlinking and death/respawn.

Exit: relevant Rust/bridge tests and covered strict golden parity pass. Explain
the limits of C reference coverage; new two-phone scenarios are rewrite
determinism tests, not new independent C evidence.

### Stage 4 — Compatibility, common configuration and start barriers

Frontend direction chosen by the maintainer on 2026-11-24: **reuse the original
host Episode and Difficulty screens while the guest waits in the lobby, followed
by a Ready check on both phones**. Do not replace this with new lobby pickers or
a fixed Episode-1 preset. Implement/review the host Episode screen first, then
Difficulty, under the one-screen-at-a-time policy. The choice authorizes this
flow; it is not evidence that either screen or a readiness barrier is wired.

1. Fingerprint the simulation/protocol build and actual gameplay content:
   original runtime data, enabled mod definitions and gameplay asset inputs.
   Specify canonical ordering and byte hashing. Hash file contents, not paths,
   timestamps, an editable release label or just mod folder names. Cosmetic
   preferences may differ only after auditing their effect on simulation.
2. Host proposes immutable mode/episode/level/difficulty, initial equipment and
   money/lives, mutators/gameplay settings, seed, player devices and input delay.
   Validate all fields against local content/rules. Guest explicitly accepts
   the same configuration fingerprint. Never silently replace local mods.
3. Negotiate compatible configuration, load the same level independently, then
   compare initial state/configuration fingerprints. Start only after both are
   ready for the same epoch; timeout/cancel returns to a clean lobby.
4. Reject old clients, mismatched builds/content/settings, duplicated role
   claims and unsupported modes with actionable localized errors. Freeze mod
   changes and local progression while a negotiated run is active.

Exit: two-process tests accept matching peers and reject each mismatch; slow
level loading cannot start one phone early. No readiness acknowledgement is
treated as permission to skip content or initial-state validation.

### Stage 5 — First playable LAN level

1. Add a persistent session owner across scene changes without replacing the
   local-play path. Reuse ENet through the shared protocol adapter.
2. Feed the agreed seed/configuration and exact input pairs into the existing
   35 Hz simulation. Advance once for each complete next tick, at the common
   pacing; never advance on missing input, predict, drop ticks, substitute a
   peer's last input or change a tick's movement/damage/RNG rules.
3. Audit `Effects.consume_tick`, hitstop, speed controls, pause/overlay flags
   and settings that currently affect stepping or simulation. Presentation
   timing must not independently advance/skip a peer's simulation. Shared
   gameplay-affecting settings require explicit session agreement.
4. Keep rendering responsive while waiting; emit audio/effects only for executed
   ticks. Clear held inputs at focus loss/cancellation. Disable local cheats,
   quick-load/state replacement and unsupported shortcuts during a network run
   through explicit handling, while preserving their ordinary local behavior.
5. Compare state fingerprints at fixed common tick boundaries. Audit coverage
   of existing `state_hash`/snapshot groups; extend network state checking if
   relevant future state is omitted. A mismatch stops the session and records
   bounded local diagnostic metadata; never silently overwrite it to hide drift.

Exit: two processes complete the same two-player level with identical state
at agreed ticks, independently scripted inputs and both player roles exercised.
Then repeat on two Android phones with touch and tilt. Verify responsiveness,
CPU/battery behavior and focus loss. A desktop loopback run is not phone proof.

### Stage 6 — Shared pause, termination and recovery

1. Ordered session-control sequence numbers and agreed simulation boundaries
   coordinate pause/resume and level exits. No peer advances past an agreed
   pause boundary while its partner is paused or displaying a blocking menu.
2. Input/network stalls freeze simulation while the connection is evaluated;
   bounded timers give clear waiting/disconnected states and a safe exit.
   Android background/suspend cannot leave the other ship firing indefinitely.
3. Initial disconnect recovery terminates the active run cleanly and offers
   lobby/restart. Do not fake a seamless resume, transfer host ownership or
   apply old-epoch packets to a new run. A future resume needs snapshots and
   another reviewed protocol.

Exit: pause requests from either role, simultaneous requests, backgrounding,
lost Wi-Fi, host loss, guest loss, quit/cancel and repeated host/join cycles
leave no stuck input, leaked sockets, divergent ticks or unwanted profile writes.

### Stage 7 — Arcade campaign, menus and persistence

1. Synchronize progression as ordered host-owned decisions with guest intent
   messages where the original mode permits guest choices. Host validates
   equipment/progression changes against the existing mode rules; both verify
   resulting equipment/money and the same progression sequence. Two-player
   Arcade uses its original Arcade Game Menu, not Full Game purchases; do not
   introduce a purchase system into this mode.
2. Cover level results/debrief, Arcade Game Menu/options, loadout, next level,
   episode transitions, bonus/secret routes, game over and ending. Both peers
   pass a new load/start barrier for every gameplay scene.
3. Preserve the original screen artwork/layout and controls. Adapt one menu
   screen at a time; present concrete directions before new frontend designs
   and allow maintainer review before changing the next screen. The approved
   overall direction reuses Network Game and original-style Host/Join screens.
4. Define host-owned campaign save identity and atomic persistence using current
   save APIs. Guest settings stay local; no guest save slot is overwritten.
   Network save/resume starts from a common negotiated checkpoint, not an
   unsynchronized local quick-load. Unsupported saves/actions must be explicit.
5. Agree achievement/statistics/replay treatment: evaluate original achievements
   from executed deterministic ticks, avoid duplicate transition rewards, and
   version replay metadata to retain both players' inputs/session configuration.
   Do not label a recording playable unless playback has been tested.

Exit: network player journeys verify money/equipment/files and both peers'
state, not just matching screenshots. Complete a multi-level campaign route,
death/retry and save/restart without changing ordinary local save behavior.

### Stage 8 — Two-player Endless and mod coverage

1. Carry the same protocol through wave selection, lives/equipment, difficulty
   changes, combos, shared seeds and deterministic RNG. Review Endless's
   separate run/profile state instead of assuming Arcade integration covers it.
2. Coordinate end-of-run, summary, retry and leaderboard/profile ownership.
   Keep scores honest about mode/content and prevent duplicate persistence.
3. Test originals, each shipped pack and all five together, plus mismatched
   or missing enabled packs. Include original linked ships and alternate/special
   weapon controls. Only support mutators whose shared state has been audited.

Exit: two-phone multi-wave runs and restart/results tests agree at checkpoints;
each supported mode is explicitly listed. Unsupported side modes stay disabled.

### Stage 9 — Native WebRTC and local internet-service prototype

1. Verify native WebRTC extension availability for Godot 4.7.2 and Android ARM64,
   matching desktop test targets, dependency licenses, ABI and 16 KiB alignment.
   Build a minimal two-peer data-channel probe before integrating it. If no
   suitable maintained binary exists, document/build the extension rather than
   pretending built-in browser support applies to Android.
2. Implement a transport adapter with the same session/input protocol. Separate
   control traffic from tick input where useful; preserve the complete-input
   and bounded-buffer guarantees regardless of data-channel delivery policy.
3. Implement a small signaling service with create/join room codes, exactly two
   roles, expiring rooms, bounded SDP/candidate/message sizes, rate limits,
   secure random join secrets and cleanup. Test it locally, including wrong/
   expired/full rooms and disconnects. Do not expose arbitrary host forwarding.
4. Configure STUN discovery and authenticated TURN fallback. Use short-lived
   relay credentials issued by the service, not a permanent TURN password in
   the APK. Use TLS for deployed signaling and restrict relay access/quotas.
   Avoid retaining SDP/IP information or secrets in routine logs.
5. Prepare reproducible service configuration, environment-variable examples,
   health checks, deployment/rollback instructions, resource limits and an
   estimate based on measured relay traffic. Keep secrets out of Git and builds.

Exit: local service and native data-channel tests connect through direct and
forced-relay paths using the existing game protocol; internet dependencies
and hosting configuration are concrete and reviewable before deployment.

### Stage 10 — Internet room flow and deployment

1. Select/configure a real reachable signaling/TURN host or managed services,
   obtaining missing hosting choices/credentials and any deployment approval
   only after the prepared result can be reviewed. No dedicated game server is
   introduced; relay bandwidth remains a real operating dependency/cost.
2. Extend the approved original-style lobby with internet create/join codes,
   keeping manual-IP LAN available. Present specific layout choices before
   implementation and review one changed screen at a time. Expose clear
   connecting/ready/error status, latency and direct/relay information where
   useful; do not put technical credential configuration into normal player flow.
3. Ensure connection/authentication, session compatibility and gameplay
   start barriers are the same for LAN, direct internet and relayed traffic.
   Failed direct connectivity must try the configured relay or report failure;
   never promise universal NAT traversal without a working relay path.

Exit: two actual phones on separate networks complete sessions over both direct
and forced-relay routes. Verify Wi-Fi/Wi-Fi, Wi-Fi/mobile data and mobile/mobile
where available; record tested carriers/networks without generalizing coverage.

### Stage 11 — Adverse-network, platform and release validation

1. Automate two-process journeys with controlled delay, jitter, loss, duplication,
   reorder, outages and malicious/malformed messages. Check eventual ordered
   progress or explicit bounded failure, identical accepted ticks and bounded
   memory. Measure input delay/RTT rather than assuming buffered play feels good.
2. Exercise both Android roles, touch/tilt, keyboard visibility, screen rotation
   policy, app switching, suspend/resume, network change, long sessions,
   reconnect/rehost and multiple enabled mods. Inspect logcat for errors and
   measure native performance/battery/thermal behavior on available devices.
3. Run relevant Rust tests, strict covered parity, robustness and gdUnit suites;
   locale/glyph/width checks, original UI regressions and changed-code lint.
   Include local desktop co-op, single-player and Android single-player
   regressions. Inspect captures and actual saved state/profile effects.
4. Run the exported Linux package gate from `docs/testing.md`: full player
   journeys before handing over any game build, then player-smoke on the same
   HEAD and working tree. WSL is currently unavailable on this host; report the
   blocked gate and arrange a suitable environment instead of claiming success
   or silently waiving it. Respect this prerequisite for APK handover too.
5. Build/package Android with native dependency alignment, required permissions,
   notices and configured endpoints; test clean install and upgrade. Keep debug
   signing versus release distribution explicit. Update public claims and all
   language READMEs only to the capability actually verified.

Exit: a reproducible, tested two-phone internet co-op build; documented service
operation, supported modes, tested devices/networks, latency limits and known
limitations; all required gates passed or explicitly unresolved, never hidden.

### Execution ledger after first-screen approval

| Stage | Status | Evidence / next action |
|---|---|---|
| 0 | Plan documented | Full plan written before further implementation, 2026-11-24 |
| 1 | Implemented; visual review accepted | 29 tests and original-framebuffer review; phone test pending |
| 2 | Input/control primitives implemented | 13 codec/buffer tests pass, including a 500-tick adverse-delivery pair; configuration/progression payloads remain for stages 4/7 |
| 3 | Core and bridge routing verified; phone integration pending | 5 Rust routing tests, 2 native bridge tests, strict covered parity and existing touch-control regression tests pass; phone HUD/session integration remains |
| 4 | Backend tested; first host Episode screen awaiting review | Identities, configuration grammar, shared load/Ready/start barrier and real ENet adapter tested; persistent version-only lobby and original host Episode choice wired; Difficulty, catalog validation and full level-state integration remain |
| 5–8 | Pending | LAN play, session control and progression |
| 9–10 | Pending | Native WebRTC probe, local services, deployment and internet room flow |
| 11 | Pending | Adverse-network/device tests and exported-package gate |

### External references and unconfigured infrastructure

Native Godot WebRTC requires an additional GDExtension; verify Android ARM64
packaging, engine compatibility, licenses and 16 KiB alignment before selecting
its release. See
[Godot WebRTC support](https://docs.godotengine.org/en/stable/tutorials/networking/webrtc.html)
and [WebRTC connection setup](https://webrtc.org/getting-started/peer-connections).
No service endpoint or TURN credentials have been configured or deployed.

## Compatibility and startup backend (stage 4)

The initial foundations and complete plan were committed and pushed to
`origin/main` as `cee40cf` on 2026-11-24 at the maintainer's express request.
That spent the one-commit authorization. The following continued implementation
is a separate working-tree change, not an additional authorized commit.

The ordinary Network Game screen still runs the connection-only lobby. It has
not been connected to the startup coordinator or a level, so its Connected
message still does not mean playable co-op. The selected original host Episode
screen is now a separate frontend review checkpoint; Difficulty follows after
that review, under the existing chosen direction.

### Four independent identities

`network_identity.gd:collect` obtains four SHA-256 values, all required:

- **Native:** `tyrian-godot/build.rs` hashes root-relative source names and bytes
  under every local native crate's `src`, crate manifests/build scripts, workspace
  manifest/lockfile, rustc version and explicit compiler flags. The resulting ID
  is embedded in the loaded binary and exposed by `TyrianSim.network_build_id`.
  It does not read mutable Git HEAD, file timestamps or the application version.
  Compiler flags and byte/line-ending differences can conservatively reject
  otherwise equivalent independent builds; cross-platform compatibility still
  requires tests. A matching ID is not client authentication or anti-cheat.
- **Client:** editor runs hash current `project.godot` plus `.gd`, `.tscn`,
  `.tres` and `.cfg` files under scripts, effects, scenes, config and the
  networking export plugin. Tests/generated import caches/player files are
  excluded. The `tyrian_networking` export plugin inserts a fresh
  `res://assets/network-client-id.json` directly into every exported pack,
  including manual editor exports. Exported clients read that stamp because
  compiled `.gdc` files need not retain source text. Missing/invalid stamps
  fail collection; no stale source-checkout stamp is reused.
- **Content:** `TyrianMods.network_content_identity` hashes the desktop/Android
  runtime-data allowlist and all regular files in the effective enabled mod
  roots selected by the actual Rust loader. Invalid enabled mods or resolution
  errors fail closed. The disabled/retired packs and repository-only catalogs
  are not inputs. Mod documentation/art is conservatively included; no cosmetic
  exception has been assumed. Root locations and timestamps do not enter the
  hash. A later session must freeze/recheck content around actual loading;
  hashing does not protect against external file edits during a run.
- **Engine:** a digest of the explicit major/minor/patch/status/build/hash fields
  reported by the running Godot engine.

File manifests sort names and hash `name UTF-8`, NUL byte, lowercase SHA-256
hex of the file's actual bytes, then LF. Native runtime manifests also include
the `manifest/runtime-version` domain entry. Reads are streamed. Manifests cap
files at 4096, traversed entries at 8192, nesting at 32 and bytes at 512 MiB;
native manifests reject symlinks/nonregular content and ambiguous names. Client
scans reject links/ambiguous names and require readable sources. These are
compatibility bounds, not new simulation resource limits.

The file inventory is not a serialization of cached resolved tables. Before
player-flow negotiation is enabled, preparation must refresh the loader and its
resolved caches on both peers, freeze mod/configuration changes, collect the
inventory, and recheck it around actual level loading. External edits after a
previous mod load must not allow old cached definitions to be presented as the
new on-disk content. This remains part of the pending game integration.

The identity collector is read-only. Native SHA-256 uses `sha2` 0.10.9;
the locked dependencies' own MIT/Apache-2.0 texts are preserved in
`rewrite/licenses/network-hashing-LICENSES.txt`. Both package paths include it.

### Startup configuration and wire schema

`network_configuration.gd` defines an immutable **Arcade-only** startup grammar:
mode, episode, level file, initial/actual difficulty, seed, both loadouts and
cash values, devices, input delay, mutators, processor type, game speed,
explosion style, hitstop, combos, dedicated-special input mode, particles and
screen shake. The original
two-player difficulty increment is explicit. Seeds and cash are 16-character
hexadecimal u64 values, avoiding JSON double precision loss. Equipment is ten
typed fields per player; loadout power bounds and device ranges are checked.
Endless and save-resume configurations are not silently accepted.

Grammar validation is not catalog validation. The coordinator requires a local
application validator on **both** peers. It receives a deep copy and must return
a boolean; unknown/missing equipment, unsupported content and level-load checks
must be supplied by the later game integration. A truthy string/value is not
acceptance. No currently visible Start action bypasses this unfinished work.

`network_startup_protocol.gd` uses a distinct `OT2S` prefix and schema version 2,
not the gameplay `OT2N` packets or original LAN JSON hello. Its body is a compact
ordered JSON array: version, kind, sender role and the kind-specific fields.
Object-key duplication cannot change a configuration because configurations
are ordered field arrays, too. Packets are limited to 2048 printable ASCII
bytes; malformed/non-ASCII data, fractional numbers, trailing fields, invalid
digests, unknown fields/kinds and wrong sender roles fail validation before
being accepted. No object/Variant deserialization occurs.

Hello carries native/client/content/engine digests. All other messages carry
session ID, nonzero epoch, nonzero sender-specific control sequence and the
configuration digest. Config adds the ordered proposal; Accept is guest-only;
Loaded/Ready/Start add the initial-state digest. Start is host-only. Config
and Ready are not gameplay input and never advance a simulation tick.

### Shared startup barrier

`network_startup.gd` enforces this sequence:

1. Both identities match before the host can propose configuration.
2. Host proposes immutable configuration for a session/epoch; both local
   validators must accept it, and the guest acknowledges the same digest.
3. Each caller explicitly reports its actual loaded-state digest. Both reports
   must match before either can confirm Ready. A slow loader cannot be skipped.
4. Both people explicitly confirm Ready. Only then can the host send Start,
   and the guest accepts it only for the agreed epoch/configuration/state.

Duplicate last controls are idempotent; conflicting repeats fail startup.
Out-of-order sequences are rejected, and stale session/epoch messages do not
consume a valid sequence. Compatibility/reply waits have an 8-second prototype
timeout; agreed loading has 30 seconds. Human selection and Ready confirmation
have no arbitrary deadline once the relevant machine barrier is satisfied.
Failures clear queued startup messages. No host migration or resume is implied.

The coordinator **does not derive a complete level-state digest**, load scenes,
change profile/settings, validate the entire equipment catalog or step a Sim.
The existing snapshot completeness audit in stage 5 remains mandatory. Supplying
a digest in a backend test is not proof of a real game-level loading barrier.

`network_startup_connection.gd` binds this protocol to real ENet peers.
`lan_lobby.gd` permits post-hello traffic only when an explicit receiver is
registered; ordinary connection-only screens keep rejecting it. Processing is
capped at 32 packets per poll, with a 2048-byte session payload cap. Sender roles
come from the transport assignment, not a claim in the packet. Incompatibility,
bad startup messages and disconnect stop the adapter; its `running` property
requires both a completed barrier and a live connection.

### Verification and remaining integration

Four native fingerprint tests cover byte sensitivity, path/order independence,
runtime allowlist behavior, enabled-content selection and manifest bounds.
Godot tests cover configuration precision/canonicalization, malformed wire data,
four identity mismatch categories, mandatory validators, duplicate/conflicting
controls, stale epochs, premature Ready/Start, state mismatch and timeouts.
Real localhost ENet tests run the entire startup exchange, reject incompatible
peers/bad packets and exchange actual loaded native/content/client identities.
Additional identity tests compare a cross-language hashing fixture and exercise
source additions, missing roots and stable native content collection.

An internal Windows resource-pack export was probed in a separate Godot process:
the embedded client digest matched the current loose source digest. This is an
export-metadata check, not a distributed/handed-over game build or Android proof.
Android bundle tests verify deterministic manifests and inclusion of the new
dependency notices. No APK, phone/network test, exported Linux package gate or
internet service deployment is claimed for this stage.

### First host Episode screen checkpoint

`NetworkSession` is a small persistent autoload owning the original version-only
LAN lobby and a temporary selected-episode value. `network_lobby.gd` hands that
connection to the original `new_game.gd` Episode screen through a one-shot flow.
Selecting an episode returns to the same lobby/peer object, shows the chosen
original episode label, and restores that row on reopening. Back cancels the
screen without stopping the host. Unexpected departure from the host Episode
scene or leaving the lobby closes the socket; the one-shot flow cannot leak
into an ordinary local new game. Android uses the existing wide release targets;
desktop keyboard/gamepad/mouse navigation remains the original menu behavior.

This menu state is deliberately separate from `network_startup_connection.gd`.
It does not supply a placeholder catalog validator, fake a loaded state, modify
Game's active campaign/episode, write a save, or advance into a local two-player
level. Choosing an episode only prepares the next host menu step. Difficulty
and Ready are not exposed as dummy actions.

`network_episode_test.gd` checks selection-on-release, exact peer preservation,
Back/exit cleanup, selected-row restoration, unchanged active game state and
normal-flow reset. Original-framebuffer captures show the original Episode
screen and the returned host lobby with Episode 3 selected. These are desktop
source captures, not Android phone validation or an APK handover.

Next after this screen's review: connect the original Difficulty screen and
actual catalog/configuration checks and level preparation, then bind the tested
startup coordinator to the player session. Keep gameplay disabled until the
complete state/start/input path is in place and verified.

Verification for the continued working-tree checkpoint (2026-11-24): **74/74
Godot cases** pass across 13 selected suites, with no error lines or orphan
nodes; **4 native fingerprint tests** and **3 Android bundle tests** pass.
Both strict in-app original-input replays pass (6,967 and 6,422 ticks reported
by the app capture path). The earlier Rust comparator's 13,391-tick count is a
different reference accounting path, not an added recording. The export stamp
was re-probed after the host Episode changes and still matches current sources.
Changed networking GDScript, Cargo formatting, Python lint/format, locale/glyph/
width checks, shell syntax and local documentation links pass. Clippy passes
with the same two previously identified baseline lint categories allowed;
unfiltered lint and the Linux package gate are not claimed green. No Android
device test or APK handover occurred.

## Gameplay wire primitives (stage 2)

`network_protocol.gd` is independent of the connection-only lobby's JSON hello.
It is not yet attached to a game session. The binary packet layout uses explicit
little-endian fields and exact packet sizes. No generic Variant, object or JSON
decoder is involved. Unknown kinds/flags, extra bytes, truncation, wrong versions,
invalid role claims and stale session/epoch are rejected.

| Offset | Field | Encoding / constraints |
|---|---|---|
| 0 | Magic | Four bytes `OT2N` |
| 4 | Gameplay protocol | u16, currently 1; distinct from lobby hello version |
| 6 | Kind | u8: input 1, state 2, ready 3, start 4, pause 5, leave 6 |
| 7 | Sender player | u8, 1 host or 2 guest; adapter must supply the authenticated expected role |
| 8 | Session | 16 bytes; represented as 32 lowercase hex characters in local code |
| 24 | Level epoch | u32, 1..4294967295; allocated by future session coordinator |
| 28 | Tick | u32, 0..4294967295; no wraparound within an epoch |
| 32 | Control sequence | u32; zero for input/state, nonzero for ready/start/pause/leave |
| 36 | Payload | Exact kind-specific data below |

Input packets are 56 bytes: u16 digital mask (bits 0..9 only), u8 mouse mask
(bits 4..7 only), u8 new-key flag (0/1), then four i32 values for mouse dx/dy
and reduced analog x/y. Values are preserved exactly, not rescaled or clamped
by the codec. Signed-32-bit is the bridge's representation, **not** an approved
physical-input range: the future session adapter must validate negotiated
device-specific limits and safe combinations before applying them to Rust.
Android touch/tilt currently produces deltas in -30..30; reduced gamepad axes
come from `controls.gd:analog_axis_reduce`. Encoding does not confer permission
to apply arbitrary remote i32 values to simulation arithmetic.

State/ready/start packets are 68 bytes with a 32-byte digest. Digest generation,
configuration validation and readiness barriers belong to stages 4/5; a valid
packet alone proves none of them. Only host-role packets can carry Start.
Pause packets are 37 bytes with request-pause/commit-pause/request-resume/
commit-resume codes 0..3; only the host can commit. Leave packets are 37 bytes
with quit/timeout/desync/incompatible/protocol-error reason codes 0..4.
Stateful sequence enforcement, progression choices and configuration manifests
are deliberately not implemented by this data codec.

`network_input_buffer.gd` holds at most 128 upcoming ticks per player and 128
consumed tick pairs for duplicate checks. It prefills only the negotiated
neutral startup ticks. The current input-delay bound is 0..8 ticks for prototype
configuration; it is not a measured recommendation. Use `needs_local_input()`
before sampling hardware. Capturing again while waiting returns a copy of the
original frame, preserving one-shot flags and mouse deltas. Only `take_tick()`
with a complete next pair produces data for a future simulation step.

Identical duplicates are idempotent before/after consumption; conflicting
duplicates stop consumption until reconfiguration. Old packets outside retained
history are discarded as stale. Wrong epochs, wrong roles, invalid messages and
far-future input cannot allocate slots. The coordinator must turn protocol
violations into the appropriate session error; the buffer does not advance a
simulation, own a socket, implement timeouts or authorize a level start.

## Approved player-input adaptation and audit (stage 3)

On 2026-11-24 the maintainer expressly approved separate per-player touch/mouse
input routing for network sessions, retaining existing movement calculations,
linked-ship rules and weapon ownership. This approval followed the investigation
below, not an assumption that two independent pointing devices already existed
in the original game.

- `player.rs:read_player_controls` reads one `mode.mouse` and clears one
  `mouse_pending` flag after the first eligible player consumes the delta.
  Simply assigning mouse-capable device 0/2 to both players cannot move both
  ships independently. The current Android path targets player 2 in two-player
  mode, but Android's local two-player launch remains disabled.
- The new opt-in `Sim.set_player_mice(Some([p1, p2]))` selects a separate source
  and pending flag for each player. The existing device gates and all movement,
  clamping, inertia, bounds, button mapping, linking and firing code remain in
  use. `None` restores the original shared accumulator; local play defaults to
  None. Godot exposes `set_player_mice` and `clear_player_mice` for later session
  integration; replay playback ignores the new setter.
- Equipped specials remain owned by player 1 (`do_special_shot` and bridge
  digital-mask bits 8/9); sidekick/rear-gun behavior remains with its original
  co-op player. No guest special is added and no cross-player action remapping
  is implemented. Phone HUD ownership/adaptation remains future work.
- Rust tests compare snapshots, golden-style frame records and mode records
  tick for tick against the existing shared path, with each player taking the
  mouse role in turn. They also cover simultaneous opposite movement, the
  original clamp/inertia, clearing the override and a fixture that actually
  links the ships and exercises gun rotation/unlinking. These checks test the
  scoped implementation, not every possible two-pointer linked-play scenario.
- `c-final` is absent locally and not advertised by the canonical remote's tag
  listing; no C history is available in this checkout. No independent C
  recording was made. Existing frozen golden tests remain the local-play
  regression evidence; new network tests are rewrite equivalence tests only.

Existing snapshot/state hashes omit some future-affecting fields, including
input/device state, so stage 5 must still audit/extend network fingerprint
coverage. Adding input routing does not make the old snapshot a complete
network resynchronization format. No snapshot-based resume is enabled.

### Validation evidence for stages 2–3 (2026-11-24)

- The 13 new codec/buffer tests pass. The paired-buffer delivery test produces
  identical input sequences for 500 ticks despite scheduled jitter, reordering,
  duplication and delayed retry, while checking queue/history bounds.
- All 5 new Rust mouse-routing tests pass, as do 2 native Godot bridge tests.
  The Windows GDExtension was rebuilt locally for the bridge checks; it was not
  packaged or handed over as a game build.
- The relevant Godot selection totals 52 cases: protocol, buffer, bridge, LAN
  lobby, network screen, Players, New Game and existing touch weapon controls.
  The intentionally occupied-port test checks ERR_CANT_CREATE and socket cleanup;
  only that synchronous expected native error has printing suppressed, with
  Engine.print_error_messages restored immediately afterward. Unexpected error
  lines still fail log verification.
- The unfiltered release simulation library run reports 122 passed, 3 failed,
  1 ignored. An isolated unchanged-HEAD worktree reproduces the same failures:
  `destruct::tests::default_config_file_matches_c` (CRLF/LF fixture difference),
  `f32ops::tests::sincos_match_hardware` and
  `f32ops::tests::sincos_large_match_hardware` (Windows hardware math versus the
  fixed reference calculations). The temporary baseline worktree was removed
  after checking it was clean. No unrelated arithmetic/configuration fix was
  folded into networking.
- Running release simulation tests with exactly those three confirmed baseline
  tests excluded passes **155 cases**, with 1 existing ignored case. This is
  qualified Windows evidence, not a green unfiltered suite or Linux gate.
- The golden baseline regression test passes. Strict original-input replays for
  `e1-tyrian-autopilot` and `e2-first-autopilot` pass **13,391/13,391 ticks** and
  matching level ends. This does not establish independent C parity for two
  pointing devices.
- Cargo formatting passes. Strict current-toolchain Clippy reports existing
  `needless_range_loop` diagnostics in unchanged loops and
  `mem_replace_with_default` in unchanged shop code. A diagnostic-only rerun
  allowing precisely those two lint categories passes; strict Clippy remains
  unresolved. The existing `new_game.gd` gdformat issue remains too.
- New/changed networking GDScript uses the repository's lint/formatter settings.
  Documentation links and diff whitespace are checked. Android device tests,
  APK handover and the exported Linux package gate have not run; WSL remains
  unavailable. Co-op is still not playable from the lobby.

## Validation

`rewrite/godot/test/lan_lobby_test.gd` opens real localhost ENet peers and verifies
handshake, disconnect/rehost, bad address/port, port conflict, timeout, incompatible
hello and application suspension. `network_lobby_test.gd` covers the Players entry,
touch press/release and cancellation, address entry/cancellation, Back cleanup,
desktop targets and all translated text widths. Existing Players and New Game
suites cover the changed entry and unchanged local flows.

Run these through gdUnit4 with an isolated player directory as described in
[Testing](testing.md). `Capture` accepts `--capture=network_lobby:<file>:20`
for original-framebuffer visual review. These checks do not replace two-phone
Android testing or the exported-package gate before handing over a game build.

### Host Difficulty screen checkpoint

The maintainer approved continuing from the Episode checkpoint on 2026-11-24.
Episode selection now opens the existing Difficulty screen. Selecting Difficulty
returns to the same host peer and shows both original localized choice labels.
Back returns to Episode; reopening restores both choices, including an unlocked
secret difficulty. Changing Episode clears the previous Difficulty. Stop/exit
clears both. Android retains the existing six rows and release-only touch input;
desktop retains the original three starting rows and secret unlock behavior.

This is preparation state only: no campaign start, gameplay tick, profile write,
Ready action or placeholder state digest is introduced. The next frontend step
requires review of this Difficulty screen; catalog validation and synchronized
level preparation remain the next backend work in stages 4/5.

The updated host-flow test checks release-only Difficulty activation, unchanged
active campaign, exact peer preservation, restored rows, Back and reset on a new
Episode. Existing local New Game and lobby suites are included in validation.
The source capture is desktop evidence, not an Android device test or build
handover. Linux package checks remain unavailable without WSL.

### Initial rules and campaign-entry audit

After Difficulty approval (2026-11-24), `network_initial_configuration.gd` adds
an initial-session policy usable as the startup coordinator's mandatory
validator. It reads fresh native campaign scripts into a separate RefCounted
instance and checks the actual default first-level destination for every
available episode/difficulty. It accepts only the existing two-player Arcade
starting equipment, zero money and the approved two mouse-capable devices.
This policy is separate from future progression/load/save configurations.

Investigation found that all five episodes first stop at the original shop.
The read-only level preview follows the same default map destination as
`Game.campaign_leave_shop`, but retains the complete entry-script result.
Validation does not apply that result, bypass the shop/story, load a level,
autosave, draw a seed or mutate Game. Before playable integration, the host must
go through the original shop and any resulting equipment/progression must have
its own ordered common configuration. No gameplay is enabled by this policy.

This is initial-rule validation, not complete catalog/asset validation. Remaining
work includes resolving/freezing effective mod tables, validating actual level
assets and equipped definitions, integrating initial shop/progression, preparing
both simulations and auditing full future-affecting state hashes. The source
fingerprint alone does not make cached resolved definitions current.

Verification: 15 cases pass across initial-policy, configuration and startup
suites, with no errors/failures/orphans. Tests cover all 30 episode/difficulty
pairs, the retained shop boundary, rule-invalid but grammar-valid proposals,
missing content, invalid choices, copied results and real-policy startup
acceptance without early Start. New GDScript formatting/lint and diff whitespace
pass. No phone test, Linux exported package gate or build handover is claimed.

### Session-owned content snapshot

`network_content_snapshot.gd` now captures content in a separate native mod
loader, with copied directory order and explicit enabled-folder choices. It
does not use or mutate the global Mods API, player preferences or Game state.
Newly discovered default-enabled folders are forced off; an explicitly enabled
folder disappearing is an error. Resolution errors and unreadable/changed
content fail closed. It hashes, discards resolved caches, then resolves and
hashes again before retaining the loader. Checks use a new loader each time,
so stale resolution caches cannot hide an edited manifest.

`attach(sim)` first verifies current content, then attaches the retained loader.
A detected mismatch invalidates the capture permanently; restoring old files
requires fresh capture and negotiation. The caller must verify again after
loading and discard any prepared simulation on failure. This is an independent
backend component, not yet bound to NetworkSession or its startup handshake.
It does not lock filesystem writers or provide an atomic filesystem snapshot.

The four new tests check global-loader isolation, copied selections, attaching
the native API, enabled-byte edits, persistent invalidation, recapture, disabled
edits, newly discovered folders, missing enabled mods, invalid JSON and reset.
Together with identity and initial-rule suites, 12 cases pass with no reported
errors, failures or orphan nodes. New GDScript lint/format and whitespace checks
pass. Full item/level validation, session wiring and complete state hashing are
still pending; no Android/device or exported Linux package check is claimed.

The first final check exposed a process-level access violation during teardown
after gdUnit had printed success. The new native suite now releases Music/Sfx
streams in its `after` hook, matching existing native/menu suites. The final
12-case run has an explicitly checked process exit code 0 as well as clean
assertion/error/orphan results; the earlier printed success was insufficient.

### Read-only level and equipment preflight

`TyrianMods.network_validate_level` parses the actual episode level/item data,
checks both ten-field equipment arrays against named resolved table entries,
and applies validated level-event overrides to a disposable LevelSetup. It
rejects absent/padded records, invalid powers/array lengths, missing levels and
invalid episode/level/difficulty bounds. Empty rear/sidekick/special slots remain
allowed. This initial-equipment preflight requires nonempty primary equipment;
future modes allowing other equipment must extend the policy deliberately.

No Sim is constructed or stepped, no RNG is drawn, and no campaign or save is
written. The temporary setup uses a disposable default loadout: the requested
loadouts are checked, not applied to active gameplay. Errors use bounded codes,
not remote paths or native error logging for malformed proposals/missing levels.

`NetworkContentSnapshot.validate_level` requires the configuration grammar and
captured episode, verifies current bytes before the native check and again
afterward. Content/preflight failure invalidates that capture. Initial-rule or
progression authorization is still independently required; a valid asset check
cannot skip the original shop, authorize a Start or prove complete state hashes.

The rebuilt Windows bridge is used by the Godot tests. Coverage includes all
five actual first-level files, both original starting loadouts, invalid item IDs,
empty arrays, missing levels, invalid episode, changed content and invalidation.
A separate case resolves all five shipped packs and validates their added ship
and weapon definitions. Native preflight does not change local load_level APIs.
Synchronized preparation, shop/session wiring and complete-state hashing remain
the next backend work. Android execution and the Linux exported-package gate
remain unavailable/unclaimed; the rebuilt DLL was not handed over as a build.

Final verification for this checkpoint: 24/24 cases across content snapshot,
identity, initial rules and startup pass, with no errors/failures/orphans and
explicit process exit 0. Cargo formatting, changed GDScript lint/format and
whitespace checks pass. Clippy passes with the same two previously documented
baseline lint categories allowed; this is not an unfiltered lint claim.

### Unified preparation context and remaining load audit

`network_preparation.gd` now owns one content snapshot and a fresh initial-rule
reader for an epoch. Its identity uses that snapshot's content digest through
`NetworkIdentity.from_content`, rather than the unrelated global Mods cache.
Its mandatory validator composes initial rules, actual assets/equipment and
before/after content verification. It retains copied configuration and original
campaign entry only after validation. Later changes to the accepted configuration
invalidate the context; returned dictionaries cannot mutate its retained state.
Content and client/native/engine identities are rechecked while preparing.
Failure clears the public identity/configuration/entry and requires recapture.

This context is exercised with real identities as both pure startup coordinators'
validators. They reach AGREED with the actual original shop entry retained;
Start is still refused because no loaded/Ready barrier is fabricated. It remains
an isolated backend component; the player-facing NetworkSession still owns the
connection-only menu flow. No simulation, scene, RNG or save is modified.

Read-only load audit found two issues that must be resolved before marking a
prepared simulation loaded:

- `Sim.snapshot`/the legacy state_hash serialize a subset of world state, not
  complete future-affecting state. Besides inputs/devices, it omits many player,
  script, enemy and mode fields. Do not reuse it as a complete network digest or
  claim resynchronization support. A separately versioned exhaustive state
  serialization must cover core RNG state, retained pending inputs, settings,
  tables/events and progression/bridge state that can influence later ticks.
- `set_effects` derives core modern-explosion activation from particles,
  screen-shake and processor detail as well as explosion style. Current startup
  configuration does not yet include all of these. Normal level loading also
  initializes stars through the bridge's process-global STARFIELD_MT, which
  advances with previous local play. Isolated preparation must audit and avoid
  dependence on differing process history without altering local-play behavior.
  Combo timing and the dedicated-special input path also require explicit
  application/range audit before loading the synchronized simulations.

These findings refine stages 4/5; they do not authorize an uncertain mechanics
change. No such change has been implemented in this checkpoint.

Verification: 23 cases pass across preparation, content, identity and startup
suites, with no errors/failures/orphans and explicit process exit 0. This includes
real-policy peer agreement without early Start, immutable returned values,
configuration-change invalidation and fresh recapture. Changed GDScript lint and
format checks pass. Device, exported-package and playable co-op evidence remain
pending.

Next settings step (before implementation): extend startup schema to negotiate
particles and screen-shake, both of which participate in the existing bridge's
core Modern-explosion activation. Bump the startup protocol version rather than
accepting old shorter configurations. Derive the existing core-effect options
without applying them to active gameplay. Preserve the local Arcade rule that
combos are off (the combos preference is only applied to an active Endless run).
Keep dedicated-special ownership in the tick input, not a new core-setting API.

### Explicit effects prerequisites in startup schema 2

The 21-field startup grammar now includes strict boolean particles and screen
shake values. Both affect the configuration digest and are required on each
peer. Startup protocol version 2 rejects old hello versions and old 19-field
configuration arrays; gameplay packet and original connection-hello versions
are unchanged. The source client identity changes with these scripts too.

`NetworkConfiguration.core_options` records the existing fx_api.rs rule:
Modern core explosions require particles, style 2, processor type at least 2
and screen shake together. Hitstop retains its explicit boolean. This function
returns a plan only and applies nothing to an active or prepared simulation.
It explicitly leaves combo_frame_ms at zero for Arcade, matching
EndlessSession.configure when no Endless run exists; applying the enabled
combos preference directly to Arcade would have changed existing behavior.

Dedicated Android specials are injected by TyrianSim.step from player-1 mask
bits 8/9, not a level-start setting. The later tick adapter must enforce their
negotiated use and original ownership, rather than invent a guest special or a
new simulation setting. This checkpoint does not change those input rules.

Verification: 20 cases pass across configuration, preparation, startup and real
ENet startup-connection suites, with no errors/failures/orphans and explicit
process exit 0. Tests cover each Modern prerequisite disabling the core option,
digest sensitivity, strict booleans, Arcade combo timing, old-version rejection
and the earlier readiness/mismatch barriers. New/changed GDScript lint/format
and whitespace checks pass. Complete-state serialization, process-history-free
level loading and shop/session integration remain pending. No game build was
handed over, and no device or Linux exported-package gate is claimed.

State-fingerprint implementation direction: retain the legacy replay snapshot
unchanged and add a separately versioned, read-only network serialization. Use
compiler-derived field traversal for the retained setup/current state/world,
so new fields cannot silently evade coverage. Encode primitive integers with a
fixed representation and hash in the bridge. Keep this private to identical
build identities and supported little-endian 64-bit targets; it is not a save
format or a cross-version protocol. Audit observer queues before enabling live
comparisons. No simulation rules or ticks are changed by serialization.

### Conservative diagnostic serialization with compiler field coverage

A new `Sim.network_diagnostic_bytes` traverses the retained LevelSetup, current
SimState, last input mask and entire World through derived field hashing.
Nested state/data types implement Hash so the compiler checks recursive field
coverage, including full RNG arrays/cursors, player and enemy internals, mode
and pending inputs, event scripts, effective tables, effects and carried state.
The legacy replay snapshot/hash implementation remains unchanged.

The collector has a domain/version prefix and a 16 MiB output cap. It is
restricted to little-endian 64-bit targets because Rust primitive slice hashing
may use native representation; pointer-sized scalars are written as eight-byte
little-endian values. Rust Hash traversal is not a stable cross-version format:
only identical source/compiler identities may compare these bytes. No claim of
cross-platform evidence follows from this implementation alone.

The bridge hashes this stream with SHA-256 through
`network_diagnostic_digest`; unloaded, replay/recording, unsupported-target or
oversized states return no digest. This is diagnostic only, not a save/restore
format or a gameplay-only live desync detector. The current world includes
observer/render/audio state, so comparisons require the same queue-consumption
boundary. Presented copies, keep_presented and replay-only bottom positions
are excluded; they do not control simulation rules. Bridge-global star/effects
history and startup loading still need their independent audited setup path.
No Loaded/Ready action has been wired to this diagnostic getter.

Three new Rust tests cover legacy omissions (devices, friction, enemy fire
waits, core effects and per-player pending mice), read-only/repeated traversal,
120 equivalent ticks with presented-state capture enabled on only one side,
fixed pointer encoding and collector bounds. All 39 formats tests pass. The
qualified full simulation run passes 158 cases with one existing ignored case,
excluding exactly the three previously reproduced Windows baseline failures
listed above. This is not an unfiltered green simulation suite or new C parity.

The rebuilt native bridge passes 11 Godot cases across diagnostic digest,
per-player mice, preparation and configuration suites, with no error lines,
failures or orphan nodes and explicit process exit 0. The getter rejects an
unloaded Sim, is repeatable/read-only, detects pending input that the legacy
hash omits, returns to its original value after clearing that override and
changes after a tick. Cargo formatting and changed GDScript lint/format pass.
Clippy passes with only the two previously documented baseline categories
allowed. No Android run, Linux package gate or gameplay/build handover occurred.

Next detached-load step: create a separate native preparation entry point using
the already validated configuration and session-owned mod API. Parse strict
native types/bounds again, construct the normal initial Arcade LevelSetup, and
use Sim::new plus the existing core-effect settings. Initialize rendering-only
stars with a private MT19937 at the original fresh-process seed 5489; do not
read/advance STARFIELD_MT or set PROCESSOR_TYPE/FX globals. Keep presentation
inactive until a later explicit handoff. Compare diagnostics before stepping or
consuming observer queues. This is a preview behind the original shop boundary,
not authorization to skip that shop or display a Ready action.

### Detached initial-level preview

`TyrianSim.prepare_network_level` now strictly reparses the 21-field initial
configuration, validates actual assets/equipment through the attached private
mod API, constructs the normal initial Arcade LevelSetup and uses Sim::new.
It applies the negotiated core effects and private rendering-only starfield
initialization, retaining presented-state capture. The core's usual initial
loop_top still runs as in ordinary loading; no subsequent step is performed.

The private star generator starts at the original fresh-process MT seed 5489.
`Sim.set_starfield` only replaces rendering stars and repeats their initial
advance; it does not modify gameplay RNG. The detached path neither reads nor
advances STARFIELD_MT and does not write PROCESSOR_TYPE or FX. It leaves FX
presentation inactive, so a later gameplay handoff still needs explicit effects
renderer initialization. Existing local load_level and setters remain intact.

`NetworkPreparation.prepare_preview` owns the detached node, rechecks content
before/after loading and captures its diagnostic before any tick/observer
consumption. Repeated preparation verifies the retained state instead of
reloading. Unexpected state changes fail and free the node. Clear, capture
failure and final context release also free it. The RefCounted PREDELETE hook
releases the node directly, since calling another script method during that
notification caused a runtime error in testing.

The original shop entry remains retained and unexecuted. This preview is not
permission to skip purchases/progression, mark the player session loaded,
show Ready or start gameplay. The next integration must negotiate the shop's
result and initialize presentation at a consistent boundary. The diagnostic
still includes observer state; no live gameplay-only desync claim is made.

Tests cover matching previews despite intervening local starfield history,
immutable repeated preparation, processor/loadout values, full-u64 seeds,
mandatory validation, refusal to replace an already loaded node, unexpected
stepping, explicit and automatic cleanup, and native rechecks of bad types,
unsupported devices, invalid seeds/money/levels/equipment and unknown fields.

Final verification: 16/16 Godot cases across preparation, diagnostic digest and
startup pass with no error lines/failures/orphans. A repeat on the same final
sources also passes 16/16 with explicit process exit 0. During development one
post-success teardown run returned a native access violation. The suite now
waits two process frames after releasing Music/Sfx streams; both final runs
exit cleanly. This does not establish the cause of that earlier native crash
or replace device/package validation. Cargo formatting, changed GDScript lint/
format and diff checks pass. Clippy passes with the same two documented
baseline categories allowed. No Android run, Linux exported-package gate or
build handover is claimed.

Next lifecycle step: bind the real startup connection to a session-owned
preparation context in a backend-only node. Both callers explicitly supply the
same selected episode before connecting. Propose through the real validator,
prepare a detached preview only after configuration agreement, and exchange its
actual diagnostic at the untouched pre-step boundary. Expose preview agreement
but no Ready/Start/game-scene action. Stop, failure and node exit must free the
preview and close the transport. The current player lobby remains unchanged;
episode discovery and the original shop's synchronized result still need their
own integration before this can become the player startup path.

The maintainer chose host operation of the original shop/menu while the guest
waits (2026-11-24). Source audit then clarified that two-player Arcade actually
uses MENU_2_PLAYER_ARCADE, the original Arcade Game Menu, not Full Game purchases.
Do not add a purchase flow to Arcade. Preserve Start Level, player-input rows,
Options and Quit with the necessary network ownership/safety adaptation.
The local Arcade Start action passes the last map destination to
campaign_leave_shop; the read-only initial-level resolver now follows that same
choice rather than the Full Game shop's default first destination. This is an
unused-preview correction, not a change to active gameplay or new C evidence.

### Real connection ownership and actual preview comparison

`network_preview_connection.gd` now owns the real startup connection and its
preparation context. Both callers explicitly supply the selected episode. It
proposes through the actual rule/asset validator and compares the actual
untouched preview diagnostics over reliable ENet after configuration agreement.
It exposes preview agreement, not Ready, Start or a gameplay scene action.
The coordinator's LOADED value is internal to this backend diagnostic barrier;
the player lobby is still the connection-only flow. No first-level/menu stage
is silently treated as completed by that name.

Invalid local preparation/proposals, mismatched or altered previews, transport
failure, cancellation and node exit clear the native preview and connection.
The wrapper checks health after synchronous state callbacks, so cancellation
cannot be returned as a successful proposal. Existing startup, menu and local
load code remains unchanged. Episode discovery/selection, the approved
host-operated original Arcade Game Menu and actual live handoff are next.
The guest will wait; no Full Game purchase screen is being added to Arcade.

Verification: 12 cases pass across real preview connections, existing real
startup connections and initial rules, with no errors/failures/orphans and
explicit process exit 0. Tests include real matching content/configuration/
preview agreement, retained original menu entry and unchanged Game state,
invalid-proposal cleanup, altered-preview cleanup, disconnect/exit and callback
cancellation. New/changed GDScript lint/format and whitespace checks pass.
No Android/device or Linux package gate was run and no game build was handed
over. These are two peers in one Godot process over real localhost ENet, not a
two-process, two-phone or internet gameplay test.

Host Arcade menu frontend checkpoint plan: reuse shop.gd's original picture-1
Arcade layout, menu engine, fonts, palette, navigation and Quit confirmation in
a small derived screen. Keep its state outside Game so no local campaign is
started or saved. Difficulty opens this one screen; Start records host intent
and returns to the existing live lobby (still explicitly connection-only).
Fixed input rows show the two phones and cannot cycle local devices. Options
is visibly disabled until its separate network screen is integrated/reviewed.
Do not open the Options child screen in this checkpoint. Android uses release
activation with drag cancellation. No gameplay or Ready action is enabled.

### Host-operated original Arcade Game Menu checkpoint

After the approved host-operated direction, Difficulty now opens
`network_arcade_menu.gd`, a derived original shop/Arcade screen. It reuses the
original picture-1 background, Game Menu title/rows, fonts, palette, menu-engine
layout and Quit confirmation. The small shared `_arcade_item_metadata` hook
returns empty metadata for every existing local menu; only this network screen
uses it to dim fixed player-input rows and unavailable Options. Keyboard/gamepad
navigation skips those unavailable choices. Desktop retains original mouse
selection/activation behavior; Android activates Start/Quit only on release and
cancels a dragged-off press. Phone labels are translated in all six locales.

This screen keeps its loadout, zero credits and selections outside Game. It
reads the selected episode's native script for the original shop song. Start
records a host request, retains the existing peer and returns to the live lobby,
which explicitly still says gameplay is unavailable. It does not launch a local
two-player level, perform a purchase, save a campaign or mark either player
Ready. Input rows cannot change local device assignments. Options/Help children
are not opened before this one-screen checkpoint is reviewed. Quit uses the
original Yes/No box; Yes closes the session. Unexpected scene exit also cleans
up. The guest stays in the connection lobby.

The source framebuffer capture is `build/network-host-arcade.png`. New tests
cover original menu identity, disabled rows, navigation, release-only Start,
peer preservation, unchanged Game episode/campaign/modes, cancelled touch,
fixed input rows and unexpected-exit cleanup. Existing Episode flow tests now
traverse the Arcade screen before returning to the lobby. Locale consistency,
glyph/width and hard-coded-text checks pass; changed GDScript lint/format and
diff whitespace pass. Existing shop/new_game formatter limitations are not
silently rewritten as part of this change.

Final frontend verification: 28 flow cases pass across the network Arcade,
Episode, existing Arcade mouse and local New Game suites. A focused follow-up
passes 10 cases across the final network Arcade tests and lobby suite (two
menu cases overlap the flow run). Both final processes exit 0 with no error
lines/failures/orphans. Quit Yes/No and all translated value/status widths are
also checked. An earlier 28-case process reported success then exited with the
previously observed Windows access violation; the successful repeat allowed the
final cleanup suite to complete. The cause is not established or claimed fixed.
The framebuffer capture exits cleanly too. No Android run, Linux exported gate
or game build handover occurred. Review this Arcade screen before its Options
child or a new frontend step; backend work can continue independently.

Next frontend plan, approved by the maintainer on 2026-11-24: retain the original
eight-row Options screen, with host-local Music/Sound volume and Done active.
Dim unsupported network save/load and local device configuration. Reuse its
original drawing, volume setters/bars, menu navigation and Android release
handling; keep remembered rows and status outside Game's campaign fields.
Done/Back returns to the same host Arcade menu/peer. Unexpected scene exit or
session loss cleans up rather than falling into a local campaign. Review only
this screen before any new Options child frontend. Audio preferences may be
saved locally; no campaign save/load or network configuration change is implied.

### Original host-local Options screen checkpoint

The approved eight-row direction is implemented by `network_options.gd`, derived
from the existing save_menu screen. It reuses original labels, picture-1 palette/
artwork, menu layout, volume bars/setters, keyboard/gamepad/mouse navigation and
Android release handling. Load/Save and Joystick/Keyboard/Mouse rows are dimmed;
Music, Sound and Done are active. Audio changes save the host's local preferences,
not a network campaign checkpoint or a guest setting.

Two small save_menu hooks supply the entry row and unavailable rows. Their
original defaults retain local campaign behavior; the network screen keeps its
remembered row and original zero-credit status in NetworkSession. It does not
consume the local save menu's static entry row or mutate Game's campaign/loadout/
menu fields. Arcade Options is now enabled; Done/Back restores its selected row
and the exact peer object. A fresh Episode/Difficulty flow resets menu rows.
Unexpected exit closes the session, and a lost host returns to a cleared lobby.
No save/load or controller child screen can be opened by this network screen.

Verification: 23 cases report success across existing Setup Options and touch
release suites, network Episode/Arcade and the three new Options tests. New
checks verify both Music and Sound values in active audio settings and the saved
setup.cfg, release-only volume changes, disabled rows, remembered selection,
unchanged local campaign fields/static entry row, peer preservation and cleanup.
The first run exits 0. A final run with added Sound persistence assertions has
clean assertion/error/orphan results but exits with the previously observed
Windows native access violation after the runner reports success. This is
qualified evidence, not a clean final process/package gate or a resolved crash.

The original-framebuffer capture `build/network-host-options.png` exits 0 and was
visually checked. Changed networking GDScript formatting/lint, locale consistency,
hard-coded-text and whitespace checks pass. No Android execution, exported Linux
package gate or game build handover is claimed. Options is the one frontend
screen awaiting maintainer review; playable co-op and Ready/live startup remain
pending. The selected original menu direction does not authorize replacing it
with a compact screen in a later continuation.

Next backend input step: add an explicitly Android touch/tilt-only input policy
and detached paired-tick runner. Existing touch and tilt reduce movement to mouse
deltas in -30..30; gamepad analog axes are outside this initial profile. Reject
out-of-range/malformed values, guest special flags and inconsistent dedicated
special bits instead of clamping remote inputs. Use the approved per-player
mouse API and OR the two new-key flags (the original flag means any key).

Capture hardware once per scheduled tick, retain the captured frame while
waiting/retransmitting, and require both next-tick inputs before one native
step. Preserve negotiated neutral delay prefill but capture that tick's future
local frame before advancing, so no future frame is skipped. Check the native
tick before and after each step; stop on external stepping or invalid inputs.
Use the existing bounded codec/buffer and do not create a new simulation clock,
predict inputs, mutate Game or enable a player scene/Ready action. A future
handoff must explicitly activate this runner only after real startup barriers.

Follow-up backend wiring: after the touch runner passes its native/reference
checks, add a separate gameplay backend derived from the preview owner. Bind
Ready and host Start explicitly to unchanged validated previews, then activate
the runner only after the startup coordinator reaches RUNNING. Multiplex binary
gameplay packets only in that phase and only for an opt-in listener. Keep all
existing connection-only screens and preview-only APIs unchanged. No automatic
clock or player scene handoff is added. Test actual ENet delivery and native
state equality, early-start rejection and failure/disconnect cleanup. This is a
backend simulation milestone, not a claim that phone gameplay is integrated.

Two-process verification step: add an explicitly invoked development probe,
not a player scene. Run host and guest in independent Godot processes over
localhost ENet, with explicit Ready/Start and one advance opportunity per normal
35 Hz physics tick. Record per-tick diagnostic hashes and compare both reports.
Warm up ordinary loading only in the host to perturb its process-global star
history. Reports, profiles and logs stay under ignored build/. Keep the detached
presentation/observer boundary untouched and verify actual process exits; this
still does not constitute Android, internet or player-scene gameplay evidence.

### Android-profile paired input runner

`network_touch_inputs.gd` explicitly scopes the initial runner to the approved
Android touch/tilt profile: devices [0,0], mouse deltas -30..30 and zero gamepad
analog fields. The generic codec still preserves i32 fields; this additional
policy rejects unsafe physical values before native calls. Player 2 cannot send
dedicated-special flags; player-1 special press requires its dedicated flag and
the negotiated dedicated-special option. Original linked-ship/action handling
remains in Rust. Existing local desktop/gamepad input paths are unchanged.

`network_touch_runner.gd` combines this policy, the existing bounded wire/buffer
and the native per-player mouse bridge. It captures a future local frame once,
retains it during stalls/retransmission and refuses to advance even neutral
prefill until that scheduled local capture exists. Each advance requires the
complete next pair and exactly the expected native tick. It applies both mice,
zero analog and the union of new-key flags, then calls the existing native step
once. Missing frames wait without prediction, neutral substitution or new
hardware sampling. Invalid physical data, conflicting duplicates, invalid
windows, external stepping or missing simulations stop the runner. Valid old
session/epoch packets are discarded before applying the current physical policy.
The caller owns the node; the session owner disposes it on stop/failure.

The runner has no clock, transport or player-scene side effects. Activation is
explicit and requires a fresh loaded native node. The 18 codec/buffer/runner
cases pass with a clean process exit. The five new cases include two detached
native peers under delay/reordering/duplication/delayed retransmission and an
independent direct-input native reference. All three match at every one of 180
ticks. This is input-delivery determinism evidence, not new independent C parity.

### Detached gameplay connection and independent-process probe

`network_gameplay_connection.gd` derives from the preview owner and adds explicit
Ready and host Start plus the touch runner. Unchanged content/preview checks
precede those commands; both Ready acknowledgements and the host's Start must
complete before activation. The startup adapter forwards bounded binary OT2N
packets only in RUNNING and only to an opt-in listener; connection-only and
preview-only screens retain their prior behavior. Gameplay failure/disconnect
stops the runner, closes the peer and releases the native node. Capture/advance
remain explicit; no new player simulation clock or scene handoff is introduced.

Eleven cases across real gameplay/startup connections and the runner report
success, including 60 matching native ticks over actual ENet, early/guest Start
rejection, duplicate Ready, malformed physical-input rejection and disconnect
cleanup. Five runner cases overlap the earlier 18-case selection. The process
then hits the known Windows native shutdown access violation; do not count its
internal success message as a clean process gate.

The source-only `tools/network_gameplay_probe.gd` runs independent host and guest
processes with explicit --probe-role/--probe-report arguments. Its driver offers
one advance per 35 Hz physics tick. Reports/logs/profiles stay under build/.
With two ordinary local-level warmups only on the host, both independent
processes execute 120 ticks at 35 Hz and produce identical configuration and all
120 per-tick diagnostic hashes. Neither reports a simulation/transport error.
The host process exits 0; the guest reports completion then exits with the same
native access violation. This confirms the shutdown issue also occurs outside
gdUnit; its cause is still unproven. A two-process simulation result is not a
clean two-process lifecycle/package gate, Android evidence or a complete level.

Diagnostics remain conservative and comparisons in these probes use untouched
observer-consumption boundaries. The backend has no active effects renderer or
phone HUD. Player-menu binding, role-specific live input/render/audio/pause,
level endings/progression, device checks and internet bootstrap remain pending.
The player-facing menu therefore still records preparation intent and does not
launch network gameplay. No build handover or Linux exported-package gate is
claimed; WSL remains unavailable. New/changed GDScript lint/format and whitespace
checks pass. No Rust gameplay or arithmetic implementation changed here.

Next player-flow integration plan: the maintainer chose a shared original-style
lobby Ready check, with episode/difficulty shown on both phones and host-only
Start after both Ready. First support adopting the persistent LAN node without
reparenting/recreating its live ENet peer. Keep its ownership with NetworkSession
and opt startup packet handling into that same connection. Adopt before allowing
normal polling of startup packets on a join, to avoid a protocol-listener race.

Initial compatibility still fingerprints all runtime bytes. On the first valid
configuration only, preparation may recapture the host's chosen episode with the
same copied mod selection. The new identity must equal the hello identity; after
acceptance the configuration stays immutable. This lets the guest wait while
host chooses an episode, without silently changing content or using stale tables.
No player scene is launched by adopting/recapturing a connection.

### Persistent transport adoption and shared lobby Ready checkpoint

The startup adapter can now adopt a fresh persistent LanLobby without
reparenting or recreating its peer. Its discarded default transport is freed;
the adopted node stays with NetworkSession, while stop closes the socket.
Preparation can recapture a later episode on the first configuration only,
using the same copied mod selection and requiring the full identity to remain
unchanged. Accepted configurations remain immutable. Twelve adoption/preparation
cases pass with process exit 0, including exact peer/parent preservation and a
guest initially captured for Episode 1 accepting a later Episode 3 proposal.

NetworkSession now binds the gameplay backend to its persistent menu transport
before host/join polling. The original host Episode/Difficulty/Arcade path is
retained. Arcade Start records intent; when a guest is compatible, the host
builds the initial configuration from the original loadouts/rules and selected
settings. Crypto-generated seed/session bytes do not draw from gameplay RNG.
Both sides validate the proposal, prepare matching native previews and expose
Ready only after comparison. Guest display receives the actual episode and
initial difficulty. Unaccepted host choices remain editable; once proposed,
they require session cancellation to change.

The chosen shared lobby design reuses the original picture-2 layout, fonts,
palette and touch-release behavior. Ready is explicit on each phone. Only the
host sees an enabled Start after both acknowledgements; guest Ready stays dimmed.
Cancel/Back releases the session. Status/compatibility/content errors and actions
are localized in six languages. Host setup captures effective mod preferences
without changing them. Original campaign fields are not used as session storage.

Start currently activates the detached backend at tick zero; it does not open
the player level, poll hardware or advance simulation. The screen explicitly
says the player view is pending/gameplay unavailable. This staged frontend
checkpoint is not a playable co-op claim. Role-specific live rendering/input/
audio, clock handoff, pause and progression remain next. Do not infer completed
player gameplay from the backend's RUNNING protocol phase.

Verification: 19 cases pass across the new shared lobby, existing lobby,
Episode, Arcade and Options suites, with no errors/failures/orphans and explicit
process exit 0. The new host/guest cases verify later episode synchronization,
locked proposal, release-only Ready, blocked early/guest Start, host Start,
unchanged local campaign fields, tick-zero backend activation and cancellation.
Translated normal/tiny-font widths are checked for all new labels/statuses.
Formatting/lint, strict locale consistency, glyph/width and hard-coded-text
checks and diff whitespace pass. The earlier Windows shutdown issue remains
unresolved despite this run exiting cleanly.

Real native-peer tests saved and visually verified the original-framebuffer
`build/network-lobby-ready.png`, `network-lobby-start.png` and
`network-lobby-guest.png` captures. They show the host Ready/Start states and the
guest's distinct episode and disabled Ready after acknowledgement. These are
source desktop captures, not Android phone validation or an exported build.
Review this one shared Ready screen before a new frontend step. The exported
Linux gate and two-phone/internet play have not run; no build was handed over.

### Approved player-view implementation plan

The maintainer approved the original full two-player HUD on both phones, with
each phone controlling its assigned ship. Keep the existing framebuffer,
playfield, fonts and dashboard; do not introduce an enlarged own-player HUD.
Implement this in the following order, preserving the existing local level path:

1. Separate level presentation initialization and post-step presentation from
   native simulation creation/stepping. The ordinary level calls the same
   operations in the same order. Add presentation accessors for level identity,
   title, loadout and processor type so a network view does not overwrite Game's
   local campaign fields to render another session.
2. Expose a borrowed simulation and assigned role only after backend RUNNING.
   The preparation owner remains responsible for freeing its unparented native
   node. A view must never add it as a child, reload it, seed it, fast-forward it
   or free it. Check the borrow before every presentation update. Disconnect
   must detach presentation before any further native method call.
3. Build and verify the shared player view first, without automatically leaving
   the lobby. Use the agreed configuration and freshly read campaign level name.
   Skip local achievements, recording, assists and local effect reconfiguration.
   Start audio locally without writing local volume into simulation state.
   HUD/audio/filter queues are observers and may be consumed only after startup
   comparison. Their consumption means the conservative diagnostic is no longer
   comparable to an untouched preview. Test tick-zero preservation, ownership,
   campaign isolation, both roles and original dashboard rendering.
4. Bind the view to a 35 Hz session clock only after its presentation checkpoint.
   Sample hardware only when a future frame is needed; preserve the frozen frame
   while waiting. Capture the assigned ship's touch/tilt delta with the existing
   movement helpers and existing action ownership. Route guest manual sidekick/
   rear-mode controls from player 2 state; never expose player 1's special to the
   guest. Advance through the backend only and present each executed tick once.
   Audit hitstop/slow-motion scheduling separately from simulation tick rules.
5. Add the explicit lobby-to-view handoff on both peers after Start, guarding
   against unequal scene-loading times and queued inputs. Escape, focus loss,
   transport loss and scene exit must stop or synchronize the session rather
   than opening an unsynchronized local pause/save flow. Specify the original
   pause-screen direction before implementing that separate frontend screen.
6. Verify real ENet peers with rendered views, independent process lifecycles,
   stalls, disconnects and both input roles. Then implement level endings and
   host-controlled Arcade progression through fresh epochs. Do not hand over a
   playable build before the exported-package gate and actual two-phone checks.
   Internet signaling/NAT traversal remains a later documented transport phase.

The first view checkpoint is deliberately detached from the player-menu clock:
it must establish safe reuse of the prepared simulation before live input,
pause, progression or an internet-play claim is introduced.

### Detached original two-player presentation checkpoint

`level.gd` now shares presentation initialization and post-step observation
without creating a second simulation path. Ordinary local loading/stepping keeps
its operations and order. Presentation accessors let `network_level.gd` use the
negotiated level, title and loadout without changing local Game campaign fields.
The network view binds once, only to a running tick-zero backend. It borrows the
unparented prepared node; disposing the view does not dispose that node. Backend
stop detaches/hides the view, and backend tree exit also clears its references.

Both roles reuse HudRenderer and picture 6, including both players' status bars
and the original level name. Local achievements, recording, assists, effect
reconfiguration, direct stepping, fast-forward, hardware polling and automatic
physics processing are disabled in this detached view. Local audio volume is
applied to output without writing it into the simulation. A successful backend
tick may be presented exactly once; repeated or skipped tick presentation is
rejected. Observer consumption starts only after startup comparison.

Twenty cases across gameplay connections, local level entry and Android touch
weapons pass with zero errors/failures/orphans and actual process exit 0. New
coverage verifies both roles at tick zero, unchanged local campaign fields,
disabled direct stepping/clock, single binding, ownership and disconnect cleanup.
Two real ENet peers also match conservative diagnostic hashes after each of 12
backend ticks with the same HUD/audio/filter observation boundary. The unchanged
60-tick ENet case continues to pass. This is same-build rewrite evidence, not
independent C parity or two-phone testing. The earlier intermittent Windows
shutdown issue remains unresolved; this run exited cleanly.

Both original dashboard images were saved under build/network-hud-1.png and
build/network-hud-2.png, inspected and have identical SHA-256 hashes. These are
dashboard framebuffer captures with a black playfield, not live phone captures.
GDScript format/lint and diff whitespace checks pass. The view is not selected
by the player lobby: live clock, assigned touch controls, synchronized entry,
pause, progression and internet transport remain pending. Review this detached
original-HUD checkpoint before the clock/input handoff. No APK or exported build
was handed over and the unavailable WSL/Linux package gate was not run.

### Assigned touch-input checkpoint plan

After approving the detached HUD checkpoint, the maintainer requested commit,
push and continuation. Keep the chosen original full HUD and reuse the existing
TouchFlight, TiltFlight and TouchWeapons implementations. Add an explicit
Android-only input enable to the detached network view; do not enable input or a
clock merely by binding/rendering the view. Feed only real screen touch/drag
events, with weapon-finger ownership before flight-finger ownership, as locally.

Project the existing HUD state into the assigned phone's controls only: the
native HUD already describes player 2's sidekicks/rear mode in two-player play.
Hide those controls for player 1; hide Special for player 2 and when the agreed
dedicated-special option is off. Do not change the full dashboard itself or the
local TouchWeapons path. Steer relative to native player index role-minus-one,
using the existing destination/tilt calculations without new acceleration,
prediction, analog or mouse conversion. Normal fire remains held flight touch.

Capture only when the backend requests a new future input. While stalled, keep
the transmitted frame frozen and retain later touch/button events for the next
capture. Presentation alone must not consume a queued button press. Reset fingers
and pending actions on input disable, disconnect and focus loss; an active input
session losing focus closes rather than opening a local unsynchronized pause.
Test both roles against the existing helpers, delayed capture, button ownership,
tilt, cancellation, invalid lifecycle calls and real native ENet delivery.

Clock audit finding: local boss slow motion comes from thread-local FxRender,
read by Level._fx_tick and Effects.consume_tick. The prepared network simulation
deliberately leaves fx_on false to preserve isolation; enabling the current
global effects path would mix sessions and depend on prior local play. Therefore
do not connect a live clock using that global path. Finish assigned input first;
then isolate/audit session effects and negotiated speed pacing before enabling
the player-menu clock, synchronized entry and pause. No gameplay mechanics change
or presumed equivalence of a replacement timing path is authorized by this plan.

### Assigned touch-input checkpoint results and next timing decision

`network_level.gd` now exposes explicit enable/disable/capture calls for Android
touch. Binding a view still does not enable input or physics. Screen touch/drag
uses the existing flight and weapon-finger helpers. Captures use native player
index role-minus-one and the existing touch/tilt movement calculations; analog
and new-key stay neutral, and normal fire requires a held flight finger. The
view does not read desktop/gamepad bindings or the global auto-fire preference.

`network_touch_inputs.gd` projects the existing HUD into role-specific controls
without modifying the dashboard or native state: player 1 receives Special only
when negotiated; player 2 receives the existing sidekick/rear-mode controls.
Presentation does not consume their queued releases. Capture checks the backend's
need before reading sensors or consuming an action, preserving frozen future
frames and later pending gestures through stalls. Disable/disconnect clears
fingers, pending buttons and tilt calibration. Focus loss while input is enabled
also stops the backend, without entering the local pause/save flow.

Seven focused input cases pass, including comparisons against existing flight
and tilt helpers, per-role control ownership, release-only actions, queued
actions during stalls, explicit Android enable, cancellation, disconnect and
focus loss. Another 29 cases pass across actual gameplay connections, runner,
TouchWeapons, local Android level controls and the native mice bridge. Both
processes exit 0 with zero errors/failures/orphans. The rendered real-ENet case
now samples each view's held touch through capture_network_input and matches
diagnostics after every one of 12 backend-driven ticks. The independent direct
runner/reference and 60-tick ENet cases also pass. Format/lint and whitespace
checks pass. No new phone, package, internet, boss-pacing or C parity claim is
made. The player lobby still does not enable this view or a live clock.

Next proposed timing work (requires express mechanics approval before coding):
give each network simulation its own existing FxRender instance, initialized
from the agreed settings/seed after startup comparison, without rewriting core
FX configuration or RNG. Route its rendering/event consumption and slow-motion
readout to that instance; leave the ordinary local global path intact. Reuse the
existing FxRender frame/update logic and the existing credit-based pacing rule,
using negotiated game speed rather than a phone-local speed/override. Tests must
compare the isolated path with the existing local path for boss events and
slow-motion recovery, demonstrate that interleaved peers and prior local play
cannot change it, and verify no changes to core state/RNG beyond the existing
observer queue consumption. Only then connect a clock and synchronized entry.

Remaining uncertainty: effects state currently owns the boss slowdown ramp and
is shared across simulations. Moving that ownership may affect the real-time
spacing of gameplay ticks if event consumption, frame order or recovery credits
change. The existing detached tests do not cover a defeated boss with a live
clock; the absent c-final reference checkout prevents new independent C timing
evidence here. This falls under AGENTS.md's requirement for express approval of
an uncertain mechanics-affecting adaptation. The proposal preserves the current
algorithms; it does not authorize omitting boss slowdown or changing movement,
damage, collision, balance or gameplay RNG rules.

The maintainer expressly approved scoped effect isolation and pacing adaptation.
Implementation will select an owned renderer only within a network native call,
restoring the previous renderer selection on return (including nested calls and
unwinding). Existing rendering helpers keep their algorithms and local default
renderer; a scoped selector also covers their deeper compositing helpers.
Preparation stores validated presentation settings without activating effects.
An explicit tick-zero presentation start after RUNNING creates the owned
renderer without changing the core diagnostic. Each subsequent native step
consumes FX events into that renderer using the existing frame function/order.
Verify owned/global equivalence through a boss event and full recovery before
adding a clock. Network pacing will keep its own fractional credit, never use
Effects' shared credit or the phone's local bullet-time shortcuts. Normal speed
remains 35 ticks/s; other negotiated original speed presets change calling pace,
not the contents of a simulation step. The hidden display-rate-dependent speed
must remain unavailable to the live network clock until its rate is negotiated.

### Scoped effects and explicit network clock checkpoint

The native preview stores validated presentation settings without activating
effects. `start_network_presentation` initializes an owned renderer only at tick
zero; repeated starts there are idempotent and leave the conservative core
diagnostic unchanged. The network view calls it after RUNNING, before display
initialization. Each native step then uses the existing FX event/frame function
with the existing presented-iteration/time boundaries. No core FX settings,
processor/starfield globals, movement or gameplay RNG are reset by activation.

`FxScope` selects an owned renderer for native instance effects/render calls,
including their deeper compositing helpers, and restores the previous selection
on return, nested calls and panic unwind. Ordinary local loading clears the
network presentation state and retains its default renderer and algorithms.
Damage-number/rumble options remain off in the network renderer because they
are not part of this initial negotiated configuration; no unnegotiated local
options change its effects. Pending FX events remain presentation state, outside
the core diagnostic, and are not a network desync detector.

`network_tick_clock.gd` copies the existing fractional-credit pacing rule with
session-owned credit. The network view requires explicit input and clock enable;
the clock can start once at tick zero and only when physics callbacks use the
negotiated preset rate (14/23/28/35/49 ticks/s). The owner must select that rate;
the detached view never changes global physics settings or honors local CLI
speed overrides. Hidden refresh-dependent speed 6 cannot enable this clock.
Boss slowdown comes from the owned native renderer, without using shared
Effects credit or phone-local bullet-time shortcuts.

A due tick remains due while inputs are missing. Hardware is sampled once for
the future frame; later gestures remain pending and no catch-up credit builds
during a stall. A complete pair advances through the backend once and presents
once. Focus loss/disconnect clears input and clock. An ended level or changed
physics rate disables input/clock, without invoking local campaign progression.
This is an explicit prototype driver, not a lobby-to-player handoff or a pause
protocol. Rendering filters and other presentation globals still need a separate
ownership audit before claiming independent rendered sessions in one process.

Verification on Windows: all 62 active Rust bridge tests pass (3 existing
ignored), including original image-reference cases. New Rust cases compare the
owned/default renderer through a boss event and full recovery with another
renderer interleaved; they also test nested selection/unwind and unchanged core
diagnostic bytes. Three Godot clock cases verify negotiated speed selection and
credit equivalence with the existing Effects rule. Forty Godot network/control
cases report zero errors/failures/orphans, including two real ENet views running
their own physics clocks: one stalls at neutral prefill, preserves its frozen
frame while a finger releases, then resumes with all 24 diagnostic hashes
matching. The process subsequently exits with the previously observed Windows
access violation (-1073741819); this is not a clean lifecycle gate. Another 22
local effects/bullet-time/entry cases pass with an actual clean exit 0.

Rust/GDScript format and GDScript lint pass. Clippy passes with the two previously
documented baseline allowances (`needless_range_loop`,
`mem_replace_with_default`); an unfiltered clean lint is not claimed. The rebuilt
Windows native library is internal test output. No APK/build was handed over,
no two-phone or internet tests ran, and the unavailable WSL exported-package
gate remains unrun. Next: guarded player-menu handoff, entry/exit ownership and
pause/progression, then independent-process/device/internet verification.

### Player-menu handoff implementation plan

The maintainer approved the input/effects/clock checkpoint and requested commit,
push and continuation. Reuse the approved full two-player player view and the
original entry fade. Do not create a new pause/menu design in this step.

1. Add an optional pre-tree scene preparation callable to the existing scene
   replacement path. Rejected preparation frees the new node and preserves the
   old screen. Default callers retain their existing behavior. Bind the session's
   borrowed native node before the player scene enters the tree.
2. Defer the RUNNING-to-player handoff from NetworkSession, checking the expected
   backend identity and current lobby to reject stale callbacks. Mark that lobby
   as handing off so its exit does not close the persistent transport. The owner
   selects the negotiated physics rate and restores the prior rate on all exits.
   Android owns the initial supported input profile; desktop tests may inject a
   platform-name callable, without adding a shipped desktop control profile.
3. Finish the original local entry fade without simulation/input capture, then
   exchange bounded binary READY messages for the current session/epoch/role and
   immutable configuration digest. Only after both views report ready may the
   production player scene enable its clock. Reuse the existing wire READY kind;
   reject malformed/conflicting current messages, discard valid old contexts and
   make duplicates idempotent. Detached backend/clock probes remain explicit.
4. The player scene owns presentation only. Back/Escape and focus loss close the
   prototype session, then return to the existing lobby. Disconnect and first
   level end do the same; do not write saves, abandon a local campaign, open a
   local pause, select the next level or claim synchronized pause/progression.
   Unexpected scene replacement must also release the session. Restore clock
   settings and detach borrowed references before further drawing/stepping.
5. Test host and guest player-menu handoffs with real ENet, delayed view readiness,
   cancellation/stale callbacks, original fade holding tick zero, platform/rate
   gating, input delivery and exit cleanup. Preserve local Game fields and prior
   scene behavior. Update lobby wording to describe a first-level LAN prototype,
   with translated original-font text and no internet or device-validation claim.

This step does not hand over an APK/package. Pause design, later levels,
independent-process shutdown, two-phone checks and internet bootstrap remain
required work in the complete plan.

### First-level player-menu handoff checkpoint

NetworkSession defers handoff only for its expected running backend and current
lobby. The optional scene-preparation callable binds the borrowed native node
before tree entry; rejection preserves the old screen and frees the new node.
Ordinary scene callers keep the default path. The existing lobby marks its exit
as handoff so its transport survives. The owner selects the agreed clock rate
and restores the previous rate on session exit, including unexpected scene
replacement. Production handoff requires Android; a platform-name callable
allows source tests to exercise that route without claiming device validation.

`network_player.gd` reuses the full two-player view, original entry fade and
touch helpers. Once its fade finishes, it sends a binary READY with the current
session/epoch/role, tick zero, control sequence 1 and immutable configuration
digest. Both views must acknowledge before the production scene enables its
clock. This barrier is distinct from the human lobby Ready check. It uses the
existing bounded wire grammar and reliable transport. Duplicate readiness is
idempotent, valid old contexts are discarded, and malformed/current conflicting
readiness closes the session. Detached backend/clock tools retain explicit APIs.

Back/Escape, focus loss, transport failure and first-level end close this
prototype session and return to the existing lobby. No local pause/save flow,
campaign abandonment, achievements or next-level transition is invoked. The
owner retains a diagnostic exit code; stale deferred callbacks cannot reopen a
cancelled session. Normal desktop local play and its scene replacement calls
keep their previous defaults. The six translated lobby footers now describe a
first-level LAN test rather than saying gameplay is unavailable.

Fourteen cases pass across player-menu handoff, existing gameplay connections
and scene-load failure handling, with zero logged errors/failures/orphans and
actual process exit 0. Host and guest source flows use an injected Android check,
hold tick zero through fade/remote-view delay, preserve local Game fields,
deliver held-touch input over real ENet and match all 60 per-tick diagnostics.
The guest case uses negotiated Turbo despite different local settings, and both
exits restore the previous physics rate. Back and focus loss return to the lobby
and release the peer; stale handoff and rejected-scene preparation are covered.
The barrier test covers both roles, duplicates, old context and a conflicting
digest. Natural level completion and synchronized progression were not tested.

Another 26 cases across lobby/Episode/Arcade/Options, touch projection and pacing
report zero errors/failures/orphans, followed by the previously observed Windows
shutdown access violation (-1073741819). Do not count that run as a clean process
gate. The clean handoff run does not resolve this intermittent lifecycle issue.
GDScript format/lint, strict six-language key/format checks, glyph/width checks,
new lobby text widths and whitespace checks pass.

The release native library also cross-compiles successfully for
aarch64-linux-android with the documented NDK and explicit 16 KiB ELF flags;
llvm-readelf reports 0x4000 alignment on every LOAD segment. This is internal
compile/alignment evidence, not an APK, a two-phone run or an exported-package
gate. The native Windows code was unchanged in this handoff checkpoint.
Source dashboard/playfield captures at tick 60 were saved and inspected as
build/network-player-1.png (Episode 3) and build/network-player-2.png (Episode 4).
They are framebuffer composites, not screenshots from phones. No APK/build was
handed over and the unavailable WSL/Linux package gate was not run.

Next required steps remain synchronized pause/exit design, original level-end
statistics and host-controlled Arcade progression through new epochs,
independent-process shutdown, two-phone execution and internet bootstrap.

### Approved synchronized-pause implementation plan and input audit

The maintainer chose the host-operated original Pause menu while the guest sees
the original paused display. Either phone may request pause; only the host may
resume. Host Quit uses the original confirmation; the guest may leave with Back.
Keep the original nine-row Android layout. Music/Sound, Return and Quit work;
negotiated detail/speed and unsupported Help/More/Controls remain visibly locked.
Volume changes stay host-local and must not reapply gameplay settings.

The local pause path resets TouchFlight/TouchWeapons and mouse/new-key capture,
but does not reset the simulation, tilt neutral/filter or pacing credit. Android
ordinary ticks also keep player 1's dedicated-special flag set: player.rs uses
Some(false) to suppress legacy special gestures. Generic zero-mask input would
lose that flag. Preserve it in post-pause neutral frames, with no movement,
fire, analog, new-key or special press. This is the existing Android control
contract, not permission to introduce a new special-activation rule.

Implement and verify in this order:

1. Extend the pure input buffer to configure an absolute start tick, retaining
   the existing zero-start API/default behavior. Add an input-only runner resume
   at the same native tick under the next epoch, discarding unexecuted old
   frames and prefilling the existing delay with profile-correct neutral input.
   Never reload/reseed/reconfigure the native node. Verify unchanged complete
   native diagnostics during buffer reset and equivalence to the existing
   cleared Android input path after resume, including an equipped special.
2. Add a transport-independent pause state machine. On a host pause request,
   commit target tick current-host-tick + input-delay + 1. Reliable ordered ENet
   sends that commit before later host input frames; a peer can reach the target
   but cannot execute beyond it before receiving the commit. A guest request
   asks the host to choose the target. Quiesce new input captures while arming;
   retain already transmitted frames unchanged until the target is reached.
3. Freeze before the target's next simulation step. Exchange bounded STATE
   digests at that exact post-presentation boundary; both must match before the
   host menu opens. Keep the core/RNG/effects tick progression stopped during
   pause. Host resume commits a new input epoch at the same native tick, then
   both reset only their input buffers and exchange new-epoch READY digests.
   No simulation step may resume before both acknowledgements. Old-epoch input
   is discarded; malformed/conflicting/current out-of-order controls fail closed.
   Use bounded control sequence/history and preparation/resume timeouts, with
   no timeout while humans are deliberately paused. Keep all traffic on the
   existing reliable ordered channel; unordered/multiple-channel transport would
   need another ordering audit before reusing this target-tick proof.
4. Integrate the backend's advancement/capture gates and clock without resetting
   the existing due-tick/credit or tilt calibration. Clear held fingers and
   queued buttons at pause/resume, and require fresh flight touch afterward.
   Show the guest's existing PAUSED text; reuse the original frozen host Pause
   menu with locked rows and narrow audio setters. Reuse the original touch
   pause symbol and release hit area; keep local menus/input unchanged.
5. Test pure/adverse control delivery, duplicate/stale/conflicting messages,
   boundary hashes and repeated epochs; native input resume/reference equality;
   real ENet host/guest pause and resume, queued fire/movement, menu audio,
   locked settings, Back/Quit, disconnects and unchanged local campaign fields.
   Save original-framebuffer host/guest pause captures and verify locales and
   formatting. Record actual native process exit codes separately from assertion
   results. No APK handover or internet/device validation is implied.

### Synchronized-pause implementation and evidence (2026-11-25)

The approved screen is implemented in `network_pause_menu.gd`, deriving the
existing Pause menu. The original nine rows, volume bars, quit confirmation,
selection sounds and release-based touch targets remain. Disabled negotiated
detail/speed values use an optional unavailable-row drawing callback in
MenuEngine; ordinary menus retain their existing disabled rendering. Volume
actions use narrow output setters, avoiding broad Setup application to the
simulation or negotiated physics rate. No locale strings were added.

`network_pause.gd` owns bounded controls, exact boundary STATE comparison and
new-input-epoch READY acknowledgements. The backend gates capture/advancement;
the player scene owns the frozen host menu/guest PAUSED display. Resume resets
only the input buffer at the absolute native tick, preserving the borrowed node,
RNG, effect state, tilt calibration and fractional clock credit. Profile-neutral
prefill preserves player 1's dedicated-special flag. This boundary diagnostic
includes observer queues; it is not a general live desync detector or snapshot.

Validation on Windows source:

- Combined pause/input/handoff run: 23 cases passed, process exit 0. After the
  game-over Back guard was added, the three-case real ENet pause-flow suite
  passed again with process exit 0 (two cases overlap that combined run).
- The native runner reference covers 100 ticks with an equipped special,
  resuming at tick 60 on the same node. Complete diagnostics match the existing
  cleared Android input path at every tick; stale input is discarded.
- Real ENet exercises requests from both roles, repeated epochs, original touch
  pause release, frozen ticks/digests, locked rows, local audio, retained clock
  credit/tilt calibration, guest Back and host confirmed Quit.
- Gameplay/view/clock/entry/weapon regression assertions passed all 32 cases,
  followed by the previously observed native shutdown access violation
  (-1073741819). A passing assertion summary is not a clean process exit.
- Original touch Pause alone passed 16 cases with process exit 0 using both
  the committed renderer and the current renderer in separate fresh profiles.
  An earlier combined local Pause run failed the quick-load modal's fixed-frame
  waits; this was not reproduced in either isolated comparison. No test waits
  were changed to hide that result. The full three-suite local Pause retry then
  passed all 30 cases with process exit 0 in another fresh profile. The earlier
  timing failure remains recorded rather than classified as a proven baseline.
- All 14 changed/new GDScript files pass formatter and linter checks;
  `git diff --check` passes. Host and guest framebuffer captures were inspected
  at `build/network-pause-host.png` and `build/network-pause-guest.png`.

This checkpoint supersedes the earlier prototype Back-to-lobby behavior during
active play: Back now requests Pause; guest Back while paused leaves. Focus loss,
disconnect and first-level completion still close the session. Original level-end
statistics/progression, independent-process shutdown, two-phone execution and
internet bootstrap remain next. No APK/package was handed over; the unavailable
WSL/Linux exported-package gate was not run.

### Progression audit and detached Statistics checkpoint (2026-11-25)

The remaining-work checklist and ordered level-completion plan above were
documented before implementation. The maintainer selected the original
two-player debrief/Statistics on both phones, with host-only advance and the
guest waiting. The already approved host-operated Arcade menu follows later;
this checkpoint changes no live level handoff or Arcade menu.

The local path is `level.gd::_finished_level_stats` and
`Game.campaign_level_finished`: it preserves carry and player-2 cash, tests
any-player survival separately from all-player survival, applies collected warp
routes, adjusts difficulty and retains earned loadout before debrief. Afterward
`campaign_after_debrief` runs the campaign script, whose shop/story/bonus/episode
branches cannot be replaced with a level-file increment. Normal all-dead endings
use the existing retry path instead of the successful debrief.

Native loading is currently intentionally initial-only: `network_load.rs`
requires zero cash and difficulty = initial + 1; `network_initial_configuration`
requires the initial equipment and first destination. Local `load_level` instead
accepts campaign initial difficulty, `LevelCarry`, mode/cash setup and bonus
status. The existing seven-value bridge carry includes both players' friction,
held special fire and player-2 sidekick level/series. Adapting this setup for
later detached network levels could affect mechanics if ordering or field
coverage differs. Express approval was requested under AGENTS.md before that
adaptation; equivalence is not assumed. No native loader or simulation mechanics
have been changed in this checkpoint.

Implemented safe preparation:

- `network_level_result.gd` captures a copied final result only for an ended
  simulation at the caller's fully presented tick. It retains both loadouts,
  exact signed 64-bit cash representations, original carry and route/survival
  flags. Reads are bracketed by unchanged native diagnostics. Canonical local
  hashing sorts dictionary keys and uses tagged, length-prefixed values with
  exact integer bits and bounded sizes. No remote Variant decoding is added.
- `debrief.gd` now has explicit data, mode, elapsed-time, background, wait and
  completion hooks. Defaults retain the original local campaign/Endless paths.
  `network_debrief.gd` reuses that renderer with copied session inputs, original
  two-player cash rows, animations, Statistics artwork and touch footer. Only
  host input emits advancement requests; an external coordinator must commit
  each phase after both screens are ready. Future phase commits are rejected;
  duplicate commits are idempotent. The guest uses the existing localized
  host-wait text in the original footer position. No new strings were added.
- The owner may freeze the final frame with the original frozen-level renderer
  without assigning `Game.debrief_frozen`. Detached previews use the existing
  black fallback for the summary; the detailed Statistics uses original pic 2.
  Elapsed seconds are an explicit presentation input; agreement on the host's
  measured value still belongs in the future coordinator, not simulation ticks.

These are detached components, not playable multi-level support. The current
network player still closes on level end. Result/control agreement, live scene
handoff, session-owned campaign cursor, retry/ending routes, next-level native
preparation and new epoch/load/view barriers remain to be implemented and tested.
Do not interpret directly committed view phases in unit tests as wire agreement.

Validation: the combined Windows source run passed 20 cases across six suites
with actual process exit 0: seven new result/view cases and 13 existing local
debrief/Statistics/touch/exit regressions. This covers natural native completion
and repeated read-only capture, copied two-player results, exact 64-bit values,
route/carry preservation, canonical hashing, host-only requests, release-based
footer input, duplicate/future phase commits and unchanged local campaign fields.
The guest footer fits both original font sizes in all six languages. The frozen
live-level handoff is not yet tested; the inspected captures
`build/network-statistics-1.png` and `build/network-statistics-2.png` show detached
Statistics with fixture values. All five changed/new GDScript files pass formatter
and linter checks, and `git diff --check` passes. No new APK/package or Linux gate
is claimed.

### Completion agreement implementation plan (2026-11-25)

Next implement and test result agreement and screen-phase controls independently
of later-level loading. Extend the fixed OT2N codec with distinct LEVEL_RESULT,
LEVEL_READY and LEVEL_ADVANCE kinds, leaving existing input/pause fixtures intact.
RESULT adds a four-byte elapsed-seconds field (72 bytes total); the other two
retain the 68-byte digest payload and use sequence 1/2 for summary/Statistics.
Only the host sends ADVANCE. RESULT sequence is zero, tick is positive, guest
elapsed is zero and all values/lengths/roles remain strict. Existing source
identity checks reject clients lacking this additive protocol extension.

Use a pure per-level coordinator bound to session, active input epoch and role.
Each peer captures its own final fully presented result and compares the same
tick/digest; the host supplies presentation-only elapsed seconds. Permit one
bounded early remote result while the other peer finishes the outstanding input
ticks. Continue only those ticks, then stop; disagreement or a ten-second
agreement timeout fails closed. No result payload is deserialized from the peer.
For each of two original screens, both announce readiness, the host requests
advance and only a host commit releases the phase. Preserve an early host request
until the guest is ready. Duplicates are idempotent; conflicting digests, skipped
phases and guest commits fail. No human-wait timeout applies after agreement.

Wire explicit backend APIs and ENet dispatch/gates to this coordinator, keeping
pause controls separate and respecting pause's current input epoch. Do not
activate a partially wired player-menu transition: the current live player still
closes on level end until final-frame/debrief ownership and continuation policy
are integrated together. Test pure adverse delivery, exact codec fixtures and
real ENet result/phase agreement, including a naturally ended native pair and a
pair that resumed into a new input epoch. No native loader change is authorized
by this plan; its existing scoped mechanics approval remains pending.

### Completion coordinator checkpoint (2026-11-25)

Implemented the additive fixed-size kinds and `network_completion.gd` pure
coordinator. Existing INPUT/STATE/READY/START/PAUSE/LEAVE fixtures retain their
version, sizes and semantics. LEVEL_RESULT is 72 bytes with an exact digest and
host-only elapsed-seconds value; LEVEL_READY/LEVEL_ADVANCE are 68 bytes with
summary/Statistics phases 1/2. The guest cannot send a commit or nonzero elapsed
time. Result comparison covers the canonical record's configuration, final tick,
complete native diagnostic and copied two-player results, without decoding peer
result objects. Valid stale epochs are discarded; future epochs fail.

The backend exposes explicit final-result capture, agreed snapshots/elapsed time,
screen readiness and host advancement. It freezes native advancement at the
local final boundary, or at the early remote result's bounded target while the
other peer catches up. Completion uses pause's current input epoch rather than
startup's original epoch. A natural end supersedes a pending later pause target;
agreement/host-request preparation has a ten-second timeout, while deliberate
human waits after agreement have none. Disconnect/failure clears the owned
result/coordinator and invalidates borrowed views. No simulation setters, native
loading, campaign globals or local save writes are introduced.

The final completion/codec/ENet run passed all 13 cases with actual process exit
0. It includes unchanged original packet fixtures, strict new packet fixtures,
bounded early results, stale/future contexts, duplicate/conflicting controls,
phase ordering, host-only commits and timeouts. Real ENet peers stepped and
presented native ticks through ordinary game over, acknowledged it through the
normal delayed new-key input, and compared final results. One peer was held a
tick behind to verify receiving an early result still permits that final tick.
The same run verified a prior pause/resume moved completion to epoch 2, preserved
final diagnostics through both phase commits, rejected a different level-name
record and cleaned up on disconnect. The initial ENet harness omitted the
original game-over key acknowledgement and timed out; adding that scripted input
resolved it without changing game rules or forcing level end.

The separate gameplay/Pause/debrief/result regression run passed all 20 cases
with actual process exit 0. Together the two final runs cover 33 cases without
errors, failures or orphans. All five changed/new GDScript files pass formatter
and linter checks; `git diff --check` passes. Clean exits in these runs do not
establish that the previously intermittent Windows native shutdown crash is fixed.

These are backend tests. The live player still closes on first-level end; it does
not yet open debrief/Statistics or advance a campaign. The terminal game-over
fixture exercises phase controls directly and does not authorize showing a
successful debrief after death. The final-frame handoff, survivor/retry routing
and host Arcade continuation remain next, with later-level loading still subject
to the pending scoped approval. No new frontend direction, APK/package handover,
physical-device test or exported Linux gate is claimed. The preceding
result/Statistics checkpoint was pushed as `b5e639b`.

### Live first-level Statistics handoff plan (2026-11-25)

Reuse the approved original shared Statistics flow inside the existing owned
player scene. On the final fully presented tick, stop the clock, clear flight
gestures and capture the result once; retain the borrowed native node until the
owner closes the session. Measure host-only wall time from the view-start barrier,
including human pauses, without assigning Game.level_start_ms or changing ticks.
Await matching results before routing: any surviving player opens the original
two-player debrief/Statistics; normal all-dead results retain the prototype exit
without showing a successful debrief. Current initial Arcade validation remains
unchanged; bonus/retry campaign routing belongs to the later cursor adaptation.

Bind and freeze the original final framebuffer before adding the debrief child,
then connect readiness/host requests/commits to the completion backend. Clear
gameplay input and hide its pause target while the original screen owns input.
Preserve focus-loss/disconnect cleanup while the native node remains borrowed.
Freeze/drawing and every screen transition must leave final native diagnostics
unchanged. Handle reentrant backend notifications and failed bindings safely.

Extend the existing completion READY/ADVANCE sequence range to phase 3 for an
internal fade-finished barrier. The view itself retains only its two user-facing
screens. Each peer announces phase 3 only after its original final fade; the host
automatically requests the commit. This prevents session teardown from cutting
off the other phone's fade. For this explicitly first-level LAN prototype, both
then return to the existing lobby. This intermediate exit does not implement or
replace the approved later host Arcade continuation, retry or next-level load.

Test the live controller's result gating, frozen background, both original
screens, host-only input, phase-3 wait, all-dead exit, focus loss/disconnect and
native ownership. Use named fixture results for controlled successful-screen
tests and distinguish them from natural native completion evidence. Re-run the
real ENet completion and existing player/Pause/debrief regressions. No simulation
or later-level loader change, new frontend layout or APK handover is included.

### Live first-level Statistics implementation (2026-11-25)

`network_player.gd` now routes its final fully presented tick through result
agreement instead of immediately closing. It captures once, stops the clock,
clears gestures and retains focus-loss/disconnect handling. The host's private
wall-clock start is recorded at the view-ready barrier; no local campaign timer
or simulation timing is assigned. After agreement, a surviving result binds the
original `network_debrief.gd` as an owned child over the frozen final playfield
and full two-player HUD. The borrowed simulation remains owned by preparation.
The agreed core diagnostic must still match before binding and remain unchanged
by framebuffer freezing. Failed binding/changed state closes safely.

Readiness and host requests now drive the two original screen phases through
the completion backend. READY/ADVANCE phase 3 is the internal final-fade barrier:
both views finish fading before the host commits prototype exit. Phase 3 has no
additional menu or input prompt. The host and guest then return to the existing
lobby; this remains a first-level test, with the approved later host Arcade menu
and campaign continuation still pending the loader/cursor work. All-dead normal
results do not show successful Statistics or invent a retry policy.

Cancellation also guards the original debrief's deferred entry and post-wait
continuations. The network view's original palette-fade loop stops when removed,
so an old disconnected screen cannot fade the replacement lobby. Ordinary local
debrief rendering and navigation remain on their existing default paths.

Validation ledger:

- The initial combined controller/completion/ENet/codec run passed 17 cases with
  process exit 0, including the new fade phase. A separate player-menu/Pause/
  detached-result regression run passed 14 cases with process exit 0.
- After cancellation guards, the controller/debrief/local-regression run passed
  22 cases with process exit 0: five live-controller cases, four detached-view
  cases and all 13 original local debrief/Statistics/touch/exit cases.
- The final cancellation/ENet run passed seven cases with process exit 0,
  including the fifth detached-view test added for removal during an active fade.
  Replacement palette bytes remain unchanged, and removed Statistics do not
  start a late fade or completion callback. Real ENet still agrees final results
  after pause/resume and holds native diagnostics through phase 3.
- All nine changed/new GDScript files pass formatter/linter checks;
  `git diff --check` passes. No native mechanics or loader code changed. Clean
  exits here do not prove the older intermittent Windows shutdown crash fixed.

Successful controller tests use named survival/result fixtures over a real
native renderer; they do not prove a naturally won network level. They verify
single capture from the physics completion branch, result gating, host-only
requests, frozen-frame read-only checks, both screens, waiting for the other fade,
all-dead routing, changed-state rejection and focus-loss detachment. Inspected
captures `build/network-live-summary-1.png`, `build/network-live-summary-2.png`
and `build/network-live-statistics-2.png` use that controlled result data (including
its warp flag). They are not phone screenshots or natural-win journey evidence.
The real ENet terminal tests use original game-over acknowledgement instead.

The preceding coordinator was pushed as `75fd2f6`.
The approved host Arcade continuation, campaign cursor,
retry/bonus/episode paths, later-level native loading and full multi-level
journeys remain next; the scoped loader approval is still pending. No APK/package
was handed over and the unavailable WSL/Linux exported-package gate was not run.

### Detached campaign-continuation proposal plan (2026-11-25)

Next prepare a session-owned, read-only continuation planner. Begin only from an
initial configuration accepted by the existing Arcade rules. Keep a private
campaign-script reader and copies of the initial level/entry/checkpoint metadata.
Validate the final result's canonical digest and source-configuration digest
before deriving any proposal. Cache one accepted result; identical repeated
requests are idempotent, while a conflicting result fails closed.

Derive the next script section from the current script's next_level, overridden
only by the existing collected-warp rule. Use the local campaign's native
adjust_difficulty and run_script calls with the original initial difficulty,
player-1 ending ship, all-player survival, cube count and two-player flag. Keep
the initial choice separate from the current two-player difficulty (+1 at New
Game). Any local difficulty-reference value remains explicitly subject to rule
review before native adoption; it is not an approved network gameplay rule.
Preserve the complete earned record, including both loadouts, 64-bit cash, carry,
lives and survivor flags; do not guess a new native setup or silently project
player-2 equipment into a future loader. Preserve all returned story/map/song/
autosave/mini-game/ending directives as data. Do not skip them or execute writes.

Normal all-dead results produce an explicit retry-required checkpoint proposal
without applying success rewards or difficulty adjustment. Bonus exits follow
the existing survival rule. If the script stops at a shop, expose a separate
preview for the already approved original Arcade Start choice: use the original
last map destination, or shop section + 1 when the map is empty. Keep shop entry
effects attached. No purchase system, menu transition, native load, save write or
live proposal adoption is introduced at this checkpoint.

Test canonical/context rejection and duplicate/conflicting results, all-player
versus any-player survival, ordinary and warp destinations, retry checkpoints,
both players' exact state retention and the Arcade map choice. Compare real
episode/difficulty proposals against the existing native campaign reader and
verify Game/local saves are untouched. Document unsupported or unresolved native
carry behavior instead of treating the pending loader approval as granted.

### Detached continuation planner and rule audit (2026-11-25)

Implemented `network_campaign_cursor.gd` as a read-only initial-level continuation
planner. It shares the initial validator's parsed campaign reader, avoiding a
second script-file read. Results must have the correct configuration context,
canonical hash and native-shaped fields. Proposals retain the whole earned
record, checkpoint and original script effects. Repeated identical results and
Arcade previews return copied cached data; conflicts, malformed state, unknown
stops and wrong parent digests fail closed. Native story/hint PackedStringArrays
are now supported by the bounded local canonical encoder; existing scalar and
integer-array encodings are unchanged.

The original native cube counter wraps as a u8, while the campaign reader clamps
its input to 0..4. The planner preserves the raw 0..255 value and passes it through
that existing API rather than introducing another clamp. A normal all-dead result
produces retry-required data with the original checkpoint/configuration, without
success adjustment. Bonus exit, any-player versus all-player survival, warp
destinations, Arcade's last-map/empty-map choice and ending directives are
preserved as data. No story/autosave directive is executed or silently removed.

The difficulty audit found two important boundaries:

- `new_game.gd::_start_game` sets two-player Arcade's current difficulty to the
  chosen initial difficulty + 1. Continuation's reference floor must use that
  current value, not the unraised menu choice; this was corrected before commit.
- `Game.campaign_level_finished` calls `TyrianCampaign.adjust_difficulty` using
  player 1's equipment-inclusive `total_score`. That bridge calls the one-player
  helper. `tyrian-sim::campaign::adjust_difficulty_mode` separately documents
  two-player thresholds and combined player cash. The existing local call is
  therefore a reference path requiring review, not independent proof of the
  original two-player behavior. The proposal labels its value `local_difficulty`,
  marks successful results `difficulty_rule_review_required`, and marks every
  proposal `requires_loader_adaptation`. No native setup adopts this value.

The native carry/equipment projection and difficulty discrepancy must be resolved
before live adoption; the prior scoped loader approval has not been assumed.
The raw earned record is not a serialized simulation or proof that the bridge's
carry fields cover every original transition. Future integration must also build
the planner from the same verified frozen content context as preparation, agree
proposal lineage on both peers and retain all original menu/story barriers.

Validation: all 15 assertions passed across seven new planner tests, four initial
configuration tests and four result tests. The final combined process then hit
the known Windows shutdown access violation (-1073741819), despite gdUnit's
successful summary. The isolated seven-case planner suite passed with actual
process exit 0. A separate seven-case real ENet/controller regression run also
passed with process exit 0. The planner tests compare all five episodes at six
difficulties (30 route combinations) to the existing native script reader, find
and preserve endings in all five episodes, verify wide cash/carry/player-2 state,
and check both selected Game fields and save-directory file hashes are unchanged.
This is script/reference-call coverage, not new independent C parity or a
multi-level player journey. All three changed/new scripts pass formatter/linter
checks and `git diff --check` passes. No APK/package or exported Linux gate was
run. The prior live Statistics checkpoint was pushed as `7b293e3`.
Live co-op remains the first-level prototype.

### Continuation agreement implementation plan (2026-11-25)

Add distinct fixed-size CONTINUATION, CONTINUATION_ACK and CONTINUATION_COMMIT
messages (68 bytes, existing digest payload). All use a positive final tick and
decision sequence 1/2: completed-level proposal, then original Arcade Start
preview. Only the host proposes/commits; only the guest acknowledges. Decision
2's local candidate must retain the committed proposal-1 digest as its parent.
No remote proposal object, equipment, script or Variant payload is decoded.

Use a pure session/input-epoch/final-tick-bound coordinator. Each peer derives its
own candidate before accepting a digest. A proposal may arrive before the guest
has finished deriving its candidate; retain at most the two bounded decisions,
acknowledging only after local verification. Require proposal -> acknowledgement
-> host commit, with idempotent duplicates, conflicting/skipped decisions failing
closed and a 30-second protocol/preparation timeout after proposal traffic starts.
Human waits between decisions have no timer. Commitment records agreement on
data only; it is never a simulation-load authorization.

Expose explicit backend prepare/propose/query APIs after completion's final fade
barrier. Before and after deriving candidates, verify preparation's frozen
content/client identity and unchanged final native diagnostic. Construct the
planner from that verified context. Recheck the context when accepting controls;
discard valid stale sessions/epochs and reject future epochs, spoofed roles,
wrong ticks, mismatches and premature acknowledgements/commits. Stop/disconnect
clears proposals/coordinator without advancing, replacing or reseeding native
simulation. Preserve the planner's loader/difficulty-review flags.

Test codec fixtures and strict ranges, pure adverse delivery and bounded early
proposals, both original Arcade decision choices and real ENet agreement after
final-result/fade synchronization. Verify unchanged native state and copied
committed data, conflict/context rejection and disconnect cleanup. Re-run relevant
completion, planner and player tests. Keep these APIs detached from the live
first-level player's lobby exit until the approved native/cursor adoption is
implemented. No menu, gameplay, loader or save behavior changes in this step.

### Read-only continuation agreement checkpoint (2026-11-25)

Implemented the three digest-only wire kinds, `network_continuation.gd` and
explicit post-fade backend preparation/proposal/query APIs. Each peer derives its
own sealed candidate, verifies configuration/result lineage and review flags,
and compares the digest. The backend checks the agreed completion digest itself
as well as the unchanged native diagnostic, so a corrupted local result object
cannot silently replace the agreed record. Frozen content/client identity is
verified around candidate derivation and on new controls. Decision 2 is the
original Arcade preview with sequence 2 and the committed decision-1 parent.

Only the host proposes/commits and only the guest acknowledges. Early proposals
wait for local derivation; conflicting/skipped/premature controls fail closed.
The two-entry history handles duplicates without resetting deadlines or repeating
filesystem hashing. New decisions and explicit preparation still reverify the
frozen context. Human waits between decisions have no timer; an active exchange
has a 30-second preparation/protocol deadline. Committed queries return copied
data, retaining loader/difficulty-review flags. Stop/failure clears all candidate
and coordinator references without replacing or stepping the native node.

Validation:

- The final continuation/pure/ENet/planner/codec run passed 23 cases with actual
  process exit 0. Its inherited native completion cases are included in that
  count. Real ENet verifies retry proposals after pause/resume at epoch 2,
  unchanged native identity/diagnostics, copied data, stale-epoch rejection,
  detection of a corrupted agreed result, mismatched candidates and cleanup.
- A controlled shop/Arcade routing fixture exercises both decision exchanges
  and parent retention over real ENet. It does not claim a naturally won level
  or a live campaign journey. Real script/routing behavior is covered separately
  by the planner tests. Four duplicate commit packets leave the instrumented
  filesystem-verification count unchanged.
- The separate player/lobby/Pause/result regression run passed 16 cases with
  actual process exit 0. The two final runs therefore cover 39 distinct cases.
  All nine changed/new GDScript files pass formatter/linter checks and
  `git diff --check` passes.
- An earlier five-case ENet run passed its assertions, then hit the existing
  Windows native shutdown access violation (-1073741819). Later clean exits do
  not establish that this intermittent crash is fixed.

These APIs remain detached from the live first-level player's lobby exit. A
digest commit is agreement on read-only data, not permission to load a simulation
or apply the unresolved difficulty reference. Live host Arcade binding,
cursor/native adoption, retry/ending routes and multi-level journeys remain next.
The scoped mechanics approval is still pending. No APK/package, phone execution
or exported Linux gate is claimed. The preceding planner checkpoint was pushed
as `24de5d4`.

### Approved later-level loader and difficulty plan (2026-11-25)

The maintainer expressly approved: "Approve scoped network loading and two-player
difficulty adaptation." This authorizes the network-only adaptation and its
verification; it does not authorize rebalancing or changing ordinary local play.
The earlier pending-approval notes above are historical and superseded here.

Implementation order and audit boundaries:

1. Preserve the strict initial configuration and prepare_network_level APIs.
   Add a distinct detached continuation loader with a validated 21-field level
   configuration, exact seven-value carry and bonus-level flag. Accept adjusted
   difficulty, full u64 cash and both ending equipment sets. Treat player 1 rear
   power and player 2 front power as the existing byte-sized lives counters,
   including zero; retain ordinary 1..11 validation for actual weapon powers.
   Continue validating named catalog entries and real/modded level data.
2. Retain existing setup order: load tables/level, original initial difficulty,
   two-player modes/equipment/cash, processor/effects, carry and mod application,
   then create the simulation, private stars and presentation. Require a fresh
   native node; never reload or mutate the old running/ended simulation. Add an
   opt-in core constructor so full player-1 cash and player-2 sidekick carry are
   present before HUD initialization and loop_top. The ordinary constructor's
   behavior must remain unchanged. Preserve friction/special-fire bits exactly;
   do not invent a new alive/revival rule or restore unrelated transient state.
3. Add a network-specific native campaign difficulty method using the existing
   software-arithmetic two-player helper and combined cash. Preserve raw unsigned
   cash via strict hexadecimal strings and the core's wrapping currency
   arithmetic. Keep the existing local one-player bridge unchanged. The network
   continuation planner may then record the approved network difficulty separately
   from the audited local reference and remove only its difficulty-review marker.
4. Build a separate strict GDScript next-level request from a sealed continuation
   proposal, original configuration, explicit agreed seed and script level stop.
   Retain carry, source/parent lineage and bonus flag; reject shops, story-only
   stops, mini-games and retry/episode transitions until their respective owners
   handle them. Do not weaken startup validation or infer a new input epoch.
5. Verify core default-path equivalence, cash/lives/sidekick/friction/special
   restoration at tick zero, tick/RNG equality against reference setups, and
   deterministic repeated loads. Verify difficulty threshold boundaries,
   monotonicity, combined cash and u64 edge cases. Test native API strict rejection,
   private effects/peer isolation, unchanged old node and two peers preparing the
   same next level. Rebuild the Windows library before Godot tests; cross-compile
   ARM64 where available and report actual exits and unavailable package checks.
6. Only after adapter checks pass, integrate fresh owned next-level preparation,
   proposal/load/view-ready barriers and the approved host Arcade continuation.
   Keep old views detached before freeing their native owner. This loader
   checkpoint alone must not be described as completed multi-level gameplay.

The audit found that LevelCarry's existing bridge has seven values: four friction
counters, held special fire, and player-2 sidekick level/series. World startup
currently restores sidekick progression only for Endless. The network opt-in
path will restore that carried progression before draw_options, without changing
ordinary campaign/Endless startup. Full u64 player-1 cash likewise must precede
credits_start and startup script evaluation; a post-load setter is insufficient.
The local c-final tag is unavailable, so comparisons with existing core/reference
paths and covered frozen goldens are not new independent C transition recordings.

### Fresh continuation ownership implementation order

After adapter validation, add a detached preparation fork before changing the
live player. The old context must retain its ended native node while a fresh
context captures the same selected content, compares the complete source identity,
builds the next request from the locally sealed proposal and explicit agreed seed,
validates continuation equipment and prepares its own tick-zero native node.
Retain the request/script/parent lineage in copied accessors. Repeated preparation
must reverify the new diagnostic. Reject different requests, source edits and
unsupported script effects. Test independent peers, old-node lifetime, new-node
cleanup, no Game/save writes and unchanged strict initial validation. Only then
add the network load/activation barrier and scene ownership transfer; these remain
separate from this detached fork and must not reuse the ended runner or input epoch.

### Detached loader checkpoint (2026-11-25)

Implemented the approved Rust opt-in constructor and fresh-node native
`prepare_network_continuation` API. They preserve full player-1 cash before
credits_start/loop_top, carried player-2 sidekick progression before HUD drawing,
the existing friction/special bits, both equipment sets and zero/byte-sized lives.
Ordinary construction and the strict initial loader keep their existing rules.
The separate campaign API applies the existing software-arithmetic two-player
helper to the wrapping sum of both unsigned cash counters. The planner records
`network_difficulty` alongside the unchanged `local_difficulty` audit reference;
its difficulty-review flag is now resolved. Loader adaptation remains marked on
the read-only proposal until an actual request is prepared.

`network_next_level.gd` builds copied, sealed requests from a locally derived
level proposal, its source configuration/result/parent and an explicit agreed
seed. Initial configuration validation is unchanged. New validation allows only
the two lives counters to depart from weapon power bounds, adjusted difficulty
and the existing network device/pacing profile. Invalid gear still fails native
catalog checks. Shops, retries, episode/title/eof stops, mini-games, story screens
and pending autosaves are refused here; their owners must handle them first.
No story, save, epoch or progression effect is silently applied.

`NetworkPreparation.fork_continuation` captures independent frozen content and
source identity, validates the request and owns its fresh tick-zero preview.
The old node stays alive. Returned request/entry/configuration data are copies;
clearing/failing one fork releases only its own native node. Startup validation
cannot replace a continuation's accepted configuration.

Validation of this checkpoint:

- Four new core tests passed: ordinary constructor equivalence over three
  episodes, exact carried state before the first tick, independent carried-peer
  ticks/RNG, and unsupported-profile rejection.
- All native bridge unit tests passed: 64 passed, three existing ignored tests.
  The new helper tests cover strict carry/money parsing, the 62,500 combined-cash
  threshold, monotonicity, wrapping sums and existing extreme-value conversion.
  One initial test incorrectly expected huge cash to saturate difficulty; the
  audited core helper instead converts through its existing wrapping i64 path.
  The adapter retains that behavior rather than changing arithmetic policy.
- Strict frozen two-player respawn/link/linked recordings match all groups and
  level endings: 7,197/7,197 ticks across three recordings. This does not prove
  new independent C parity for later-level transitions.
- The final loader/planner/preparation Godot run passed 21 tests with actual
  process exit 0, including fresh fork lifetime/cleanup, two-peer diagnostics,
  unchanged old node, malformed requests/catalog entries and separate local vs
  network difficulty. Formatter/linter checks pass for all six affected scripts
  and tests; Rust formatting and scoped clippy pass with the two pre-existing
  lint exceptions documented in prior checkpoints.
- Windows release and Android ARM64 release builds succeeded. No APK, device
  play or exported Linux journey/smoke gate is claimed. The intermittent native
  Windows shutdown crash remains unresolved despite these clean exits.
- The five-case ENet continuation/completion regression passed assertions on
  both runs. The earlier run exited 0; the final run after the preparation-fork
  change exited -1073741819 (0xC0000005) during shutdown, after gdUnit reported
  success. The final process run therefore did not pass cleanly. It reproduces
  the pre-existing shutdown issue; this checkpoint does not establish its cause
  or fix it. No assertion failures or orphan nodes were reported.

The live first-level player still exits after Statistics. Next: bind the new
owned preparation to an explicit load/digest/activation barrier, allocate a fresh
input epoch, adopt later-level campaign cursor context, and detach old views
before releasing their owner. Then connect the already approved host-operated
Arcade progression and verify a real multi-level journey. No further mechanics
approval is needed for the scoped adaptation implemented above.

Live integration must also explicitly adapt consumers that currently accept only
initial configurations: touch policy/runner activation, HUD/view binding and its
Ready digest, result capture, and cursor begin/adoption. They must select the
continuation grammar only for an agreed owned request, retaining strict startup
validation. Pause/resume epochs and delayed old-level packets must remain distinct
from the new tick-zero epoch. NetworkSession's current scene-exit hook stops the
backend, so planned replacement needs a guarded detach/adopt path before its old
view exits. The detached fork does not bypass any of these existing checks.

### Next-level load agreement implementation plan (2026-11-25)

Before scene replacement, add a pure bounded load coordinator and explicit
backend APIs. Bind one load attempt to the committed continuation decision,
session, current post-pause input epoch and final presented tick. Reserve exactly
epoch+1 for the next tick-zero runner; reject overflow. The host offers an exact
u64 seed, both peers fork their own locally derived committed proposal, and each
announces a digest covering proposal, seed, next epoch, copied request and native
tick-zero diagnostic. Only matching loaded announcements permit a host activation
control. Guest activation requires its own successful preparation and both loaded
announcements. No native node is stepped, adopted, freed or exposed to a new view
by this coordinator. Stop/failure releases only the pending owned preparation.

Use three new fixed-size gameplay controls: seed (44 bytes), loaded digest (68)
and host activation digest (68), retaining the existing 72-byte cap. Bind sender
roles and decision sequence 1/2, reject malformed/conflicting/premature controls,
ignore stale sessions/epochs, and preserve idempotence without resetting the
30-second active-exchange deadline. No deadline runs before the explicit host
offer or after commitment. Independently reverify frozen content, agreed final
result/native state and pending preview before load/activation operations. Reuse
the existing transport with no remote object deserialization. Test pure protocol
ordering, duplicates, timeout and context rejection, then real ENet with native
forks, mismatch cleanup, old-node lifetime and no change to the ended runner.
Live flow/cursor/view ownership migration remains the subsequent operation.

### Backend load barrier checkpoint (2026-11-25)

The preceding detached loader checkpoint was committed and pushed as `3cdcbba`.
The next source change adds `network_level_load.gd`, plus gameplay controls
LOAD_SEED (13, 44 bytes), LOAD_READY (14, 68 bytes) and LOAD_ACTIVATE (15, 68
bytes). Header version and maximum size remain unchanged; the existing complete
client-source identity prevents mixing this client with an older implementation.
The seed payload is its exact eight hexadecimal-decoded bytes. Loaded/activation
digests cover the independently derived proposal, exact seed, reserved next epoch,
full canonical request digest and tick-zero native diagnostic.

`prepare_next_level(sequence, seed)` is host-only and requires a locally committed
level continuation after phase-3 fades. The guest independently derives and
prepares the same committed candidate when the offer arrives. `next_level_loaded`
requires matching local and remote diagnostics; `commit_next_level_load` is an
explicit host operation that rechecks the ended result/core/content and pending
preview. `next_level_load_committed` records authorization only. The copied
`next_level_request` accessor does not transfer ownership or expose a borrowed
native node to a view. Epoch+1 is reserved in the coordinator, not installed into
the old runner. Neither ticks nor original view ownership change at this stage.

Controls bind the old final tick/current input epoch and decision sequence.
Wrong/future contexts, changed seeds/digests, premature activation and timeout
fail closed. Duplicate history is bounded to this single load and checks conflicts
without repeating filesystem verification or extending the deadline. Either
backend stop/failure releases its pending preparation. The original ended node
remains alive during healthy agreement, and normal session failure releases it
through the existing owner/view cleanup path.

Pure load/codec/continuation suites passed 17 test cases; that process
then reproduced the existing native shutdown access violation (-1073741819).
An initial test-discovery error from method calls in GDScript constant initializers
was corrected to literal fixture strings before this run. The new native ENet
case uses a controlled level-stop proposal after a natural all-dead terminal
result, so it does not claim a successful campaign journey. Live progression,
cursor/view/runner adoption and later-level UI remain unconnected.

The final ENet run passed six cases (the new load case plus five inherited
continuation/completion regressions), with no errors, failures, skips or orphans
and actual process exit 0. The load case verifies host-only offer/activation,
post-pause epoch 3 reservation, identical independently prepared native requests,
untouched old ticks/nodes/views during agreement, copied request data, duplicate
activation without extra filesystem checks, stale-seed rejection and changed
pending-preview detection with cleanup on both peers. The pure suites verify
request/state/proposal mismatches, premature controls, codec roles/sizes/types,
context/epoch overflow and deadlines that duplicate packets cannot extend.
All five changed/new GDScript files pass formatter/linter checks and
`git diff --check` passes. These clean ENet exits do not resolve the intermittent
shutdown failure seen in the pure run. No native rebuild was needed for this
GDScript-only checkpoint; no APK, phone play or exported Linux gate is claimed.

### Fresh runner adoption plan (2026-11-25)

The load-barrier checkpoint was pushed as `c163126`. Next add explicit backend
adoption, without changing the live Statistics/Arcade scene flow yet. Extract
the continuation configuration grammar into a small dependency-only module so
result/cursor/input consumers can select it without circular preloads or weakening
initial validation. Add a sealed-request runner entry point; keep ordinary
activation strict. Carry the selected profile through frame validation and result
capture; adopt the request's real script context into a fresh campaign cursor.

Register weak view borrows at binding and release them at detach/exit. Adoption
requires committed load authorization, unchanged ended result/core/content,
unchanged pending tick-zero diagnostic and no remaining old view borrows. Build
fresh runner/pause/cursor objects before replacing the preparation owner. Use the
reserved epoch+1, tick zero and the agreed request's configuration and metadata;
reset view/result/continuation/load state, then release the detached old owner.
Keep the persistent transport/startup handshake separate from the active gameplay
epoch. All future pause/result/load controls use that active context.

Permit one correctly bound next-epoch view Ready to arrive before local adoption,
only after local load commitment, with exact next-config digest. Stage it without
stepping or marking the old view ready. New-level input capture and advancement
remain blocked until both fresh views are ready. Ignore old-epoch controls after
adoption. Test rejection while a view is borrowed, safe detach/lifetime, two-peer
adoption with staggered Ready delivery, tick/RNG equivalence, pause/resume in the
new epoch, copied later-level metadata/result capture and strict initial APIs.
Use the already chosen original two-player HUD; this step adds no new layout.
Live scene replacement and the approved host Arcade route follow separately.

### Backend adoption checkpoint (2026-11-25)

Implemented explicit `adopt_next_level`, weak view-borrow registration and release,
fresh continuation runner/pause/cursor creation, and a separate active gameplay
context. The persistent startup transport remains connected. Adoption refuses
while an old view is bound; detach/exit removes its borrow and disconnects the
old callbacks. It rechecks the ended result/content, pending preview and sealed
request, constructs replacements, then rechecks snapshots around script parsing
and compares the request/state against the already committed load digest. Only
then does it swap owners and free the old preparation. No simulation tick occurs
during adoption.

The new runner starts at tick zero in the reserved epoch, with a fresh input
buffer. It requires the continuation-specific sealed request; ordinary activation
keeps strict initial validation. `network_level_configuration.gd` centralizes the
continuation grammar without circular dependencies; the existing next-level
builder delegates to it. Input policy, result capture and campaign cursor adoption
select that profile explicitly. The original view binds the adopted request's
real level metadata instead of the initial destination. Initial APIs and the
existing original two-player HUD remain unchanged.

One valid next-epoch view Ready may be staged while the peer still owns its old
ended view, but only after local load commitment and with the exact next config
digest. Adoption preserves that staged fact while resetting all old view/result/
load state. Fresh capture/advance are blocked until both new views are ready.
Old-epoch controls are discarded after adoption, including before the new view
barrier has finished. Pause/resume and later results/continuations use the adopted
epoch/configuration and script context.

Validation:

- The loader/runner/cursor run passed 28 executed cases with actual process exit
  0; counts include inherited loader cases exercised again in the new suite.
  New tests compare 80 ticks from independent carried runners and verify strict
  initial activation, sealed-request rejection and later-level result/cursor
  digest selection.
- A full seven-case ENet adoption/load/continuation/completion regression passed
  with actual process exit 0. Its controlled next-level fixture verifies refusal
  with old views attached, safe native lifetime, staggered adoption and early
  Ready staging, original new-level metadata, equal native diagnostics through
  35 new ticks, new-epoch Pause/Resume and stale result rejection. It uses a
  controlled level-stop proposal after natural all-dead completion, not a won
  multi-level player journey.
- After tightening the final pre-swap snapshot/digest guard and bonus-flag
  validation, 24 view/result/adoption cases passed with exit 0, followed by two
  focused request/cursor tests and the focused ENet adoption case, also exit 0.
  Inherited tests were excluded from the focused commands rather than rerun.
- Initial failures came from missing summary fields in a fake result and a test
  profile path containing unresolved parent components. The fixture and command
  profile setup were corrected; final commands use absolute normalized profiles.
  All eleven changed/new GDScript files pass formatter/linter checks and
  `git diff --check` passes. No native rebuild, APK, physical-device run or exported
  Linux gate is claimed. Clean exits do not establish that the pre-existing
  intermittent native shutdown issue is fixed.

At this checkpoint these backend APIs were not yet invoked by the live first-level Statistics exit.
Next wire NetworkSession's guarded scene replacement and the approved host-owned
original Arcade continuation, including its waiting guest. Before live later-level
completion, adapt debrief binding to the explicit continuation profile; preserve
the current strict initial binding. Handle story/autosave effects, retry and
episode-ending routes through their own owners rather than bypassing the request
builder's existing refusals. No new frontend layout or mechanics approval is
needed to reuse the directions already selected for this scoped work.

### Live continuation scene plan (2026-11-26)

The adoption checkpoint was pushed as `bd727eb`. Reuse the already approved
host-operated original Arcade menu, its original Options screen, waiting guest
lobby and original two-player HUD; no new layout is proposed. After both final
Statistics fades, NetworkSession owns a deferred progression state machine:
derive/agree decision 1, open the host Arcade menu for a shop while the guest
waits, agree decision 2 after host Start, then offer/load/activate/adopt a fresh
level and replace each waiting scene with the original player scene. Direct
level stops can proceed through the same load/adoption path without an extra
shop. Normal all-dead completion retains the current exit. Retry, episode/title/
eof stops and pending story/autosave/mini-game effects must exit explicitly rather
than silently skip their owners. Read-only native route inspection confirms
episode 1 section 4 is a shop with no such effects in this two-player context.

Queue every scene-changing operation outside backend signal delivery. Check
backend/scene identity, Android platform and session state before each operation;
detach the old player and release its borrow before replacing it, and guard the
existing scene-exit hook so an intentional interlude does not stop the session.
Keep ended native ownership through the menus until committed adoption. Preserve
the original engine-rate restore value across successive levels. Guest waiting
and host loading reuse existing lobby labels with disabled startup actions;
Arcade Start is the explicit host progression action, not a second startup
negotiation. Disconnect, cancel, focus loss or failed preparation stops the
session and clears pending work without reviving a stale scene callback.

Render both earned cash values in the original Arcade/Options positions without
mutating Game's local campaign/loadout/save data; retain fixed phone assignments
and disabled purchases/save/load. Add an explicit continuation debrief binding
profile, selected only by an adopted backend. Preserve strict initial binding.
Test deferred routing, ownership and stale-callback rejection with controlled
session fixtures; exercise the original menu's Start/Options actions and guest
waiting state; retain real ENet native adoption regression coverage. A controlled
successful-result fixture is not evidence of a naturally won multi-level journey
or two physical phones, and the validation report must distinguish them.

### Live continuation checkpoint (2026-11-26)

The live Statistics phase-3 callback now requests continuation from NetworkSession
once, disables old input and retains the ended native owner. Session progression
uses deferred, generation/backend-checked work: agree decision 1, reuse the host
Arcade menu for a shop with the guest in the existing waiting lobby, agree the
host Start choice, offer/load/compare/activate the next level, detach the old view,
adopt the prepared owner and replace each waiting scene with its new player.
Direct level stops use the same load/adoption route. Startup Ready/Start cannot
be reused during this interlude; the approved host Arcade Start is the action
that proceeds, followed by the existing machine load and two-view barriers.

The original Arcade/Options layouts render copied earned equipment and exact
unsigned cash text. Fixed phone assignments and disabled purchase/save/load rows
remain. No Game campaign/loadout/save state is adopted into the local profile.
An explicit continuation profile now binds later-level debriefs; default initial
binding stays strict. The original physics-rate restore value survives successive
player scenes. Intentional old-view exit cannot stop the new player; unexpected
exit defers backend cleanup outside Godot's tree-removal callback and binds that
cleanup to the exited backend. Cancel/focus loss/disconnect clears pending work;
stale generations and scene replacement cannot revive an old progression.

Normal all-dead results retain their exit. Story/autosave/mini-game effects,
retry, bonus-death and episode/title/eof routes remain incomplete and are not
silently applied. The source now links supported continuation, not every campaign
path. No new frontend direction was needed: it reuses the already selected
host Arcade/Options, guest lobby, original HUD and shared Statistics directions.

Validation:

- The final session/menu/Options/debrief/player run passed 24 cases, with no
  errors, failures, skips or orphans and actual process exit 0. It covers host
  and guest routing, one-shot decisions/load requests, stale generation and
  cleanup callbacks, focus cancellation, unsigned cash text, rate restoration,
  changed earned-cash rendering, original Options navigation, continuation Start
  returning to the same session, explicit debrief binding and the player phase-3
  continuation callback firing only once.
- A focused real-ENet scene test passed with actual process exit 0. Two actual
  session drivers agree the original episode-1 section-4 shop and Start route,
  retain old native ownership through their interludes, replace both player
  views using the new runner adoption, and match native diagnostics through 35
  ticks of the next level. The interlude scenes are fixture nodes; the original
  Arcade/Options/lobby widgets are exercised separately above. The native scene
  test uses a controlled successful-route candidate after natural all-dead
  completion, bypassing the player's surviving-result UI condition. It does not
  establish a naturally won multi-level or two-phone journey. Inherited ENet
  regressions were excluded from this focused command; earlier checkpoints
  record their full runs.
- The first scene test reached teardown but reported busy-parent removal errors
  and exited with a native access violation. The unexpected player-exit callback
  was freeing a sibling backend during tree removal. Deferring identity-bound
  cleanup removed those errors in the final run. This concrete fix does not
  establish that the earlier intermittent Windows shutdown issue is resolved.
  An initial pure fixture also dereferenced a backend that had correctly been
  freed on failure; it now checks lifetime directly.
- All ten changed/new GDScript files pass formatter/linter checks;
  `git diff --check` passes. No native rebuild, APK, physical phone run or
  exported Linux journey/smoke gate is claimed.

Next verify an independently running, naturally won multi-level journey and
complete original story/autosave, retry/bonus-death and ending-route ownership
before describing this as full campaign co-op. Internet bootstrap remains a
separate unfinished part of the original plan.

### Bonus-result and story ownership plan (2026-11-26)

The live scene-flow checkpoint was pushed as `7cf7339`. The maintainer selected
"Original screens on both; host advances" for network story and episode-ending
presentation. This reuses original screens and host-owned progression; no second
confirmation step is added. Implement one presentation checkpoint at a time.

First resolve the bonus-result gate. Local level.gd/Game.campaign_level_finished
and the existing campaign cursor use source-level bonus/normal_bonus context to
continue after an all-dead bonus result; the network player currently exits before
that planner can run. Add a backend query sourced only from the adopted, agreed
request's source-level bonus flag and agreed completion. Do not confuse the
result's bonus_level warp-pickup flag with source-level bonus context. Permit the
existing debrief on both phones for this context through an explicit opt-in
binding flag, requiring the continuation grammar. Keep normal all-dead and strict
initial bindings unchanged. Test both source bonus types, ordinary game over,
warp-flag non-equivalence, debrief binding and the same planner continuation.
No core setters, life-counter restoration or simulation timing changes are part
of this presentation/routing adaptation.

Then inspect the original story renderer's display/input/global-state boundaries
and document the first network story checkpoint before editing it. Use locally
derived agreed script data, original rendering and bounded page readiness/host
advance controls. Guest input must not advance a page; neither peer may start
the next native level before both presentation owners finish. Keep story state
session-owned rather than writing Game's local campaign/profile. Pending autosave,
retry, score/achievement and episode-finalization effects need explicit owners;
choosing the story layout is not evidence that those effects are implemented.

### First story presentation checkpoint plan

Implement a detached network story view before transport/live routing. Bind a
copied, locally agreed script/source digest and role; allow bounded original
display directives for level/shop stops only. Episode finalization remains a
separate owner even though its shared presentation direction is approved.
Expose per-directive ready/digest and host advance-request signals plus strict
owner commit and finished boundaries. Noninteractive directives request automatic
advance only after rendering; original text pages accept host input, while the
guest waits. Early local animation skipping cannot advance a peer's unfinished
page. An eventual coordinator must wait for both ready signals before committing.

Reuse story_screens.gd rendering through small virtual accessors for its two
static palette/text-context flags, text prompt and completion wait. Defaults must
preserve local story behavior; the network subclass owns independent context and
never calls the local Game story/episode/profile completion hooks. Guard canceled
coroutines against drawing into a replacement screen. Compare original/network
rendered frames, verify guest input cannot advance, reject malformed/out-of-order
commits, and test separate contexts and removal. This view alone does not consume
the script effects or authorize the next-level request builder to skip them;
wire agreement and live routing remain later checkpoints.

### Bonus-result and detached story checkpoint (2026-11-26)

The network player now permits the existing original debrief/Statistics handoff
after all-dead completion of an adopted bonus or normal-bonus source level. The
backend query requires agreed completion and the adopted request's source bonus
flag. It does not infer this permission from the result's bonus_level warp flag.
Debrief binding requires explicit continuation and bonus-completion flags for an
all-dead result; ordinary all-dead and default initial bindings still reject it.
No life counters, core state, timing, RNG or difficulty rules changed. A naturally
played bonus-death continuation remains unverified.

The maintainer approved original story/episode-ending screens on both phones,
with host-only advance. The first presentation checkpoint is implemented as
`network_story_view.gd`, a detached subclass of the original story renderer. It
accepts copied bounded level/shop display scripts and a source digest, publishes
per-directive readiness/digests and host advance requests, and accepts strict
owner commits. Guest input cannot advance or skip a page. Noninteractive screens
request automatic advance; text pages retain host input and original animation,
but an eventual coordinator must wait for both phones before committing. Palette
bank/warning context belongs to each view rather than local story static state.
Guest text uses the existing localized waiting prompt in the original position.

Small virtual providers in story_screens.gd retain the existing local defaults
for context, prompt and completion wait. Canceled network fades stop changing the
shared framebuffer/palette, and canceled original screen continuations do not
clear a replacement frame. No network view calls Game's local story, score or
episode-finalization hooks. Episode-end, autosave and mini-game scripts are
refused at this checkpoint. The view grants no network authorization and does
not mark story effects consumed or relax next-level request validation.

Validation:

- Bonus/debrief/player/planner suites passed 21 assertion cases without errors,
  failures or orphans, followed by the previously observed Windows shutdown
  access violation (-1073741819). The process did not exit cleanly. Tests cover
  both phone roles opening Statistics from explicit bonus context, ordinary
  all-dead exit, warp-flag non-equivalence, strict binding and planner routing.
- The final story-view/touch run passed 14 cases and the full existing local
  story/ending suite passed six cases, both with actual process exit 0. The new
  cases bind a real native two-player story script, compare the host's indexed
  frame with the original renderer, keep guest input from advancing, verify
  context/copy/commit boundaries and preserve replacement pixels/palette after
  both an interrupted fade and a post-fade continuation. The comparison uses
  sequential renderers because the original in-process VGA surface is shared;
  concurrent fixtures verify ownership and page control, not independent GPU
  surfaces. Local regressions cover warning pages, episode/name/score handling,
  two-player saves and Timed Battle. Headless virtual-keyboard warnings do not
  establish physical Android IME behavior.
- An initial frame comparison incorrectly ran both phone renderers on the same
  shared VGA surface; it was corrected to compare frames sequentially. No golden
  reference was regenerated. All eight changed/new GDScript files pass formatter
  and linter checks and `git diff --check` passes. No native rebuild, APK, physical
  phone run or exported Linux journey/smoke gate is claimed. Clean story exits do
  not establish that the intermittent native shutdown issue is fixed.

Next add bounded story readiness/host-advance packet agreement, session-owned
context and agreed entry backgrounds, then connect the view to live script
effects without skipping autosave, retry, score/profile or episode-finalization
owners. The selected presentation direction persists for that work; it need not
be requested again. Story transport, live story routing and episode-finalization
effects are not implemented by this detached view.

### Story page agreement plan (2026-11-26)

The preceding checkpoint was pushed as `8549efd`. Add a pure story descriptor
shared by the view and coordinator: copied bounded script, agreed source proposal,
normalized session warning/bank context, and explicit locally supplied entry-frame
digest. The backend requires a real digest from its presentation owner; the
standalone view may retain an explicitly unspecified background for tests, which
is not network authorization. Match descriptors/page digests, not localized pixels.

Add fixed 68-byte STORY_READY, STORY_ADVANCE and STORY_DONE controls. Keep the
existing maximum packet size, sender binding and session/epoch/final-tick checks.
Pack decision 1/2 in the sequence's high 16 bits and page 1..128 in its low bits;
reserve low value 129 for completion. Each peer reports local rendering readiness.
Only the host requests advance; an early host request waits for the guest's
readiness. Only matching ready records permit host commit. Both finish digests
must agree on the final view context before accepting it for another script.

Use bounded duplicate history, reject conflicts/skipped/future controls, and
ignore stale sessions/epochs. Allow one early page-1 Ready per committed decision
while the local owner prepares its independent background/descriptor, retaining
the first timestamp. Rendering/readiness has a 180-second limit to accommodate
original long story animation/text; both-ready human waits have no timeout.
Final completion exchange has a 30-second limit. Duplicates never extend either.

Expose explicit backend preparation, descriptor query, ready/request/finish and
commit-query APIs after agreed continuation and final fades. Retain the stopped
native owner and verify final result/core/content around operations. Block load
or decision-2 progression while a prepared story is incomplete; keep existing
next-request story/autosave refusals even after page completion, because effect
consumption and live routing are not authorized by a digest alone. Preserve story
context across level adoption but reset bounded per-level story histories.

Test codec exact sizes/roles, staggered readiness, queued host requests, mismatch,
deadline/idempotence, stale controls, final contexts, the original view's matching
descriptors, and real ENet with independent locally prepared descriptors and an
unchanged ended native node. No new layout choice is needed; the approved
original screens on both phones with host advance remains the selected design.

### Story page agreement checkpoint (2026-11-26)

Implemented `network_story_script.gd` descriptors and `network_story_pages.gd`
coordination, plus explicit backend APIs. The original story view and coordinator
now share the same descriptor/page hashes, including source proposal, copied
script, normalized warning/bank context and the presentation owner's entry-frame
digest. The backend requires an explicit 64-digit digest; measuring/preparing
that frame is the future live owner's responsibility. The standalone view's
unspecified-background mode does not authorize a backend story.

STORY_READY (16), STORY_ADVANCE (17, host-only) and STORY_DONE (18) are exact
68-byte controls. Sequence packs decision 1/2 in the high 16 bits and page
1..128 in the low bits, with 129 reserved for DONE. Both local and remote ready
digests are required before a host commit. Host requests can wait for a slower
guest; both-ready human waits have no deadline. Rendering readiness has a
180-second limit and finish exchange a 30-second limit. Conflicting/duplicate,
skipped, premature and future controls are checked against bounded history;
duplicates cannot extend deadlines. Stale sessions/epochs are ignored.

`prepare_story`, copied `story_for_view`, `mark_story_ready`, host-only
`request_story_advance`, `story_committed_page`, `mark_story_finished` and
completion/receipt/context queries operate after committed continuation/final
fades. One early page-1 Ready may wait for independent local preparation, with
its original timestamp retained. A later decision cannot bind story context
before a prior nonempty story completes. Load and decision-2 progression are
blocked while a prepared/early story is pending. Both finish digests must agree
before the session accepts final context. Native state is reverified but never
stepped by these APIs. Stop/failure clears state; native adoption clears bounded
per-level histories while retaining the session story context.

Validation:

- The final coordinator/codec/view run passed 19 cases with actual process exit
  0 and no errors, failures, skips or orphans. It covers staggered readiness,
  queued host requests, both-ready human waits, duplicate/deadline behavior,
  source/script/context/background mismatches, final-context agreement and
  timeout, sender/sequence/size rejection, copied descriptors, stale contexts,
  cross-decision ordering and existing original-renderer/cancellation behavior.
- Both focused real-ENet cases passed with actual process exit 0, including the
  final rerun after the cross-decision/early-control checks were tightened. They
  verify early Ready timestamp retention, duplicate controls without repeating
  filesystem verification, matching independent descriptors/view binding,
  host-only advance, both finishes, copied receipts, mismatch cleanup and
  unchanged ended native identities/ticks/diagnostics. The positive case resumes
  after Pause at epoch 2. It also proves that page completion alone still cannot
  bypass the next-level builder's unconsumed-story refusal.
- The ENet harness uses a controlled story-stop candidate after natural terminal
  completion and manually supplied presentation-ready/finish calls. It does not
  claim live story scenes or a naturally won multi-level/physical-phone journey.
  Prior inherited ENet regressions were excluded from these focused commands.
- All seven changed/new GDScript files pass formatter/linter checks and
  `git diff --check` passes. Initial discovery/fixture issues (a reserved native
  class name and an incorrectly sized fixture hash) were corrected before final
  runs. No native rebuild, APK, device run or exported Linux journey/smoke gate
  is claimed. Clean exits do not prove the historical shutdown issue is fixed.

Live story scene routing remains unconnected. Next give the original story view
a session-owned presentation owner that prepares its entry frame/context,
connects ready/request/commit/finish signals and produces a verified effect
receipt. Then account for that receipt in next-level requests without silently
dropping story, autosave, retry, score/profile or episode-finalization effects.
The selected original-screens-on-both/host-advance direction remains approved.

### Live story owner and receipt plan (2026-11-26)

The page agreement checkpoint was pushed as `e255d4a`. Add a session-owned scene
subclass of the approved original story view. Bind it to a committed decision,
then, after the previous scene detaches, use a guarded original black fade and a
common cleared original palette-0 surface. Measure the actual indexed/RGBA entry
frame and independently prepare the backend descriptor on each phone. This avoids
carrying host-only Arcade or guest-only lobby lettering into a story background.
Reuse the original directive rendering, host input and guest waiting prompt.

Connect local page readiness/request/finished signals to backend controls and
backend committed pages back to the view. A local finish alone does not leave
the scene; both finish records must agree. Detach callbacks and cancel entry/
render coroutines before scene replacement. Guest Back and focus/disconnect can
leave; host keys keep the original advance behavior. All session transitions and
failure callbacks stay deferred and bound to backend/scene/generation identity.

Strengthen the completed receipt to bind source, full presentation descriptor,
initial/final context, background and page count. Derive the expected final
warning/bank context from the same original directive rules. The backend checks
the local rendered context and retains only receipts from both-peer completion.
Pure receipt validation checks structure/digests/context, not remote authority;
the live loader must obtain receipts only from its own backend history.

Allow next-level requests to account for completed script/entry story receipts
without erasing original script data. Bind entry receipts to the committed parent
decision and level receipts to the current source proposal. Keep the old no-story
request shape and strict startup APIs. Wrong/missing/stale receipts, autosaves,
mini-games and unowned ending/retry effects still fail closed. Route story before
the host shop and after its Start decision, or before a direct level; preserve the
old native owner until the existing load/adoption/view barriers finish. Test
receipt rejection and lifetime, actual owner signal wiring, both decision slots,
original menu regressions and real ENet story-to-next-level flow. This reuses the
already approved original-screens-on-both/host-advance direction.

### Story receipt loading checkpoint (2026-11-26, `81c2ac0`)

The first part of that plan now connects completed story receipts to detached
next-level loading. Receipts bind the original script, proposal lineage, entry
background, initial/final warning and bank context, and page count. The backend
checks rendered context against the original directive rules and supplies only
its own completed receipts to the loader. Requests retain the original scripts;
no-story requests retain their existing shape. Missing, changed, surplus or
wrong-parent receipts, autosave and mini-game effects are refused.

This is backend integration, not live story scene routing. The session-owned
original story scene and its deferred scene/lifetime wiring remain next in the
plan above. Episode-ending side effects, retry, internet bootstrap and physical
two-phone verification remain outstanding.

Validation: all 21 continuation-loader, story coordinator/codec and original
network story-view cases passed, plus both focused real ENet story cases. The
initial 15-case run and the ENet run exited 0; the final 21-case combined run
hit the existing intermittent Windows shutdown access violation `0xC0000005`
after reporting all assertions passed. This shutdown defect remains unresolved.
The ENet fixture verifies next-level preparation after matching story
completion and rejects mismatched entry frames. It uses a controlled continuation
candidate following a native terminal run, not a naturally won campaign. GDScript
format/lint and `git diff --check` passed. No APK handover or exported Linux
package journey/smoke gate was run for this `main` working-tree checkpoint.

### Live story scene checkpoint (2026-11-26, `c971dc3`)

`network_story_owner.gd` now binds the original network story renderer to a
committed continuation decision. After the old scene detaches, a guarded original
fade leads to a cleared palette-0 entry surface; its indexed and RGBA bytes are
hashed for independent backend preparation. The owner forwards page readiness,
host requests and local finish, applies backend page commits, and reports
completion only after both phones finish. Guest Back reports leave. Release
disconnects backend callbacks and cancels rendering/fades before replacement;
the owner never stops or frees the backend itself.

`network_session.gd` routes nonempty supported story scripts through that scene
before the original host-operated shop or next-level loading, for either decision
slot. Empty-story routes retain the existing flow. Completion/failure callbacks
are bound to scene identity and session generation, and transitions remain
deferred. The ended native simulation stays owned until the existing load and
adoption barriers complete. Autosave, mini-game and episode-finalization routes
remain refused. Physical phones and naturally won multi-level journeys remain
unverified; this does not implement internet bootstrap.

Validation: the final campaign-flow, story-owner and original story-view run
passed all 17 cases with process exit 0. These cover local-vs-peer finish gates,
guest Back/disconnect, entry-fade cancellation, released callback isolation,
deferred leave/focus cleanup, stale completion/failure and preserving an external
replacement scene. The final ENet run passed the story route and existing
no-story route with process exit 0 (three executions because the inherited
no-story case also ran in the derived suite). Both real original story owners
finish decision 1 before the shop and decision 2 before fresh native adoption;
guest input cannot advance, and both fresh peers match through 35 ticks. This
uses a controlled successful-route candidate after native terminal completion;
it does not prove a naturally won campaign or two-device presentation. Rendering
frame comparisons remain sequential because in-process views share the VGA.

All seven changed/new GDScript files pass format/lint checks, and
`git diff --check` passes. Initial fixture parse/key-event and stale-fixture-drive
errors were corrected before the final runs. Earlier owner/combined runs also
hit the existing Windows shutdown access violation after their assertions; the
clean final exits do not establish that it is fixed. No APK handover or exported
Linux journey/smoke gate was run for this `main` working-tree checkpoint.

### Episode-ending ownership plan (2026-11-26)

The next checkpoint is a detached, read-only ending plan, not execution of the
local `_episode_end` routine. That routine reads local Game state, draws a random
hint, writes Completed names/achievements/high scores, may play credits and draw
a random SuperCarrot reward, changes episode and invokes local campaign loading.
Calling it from either network view would bypass session ownership/agreement.

Add a pure planner bound to the agreed configuration/result/proposal and explicit
campaign history (initial episode and repeated flag). Validate the native
episode-end script, bounded hint blocks and existing story directive grammar,
preserving the raw script and signed cash bit patterns. Record the two-player
presentation sequence and outstanding effects: score/hint, pre-ending story,
completion/profile writes, conditional high-score eligibility, credits/reward
on wrap, next-episode announcement and section-1 continuation. Keep random
selection explicitly unresolved; no RNG draw, reward assignment, profile/save
write, Game mutation or next-episode load is allowed in this checkpoint.

Expose a backend query only after final completion/phase agreement and committed
episode-end continuation. Obtain configuration, result and initial history from
owned session state, verify the ended native/content boundary, and return a fresh
copy. Validate plan lineage/digests and reject altered or malformed data. Test
native ending scripts for all five episodes, wrap/credits/high-score conditions,
full unsigned cash bits, explicit unowned effects, mutation isolation, stale
lineage and unchanged Game/save/RNG state. Live ending presentation and effect
agreement remain subsequent work under the approved both-phones/host-advance
direction; the next-level loader must continue refusing episode-end requests.

### Detached episode-ending checkpoint (2026-11-26, `67ba6b5`)

`network_episode_end.gd` now derives a copied, digest-bound ending ledger from
configuration, final result, committed proposal and explicit history. It preserves
the full native script and exact cash bits, bounds display/hint data and records
the still-unapplied completion, high-score, hint, wrap/reward, autosave and next
episode effects. The backend's `episode_end_plan()` requires the existing final
native/content and phase-3 checks plus a committed ending decision. Since live
sessions cannot yet cross an ending, its history is the startup episode with an
unrepeated flag; history adoption must replace that assumption before live
episode transitions are enabled. The ordinary next-level builder still refuses
this stop, and the live session retains its unsupported-route exit.

All 12 ending/cursor cases passed with process exit 0. Native ending scripts for
all five episodes are covered, including wrap/credits and high-score conditions,
signed-to-unsigned cash bits, changed lineage, recomputed invalid effect data,
bounded hint blocks, explicit pending autosave and no planning RNG draw. Inherited
sentinels check unchanged Game fields and save files. The focused real ENet case
also passed with final process exit 0: both peers independently derive identical
plans after agreement, queries return copies, and ended native identity/ticks/
diagnostics remain unchanged. It uses a controlled ending candidate after native
terminal completion rather than a naturally won episode. Its first run passed
assertions but hit the existing shutdown access violation; that defect remains
unresolved. All four new/changed GDScript files pass format/lint checks and
`git diff --check` passes. No native rebuild, APK handover, physical-phone run or
exported Linux journey/smoke gate is claimed.

Next establish session-owned hint context and agreed presentation/random choices,
then connect one original ending screen at a time. Profile/high-score writes,
reward application, campaign history adoption and next-episode loading still
need their own verified owners; this ledger grants none of those side effects.

### Shared episode-hint plan (2026-11-26)

The maintained local path draws `secret_hint = randi() % 3 + 1` at campaign
start, then chooses `group + (randi() % 3) * 3` at each ending, falling back to
block 1 if the selected block is absent. This is Godot presentation randomness;
neither draw uses the deterministic native simulation RNG. Implement this next
checkpoint strictly for hints. Do not reuse it for the SuperCarrot reward.

Derive a session-owned hint group from a domain-separated hash of the agreed
random session identifier, keeping it stable across levels/episodes. Derive the
ending variant from a separate domain plus that context and the validated ending
plan digest. Project one explicit unsigned 32-bit value modulo 3 for each choice;
apply the original block formula and missing-block fallback without modifying
native hint text. Both peers can independently obtain identical choices from
already agreed inputs, without local RNG draws or another untrusted wire object.
Return a digest-bound copied descriptor with context, source ending plan, variant,
requested/selected block and raw hint text. A query is not a Ready/advance/finish
agreement; eventual presentation must still bind this descriptor into its page
agreement. Keep the ending ledger's effects unapplied and preserve its raw script.

Expose this through the guarded ending backend query. Test stable group lifetime,
all group/variant combinations, native hint blocks/fallback/empty data, changed
session/source/history, descriptor mutation and no global/native RNG consumption.
Use native scripts for all five episodes and real ENet peers to compare complete
descriptors and unchanged ended native state. No frontend or profile/reward writes
are part of this checkpoint; live original score/hint rendering remains next.

### Shared episode-hint checkpoint (2026-11-26, `6e09062`)

`network_episode_hint.gd` now derives a stable session hint context and a separate
ending-specific cosmetic variant from domain-separated SHA-256 inputs. It uses
the original group-plus-three-times-variant block formula, fallback to block 1,
and empty-block behavior, preserving raw native hint text. The copied descriptor
binds its source ending plan, session context, requested/selected block, variant
and text. `episode_hint_for_view()` obtains all inputs through the guarded,
committed ending query; neither query marks effects applied or advances a page.
No new packet or explicit peer acknowledgement is claimed: the choices derive
from existing agreed inputs, and future page agreement must bind the descriptor.
This cosmetic derivation must not be used for SuperCarrot or other gameplay
rewards. It does not change the maintained local campaign's RNG behavior.

All 15 hint/ending/cursor cases passed with process exit 0. Coverage includes
native scripts for all five episodes, stable group lifetime, all nine original
block combinations, fallback/empty data, raw text/copy isolation, changed
session/history/source and rehashed descriptor tampering. Seeded controls verify
no global RNG draw; inherited sentinels check unchanged Game fields/save files.
The focused real ENet case also passed with exit 0: descriptors match after
committed ending agreement, returned copies are isolated, and ended native
identity, tick, diagnostic state (including RNG) and phase 3 stay unchanged.
The route candidate is controlled after native terminal completion, not a
naturally won episode. All four new/changed GDScript files pass format/lint checks
and `git diff --check` passes. No APK/build handover, physical-phone run or
exported Linux journey/smoke gate is claimed; the known Windows shutdown issue
remains unresolved despite these clean exits.

Next adapt the original two-player ending score/hint page to these copied values
and bind its descriptor into presentation readiness/host advance/both finishes.
Keep live profile/high-score writes, rewards, campaign-history adoption and
next-episode loading explicitly unowned until their later checkpoints.

### Original ending score/hint page plan (2026-11-26)

Build a detached presentation adapter for the already approved original screens
on both phones with host advance. Preserve the raw pre-ending script, then append
one bounded presentation marker whose metadata binds the ending plan, shared hint,
both exact cash values and negotiated mutators. Reuse the original story renderer
for pre-ending directives, then its `_display_text` at frame-count 4 for the two
score lines, original mutator notice and selected hint, with the original 14-line
limit and final black fade of 15. Keep its session-owned red/bank context; do not
call local `_episode_end`, profile hooks or campaign loading. Format unsigned cash
without floating point. Keep localized labels view-local; bind raw values/text
in the shared descriptor so different local labels do not change agreement.

Use the existing bounded story page coordinator and controls for readiness,
host commits and both finishes, binding the appended marker and all metadata into
its descriptor/page digests. Add an explicit backend preparation API for an
episode-score descriptor; ordinary story preparation remains level/shop only.
Refuse malformed/changed descriptors, overlapping preparation and capacity
overflow rather than dropping a pre-ending screen. Keep existing startup/load
APIs and live session unsupported-ending exit unchanged until later owners exist.

Test original/reference frames sequentially (the in-process VGA is shared),
normal/red context, original line limits and mutator notice, exact unsigned cash,
host/guest input, final fade cancellation and unchanged Game/save state. Use real
ENet to bind the new view to independently prepared backend descriptors and verify
both ready/host advance/both finishes without native changes or ending effects.
The detached view and protocol checkpoint does not yet add a live campaign route.

### Detached original ending score/hint checkpoint (2026-11-26, `aab58d5`)

`network_episode_score.gd` builds a validated presentation envelope containing the
unchanged pre-ending screens plus a final context-neutral marker. Its shared
metadata binds the ending and hint digests, full unsigned cash bits and negotiated
mutators; marker text retains the native hint lines. It refuses pending autosave
and page-capacity overflow. Localized score labels and the original mutator note
are formatted only in the view, with exact integer-to-decimal cash conversion and
the original fourteen-line limit. The original continuation proposal remains an
episode-end stop and cannot be passed to the ordinary level loader.

`network_episode_score_view.gd` reuses the original story renderer for the raw
screens and `_display_text` with frame-count 4 for the appended score page,
preserving session red/bank context and the original final fifteen-step black
fade. Only host input requests advance; both peers must report readiness, and
local finish follows the fade. No local Game ending, RNG, save, profile or reward
hook runs. Binding ordinary non-score scripts to this view is refused.

The explicit backend `prepare_episode_score()` independently builds and binds
that descriptor through the existing bounded page coordinator. Early first-page
Ready can wait for local preparation, and repeat preparation retains the original
descriptor/context even after completion. Changed source/background/script fails
closed. Ordinary `prepare_story()` remains level/shop-only. The session still
does not open this view on a live ending: entry ownership, later ending effects
and next-episode transitions remain subsequent work. Completing these pages is
presentation agreement only, not permission to apply those effects.

Validation: all 24 score/view/hint/ending/cursor cases passed with process exit 0.
Reference frames use the existing original `_display_text` renderer sequentially
and match the network score view in normal and red contexts. Tests cover original
labels, mutator notice, 14-line limit, full unsigned cash, raw native screens for
all five episodes, autosave/overflow refusal and cancellation during the final
fade. The view fixtures accelerate animation waits; this is frame/ownership
coverage, not independent evidence for wall-clock animation timing.

All three focused real ENet cases passed their assertions: the new original
score-view case and both existing story regressions. Score coverage includes a
resumed epoch, staggered preparation/early Ready, host-only advancement of both
pre-ending and score pages, both post-fade finishes, red-context retention,
idempotent repeat preparation and unchanged native tick/diagnostic state. It uses
a controlled ending candidate following native terminal completion and fixture
animation waits, not a naturally won episode or live session routing. The final
combined process then hit the known shutdown access violation `0xC0000005` after
its passing summary; that defect remains unresolved. Initial script-inference,
fixture wait-time and freed-capture cleanup issues were corrected before final
runs; final logs report no script/runtime errors before shutdown. All six new/
changed GDScript files pass format/lint checks and `git diff --check` passes.
No APK handover, physical-phone run or exported Linux journey/smoke gate is claimed.

Next add session-owned entry/cleanup for this ending view and a guarded live
handoff that stops at its agreed finish until later ending owners are available.
Do not use presentation completion to skip high-score/profile handling, credits,
reward decisions, campaign-history adoption or next-episode loading.

### Live ending-score entry/ownership plan (2026-11-26)

Add an ending-score scene owner using the existing story owner's guarded entry,
measured common entry surface, page signal routing, both-finish notification and
release/disconnect behavior. Extract small proposal/preparation hooks from that
owner, retaining level/shop defaults. The ending subclass accepts a committed
episode-end proposal, explicitly prepares the validated ending-score descriptor,
and uses the original score renderer and final fade. Do not duplicate transport
or add local campaign hooks. Keep the selected original-screens-on-both and
host-advance direction; this is the same approved score/hint screen.

Route committed episode-end candidates in either decision slot to this scene
through the existing deferred session/generation/scene-identity checks. Preserve
the old native owner. After local post-fade finish and both-peer agreement, hold
the original black post-fade surface in an explicit ending checkpoint, with no
native adoption, next-level request or profile/reward writes. Retain the owner
and connection there so a faster peer cannot close transport before the other
receives its finish. Back from either phone after local finish leaves through a
single deferred failure signal; guest Back during presentation keeps its current
leave behavior. Focus loss, disconnect and external scene replacement use the
existing checked cleanup and must not revive stale scenes.

Test session route/hold gates, no load/adoption, pending peer finish, Back,
focus/disconnect, replacement and stale callbacks. Test owner entry cancellation
and reuse the original story-owner regressions. Use real ENet/session drivers and
both original ending owners for measured entry preparation, host-only page
advance, both finishes and retained native identity/ticks/diagnostics. Test one
peer leaving the held checkpoint and cleanup on the other. Keep the fixture's
controlled successful route and accelerated animation waits explicit. This is
an intermediate source checkpoint, not a playable complete episode ending or APK
handover; later high-score/profile/credits/reward/next-episode owners remain needed.

### Live ending-score ownership checkpoint (2026-11-26, working tree)

`network_episode_score_owner.gd` now reuses the live story owner's measured common
entry, guarded fade, page routing, both-finish signal and release behavior through
two small proposal/preparation hooks. Level/shop defaults remain intact. The
ending subclass explicitly prepares the validated score envelope, preserves raw
pre-ending rendering and the original score/final fade, and permits either phone
to leave with Back after local finish, including during the held checkpoint.

`network_session.gd` routes episode-end proposals in either decision slot to the
new scene using the existing deferred identity/generation checks. Only local
post-fade finish plus both-peer agreement enters `ENDING_WAIT`. The original
black post-fade surface, scene owner, backend and ended native simulation remain
owned there; there is no next-level load/adoption or finalization write. A faster
phone does not close the connection while its peer is still receiving finish.
Back, focus loss and disconnect release the owner before backend destruction and
return to the lobby; external replacement is preserved and stale signals cannot
revive a scene. This is deliberately an intermediate source checkpoint, not a
complete playable ending: later ending effects and screens remain outstanding.

Validation: all 18 ending-owner/session-flow and inherited story-owner/flow cases
passed with process exit 0. They cover both continuation slots, local-vs-peer
finish gates, retained ownership/no load, Back after finish on either role,
entry cancellation, focus/replacement cleanup and stale signals. The real ENet
ending-owner/session-driver case passed with exit 0: both measured entry
descriptors match, guest input cannot advance, both post-fade finishes reach the
held checkpoint, native identities/ticks/diagnostics stay unchanged, and guest
Back returns both drivers to the lobby and releases both native owners. The
existing live shop/story/fresh-adoption ENet regression also passed its assertions,
then its process hit the known Windows shutdown access violation `0xC0000005`.
The defect remains unresolved. Neither final log reports script/runtime errors
before shutdown.

These ENet journeys use controlled successful-route candidates after native
terminal completion and accelerated animation waits, not naturally won episodes,
physical phones or independently verified wall-clock animation timing. Seven new/
changed GDScript files pass format/lint checks and `git diff --check` passes.
No native rebuild, APK/build handover or exported Linux journey/smoke gate is
claimed. Next give the post-score ending effects their own verified owners before
allowing this held checkpoint to advance; it cannot be treated as full campaign
completion or permission to skip those effects.

### Windows shutdown lifetime fix (2026-11-26, working tree)

The live ending ownership checkpoint was pushed as `1aad878`. The intermittent
post-success access violation is now traced to AudioServer retaining the native
SFX/Music effect resources after their autoloads exited and Godot unregistered
the extension classes. Fresh debugger captures identify the Sfx0 effect resource
and a freed class callback; this also reproduces without networking or gdUnit.
Music/Sfx now stop streams and detach only their owned bus effects during owner
exit, releasing native instances/resources while their class callbacks remain
valid. Live stereo/widen toggles and ordinary stream release stay unchanged.

The fixed source passed 30 clean normal/probe/checker shutdown repetitions, 14
audio/lifetime regression cases, both previously crashing live ENet journeys,
and separate host/guest processes with 120 matching tick diagnostics and clean
exits. See [testing evidence and the repeatable process checker](testing.md#windows-shutdown-crash-investigation-2026-11-26)
for baseline failures, exact commands/counts and the separate active-stream drain
behavior. The peer development probe also defers its frontend dependency load
until autoload globals exist; earlier compile-error runs are not counted as
successful peer evidence. This fixes the identified lifecycle defect; historical
checkpoint notes above retain the failures actually observed at those times.
No game mechanics, native DLL, APK or exported-package gate changed here.

### Complete post-score ending plan (2026-11-27)

Continue from the live held score checkpoint. The maintainer chose the original
host-operated high-score/name-entry and table on both phones, saving only the
host's local high-score file; guest high-score state/files stay local and
untouched. This extends the previously approved both-phones/host-advance ending
direction. Work through one original screen at a time.

1. Add an isolated high-score transaction using the maintained local ordering,
   qualification, multiplier, name marking and table-shift rules. Bind the
   transaction to the ending plan, configuration and host's three-row table.
   Keep two players highest-cash-first (P1 wins ties), initial-episode/repeated
   eligibility, exact integer scores and copied snapshots. Reuse local rules
   deliberately rather than reading guest profile state. Host persistence must
   verify the expected file/table, use a recoverable atomic replacement, report
   failure and reject duplicate/conflicting application. No guest writes.
2. Add bounded, authenticated ordered-array high-score packets, distinct from
   tick packets, carrying only validated primitive fields/rows/names/digests.
   Do not deserialize Godot objects. Use host proposals plus peer readiness,
   host commits and both-finish barriers; reject source/epoch/role conflicts,
   malformed UTF-8/lengths, stale/conflicting serials and premature controls.
   Name edits may mirror while the host types, but submitted names/table writes
   require stage agreement. Bind the host's table snapshot rather than assuming
   the guest has the same local high scores.
3. Adapt original name entry and table rendering through small virtual providers
   and notifications with unchanged local defaults. Host handles original input;
   guest mirrors host text/table and uses the original waiting prompt. Guard
   entry/final fades, keyboard cleanup and stale callbacks. No local Game episode,
   high-score globals or campaign hooks are read by the guest adapter. Preserve
   original cancellation behavior as currently documented by `shift_down` and
   preserve unowned fields in the host's other score tables.
4. Add session-owned Completed names and idempotent local episode-achievement
   handling after score agreement, with explicit per-peer completion/failure
   receipts. Keep campaign Game state and native simulation untouched. Replace
   the held checkpoint only after both owners can safely advance. Test actual
   profile effects and disk failures, not just displayed rows.
5. Reuse the original credits and next-episode announcement on both phones with
   host advance. Keep credits cosmetic randomness separate from simulation.
   Retain original conditional credits on wrap from episode >2; two-player
   endings never show the one-player Super Arcade reveal.
6. Resolve the wrap reward through a single agreed roll and the original
   equipment assignment, pending the maintainer's express scoped approval. The
   maintained method sets P1 ship/front/rear and both powers to 1 and changes
   P2's rear id through its stored loadout. P1's rear-power byte doubles as lives
   in co-op. Upstream OpenTyrian mainint.c agrees on those fields, but the
   documented `c-final` reference is absent locally and on origin. Do not claim
   frozen-reference verification or silently preserve a different life count.
7. Adopt session history (initial episode, repeated flag and stable hint context),
   derive next-episode section 1 using original campaign parsing and agreed
   carry/equipment/difficulty, then use fresh-native load/activation/view barriers.
   Keep completed effects/choices in the request digest and refuse any unowned
   autosave, minigame, retry or unsupported stop rather than skipping it.

Validate pure transactions/codec/coordinators first; compare original rendering
with network fixtures sequentially, then real ENet/session drivers with different
local score tables, both name orders, cancel/no-qualification, failure/cancellation
and repeated calls. Check host-only written state, unchanged guest files/Game/core
state/RNG, complete history across episodes and both wrap outcomes. Reuse the
shutdown process checker after network regressions. Controlled route fixtures are
not naturally won campaign or physical-phone evidence. No commit or build
handover is authorized by this continuation request.

The maintainer expressly approved the scoped original wrap-reward adaptation on
2026-11-27, including P1's rear-power/lives byte becoming 1 and P2's rear weapon
id changing without a P2 power/life reset. The absent frozen C reference remains
a stated evidence limitation; the approval is scoped to those assignments and
one agreed 1-in-6 roll, not other gameplay changes.

### Post-score foundation evidence (2026-11-27, working tree)

The isolated high-score transaction, host-only atomic writer, bounded OT2H
ordered-array codec and pure two-peer stage coordinator are implemented. The
coordinator holds submitted names until both views are ready and holds table
publication until the host explicitly reports successful persistence. Names,
table snapshots, source lineage and stage digests are validated; duplicate
controls are idempotent, conflicting controls fail closed, and duplicate
readiness does not extend rendering deadlines. Score integers use hexadecimal
wire fields and decimal strings on disk to avoid JSON floating-point loss.

`network_high_score_flow_test.gd` passed 20 cases including inherited ending,
transaction, profile and cursor regressions, with zero failures/errors/orphans
and actual Windows process exit 0. All six new GDScript files pass gdformat and
gdlint; `git diff --check` passes. These are pure coordinator/profile tests, not
live ENet or rendered high-score evidence. Transport/backend integration,
original name/table view wiring and the later effects/next-episode steps above
remain unfinished. The held live ending checkpoint still prevents progression;
the approved reward has not yet been applied. No commit, APK or package gate
is claimed.

### Live high-score backend agreement (2026-11-27, working tree)

The foundation above was committed and pushed as `32689a4`. The next step now
connects OT2H to the running ENet adapter, preserving OT2N's existing packet
limit. `network_high_score_connection.gd` owns the stage coordinator and creates
a writer only for the host. Preparation requires the committed episode-ending
decision, both completed score presentations, the final result phase, and an
unchanged native/content snapshot. Stop, failure and native adoption release
the high-score owner with the other ending presentation state.

The host reads a fresh profile snapshot without changing shared score memory;
file hashes bracket the read and each write. Missing files use the existing
default tables. Malformed/unsupported rows fail rather than being overwritten;
exact decimal-string scores round-trip, and legacy numeric scores are accepted
within JSON's exact integer range. Successful persistence alone updates host
score memory and publishes the committed table. Guest preparation reads no
profile. A valid host OPEN can prepare the guest backend before its view opens,
allowing ordered readiness/name edits to arrive early; the guest view must still
explicitly become ready before a submitted name can be saved. Neither opening
the backend nor completing its handshake changes the live ending scene yet.

Final-source validation:

- Two ENet cases passed with process exit 0: guest-first preparation and no
  qualification/no write; then host-first preparation, early host readiness/text,
  two qualifying names, delayed guest readiness, host persistence, preserved
  other-table values, and both-finish agreement. Both peers retain the same
  native diagnostic digest. These cases use normal firing inputs to earn cash,
  a natural native terminal result and a controlled episode-ending candidate;
  they do not claim a naturally completed episode or phone verification.
- Twenty-two pure coordinator/profile/ending/cursor cases and one focused
  persistence-owner case passed, all with exit 0 and no errors/orphans. The
  owner test proves an external file edit prevents both writing and table
  publication, leaves guest score memory alone and creates no guest writer.
  Fresh-reader and missing-directory failures are covered.
- Startup, idle and active-audio shutdown probes each exited 0 without errors
  or leaks. Formatting/lint and `git diff --check` pass for the affected files.

An earlier seven-case ENet regression run passed before the final timing
refinement. A subsequent cash-at-start fixture was stopped: new-session rules
correctly rejected it and the inherited pause-entry helper could wait forever.
The helper now has a failure/deadline guard; final tests earn cash through
normal input instead. The stopped process is not counted as passing evidence.

Next adapt the original name-entry and table views through the documented
providers/hooks, then give the session its live high-score presentation owner.
Achievements, credits, the approved wrap reward and next-episode adoption remain
pending. No second commit, APK, physical-phone or exported-package gate is
claimed by this backend step.

### Original network name-entry implementation plan (2026-11-27)

The backend step above is pushed as `97f9b72`. Work on the approved name-entry
screen first; defer the table renderer and session scene transition until this
screen is reviewable. Add no-op readiness/text notifications to the original
name routine, retaining its local defaults, layout, fades, input, character
filter and keyboard behavior. Permit the network subclass to delegate original
name input only for its host. The guest mirrors bounded coordinator text and
uses the existing original-font host-wait prompt; it never opens a keyboard or
submits a name. A detached adapter binds a verified name-stage snapshot and
forwards readiness/edits/submission to the live backend. It completes only when
the backend exposes the matching next table stage. Releasing it cancels input,
keyboard and render coroutines and disconnects backend callbacks. Compare its
host framebuffer to the original routine, exercise host/guest input, cancel,
delayed readiness and stale callbacks, and verify local behavior is unchanged.

### Original name-entry view evidence (2026-11-27, working tree)

`network_high_score_name_view.gd` now binds one verified backend name stage.
It reuses `_enter_name`, including the original fonts, artwork, palette/fade,
cursor, character filter, Yes/No regions and host keyboard/gamepad/mouse paths.
The base routine's new initial-text/readiness/text hooks retain empty/no-op
local defaults. Network story input remains blocked unless this name adapter
explicitly enables host input. Guest text comes from backend snapshots; the
guest neither submits nor opens a keyboard and sees the existing original-font
host-wait prompt. A late-opening view starts with the current mirrored text.

The host forwards the original confirmation/cancellation result and holds the
view until the backend exposes the matching persisted table stage. Both roles
clear name/cursor/keyboard state at that boundary. Release disconnects callbacks
and stops fades/rendering; an original-loop liveness guard avoids continuing
after cancellation. No table renderer or live session scene transition is added
in this screen-sized step. Its completion signal is the future table owner's
handoff, not permission to skip the remaining ending effects.

Final checks passed with actual process exit 0: 17 view/input/story/ending-score
cases, the focused ENet name-view case, and startup/idle/active-audio shutdown
probes. The ENet case uses normal firing inputs, a natural terminal result and
the controlled ending candidate: host typing and confirmation precede the guest
view, the file stays unchanged until guest readiness, then both views receive
the same table stage and retain matching native diagnostics. This is not a
naturally completed episode, APK or physical-phone verification.

Host pixels match the maintained original routine. Guest checks preserve the
original upper screen and palette while mirrored text changes; the isolated
guest run was also visually inspected with full original artwork and the wait
prompt. A sequential-suite guest capture was incomplete even for its original
reference, so it is not claimed as visual evidence; the cross-test rendering
interference is not diagnosed here. The isolated capture is under ignored
`build/network-name-guest-isolated.png`. An expanded cleanup assertion initially
found delayed name-state teardown; final code clears that state immediately and
the final suite passes. Headless virtual-keyboard warnings in the unchanged
Android input tests reflect the unavailable display feature, not phone testing.
All five changed/new GDScript files pass formatting/lint, and `git diff --check`
passes. The backend commit is `97f9b72`; this screen work remains uncommitted.
Next implement the original table view, then the live session presentation owner.

### Network high-score table implementation plan (2026-11-30)

Name entry is pushed as `7eb1587`. Implement only the next approved original
table screen: add virtual row/title/prompt/wait providers with unchanged local
defaults, then bind a detached network view to copied committed rows. Derive
the episode from the owned table index, never guest Game/profile state. Reuse
the original background, fonts, highlights, mutator legend, glow and fades.
Only the host advances; both views become ready after their glow, and both
finish their final fade before reporting local completion. Preserve the host's
original glow-skip behavior while retaining the peer readiness gate. Guard
every asynchronous rendering boundary against release. Compare original pixels,
exercise guest input, early host advance, cancellation and ENet agreement.
Live session scene ownership and remaining ending effects follow separately.

### Original network table view evidence (2026-11-30, working tree)

`network_high_score_table_view.gd` now presents the original `_show_table` using
copied committed rows, an episode derived from the owned table index, and the
backend's agreed warning-red context. The original routine has row/episode/
timed-selection/prompt/wait providers whose local defaults retain the previous
behavior. Host pixels and palette match the maintained original, including the
marked-score legend and red glow, with deliberately different Game episode and
empty local high-score memory during network rendering. The guest uses the
original-font host-wait prompt and cannot advance. Host glow-skip still requests
advance once, but the backend waits for both views' post-glow readiness.

The next stage may be agreed before a view finishes fading; this adapter reports
local completion only after its original final fade. The subsequent presentation
owner must retain that boundary before opening its next view. Release during
entry, glow, wait or final fade disconnects callbacks and preserves replacement
pixels/palette. Liveness checks in the original asynchronous table/glow routine
leave ordinary active local rendering unchanged. Neither adapter adopts a new
native runner, changes game mechanics nor applies additional ending effects.

Validation: 22 table/name/touch/story/ending-score cases and the focused ENet
table case passed with zero failures/errors/orphans and actual process exits 0.
The ENet case reuses the original name views and committed host file, requests
host advance before the guest table opens, observes the readiness hold, then
checks both post-fade completions, identical next-stage snapshots, unchanged
score file and matching native diagnostic digests. It uses normal firing,
natural terminal completion and a controlled ending candidate, not a naturally
completed episode or physical phones. Three Windows startup/idle/active-audio
shutdown probes exited 0 without errors/leaks. Five affected GDScript files
pass format/lint; `git diff --check` passes.

The initial test fixture used `ready` as a member, conflicting with Node's signal;
that discovery failure was corrected before counting passes. Detached guest
captures initially lacked headings/rows. Explicitly loading the original assets
in fixture setup fixes the incomplete capture; the corrected isolated guest
image was inspected with full headings, rows, background and wait prompt under
ignored `build/network-table-guest-isolated.png`. Real ENet preparation already
passes through the gameplay/name owners. No asset-loading engine change or
independent frozen C evidence is claimed.

Name entry was pushed as `7eb1587`; table work remains uncommitted. Next wire the
live session presentation owner across name/table/done stages, preserving both
view/fade barriers and the held checkpoint for later achievements, credits,
approved reward and episode adoption. No APK/build handover, physical-phone or
exported Linux package gate is claimed by this source-only table step.

### Live high-score ownership implementation plan (2026-11-30)

The table adapter is pushed as `435638e`. Add one session-owned presentation
scene after both original ending-score finishes. Bind it to the verified ending
source and use the existing backend as the sole stage authority. It creates
only the agreed original name/table view, validates completion lineage, releases
each view after its own completion/fade, and defers transitions to avoid signal
reentrancy. No-qualification goes directly to the original black surface. At
done, local readiness/finish is sent only after the last local view is released;
both-finish agreement leaves the live owner/backend/native runner at the held
checkpoint for subsequent ending effects. Keep Back/disconnect/focus/replacement
cleanup, generation guards and host-only persistence. Test full real ENet/session
drivers, two qualifying names, no-qualification, cancellation and late callbacks;
check actual files and unchanged native state. Do not apply achievements, credits,
reward or next-episode loading in this ownership step.

### Live name/table ownership evidence (2026-11-30, working tree)

`network_high_score_owner.gd` and its scene now own the approved name/table
sequence. After both original ending-score presentations finish, the Android
session releases that score owner and opens the high-score owner. It binds the
verified ending digest, prepares the backend, creates only the current agreed
name/table view, checks child completion lineage and releases the old child
before deferring the next view. A table's final fade completes before that local
child reports completion; the following view/done stage still has its own peer
readiness barrier. Empty qualification goes straight to the existing black
surface. Done readiness/finish is sent only after the last child is released.

Only both backend finishes plus local owner completion move the session to
`ENDING_WAIT`, now reported as `episode_high_scores_agreed`. The owner, backend
and original native runner remain held there. Back, disconnect, focus loss and
external scene replacement retain the existing deferred cleanup/generation
guards. The host alone creates a profile writer. No local campaign hooks or
additional ending effects are invoked; the detached ledger remains a pending
ledger rather than a claim that achievements, credits or rewards were applied.

Validation passed with actual process exit 0 and zero failures/errors/orphans:

- Eighteen owner/campaign/ending-flow cases cover child release before the next
  stage, delayed peer completion, black held output, invalid lineage, stale
  generations/callbacks, actual scene instantiation, both decision slots, focus
  loss and replacement handling. Earlier ending-flow assertions were updated
  to expect the new high-score owner rather than a score-only checkpoint.
- Two real ENet/session-driver journeys cover no qualification and both
  qualifying player names through the original views. Both reach the retained
  owner exactly once, keep the same native object/tick/diagnostic, do not offer
  another level load, and leave to the lobby cleanly with the old native freed.
  The qualifying path reads back both host-saved names and proves the guest has
  no writer. The no-qualification journey was repeated with a file-hash sentinel
  and leaves the score file unchanged. These are normal firing/native-terminal
  fixtures with a controlled ending route and accelerated view waits, not a
  naturally won campaign, wall-clock animation or physical-phone verification.
- Startup, idle and active-audio shutdown probes each exit 0 without errors or
  leaks. Seven affected GDScript files pass formatting/lint; `git diff --check`
  passes. No native rebuild, APK or exported Linux package gate is claimed.

The table-view commit is `435638e`; this live ownership work is uncommitted.
Next implement session-owned Completed names/episode-achievement effects and
their per-peer receipts before allowing the held checkpoint to advance toward
credits, the already approved wrap reward and next-episode loading.

### Completion-effect audit and isolated transaction plan (2026-11-30)

Live ownership is pushed as `f405c68`. The maintained `_episode_end` assigns
both level-name fields the literal `Completed`, calls `Game.ach_episode_done`,
then opens high scores. That helper uses the process-global native tracker,
queues unlock banners in `Game.ach_pending`, and saves only when new IDs exist.
Network views deliberately override `_ach_start` and `_ach_tick` with no-ops.
Therefore that global tracker's episode-start, deaths and mutator-run fields
cannot be used as network evidence: `episode_complete` needs them for Flawless
Episode and Chaos Theory, as well as stored episode masks. Its save path also
shares cached lifetime counters with local play. Do not call the local hook or
infer a deathless episode from the final level result alone.

First implement a pure profile-byte transaction outside `Sim::step`, using the
existing `AchievementTracker::episode_complete` rules with an explicit episode
run context. It must never load a path, write a file, access the global tracker,
consume RNG, or touch Game/native gameplay. Require valid finished/start episode
IDs and explicit death/mutator context; do not substitute file counters for
missing run evidence. Return proposed profile bytes, newly unlocked IDs and the
two Completed name values. Keep all profile sections, GAME prefix/save slots/
embedded score bytes, unknown flags and achievement extension tails intact.
Reject malformed, invalidly signed, duplicate or unsupported data rather than
rewriting a damaged profile. Repeated application must not unlock twice or alter
the already-produced bytes. Test original-rule equivalence, all episode rules,
mutation/death cases, preservation, malformed inputs and idempotence.

This transaction is a dependency for live effects, not authorization to award
achievements from unobserved history. Follow it with session-owned read-only run
tracking/context verification, a conflict-checked atomic writer and local cache
coordination (ordinary quit saves the global tracker), owned banner receipts,
and source-bound per-peer effect completion. Preserve original ordering before
high-score entry when wiring these effects; the current high-score checkpoint
remains held meanwhile. No frontend, gameplay, profile write or partial set of
episode awards is introduced by this isolated transaction step.

### Isolated completion proposal evidence (2026-11-30, working tree)

`tyrian-sim::episode_completion::prepare_episode_completion` now produces the
profile-byte proposal and both literal Completed metadata values. It constructs
a private tracker from supplied profile bytes, overrides episode-start/deaths/
mutator-run fields with explicit caller context and delegates award order to the
maintained `AchievementTracker::episode_complete`. It never accesses Sim, Game,
filesystem paths, RNG, the Godot tracker or banner queues. It does not establish
that a supplied context was observed; the future session observer must do that.
No Godot binding, profile writer or live award application is added here.

The proposal preserves the original GAME prefix (including encrypted slots and
embedded score tables) verbatim, updates the achievement block through its
existing counter writer, preserves unknown extension tails/section flags, and
returns newly unlocked IDs. Reapplication produces identical profile bytes with
no duplicate unlocks. Invalid episodes, oversized data, corrupt/ambiguous
containers, invalid section digests, unsupported achievement versions and
truncated known counter extensions are rejected. Noncanonical container headers
that the general writer would normalize are also rejected, preventing unrelated
checksum-word changes. This stricter proposal policy does not change the normal
profile reader's legacy recovery behavior.

All 7 proposal cases pass, including 450 episode/start/death/mutator combinations
compared to the maintained rule. All 56 existing achievement cases also pass.
The preservation fixture initially expected full-width values for legacy u32
counter fields; it now compares values actually represented by the input format.
Truncated extensions and noncanonical unsigned checksum words have explicit
rejection cases. The release MSVC native DLL was rebuilt after the final source
changes; generated binaries remain ignored and are not handover artifacts.

With that final DLL, all 6 existing ENet/gameplay-view/clock/malformed-input
regressions pass with matching peers and process exit 0, zero errors/orphans.
Startup, idle and active-audio shutdown checks each exit 0 without errors/leaks.
These validate the rebuilt runtime, not live invocation of the new proposal
API (which intentionally has no Godot binding yet). No APK, phone or exported
Linux package gate is claimed.

Broader checks are not fully green. A Windows `cargo test -p tyrian-sim --lib`
run reported 136 passed, 3 failed, 1 ignored: the two hardware-libm comparisons
(`sincos_match_hardware`, `sincos_large_match_hardware`) and Destruct's LF-output
versus checked-out CRLF fixture comparison. Both numerical failures reproduce
with the unmodified HEAD math source compiled as standalone tests, with the
same one-bit differences; no math/Destruct source or fixture was edited. WSL is
not installed, so no Linux rerun is claimed. Strict library/test Clippy reports
`needless_range_loop` errors in four unchanged files (`achievements.rs`,
`destruct.rs`, `destruct_config.rs`, `events.rs`); its JSON diagnostics contain
none for `episode_completion.rs`. The Cargo workspace metadata warning is also
reported, not suppressed. Rust formatting and `git diff --check` pass.

The committed live-owner baseline is `f405c68`; the proposal was subsequently
pushed as `cc6e619` (see the observer plan below).
Next supply verified session-owned run context and persistence/cache coordination,
then bind completion effects and per-peer receipts before the high-score stage.
The live black checkpoint remains held; no achievements are guessed, no subset
of episode awards is silently applied, and no later ending effect is skipped.

### Session episode-observer implementation plan (2026-11-30)

The isolated proposal is pushed as `cc6e619`. The original tracker counts an
alive-to-dead transition for either co-op player after each tick, resets those
level deaths at level start, and folds them into episode deaths only when the
original level-completion predicate succeeds (a player remains alive or the
source bonus-level flag is set). Its episode context resets on a different
episode at that successful boundary. Any of the eight mutator bits on a
completed level marks the run. The final result's bonus/warp flag is not that
source flag. Failed normal levels do not provide an episode-completion context.

Add an independent narrow Rust observer for precisely these fields. Do not run
the entire achievement tracker: unrelated cash/score/timer calculations and
unlock queues are unnecessary for this context and must not become new network
side effects. Compare the narrow observer to the maintained tracker in controlled
lifecycle fixtures. Read `&Sim` only, observe every executed tick exactly once,
and retain history across supported same-episode native adoption. Reject missing
tick-zero starts, gaps, duplicate observations, identity/episode/mutator changes,
premature finishes and unsupported modes. Failed history stays unusable.

Expose an owned RefCounted bridge object retaining only an instance ID, not a
native-node owner or process-global tracker. Seal completion at the final
post-presentation boundary against the native diagnostic. The backend creates
it at initial activation, observes only successful advances, finishes before
capturing the final result, rebinds only after completed adoption validation and
clears it on stop/failure. An episode-context getter additionally requires the
committed ending and unchanged final result/native state. Pause/resume keeps the
same observer; stalls/render repeats never count as ticks. No files, profile
cache, banners, unlocks or gameplay RNG are changed. Verify exact rule equivalence,
death/respawn/bonus handling, independent peers, adoption, fail-closed coverage
and unchanged core/RNG before considering persistence and effect receipts.

Coverage errors invalidate the award context and are exposed separately; they
must not become a new gameplay/continuation rule. In particular, existing tests
deliberately route a normally failed level into controlled successful campaign
candidates. Such history cannot authorize episode awards, but the observer must
not alter the already-scoped continuation loader. Missing bridge support remains
a native-build compatibility error. Ordinary valid observations stay read-only.

### Session episode-observer evidence (2026-11-30)

The narrow `tyrian-sim::episode_observer::EpisodeObserver` and owned
`TyrianNetworkEpisodeObserver` bridge are implemented. The gameplay backend starts
tracking at tick zero, observes each executed tick, seals the final presented
level, and retains eligible history across validated same-episode adoption.
`episode_run_context` additionally requires the committed episode-ending decision
and matching result/configuration/native diagnostic. Coverage failure is separate
from the gameplay error path; stop/failure discards the session observer.

Six Rust observer tests pass: real tick/core/both-generator invariance, original
tracker equivalence across deaths/respawns/two levels/episodes/mutators, source
bonus versus result bonus, gaps/duplicates/identity/start coverage, unsupported
history, and full-width cash without unrelated score arithmetic. The seven
isolated completion proposal tests, 56 maintained achievement tests and four
network-continuation tests also pass (73 targeted Rust cases total). Native
`cargo check`, the Windows release build and Rust formatting pass. The rebuilt
DLL was copied before starting Godot tests.

The final Godot observer suite passes both cases, including a naturally completed
source-bonus level, idempotent finish, unchanged diagnostic, rejected final-state
mutation and invalid observation lifecycles. All six existing gameplay ENet
cases pass. The focused runner-adoption ENet case passes with new assertions:
both peers retain healthy observation through real ticks and pause/resume,
ordinary GAMEOVER gives no successful context, and the controlled successful
continuation invalidates award history without blocking loading, matching ticks
or later pause/resume. Final runs report zero errors, failures and orphans and
actual process exit 0. Reports/logs are under `build/observer-final-report`,
`build/observer-enet-report`, `build/observer-final.log` and
`build/observer-enet.log`. All three Windows startup/idle/active shutdown probes
exit 0 (`build/observer-shutdown`). GDScript formatting/lint and
`git diff --check` pass.

Strict combined sim/bridge library/test Clippy remains blocked by
`needless_range_loop` diagnostics in unchanged `achievements.rs`, `destruct.rs`,
`destruct_config.rs`, `events.rs` and the render dependency's `palette.rs`;
no diagnostic names either new observer file. This is not a successful full
Clippy gate. The earlier full-suite Windows math/CRLF limitations above remain;
the full suite was not repeated for this observer change. No exported Linux
package gate, APK handover, physical-phone or internet validation is claimed.

The observer work is pushed as `e4c5bea`. It does not read/write profiles, apply awards,
queue banners or release the existing held ending checkpoint. Next document and
implement isolated persistence/cache coordination and per-peer effect receipts,
using the verified context before the high-score stage in the original order.

### Detached episode-profile persistence plan (2026-11-30)

Implement a separate owned transaction, not yet called by the live ending owner.
It accepts explicit episode context and an absolute profile path; the future live
caller must obtain that context from the verified session observer. Snapshot the
whole file (missing is distinct from read failure), run the strict pure proposal,
and snapshot the local achievement cache. If that cache exists, require its
persisted flags/counters to match the source profile; reject unsaved differences
rather than replacing either source. Do not use cached run fields as evidence.
An absent cache remains absent. This first writer intentionally requires a clean
cache baseline; the later live owner must reconcile unsaved local progress before
preparing, rather than silently discarding it or flushing an unrelated path.

At commit, recheck cache and source bytes, exclusively create an adjacent unique
temporary file, write/flush/sync it, recheck the source, and replace by same-folder
rename. Clean up only that transaction's temporary file on failure. No repair,
truncate-in-place, backup replacement or fallback write is allowed. Distinguish
missing/unreadable/corrupt/oversize input. On success refresh only flags and
persisted counters in an existing tracker, preserving its runtime state; on any
failure leave cache unchanged. Same-object retries must not write or unlock twice
and must reject an externally changed output. The file check protects cooperative
in-process writers; it is not an operating-system compare-and-swap against a
separate process racing the final check/rename, nor a directory-fsync guarantee.

Expose this transaction through a detached RefCounted native bridge, with errors
and an owned success receipt (source/output digests and newly unlocked IDs), and
test real temporary files, existing/missing inputs, byte preservation, conflicts,
write failures, idempotence and cache synchronization followed by ordinary save.
No Game metadata, banner queue, live ending order or network packets change.
After this foundation, add verified live context ownership, cache reconciliation,
source-bound per-peer effect receipts and banner ownership before releasing the
held checkpoint. No subset of live episode effects is enabled by this step.

### Detached episode-profile persistence evidence (2026-11-30)

`TyrianNetworkEpisodeProfile` implements the detached prepare/commit/receipt
boundary in `network_episode_profile.rs`. Its explicit context parser accepts
only correctly typed bounded integer/bool values. Receipts are unavailable before
commit, on error, or when the committed file no longer matches; returned values
are owned, including new IDs and the two `Completed` strings. Same-object retries
leave any newer legitimate cache progress intact. An absent tracker is not
created. Existing cache state is refreshed only after successful replacement,
through the maintained persisted-counter setter; no run-start/tick/award hook is
called on that tracker.

Four Rust file-transaction tests pass, including signed unknown-section and GAME
prefix preservation, competing prepared writers, deletion/oversize/directory
inputs, and Windows denied replacement with unchanged source, no cache creation
and removal of the owned temporary file. The seven pure completion proposal
tests and six existing bridge achievement/import/save/BMP tests also pass (17
targeted Rust cases). The native check/release build and Rust formatting pass.

Six new gdUnit cases and all seven maintained lifetime-achievement cases pass
with actual exit 0 and zero errors/failures/orphans. They cover missing/existing
profiles, no write during preparation, repeated commits/new-object idempotence,
ordinary quit retaining the new awards, newer cached unlocks surviving retries,
unsaved/changed cache, changed source/output, malformed context/profile and a
missing-parent write failure. Evidence is in `build/episode-profile-report` and
`build/episode-profile-test.log`. Windows startup/idle/active shutdown checks all
exit 0 (`build/episode-profile-shutdown`). GDScript format/lint and
`git diff --check` pass. Strict bridge Clippy stops in unchanged sim/render
dependencies (`destruct_config.rs`, `destruct.rs`, `events.rs`, `palette.rs`);
no complete strict Clippy pass is claimed. The existing Windows full-suite and
unavailable Linux/physical-phone/internet limitations above remain.

This foundation is pushed as `5589183` and has no live ending caller. It intentionally
rejects an unsaved cache rather than resolving that state. The next step must
document and implement cache reconciliation with verified session ownership,
then source-bound peer effect receipts and owned banners in original order
before high scores; the held ending checkpoint remains held. The disk receipt
alone is not proof that an entire network episode was observed or that the peer
has applied its effects. No frontend or gameplay behavior changes here.

### Detached cache-reconciliation plan (2026-11-30)

Record the local achievement tracker's exact originating path/file bytes when
created or reloaded, and update that provenance only after successful saves.
Track its generation across creation/reset. Keep existing local achievement
rules and save behavior unchanged; this metadata is only a network-write guard.
An empty-path tool tracker, unreadable origin or tracker created outside a known
profile must not authorize reconciliation. A strict clean-cache transaction
remains available for the existing detached caller.

Add an explicit detached reconciled preparation path. Require the current disk
bytes/path to match the cache provenance, and carry the generation through commit
so a reset/recreated tracker cannot impersonate the original even with identical
flags/counters. Merge the cached flags and persisted counters into the original
profile's achievement block before the isolated episode rule runs, retaining
unrelated sections, GAME prefix and unknown extensions. Reject a cache that has
lost source unlocks. Explicit observed run context still overrides cached run
fields; cached data is not proof of network history. No preliminary flush is
allowed: cached progress and episode effects are one conflict-checked write.

Use the existing adjacent temporary/rename boundary and source/cache checks.
After successful replacement update the existing tracker and its provenance;
failures change neither. Retries do not replace newer cached progress. Test
unsaved counters/unlocks, source/reset/path conflicts, missing origins, preserved
profile bytes, write failure and ordinary-save/restart survival. Keep the live
ending checkpoint, frontend, Game metadata, banner queues and wire protocol
unchanged. Verified live session ownership and peer receipts remain a subsequent
step, before any automatic use of this detached reconciler.

### Detached cache-reconciliation evidence (2026-11-30)

The native tracker records its exact source path/bytes on creation/reload and
successful local/network saves. Creation, reset and reload change the generation.
Empty-path tool creation has no verified origin. Existing local load fallback,
achievement rules and save/recovery behavior are retained; provenance does not
authorize a write when strict profile validation fails. Path aliases that do
not match the recorded path are conservatively rejected.

`TyrianNetworkEpisodeProfile.prepare_reconciled` now merges persisted cache fields
only against that unchanged source. It performs no preliminary save. The pure
`prepare_episode_completion_with_cache` preserves source-owned unknown data and
rejects lost unlocks/unsupported cache blocks; observed context still overrides
cached episode-start/death/mutator evidence. Commit checks cache generation as
well as bytes and origin, preventing reset/recreation with identical fields from
passing as the prepared tracker. Successful replacement updates provenance with
the existing cache; failure changes neither. The strict preparation path remains
available and retains its unsaved-cache rejection.

Nine pure proposal tests (including two new reconciliation cases), four native
file-transaction cases, six bridge achievement/import/save/BMP regressions and
56 maintained achievement cases pass: 75 targeted Rust tests total. Native check,
the rebuilt Windows release DLL and Rust formatting pass. The new Godot suite
passes seven reconciliation cases plus its six inherited persistence cases;
the seven maintained lifetime-achievement cases also pass (20 total), actual
process exit 0, no errors/failures/orphans. These cover unsaved counters/unlocks,
unchanged runtime statistics, ordinary-save and restart survival, missing-file
origin, successful provenance refresh, identical-cache reset, foreign/tool
origins, malformed and valid external replacements, changed cache and failed
write with unsaved unlocks retained. Logs/reports are in
`build/reconciliation-test.log` and `build/reconciliation-report`.

All three Windows shutdown probes exit 0 (`build/reconciliation-shutdown`).
GDScript formatting/lint and `git diff --check` pass. Strict bridge Clippy again
stops in unchanged sim/render dependencies (`destruct_config.rs`, `destruct.rs`,
`events.rs`, `palette.rs`); a complete strict Clippy pass is not claimed. No Linux
package gate, APK handover, physical-phone or internet verification was performed.

The reconciliation work is pushed as `eff6863`. It remains detached: no live ending
owner invokes it, no Game metadata/banner or wire behavior changes, and the
ending checkpoint is still held. Next bind verified session context and source
ownership to per-peer completion receipts and owned banner effects, before the
high-score stage in the original order. A reconciled disk receipt alone must not
release that checkpoint or substitute for verified episode observation.

### Episode-effect descriptor and receipt agreement plan (2026-11-30)

Build a pure immutable descriptor from the validated ending ledger, exact final
record/configuration/proposal, session ID, current epoch and verified observer
context. Include completed-level count and observed death/mutator fields. Add a
read-only backend accessor that obtains that context itself; failed/incomplete
history cannot provide a descriptor even when a controlled ending candidate is
otherwise accepted. Test owned copies and source/session/epoch/run binding.

Add a bounded fixed-size receipt codec with a distinct magic and no Variant/JSON
deserialization. Bind sender role, session, epoch, final tick, decision and
descriptor digest. Exchange READY, APPLIED and ACK messages. Both READY messages
must precede local persistence authorization. APPLIED carries a digest of the
explicit local disk receipt bound to descriptor/player; private profile bytes,
paths and unlock IDs do not cross the wire. Local profiles and receipt digests
may differ. Completion requires local application, remote application and the
remote acknowledgement of the local receipt. Duplicate identical messages are
idempotent; conflicting receipts, wrong context/sender, invalid ordering and
timeouts fail closed. Duplicate traffic must not extend deadlines.

Implement this as a detached pure coordinator. It neither writes profiles nor
queues banners/metadata, and the existing transport/ending owner does not yet
invoke it. Explicit local application accepts only a valid owned disk receipt
with the two Completed values; the future live owner must obtain that receipt
from the reconciled writer after rechecking verified descriptor ownership.
No automatic profile effect, frontend transition or high-score gate changes in
this step. Verify codec bounds/malformed packets, both-role barriers, asymmetric
local receipts, duplicates/conflicts/timeouts and backend rejection of failed
history; then integrate an owned live effect executor and transport routing
before enabling the original-order Completed/achievement/high-score flow.

### Episode-effect descriptor and receipt agreement evidence (2026-11-30)

`network_episode_effects.gd` builds the owned descriptor and validates its exact
shape/digest. The backend's read-only `episode_effect_descriptor` obtains run
context from the native observer itself, then binds the committed ending,
configuration/result/core, current session/epoch/tick and decision. Missing or
failed run observation produces no descriptor; a valid ending ledger alone is
insufficient.

`network_episode_effect_wire.gd` uses exactly 96 bytes with `OTE1` magic, bounded
roles/decision, u32 epoch/tick, fixed session/descriptor/receipt bytes and a zero
reserved field. READY has no receipt payload. Parsing rejects wrong lengths,
sender roles, magic/kind/reserved values and unexpected READY bytes. It never
deserializes objects, Variants or JSON. `network_episode_effect_flow.gd` owns the
30-second fixed deadline, both-role readiness, explicit local receipt, remote
receipt and acknowledgement. It checks the two literal Completed fields and
unique bounded new IDs locally, hashes the owned receipt with descriptor/player,
and sends only the digest. Duplicate messages do not extend the deadline;
conflicts, invalid acknowledgements, wrong context and early messages fail
closed and discard unsent messages. Completion itself neither performs nor
authorizes a gameplay continuation; a future transport owner must flush outgoing
acknowledgements successfully before handing off.

Eight focused gdUnit cases pass, including a real two-role ENet/lobby exchange
of all six fixed-size messages, delayed guest application and asymmetric profile
receipts. Other cases cover descriptor/source/run ownership, readiness and both
receipts/ACK, duplicates/timeouts/conflicts, context/sender/order failures,
malformed packets, invalid local receipt fields and conflicting local receipts.
Game/save sentinels are inherited from the campaign fixture. The strengthened
real gameplay ENet ending case also passes: a controlled committed ending after
ordinary GAMEOVER still cannot obtain an effect descriptor, and its native
owner/tick/diagnostic remain unchanged. These are nine focused cases total, all
actual exit 0 with zero errors/failures/orphans. Reports/logs are under
`build/effect-receipt-final-report`, `build/effect-receipt-final.log`,
`build/effect-receipt-enet-report` and `build/effect-receipt-enet.log`.

All three Windows shutdown probes exit 0 (`build/effect-receipt-shutdown`).
Formatting/lint passes for all six changed/new GDScript files, and
`git diff --check` passes. Rust was unchanged; its tests/Clippy were not repeated.
The existing strict Clippy and unavailable Linux/physical-phone/internet
limitations above remain. No APK or package handover is claimed.

This work is pushed as `aa24a9b`. The coordinator is detached and its real-ENet test is
an explicit harness; the live gameplay receiver does not route these packets.
No profile writes, Completed metadata, banner queues or frontend transitions are
automatically introduced. Next implement the owned live effect executor and
transport routing, recheck descriptor/native/session ownership at persistence,
retain owned banner receipts, then insert the original-order boundary before
high scores. The held ending checkpoint remains held.

### Backend-owned episode-effect execution plan (2026-11-30)

Add a RefCounted executor with a weak session reference, owned descriptor/player/
path, receipt coordinator and native reconciled writer. Explicit preparation
requires both the verified descriptor accessor and completed ending presentation.
Recheck running session and exact descriptor before each settle and immediately
before commit; do not accept a caller-provided replacement run context. Send
queued READY before attempting persistence. Once both roles are ready, prepare
and commit the strict reconciled writer synchronously, retain its owned receipt,
report application to the coordinator and flush APPLIED/ACK. Revalidate the disk
receipt before exposing completion. No native stepping, rendering, local
achievement hook or Game metadata/banner write belongs in this executor.

Route the distinct fixed effect packets in the gameplay backend. A valid early
READY may initialize the other peer only after its own verified ending and
presentation checks; old-session/old-epoch packets are ignored, conflicting
current context or ordering fails closed. Process polling checks only the fixed
deadline; explicit preparation and incoming messages settle the executor. Avoid
rehashing the profile/native diagnostic every rendered frame. Stop/failure/adoption discard the weak
owner and protocol state. Preparation failures from missing eligibility do not
invent successful run history; persistence/transport failures close the session.

Expose explicit prepare/complete/receipt and one-time banner-claim APIs. Claims
are bound to the descriptor and available only after receipt agreement and
successful outgoing flush. Return owned banner IDs without appending to Game's
queue; reject wrong-source claims and make repeated claims empty. Retain the
original Completed names in the owned receipt. This backend step does not yet
change the high-score screen owner or existing scene progression, so controlled
UI fixtures do not have to fabricate award eligibility. Next insert this tested
boundary into the existing original-order scene handoff, transferring names and
banners exactly once before high scores.

Test the executor against contract fixtures with real native profile files,
both-role readiness, independent profiles, source/session changes during prepare,
disk/cache/write/send failure and banner ownership. Keep those fixtures explicit:
they test execution ownership, not proof of native episode history. Use the real
gameplay ENet ending harness to verify that failed history cannot start the live
executor or cause a profile write. Preserve existing high-score/backend behavior
until the screen-owner insertion step; report this remaining limitation.

### Backend-owned episode-effect execution evidence (2026-11-30)

`network_episode_effect_executor.gd` owns a weak session reference, immutable
descriptor, native reconciled writer, disk receipt and unclaimed banner IDs.
It rechecks running role/session/ending ownership at execution and again after
native preparation, immediately before commit. READY is flushed before any
write; APPLIED/ACK are flushed before completion can be exposed. The live
backend exposes explicit prepare/complete/receipt/claim methods and routes the
fixed effect packets, including authenticated early READY preparation, stale
session/epoch handling and current-context rejection. Stop/failure/adoption
clears its executor. Frame polling only checks the deadline; native/profile
hashing stays at execution/receipt boundaries.

The executor exposes owned Completed metadata and a descriptor-bound one-time
banner claim only after both peer receipts and acknowledgement, successful
flush and fresh session/disk verification. It does not call local achievement
hooks or modify Game metadata/banner queues. A local commit is durable even if
the subsequent send/peer agreement fails: there is no distributed rollback of
earned local awards. That failure withholds agreement and banner claims; the
future screen owner must handle abort/notification ownership explicitly rather
than pretending both phones completed. This behavior is covered by a send-failure
test on each side of the commit boundary.

Eight executor contract cases pass against real native profile files, alongside
the eight inherited descriptor/receipt/real-ENet cases (16 total). Coverage
includes no write before READY, independent local profiles, changed ownership
immediately before commit, freed weak owner, corrupt/missing-parent profiles,
send failure before/after commit, changed committed output, owned receipt copies,
source-bound one-time banners, unsaved cached unlocks/counters surviving ordinary
save, and deadline polling without owner hashing or writes. These fixtures are
explicit contract inputs, not claims that a native episode was observed.

The strengthened real gameplay ENet ending case passes: failed run observation
cannot start the executor, create an executor receipt or change the profile;
an injected stale effect packet is ignored and an ineligible current packet
closes the session without writing. All six existing gameplay ENet regressions
also pass. This is 23 focused Godot cases total, actual exit 0 and zero errors,
failures and orphans. Final executor results are in
`build/effect-executor-final-report`/`build/effect-executor-final.log`; gameplay
results are in `build/effect-executor-enet-report`/`build/effect-executor-enet.log`.

All three Windows startup/idle/active shutdown checks exit 0
(`build/effect-executor-shutdown`). Formatting/lint passes for the four changed/
new GDScript files, and `git diff --check` passes. Rust was unchanged and its
tests/Clippy were not repeated. Existing Linux/package/phone/internet validation
limits above remain; no build handover is claimed.

The backend work is pushed as `bb2399e`. The existing high-score screen owner does not
yet invoke the effect boundary, so no new automatic screen progression or Game
metadata/banner transfer is enabled. Next insert the tested executor into that
original-order handoff, transfer owned Completed names and banners exactly once,
and cover successful live ownership plus cancellation/reentry before enabling
the next campaign route. The final ending checkpoint remains held.

### Original-order screen handoff plan (2026-11-30)

The maintainer chose the existing black frame between original screens: keep
the original ending fade, wait on black for effect agreement, then open the
original high-score view. No new text, controls, artwork or wait widget is added.
The high-score owner starts the executor, defers high-score preparation until
agreement, rechecks descriptor/ending ownership, then publishes Completed names
and pending banner IDs through one backend-owned delivery operation.

Retain the delivery bundle/publication marker in the executor so a released or
recreated screen cannot duplicate notifications. Claim banner IDs only once,
retain an unaccepted bundle for retry, and require fresh session/profile receipt
validation before delivery. The actual Game update is synchronous with no local
achievement/save hook: copy the pending queue, append owned IDs, assign both
literal names and the queue, then acknowledge publication. A failed delivery
callback must make no external changes. No Game changes occur while merely
waiting. Cancellation and stale deferred callbacks cannot publish or open views.

Gate backend high-score context on publication, including incoming OPEN. A slow
guest may publish an already agreed valid effect receipt before accepting host
OPEN; a missing receipt must never bypass the gate. Keep controlled high-score
fixtures explicit: their failed-native history tests only the preexisting score
subsystem, so use a named fixture override for the effect prerequisite and a
presentation-only owner override where needed; these must never award a fake run.
Add focused owner/real-file delivery tests for ordering, waiting, duplicate
signals, release/reentry, wrong lineage, cancellation and delivery failure, plus
the existing high-score scene/backend regressions and real failed-history guard.
Campaign continuation/credits/rewards remain held after the existing checkpoint.

### Original-order screen handoff evidence (2026-11-30)

The approved black-frame handoff is implemented in `network_high_score_owner.gd`.
It starts the effect boundary, waits without opening a child view, checks the
agreed descriptor against the owned ending, publishes once, then prepares the
original high-score sequence. Back/release/generation checks protect the wait
and deferred callbacks. No extra wait text/widget or changed name/table layout
was introduced.

The executor retains its delivery bundle and publication marker across screen
reentry. A rejected non-mutating callback can retry the same owned bundle;
successful publication is idempotent. The backend's synchronous consumer assigns
both literal Completed names and appends owned IDs to a copied Game pending
queue, without invoking the local achievement/save hook. Backend high-score
context now requires publication. A valid already-agreed guest receipt can be
published before accepting an early host OPEN, retaining the slow-view behavior
without bypassing ordering or duplicating notifications.

Eight owner-flow cases and nine executor/delivery cases pass (17 total), with
actual exit 0 and no errors/failures/orphans. They cover black waiting, effect/
publication/high-score order, unchanged original stages, wrong lineage, rejected
publication, cancellation, stale callbacks, released/recreated owners, retained
bundles, and real native profile receipts delivering Game names/IDs exactly once.
Game state in the real-delivery fixture is restored before its inherited
mutation sentinels run. Results: `build/effect-handoff-final-report` and
`build/effect-handoff-final.log`.

Four final ENet score cases pass: original live name/table ownership and host
save, slow-guest OPEN publication, no-qualification behavior, and host persistence
waiting for guest readiness while preserving other tables. These use explicit
score-subsystem contract overrides because their controlled GAMEOVER histories
must never authorize episode awards. The scene fixture bypasses only effect
execution to preserve its independent original-screen regression coverage.
Neither fixture override is a production fallback or proof of earned native
episode completion. Results: `build/effect-handoff-enet-final-report` and
`build/effect-handoff-enet-final.log`. An earlier redundant combined run was
stopped; only the completed final run counts here.

The real default-backend ENet guard also passes: incomplete observation cannot
prepare effects or high scores, publish a receipt or write the profile; stale
effect traffic is ignored and ineligible current traffic closes safely.
Results: `build/effect-handoff-guard-report`/`build/effect-handoff-guard.log`.
This is 22 focused Godot cases total. All three Windows shutdown probes exit 0
(`build/effect-handoff-shutdown`); formatting/lint for eight changed GDScript
files and `git diff --check` pass. Rust was unchanged and its tests/Clippy were
not repeated. No Linux/package/APK/physical-phone/internet verification is claimed.

The handoff work is pushed as `a4a0405`. The live original-order entry is wired, but
successful naturally won campaign/independent-process journeys remain pending.
Credits, approved wrap reward and next-episode loading still follow the held
post-high-score checkpoint. Banner IDs are safely in Game's pending queue;
`network_level._ach_start/_ach_tick` still intentionally skip local achievement
tracking, so the next network-level presentation must explicitly play pending
banners without reactivating those local hooks. This playback is not claimed as
implemented by the queue transfer here.

### Original network credits implementation plan (2026-11-30)

The maintainer chose original scrolling credits on both phones, host skip, and
both final fades before continuation. Audit result: the maintained credits loop
holds its last tick until input; it does not automatically advance at the end.
Preserve that behavior, artwork/fonts/palette, music, image fades, ship motion,
scroll arithmetic and timing. Credits remain conditional on wrap from episode
greater than two, and do not authorize reward or next-episode loading.

First implement one detached screen and descriptor. Derive a single context-
neutral story page from the validated ending ledger and owned episode, with a
source-bound cosmetic seed. Reuse the existing story readiness/host commit and
both-finish coordinator: the page becomes ready after the original entry fade,
host input requests the shared skip, commit ends each scroll and each finished
signal follows its original final fade. Rendering need not become a simulation
tick or touch gameplay RNG. A credits descriptor is presentation permission only.

Add small virtual providers to the original renderer for data directory, ships,
cosmetic RNG, ready notification, stop/capture checks and asset availability;
keep all local defaults identical. The network adapter supplies its owned episode
table/data path and independent seeded RNG, avoiding stale guest Game fields.
Reuse the detached story adapter's input filtering, guarded fades, lifetime and
commit checks. Missing assets, early commits, wrong source and release must not
emit a successful finish. Do not change static story context, Game campaign or
profile state. No generic controls or extra overlay are introduced.

Test all five ending conditions, strict descriptor/source validation, original
frame equivalence for the same cosmetic seed, guest input rejection, delayed
peer readiness/host commit, both final fade receipts, missing assets and release
during fading. Use isolated Game/save/native diagnostic sentinels. This screen
increment remains detached until session-owned credits routing after agreed
high scores is added; the live final checkpoint stays held meanwhile. Reuse the
existing bounded story phase timeout, not an automatic credits advance. Follow
with live ownership and then reward/next-episode routes and banner playback.

### Original network credits screen evidence (2026-11-30)

`network_episode_credits.gd` derives a single owned context-neutral page from the
validated ending ledger only for wrap from episode >2. Its cosmetic seed is
derived from the ending/session and never consumes simulation RNG. The detached
`network_episode_credits_view.gd` reuses the original scrolling renderer, its
artwork/font/palette/music and timing through small providers with unchanged
local defaults. It supplies its own episode ship table and data directory,
filters guest input, reports ready after the entry fade, requests skip only on
the host, stops only on agreed commit and finishes only after the final fade.
The original last-tick hold remains; network capture does not silently skip it.

Five credits cases pass: all five ending conditions and descriptor checks,
66 original/network indexed frames through the first entering text with the
same seed, unchanged full native diagnostic during rendering, delayed readiness/
host commit with both final-fade receipts, injected unavailable assets and early/
wrong commits, and removal during the held final fade without successful finish
or replacement-pixel writes. Game/save mutation sentinels are inherited. The
missing-asset case explicitly injects unavailable availability after loading
known data; it is not an Android packaging check.

The five existing detached story-view cases, six local story/score/save cases
and eight story-page/codec cases also pass: 24 Godot cases total, actual exit 0,
zero errors/failures/orphans. Reports/logs are in
`build/network-credits-final-report`/`build/network-credits-final.log` and
`build/network-credits-local-report`/`build/network-credits-local.log`.
All three Windows startup/idle/active shutdown probes exit 0
(`build/network-credits-shutdown`). Formatting/lint for all four changed/new
GDScript files and `git diff --check` pass. Rust was unchanged; no Rust rerun,
exported Linux gate, APK handover, phone or internet verification is claimed.

The credits screen work is pushed as `8892088`. It is detached: no automatic session
route invokes it yet, and no reward, episode mutation, profile write or next
level is authorized by its descriptor. Next add session-owned credits agreement
and scene routing after high scores, retain the checkpoint for remaining reward/
next-episode adoption, and explicitly wire network pending-banner playback when
that next level is enabled. Review this original screen independently before
adding another frontend screen.

### Session-owned credits routing plan (2026-11-30)

Keep the approved original credits presentation and host skip. Add a distinct
fixed-size wrapper around the existing story READY/ADVANCE/DONE messages so
delayed score/story traffic cannot be interpreted as credits. Own a separate
credits coordinator/descriptor/receipt in the backend, with matching session,
epoch, final tick and decision. Require high-score completion, published episode
effects, a valid unchanged ending ledger and the existing conditional credits
descriptor. Early READY may prepare the remote coordinator, but never mark its
view ready. Reject early advance/done and wrong current context; ignore valid
old-session/old-epoch messages. Poll the existing bounded phase deadline and
clear credits state on stop/failure/adoption.

Add a credits owner/scene that binds only the independently derived descriptor,
connects ready/host-request/final-fade signals to the backend, and reports done
only after both finish receipts. Guard descriptor changes, connection loss,
release/reentry and stale callbacks. Guest Back may leave; host input skips the
original scroll through agreement. Neither owner nor backend applies reward,
episode changes or profile effects. Reuse original music/rendering and the
detached view's input/fade guards.

After high-score agreement, the session routes to this owner only when the
validated ending requires credits; otherwise retain the existing checkpoint.
After both credits fades/receipts retain a post-credits checkpoint, with the
original native runner still held. Reward and next-episode adoption remain next.
Test packet domains/limits, actual ENet credits coordination with delayed guest
readiness and final fade, owner/session route contracts, cancellation and owned
receipts, native/Game/save invariance, and the default backend's prerequisite
rejection. Explicit eligible-phase fixtures test routing, not earned episode
history. Preserve the non-credits high-score route and report source/phone limits.

### Session-owned credits routing evidence (2026-11-30)

The backend now owns a separate credits descriptor/coordinator/receipt after
high-score completion and published episode effects. The `OT2C` protocol wraps
only the three fixed story-control kinds in exactly 72 bytes; ordinary story
packets cannot be decoded as credits. Backend preparation, incoming messages and
view actions revalidate the current ending/context. Early READY configures only
agreement, never remote rendering readiness. Old session/epoch traffic is ignored;
early/current invalid traffic fails closed. Stop/failure/adoption clears ownership.

`network_episode_credits_owner.gd` and its scene bind the independently derived
descriptor and connect the original view to readiness, host skip, commit and
both-finish receipts. They guard changed lineage, connection loss, release and
stale signals. Completion and failure latches are distinct so Back can leave the
held post-credits checkpoint once. Rejected guest skip input does not invalidate
an already completed receipt. The session now conditionally routes here after
high scores; non-credits endings retain their previous checkpoint. The final
native simulation remains held; no reward, episode/profile change or next-level
load is performed by credits.

Four new coordinator/owner/codec cases plus the five inherited detached credits
cases and eleven campaign-flow regressions pass (20 total). The real-ENet
eligible-phase contract uses both owners and session drivers with delayed guest
readiness, host request, held final fades, both receipts, owned native diagnostic
invariance and Back/disconnect cleanup. Other cases cover packet domain/size/
sender rejection, stale messages, early DONE, timeout, send failure, release and
changed source. Campaign-flow cases cover both credits and non-credits branches.
Game/save sentinels remain unchanged. These fixtures supply explicit eligibility;
they do not establish earned native episode history.

One real default-backend ENet prerequisite case also passes: active native peers
cannot prepare/view/advance credits without completed high scores and valid
ending prerequisites; old-session traffic is ignored and ineligible current
traffic closes safely. No native advance or ownership mutation occurs during
the rejected local requests. This is 21 focused Godot cases total, actual exit 0,
zero errors/failures/orphans. Final results are in
`build/credits-routing-final-report`/`build/credits-routing-final.log` and
`build/credits-routing-guard-report`/`build/credits-routing-guard.log`.

All three Windows startup/idle/active shutdown probes exit 0
(`build/credits-routing-shutdown`). Formatting/lint for eight changed/new
GDScript files and `git diff --check` pass. Rust was unchanged, so its tests and
Clippy were not repeated. Existing package/phone/internet and naturally won
campaign/independent-process coverage limits remain; no build handover is claimed.

The credits routing work is pushed as `b0be4e1`. Next implement the already approved
agreed wrap reward and owned episode history/next-episode transition, plus network
pending-banner playback on the newly enabled level. Do not release the held
checkpoint by skipping any remaining ending effect or invoking local campaign
hooks against stale Game state.

### Agreed episode-wrap reward implementation plan (2026-11-30)

The maintainer already expressly approved this scoped original reward adaptation,
including the known unavailable `c-final` reference. Rechecked maintained source:
`Game.give_super_carrot` sets P1 loadout indices 0..4 to [2,23,1,24,1] and P2 rear
weapon index 3 to 24. P1 index 4 is co-op lives; P2 power/lives are unchanged.
Preserve cash, armor/shield/sidekick/link carry and all other fields. Do not call
the local Game hook against stale network Game equipment or mutate the ended
native. Native adoption of the resulting equipment is a subsequent owned request.

Build a pure source-bound outcome from the validated ending and final equipment/
carry. Non-wrap endings use no roll and unchanged equipment. Wrap uses one
explicit 0..5 choice, with zero winning. Host sampling uses independent Crypto
bytes and bounded rejection of 252..255 for an unbiased six-way result; do not
consume simulation or cosmetic-hint RNG and do not fall back to a biased draw.
Exhausted entropy fails. Retain the first accepted choice; retries/duplicates may
not reroll. Bind original result/configuration/proposal/ending and seal the
owned output; validate by independently reconstructing it.

Add a separate bounded binary OFFER/ACK/COMMIT domain containing only context,
ending/outcome digests and the small roll. Guest independently derives the
original equipment result before ACK. Host exposes completion only after COMMIT
send; guest only after COMMIT receipt. Reject role/context/choice conflicts,
premature controls and timeouts; duplicates are idempotent and do not extend the
deadline. Reuse reliable transport without sending equipment or decoded objects.

Expose explicit backend preparation/result APIs only after published episode
effects, completed high scores and required credits receipts. Revalidate current
source around proposal/receive/result access and clear on stop/failure/adoption.
This increment has no automatic scene transition, Game/profile mutation, new
frontend or native load: retain the checkpoint and the agreed outcome for the
next-episode builder. Test all rolls against maintained local equipment changes,
both life/power bytes and unowned carry/cash, entropy boundaries, role/order/
duplicate/conflict/timeout cases, real ENet agreement, and default-backend early
rejection with unchanged native diagnostics. Do not claim frozen-reference or
physical-phone evidence. Follow with owned history/next-episode loading and
network banner playback, using this committed choice rather than drawing again.

### Agreed episode-wrap reward evidence (2026-11-30)

`network_episode_reward.gd` reconstructs an owned outcome from the validated
ending/result/configuration/proposal and an explicit roll. Source equipment is
validated before and after the assignment, so a winning reward cannot sanitize
invalid input. Non-wrap requires -1 and no equipment change; wrap accepts 0..5,
with zero assigning exactly the approved maintained fields. Both full cash
values, raw equipment tails and all seven carry fields are preserved.

`network_reward_protocol.gd` carries only context, roll and ending/outcome digests
in exactly 96 `OT2R` bytes. `network_reward_agreement.gd` retains the first choice
and independently reconstructs the guest outcome before ACK. It rejects ACK
before OFFER send and COMMIT before ACK send; host completion requires successful
COMMIT flush. Duplicates do not reroll or extend the deadline. Wrong role/source/
context, conflicting choice, timeout and send failure cannot expose a result.
Backend explicit preparation is gated by published effects, high scores and any
required credits; its first host preparation samples at most 32 independent
Crypto bytes with rejection, and retries use the retained choice. Result access
rechecks the unchanged ending. Stop/failure/adoption clears the agreement.

Seven reward cases pass. They compare all original ending conditions and every
allowed roll with the maintained `Game.give_super_carrot` hook, restoring Game
state before mutation sentinels; verify P1 life reset/P2 power-and-life preservation,
255/256 boundaries, carry/cash preservation and malformed source rejection;
count exactly 42 accepted byte values per outcome; check entropy exhaustion,
send ordering, duplicate/conflict/stale behavior, timeout, malformed codec and
send failure; and agree a result over real ENet with unchanged full native
diagnostic and Game/save sentinels. This is maintained-source evidence under the
existing express approval, not new frozen `c-final` verification.

One real default-backend ENet prerequisite case also passes: repeated early
requests leave no agreement/draw/result and preserve native identity/diagnostic;
old-session offers are ignored and ineligible current offers close safely.
Eight Godot cases total report actual exit 0, zero errors/failures/orphans.
Reports/logs: `build/episode-reward-final-report`/`build/episode-reward-final.log`
and `build/episode-reward-guard-report`/`build/episode-reward-guard.log`.
All three Windows startup/idle/active shutdown probes exit 0
(`build/episode-reward-shutdown`). Formatting/lint for six changed/new GDScript
files and `git diff --check` pass. Rust was unchanged and its tests/Clippy were
not repeated; no package/APK/phone/internet validation is claimed.

The reward work is pushed as `3974bd8`. Preparation is explicit backend functionality;
the live checkpoint does not yet schedule it automatically or apply equipment.
No frontend, Game/profile write, native adoption or campaign-history mutation was
added. Next consume the retained agreed outcome in an owned next-episode request,
schedule the original announcement/continuation, preserve initial/repeated history,
and enable pending-banner presentation without local achievement hooks. Never
draw a second reward choice while building or adopting that request.

### Owned next-episode plan and announcement implementation plan (2026-11-30)

The maintainer chose the original palette-5 next-episode announcement on both
phones with centered name/prompt, host advance and both final fades before load.
Audit: `Game.campaign_next_episode` resumes at section 1. `advance_campaign`
passes initial difficulty, current ship and the prior debrief alive/cube values
to `TyrianCampaign.run_script`. The completed network proposal already contains
the approved adjusted two-player difficulty; do not adjust it a second time.
Keep initial episode/difficulty and set repeated = previous repeated OR wrap.

Build a detached owned entry plan from the validated ending, agreed reward,
explicit seed and native section-1 script snapshot. Preserve rewarded equipment,
both full cash values and all carry bytes; do not infer alive from the reward's
life byte. Retain the complete original entry, including shop/story/autosave or
unsupported effects, rather than silently jumping to a default level. Reject
unsupported stops. Produce a native request only for an actual direct level and
only when existing story-receipt accounting accepts every effect. Shops need the
existing host-operated route in a later integration step. Bind request to plan,
ending/result/configuration/reward/history without rerolling or touching Game.

Extract the maintained announcement renderer behind unchanged local defaults and
a small detached adapter. Own the next episode and source/descriptor instead of
reading stale guest Game. Reuse the one-page readiness/host-commit/both-finish
protocol and guarded original fades; no gameplay tick or RNG is consumed by the
announcement. Test original pixels/palette/name placement, guest input rejection,
release/fade cleanup, native script arguments, all target episodes/reward outcomes,
history/cash/carry ownership, strict source checks and pending-effect refusal.

This increment supplies the plan/request builder and one detached original
announcement screen. Next wire session-owned plan agreement and announcement
receipt, then native load/activation/adoption with explicit cross-episode history
and observer ownership. Only after those barriers may the live checkpoint move.
Wire pending network banner playback without local achievement hooks at that
new-level handoff. No Game campaign hook, automatic reward application, native
adoption or profile write is introduced by detached preparation.


### Detached next-episode entry and announcement evidence (2026-11-30)

`network_next_episode.gd` independently rebuilds the owned plan from the original
configuration, debrief, continuation, history and agreed reward. It preserves
initial difficulty/history, sticky repeated history, both complete cash values,
equipment and carry. Section 1 receives the prior debrief alive/cube values even
when the reward resets P1 lives. The already agreed difficulty is reused once;
unreviewed difficulty rules are rejected. No reward draw, Game write or runner
adoption occurs. The backend read-only getter remains unavailable before reward
and ending prerequisites complete.

The full native entry is retained. A direct-level projection uses the existing
validated continuation request and requires original story receipts; shops and
autosave effects cannot be silently bypassed. An independent native runner
accepts the direct request at tick zero with the exact rewarded equipment, both
64-bit cash values and seven carry fields. This proves detached preparation,
not a live campaign transition or an earned multi-episode journey.

`story_screens.gd` extracts its existing palette-5 renderer without changing the
local flow. The detached announcement model/view owns the target episode and
reuses guarded original fades and host-only page input. Indexed pixels and full
RGBA match the original for all five names. Guest input, early commit, final-fade
holds and removal cleanup are tested. A rendering descriptor alone grants no
load/adoption permission.

The live checkpoint remains held. Next agree the complete plan, own the live
announcement and both-finish receipt, then integrate native loading/activation,
cross-episode history/observer adoption and pending-banner playback. The existing
reward choice must be consumed, never drawn again. Shop/story/autosave routes
must retain their original effect accounting.

Validation: 22 distinct Godot cases pass with actual process exit 0 and zero
errors/failures/orphans: four next-episode builder cases, three announcement
cases, eight existing continuation-loader cases, one real default-backend ENet
prerequisite case and six local story cases. The four builder cases were rerun
after the final difficulty-review safeguard. Reports/logs are under
`build/next-episode-final-report`/`build/next-episode-final.log`,
`build/next-episode-guard-report`/`build/next-episode-guard.log`, and
`build/next-episode-local-report`/`build/next-episode-local.log`. All three Windows
startup/idle/active shutdown probes exit 0 (`build/next-episode-shutdown`).
Formatting/lint for eight changed/new GDScript files and `git diff --check` pass.
Rust is unchanged; Rust/Clippy were not rerun. No exported Linux package, APK,
physical-phone or internet validation is claimed. This increment is pushed as `142d4c6`.


### Next-episode agreement implementation plan (2026-12-01)

Before attaching the approved announcement to a session, agree the entire owned
entry plan. Add a distinct bounded OT2J packet domain carrying only role, session,
epoch, final tick, decision, agreed reward digest, retained host seed and plan
digest. Each peer independently derives the complete entry using its own frozen
configuration/debrief/proposal/history/reward and read-only native script oracle.
Never accept remote equipment, history or script data. Retain the first host
seed; retries must not sample another seed or reward. Fail closed on changed
source, different native route, invalid seed/context, conflicting duplicates,
wrong role, premature ACK/COMMIT, deadline or send failure. Ignore stale sessions
and older epochs. Expose the owned plan only after the relevant send boundary.

Wire explicit backend preparation, packet dispatch, polling and cleanup behind
completed reward and all existing ending prerequisites. Revalidate original
sources and the complete independently rebuilt plan whenever exposing an agreed
result. No automatic scene progression, announcement permission, native load or
adoption, Game/profile mutation, gameplay tick/RNG, history or observer reset is
introduced in this increment. This is the prerequisite for the next increment's
session-owned announcement/receipt; the live checkpoint remains held.

Test both roles over real ENet with unchanged native diagnostics, source-bound
independent derivation, first-seed ownership, mutated returned copies, source and
route disagreement, malformed/role/stale packets, duplicate ordering, timeout and
send failures. Extend the default-backend prerequisite test so early preparation
and unsolicited packets cannot bypass an incomplete reward. Run relevant Godot
regressions, formatting/lint, Windows shutdown probes and diff checks. Do not
claim an earned multi-episode journey, Linux package, phone or internet evidence.

Transport audit during this increment found that the startup adapter forwarded
only ordinary OT2N gameplay and OT2H high-score packets while RUNNING. The newer
credits, reward and episode-effect domains would fall into the startup decoder.
Extend its existing bounded allowlist with exact sizes for OTE1 (96), OT2C (72),
OT2R (96) and OT2J (104), keeping startup-phase/receiver restrictions. OT2J is
distinct from OT2N ordinary gameplay. Verify actual forwarding and explicit
backend agreement on real transport; contract fixtures do not prove earned
eligibility. Keep unknown/oversized packets rejected by the existing decoder.


### Next-episode agreement evidence (2026-12-01)

`network_next_episode_protocol.gd` encodes exactly 104 OT2J bytes with a reserved
zero byte, role-specific OFFER/ACK/COMMIT, session/epoch/final tick/decision,
reward digest, seed and plan digest. `network_next_episode_agreement.gd` retains
the first host seed and independently rebuilds the full native section-1 entry
on the guest. It copies all original sources and rechecks the local native route
before exposing its owned result. No remote equipment/history/script is accepted.
The guest must send ACK before accepting COMMIT; the host must send OFFER before
accepting ACK, then successfully send COMMIT before exposing the plan. Duplicate
traffic neither rerolls nor extends deadlines. Conflicts, changed sources,
wrong role/context, timeout and send failure cannot expose a plan.

Explicit backend preparation requires the completed agreed reward and all its
existing ending milestones. It samples eight Crypto seed bytes once for a new
host agreement; retry preparation retains the existing seed. Packet dispatch,
polling, cleanup and result revalidation are wired. The result getter rechecks
current owned inputs, so losing eligibility or changing history cannot expose
the old plan. Stop/adoption clears this agreement with the ending state.

Six agreement cases cover owned copies, retained seed, ordering/send failure,
codec/context/stale traffic, deadline, independent native-route disagreement and
late source changes. One uses real ENet with an unchanged independent native
diagnostic and inherited Game/save sentinels. Another uses the production
backend preparation/dispatch/result and startup adapter over real ENet, with an
explicit eligible-phase contract fixture; it verifies retries, source changes
and stop cleanup. The fixture supplies ending eligibility and RUNNING startup
phase, so it is not proof of an earned ending or full campaign journey.

The existing startup transport case now completes its genuine negotiation and
checks exact forwarding of ordinary gameplay, high scores and all four ending
domains, then rejects an oversized OT2J packet. This fixes a prior routing gap:
ending codecs and direct lobby tests alone had not established that the startup
adapter forwarded those domains. Two default-backend prerequisite cases verify
that repeated early preparation leaves no agreement and unchanged native state,
and stale/unsolicited next-episode traffic cannot bypass an incomplete reward.

The live checkpoint still does not schedule the reward or next-episode agreement.
Next attach the approved original announcement to the agreed plan with a separate
readiness/host-advance/both-finish receipt and session-owned cleanup. Follow with
receipt-accounted entry routing, cross-episode load/activation/history/observer
adoption and pending-banner playback. No automatic announcement or native load,
Game/profile write, gameplay tick or gameplay RNG change was added here.

Validation: 18 distinct Godot cases pass with actual process exit 0 and zero
errors/failures/orphans: six agreement/backend cases, four startup-transport cases,
two prerequisite cases and six existing native gameplay connection regressions.
Final reports/logs are `build/next-episode-agreement-final-report` /
`build/next-episode-agreement-final.log` and
`build/next-episode-agreement-regression-report` /
`build/next-episode-agreement-regression.log`. Formatting/lint for seven changed
or new GDScript files and `git diff --check` pass. All three Windows startup,
idle and active shutdown probes exit 0 (`build/next-episode-agreement-shutdown`).
Rust is unchanged and its tests/Clippy were not repeated. No Linux package, APK,
physical-phone or internet validation is claimed. This increment is pushed as `96637c0`;
the previous announcement/request-builder increment was pushed as `142d4c6`.


### Session-owned announcement implementation plan (2026-12-01)

Keep the approved original palette-5 presentation on both phones and host-only
advance. Add a separate fixed 72-byte OT2A domain around the existing story-page
protocol so announcement controls cannot commit credits or ordinary story pages.
Build the descriptor only from the completed agreed next-episode plan. Own one
page readiness, host advance, and per-peer final-fade DONE/receipt. Reject early
DONE, changed source/role/context, invalid packet, timeout and failed send; stale
sessions/older epochs retain the existing story flow's rejection/ignore rules.

Expose explicit backend preparation/action/committed-page/completion/receipt
methods with current-plan revalidation, polling, dispatch and stop/adoption
cleanup. Add a scene owner that binds an owned descriptor, forwards only its
signals, commits only after backend agreement and reports completion only after
both local fade and shared DONE agreement. Release, replacement, focus loss,
disconnect, changed source and delayed callbacks must not report success.

Wire an explicit session entry from the held ending checkpoint after a completed
plan agreement, and return to the held checkpoint with an announcement receipt.
Do not automatically schedule reward/plan preparation yet; that orchestration is
part of the next entry-routing/loading increment. Do not load/adopt a runner,
change Game campaign/history/profile, consume gameplay RNG or enable pending
banners in this increment. Re-entry after the same completed announcement must
not replay it. Keep the original existing ending/credits checkpoints working.

Test real ENet owners/session routing with held fades and host/guest input,
independent unchanged native diagnostics and Game/save sentinels; codec/domain
separation, early DONE, source mutation, release, timeout and send failure; real
backend preparation and completion behind an explicitly eligible contract fixture;
default-backend early preparation rejection and startup forwarding; regress the
existing announcement, credits/session and gameplay prerequisite paths. Run
formatting/lint, diff checks and Windows shutdown probes. Physical phones,
internet and exported-package verification remain separate outstanding work.


### Session-owned announcement evidence (2026-12-01)

`network_announcement_protocol.gd` provides a separate 72-byte OT2A domain over
the existing bounded story controls. `network_episode_announcement_connection.gd`
owns readiness, host advance, per-peer DONE and a descriptor-bound receipt.
Explicit backend preparation derives the descriptor only from the completed
agreed next-episode plan and revalidates it for every view/action/receipt access.
Polling, packet dispatch and stop/adoption cleanup include announcement state.
The startup adapter forwards OT2A only at its existing RUNNING receiver boundary
and fixed size. It cannot be mistaken for credits or ordinary story control.

`network_episode_announcement_owner.gd` binds that descriptor to the approved
original view. It reports completion only after local final fade and shared DONE
agreement; release/removal, changed source, disconnect and leave suppress stale
success. `network_session.begin_episode_announcement` is an explicit Android-only
entry from the currently owned held ending checkpoint, requiring an agreed plan.
It releases the preceding owner, opens the announcement, then returns to a held
checkpoint only after both fades. A completed announcement cannot be re-entered.
Focus loss uses the existing generation-checked exit and delayed callbacks cannot
revive the session. The production scene is
`rewrite/godot/scenes/network_episode_announcement_owner.tscn`.

Five owner/transport/session cases cover host input before guest readiness,
guest input rejection, both held final fades, receipt, no replay, leave/release,
changed source, distinct codec, early DONE, stale epoch, timeout/send failure,
entry eligibility and focus-loss/delayed-callback cleanup. They use real ENet,
an independent unchanged native diagnostic and inherited Game/save sentinels.
The owner contract fixture supplies a render-only descriptor and eligible phase;
it is not proof of a completed plan agreement or earned campaign journey.
A separate production-backend ENet case uses the independently agreed native
plan, rejects announcement preparation before agreement, verifies both DONEs
and equal nonempty receipts, withdraws receipt on lost eligibility and checks
stop cleanup. Its existing contract fixture supplies ending prerequisites.

The existing announcement pixel/palette comparisons for all five names and
original credits/session checkpoint cases pass. Startup transport checks now
include OT2A. Default-backend prerequisite coverage rejects early preparation
and unsolicited announcement packets before a plan is agreed.

Automatic reward/plan preparation and the call to this explicit session entry
remain pending. No native loading/adoption, Game campaign/profile write,
gameplay RNG/tick change, history/observer reset or pending-banner playback was
added. Next orchestrate the retained reward and agreed plan from the ending,
then route the original entry effects and load only with the announcement receipt;
retain the separate native activation/history/observer barriers.

Validation: 32 distinct Godot cases pass with actual process exit 0 and zero
errors/failures/orphans: five announcement owner/session cases, seven plan/backend
agreement cases, four startup cases, four credits owner/session regressions,
three original announcement cases, three default-backend prerequisite cases and
six native gameplay connection regressions. Final reports/logs:
`build/announcement-owner-final-report` / `build/announcement-owner-final.log`
and `build/announcement-owner-regression-report` /
`build/announcement-owner-regression.log`. Formatting/lint for ten changed/new
GDScript files and `git diff --check` pass. All three Windows startup/idle/active
shutdown probes exit 0 (`build/announcement-owner-shutdown`). Rust is unchanged;
Rust/Clippy were not repeated. No exported Linux package, APK, physical phones
or internet verification is claimed. The previous agreement increment is pushed
as `96637c0`; this announcement-owner increment is pushed as `ef59209`.


### Automatic ending-to-announcement implementation plan (2026-12-01)

Add a small owned controller for the held post-high-score/post-credits ending.
Retain its original ending digest and decision, prepare the reward once, wait for
the committed reward, prepare the next-episode plan once, then require the agreed
plan to name that ending and reward before opening the existing announcement.
All choices and independent derivation remain in the existing backend; the
controller must not draw randomness, manufacture equipment/history, restart an
agreement, or accept a plan from another ending. Keep a bounded deadline that
repeated processing cannot extend, fail on changed source/decision/preparation,
and own copies of the completed reward/plan for lifecycle checks.

Schedule this controller from the Android session process only after the current
owned high-score/credits scene has reported both-finish completion and remains at
the held checkpoint. Use a deferred call bound to backend identity, owner identity
and session generation, with one queued call at a time; validate all three again
before any preparation or scene replacement. Preserve ending_checkpoint and the
existing explicit announcement entry. Ordinary progress and old checkpoint tests
remain valid; this new automatic scheduler is exercised explicitly. Stop/focus
loss/replacement clears it; late callbacks cannot mutate a new session. After the
announcement completes, retain the new receipt checkpoint and do not prepare or
replay reward/plan/announcement again.

Use original already-faded frames while waiting; add no UI or input changes.
This increment stops at the announcement receipt. Original next-episode entry
story/shop effects and native load/activation/history/observer adoption remain
pending; no gameplay tick/RNG, Game/profile mutation or banner consumption is
introduced. Test controller ordering, exactly-once requests, pre-existing agreed
results, timeout/source/decision/conflict/preparation errors and owned copies;
exercise automatic session routing with real ENet reward/plan/announcement
backend and held fades under explicit earned-ending contract fixtures; verify
current-owner/generation/backend guards and no replay. Regress existing ending,
credits/announcement and native prerequisite tests, lint/diff and shutdown probes.


### Automatic ending-to-announcement evidence (2026-12-01)

`network_episode_transition.gd` owns the ending/decision, committed reward and
agreed next-episode plan. It requests each backend agreement at most once,
accepts existing completed results without requesting again, and verifies the
plan's ending/reward/decision links. Copies are retained and rechecked, so later
source/conflicting-result changes cannot become a continuation. Its 30-second
wait bound is not extended by repeated processing. It draws no randomness and
never writes campaign/equipment/profile or adopts a native runner.

`network_session.gd` schedules this controller from Android processing at the
owned post-high-score or post-credits checkpoint only after the scene's shared
completion. The deferred callback checks session generation, backend identity,
owner identity, current scene and Android platform before preparation/replacement.
Stop clears pending ownership; old callbacks cannot prepare anything afterward.
The controller opens the existing approved announcement via its explicit entry.
After both final fades, the announcement receipt checkpoint remains held and
repeated processing neither restarts agreements nor replays the screen. Existing
checkpoint queries and explicit entry remain available.

Six new cases verify ordering/exactly-once requests, owned result copies,
pre-existing agreements, fixed deadline, changed source/decision/reward/plan,
failed preparation, closed backend, platform/backend/generation/stop guards, preservation of an external replacement
scene before queued preparation, and
automatic ENet session routing from both completion checkpoints. That integrated
case uses production reward, next-episode plan and announcement agreements plus
the original scene owner with held final fades; it checks retained reward object,
unchanged agreed plan, nonempty announcement receipt, no replay and an unchanged
independent native diagnostic. Inherited Game/save sentinels also pass. Its
fixture explicitly supplies an eligible earned ending and RUNNING startup phase;
it does not prove a full earned campaign or actual phone execution.

The existing campaign/ending, credits owner/session, announcement owner/session
and plan/backend tests pass. No frontend artwork/layout/input changes were made;
the original already-faded scene is retained while agreements finish. Next route
the original next-episode entry effects and require the completed announcement
receipt before loading; integrate cross-episode activation/history/observer
ownership and network pending banners separately. Those routes are still held.

Validation: 46 distinct Godot cases passed with actual process exit 0 and zero
errors/failures/orphans. The final 37-case run covers six orchestration cases,
seven existing plan/backend cases, five announcement owner/session cases, four
credits owner/session cases and 15 campaign/ending-flow cases. Nine native
prerequisite/gameplay cases also passed; after the final external-replacement
cleanup adjustment, the affected 37 cases were rerun successfully. Logs/reports:
`build/episode-transition-final-report` / `build/episode-transition-final.log`
and `build/episode-transition-regression-report` /
`build/episode-transition-regression.log`. Formatting/lint for four changed/new
GDScript files and `git diff --check` pass. All three Windows startup/idle/active
shutdown probes exit 0 (`build/episode-transition-shutdown`). Rust is unchanged;
Rust/Clippy were not repeated. No exported Linux package, APK, physical phone or
internet verification is claimed. The previous owner increment is pushed as
`ef59209`; this automatic orchestration increment is pushed as `650e5d3`.


### Receipt-gated next-episode entry routing plan (2026-12-01)

Establish the loading boundary before enabling another scene. Add a detached
entry ledger derived only from the independently agreed plan and the exact
original announcement descriptor's completed receipt. Retain the complete native
section-1 script, settings/carry/history and source digests. Reject wrong,
changed or extra receipts. Classify pending original story pages before shop or
direct level; retain shop map/stock/music without choosing a destination. Do not
silently drop autosave, mini-game, unsupported directives, standalone songs or
unapplied direct-level map effects to manufacture a loadable request. Unsupported
routes remain explicitly blocked with their original data.

For supported stories, derive the existing original story descriptor using the
owned context and background, and accept only its exact completed receipt before
projecting a direct-level request. A shop never projects a default level. Reuse
the existing next-episode request builder and native carry/difficulty rules;
never redraw a seed/reward or adjust difficulty again. These pure receipt checks
are data validation, not proof of transport completion or permission to adopt.

Add backend read-only route/request accessors behind the existing completed
announcement agreement. Rebuild from its current independently agreed plan and
backend-owned receipt/context. Do not accept arbitrary caller story receipts as
backend authority. Until next-episode story transport/owner is integrated, the
backend must hold stories/shops and expose only a direct effect-free request.
The existing session stays at its announcement checkpoint. Native preparation
is tested on an independently owned runner; live load/activation, shop/story
routing, history/observer adoption and banners remain subsequent increments.
No new frontend is implemented or built in this increment.

Test all native episode entries, exact announcement source/receipt validation,
owned copies, context-bound story receipts, shop refusal, unsupported-effect
retention, explicit direct-level native preparation at tick zero with exact
reward/cash/carry, and current-backend rejection before either final fade or
lost eligibility. Extend default-backend early rejection checks; regress the
agreed plan/announcement and automatic transition suites. Run formatting/lint,
diff checks and shutdown probes. No package/phone/internet claim follows.


### Receipt-gated next-episode entry evidence (2026-12-01)

`network_episode_entry.gd` derives an owned ledger only with the exact original
announcement descriptor's receipt for the supplied sealed plan. It retains the
full native script, new settings, seven carry values and history. Pending story
pages take precedence over shop/level projection. Original songs must match the
maintained renderer's M directives and integer-prefix parsing; standalone or
mismatched songs, autosave, mini-game, unsupported story and unapplied direct-level
map effects stay blocked with original data. Shops never choose a default level.

A supported original story descriptor binds context/background/pages to the plan.
Only its exact receipt advances the detached ledger; a completed story receipt
is retained even when a later unapplied map still blocks loading. Effect-free
levels reuse the existing next-episode request and native carry/difficulty rules.
No seed/reward draw or second difficulty adjustment occurs. Descriptor/receipt
validation here is pure data validation, not evidence of network completion or
permission to adopt a native runner. Independent plan derivation remains the
caller's responsibility.

Backend `next_episode_entry` / `next_episode_entry_request` use the current
independently agreed plan, its completed backend-owned announcement receipt and
owned story context, and recheck those sources before returning. They accept no
caller receipt parameter. Until a next-episode story owner/protocol is wired,
the backend cannot turn an arbitrary story receipt into loading permission.
Only a direct effect-free request is exposed; stories/shops stay held. These are
read-only accessors and do not automatically change the announcement checkpoint.

Five ledger cases cover all five native episode entries and owned copies;
exact announcement source/receipt and changed-plan rejection; exact story
context/background/pages; post-story map retention; original shop/music/map
preservation; all unsupported effects; malformed map types and extra receipts;
and independent native preparation at tick zero with exact rewarded equipment,
both full signed cash bit patterns and carry. Inherited Game/save sentinels pass.
The existing production-backend ENet announcement case now checks access before
agreement, before both DONE receipts, after completion and after lost eligibility,
and compares peer ledgers. Its explicit ending/startup contract fixture remains
not an earned multi-episode journey.

No frontend was implemented/built in this increment. Next wire the original
next-episode story descriptor to an owned session/transport completion receipt,
then route the original host-operated shop or direct-level path. Follow with
cross-episode load/activation/history/observer adoption and pending banners.
Live native adoption, Game/profile writes, physical phones and internet remain
unverified; detached preparation does not establish those outcomes.

Validation: 32 distinct Godot cases pass with actual process exit 0 and zero
errors/failures/orphans: five entry cases, seven plan/backend agreement cases,
six automatic-transition cases, five announcement owner/session cases and nine
native prerequisite/gameplay cases. Final reports/logs:
`build/episode-entry-final-report` / `build/episode-entry-final.log` and
`build/episode-entry-regression-report` / `build/episode-entry-regression.log`.
Formatting/lint for five changed/new GDScript files and `git diff --check` pass.
All three Windows startup/idle/active shutdown probes exit 0
(`build/episode-entry-shutdown`). Rust is unchanged; Rust/Clippy were not repeated.
No exported Linux package, APK, physical phones or internet verification is
claimed. The prior automatic progression increment is pushed as `650e5d3`;
this receipt-gated entry-ledger increment is pushed as `caf0eb2`.


### Next-episode original story ownership implementation plan (2026-12-01)

Reuse the approved original story renderer and its existing black/palette-0 entry
surface, captured locally before preparing each view. Add a distinct fixed-size
OT2I story-control domain with the existing page protocol. Derive pages from the
current independently agreed plan only after the completed announcement receipt;
freeze initial story context and entry background. Retain one bounded early
first-page READY while the other phone finishes entry preparation, without
extending its deadline or accepting conflicting duplicates. Reject other early
controls, stale current-context sources, mismatched background/pages, early DONE,
timeout and send failure. Old sessions/epochs use the established ignore rules.

Own backend story preparation, actions, current descriptor, per-peer final-fade
completion and receipt; clear it on stop/adoption and poll both flow and early
READY deadlines. Only a backend-owned both-finish receipt may advance the entry
ledger or expose its direct-level request. Freeze the initial context while
publishing the final context so subsequent revalidation cannot reinterpret the
receipt against the changed context. Preserve full map/shop/autosave effects;
unsupported routes stay held.

Add a scene owner based on the existing original story owner, with explicit
source checks and release/focus/disconnect/deferred-callback guards. From the
owned completed-announcement checkpoint, automatically enter supported pending
story pages on Android using identity/generation-bound deferred scheduling.
Host alone advances; both final fades precede the new entry-story checkpoint.
Do not replay a completed entry story. Keep existing explicit checkpoint entry
and original pre/post-shop story flows unchanged. No new artwork/layout/widgets
are introduced; this is the previously approved both-phone host-advance flow.

Test real ENet production backend/owner/session routing with staggered preparation,
held fades, multi-page input, equal owned receipts and context publication, then
ledger/request advance; inspect unchanged native/Game/save state. Test separate
domain, early packet bounding/conflicts/timeouts, source mutation, release and
replay prevention, plus default-backend prerequisite rejection and startup
forwarding. Regress announcement and automatic progression. Run formatting/lint,
diff checks and shutdown probes. Shop navigation and cross-episode native
load/activation/history/observer adoption/banners remain subsequent increments.


### Next-episode original story ownership evidence (2026-12-01)

`network_entry_story_protocol.gd` isolates the existing bounded story controls
inside 72 OT2I bytes. `network_entry_story_connection.gd` owns readiness, host
advance and both-finish receipt with the existing story-page protocol. Backend
preparation derives pages only from its independently agreed next-episode plan
and completed announcement, and freezes the original context/background. One
early first-page READY may wait for local rendering; duplicate bytes do not
extend its deadline, conflicting duplicates and other early controls fail closed.
The startup adapter forwards only bounded OT2I traffic at the RUNNING boundary.
Stop/adoption clears the flow, early slot and context; processing polls both.

Backend actions/views/receipts revalidate plan, announcement and the exact local
original descriptor. Only its completed owned receipt advances next_episode_entry
or exposes a direct-level request. At completion the final story context is
published for later screens, while the frozen initial context is retained for
receipt validation. This prevents a changed warning-red state from invalidating
or reinterpreting the same completed story. No caller-provided receipt grants
backend loading permission.

`network_entry_story_owner.gd` reuses the existing original renderer and locally
captured black/palette-0 entry frame, forwards host-only page input, and checks
source during synchronization. Release, changed source and disconnect suppress
late completion. The scene is `rewrite/godot/scenes/network_entry_story_owner.tscn`.
The Android session now automatically opens a supported pending entry story from
its owned announcement checkpoint with backend/owner/generation checks. It holds
the new entry-story checkpoint until both peers complete the original script,
including its fade directives. Completed stories cannot replay. Existing shared
story-progress handling was extracted without changing earlier story/ending
routes; their regressions pass. Shop/direct-level adoption is still held.

Five production-backend/owner/ENet cases cover staggered first-page readiness,
multi-page host/guest input, held original final fade directives, equal completed
receipts, initial/final context preservation, ledger/request advancement, no
replay, unchanged independent native diagnostics and inherited Game/save
sentinels; bounded/conflicting early readiness, changed background/source,
timeout, codec/domain rejection, early DONE, failed send and owner release.
The controlled read-only script oracle and eligible-ending/RUNNING fixtures
explicitly supply those prerequisites; this is not an earned multi-episode run.
The original story-renderer cases pass. Startup forwarding includes OT2I and
default-backend prerequisite checks reject early preparation/unsolicited entry
story packets before an announcement receipt.

No gameplay tick/RNG, campaign/history/profile write, native loading/adoption or
banner consumption was introduced. Next route the original host-operated shop
or direct level using the completed entry ledger, then implement cross-episode
load/activation/history/observer ownership and pending banners. Physical phones,
internet and exported-package verification remain outstanding.

Validation: 62 distinct Godot cases pass with actual process exit 0 and zero
errors/failures/orphans: five new entry-story cases, seven plan/backend cases,
six automatic-transition cases, five announcement owner/session cases, 15
campaign/ending-flow cases, four startup transport cases, five original story
renderer cases, five entry-ledger cases and ten native prerequisite/gameplay
cases. Final reports/logs: `build/entry-story-final-report` /
`build/entry-story-final.log` and `build/entry-story-regression-report` /
`build/entry-story-regression.log`. Formatting/lint for eleven changed/new
GDScript files and `git diff --check` pass. All three Windows startup/idle/active
shutdown probes exit 0 (`build/entry-story-shutdown`). Rust is unchanged;
Rust/Clippy were not repeated. No exported Linux package, APK, physical phone
or internet verification is claimed. The previous ledger increment is pushed as
`caf0eb2`; this live entry-story increment is pushed as `1791a7e`.


### Original next-episode Arcade Start derivation plan (2026-12-01)

Before moving the approved host-operated original shop onto the new episode,
independently derive its Start choice from the completed entry ledger. Match the
maintained `network_campaign_cursor.preview_arcade_start`: use shop section + 1
with no map, otherwise the last section in the original alternating planet/section
map. Validate shape/ranges and never substitute an arbitrary default level.
Use the new agreed episode, original initial difficulty, rewarded ship and the
original sealed debrief alive/cube values. Preserve the agreed seed/difficulty,
equipment/cash/carry/history and complete entry/script effects without another
reward draw or difficulty adjustment.

Add a detached source-bound choice ledger and independent revalidation. Keep
source plan, completed entry ledger, result, ending and reward identities attached.
Preserve native non-level stops and all post-shop screens/autosave/mini-game
rather than treating Start as load permission. Project a direct-level request
only with exact accounting for both the prior entry story and any new post-shop
story, using their distinct plan/choice sources. Retain unsupported music/map or
other pending effects; no unaccounted native setup is allowed.

Expose only a read-only backend shop preview, requiring its independently agreed
plan, backend-owned completed entry route and unchanged original result. Recheck
those sources afterward. This increment does not accept remote choices, enable
Start, change frontend/build it, mutate Game/profile/native state or adopt a
runner. Choice agreement, original host menu handoff and post-shop story transport
are next, followed by cross-episode loading/activation/history/observer ownership.

Test real native shop entries where available plus controlled original script
oracles; map/no-map selection, debrief values after reward lives reset, both cash
bit patterns and carry/history preservation, source/route/result mutation,
unsupported stops/effects and exact entry/post-shop receipt sources. Prepare an
independent native runner only from a fully accounted direct request at tick zero.
Exercise backend access before/after owned receipts and lost eligibility, and
regress entry-story/entry/plan paths plus default native prerequisite/gameplay
checks, formatting/lint/diff and Windows shutdown probes. Do not claim a complete
campaign, exported build, phone or internet verification.


### Original next-episode Arcade Start derivation evidence (2026-12-01)

`network_episode_shop.gd` derives a source-bound original Start choice from a
completed shop entry ledger, its independently owned plan and the original
sealed result. It selects section + 1 without a map or the last original map
section, rejecting malformed shapes/ranges. Native script parsing uses the new
episode, original initial difficulty, rewarded ship and original debrief alive/
cube values; a reward life reset never changes those conditions. Settings,
both full cash bit patterns, carry/history and complete entry/script effects
remain attached. No second seed/reward draw or difficulty adjustment occurs.
Independent revalidation rebuilds the same native choice and compares all fields.

The optional detached request projection requires exact receipt accounting for
the entry story (source = original next-episode plan) and any post-shop story
(source = Start choice). Non-level stops, autosave, mini-games, unplayed music
and unapplied target maps do not yield a loadable request. No shop destination
or pending effect is silently skipped. Pure sealed ledgers/receipts are data
validation only; callers must independently agree/validate the choice before
any loading or adoption.

Backend `next_episode_shop_preview` is read-only. It requires the current
independently agreed plan and backend-owned completed shop entry route, uses
the retained native oracle/result, then rechecks both sources. No remote choice,
caller receipt, menu Start action or native adoption is accepted by this API.
Live menu routing/choice agreement and post-shop story ownership remain next;
the current session still holds its completed entry checkpoint.

Five new cases compare original no-map/last-map selection and exact parser
arguments after a reward life reset; preserve settings/cash/carry/history and
owned copies; compare native shop/Start scripts for all target episodes; reject
changed sources/records/routes and malformed maps; distinguish both story
receipt sources; preserve unsupported stops/effects; and prepare an independent
native runner at tick zero with exact cash/equipment/carry only from a fully
accounted request. The native-shop test constructs controlled shop ledgers from
actual parsed shop sections; it does not claim every section-1 entry is a shop
or that those controlled ledgers passed live plan agreement. Game/save sentinels
pass. One additional real ENet production-backend case verifies no preview before
both entry receipts, equal peer choices afterward, retained source/seed, owned
returned copies and withdrawal on lost eligibility. Ending/startup/script-oracle
fixtures explicitly supply their prerequisites rather than an earned campaign.

No frontend was implemented/built and no Game/profile/native mutation, purchases,
packet/choice agreement or live loading/adoption was introduced. Next agree this
Start choice between peers and hand the approved original host-operated shop
its owned new-episode state, then account for post-shop stories and implement
cross-episode load/activation/history/observer ownership and pending banners.
Physical phones, internet and exported-package verification remain outstanding.

Validation: 39 distinct Godot cases pass with actual process exit 0 and zero
errors/failures/orphans: five new shop-derivation cases, five entry-ledger cases,
six entry-story/backend cases, six automatic-transition cases, seven plan/backend
cases and ten native prerequisite/gameplay cases. Final reports/logs:
`build/episode-shop-final-report` / `build/episode-shop-final.log` and
`build/episode-shop-regression-report` / `build/episode-shop-regression.log`.
Formatting/lint for five changed/new GDScript files and `git diff --check` pass.
All three Windows startup/idle/active shutdown probes exit 0
(`build/episode-shop-shutdown`). Rust is unchanged; Rust/Clippy were not repeated.
No exported Linux package, APK, physical phone or internet verification is
claimed. The prior live entry-story increment is pushed as `1791a7e`;
this original Start-derivation increment is pushed as `341ffbb`.


### Next-episode shop Start agreement plan (2026-12-01)

Add an isolated fixed 96-byte OT2S domain for OFFER/ACK/COMMIT with role,
session/epoch/final tick/ending decision, completed entry digest and original
Start-choice digest. Both peers derive their own complete choice before entering
agreement; no remote section/script/equipment/history/seed payload is accepted.
The host explicitly proposes Start, the guest independently prepares on OFFER,
and both compare the same source/choice. Do not reuse the ending's consumed
ordinary continuation decisions or sample any new seed/reward.

Retain owned choice/context. Require successful OFFER send before host ACK,
successful guest ACK send before COMMIT, and successful host COMMIT send before
result access. Duplicate controls neither repeat Start nor extend the deadline.
Reject source/context/role/choice conflicts, premature traffic, malformed bytes,
timeout and send failure; ignore old sessions/epochs using existing policy.

Wire explicit backend preparation/proposal/result access, dispatch, polling and
stop/adoption cleanup behind backend-owned completed entry receipts. Revalidate
the independently derived native Start preview for preparation, reception and
result access. Preparation is not host intent; only explicit host proposal sends
OFFER. Keep the current scene checkpoint, UI, post-shop story and loading held.
No Game/profile/native mutation, purchases, random draw or adoption occurs.

Test real ENet production backend agreement after owned story receipts, guest
proposal refusal, retries/idempotence, equality/owned copies, later native-choice
changes and lost eligibility. Test role/codec/stale/duplicate/source/context/
ordering/timeouts/send failure plus default-backend early rejection and startup
forwarding, preserving native diagnostics and Game/save sentinels. Regress shop
and entry-story derivation, formatting/lint/diff and shutdown probes. Menu routing,
post-shop story ownership and cross-episode activation/history/observer/banners
remain following increments; no build/phone/internet claim is made.


### Next-episode shop Start agreement evidence (2026-12-01)

`network_episode_shop_protocol.gd` uses exactly 96 OT2S bytes with a reserved
zero byte, role-specific OFFER/ACK/COMMIT and fixed session/epoch/tick/decision,
entry-source and choice digests. `network_episode_shop_agreement.gd` owns an
independently derived local choice and compares every remote control to those
identities. It carries no remote section/script/equipment/history or new seed.
Preparation sends no host intent. Explicit host proposal queues one OFFER;
duplicates neither repeat it nor extend the fixed deadline. OFFER send precedes
ACK acceptance, guest ACK send precedes COMMIT acceptance and host COMMIT flush
precedes result exposure. Role/context/source/choice mismatch, premature control,
timeout or send failure cannot expose a result. Old sessions/epochs are ignored.
Returned choice data is copied; native derivation/revalidation remains the
caller's responsibility rather than authority conveyed by a remote digest.

The backend now exposes explicit preparation, host-only proposal and agreed Start
access. It independently derives its current preview before entering/receiving
agreement and rechecks the whole native choice before exposing a committed one.
Guest preparation is automatic only on a valid current OFFER after owned entry
receipts; it is not guest Start intent. Dispatch/polling and stop/adoption cleanup
include the new agreement. The startup adapter forwards OT2S only at the existing
RUNNING receiver boundary and exact byte size. No ordinary continuation decision
is reused and no seed/reward is sampled.

Three new protocol/flow cases cover preparation versus intent, role refusal,
exact send ordering, duplicates, deadlines, stale traffic, codec bounds/reserved
byte, source/context/choice conflicts, failed COMMIT send and owned copies.
The production-backend ENet shop case now checks host-only proposal, no agreement
from preparation alone, automatic independent guest preparation, equal committed
choices, retry idempotence, stable seed/source, owned results, withdrawal on lost
eligibility, rejection after a native-choice change and clearing on stop. Its
eligible-ending/startup/script-oracle fixtures remain explicit contract evidence,
not an earned campaign. Existing Game/save and native diagnostic sentinels pass.
Startup negotiation/forwarding and default-backend early-rejection cases include
the new domain and APIs.

The live scene checkpoint is unchanged. Next bind the approved original host shop
to its owned new-episode state and explicitly propose this Start choice, then
account for post-shop stories and implement cross-episode loading/activation,
history/observer ownership and pending banners. No frontend/build, Game/profile
write, purchases, native adoption or gameplay timing/RNG change was added here.
Physical phones, internet and exported-package verification remain outstanding.

The future menu should use read-only preview while the host browses, and prepare/
propose the agreement only on Start; its network deadline is not a menu timer.

Validation: 47 distinct Godot cases pass with actual process exit 0 and zero
errors/failures/orphans: three new Start-agreement cases, five shop-derivation
cases, five entry-ledger cases, six entry-story/backend cases, four startup
transport cases, six automatic-transition cases, seven plan/backend cases and
11 native prerequisite/gameplay cases. The six backend/story cases were rerun
after adding explicit Start-agreement stop-cleanup assertions. Reports/logs:
`build/shop-agreement-final-report` / `build/shop-agreement-final.log`,
`build/shop-agreement-backend-report` / `build/shop-agreement-backend.log`, and
`build/shop-agreement-regression-report` / `build/shop-agreement-regression.log`.
Formatting/lint for eight changed/new GDScript files and `git diff --check` pass.
All three Windows startup/idle/active shutdown probes exit 0
(`build/shop-agreement-shutdown`). Rust is unchanged; Rust/Clippy were not repeated.
No exported Linux package, APK, physical phone or internet verification is
claimed. The prior Start-derivation increment is pushed as `341ffbb`;
this Start-agreement increment is pushed as `e4c28d3`.


### Live original next-episode shop handoff plan (2026-12-02)

Apply the existing approved original host-operated Arcade menu / guest-waits
flow to the completed next-episode entry. Add a backend-owned menu snapshot from
the independently agreed plan and completed entry ledger, with the new episode,
original shop section/map, rewarded raw equipment and exact signed cash bits.
Revalidate plan/route/reward before exposing it. No Game episode, loadout,
profile or active native context is adopted to render a menu.

Automatically route an Android owned announcement/entry-story checkpoint whose
ledger is a shop into this menu on the host and the existing lobby on the guest.
Keep deferred backend/owner/generation/current-scene checks; stop on changed
source and preserve unrelated external scene replacements. Retain a separate
ending sequence/menu snapshot so ordinary continuation decisions remain intact.
The original Arcade menu and its approved Options screen use the owned episode,
section, equipment and unsigned cash display; retain fonts, rows, touch hit areas,
selection, input/device restrictions, audio controls and sounds. Do not add or
build a new layout or screen. Existing prior design approval covers this reuse.

Browse using read-only context. On host Start only, enter a dedicated waiting
phase and explicitly propose the existing OT2S agreement once. The guest waits
without proposing. Move both to a held post-shop Start checkpoint only when the
independently revalidated choice commits. Repeated Start/process callbacks cannot
repeat the choice or restart startup; menu browsing starts no agreement deadline.
Keep Options/return, Quit, focus/disconnect/source-change/stop cleanup and stale
callbacks correct. This increment does not execute post-shop effects or load/
adopt a runner, publish history/observer state, consume banners or change rules.

Test production backend ENet/session routing after owned story receipts,
original host menu context/Options/Start, correct new-episode music/equipment and
both cash values with unchanged Game/native state; guest waiting/no proposal,
commit checkpoint/idempotence, source/replacement/focus/cleanup guards. Regress
existing Arcade/menu/Options and ordinary campaign paths plus shop/entry/agreement
and native prerequisite/gameplay suites, formatting/lint/diff and shutdown probes.
Physical phones/internet/exported-package verification remains separate work.


### Live original next-episode shop handoff evidence (2026-12-02)

Backend `episode_shop_menu` exposes a copied, source-bound render snapshot only
from the current independently agreed plan, completed shop entry and agreed
reward. It retains the new episode and full original shop script, rewarded raw
equipment and both signed cash bit patterns, then rechecks its sources. Rendering
does not adopt Game episode/equipment/history/profile or a native runner.

The Android session automatically routes a completed announcement/entry-story
shop ledger into the original host Arcade menu and existing guest lobby. Separate
shop sequence/menu/choice state preserves ordinary continuation decisions. Browse
and Options use only the read-only menu context; no agreement or deadline starts
until host Start. Start explicitly proposes OT2S once and waits in its own phase;
the guest never proposes. Both reach a held post-shop checkpoint only on the
independently revalidated committed choice. Stop/source/focus/disconnect cleanup
clears the context; unrelated external scene replacement is preserved.

`network_arcade_menu.gd` reuses the same original rendering, rows, selection,
disabled devices, input/touch areas, sounds and Options flow. Its music/section
and raw equipment come from the owned new-episode snapshot. Cash rendering uses
the validated snapshot and exact unsigned decimal conversion, retaining the old
ordinary continuation cash path. Session selection and Game campaign fields are
not changed to draw the new menu. A continuing session with missing owned menu
data returns safely instead of falling back to initial setup.

Three production-backend/session ENet cases verify automatic host/guest routing,
no agreement while browsing, exact context/cash, host-only single Start, equal
committed choice checkpoint, idempotent processing, source/focus cleanup,
external replacement preservation and unchanged independent native diagnostics
with inherited Game/save sentinels. Their scenes are controlled contract stubs
and earned-ending/startup/script-oracle prerequisites remain explicit fixtures.
The actual original-menu UI case separately checks new-episode music, raw reward
equipment, both 64-bit cash displays, unchanged Game episode/loadout, device-row
restrictions, Options return and exactly one explicit Start with no new Ready/
startup. Existing menu, translated labels, touch, Options/audio and ordinary
campaign/ending/transition cases pass. These layers do not constitute a complete
earned campaign journey or physical phone verification.

Menu/Options test fixtures now isolate and restore Christmas prompt state so
December title navigation cannot open an unrelated seasonal prompt mid-test.
Production Christmas behavior is unchanged. No new artwork/layout/widgets or
post-shop effects, native loading/adoption, profile/history writes, gameplay RNG/
timing changes or banner consumption were introduced.

Next consume the agreed Start choice in owned post-shop story flow, then load/
activate the chosen level with explicit cross-episode history/observer ownership
and pending banners. Direct-level entry and unsupported effects retain their
existing held loading boundary. Physical phones/internet and exported-package
verification remain outstanding.

Validation: 69 distinct Godot cases pass with actual process exit 0 and zero
errors/failures/orphans: three new shop scene/session cases, six entry-story/
backend cases, three Start-agreement cases, five shop-derivation cases, five
entry-ledger cases, 15 campaign/ending-flow cases, five original Arcade-menu
cases, three Options cases, six automatic-transition cases, seven plan/backend
cases and 11 native prerequisite/gameplay cases. The broader run caught an
ordinary cash-helper regression; preserving that original metadata path restored
all 58 non-native cases in the final rerun. Reports/logs:
`build/episode-shop-live-final-report` / `build/episode-shop-live-final.log` and
`build/episode-shop-live-regression-report` /
`build/episode-shop-live-regression.log`. Formatting/lint for seven changed/new
GDScript files and `git diff --check` pass. All three Windows startup/idle/active
shutdown probes exit 0 (`build/episode-shop-live-shutdown`). Rust is unchanged;
Rust/Clippy were not repeated. No exported Linux package, APK, physical phone
or internet verification is claimed. The prior Start-agreement increment is
pushed as `e4c28d3`; this live shop-handoff increment is pushed as `dbea05a`.


### Owned post-shop original story implementation plan (2026-12-02)

Derive a post-shop route only from the independently committed OT2S Start choice
and its still-owned completed entry ledger. Retain full scripts/settings/carry/
history and both receipt sources. Preserve unsupported stops, nested shops,
autosave/mini-game, unplayed music and unapplied target maps as held effects.
Project a direct-level request only through the existing shop request validator
with exact pre-shop and post-shop receipt accounting; sealed data is not adoption
authority.

Add an isolated fixed 72-byte OT2T story-control domain and a separately owned
backend story flow, initial context/background, source identities and one bounded
early first-page READY. Require committed Start before preparation/reception;
freeze the pre-story context while publishing its final context, so neither
pre-shop nor post-shop receipt is reinterpreted after warning/bank changes.
Keep host-only page advance, all original script fades, both peer DONEs and
successful sends before receipt/request access. Reject wrong sources/context/
domain, early DONE, conflicting or expired early traffic and failed sends;
retain existing stale-session/epoch behavior. Stop/adoption clears and processing
polls both flow and early deadline.

Reuse the approved original story renderer/entry frame and a source-checked
owner/scene. From the Android committed Start lobby checkpoint, automatically
open pending supported post-shop story with deferred backend/current-scene/
generation checks. Keep both final-script completions before returning to a
held post-shop checkpoint; do not replay it. No new layout/widgets are designed
or built, no shop is reopened, and existing pre-shop flows remain unchanged.
Direct effect-free choices stay at their owned request boundary.

Test production backend/owner/session over real ENet with distinct pre/post
sources, frozen initial/final contexts, delayed preparation and held script
fades; verify exact request accounting and unchanged native/Game/save state.
Test source changes, early traffic conflicts/timeouts, codec separation, failed
sends, release/focus/scene replacement, no replay and default-backend early
rejection/startup forwarding. Regress live shop/menu and entry/choice/ordinary
campaign flows, formatting/lint/diff and Windows shutdown probes. Live native
loading/activation, cross-episode history/observer ownership and banners remain
next; physical phones/internet/exported package evidence is not claimed.


### Owned post-shop story implementation evidence (2026-12-02)

Implemented the planned separate OT2T control lane, source-checked post-shop
ledger/backend owner and automatic Android session handoff to the approved
original story renderer. Host advances both views; both final effects and
successfully sent completion controls precede the receipt and level request.
The initial context remains frozen while the completed context is published.
Pre-shop and post-shop receipts retain separate sources. Unsupported effects
remain held; this increment does not activate a native level or adopt history.

Four focused ENet/owner/session tests pass with zero errors/failures/orphans
and actual process exit 0 (`build/after-shop-story-report`,
`build/after-shop-story.log`). They cover delayed guest preparation, host-only
advance, both held final fades, distinct receipt accounting, context changes,
independent native request preparation and unchanged existing core state,
conflicting/expired early traffic, changed backgrounds/sources, early DONE,
codec isolation, failed sends, owner release and unsupported effect retention.
A dedicated post-shop focus-loss/deferred-scene-replacement regression remains
to be added; the implementation reuses existing shared cleanup and guards.

All 17 surrounding live-shop/entry-story/Arcade-menu/Options cases pass with
zero errors/failures/orphans and exit 0 (`build/post-shop-surrounding-report`).
Formatting and lint pass for all 11 changed/new GDScript files. Three Windows
startup/idle/active shutdown probes exit 0
(`build/after-shop-story-shutdown`). Rust code is unchanged. No exported Linux
package gate, APK, physical phone or internet verification was performed.

Next: native cross-episode load/activation with explicit history and observer
ownership, target content identity recapture and pending banners. Preserve the
held request boundary until those transitions are independently agreed.

The final native prerequisite/gameplay/startup regression also passes: 16 cases,
zero errors/failures/orphans, actual exit 0
(`build/post-shop-regression-report`, `build/post-shop-regression.log`). Together
with the focused and surrounding runs, 37 distinct cases passed this increment.
`git diff --check` passes. The post-shop increment is uncommitted; the one
requested commit was consumed by pushed shop-handoff commit `dbea05a`.


### Cross-episode native loading implementation sequence (2026-12-02)

The post-shop story increment is now pushed as `2dd3542`. Before changing live
loading, replace the startup-only history reconstruction with an owned session
history initialized at actual first activation, retained across ordinary level
adoption, and cleared on stop/failure. All ending score, high-score and ending
ledger paths must consume the same copied snapshot. Local Game history and
profile state remain untouched.

First implement a detached cross-episode load manifest derived from the current
owned ending, agreed next-episode plan and completed direct-entry or explicit
shop Start request. Bind the current configuration/result/core, source plan,
entry/choice, exact request and previous/next history. Reject incomplete story
receipts, unsupported effects, changed sources and history disagreement. This
manifest grants no native adoption and does not advance history. Test first-run
initialization, snapshot isolation, ordinary-level retention, stop/failure
cleanup, both direct/shop projections and source/history rejection.

Then extend independent native preparation to capture target content identity,
prepare tick-zero state from the exact manifest request, and compare both peer
manifest/content/state digests in a distinct load agreement. Keep old sources
and snapshots owned until both peers successfully send activation controls.
Allocate the new epoch only through that agreement. Failures/timeouts/changed
content clear pending preparation without mutating the running state.

After agreement, detach old views and atomically install a fresh runner, pause,
cursor and completion context, advance history from the agreed manifest and
start a fresh episode observer at tick zero. Preserve observers across ordinary
same-episode loads. Reset episode-owned presentation/effect owners only after
adoption. Require both original entry fades and view-ready controls before any
new simulation tick. Integrate the already approved Android session handoff
without new menus/artwork. Pending achievement banners need explicit ownership
and one-time consumption after new views exist; no local achievement hook may
implicitly award network results.

Regress detached manifest/history ownership first, then real ENet load agreement,
failed sends/stale epochs/scene replacement/focus loss, fresh observer/history
across wrap and ordinary level retention, deterministic peer state after input,
and existing campaign/story/menu flows. Run formatting/lint/diff and Windows
shutdown checks. Physical phones/internet and the exported Linux package gate
remain separate evidence. Do not claim live episode crossing until all adoption
and view barriers above are connected and tested.


### Cross-episode history and detached load boundary (2026-12-02)

Implemented the first prerequisite above: the backend initializes owned history
only when the initial runner activates, returns copied snapshots, retains it
through ordinary level adoption and clears it on stop/failure. Ending score,
high-score preparation and ending effects now share that snapshot rather than
reconstructing an unrepeated run from startup. This changes no local Game
history, gameplay step, RNG consumption or native loading rules.

`network_episode_load.gd` builds a detached manifest from the current ending
result/core, agreed plan, completed entry, optional agreed Start choice and exact
receipt-accounted level request. It retains previous/next history, all request
fields and separate plan/entry/choice sources. The backend accessor independently
retrieves and rechecks those owned sources; a sealed caller dictionary never
authorizes adoption. The next history and observer-reset intent are data only.
No transport controls, epoch allocation, content recapture, native adoption,
episode observer replacement or banner consumption is enabled in this increment.


Validation so far: seven real native gameplay/ordinary-adoption cases pass
(`build/episode-history-native-report`, `build/episode-history-native.log`),
including initialization/copy isolation, unchanged history after ordinary
adoption and stop/failure cleanup. Eight detached/real ENet story-manifest
cases pass (`build/episode-load-owned-report/report_2`,
`build/episode-load-owned.log`), including both-finish receipt gating, equal
peer manifests, unchanged live history, source/history rejection and independent
native tick-zero preparation with both signed cash bit patterns. All runs exit
0 with zero errors/failures/orphans. An initial concurrent run hit the existing
five-second story wait; the full isolated rerun passed all eight cases. No
production timeout was changed. Formatting/lint for seven changed/new
GDScript files, `git diff --check` and all three Windows shutdown probes pass
(`build/episode-history-shutdown`). Rust is unchanged; Rust/Clippy were not
repeated. No exported Linux package, APK, physical phone or internet verification
is claimed. This increment remains uncommitted after the authorized `2dd3542`
commit. Next is target content/native state preparation and distinct peer load
agreement before any cross-episode adoption.


Final ending-score/high-score regression: four cases pass with actual exit 0
and zero errors/failures/orphans (`build/episode-history-score-report`,
`build/episode-history-score.log`). These cover delayed guest publication,
no-qualification/no-write behavior, host name entry/save preserving other tables,
and both original score-view completions. The final runs total 19 distinct
passing cases for this increment; formatting/lint and diff checks remain clean.


### Independent target-episode preparation plan (2026-12-02)

History/load-manifest work is pushed as `b433357`. Implement the preparation
portion of the documented cross-episode sequence before adding transport or
activation. Add strict manifest-shape/seal validation as data validation only;
the backend must still independently derive the owned manifest. Fork a fresh
preparation using the same frozen mod selection and directories, recapturing
content for the target episode. Require unchanged native/client/engine identity;
allow the target content digest to differ from the source episode and retain it
for subsequent peer agreement. Validate the exact receipt-accounted continuation
request and load it through the already approved native continuation API.

Before and after preparation, recheck source content/configuration and completed
core against the manifest. Retain a copied manifest on the new preparation and
expose a sealed diagnostic binding manifest/request, target identity and pristine
native state. Reverification must detect changed content or pending native state.
Clear releases the pending native node and all retained diagnostics. Never step,
reparent or free the active source node, update history, replace its observer,
write Game/profile state or allocate an epoch.

Add backend explicit prepare/diagnostic/discard methods with one owned pending
preparation. Repeated preparation must match the independently derived manifest.
Recheck source ownership around expensive capture/load and before diagnostic
access. Pending-preparation failure/discard frees only that pending node; stop
and failure cleanup release it too. Do not automatically prepare from a scene,
accept peer dictionaries as authority, or wire transport/adoption in this slice.

Test actual two-episode content capture and native state against independent
preparation, exact cash/carry/loadout/history retention and unchanged source
core/Game state; wrong source/manifest/schema/request, stale state/content,
copy isolation and explicit pending cleanup. Use contract fixtures only for
already-earned ending ownership, with real native content/preparation and real
ENet receipt/source tests separately. Regress ordinary preparation/continuation
and relevant native gameplay tests, formatting/lint/diff and Windows shutdown.
Then implement the distinct manifest/content/state peer load agreement before
any live cross-episode adoption. No frontend changes or new mechanics are needed.


### Independent target preparation implementation (2026-12-02)

Implemented strict manifest shape/integrity validation and
`NetworkPreparation.fork_episode`: it rechecks source configuration/core/content,
captures target-episode content with the frozen directory/mod selection,
requires unchanged native/client/engine identity and prepares the exact request
on a new native node. Target content identity is retained independently. A
copied, sealed pending diagnostic binds manifest/request, target identity and
pristine native state. Changed pending state or selected content invalidates the
diagnostic and releases that pending node.

The backend exposes explicit prepare/diagnostic/discard methods keyed by its
independently derived sequence manifest. Repeated calls reuse only the same
owned source; source changes discard pending work. Stop/failure cleanup releases
it. These methods do not run automatically from scenes or send peer controls,
allocate epochs, replace runners/observers, update history, consume banners or
write Game/profile state. Existing content verification still invalidates a
source whose selected files change; the pending path does not bypass that rule.

Preparation tests use an explicit eligible-ending contract fixture bound to a
real source native node at tick zero; they do not claim a naturally completed
campaign. Target capture/native loading and independent state comparisons are
real. Default live ENet tests separately verify that premature preparation has
no pending node and does not change the active simulation. Next implement the
distinct manifest/content/state peer load agreement, then the previously planned
atomic cross-episode adoption and original view barriers.


Validation: 36 distinct Godot cases pass, actual process exit 0 and zero
errors/failures/orphans: 24 preparation/manifest/ordinary continuation cases
(`build/episode-preparation-final-report`, `build/episode-preparation-final.log`)
and 12 default native ENet prerequisite/gameplay cases
(`build/episode-preparation-native-report`, `build/episode-preparation-native.log`).
The first content-edit fixture incorrectly edited a disabled mod; disabled bytes
are deliberately excluded from session identity. Correcting the fixture to an
explicitly selected mod made the real file-change case pass without changing
production content policy. All six new preparation cases pass in the final run.
Formatting/lint pass for all five changed/new GDScript files, `git diff --check`
is clean, and all three Windows startup/idle/active shutdown probes exit 0
(`build/episode-preparation-shutdown`). Rust is unchanged; Rust/Clippy were not
repeated. No exported Linux package gate, APK, physical phone or internet check
was run. The authorized commit is pushed as `b433357`; this target preparation
increment is documented and uncommitted. Live peer load agreement and
cross-episode activation/history/observer adoption remain held as planned.


### Target-episode peer load agreement plan (2026-12-02)

Target native preparation is pushed as `5495652`. Add a separate fixed 96-byte
OT2L domain containing only role/kind, session/epoch/final tick/decision and the
64-hex manifest and local prepared-diagnostic digests. No remote configuration,
script, native state or history object is accepted. Strictly bound every field,
role, packet length and reserved byte; preserve all existing protocol domains.

Add an isolated agreement over independently prepared local digests: host offer,
guest ready, host commit, guest acknowledgement, host release. A message may
advance only after the preceding local send succeeded. Compare both digests at
every step, ignore stale sessions/older epochs, fail conflicting or premature
current-context traffic, and keep duplicate messages idempotent without extending
the original deadline. Only successfully flushed release/acknowledgement paths
expose a copied receipt containing source context, both digests and proposed next
epoch. This is permission data only, not native adoption or epoch installation.
Poll timeout and failed sends must invalidate permission and clear pending work.

Integrate an explicit host offer API and backend receive/settle/poll paths. The
guest independently derives its current owned manifest and prepares its own
native target before answering an offer. Recheck the pending diagnostic and
manifest before every send, receive and receipt access. Completed-source/story
milestones remain mandatory; stop/failure/discard clears both agreement and
pending preparation. Source changes, target-state/content changes and send errors
fail closed using existing session cleanup. Exact duplicate offers reuse pending
preparation, never reload a target or redraw RNG. Forward only fixed OT2L packets
through the startup adapter. Do not drive scenes, replace runner/history/observer,
consume banners or modify any gameplay step/RNG.

Test strict codec and foreign domains, role/context bounds, premature messages,
missing/failed sends at each handshake phase, duplicates/conflicts/timeouts,
receipt isolation, source/target diagnostic disagreement, stale sessions/epochs,
and real ENet exchange with independently prepared native nodes. Keep explicit
fixtures for earned ending authority and separate default-backend early-rejection
checks. Regress ordinary preparation/load protocols and startup forwarding,
formatting/lint/diff and Windows shutdown. Atomic cross-episode adoption and the
original view-ready barriers remain the next step after this agreement.


### Target-episode peer load agreement implementation (2026-12-02)

Implemented fixed 96-byte OT2L controls and an isolated five-send agreement:
host offer, guest ready, host commit, guest acknowledgement, host release.
Every control compares the independently owned manifest and complete pending
native diagnostic. Role/context/length/reserved-byte checks are strict; stale
session/older epoch controls are ignored and duplicates do not extend deadlines.
Preceding local sends must succeed before a later message can advance state.
Both final paths must be successfully flushed before copied receipt access.
The receipt contains the proposed next epoch but does not install it.

The backend now explicitly offers/receives/settles/polls this agreement and
rechecks its owned manifest/pending native diagnostic before controls or receipt
access. The guest independently prepares its target when an eligible offer
arrives. Startup forwards only fixed-length OT2L packets in RUNNING. Discard,
stop and failure clear both agreement and pending preparation. Changed source,
content or pending state, mismatch, timeout and failed send cannot authorize
adoption. No session scene automatically starts this exchange yet; no runner,
epoch, history, observer, banner or Game/profile adoption was added.

Six isolated codec/agreement cases and three real ENet/native connection cases
pass with zero errors/failures/orphans and actual exit 0
(`build/episode-load-agreement-unit-report`,
`build/episode-load-connection-report`). The real-peer tests use explicit earned
ending/context fixtures, while source/target native capture, independent target
loading, transport dispatch and agreement are real. They verify equal receipts,
unchanged source nodes/core/history/observer/epoch, no target reload on duplicate
offer, revocation on changed pending state, mismatched manifests, source loss
and production poll timeout cleanup. This is not an earned full-campaign or
physical-phone test. Atomic cross-episode adoption and original view barriers
remain the next step, as documented in the cross-episode sequence above.


Final validation: 39 distinct Godot cases pass with actual exit 0 and zero
errors/failures/orphans: three real ENet/native agreement cases, plus 36 protocol,
ordinary load/preparation, startup forwarding and default native prerequisite/
gameplay cases (`build/episode-load-regression-report`,
`build/episode-load-regression.log`). This includes real startup OT2L forwarding
and a default-backend unsolicited-load rejection preserving the source for stale
traffic and freeing it on current invalid traffic. Formatting/lint pass for all
eight changed/new GDScript files, `git diff --check` passes, and all three Windows
startup/idle/active shutdown probes exit 0
(`build/episode-load-agreement-shutdown`). Rust is unchanged; Rust/Clippy were
not repeated. No exported Linux package gate, APK, physical phone or internet
verification was run. The authorized commit is pushed as `5495652`; this peer
load-agreement increment remains documented and uncommitted. Atomic runner,
history and fresh episode-observer adoption remains held until the next step.


### Atomic target-episode adoption plan (2026-12-02)

Peer load agreement is pushed as `2d5b758`. Add an explicit backend adoption API
requiring its current, independently reverified completed OT2L receipt and no
live view borrows. Build a fresh continuation runner, pause controller, campaign
cursor and native episode observer against the pending tick-zero node. Recheck
receipt/manifest/diagnostic/history after construction, then install all owned
contexts without yielding. Adopt next history once, preserve initial episode,
reset episode observation rather than carrying completed eligibility forward,
clear obsolete completion/continuation/presentation/load owners and only then
release the old preparation. Retain a copied adoption receipt for audit; it does
not authorize a second adoption. Do not write Game/profile state or banners.

Keep the original new-view barrier: no input capture or tick advance until both
new views are ready. Stage a future-epoch Ready only behind a current completed
OT2L receipt, validating exact session, role, next epoch, tick zero, sequence and
target configuration digest. Transfer this bounded readiness flag during adoption
and clear it on discard/stop/failure. Preserve existing ordinary level adoption,
including its episode observer and history. After adoption, old OT2L controls
are stale by the new pause epoch and cannot recreate pending ownership.

Test independent real ENet/native adoption after explicit earned-ending fixture
agreement: borrowed-view refusal, first/second peer ordering and early Ready,
exact history/carry/context at tick zero, fresh observer, old-node release,
no repeat adoption, blocked input until both views, matching deterministic state
after resumed inputs, stale controls, changed pending/source rejection and cleanup.
Regress ordinary native adoption/history retention and default early guards,
format/lint/diff and shutdown. This backend slice does not change any frontend
screen or automatically connect the Android session scene handoff; that integration
and pending banners follow after the adoption contract is proven.


### Explicit target-episode adoption implementation (2026-12-02)

Implemented the backend ownership swap behind its current OT2L receipt. It
refuses outstanding native view borrows, constructs a fresh runner/pause/cursor/
episode observer at tick zero, rechecks the owned receipt and history, then
installs contexts/history without yielding before clearing obsolete owners and
releasing the source node. The copied adoption receipt is audit data only;
pending agreement/preparation is cleared, so adoption cannot repeat. Source
initial episode is retained and repeated history advances from the agreed plan.
Ordinary level adoption continues to retain its current observer/history.

A faster peer's future-epoch Ready is staged only against a complete, current
load receipt and exact target configuration. Adoption transfers that flag into
the original both-view barrier; capture and advance remain blocked until both
views are ready. Premature or mismatched Ready fails closed. Old OT2L controls
are stale after the epoch change. Stop/failure clears audit and staged readiness.
No local Game/profile/banners are changed by this ownership swap. Actual Android
session scene routing and pending-banner consumption are still separate work;
this API does not automatically change a frontend screen.

The first two focused real ENet/native cases passed with actual exit 0 and zero
errors/failures/orphans (`build/episode-adoption-report`): guarded old-node release,
early Ready, exact tick-zero history/context, fresh observers, one-time adoption,
blocked pre-barrier input and matching peer state after 20 resumed ticks, plus
changed-pending rejection. Earned ending authority remains an explicit contract
fixture; this is not a naturally completed full-campaign or physical-phone test.


The final adoption/load run passes all 18 cases with actual exit 0 and zero
errors/failures/orphans (`build/episode-adoption-final-report`,
`build/episode-adoption-final.log`). This adds premature future Ready and wrong
target-configuration rejection, and regresses existing real ENet load agreement
and both load protocol models. Formatting/lint pass for all five changed/new
GDScript files, `git diff --check` is clean, and all three Windows startup/idle/
active shutdown probes exit 0 (`build/episode-adoption-shutdown`). No frontend
scene handoff was added in this increment. Next connect the approved Android
campaign scene flow to the explicit load/adoption contract and preserve pending
banner ownership until new views exist.


Final native regression also passes: 14 default prerequisite/gameplay and
ordinary-adoption cases, actual exit 0 with zero errors/failures/orphans
(`build/episode-adoption-native-report`, `build/episode-adoption-native.log`).
The ordinary-adoption fixture explicitly supplies an already wrapped history
(initial episode 5, repeated true) and verifies it survives the handoff. The
final runs total 32 distinct passing cases. Rust is unchanged; Rust/Clippy were
not repeated. No exported Linux package gate, APK, physical phone or internet
verification was run. The authorized commit is pushed as `2d5b758`; this explicit
episode-adoption increment is documented and uncommitted.


### Android target-episode scene handoff plan (2026-12-02)

Explicit adoption is pushed as `a2669e4`. Wire the existing approved original
screens to the backend contract without introducing a new screen/layout: retain
the finished original announcement/entry/post-shop story frame while loading,
or the already used network lobby following an effect-free shop Start, then open
the existing full two-player player scene with its original entry fade and both
view Ready barrier. Existing direct-entry and host-operated shop/story choices
remain unchanged. Unsupported/pending script effects stay held.

Schedule one deferred Android-only episode load transition from the owned agreed
announcement/entry or explicit shop Start/post-story checkpoint. Derive a complete
backend manifest first; do not release a story or skip unfinished local effects.
Bind deferred work to session generation, backend and exact current scene IDs.
Keep ordinary continuation paths separate and preserve external scene replacements.

Add an episode-loading stage retaining sequence, complete manifest and current
scene ownership. Host offers the existing OT2L agreement once; guest independently
prepares through backend reception. Recheck manifest/scene on each progress step.
Only a current completed receipt releases the old story/native view ownership,
calls explicit episode adoption and opens the existing player scene through the
normal bind/entry-fade preparation callback. Reset session campaign presentation
fields after success so subsequent level completion starts cleanly. No Game state,
profile or pending achievement queue is consumed by this handoff.

Stop/focus loss/disconnect/source changes/scene-change failure clear queued work,
release story/preparation ownership and return through existing lobby cleanup.
Stale generation/backend/scene callbacks cannot open a player or affect a new
session. Test both direct and shop manifest routes, unfinished story/effect gates,
real ENet/native adoption through session drivers, entry-fade flag and view barrier,
matching ticks, external replacement, focus loss and stale callbacks. Regress
existing campaign/story/shop flows and native adoption/history checks; run format/
lint/diff and shutdown. Pending banners and physical phones/internet remain next.


### Android target-episode scene handoff implementation (2026-12-02)

Added the Android-only deferred episode-loading stage. It starts only from a
locally finished, independently owned announcement/entry or explicit shop Start/
post-story checkpoint with a complete backend manifest. It captures backend,
scene and generation identity, retains the source frame, offers OT2L once on the
host and waits for the current receipt. It releases old story/view ownership,
uses explicit backend adoption and binds the existing player scene with its
original entry fade. Input/ticks remain behind both view Ready controls. On
success it clears old session campaign/transition/menu fields and increments the
generation, so the next completion starts cleanly. Unsupported/pending effects
still expose no loadable manifest. No Game/profile/pending-banner writes were added.

The old story/shop-only fixtures intentionally stop before native source ownership;
their completed-screen no-replay assertions now call the corresponding story
scheduler instead of the full automatic native progression loop. Real native
load/adoption through session drivers is covered by the new scene suite rather
than claiming those interlude fixtures own a native source.

The first corrected scene run passes both cases with actual exit 0 and zero
errors/failures/orphans (`build/episode-scene-final-report`). It exercises direct
and shop routes with real player rendering, entry fade, both-view gating and
matching state after ten rendered ticks, plus external replacement, queued focus
loss, focus loss with a native load pending and stale callback rejection. Earned
ending/completed interlude authority is explicit fixture data; this is not a
naturally played full campaign or physical-phone test. An initial cleanup test
read a backend after the production stop path correctly freed it; caching IDs
before cleanup corrected the fixture without altering lifecycle behavior.


Final validation: 54 distinct Godot cases pass, actual exit 0 with zero errors/
failures/orphans. The 50-case story/shop/campaign/transition/Arcade/Options
regression is in `build/episode-scene-regression-report` /
`build/episode-scene-regression.log`. The four-case final scene run is in
`build/episode-scene-complete-report` / `build/episode-scene-complete.log`:
three new cases (including both scene-creation failure and changed-manifest
cleanup) plus the existing real-native ordinary campaign scene handoff.
Formatting/lint for five changed/new GDScript files, `git diff --check` and all
three Windows shutdown probes pass (`build/episode-scene-shutdown`). Rust is
unchanged; Rust/Clippy were not repeated. The Android build guide now reflects
these implemented source owners rather than the old score/hint-only checkpoint.
No exported Linux package gate, APK, physical phone or internet verification was
run. The authorized commit is pushed as `a2669e4`; this Android scene-handoff
increment remains documented and uncommitted. Next resolve session-owned pending
achievement-banner consumption, then remaining unsupported routes and device/
internet validation; do not infer complete campaign coverage from these fixtures.


### Session-owned achievement notification plan and presentation approval (2026-12-02)

Android scene handoff is pushed as `e4b26b8`. The maintainer chose the existing
achievement banner on each phone after both new views are ready, rather than
deferring notifications to Statistics. Reuse its localized text/font, original
position, three-second duration and silent notification behavior. Each phone
shows only its own profile receipt's newly unlocked IDs; banner timing/text is
presentation and must not enter peer state/RNG or award eligibility.

Move the banner portion of completed episode-effect publication from the shared
Game.ach_pending queue into a backend-owned validated ID queue. Keep existing
level-name metadata publication and executor idempotence. Preserve queued IDs
across ordinary/episode adoption and clear them on session stop/failure. Never
consume or overwrite pre-existing local Game.ach_pending. Expose a bounded
single-ID claim requiring the exact registered current native view, role,
presentation readiness, completed entry fade and both-peer Ready barrier.
Keep remaining IDs in the backend until actually needed by the view.

Reuse Level's existing notification formatting/display logic through a small
clock accessor: the local implementation still reads its native achievement
clock; the network implementation uses a monotonic presentation clock and never
starts/calls the global award tracker or profile writer. Claim one ID when no
banner is active, and claim the next on expiry without extending the existing
blank transition or duration. Do not read local gameplay achievement events.

The indexed renderer's banner string is currently thread-local/shared across
native instances. Scope that setter around each network view's synchronous
refresh and clear it afterward, using the view-owned text, so two test peers and
later local views cannot inherit each other's notifications. Preserve the exact
original indexed/HUD rendering path and clear view-owned text on detach. No
native gameplay/observer fields or RNG consumption change.

Test executor publication exactly once, local Game queue preservation, bounded
ownership/role/source/fade/both-view claim gates, independent peer notifications,
normal/episode adoption retention and stop/failure clearing. Test existing banner
text/duration/transition and indexed rendering with fake presentation clock but
real native views, and unchanged core digests/no profile writes. Regress existing
local achievement notification tests, episode effects/publication and native
network views/adoption, format/lint/diff and Windows shutdown. No new screen,
award rule, sound, simulation timer or achievement eligibility is introduced.


### Session-owned achievement notification implementation (2026-12-02)

Completed episode-effect publication now retains validated, per-phone notification
IDs in the backend rather than appending them to Game.ach_pending. Existing
level-name publication and executor idempotence are preserved. The queue survives
ordinary/episode adoption and is cleared on stop/failure. Each single-ID claim
requires both Ready flags, an exact registered view/native/role, presentation
readiness, finished entry fade and a live non-ended level. Unclaimed IDs remain
backend-owned; the shared local queue is never read or consumed by network views.

Network views reuse the existing localized banner formatter, fonts, placement,
three-second duration and blank transition. The local clock accessor still reads
sim.ach_clock_ms; the network override uses monotonic presentation time. It never
calls local achievement start/tick/unlock/save APIs. Indexed banner text is scoped
around the view's synchronous refresh and cleared afterward; detach clears the
view/HUD text. Rendering does not mutate native core state or award eligibility.

The first three focused tests pass with actual exit 0 and zero errors/failures/
orphans (`build/network-notification-final-report`). They cover different peer
banners, timing/expiry transition, exact claim guards, profile-file/core invariance,
atomic malformed publication rejection, queue cleanup and local queue retention.
An initial headless texture-readback comparison did not distinguish updated
textures. Capturing the synchronous native composition inside the scoped view
refresh verifies the actual distinct banner pixels instead. Real episode profile
publication tests also pass with the session queue assertions; no profile-award
rule or sound changed. Broader local/network/adoption regressions follow below.


Final validation: 31 distinct Godot cases pass, actual exit 0 with zero errors/
failures/orphans. The 30-case network run covers notification/claim/rendering,
existing native gameplay/views, profile effects/publication, fresh-episode
adoption and ordinary adoption retaining pending IDs
(`build/network-notification-regression-report`,
`build/network-notification-regression.log`). The existing local First Blood
notification/unlock/silence/expiry test also passes
(`build/local-notification-regression-report`,
`build/local-notification-regression.log`). Formatting/lint for seven changed/new
GDScript files, `git diff --check` and all three Windows shutdown probes pass
(`build/network-notification-shutdown`). Rust is unchanged; Rust/Clippy were not
repeated. No exported Linux package gate, APK, physical phone or internet check
was run. The authorized commit is pushed as `e4b26b8`; this notification increment
is documented and uncommitted. Next audit remaining unsupported campaign/script
routes and complete device/internet validation; these fixtures do not establish
naturally played full-campaign coverage.


### Remaining campaign route audit plan (2026-12-02)

Notification work is pushed as `005c36a`. Before adapting another unsupported
route, enumerate every actual shipped episode section and run the maintained
native campaign parser over a declared two-player context matrix: six offered
initial difficulties, normal/conditional/reward ship IDs, both alive states and
empty/full cube counters. Count section markers from the bounded encrypted Pascal
string records; do not guess an upper section number or recreate the C engine.
Record input file hashes, native build ID, context matrix, result stops/directives
and independently classified pending effects. Separate ordinary shop map selection
from a map attached to a level request, and optional mini-game metadata from an
executed mini-game. Keep source script results read-only.

Write a reproducible JSON audit under build and summarize concrete held routes
and priorities in this ledger. Enumerating sections is an over-approximation,
not proof that every result is reachable in normal co-op; also trace the default
section-1 → last-map shop choice → next-level chain for each context and record
cycles/stops. Dynamic event-driven branches, mods and earned full-campaign play
remain outside this structural audit. Do not silently enable autosaves, mini-games,
new stop types or map choices, skip effects, change RNG/timing or build a new UI.

Test record bounds/section counting, nonempty native scan and consistent report
coverage/hashes; run format/lint/diff for new tooling. Use actual findings to pick
the next implementation and identify any frontend/mechanics decisions requiring
approval. This audit itself changes no production gameplay/presentation behavior.


### Audit finding: story music accounting correction plan (2026-12-02)

The first 12,096-call scan exposed a concrete representation mismatch in
network_episode_entry._music_accounted. Maintained native campaign.rs records
`]M` as atoi(argument) - 1, and original StoryScreens._run_screen plays that same
zero-based song. The validator instead compared the raw one-based argument.
Correct the validator to subtract one and fix the synthetic fixtures that encoded
the wrong convention. Test all native music-bearing level/shop results, exact
order/count, song zero/negative prefixes, and receipt-accounted entry/shop load
projection. Preserve rejection of actual missing/mismatched music.

This is accounting only: no playback call, screen, gameplay/RNG/timing or music
choice changes. The existing approved original story rendering remains in place.
Refine the audit's music checks to level/shop cross-episode projections; ending
music is handled by the existing ending owner and must not be falsely labelled a
hold merely by applying an entry-only validator. Label the report's findings as
projection-policy checks, not proof an ordinary continuation is blocked. Re-run
the audit and relevant story/entry/shop validation suites before documenting final
counts and priorities. Autosave/mini-game/new UI semantics stay held pending their
own investigation/approval where required.


### Structural route audit findings and music fix (2026-12-02)

The maintained native parser was called 12,096 times: 168 physical section
markers × 72 contexts (initial difficulties 1/2/3/4/6/8, ship IDs 11/13/2,
both all-players-alive states, cube boundary values 0/4, two-player/action true,
Timed Battle off). The per-episode section counts are 48, 24, 25, 51 and 20.
The reproducible JSON includes input SHA-256 hashes, native build ID, the full
context matrix, deduplicated script results/directives/metadata and default-chain
traces: `build/network-campaign-route-audit.json`. Run
`network_campaign_audit_test.gd` with the existing gdUnit runner to regenerate it.

The audit uses cross-episode entry/post-shop projection policy checks; ordinary
continuations and ending owners have separate policies. Its first scan applied
entry music checks too broadly to ending results; the final classifier excludes
ending music from that entry-only check. It also found a real entry-validator
index mismatch: native ScriptEffects.songs and the original renderer both use
atoi(argument) - 1, while _music_accounted compared the raw argument. That
validator now uses the same zero-based representation, with exact ordered/count
matching when song metadata is present. Playback, screen rendering, RNG and all
native gameplay remain unchanged. Corrected fixtures use ]M 25 → song 24.

After correction, all 360 fixed-context default traces (72 per episode) reach an
episode ending, with no cross-episode projection-policy findings, cycles or
out-of-range targets along those traced paths. This is structural evidence only:
it does not execute levels, earn rewards, follow dynamic level-event branches,
validate all ordinary continuation behavior, or cover mods/physical phones.

Remaining findings, outside those fixed default traces:

| Episode | Input sections | Findings requiring separate work |
|---|---|---|
| 1 | 40 | Autosave at the optional mini-game shop |
| 1 | 41 | Executed mini-game loadout/mode contract |
| 1 | 45–48 | EOF-only section markers; not normal default progression |
| 4 | 38–39, 44, 48 | Autosave-bearing optional shop routes |
| 4 | 40, 45 | Executed mini-game loadout/mode contracts |
| 4 | 48 | Unsupported `]n[` story directive, in addition to autosave |

Episodes 2, 3 and 5 have no findings under these declared projection checks.
No level-attached map or nested-shop finding appeared in the scanned matrix;
ordinary shop maps retain the existing last-destination Arcade selection.
Optional mini-game labels remain distinct from actually executing a mini-game.

Priority: investigate original backup/autosave ownership and mini-game enter/exit
restore rules together before implementing these optional routes. They need
independent session contracts rather than skipping saves/modes. Investigate `]n[`
against the frozen reference before assigning behavior; its current local screen
renderer does not implement it. New UI/uncertain mechanics still require the
repository's explicit choices/approval. Keep these routes held until verified.


Validation: the 28-case story/entry/shop/rendering/audit regression passes with
actual exit 0 and zero errors/failures/orphans
(`build/network-route-regression-report`, `build/network-route-regression.log`).
A final four-case tooling/music subset rerun also passes after the last fixture
cleanup (`build/network-route-audit-tooling-report`,
`build/network-route-audit-tooling.log`), regenerating the JSON and asserting every
native music-bearing projection matches the corrected convention. Earlier entry
projection fixtures also passed in the 19-execution focused run (including shared
inherited tests). These counts are executions, not independent full-campaign runs.
Formatting/lint for five changed/new GDScript files, `git diff --check` and all
three Windows shutdown probes pass (`build/network-route-audit-shutdown`). Rust
is unchanged; Rust/Clippy were not repeated. No exported Linux package gate, APK,
physical phone or internet check was run. The authorized notification commit is
pushed as `005c36a`; this route-audit/music-accounting increment is documented and
committed and pushed as `94e1a7c`. Optional autosave/mini-game ownership is the next implementation
investigation; unsupported `]n[` behavior remains held pending reference evidence.

### Optional mini-game ownership investigation and implementation plan (2026-12-02)

The route audit/music fix is pushed on `main` as `94e1a7c`. The following is
the implementation plan for the next subsystem; no mini-game route is enabled
by documenting it.

Maintained source establishes these constraints:

- `tyrian-sim/src/campaign.rs::mini_game_modes` forces one-player action and
  Super Tyrian, starts with `two_player = false`, resets the entry loadout/cash,
  and supplies a second loadout only for Galaga. TIME WAR is episode 4 section
  40; ALE and SQUADRON are episode 1 section 41 and episode 4 section 45.
- `level.rs` starts Galaga with two-player mode off. `player.rs`'s purple-ball
  collision activates the linked Dragonwing; `link.rs` preserves Galaga's special
  linking/unlinking restrictions, and `level.rs` can remove the companion when
  its armor/lives are exhausted. Consequently, two connected phones do not imply
  two independently active ships throughout these levels. Forcing ordinary
  Arcade modes would change the original rules.
- `campaign.rs::mini_game_exit` returns to the backup on all-player death or
  abandonment. Alive TIME WAR completion advances with the saved equipment,
  preserving the maintained Enhanced fix described in divergence 24. ALE and
  SQUADRON have no normal level-end event. The Godot local path uses
  `stats.all_players_alive` for its death branch; establish its exact relation
  to the native all-players-dead predicate before reusing it for network exits.
- `Game._apply_script` records the optional shop's autosave checkpoint before
  entry; `_set_mini_game` installs temporary modes/equipment and `_restore_backup`
  restores campaign state. The local `campaign_backup` dictionary stores P1's
  loadout, episode, section, difficulty and level name, not a complete network
  P2/carry/history snapshot. It must not serve as a network restore contract.
- ADR 0129's current-status note and divergence 22 distinguish disk saves from
  the in-memory automatic two-player LAST LEVEL backup. Slot 22 is reserved;
  this work must not silently introduce guest disk writes or overwrite slot 11.
- `Sim::new_network_continuation`, `network_level_configuration.gd`,
  `network_next_level.gd` and `network_campaign_cursor.gd` deliberately restrict
  network continuation to two-player Arcade. A mini-game requires a separate,
  explicitly reviewed mode/entry/exit contract rather than relaxing those gates.

Plan, in implementation order:

1. Build a detached checkpoint descriptor from an independently validated owned
   proposal and the agreed campaign configuration/result. Retain both complete
   equipment arrays, both unsigned cash values without narrowing, carry state,
   difficulty/initial difficulty, episode/shop restore section, source hashes,
   and the history needed to rejoin campaign progression. Derive the checkpoint
   before temporary loadouts are installed. Canonicalize/hash the descriptor;
   reject changed parents, malformed fields, conflicting repeats and wrong
   episode/section. This first increment remains read-only: no Game mutation,
   save write, epoch allocation, native loading or frontend change.
2. Derive a separate mini-game entry descriptor from maintained native script
   output, carrying its original forced modes/loadouts and exact checkpoint
   identity. Keep it held until the mechanics/input scope below is approved.
   Test ALE, SQUADRON and TIME WAR, their skip destinations and invalid/replayed
   descriptors. Do not treat an extra-game label as an executed mini-game.
3. After approval, add a dedicated native network mini-game preparation path
   that preserves the existing simulation rules, seed/RNG consumption, fixed
   tick semantics and dynamic Galaga companion transitions. Keep ordinary Arcade
   validation unchanged. Compare temporary mode/loadout, event order and state
   evolution against the existing local mini-game construction, including
   companion spawn/loss, death, abandonment and alive TIME WAR completion.
4. Agree entry and exit/checkpoint identities on both peers before activation.
   Restore both players' campaign state atomically; distinguish return-to-shop
   from alive TIME WAR advancement, preserve the maintained equipment fix, and
   prevent stale/duplicate/disconnected messages from restoring twice. Specify
   whether temporary mini-game earnings are discarded for each native exit
   path from source evidence before implementing cash restoration. Keep any
   durable save policy separate from this in-memory checkpoint.
5. Obtain a frontend choice before changing the optional shop/map choice or
   displaying a guest waiting/input state. Reuse original presentation where
   practical; do not infer that prior host-operated ordinary shop approval
   settles the new single-player/companion control transition.
6. Wire only approved descriptors into the session owner and fresh-runner
   adoption barrier. Run native targeted tests, detached descriptor tests and
   real-peer entry/exit/adoption regressions, checking both full restored states,
   identity rejection, one-shot ownership, pause/focus/disconnect and unchanged
   ordinary Arcade continuation. Run formatting/lint/diff and shutdown checks
   appropriate to the actual changes. Physical-phone/internet and exported
   package verification remain separately required; source tests cannot replace
   them.

Approval boundary: the detached checkpoint work in step 1 changes no mechanics
or frontend and can proceed. Before step 3, request express approval for the
forced original mini-game modes, temporary input ownership and complete
two-player restore adaptation, explaining the remaining reference uncertainty.
The frozen `c-final` tag remains unavailable locally and on origin; maintained
code/tests and existing golden scenarios are evidence only for what they cover.
Do not claim exact frozen-reference equivalence or silently enable a mode merely
because the ordinary network loader adaptation was previously approved.

An incidental separate finding is that `Game._apply_script` subtracts one from
already zero-based native song IDs when its local playback branch is used.
Investigate that local playback path separately; it is not changed or validated
by the network entry-validator correction in `94e1a7c`.

Step 1 API detail before implementation: `network_campaign_checkpoint.gd` owns
one immutable descriptor. Its capture call takes the local campaign cursor,
source configuration/result, session-owned episode history and the already
agreed proposal digest. It asks that cursor to derive/validate the proposal,
then requires exact source configuration/result/episode linkage and an autosave
shop result. It stores the complete result stats (including both 11-value
loadouts and seven-value carry), separate lossless cash hex strings, original
configuration, adjusted campaign difficulty, native shop script, restore section
and history. A duplicate capture is idempotent only for an identical descriptor;
conflicts poison the owner and expose no usable descriptor. Returned copies
cannot mutate ownership. Hashes establish identity, not peer agreement: callers
must supply their own cursor and agreed digest/history, never a remote cursor or
decoded descriptor. This increment does not integrate with the live connection.

### Detached checkpoint step-1 implementation and evidence (2026-12-02)

The implementation plan is committed/pushed as `ff91943`. Step 1 is implemented
in `network_campaign_checkpoint.gd` with coverage in
`network_campaign_checkpoint_test.gd`. Native episode 1 shop 40 and episode 4
inputs 38/39/44/48 produce detached checkpoints retaining the native resolved
shop/save section, both complete result loadouts, seven-value carry, exact cash
bits as hex, original configuration, adjusted difficulty and episode history.
The whole shop script remains attached, including unsupported effects; holding
its checkpoint does not grant permission to execute those effects. Source
configuration and proposal/result identities must match the local cursor and
the caller's agreed proposal digest. Repeated identical capture is idempotent;
conflicts invalidate the owner. Ordinary shops and executed mini-games are not
accepted as autosave checkpoint sources.

Fourteen test executions pass (six new checkpoint cases plus eight inherited
campaign-cursor cases), actual Godot exit 0, zero errors/failures/orphans:
`build/network-checkpoint-validation-report` and
`build/network-checkpoint-validation.log`. These include exact high-bit/full-width
cash, input/output copy isolation, changed source/agreement/history, malformed
autosave fields and forbidden mini-game effects. Malformed-type testing caught
an int/bool comparison before the type guard; guard order was corrected and the
full suite rerun successfully. Inherited per-test sentinels verify no Game state
or save-file changes; a dedicated check verifies unchanged Godot RNG draws.
GDScript formatting/lint and `git diff --check` pass. Rust, live-peer activation,
shutdown probes, exported Linux package, APK, physical phones and internet were
not exercised by this detached increment. No native loader, live connection,
input routing, frontend or restore behavior was changed.

This step is committed/pushed as `aad9373`. Next is the separate detached mini-game entry
descriptor in step 2; live forced-mode/input/restore adaptation remains subject
to the documented approval boundary.

### Step-2 entry descriptor detail before implementation (2026-12-02)

Step 1 is pushed as `aad9373`. Add a read-only cursor query for a destination
explicitly present in its owned autosave shop map. Require its exact parent
proposal digest, bounded paired map entries and a valid destination; keep the
existing last-destination ordinary Arcade preview unchanged. Resolve through
the cursor's existing parsed native campaign snapshot and earned context.

`network_mini_game_entry.gd` will take that local cursor, the checkpoint owner,
the independently agreed checkpoint digest and a selected section. Bind the
result to the complete checkpoint identity and original source proposal, retain
the full native level script and temporary mini-game dictionary, and mark it
held with no activation authority. Check the native payload's four-field shape,
initial difficulty, ten mode values, 11-value primary loadout and optional
ten-value companion loadout. Preserve native forced one-player/Galaga flags and
device representation; do not substitute network Arcade modes or assign input.
Require a real mini-game result rather than accepting a map label, skip route,
ordinary level, malformed payload or arbitrary section. Identical captures are
idempotent; changed checkpoint/destination/source fails and clears ownership.

Tests will derive ALE, SQUADRON and TIME WAR from native optional shops, compare
the entire result against native parsing, cover their skip choices, wrong map
destinations, mismatched checkpoint/cursor identities, copied data, invalid mode
payloads and repeated/conflicting captures. Inherited Game/save sentinels and
an RNG check must remain unchanged. Run related checkpoint/cursor regressions,
format/lint/diff checks and report actual results. No frontend, network packet,
live session, epoch, simulation loader, gameplay or exit/restore code is changed
in this increment; the step-3 approval boundary still applies.

### Detached mini-game entry step-2 implementation and evidence (2026-12-02)

`network_mini_game_entry.gd` now owns a held, immutable entry descriptor bound
to the checkpoint owner's exact agreed digest and its source proposal/result/
configuration identities. `network_campaign_cursor.gd::preview_shop_destination`
resolves an explicitly mapped destination through the same native parser snapshot
and earned context as the owned shop. It checks bounded paired map data and the
parent proposal identity without changing the existing ordinary Arcade choice.
The entry descriptor retains the entire native script and its exact temporary
mode/loadout dictionary. Its schema admits the original Galaga and TIME WAR
one-player contracts only; it carries no input assignment, epoch or loading
authority. Unsupported effects remain attached and held.

All 20 test executions pass (six entry cases, six inherited checkpoint cases,
eight inherited cursor cases), actual Godot exit 0 and zero errors/failures/
orphans: `build/network-mini-entry-final-report` and
`build/network-mini-entry-final.log`. Tests compare native ALE, SQUADRON and
TIME WAR payloads, reject their skip routes and arbitrary destinations, invalid
maps/modes/loadouts/cash/difficulty/autosave fields and wrong checkpoint/cursor
lineage, and check duplicate/conflicting capture and returned-copy isolation.
The query retains the exact earned script context, while RNG, Game/save
sentinels, checkpoint contents and ordinary last-map Arcade preview stay
unchanged. Formatting/lint for the three affected GDScript files and
`git diff --check` pass. Rust, live-peer activation, shutdown probes, exported
Linux package, APK, physical phones and internet were not exercised. No gameplay,
frontend, native loading, live transport or restore behavior changed.

Step 2 is committed/pushed as `e526b68`. The next implementation step is the dedicated native
mini-game preparation path, after express approval of the scoped original-mode,
input and restore adaptation. The existing ordinary two-player network loader
continues rejecting mini-games. Before changing visible temporary player roles
or optional shop selection, obtain the separate frontend direction required by
the plan. Do not use this detached descriptor as approval for either change.

### Native mini-game preparation investigation / scoped approval (2026-12-02)

Read-only investigation after `e526b68` confirms `network_load.rs` constructs
`ModeSetup { two_player: true, ... }` and dispatches carried continuations to
`Sim::new_network_continuation`. That constructor intentionally rejects Galaga,
one-player action and Super Tyrian. Reusing it by stripping those flags would
change the mini-game, while copying the whole campaign checkpoint into temporary
mini-game carry would risk leaking campaign cash/equipment/progression into the
original forced starting state. Use a dedicated preparation API and retain the
checkpoint externally instead.

The precise alive predicates are now verified in `world.rs`: all_players_alive
requires P1 and, when two-player mode is active, P2; all_players_dead requires
both to be dead when that mode is active. The Godot stats bridge exports these
separately as all_players_alive and any_player_alive. Thus the local mini-game
death branch and native mini_game_exit predicate must not be assumed equivalent
during Galaga companion play. Resolve exit behavior against targeted scenarios
before implementing restore, rather than broadening the preparation scope.

Proposed next implementation scope, pending express approval:

- Add a dedicated detached native mini-game preparation method with strict
  script/mode/loadout/seed validation. Recompute the mini-game from the local
  native campaign data and reject disagreement with the caller's entry payload.
  Keep the existing ordinary Arcade loader and its rejection rules unchanged.
- Construct through the existing local mini-game simulation initialization with
  the native forced loadouts, zero temporary entry cash, original Galaga/TIME WAR
  flags and the bridge's existing all-device representation. Do not inject the
  campaign's seven-value carry or cash into that temporary state. Keep both
  campaign players in the external checkpoint for eventual restoration.
- Reuse detached presentation/effect initialization and retain the agreed seed.
  Compare initial state and subsequent identical-input ticks against the local
  mini-game construction, including RNG/core state, equipment/modes, frame/event
  order and Galaga companion spawn/loss. Exercise invalid payloads and ordinary
  loader regressions; rebuild the native bridge and run relevant Rust/Godot
  checks before reporting readiness.
- No live session activation, new player input ownership, menu/HUD changes,
  exit decision, campaign restore, disk writes or durable autosave policy in this
  scoped increment. Those remain subsequent work and frontend choices remain
  pending. Existing per-player mouse tests cover ordinary co-op; they are not
  evidence of Galaga equivalence.

Remaining uncertainty: native initialization/effect adoption and mode-dependent
input can affect simulation state or RNG before/during flight; equivalence for
this new preparation path is not yet tested. The frozen `c-final` reference is
still unavailable, so maintained local code and covered golden scenarios are
the available comparison targets. The repository's Android gameplay rule requires
express approval before implementing this uncertain adaptation. Preparation
approval must not be treated as approval for later input/restore semantics.

This investigation changes documentation only; `git diff --check` passes. No
additional game/build tests were run for this documentation increment. The prior
20-case passing entry/checkpoint/cursor evidence remains recorded above.


### Approved native preparation API detail (2026-12-02)

The user expressly approved scoped original mini-game preparation after the
`e526b68` investigation. This approval covers detached native initialization
only, with local comparisons; it does not cover live input ownership or restore.
Before implementation: add `prepare_network_mini_game(data_dir, request, script)`
on a fresh native node. The strict request contains episode, section, initial
difficulty, current difficulty, source ship/alive/cube context, agreed seed and
processor/particle/style/hitstop/shake settings. Reparse local campaign data and
compare the entire derived native script with the supplied entry script. Validate
the resulting equipment against the attached catalog, construct normal local
`Sim::new` with the original temporary modes/loadouts and no campaign carry,
then reuse private network starfield/effect setup. Keep all shared globals and
ordinary loader rules unchanged. Invalid requests install nothing; a successful
preparation occupies the fresh node and cannot be replaced. Tests compare local
initialization and same-input state/frame progress, isolated peer diagnostics,
presentation startup and malformed requests. Native simulation tests will also
cover Galaga companion spawn/loss using existing test fixture techniques.

### Approved detached native preparation implementation / evidence (2026-12-02)

`TyrianSim.prepare_network_mini_game` is implemented in `network_load.rs`.
Its request has exactly 13 fields: episode, section, initial_difficulty,
difficulty, ship, all_players_alive, cube_max, seed, processor_type,
explosion_style, hitstop, particles and screenshake. Integer/bool fields are
strictly typed and bounded; seed is lowercase 16-digit hex. A fresh local native
campaign parse must match the entire supplied native script, including the
mini-game dictionary and its original types. The mini-game equipment is checked
against the attached catalog before constructing `Sim::new` with native forced
temporary loadouts/modes, zero entry cash and no campaign carry. The ordinary
Arcade construction and its validation are unchanged. `TyrianCampaign.load` and
`run_script` are crate-visible for this reuse; their Godot behavior is unchanged.

The prepared simulation uses the existing private network starfield and effect
setup. No shared presentation globals are initialized by preparation; explicit
`start_network_presentation` remains separate. Validation failures install no
simulation, and occupied nodes cannot be replaced. This API only validates and
prepares local data: callers still need content/entry/checkpoint ownership and
peer agreement before any future activation. It does not establish that a
requested section was an agreed shop choice or authorize running a held route.
No live session code calls it in this increment.

Validation performed on the rebuilt Windows MSVC release bridge:

- The combined native-mini-game and ordinary continuation Godot run passes 32
  cases with actual exit 0 and zero errors/failures/orphans:
  `build/network-mini-load-final-report`, `build/network-mini-load-final.log`.
  Four mini-game loader cases plus 20 inherited entry/checkpoint/cursor cases
  and eight ordinary continuation cases are executions, not independent runs.
- A final 24-case mini-game/inherited rerun passes after adding numeric payload
  type probes: `build/network-mini-load-types-report` and corresponding `.log`.
  Numerically equal floats in native script integer fields are rejected.
- ALE, SQUADRON and TIME WAR match local initialization core state and frame
  lines through 600 identical-input ticks each; a separate 600-tick SQUADRON
  modern-particles/hitstop comparison also passes. Independent prepared peers
  retain equal diagnostics despite intervening local starfield/effect history,
  and presentation initialization preserves core state. These are covered input
  scenarios, not proof for every event, seed or full mini-game run.
- Three native Galaga tests pass, including a new companion-loss regression
  covering depleted armor and depleted lives while P1 survives. These verify
  existing core spawn/bonus/loss rules, not a live peer/input transition. Two
  native campaign mini-game routing/exit tests and two bridge network-load unit
  tests pass. Existing ALE/SQUADRON golden-master tests both pass via
  `cargo test -p tyrian-golden --test minigames`; these use retained recordings,
  not a newly available frozen C checkout.
- All three Windows startup/idle/active shutdown probes pass:
  `build/mini-load-shutdown`. Cargo formatting, GDScript formatting/lint and
  `git diff --check` pass. Release build logs are
  `build/mini-game-native-final-build.log`.

Strict Clippy was attempted and did not pass on the installed Rust 1.100 toolchain.
The dependency-inclusive run stops at 17 existing tyrian-sim diagnostics; the
`--no-deps` run stops at unchanged `network_episode_profile.rs:71`
(`unnecessary_unwrap`) and `shop.rs:543` (`mem_replace_with_default`). Logs:
`build/mini-game-clippy.log`, `build/mini-game-clippy-local.log`. No unrelated
lint fixes or warning suppressions were added. Cargo also reports the existing
unused workspace `rust-version` manifest-field warning.

This increment and the preceding approval investigation are pushed as `650f4fd`. Live
input ownership, mini-game exit/restore semantics, optional shop/player-role
presentation and session activation remain subsequent work. The approval covered
detached preparation only. No APK, exported Linux package gate, physical-phone
or internet verification was performed, and there is no game-build handover.

### Mini-game restore investigation and next approval boundary (2026-12-02)

After preparation was pushed as `650f4fd`, inspection of the maintained exit
path establishes that temporary earnings are not copied into the saved P1
equipment/cash: `_restore_backup` reinstalls the saved loadout (including its
cash value), episode, section and difficulty. Alive TIME WAR displays its earned
debrief first, then restores those saved values and advances to its next section.
Death returns to the offering shop without Statistics. The native
`mini_game_exit` helper also treats abandonment as return-to-backup.

Carry is a separate unresolved adaptation: `Game.campaign_level_finished`
captures `stats.carry` before any mini-game exit branch, and `_restore_backup`
does not replace it. Thus the maintained local path retains temporary mini-game
carry, while the detached network checkpoint deliberately retains pre-entry
carry. Those are different restoration policies. That payload includes friction
timers, special-fire-held state and P2 sidekick progression; selecting either
source without review could affect subsequent movement/input or equipment
progression. Likewise, the existing local backup is not a full P2 network
snapshot, and must not be reused as one.

Proposed next scope, pending express approval: derive a held exit/restore
descriptor bound to the checkpoint, entry and locally captured terminal result;
on death or abandonment propose return-to-shop without debrief, and on alive
TIME WAR propose debrief followed by next-section continuation. Preserve the
native distinction between any-player-alive and all-players-alive, and reject
unaccounted mixed-survivor/unsupported terminal routes rather than selecting a
branch from the local P1-oriented helper. Restore both complete checkpoint
loadouts, exact cash values, difficulty, episode history and checkpoint carry;
discard temporary earnings from campaign state while retaining them in the
debrief record. In this first increment describe and validate that restoration
only: no live mutation, native adoption, disk save or frontend change.

Before implementing this descriptor, obtain express approval for the proposed
complete-checkpoint restoration policy, particularly the saved-carry choice
that differs from the maintained local helper. Then test both native exit
categories, abandonment, mixed-survivor holds, immutable state copies, exact
cash/carry/history, wrong entry/checkpoint/result lineage and repeat/conflict
handling; retain ordinary campaign rejection rules. Live restoration and input
ownership remain separate later integration work. The frozen C checkout is
still unavailable, so exact original exit/carry equivalence is unverified.

This follow-up is read-only source investigation and documentation;
`git diff --check` passes. The implementation and test evidence for preparation
is unchanged from `650f4fd`; no new game/build tests were run for this prose.

### Approved detached restore API detail before implementation (2026-12-02)

The user expressly approved the complete-checkpoint policy, including restoring
checkpoint carry instead of the local helper's retained mini-game carry. Add
`network_mini_game_result.gd` to capture a local final-boundary snapshot from
the caller-owned prepared node and entry owner. Bind entry identity, final tick,
core digest, full stats, exact cash/carry and an explicit abandonment flag into
one immutable record; require level-ended, matching presented tick and unchanged
before/after diagnostic. The caller remains responsible for matching the node
to its prepared entry; no new live preparation/peer receipt is implied.

Add `network_mini_game_restore.gd` accepting checkpoint/entry/result owners and
the independently agreed result digest. Verify their lineage, then describe
return-to-checkpoint on death/abandonment, or original next-section continuation
after alive TIME WAR Statistics. Hold mixed-survivor outcomes, alive Galaga
completion and unsupported bonus/warp outcomes rather than inventing policy.
Include exact saved equipment/cash/carry/history/difficulty, original source
configuration, terminal evidence and separate debrief stats. Do not project
temporary earnings or carry into restored campaign values. Both owners expose
deep copies and reject conflicting recapture. Test validation, terminal boundary,
native route identities, copy isolation, high-bit cash, different temporary and
saved carry, conflict/duplicate handling and Game/save/RNG sentinels. Run relevant
Godot regressions, formatting/lint and diff checks. No native, UI, live activation,
input or actual restore code changes belong to this increment.

### Approved detached restore implementation and evidence (2026-12-02)

`network_mini_game_result.gd` captures a local caller-owned node only at an ended,
fully presented tick, retaining both alive predicates, equipment, full-width cash,
carry, terminal diagnostic and explicit abandonment state. Before/after tick and
diagnostic checks reject changing reads. It binds evidence to the immutable entry
owner, not to an ordinary Arcade configuration that would misdescribe the
temporary single-player mode. Invalid or conflicting captures clear ownership;
repeating identical capture is idempotent. Callers still must ensure the native
node was prepared for that entry and independently agree its result digest.
There is no live session integration or activation receipt in this increment.

`network_mini_game_restore.gd` accepts local checkpoint/entry/result owners and
the agreed result digest, verifies checkpoint and source/result lineage, and
produces held data. Death or abandonment describes return to the saved shop
without Statistics; alive TIME WAR describes its original next section after
Statistics. Mixed-survivor, bonus/warp and alive Galaga completion evidence is
rejected as unsupported. The held restore state contains both saved equipment
arrays, exact unsigned cash hex, saved carry, difficulty/initial difficulty,
episode/history and the original source configuration (explicitly labelled as
source, not a ready-to-load target configuration). Temporary earned stats are
retained separately for debrief/evidence and never substituted into the saved
state. The approved checkpoint-carry policy is intentional and differs from the
local helper's retained mini-game carry. No restoration is applied.

Thirty Godot test executions pass, actual exit 0 and zero errors/failures/orphans:
`build/network-mini-restore-final-report`, `build/network-mini-restore-final.log`.
These comprise six new result/restore cases, twenty inherited native-entry/
checkpoint/cursor cases and four existing ordinary final-result cases. Exit
branch tests use controlled terminal-node fixtures with native-derived shop and
entry descriptors; they do not claim a naturally completed mini-game. The existing
ordinary final-result suite separately exercises natural native completion.
Tests cover all three death/abandon routes, alive TIME WAR, rejected mixed/bonus/
alive Galaga cases, exact high-bit cash, distinct saved/temporary carry, debrief
separation, wrong checkpoint/entry/result agreement, duplicate/conflicting
captures, returned/input copy isolation, boundary/schema/drift rejection and
unchanged RNG draws. Inherited per-test Game/save sentinels remain unchanged.
All three new GDScript files pass formatting/lint; `git diff --check` passes.

The restore investigation, approved plan and this implementation are pushed as `4717042`.
Rust/native code is unchanged since `650f4fd`; native builds, Rust/Clippy,
shutdown probes, live-peer activation, exported Linux package, APK, physical
phones and internet checks were not repeated for this detached GDScript work.
The earlier strict-Clippy failures remain recorded in preparation evidence.
Live mini-game input, terminal ownership/peer agreement, actual atomic restore
and original shop/Statistics presentation remain subsequent integration work.


### Mini-game identity peer agreement plan before implementation (2026-12-02)

The detached restore increment is pushed as `4717042`. The user requested step 1:
agree checkpoint, entry and terminal identities between peers without activation,
input changes or restoration. Add a distinct fixed 96-byte `OT2M` control codec,
using the existing five-message offer/ready/commit/ack/release exchange. Make the
existing episode-load agreement's codec injectable with its current codec as the
unchanged default; keep ordinary packet acceptance and receipts unchanged.

A new mini-game connection owner will sequence checkpoint (1), entry (2) and
terminal result (3), binding each locally derived digest to its parent digest.
Each stage uses session, campaign epoch, local presented boundary tick, role and
stage identity. Checkpoint/entry share the campaign boundary tick; terminal uses
its independently captured mini-game tick and remains in the same campaign
transaction epoch (no simulation adoption is implied). Later stages require
completed prior receipts. Return identity-only receipts, with no next-epoch or
load authority. Keep bounded completed-stage history for valid duplicate controls;
buffer at most one next-stage host offer while waiting for local preparation,
with a fixed timeout that duplicates cannot extend. Reject mismatch, role spoof,
future/skipped stages, malformed/reserved bytes, conflicting duplicate and
failed transport sends. Revalidate referenced local owners before exposing
receipts, and revoke state on disconnect/stop.

Expose explicit prepare/propose/receipt hooks in the gameplay connection, accept
OT2M only in RUNNING startup transport, and require the first checkpoint to match
the current owned result and committed shop proposal. No automatic optional-shop
selection or mini-game start is introduced. Terminal node ownership remains the
local caller's responsibility until future live mini-game adoption exists.
Test codec/state-machine behavior and real loopback ENet exchanges with independent
native-derived descriptors and controlled terminal evidence, including delayed
local preparation, timeouts, stale traffic, conflicting data and send/disconnect
failures. Run existing episode-load agreement and relevant gameplay routing
regressions, formatting/lint/diff; report physical-phone and internet limitations.

### Mini-game identity agreement implementation (2026-12-02)

The separate `OT2M` codec admits only fixed 96-byte digest controls with bounded
stage, roles, session/epoch/tick, zero reserved byte and exactly two SHA-256
identities. `network_mini_game_connection.gd` composes the existing five-message
agreement with this codec, retaining completed exchanges for duplicate checking.
Its three stages bind checkpoint → source proposal, entry → checkpoint and
terminal result → entry. Receipts contain identity/parent and context only;
the underlying load helper's next-epoch field is deliberately not exported.
The existing episode-load agreement's codec is injectable through an optional
constructor argument; ordinary callers still use OT2L and unchanged defaults.

Later local preparation requires the previous receipt. One next-stage host offer
may wait for the corresponding local owner with a non-extending timeout; no
acknowledgement is sent until independent local derivation matches. Conflicting
messages, role/context/stage errors, owner invalidation, timeout, stop and send
failure revoke permission. Local descriptor owners are checked before receipt
access; stale foreign-session/older-epoch controls are ignored only after codec
and sender validation.

The startup RUNNING packet allowlist and gameplay dispatcher now recognize OT2M.
Explicit `prepare_mini_game_checkpoint`, `prepare_mini_game_entry`,
`prepare_mini_game_result`, `propose_mini_game_agreement` and `mini_game_receipt`
hooks expose this exchange. The checkpoint gate verifies the existing completed
source boundary and its committed shop proposal/result, and uses the current
pause/input epoch. Entry/result preparation flushes any acknowledgement generated
by an early offer. Both peers must explicitly prepare their checkpoint before
the host proposes it; incoming packets do not manufacture checkpoint ownership.
Stop/failure and successful ordinary level/episode adoption clear the mini-game
transaction. Late old-epoch controls are ignored after ordinary adoption.

There is no automatic optional-shop choice, native preparation/activation, runner
adoption, player input change, debrief display or actual restoration. The terminal
node-to-entry association remains the local caller's responsibility; this work
does not supply a future live mini-game preparation/activation receipt. A terminal
stage retains the campaign transaction epoch with the local mini-game final tick,
not an implicitly adopted simulation epoch.

The final identity/codec regression passes 40 executions with actual Godot exit 0
and zero errors/failures/orphans: `build/network-mini-identity-final-report`,
`build/network-mini-identity-final.log`. It includes two real loopback ENet cases,
six new agreement cases, 26 inherited restore/entry/checkpoint/cursor cases and
six existing episode-load agreement cases. Tests cover all three stages, local
entry derivation delayed behind the host offer, wrong lineage/roles/bytes/stages,
premature commit, stale context, duplicate history, fixed timeouts, owner
revocation, send failure and disconnect, equal role-independent receipts and
absence of next-epoch/runner activation. ENet tests exercise real startup and
gameplay routing with explicit RUNNING/source-authority fixtures and controlled
terminal evidence; they do not claim a naturally earned mini-game run.
Initial testing exposed a type-inference error after codec injection; the decoded
message now has an explicit Dictionary type, and the full suite was rerun.

All seven affected/new GDScript files pass formatting/lint. Native Rust code is
unchanged; no native rebuild, Rust/Clippy, exported package gate, APK, physical
phone or internet check is claimed. The previously recorded Clippy limitations
remain. This identity agreement increment is pushed as `2e3da20`.

The separate ordinary gameplay-connection regression also passes all six cases,
actual exit 0 and zero errors/failures/orphans:
`build/network-mini-gameplay-regression-report`,
`build/network-mini-gameplay-regression.log`. It covers real native ENet input,
original two-player views, explicit pacing, malformed-input cleanup and the
two-view barrier. Combined with the 40-case run above this is 46 executions.
`git diff --check` passes. Shutdown probes were not repeated for this increment.


### Mini-game input ownership investigation / proposed scope (2026-12-03)

Next-step investigation after `2e3da20`: `level.rs` processes one player until
native two-player mode becomes active. TIME WAR remains one-player. Galaga's
purple ball activates a linked Dragonwing, and native armor/lives depletion
removes it. `link.rs::linked_player_movement` attaches the companion to P1's
position and uses P2 controls for its rotating linked gun/fire; Galaga disables
ordinary voluntary unlinking. `player.rs::read_player_controls` already accepts
per-player mouse frames through the existing device gates. No new independent
ship, free movement or linking rule should be introduced for the guest.

The existing network runner ORs both phones' `new_key` flags into the global
native new-key state. That state is not scoped to an active P2 ship. An inactive
guest must not acquire an unreviewed ability to advance a mini-game ending via
that path. Existing ordinary co-op input approvals/tests do not prove this
single-player/conditional-companion adaptation equivalent.

Recommended direction: retain host/P1 ownership of the primary ship throughout;
use guest/P2 input only through the native companion processing when Galaga
activates it. TIME WAR and Galaga without a companion leave guest gameplay input
inactive. Native rules continue to position the linked ship and determine its
appearance/loss. Keep global ending/new-key ownership with the host, and keep
pause/leave on the existing separate session-control path. Alternative: host
operates the entire original mini-game and guest spectates throughout, including
Galaga's companion; this reduces input coordination but gives the guest no
mini-game gameplay role. Do not merge both phones onto P1 or force two ships.

Implementation plan after the user's direction and express scoped approval:

1. Add a detached, entry-bound mini-game input profile rather than weakening the
   existing Arcade profile. Validate full frame grammar, Android movement bounds,
   original device flags and original dedicated-special eligibility. Record which
   phone owns P1/P2/global ending input in the immutable policy identity.
2. Add an explicit mini-game runner path accepting that profile and the already
   prepared original-mode native node. Preserve deterministic tick scheduling,
   per-frame ownership and native companion gating. Avoid local-wall-time or
   presentation-derived active-player decisions. Do not alter original movement,
   linked-gun calculations, special restrictions, weapon ownership or RNG rules.
3. Test P1's isolated input against existing paths for all three mini-games;
   cover companion absent/spawned/lost, P2 linked aim/fire, ignored inactive guest
   movement/fire and host-only global ending input. Check equivalent native
   state/frame/event order, core RNG, peer consistency and transition boundaries,
   including held input at spawn/loss. Any required native instrumentation must
   remain test-only and never create gameplay state in production.
4. Bind the policy to future mini-game preparation/entry agreement before live
   activation. Keep that later live handoff/restore work separate from this
   detached input increment. Run relevant Rust/Godot regression, native rebuild
   if required, formatting/lint/diff and appropriate lifecycle checks.

Remaining uncertainty: two simultaneous pointing devices, linked gun direction,
held input at companion transitions and global ending input have not been verified
for mini-games. The frozen `c-final` checkout remains unavailable. Under AGENTS.md's
Android gameplay rule, obtain express approval before implementing the chosen
input adaptation. Frontend changes (guest waiting/controls/HUD presentation) still
require their own concrete directions and choice before implementation; this
scope changes no visible screen. No input code was changed during investigation.
This documentation update passes `git diff --check`; game tests were not repeated.


### Approved detached mini-game input API detail (2026-12-03)

The user approved host/P1 primary controls, guest/P2 conditional Galaga gun
controls, and host-only global ending/new-key ownership. Before code changes:
add a hashed entry-bound profile containing input delay, Galaga eligibility,
original dedicated-special eligibility and explicit primary/companion/ending
owners. A mini-game runner subclass will reuse the existing fixed-tick buffer
and native step adapter via narrow validation/neutral/projection/new-key hooks;
the ordinary runner retains its existing defaults. Validate the entry/profile
and fresh native mode/loadout before detached activation. TIME WAR guest frames
project to neutral. Galaga P2 controls are delivered to the existing native gate,
which alone decides when the companion is processed; do not precompute its active
state from the prior displayed frame. Ignore guest new-key globally.

Keep original device flags, clamps, linked movement/fire and special rules.
Test-only Rust fixtures will inject the original purple-ball collision and
companion depletion to compare shared/per-player paths, RNG/frame/mode/event
state and held-input transitions without adding any production injection API.
Godot tests will compare the detached runner to native reference steps, exercise
profile/entry mismatch, waiting/input delay, pause input reset, global new-key
ownership and policy immutability, and rerun ordinary runner tests. Rebuild the
bridge if native source identity changes; test native/golden scenarios, format/
lint/diff and appropriate shutdown cleanup. No live session adoption, visible
controls/HUD, gameplay rule or restore changes belong to this approval.

### Approved detached mini-game input implementation / evidence (2026-12-03)

`network_mini_game_inputs.gd` builds a hashed, immutable-copy entry-bound input
profile with explicit P1/host primary ownership, P2/guest Galaga companion
ownership and host-only global ending ownership. Input delay and Android frame
limits retain the existing grammar. Galaga disallows dedicated-special input;
TIME WAR admits the existing P1-only dedicated-special profile when requested.
These eligibility checks do not replace the native equipment/special rules.

`network_mini_game_runner.gd` subclasses the fixed-tick adapter through narrow
configuration/frame/neutral/projection/new-key hooks added to
`network_touch_runner.gd`. Ordinary runner defaults retain the previous behavior.
The mini-game entry point checks the local entry/profile and fresh native mode/
loadout; generic Arcade/continuation entry points reject mini-game use. TIME WAR
guest frames project to neutral. Galaga's current P2 frame reaches the existing
native companion gate; no displayed/prior-tick state decides its activation.
Only P1 new-key reaches the global native key state, so guest touches do not
advance endings. Pause/resume reuses the existing epoch buffer reset without a
native reload, and invalidated entry ownership stops the detached runner.

The profile is copied at activation and returned descriptors remain isolated.
Fresh mode/loadout checks are deliberately not a full node/content/seed receipt;
the caller must own the native preparation for that entry. The policy digest
must be included in future live preparation/entry agreement before activation.
No live session owner calls this runner, no input packet codec is widened and
no phone HUD/touch artwork or waiting screen changes in this increment.

Test-only Rust code in `mini_game_input_tests.rs` is included through cfg(test)
only. It injects the original purple-ball collision and companion depletion
inside the test module; no production injection API or mechanics changed.
Four comparisons pass with original data present:

- P1 pointing input matches the original shared path in ALE, SQUADRON and TIME
  WAR for 240 ticks per scenario.
- P2 Galaga linked aim/fire matches its original isolated device path through
  companion loss. The reference isolates P2's mouse with devices (1,2) in both
  simulations; production retains its original all-device flags.
- Inactive guest controls have no effect, and held mouse movement does not
  accumulate before a companion appears.
- Both simultaneous pointing devices match the existing analog-movement and
  keyboard-fire calculations using original all-device flags, through loss.
  This last comparison intentionally uses different fire representations: only
  the frame's recorded input-mask metadata is normalized. Player/scroll/shot/
  enemy/MT/gameplay-RNG hashes, snapshots, mode records and effect events still
  match; the other comparisons require exact frame records. An initial assertion
  caught that expected mask metadata difference before the comparison was made
  explicit. Effects collection is enabled in these tests.

Final Godot regression: 37 executions pass, actual exit 0 and zero errors/
failures/orphans (`build/network-mini-input-final-report`,
`build/network-mini-input-final.log`). Seven new input cases, 24 inherited
entry/checkpoint/cursor/native-preparation cases and six existing ordinary runner
cases cover all native mini-game initial profiles, validation/entry mismatch,
isolated policy copies, native-reference stepping, both runner roles with input
delay, wait/retransmission, resume epochs, inactive guest frames, and a controlled
native-call probe that verifies host-only global new-key forwarding. The probe
does not claim a naturally completed ending screen. A test discovery failure
from a nonconstant session-string expression was corrected before the passing
full run.

Native checks: four new input comparisons, five existing network-mouse tests
and both retained ALE/SQUADRON golden-master tests pass. Logs are
`build/mini-input-rust-verified.log`, `build/mini-input-ordinary-mice.log` and
`build/mini-input-golden.log`. The Windows MSVC release bridge was rebuilt and
installed for the final Godot run (`build/mini-input-native-verified-build.log`).
All three Windows shutdown probes pass (`build/mini-input-shutdown`). Cargo
formatting, formatting/lint for all four affected/new GDScript files and
`git diff --check` pass. Strict Clippy was not repeated; the earlier documented
toolchain/baseline failures remain. Cargo still emits the existing unused
workspace rust-version field warning.

The input investigation, approved plan and implementation are pushed as `289aeb0`.
No frozen C checkout, full mini-game peer journey, live profile/activation or
restore integration, exported Linux package gate, APK, physical phone or internet
verification is claimed. Future live handoff must agree the profile identity
alongside native preparation; new visible controls/waiting/HUD presentation still
require a frontend choice before implementation.


### Owned mini-game preparation binding plan before implementation (2026-12-03)

After `289aeb0`, the next backend increment binds the approved input policy to
an actual detached native preparation, before future live handoff. Add
`network_mini_game_preparation.gd`: derive a held intent only from local checkpoint
and entry owners plus the entry-bound policy and explicit seed. Require complete
checkpoint/entry/source lineage, policy delay/special settings consistent with
the saved session, and derive all 13 native-request fields from saved configuration
and earned source context. Retain the exact native script; never trust a remote
request, override restored carry/cash, or create an Arcade configuration for the
single-player mini-game.

The owner accepts the existing session Preparation, requires its configuration
and content/build identity to match, and creates an independent captured content
context using the same data/mod selection. It attaches that context to a fresh
native node and calls the approved prepare_network_mini_game API. Bind intent,
source diagnostic, actual identity and tick-zero preview diagnostic into one
hashed held descriptor. Verify source content/native state and local owner
identities before/after preparation and before explicit readiness checks. Keep
initial source native state alive and unchanged. A changed preview, source,
checkpoint/entry/policy, invalid request or conflicting recapture invalidates only
the new owner and frees its preview; repeat identical preparation is idempotent.

This is preparation ownership, not a new peer handshake, live activation or
terminal-node adoption. Existing OT2M entry identity agreement remains unchanged;
a following step must compare this complete preparation descriptor (including
policy/seed/native state) before creating any activation receipt. No frontend
or gameplay policy changes are introduced. Test native requests for all three
routes, exact source-context projection, invalid lineage/seed/policy/settings,
source/target isolation, duplicate/conflicting capture and changed target/source
state. Run native-backed Godot tests, ordinary preparation regression, format/
lint/diff and appropriate cleanup checks. No commit is authorized by continuing.

### Owned mini-game preparation implementation / evidence (2026-12-03)

`network_mini_game_preparation.gd` derives a held intent from local checkpoint
and entry owners, the approved entry-bound input policy and an explicit 16-digit
seed. It requires matching source/checkpoint/entry lineage and the original
session's input-delay/special setting. The complete 13-field native request is
derived from saved episode/difficulty, earned ship/alive/cube context and session
presentation settings. Both campaign cash values and the seven-value carry stay
outside the temporary native request. The exact native entry script is retained.

The owner requires an existing source Preparation with matching configuration,
creates an independent captured content/mod context and checks equal build/client/
engine/content identity, then attaches that context to its own fresh native node.
The approved native mini-game preparation method reparses/validates the script.
The resulting held descriptor binds the intent (including policy/seed), actual
content/build identity, source native diagnostic and tick-zero preview diagnostic.
Explicit verify checks local owners, source configuration/content/state and target
state again. Descriptor access returns a deep copy and is not a Ready claim.
Repeated identical preparation is idempotent; conflicting preparation, changed
source/target or revoked entry invalidates the new owner and releases its target.
Clear/destruction release its owned node, leaving an independently retained
source node intact. Existing stale-content handling may invalidate the source's
own capture if its files have changed; this is not bypassed.

The caller must still verify completed-source/committed-shop authority using the
existing gameplay gate. This owner does not prove an earned result from a native
pointer and does not create peer agreement, an input epoch, runner adoption or
activation permission. Existing OT2M entry-only agreement is unchanged. The next
backend step is to compare this full preparation descriptor and its native
diagnostic between peers before any future live handoff.

Final validation passes 42 Godot test executions with actual exit 0 and zero
errors/failures/orphans: `build/network-mini-owned-preparation-final-report`,
`build/network-mini-owned-preparation-final.log`. These include four new
preparation cases, 31 inherited input/native-load/entry/checkpoint/cursor cases
and seven existing ordinary preparation cases. Native request projection covers
ALE, SQUADRON and TIME WAR. Independently captured native preparations produce
equal descriptors; tests verify exact policy/seed identity, checkpoint cash kept
external, wrong lineage/settings/seed rejection, copy isolation, unchanged source,
target mutation, changed source, owner revocation, duplicate/conflicting capture
and automatic destruction cleanup. Earned checkpoint authority is an explicit
fixture; tests do not claim a naturally completed mini-game campaign route.
Inherited Game/save sentinels remain unchanged.

The initial run exposed a RefCounted pre-delete dispatch error when cleanup called
a script helper after dispatch was unavailable. Cleanup now frees the owned Node
directly in PREDELETE, matching existing Preparation's pattern, and the final
full run includes a destruction regression. Both new GDScript files pass format/
lint and `git diff --check`. Native Rust is unchanged; native builds, Rust/Clippy,
shutdown probes, exported Linux package, APK, physical-phone and internet checks
were not repeated. Earlier Clippy limitations remain documented.

This owned preparation increment is pushed as `528d43d`. No new peer control, live
activation, input ownership decision, restoration or frontend change was added.


### Complete mini-game preparation peer agreement plan (2026-12-03)

After `528d43d`, implement a distinct fixed 96-byte `OT2B` preparation comparison
using the existing offer/ready/commit/ack/release flow. Require completed local
OT2M entry agreement before beginning, and match the prepared checkpoint/entry
against that receipt and the current session/epoch/boundary tick. Compare the
entire preparation descriptor hash and native preview diagnostic; its descriptor
already binds policy, seed, source state and actual content/build identity.

Add a preparation-agreement owner that keeps references to the local preparation
and identity flow, rechecks cheap owner/native state before messages and receipt
access, and performs the expensive content/native verification at begin and first
completed receipt creation. Factor Preparation.verify into a cheap current check
and the existing full content check, preserving its original full-check behavior.
Cache the resulting role-independent held receipt; it must contain no next_epoch
or activation/restore authority. A later adoption must independently reverify full
content/state. Mismatch, invalid parent/context/role/packet, send failure,
timeout, disconnect, revoked entry or changed source/target invalidates receipts.

Expose explicit prepare/propose/receipt hooks in gameplay, bind the prepared
owner to that connection's source Preparation, and admit OT2B only in RUNNING
startup routing. Both callers must independently prepare local targets before the
host offers; this increment does not automatically construct a target in response
to remote traffic. Clear pending comparison on stop/failure or ordinary adoption.
Test codec/state-machine rejection and ownership revocation using controlled
preparation fixtures, plus real loopback ENet with two native preparations and
actual startup/gameplay dispatch. Rerun ordinary load-agreement and gameplay
regressions, format/lint/diff; report fixture and physical/internet limits. No
frontend, live simulation handoff, input epoch or campaign restore changes.

### Complete preparation peer comparison implementation (2026-12-03)

`network_mini_game_load_protocol.gd` uses distinct OT2B fixed 96-byte controls,
separate from ordinary OT2L load and OT2M checkpoint/entry/result identities.
`network_mini_game_load_agreement.gd` reuses the five-message exchange only after
the local OT2M entry receipt exists and matches session/epoch/tick, checkpoint
and entry. The full preparation descriptor digest and native diagnostic must
match on both peers, binding the approved input policy, explicit seed, source
state and actual content/build identity. Wrong roles/context/packet bytes,
premature controls, failed sends, disconnect and timeout fail closed.

Owned preparation now exposes a cheap `current` owner/native-state check, while
`verify` retains the full fresh content verification before and after that check.
Agreement polling revalidates owners, source/target state and the original entry
receipt. Expensive content verification runs at begin and first complete receipt
creation. Subsequent held-receipt access uses the cheap checks and deep copies;
it is not a new filesystem/content Ready check. Future adoption must explicitly
perform full verification again. Receipts omit next_epoch and bind the entry
receipt, full preparation, native diagnostic, policy and seed with held=true.

The gameplay connection exposes explicit prepare/propose/receipt hooks, requires
the prepared owner's source to be the connection's own Preparation and checks
the existing source completion gate. Startup accepts OT2B only in RUNNING;
gameplay validates sender/session/epoch and ignores validated stale controls.
Both callers must have independently prepared before the host offers. Incoming
traffic does not create a native target or grant a new entry. Stop/failure and
ordinary adoption clear this comparison with the prior mini-game transaction.
There is no live mini-game activation, native/input epoch, runner adoption,
visible scene or checkpoint restoration in this increment. A future mini-game
handoff must consume/clear this tick-zero comparison before the runner advances,
while retaining the checkpoint/terminal transaction as appropriate.

The agreement regression passes 45 executions with actual Godot exit 0 and zero
errors/failures/orphans: `build/network-mini-bound-final-report`,
`build/network-mini-bound-final.log`. Five new preparation-agreement cases,
34 inherited identity/restore/entry/checkpoint/cursor cases and six existing
episode-load agreement cases cover fixed-codec separation/roles/bytes/types,
parent/context and digest disagreement, all-send gating, duplicate controls,
cache/copy isolation, stale traffic, deadlines, send/disconnect failure and owner
revocation. Unit preparation objects are explicit controlled fixtures; the real
loopback ENet case uses independently captured content and actual native previews
through startup/gameplay dispatch. It agrees matching preparations without
activation, rejects independently valid different-seed native preparations and
revokes a receipt after target mutation. Source-completion authority and earned
checkpoint/entry are controlled fixtures, not a naturally earned campaign route.

All six affected/new GDScript files pass formatting/lint. Native Rust code is
unchanged; no native rebuild, Rust/Clippy, exported Linux package, APK, physical
phone or internet check is claimed. Existing Clippy limitations remain recorded.
This full-preparation comparison increment is pushed as `da821b2`.

The separate preparation/gameplay regression passes 41 executions (35 owned
mini-game preparation/inherited input/entry cases and six ordinary gameplay
connection cases), actual exit 0 and zero errors/failures/orphans:
`build/network-mini-bound-regression-report`,
`build/network-mini-bound-regression.log`. It checks the cheap/full verification
split, source/target isolation and cleanup, as well as original rendered views,
ENet input, explicit pacing, malformed-input cleanup and the two-view barrier.
Together the final runs contain 86 executions, including repeated inherited
cases; this is not 86 independent peer journeys. `git diff --check` passes.
Shutdown probes were not repeated for this GDScript-only increment.


### Live mini-game handoff investigation and decision boundary (2026-12-03)

After `da821b2`, read-only inspection confirms network_level.bind still derives
its visible level from Arcade configuration/rules and the normal continuation
request. It cannot correctly describe a temporary original-mode mini-game merely
by swapping its native node. Normal adoption also clears the mini-game transaction
and previous preparation, which would discard the checkpoint/source ownership
needed for restoration. Do not reuse that adoption path without a separate
mini-game owner. The native-backed level renderer already derives solo/two-player/
Galaga HUD presentation from mode_hud; its original paths should be reused.

Proposed implementation plan, pending frontend direction and scoped live-handoff
approval: introduce an explicit mini-game handoff that revalidates the full held
preparation and receipt at tick zero, allocates an agreed fresh input epoch and
retains the original campaign preparation/checkpoint/history. Detach all source
view borrows before installing the approved mini-game runner/policy; consume the
tick-zero preparation comparison before any simulation step so it cannot remain
an active preflight check against a moving node. Keep the checkpoint/entry/result
transaction available for terminal agreement. Bind the player view directly to
original mini-game metadata and reuse existing entry fade, private effects and
both-view Ready barrier before the first tick. Preserve original clock/pacing,
conditional native companion processing and host-only global ending input.

Work on the mini-game flight screen only. Recommended presentation: both phones
show the original mode-specific mini-game HUD; retain the original Android guest
control positions, dim/disable them while no companion exists, and enable only
its approved linked-gun controls when native Galaga activates it. TIME WAR leaves
guest gameplay controls dim. Alternative: show the same original HUD on both but
hide guest controls while inactive, which clears the screen at the cost of controls
appearing/disappearing. Neither direction adds new artwork/widgets or allows the
guest to fly a second independent ship. Preserve existing session pause/leave
controls; optional shop/map selection remains a separate frontend screen.

Before coding, obtain a choice for that presentation under AGENTS.md Frontend
fidelity. Also request express scoped approval for live runner/clock/view ownership:
the detached pieces pass covered comparisons, but their live epoch/fade/readiness
handoff has not been verified and could cause an extra/missing tick or stale input.
Preparation, input and detached restore approvals did not authorize this live
integration. Keep actual campaign restoration and new profile awards out of this
handoff increment. Investigate native episode-observer acceptance/disposition
before attaching temporary frames to any campaign ledger; do not silently replace
or advance the retained campaign observer. Hold unsupported terminal/progression
paths rather than running the ordinary Arcade cursor/debrief against a mini-game.

After approval, test detach/borrow safety, source and checkpoint retention,
preflight revalidation/consumption, both-peer epoch agreement, tick-zero fades/
readiness, first-step identity, companion transitions, pause/focus/disconnect and
terminal holds. Compare pacing/input/native state with the detached paths and
rerun normal gameplay/adoption regressions plus relevant lifecycle and UI checks.
No live handoff/frontend code was changed during this investigation. Documentation
passes git diff --check; no new game/build tests were run for this prose.


### Approved live handoff API detail before implementation (2026-12-03)

The user approved the recommended original mini-game HUD on both phones, dimmed
inactive guest gameplay controls, and scoped live handoff. Native EpisodeObserver
supported() requires two_player_mode at begin; original mini-games start with it
off. Retain the campaign observer and source ledger unchanged and do not attach
temporary mini-game ticks or award new profiles in this increment.

Add a separate fixed-size OT2F five-message activation-permission exchange bound
to the full preparation receipt and exactly source_epoch + 1. Reverify content/
source/target before proposing and adopting; receipts alone do not step. Adoption
requires all old view borrows detached and consumes the tick-zero preparation
comparison before advancing. Keep the original Preparation, native node, result,
checkpoint/history, observer and prior control context for future restoration.
The owned mini-game preparation gains an explicit consume flag: its preflight
checks stop advertising readiness after adoption, while ownership/freeing of its
node stays with that preparation. Install the approved mini-game runner and fresh
pause controller, clear only temporary completion/view readiness, and use an
immutable handoff identity for tick-zero view Ready on the new epoch. Stage a
validated early remote Ready if the peer adopts first. Mini-game checkpoint/entry/
terminal identity controls keep their original transaction epoch; gameplay and
pause use the new input epoch. Ordinary adoption paths stay separate.

Bind the existing player view to mini-game script metadata and temporary display
loadout through explicit backend accessors. Reuse native mode-specific original
HUD, palette/art/font, entry fade, private effects, clock and two-view barrier.
Gate/dim guest weapon controls from native companion state without new widgets;
ignore inactive guest gestures and clear held gestures on companion transitions.
Keep existing pause/leave behavior and focus-loss cleanup. At native completion,
capture/agree mini-game terminal evidence and hold the original final frame; do
not invoke Arcade Statistics/cursor or apply restoration. Add an explicit Android
scene-controller handoff entry point for the flight screen; optional shop/map
selection UI remains outside this one-screen increment.

Tests: real ENet handoff/epoch agreement, borrowed-source rejection, source/
checkpoint/observer retention, zero ticks until both fades/Ready, early remote
Ready, exact native input progression, dimmed inactive controls, original HUD
rendering, pause/resume, stale traffic, terminal hold and focus/disconnect cleanup.
Use native-derived earned-route fixtures where required and label them. Re-run
ordinary gameplay/adoption/view tests, formatting/lint/diff and shutdown checks;
no phone/internet or package handover is implied.

### Live mini-game flight handoff implementation (2026-12-03)

Implemented the approved flight-screen increment in source. OT2F agrees the full
held preparation and a fresh epoch; adoption rejects outstanding view borrows,
revalidates and consumes the tick-zero owner, then installs the mini-game runner
and pause context. Early remote Ready is staged against the agreed identity.
Both original entry fades and both Ready signals precede flight. The campaign
native owner, source result, checkpoint/history and episode observer are retained;
temporary mini-game ticks do not advance that observer or award profiles.

The existing player scene renders the original TIME WAR/Galaga HUD, uses the
approved input profile and dims/disables inactive guest weapon controls. Native
Galaga companion state enables guest controls and transitions clear held gestures.
Only the host supplies global ending input. Mini-game result agreement keeps the
original campaign transaction epoch while flight/pause use the new epoch. Final
frames are held without ordinary Arcade Statistics or continuation. The explicit
Android session entry point detaches the old player and opens the existing player
scene; optional shop/map selection is not wired to it in this increment. Actual
campaign restoration remains pending.

The handoff suite passed 44 cases (five new live-handoff cases and 39 inherited
preparation/cursor cases), with zero errors, failures, skips or orphans and Godot
exit 0. Real ENet peers cover borrow rejection, early Ready, both fades, 24 matching
native ticks, retained source/observer state, pause/resume with a further fresh
epoch, terminal transaction/hold and actual player-scene focus cleanup. Controlled
view fixtures cover host-only ending touch and companion-control transitions;
initial Galaga native state and original HUD are tested separately. These are
explicit native-derived route fixtures, not naturally earned optional-shop runs
or a test of a naturally spawned live companion. HUD-only captures for TIME WAR
and Galaga were visually inspected; they are not full phone flight captures.

GDScript formatting and lint passed for all eight affected/new scripts and tests.
Windows startup, idle and active shutdown probes each exited 0 without timeout.
Ordinary gameplay, touch-view and runner-adoption suites also passed all 20
executed cases (including inherited loading, continuation and completion checks),
with zero errors, failures, skips or orphans and Godot exit 0. A final comment-only
runner update removes its obsolete detached-only description; runtime code is
unchanged from these checks. Formatting/lint and git diff --check passed afterward.
No Rust/native code changed in this increment. No APK, physical-phone, internet
or exported-package verification is claimed, and no build is being handed over.

### Live terminal to held restore proposal plan (2026-12-03)

The live handoff is committed and pushed as `976d76b`. Next, connect the already
approved detached restore policy to the live backend's retained owners, without
applying restoration or changing a screen. Add explicit prepare/accessor APIs for
a held proposal, available only after live mini-game adoption and the stage-three
terminal receipt. Use the backend-owned checkpoint, entry and terminal, require
the receipt identity to match that terminal, and revalidate retained campaign
content/native source identity before capture. Keep a copy of the binding receipt
and reject changed recapture; clear the held owner with all other mini-game state.
No remote data may construct a checkpoint or select a restoration branch.

Test refusal before adoption/result agreement, matching peer proposals after real
ENet agreement, deep-copy isolation, retained campaign/native/history/observer
state, duplicate preparation, stopped-session cleanup and source drift. Extend
the existing controlled terminal handoff case and retain its explicit fixture
limitation. Rerun the handoff suite, formatter/lint and diff checks. This increment
only wires previously approved held data: no gameplay ticks, carry application,
save/profile writes, scene transitions, restore epoch or new packet authority.
Actual atomic restoration and original shop/Statistics presentation remain a
separate decision requiring the relevant mechanics and frontend approvals.

### Live held restore binding evidence (2026-12-03)

Implemented `prepare_mini_game_restore()` and `mini_game_restore_descriptor()`
on the gameplay backend. Explicit preparation requires live adoption and the
stage-three terminal receipt, matches the owned terminal digest, rechecks retained
content/native source identity and captures the previously approved policy from
the backend's checkpoint/entry/result owners. Repeated preparation checks the
same receipt and owner; callers receive deep copies. Stop/failure clears ownership.
The descriptor remains held data, with no restore/scene/save authority or new
network exchange; peers have agreed the terminal, not a new restore permission.

The 44-case handoff suite passed again, Godot exit 0 and zero errors, failures,
skips or orphans (`build/mini-restore-live-report`). Its controlled terminal case
now also checks unavailable pre-adoption/pre-result proposals, identical peer
descriptors after ENet terminal agreement, repeat/copy isolation, unchanged
campaign native/history/observer state, source drift rejection and stopped cleanup.
This is controlled terminal evidence, not a naturally finished mini-game restore.
Formatting/lint and git diff --check passed. No Rust/native or frontend changes
were made; package, phone, internet and shutdown checks were not repeated for this
held-data increment. These follow-up changes are uncommitted.

Next: agree the complete held restore proposal between peers, then separately
authorize and implement atomic campaign ownership restoration and its original
shop/Statistics presentation. Retained source state is not automatically a
ready-to-load target: route/script, carry and any new input epoch must be derived
and validated without reusing ordinary Arcade continuation on mini-game stats.

### Complete held restore peer agreement plan (2026-12-03)

The live held binding is pushed as `6e0c868`. Before implementation, define a
separate fixed 96-byte OT2Q five-message comparison using the existing agreement
engine. Bind the full locally derived restore descriptor, terminal receipt and
original flight-handoff identity into the manifest; bind the terminal digest as
its parent. Use the current mini-game input epoch and agreed terminal tick. Both
peers must explicitly prepare their local candidate; packets cannot create local
restore evidence. Revalidate source/content/restore lineage on prepare and receive,
reject changed candidates, poll timeouts and clear the exchange on session exit.

Expose a comparison receipt without the generic engine's next-epoch field: this
exchange authorizes no epoch allocation, native adoption, carry application,
scene transition or save/profile writes. Test codec/domain/role bounds, phase and
send accounting, mismatched full proposals and real ENet matching comparisons
from the existing controlled live-terminal fixture. Preserve the final frame and
ordinary continuation hold. Rerun the handoff suite and new protocol tests,
formatting/lint and diff checks. Atomic restoration and frontend remain separate.

### Complete held restore comparison evidence (2026-12-03)

Implemented explicit prepare/propose/receipt hooks and OT2Q routing. Each local
candidate binds the complete held restore descriptor, terminal receipt, flight
handoff and current input epoch. Incoming controls require prior local preparation
and revalidate content/source/restore lineage before comparison. Changed candidates,
state/context mismatches, failed sends and timeouts cannot yield a usable receipt.
Stop/failure clears the flow. The returned receipt is marked held and omits the
generic agreement engine's next-epoch field; actual restoration remains absent.

Review caught an initial identifier collision with episode rewards (OT2R); the
first exploratory run was stopped, the restore domain changed to unused OT2Q,
and tests now explicitly reject valid reward packets and restore packets across
their codecs. The final combined run passed all 47 cases (44 handoff/inherited
cases plus three new protocol cases), exit 0 with zero errors, failures, skips or
orphans (`build/mini-restore-agreement-final-report`). The strengthened codec
checks were then rerun separately: all three cases passed, exit 0. Real ENet
controlled terminal fixtures reach matching held receipts without advancing
simulation or ordinary continuation; source drift and focus cleanup still pass.
The tests do not claim naturally earned terminal play or applied restoration.

All five affected/new GDScript files pass formatting/lint; git diff --check passes.
No Rust/native, frontend, save/profile or campaign-state application changed.
Package, phone, internet and shutdown checks were not repeated for this comparison
increment. Follow-up changes are uncommitted. Actual atomic restore remains next,
with its live mechanics uncertainty and original shop/Statistics direction to be
investigated and approved before implementation.

### Atomic restoration investigation and proposed implementation (2026-12-03)

The complete held comparison is pushed as `b1f7136`. Read-only investigation
confirms that Game.campaign_level_finished captures temporary carry before the
mini-game branch. Death calls _restore_backup then advance_campaign without
Statistics; alive TIME WAR calls _restore_backup after Statistics and uses the
mini-game next section. _restore_backup restores the local episode/loadout/
difficulty/section and modes, but does not restore checkpoint carry or a full P2
snapshot. Game.advance_campaign passes alive/cube/ship and two-player/action flags
to the script reader: these inputs must be explicit in the network return route.
Do not infer them from a revived checkpoint or from a temporary mini-game loadout.

The current network_debrief.bind requires an ordinary configuration-bound result
and always renders two players. Mini-game terminal evidence intentionally has no
ordinary Arcade config digest. Passing it to that view or fabricating an ordinary
completion would lose ownership provenance and select the wrong presentation.
The retained campaign runner is ended, belongs to its old input epoch and cannot
be resumed as a restored live level. Ordinary NextLevel requests also require
ordinary source lineage and reject mini-game scripts; their validators must not
be loosened to accept arbitrary terminal dictionaries. c-final remains absent
locally and on origin (tag lookup repeated); frozen original exit equivalence is
still unverified.

Proposed complete implementation sequence, pending the approvals below:

1. Derive an owned restore-route request from the agreed OT2Q comparison and local
   checkpoint/entry/terminal owners. Re-read the target section with explicit
   saved ship, restored two-player campaign mode, original alive/death condition
   and audited cube input. Bind the script and effects to the restore receipt;
   preserve terminal stats solely for the mini-game debrief. Restore exact saved
   equipment/cash/carry/difficulty/history, without applying another success
   difficulty adjustment or importing temporary earnings. Hold unsupported
   script/ending/warp branches until their ownership is accounted for.
2. Prepare return context separately while retaining the old campaign source,
   observer and mini-game final frame. Death returns to the checkpoint's shop;
   alive TIME WAR waits for its Statistics before the agreed next section.
   Use an explicit restore request/validator rather than disguise a mini-game
   result as an ordinary completion. Reuse native two-player loading only when
   the route reaches a supported level, with a separately agreed seed and native
   diagnostic. Verify content and all source/target identities before activation.
3. Commit campaign ownership only after the restore route/target is agreed and
   old views are detached. Never restart the retained ended runner. Allocate a
   fresh input epoch before any new flight, discard stale input and wait for both
   original entry fades/Ready. Keep campaign observer/history provenance, exclude
   temporary ticks/awards, and replace or release owners only after validation.
   Stop/disconnect/focus paths must clear both retained and temporary state.
4. Work on the mini-game Statistics screen first: recommended original
   mode-appropriate Statistics on both phones, host-only advance and both final
   fades. A dedicated binding adapter retains mini-game result/restore lineage
   and the original mini-game player-count presentation. Death skips Statistics.
   Reuse the already approved host-operated original Arcade menu with guest
   waiting when the return route reaches a shop. Optional map-selection UI and
   saves/profiles remain outside this restoration scope. Review this screen
   before adding any other frontend adaptation.
5. Test native-derived routes for all supported entries, death and alive TIME WAR,
   exact high-bit cash/equipment/carry/history, script-condition inputs, wrong
   lineage/changed source/content and mismatched targets. Test borrowed-view
   rejection, no partial adoption, duplicate messages/commit, pause epochs,
   first-tick identity, no ticks before both fades/Ready, observer isolation and
   focus/disconnect cleanup. Use controlled terminal fixtures honestly; retain
   natural ordinary completion tests separately. Run original mini-game/native,
   campaign/adoption/scene/touch regressions, UI capture inspection, formatting/
   lint/diff and Windows shutdown probes. Run exported-package gates only for
   applicable master pushes or build handover; phone/internet verification remains
   separate. Record evidence and unresolved branches before calling restoration
   complete.

Express approval is needed for applying the previously approved held checkpoint
policy to live ownership/loader/epoch transitions: saved carry intentionally
differs from the maintained local helper, and subsequent script routing, timing
and restored input state are not yet verified together. Frontend choice is also
needed for the new mini-game Statistics adapter. Alternatives to the recommended
both-phone/host-advance screen are both-phone confirmation (an extra coordination
step), or host-only Statistics while guest waits (less guest information).
AGENTS.md Android gameplay preservation and Frontend fidelity require these
decisions before implementation. No restoration or new screen code was changed
in this investigation. git diff --check passes; game tests were not rerun for prose.

### Approved restoration route and Statistics API detail (2026-12-03)

The user approved scoped live campaign restoration and the recommended original
Statistics on both phones with host advance. Preserve that authorization for the
later live loader/ownership work; do not ask again for the same scope. Implement
the owned route and this one screen first so it can be reviewed before subsequent
frontend work, as required by AGENTS.md.

Add a route owner binding the independently agreed OT2Q receipt back to the exact
full restore candidate (descriptor, terminal receipt, flight handoff, input epoch).
Verify receipt shape/hash/lineage and reconstruct the approved restore policy
from local checkpoint/entry/result owners before reading the target script.
Script inputs: saved episode/initial difficulty and P1 ship; restored campaign
two-player/action flag true, timed selection zero; death keeps false alive and
the prior checkpoint cube count, abandonment uses alive true and checkpoint
cubes, and alive TIME WAR uses terminal alive/cubes. This mirrors the maintained
local branches' debrief input handling while retaining the approved saved carry.
Preserve the complete script including story/autosave effects; permit only
accounted shop/ordinary-level stops initially. Keep restored campaign state and
temporary debrief evidence separate. Target loading/atomic apply remain later
steps of the approved plan, not side effects of deriving or displaying a route.

Add explicit backend route preparation after comparison, with source/content
revalidation and normal cleanup. Add a mini-game Statistics adapter over the
original network debrief view: block ordinary bind, accept only the owned alive
TIME WAR route, retain its receipt/terminal provenance, render one-player money
and no cubes (original one-player-action mode), and inherit host-only input,
phase commits, original effects/audio/fades and frozen-frame isolation. No global
Game changes. Test all three return routes, alive TIME WAR, receipt/hash/lineage
rejection, exact checkpoint state and original script inputs; test both roles,
guest input rejection, copy isolation, commit ordering and fade cancellation.
Extend live terminal ENet coverage for backend route binding. Run appropriate
route/handoff/debrief regressions and inspect the original Statistics capture.

Native route verification during implementation found that alive TIME WAR's
next section 41 is an episode_end stop, not a shop or level. Preserve that full
ending script in the owned request as well; deriving the request does not apply
ending effects or skip Statistics. The existing episode-ending presentation was
previously approved, but its restore-specific ownership must still be wired.
The first restrictive route tests failed and were stopped before any adoption;
they are not passing evidence. Include the native episode_end result in route
and Statistics tests rather than replacing it with a synthetic ordinary level.

### Approved return-route and Statistics adapter evidence (2026-12-03)

Implemented network_mini_game_return.gd with local policy reconstruction and
sealed comparison/terminal receipt verification. It matches the complete OT2Q
candidate (including flight handoff and current epoch), reads the native target
with explicit script inputs, and owns full script/effects, exact restored state
and separate temporary debrief evidence. Death and abandonment preserve checkpoint
cubes; alive TIME WAR preserves terminal cubes and reaches the native episode_end
stop. Unsupported title/eof/re-entry stops remain held by rejection; conflicting
script recapture poisons the owner. Backend prepare_mini_game_return revalidates
retained source/content before and after derivation and exposes the owner only
while its comparison is valid. Stop/failure clears it. No target native loading
or campaign ownership commit occurs yet.

Implemented network_mini_game_debrief.gd over the original network debrief view,
with explicit owned-return binding and rejection of ordinary result binding.
The approved alive TIME WAR screen shows original single-player-action summary
and Statistics on both peers, without cubes, and inherits host-only input,
coordinator phase commits, original audio/fades and frozen-background isolation.
Its returned route identity and copied snapshot retain provenance without writing
Game globals. The new screen is tested detached; live phase/scene coordination
is still pending, as is atomic restore/episode-ending ownership integration.
Do not report complete playable restoration from this increment.

Final source validation passed the 44-case live handoff suite (including real
ENet matching backend return owners), 32-case return/Statistics suite (six new
cases and 26 inherited cases), and seven ordinary debrief cases. These counts
include inherited overlapping coverage, not 83 distinct campaign journeys. The
combined run before the final test-only strengthening passed 82 executions,
exit 0 with no errors/failures/skips/orphans; the strengthened return suite was
rerun separately and all 32 passed, exit 0. Reports: build/mini-return-isolated-report
and build/mini-return-view-final-report. Route cases cover all three native
mini-game death/abandonment returns, alive TIME WAR ending, exact checkpoint
values, copy/RNG isolation, wrong/rehashed receipts and changed/unsupported scripts.
View cases verify both roles, one-player money, host requests, commit ordering,
final fade and replacement-palette safety. Terminal outcomes remain controlled
fixtures; naturally completed mini-game restoration is not claimed.

Original TIME WAR summary and host/guest Statistics PNGs were visually inspected
(build/network-mini-summary-1.png and build/network-mini-statistics-1.png/-2.png).
All five affected/new GDScript files pass formatter/lint and git diff --check.
Windows startup/idle/active shutdown probes each exited 0 without timeout
(build/mini-return-shutdown). No Rust code changed or native library was rebuilt.
One test launch had an invalid isolated-profile path expression and briefly used
the ordinary Godot user directory; it was stopped, its cursor-sentinel.txt removed,
and the existing slot_11.json retained its November 18 timestamp and 646-byte
size. Subsequent passing runs explicitly used the absolute build/mini-return-profile
APPDATA directory. No package/APK, physical phone, internet or build handover is
claimed. This increment is uncommitted; the existing restoration/frontend approval
remains applicable to subsequent live integration.

### Live mini-game Statistics barriers plan before implementation (2026-12-03)

Return-route/Statistics source is pushed as `7a7b1ca`. Next wire the approved
screen into the existing network player, with separate OT2D fixed-size result/
ready/advance controls. Reuse the existing Completion phase engine through a
codec adapter, not the ordinary campaign completion instance. Compare the full
owned return-route digest (including native script) in the current input epoch
and terminal tick; keep host elapsed time for original Statistics presentation.
OT2D must be disjoint from ordinary input/completion and all other domains.
Require locally owned terminal/restore comparison evidence before deriving a
screen flow; early peer result after that evidence may initialize the same local
candidate, but cannot supply a route. Poll timeouts and clear on exit.

The player prepares/proposes the already implemented local restore comparison
after terminal agreement, derives its return owner and starts the new route/screen
comparison. Guard changed-signal reentrancy. Alive TIME WAR freezes the original
final frame, binds the approved original screen and uses both-view readiness,
host-only phase advance and both final fades. Death has no Statistics and uses
the same agreed phase barriers without displaying a screen. Both routes remain
frozen; no campaign input or ordinary completion/cursor may run.

After phase three, notify a separate session continuation hook. Record an owned,
comparison-bound return checkpoint before any later shop/episode-ending/native
adoption. Detach the old flight borrow only when that handoff succeeds. This
increment connects one screen and its held session handoff; application of saved
campaign values and restore-specific episode-ending/shop owners remain following
steps under the existing approval. Do not resume the retained ended runner or
misrepresent a held checkpoint as a restored playable campaign.

Test wire domains/roles/kinds, full-route mismatch, send/timeout failure, real
ENet phase ordering, guest rejection, delayed peer screens/fades, route state
preservation, idempotence/reentrancy and cleanup. Use real network player scenes
with controlled terminal boundaries, clearly distinguished from naturally earned
mini-game completion. Rerun ordinary player/completion and debrief regressions,
format/lint/diff and shutdown checks; preserve the exported-package/phone limits.

### Live mini-game Statistics and session checkpoint evidence (2026-12-03)

Implemented OT2D via network_mini_game_screen_protocol.gd: only fixed-size
LEVEL_RESULT/READY/ADVANCE records are accepted, isolated from ordinary OT2N.
The existing Completion engine now has a separate mini-game instance comparing
the complete return-route digest, terminal tick and current input epoch. Host
elapsed time is retained for both Statistics views. No normal Arcade result,
cursor, observer or completion state is substituted.

network_player now drives local restore comparison after terminal agreement,
prepares/compares the native-derived return route, freezes the original final
frame and opens the approved mode-specific Statistics adapter. Both screens must
reach each phase; only host input requests advance, and phase three waits for both
final fades. Death uses the same route agreement/barriers without Statistics.
A changed-signal reentrancy guard protects screen construction. The no-screen
death path schedules another drive only when its committed phase changes, so a
synchronously committed final phase cannot strand the host without another packet.

network_session.continue_mini_game_player validates the route again after phase
three and records a copy-isolated held checkpoint before disabling/detaching the
old flight borrow. It is idempotent for the same route. The retained scene still
permits exit/focus-loss cleanup, and the session monitors ownership/disconnect.
Stop clears the checkpoint and both retained/temporary native owners. No restored
equipment/cash/carry is applied, no new flight epoch is allocated, and no shop or
episode-ending owner is entered yet. That atomic application remains the next
approved integration step; this checkpoint is not playable campaign restoration.

Initial integration runs failed at the screen wait. The controlled session fixture
was corrected to mark its already-completed startup comparison, and expensive
content validation was removed from repeated UI barrier updates. The cached
screen candidate still checks local route identity/comparison/current epoch;
full source/content validation runs at initial route preparation and at session
handoff. Shared Completion production timeouts remain unchanged. Test waits allow
for native preparation separately. These failed runs are not passing evidence.

The final live run passed 47 executions with Godot exit 0 and zero errors,
failures, skips or orphans (build/mini-live-screens-cached-report): two new real
ENet/player/session flows, 44 inherited handoff/preparation/cursor cases and a
codec isolation case. The wire-only cases were then separated into their own
suite and strengthened. The follow-up four-suite run passed all 21 executions,
exit 0 with zero errors/failures/skips/orphans
(build/mini-live-screens-regression-report): three mini-game wire/phase negatives,
five ordinary completion, six ordinary player-completion and seven original
debrief cases. Counts include inherited/overlapping executions, not distinct
earned campaign journeys.

Live flow tests use packed network_player scenes with the real backend and
session owner; a fast original debrief subclass changes only presentation waits
and holds the guest's final fade. Controlled native-derived terminal evidence is
injected at tick 47 while target flight is held at tick zero. Tests do not claim
a naturally finished mini-game. Both peers display original Statistics, reject
guest advance, wait for the deliberately held guest fade, reach identical held
checkpoints, retain zero flight ticks and clear on focus loss after view detach.
Galaga death skips Statistics and agrees a shop-return request before detaching.
Negative checks cover ordinary-domain crossover, gameplay-kind rejection,
different complete route digests, timeout and premature phase/handoff requests.
Original player focus/final-state/bonus and fade-palette regressions also pass.

All eight affected/new GDScript files pass formatter/lint; git diff --check passes.
Startup/idle/active Windows shutdown probes each exit 0 without timeout
(build/mini-live-screens-shutdown). No Rust/native code changed. No package/APK,
physical phones, internet or build handover was verified. Follow-up changes are
uncommitted; the earlier restoration/frontend approval remains in force.

### Atomic saved-campaign state application plan (2026-12-03)

The live screen/session checkpoint is pushed as `1689244`. Under the existing
live-restoration approval, add a distinct saved-campaign state builder and an
explicit backend/session apply operation. Build exact settings, both full
loadouts, unsigned cash, carry and history from the checkpoint behind the owned
return route. Bind route/comparison/checkpoint/terminal and current input epoch;
preserve the complete next script and separate mini-game debrief evidence. Label
the settings' old level-file field as source context, not a loaded target. Do not
forge an ordinary result or adjust difficulty again.

Apply requires both route/screen agreements, committed phase three, current local
terminal node with matching final tick/digest/runner tick, full source/content
revalidation, and no outstanding flight view borrows. Prepare everything before
mutation; on success stop the temporary and retained ended runners, release the
temporary native preparation, install saved campaign state/history and retain
the original source/observer/provenance. No Game globals, disk/profile writes,
new gameplay ticks or input-epoch allocation occur. Keep retired mini-game control
owners available for duplicate final protocol traffic until a subsequent route
owner or stop replaces them. Their presence is not a live mini-game simulation:
simulation_for_view must return null after apply and flight/pause remain blocked.

Expose deep-copy applied state and a session apply hook bound to its held return
checkpoint. Identical apply is idempotent and source/content is still revalidated;
wrong routes, unfinished screens, borrowed views or changed terminal evidence
cannot partially install state. Cleanup clears both applied state and retained
owners. Return-shop/episode-ending owners and any subsequent native load still
require explicit integration; this increment applies session campaign values but
does not claim a playable returned route. Reuse the existing screen direction.

Test exact high-bit cash/loadouts/carry/difficulty/history, source-versus-temporary
separation, incomplete/borrowed/changed-final rejection, duplicate apply, native
release, stopped input, original observer/source preservation, copy isolation,
late final controls and disconnect/focus/stop cleanup. Use native-derived final
state when practical and label controlled runner/route fixtures. Rerun the live
screen suite and ordinary completion tests, formatter/lint/diff and shutdown.

### Atomic saved-campaign application implementation and evidence (2026-12-03)

Implemented network_mini_game_campaign.gd as a pure candidate builder from local
return/checkpoint owners. It verifies exact checkpoint-policy equality and keeps
both full loadouts, unsigned cash hex, saved carry/history/difficulty and complete
pending script. Temporary earned stats remain separate debrief data. Settings
retain the old source level-file/seed context, explicitly labelled source_level_file;
they are not a prepared native target. The builder's applied-form candidate is
installed only by the guarded backend operation, not by constructing the data.

Backend apply_mini_game_campaign requires committed screen phase three, full
source/content revalidation, a current final native tick/core matching the owned
terminal and runner counter, and no outstanding view borrows. All validation
precedes stopping both ended runners, releasing temporary native preparation,
installing saved session state/history and disabling view readiness. Original
source preparation, observer and provenance are retained. No old runner is resumed.
Identical apply revalidates and is idempotent; bad terminal evidence closes the
session without installing saved state, while borrowed-view refusal is reversible.

simulation_for_view returns null after apply; flight capture/advance, pause and
new view readiness cannot restart it. Retained mini-game protocol owners still
exist for final duplicates, so is_mini_game here denotes that retired transaction
owner, not a live native simulation. mini_game_campaign_applied/state distinguish
the applied values. Old/current-epoch ordinary controls are validated and retired;
future epoch traffic is rejected and remote leave still closes. Session apply
requires its exact return checkpoint, records applied campaign data separately,
keeps deep-copy access and preserves duplicate handoff behavior. The checkpoint
remains held for pending route consumption even though its saved values are now
applied. No Game globals, save/profile writes, new flight epoch, shop/ending scene
entry or new native level activation occurs in this increment.

The main run passed 81 executions, Godot exit 0 and zero errors/failures/skips/
orphans (build/mini-campaign-apply-report): 34 campaign/return cases and 47 live/
inherited cases. New coverage verifies exact high-bit cash/equipment/carry/history,
different-checkpoint/changed-policy rejection, unfinished screen and borrowed-view
holds, synthetic terminal refusal, atomic application/native release, repeat/copy
isolation, stopped flight, original source/observer preservation and cleanup.
These counts overlap inherited tests and are not distinct campaign journeys.

The new ENet application case uses a real Galaga native Game Over: both temporary
nodes are stepped with neutral controls and ending-key acknowledgement until
level_ended, then actual terminal stats/core are captured. Source route authority
is still a fixture, and runner/presentation counters are explicitly aligned to
the native final boundary by the test; this is not naturally earned network play.
After the main pass its late-control checks were strengthened and rerun alone
using documented gdUnit exclusions for already-passed inherited suites: one case
passed, exit 0 (build/mini-campaign-late-controls-report). Receive hooks confirm
delivery of a duplicate final OT2D control and retired OT2N input after apply;
neither changes restored values or the original source digest.

The separate 21-case protocol/ordinary completion/player/debrief regression run
passed, exit 0 and zero errors/failures/skips/orphans
(build/mini-campaign-regression-report). Startup/idle/active Windows shutdown
probes all exited 0 without timeout (build/mini-campaign-shutdown). All six
affected/new GDScript files pass formatting/lint; git diff --check passes. No
Rust/native code changed or rebuild was performed. No exported package/APK,
physical phones, internet or build handover is claimed. Changes are uncommitted.

Next under the existing approval: consume applied state in explicit restored shop
and episode-ending owners, preserving their complete script/effect lineage and
using saved campaign values for ending scores/rewards rather than temporary
mini-game earnings. A later flight still needs its own target preparation,
agreed seed/diagnostic, fresh epoch and both-view entry barrier.

### Restored shop ownership and Start plan before implementation (2026-12-03)

Atomic saved-value application is pushed as `950e6f8`. Continue under the existing
restoration/host-shop approval, one screen at a time. A read-only native probe
confirmed all three death-return shops (episode 1 section 40; episode 4 sections
39 and 44) have no story pages or script songs, but do request autosave at their
own save_level. Alive TIME WAR instead reaches episode 4 ending section 43 with
pages and songs [36, 7]; retain that route without opening its owner this increment.
The temporary probe was removed; its isolated report/log remain in build/.

Add an explicit restored-shop descriptor from applied campaign state. Verify
source state hash, exact settings/loadouts/cash/carry/history and native shop
grammar; reject nonempty pages/songs rather than silently skip them. Account for
the shop autosave as a bound in-memory checkpoint receipt referencing the already
applied saved state; no disk/profile writes or new checkpoint policy. Keep full
script/cube/map metadata. The accepted restore policy already selects both saved
players/carry; do not substitute temporary stats or fabricate ordinary completion.

Reuse the existing original host-operated network Arcade menu (guest lobby wait)
with an explicit restored-state binding, original selection/audio/navigation,
saved equipment and exact unsigned cash. Preserve its current supported rows and
existing Options path. Add session entry only from a live applied return checkpoint,
and preserve scene-replacement/focus/disconnect cleanup. Ordinary startup and
continuation paths must remain unchanged. A session-driver seam may be used to
test the real menu against an isolated session instead of the global singleton.

For Start, independently derive the original default/last-map destination using
saved ship/initial difficulty and the return route's alive/cube/mode inputs.
Retain the offering shop and complete destination script/effects in a separate
restored Start descriptor. Compare it with fixed-size OT2K controls (unused domain),
using the existing five-message engine and current epoch/final tick. Guest locally
prepares while waiting; only host Start offers. Revalidate applied/source ownership
before prepare/receive, reject changes, poll timeouts and clear on exit. Expose a
held matched choice after agreement without generic next-epoch authority.
No direct game level, ordinary continuation proposal, new seed/native preparation
or flight activation is implied by Start agreement. Keep the guest on the lobby
wait screen at that next owned checkpoint; subsequent loader/ending integration
will consume it under the existing approval.

### Restored shop implementation and evidence (2026-12-03)

Implemented network_mini_game_shop.gd for a dedicated restored-menu/Start contract,
without ordinary result/proposal coercion. It validates the applied saved-state
hash, settings, full equipment/cash/carry/history and the supported native shop
grammar. Nonempty story/music effects are rejected rather than skipped. The shop's
autosave is represented by an in-memory ownership receipt bound to the original
checkpoint and applied state; no disk save/profile write occurs. Default Start
uses the original last map destination and explicit saved/return script inputs,
retaining the complete shop and destination scripts in its held descriptor.

OT2K independently compares both Start candidates. Source/state is revalidated
before prepare/receive, and only host offers. One exact early offer may wait for
local guest entry after the final barrier; it has a deadline and cannot cause
state application. Conflicts, wrong roles/domains and mismatched descriptors do
not grant a receipt. Returned Start checkpoints omit next-epoch authority; no
native load, new seed or flight is started. Cleanup clears the menu, choice,
agreement and early offer with the retired transaction.

The session now queues a backend/scene-ID-bound local apply/route dispatch after
the two-fade checkpoint. Supported death shops open the existing host-operated
original network Arcade menu; guest waits in the existing lobby. The menu has an
explicit restored binding using saved equipment and exact unsigned cash and keeps
the existing rows, navigation, touch release, artwork/fonts/audio and Options
path. A session-driver/scene-change seam permits real-menu tests without replacing
the global game scene. Ordinary startup/continuation bindings remain separate.
Matched Start moves both to an owned wait checkpoint. TIME WAR/other ending stops
remain applied and owned for the next ending-owner integration.

Restored progression is isolated from the ordinary continuation queue, with old
generation work invalidated at entry. Backend failure while the shop is current
queues cleanup rather than freeing the transport during its poll callback.
Session error, scene replacement, focus and stop handling retain the existing
cleanup policy. The integration test uses the production deferred route entry
and backend changed-signal connection; a deliberately delayed guest scheduler
confirms that a host Start does not force guest state application.

The first exploratory runs were stopped or failed during integration: the menu
driver seam needed an explicit Dictionary type, and an initial test incorrectly
assumed every Start ends at a level. Native section 26 with the retained death
flag can reach episode_end. Game.campaign_leave_shop retains that flag when it
calls advance_campaign; the test now compares the full native result and preserves
that branch. No code was added to revive players or force a level. These earlier
runs are not passing evidence.

The final main run passed all 86 executions (38 shop/state/route cases and 48 live/
inherited cases), Godot exit 0 with zero errors/failures/skips/orphans
(build/restored-shop-final-pass-report). Counts overlap inherited cases and are
not 86 distinct earned campaign journeys. New coverage includes all three native
return shops/default destinations, in-memory autosave binding, full-width saved
values, unsupported effects/rehashed wrong state, copy/RNG isolation, strict
OT2K domain/role/shape and mismatched Start rejection. The live case runs a real
native Galaga Game Over with the previously documented controlled source/clock
boundary, opens the real original host menu, exercises press/release on Start,
stages an early offer for the delayed guest, reaches identical native-derived
choices and closes through the production backend-error signal on source drift.
It does not claim naturally earned network mini-game completion or loaded flight.

Eight ordinary network Arcade/Options tests passed separately (including touch
cancellation, Options return and cleanup), and 11 ordinary campaign-flow tests
passed (including guest waiting, generation/focus/scene safety and credits routing).
Both runs exited 0 without errors/failures/skips/orphans
(build/restored-shop-menu-regression-report and build/restored-shop-flow-report).
The restored-menu PNG (build/restored-network-shop.png) was inspected for original
presentation. Its synthetic u64-maximum cash fixture retains the existing compact
score-label crowding; this binding does not redesign the money layout.

All ten affected/new GDScript files pass formatter/lint; git diff --check passes.
Windows startup/idle/active shutdown probes each exit 0 without timeout
(build/restored-shop-shutdown). No Rust/native code changed or rebuild was done.
No exported package/APK, phones, internet or build handover is claimed. Changes
remain uncommitted. Next: restored episode-ending ownership/presentation and
subsequent target loading from the already agreed restored Start choice, under
the existing approval; never treat the held choice as a running flight.

Test all three native return menus and default destinations, exact high-bit saved
cash/equipment, autosave ownership, unsupported effects/rehashed wrong state,
copy/RNG isolation, matching real ENet Start comparison, guest inability to offer,
duplicate controls, source changes and cleanup. Render the real original menu,
check normal menu regressions and run relevant restored-state/screen tests,
formatter/lint/diff and Windows shutdown probes. No package/phone/internet handover
or completed restored flight is claimed by this screen increment.

Live scheduling detail: after the original phase-three session checkpoint, queue
a guarded deferred local apply/route entry tied to the backend and old scene IDs.
Shop enters the approved host menu/guest wait automatically; other pending script
stops remain owned without executing ending effects. Controlled old screen tests
explicitly stop at their boundary; a new test will exercise the production route
scheduler using a real native Game Over. Stage at most one exact early host OT2K
offer after the local final barrier if a slower guest has not entered its shop;
give it a deadline, reject conflicts, and process it only after the guest locally
applies/derives its state. No remote offer may force application. End the test's
held Start checkpoint before new native flight, which remains a later loader step.

### Restored episode-ending owner plan before implementation (2026-12-04)

Restored shop/Start is pushed as `c1a500c`. Under the existing both-phone original
ending/host-advance and live-restoration approvals, implement the next ending
screen flow with its own source contract. Do not fabricate an ordinary completed
level or relax its validators. A restored ending plan must reconstruct the exact
applied state from the local return/checkpoint owners, then accept either its
direct native episode_end script (alive TIME WAR) or the independently derived
and OT2K-agreed restored Start script. Validate both receipt hashes/context/parents
and native script, preserve pages/music/hint blocks and use saved campaign cash,
settings/history/carry rather than temporary mini-game earnings.

Share only pure ending-hint/score composition with the ordinary ending path.
Refactor its existing public builders through validated owned-ending helpers
without changing ordinary output. Reuse original block selection, source-bound
cosmetic choice, money conversion, fonts/art/palette/music/fades and host-only
page advance. The new plan's effects ledger remains unapplied: no Completed names,
achievement, high-score write, credits/reward/next-episode adoption is authorized
by displaying or finishing this screen. Later owners must consume its receipt.

Add a separate OT2Z fixed story-control domain over the existing StoryPages
engine, current epoch and actual mini-game terminal tick. Bind its descriptor to
the complete restored ending plan and a locally rendered canonical black entry
frame; no peer-provided script, object or pixels are decoded. Stage one bounded
early first-page Ready while the slower local view finishes its entry fade; it
cannot create or execute a route. Cached immutable source identity is checked
for UI controls, and full content/source/route is revalidated at preparation and
both-finish receipt boundaries. Poll page/finish/early timeouts and reject conflicts.

Add a dedicated owner subclass of the existing ending score/story owner with
explicit restored bind/readiness/advance/finish APIs. A small descriptor getter
seam in the shared story owner preserves its ordinary behavior. Session dispatch
enters the owner after applied direct ending, or after restored Start agreement,
with backend/generation/source checks and deferred scene replacement. Preserve
the approved original screen on both phones, host advance, guest exit, final fades
and both-finish checkpoint. Isolate this path from ordinary continuation and
episode finalization; release on focus, replacement, error/disconnect and stop.

Test direct and post-shop ending lineage, forged/rehashed receipts and wrong
native scripts, saved full-width cash versus temporary earnings, copy/RNG/effect
isolation, ordinary hint/score parity, separate wire roles/kinds/context, early
readiness, host-only page advance, mismatches and both final fades. Exercise the
real owner/session over ENet with controlled source/terminal boundaries labelled
honestly, inspect the original score/hint capture, rerun ordinary story/ending
and campaign/menu regressions, formatter/lint/diff and shutdown probes. Record
the held finish and remaining profile/episode/level loading work explicitly.

### Restored episode-ending implementation evidence (2026-12-04)

Implemented the plan above after pushing `c1a500c`. The restored ending ledger
reconstructs the applied saved campaign and accepts either the direct native
TIME WAR ending or the exact locally derived, OT2K-agreed restored Start ending.
It retains full scripts, music accounting, saved unsigned cash/settings/history
and unapplied effects. Ordinary completion validators remain intact; only pure
hint/score composition is shared, behind validated ending descriptors.

The dedicated original ending owner uses OT2Z (72-byte story controls), local
black-frame identity, bounded early Ready, host-only page advance and both final
fades. Backend preparation and completion revalidate source/content; page controls
use cached immutable identity. Repeat preparation retains the initial story
context, including after final context adoption. Session dispatch is guarded by
backend, generation and source identity and records a separate held restored
ending checkpoint. It does not enter ordinary completion/profile scheduling.

Validation on Windows with Godot 4.7.2 and isolated APPDATA:

- Full ending/mini-game suites: **87 executions**, zero errors, failures, skips
  or orphans (`build/restored-ending-full-report`). Inherited executions overlap
  earlier coverage; these are not 87 distinct campaign journeys.
- Ordinary hint/score/owner, Arcade/Options and campaign-flow regressions:
  **55 executions**, all passed (`build/restored-ending-regression-report`).
- Final restored-ending unit suite after removing the capture-only experiment:
  **38 executions**, all passed (`build/restored-ending-final-unit-report`).
- Score-view/original story-page coverage was also run in a **55-execution**
  rendering run (`build/restored-ending-view-report`); this included a temporary
  capture-only test removed from the final suite because it did not assert pixels.
- The real ENet restored-ending case uses the documented controlled native
  Game Over/source boundary. It traverses the actual host shop/Start and ending
  owners, delays guest entry, rejects guest page advance, holds guest final fade,
  verifies matching receipts and repeat preparation, then exercises guest Back.
  Direct living TIME WAR ending lineage is unit-tested, not a full live journey.
- Formatter/linter and diff whitespace checks passed. Windows startup, idle and
  active shutdown probes passed (`build/restored-ending-shutdown`).

Visual evidence is limited: the live capture
`build/restored-episode-score-hint.png` uses a shared single-process VGA and its
host/guest prompts overlap. A host final-page-only capture showed original score
and hint text, but an experimental guest capture was incomplete and is not visual
proof. Removed that capture-only test rather than count it as fidelity validation;
the existing original-renderer comparisons still pass. Independent guest/phone
presentation remains to be checked. No APK, physical-phone, internet, naturally
earned campaign journey or completed restored flight is claimed.

Next work is consuming this held ending in owned completion/profile/high-score
and later episode flow, and separately loading a restored Start level destination.
No profile writes, Completed-name effects, achievements, credits/reward rolls,
new epoch or native flight occur in this increment. Changes after `c1a500c` remain
uncommitted until a new explicit commit instruction.

### Restored ending completion-context plan before implementation (2026-12-04)

Restored ending presentation is pushed as `5018584`. The next dependency is a
read-only, separately typed effect descriptor after both ending fades. Retained
campaign observation deliberately excludes temporary mini-game ticks (the approved
handoff retains the original observer). Its successful source-level context must
still match the retained native, the captured source result and the autosave
checkpoint. Do not substitute the mini-game terminal tick/core, a guessed zero
death count, disk counters or the local global tracker for that history.

Add a pure restored-effect builder taking the locally rebuilt ending plan, its
exact final story receipt, the owned saved checkpoint, original result and explicit
observed context. Recheck all hashes, configuration/result/statistics links,
episode/mutator and run bounds. Bind the output to the restored ending, receipt,
checkpoint, current session/epoch/terminal tick and original observed run. Keep
the observed source tick inside `run`; it deliberately need not equal the current
mini-game transaction tick. Ordinary effect descriptors retain their strict
same-tick/ordinary-completion contract and must reject this new type.

Expose backend read-only context/descriptor accessors only after current applied
state, full ending-plan/source revalidation and both-finish receipt. Read the
existing observer against the retained campaign native, not simulation_for_view
(which is null after restoration). Require the checkpoint's exact result/config,
stats and core/tick. Return empty for absent, incomplete, poisoned or changed
observation. Do not repair/reset the observer, advance native, consume randomness,
create a writer, send controls, claim banners, change metadata or release a scene.
The result describes inputs only; its local hash is not peer or write authority.

Test direct and post-shop source binding, distinct source/terminal ticks, receipt
and rehashed lineage changes, invalid/omitted history, copy and RNG isolation,
ordinary-domain rejection, real native observer preservation, and backend gate
behavior before/after the held ending. Existing live fixtures manipulate the
source terminal and cannot prove valid episode observation; explicitly assert
that they cannot obtain effect authority. Run the ending, observer, ordinary
effect and relevant connection regressions, format/lint/diff checks, with isolated
APPDATA. No visible screen changes or profile writes in this increment.

After this dependency, separately compare restored descriptors over a distinct
peer domain, integrate the existing conflict-checked reconciled profile writer
and per-peer receipts/one-time banner publication, then route the existing
host-owned high-score flow and later credits/reward/episode owners from the
restored source. Preserve the already approved order and black-frame wait.
Those later owners must not accept an ordinary completion forged from this plan.

### Restored completion-context implementation evidence (2026-12-04)

Implemented `network_mini_game_effects.gd` and read-only backend accessors. The
builder validates the ending and final presentation receipt, saved checkpoint,
source result/configuration/statistics and exact restored settings/cash/carry.
It requires all ten explicit run fields with existing episode/mutator/death/
completed-level bounds. The separately typed descriptor binds current session,
epoch and mini-game terminal tick to the ending/receipt/checkpoint and original
observed run, whose tick/core remain those of the source campaign native.
Ordinary effect validators reject it. Structural validity remains only local
input validation, not proof of peer agreement or permission to persist.

Backend access requires both ending fades and full applied-route/content/plan
revalidation. The existing observer is queried against the retained source
native; its context must match the saved result/configuration/core/tick. Absent,
incomplete, poisoned or changed history yields empty inputs. The accessors do
not reset or repair history, create writers, send packets, publish metadata or
banners, consume RNG, step simulation, or release the held ending.

Validation with Godot 4.7.2 on Windows, each process using isolated APPDATA:

- **64 executions** passed across restored effects/ending/mini-game unit cases,
  original episode-effect cases and existing native observer tests
  (`build/restored-effects-unit-report`): zero errors/failures/skips/orphans.
- **3 real-native observer cases** passed after adding the new source-separation
  case (`build/restored-effects-native-report`). A fully observed native bonus
  completion supplies real run context; a separately stepped temporary native
  cannot replace or alter it. Native source mutation invalidates the context.
  This test's metadata snapshot is explicitly a local fixture, not an earned
  optional-shop checkpoint or complete restored journey.
- **1 targeted real ENet ending case** passed, using the previously documented
  controlled source/terminal fixture (`build/restored-effects-live-report`).
  It checks empty descriptor before final fades and after both fades because
  that fixture has no complete observed source history. Screen agreement cannot
  manufacture episode-award evidence. Inherited cases already covered by the
  previous 87-execution run were excluded from this targeted run, not skipped.
- Formatter/linter passed for all five changed/new GDScript files; diff whitespace
  checks passed. Processes exited 0. No native/Rust or presentation changes and
  no profile writes, build handover, physical devices or internet validation.

These changes after `5018584` remain uncommitted. The next dependency is separate
peer comparison of these inputs, followed by reconciled per-peer effect execution
and one-time publication before the approved original high-score flow. The
restored ending remains held meanwhile; its previously recorded guest visual
verification limit is unchanged.

### Restored completion peer-comparison plan before implementation (2026-12-04)

Completion inputs are pushed as `038f397`. Add a distinct fixed 96-byte OT2O
domain (unused in the current scripts) for comparing independently rebuilt
restored-effect descriptors. Reuse the existing five-message digest comparison
state machine, with host offer and guest Ready, commit/ACK/release, strict sender,
reserved bytes, session/epoch/terminal tick/decision, descriptor digest and final
presentation-receipt digest. Never decode peer objects, run fields or profile data.

Wrap that flow in a restored-effect-specific owner. Validate the full local
descriptor and context at begin, retain an isolated copy, and return a separately
typed held receipt only after all required sends. Remove the generic loader's
next_epoch field: this comparison cannot allocate an epoch or activate a runner.
Duplicates must be idempotent; conflicting/stale/future controls, failed sends
and timeouts follow existing bounded comparison semantics.

Add explicit gameplay-backend prepare/propose/receipt APIs. Each peer must
explicitly prepare after its own both-finish ending receipt; incoming traffic
must not prepare an observer, apply a route or open a screen. No early-offer
staging is added in this increment: the later automatic effect owner must
coordinate local preparation before offering (or separately implement a bounded
early-message handoff). Recompute the local descriptor at preparation, message
receive, settle and receipt access, reject/revoke changed ownership/history, poll
only the cached timeout each frame, clear on stop/replacement, and dispatch OT2O
before retired-input handling. Startup forwarding stays fixed-size/magic bounded.

Test both locally derived descriptors and matching held receipts, full send
barriers, guest-offer refusal, duplicate/idempotent controls, wrong context/domain/
roles/reserved bytes, source/receipt/run mismatches, timeouts and send failures.
Exercise production packet routing over real ENet with explicitly controlled
descriptor fixtures (not claimed as complete observed campaign journeys), absent
preparation, changed local descriptor and stop/disconnect revocation. Extend the
existing real ending negative to require comparison preparation to fail when
observation is incomplete. Run relevant ordinary comparisons, effect/observer and
ending regressions, formatter/lint/diff checks with isolated APPDATA. This step
does not apply profiles, publish banners/metadata, enter high scores, change
presentation/gameplay, load native state or release the held ending.

### Restored completion peer-comparison implementation (2026-12-04)

Implemented the separate OT2O protocol and restored-specific comparison owner.
The fixed 96-byte codec accepts only role-correct offer/Ready/commit/ACK/release,
decision one, bounded context and two digests, with exact length/domain/reserved
checks. It reuses the existing five-message comparison engine. A matching receipt
is explicitly `restored_episode_effect_comparison`, held, bound to the complete
descriptor and final presentation receipt, and contains no `next_epoch`.

Explicit backend prepare/propose/receipt hooks require locally verified inputs;
they never derive history or prepare in response to a packet. They revalidate
the descriptor before receive/settle/receipt, cache only timeout polling between
those boundaries, and permanently revoke the transaction if evidence changes or
disappears. Stop/replacement clears it. OT2O is dispatched before retired input
and startup forwards only exactly 96-byte controls. Automatic preparation and
early-offer scheduling remain future owner work, as planned.

Windows/Godot 4.7.2 validation, isolated APPDATA per process:

- **49 executions** passed in the final comparison suite, including inherited
  descriptor/ending/source cases (`build/restored-comparison-final-report`).
  New cases cover every-send barriers, matching held receipts/copy isolation,
  duplicate controls, guest offer refusal, codec/domain/context/run mismatch,
  stale/foreign input, timeout and failed send. Three real ENet cases verify
  startup/gameplay forwarding, explicit preparation, mid-handshake input changes,
  completed-receipt revocation and stop/disconnect behavior. Their descriptors
  and RUNNING authority are explicit controlled fixtures, not earned history.
- **42 executions** passed for ordinary episode-load agreement, startup
  connections, episode-effect executor and real-native observer regressions
  (`build/restored-comparison-regression-report`).
- An earlier **68-execution** run also passed the comparison and ordinary effect
  suites before adding the final completed-receipt revocation case
  (`build/restored-comparison-unit-report`). Counts overlap inherited cases.
- **1 targeted original ending/ENet case** passed with comparison preparation
  explicitly refused before valid observed history exists
  (`build/restored-comparison-ending-report`). Its deliberately incomplete source
  fixture stays ineligible after both fades; the comparison cannot manufacture
  that history. Previously covered inherited cases were excluded, not skipped.
- Formatter/linter passed for all six changed/new GDScript files; diff whitespace
  checks passed.

All above reports have zero errors, failures, skips or orphans and process exit
zero. No Rust/native changes, profile writes, metadata/banner publication or
frontend changes occur. The ending remains held; the next dependency is
reconciled per-peer profile execution and receipt/publication ownership before
high scores. No build, phone/internet or completed restored campaign is claimed.
Changes after `038f397` remain uncommitted.

### Restored profile-effect execution plan before implementation (2026-12-04)

Input comparison is pushed as `89969e3`. Add explicit backend-owned restored
profile execution only after the current OT2O held comparison matches the exact
locally verified descriptor. Reuse the maintained reconciled native profile
transaction and existing receipt/application/publication logic with narrow
virtual validation/flow/codec/owner seams. Ordinary defaults must retain their
strict ordinary descriptor and OTE1 behavior. A restored subclass validates its
own descriptor/comparison and uses a separate OTE2 fixed 96-byte Ready/applied/ACK
domain; do not manufacture an ordinary result or reinterpret the mini-game tick
as observed campaign history. No Rust/gameplay changes.

Require both peers' explicit preparation and Ready before writing each peer's
local profile. Revalidate current descriptor and held comparison at begin,
receive and immediately before commit, then verify the committed profile before
receipt/banner access. Preserve existing conflict/corrupt-file/cache-origin and
generation guards, unsaved local progress and unrelated profile bytes. Peer
profile contents and unlocked IDs may differ: transmit only descriptor/receipt
digests, require both applied receipts and ACKs and successful outgoing sends,
and do not expose completion on write/send failure. A local atomic write can
precede peer failure; it is not a distributed rollback. Duplicate controls must
not repeat writes or banner claims. Replaying a later transaction against already
unlocked awards must preserve bytes and produce no duplicate newly unlocked IDs.

Add backend prepare/complete/receipt/claim/publish/published APIs scoped to the
restored owner, separate packet dispatch/startup forwarding, cached timeout
polling and stop/replacement cleanup. Publication uses the existing session-owned
Completed metadata and indexed pending-banner bundle after both profiles agree;
do not play visible banners or open high scores here. Callback rejection retains
the owned bundle for retry without consuming it twice. Incoming OTE2 controls
must not initialize a writer when local preparation/comparison is absent.
Automatic slow-peer preparation/handoff remains a later orchestration step.

Test real isolated profile writes and asymmetric receipts over ENet with controlled
descriptor fixtures; initial Ready and final ACK/send barriers; idempotence and
one-time publication; source/comparison loss before commit and after completion;
corrupt/changed profile, write/send failures and unsaved-cache reconciliation;
codec/domain/context rejection, ordinary executor/flow regressions and incomplete
real-ending history rejection. Isolate all test paths/APPDATA and reset test cache
ownership; do not touch normal player files. Run format/lint/diff and relevant
native-profile/observer suites. No frontend, high-score/credits/reward/episode
entry or restored level loading is part of this increment.

### Restored profile-effect execution evidence (2026-12-04)

Implemented explicit restored profile execution with separate OTE2 Ready/applied/
ACK controls and full restored descriptor/OT2O comparison ownership. Narrow
virtual descriptor/message/flow/encode seams reuse the ordinary receipt barrier
and reconciled writer; ordinary defaults still validate only their original
descriptor/channel. The restored executor captures the exact held comparison,
rechecks source/comparison at receive and immediately before commit, verifies
the resulting disk receipt, and exposes per-peer completion only after both
applied receipts, ACKs and outgoing sends. Stop/replacement releases its owner.

Backend APIs now prepare, inspect completion/receipt, claim banners and publish
Completed metadata plus session-owned indexed pending notifications exactly once.
Publication rejection retains the original owned bundle for retry. The APIs do
not play banners or enter high scores; ordinary notification playback remains
held until later original-screen/flight ownership. Packet arrival cannot prepare
a writer, and missing input comparison or incomplete observed history blocks
entry. The default profile path is the existing Game.ach_dat_path; tests override
only that path with absolute isolated targets.

Validation on Windows/Godot 4.7.2 with isolated APPDATA:

- **99 executions** passed across restored executor/comparison/input/ending
  cases, ordinary executor/receipt cases and native profile reconciliation
  (`build/restored-profile-unit-report`). This includes real files and real ENet,
  corrupted/changed files, write failure, failed sends before/after commit,
  pre-commit ownership loss, no writes before both Ready, unsaved local unlocks/
  counters surviving the ordinary save path and callback retry/one-time claims.
- **65 executions** passed in the final restored executor, real-native observer
  and startup-connection run (`build/restored-profile-final-report`). Added
  rehashed wrong comparison and post-completion comparison-loss negatives. The
  real ENet profile test seeds only the guest's profile: source hashes/newly
  unlocked IDs differ, both receipts agree at the barrier, and replay preserves
  the guest's bytes with no duplicate unlocks. It checks original Completed names,
  unchanged Game.ach_pending, session notification ownership and stop revocation.
  Run history/RUNNING authority are controlled descriptor fixtures; actual
  transports, comparison receipts, profile writes and cache behavior are real.
- **1 targeted original ending/ENet case** passed with restored profile
  preparation explicitly refused for its incomplete observed-history fixture,
  even after both final fades (`build/restored-profile-ending-report`). Previously
  covered inherited cases were excluded from this targeted run, not skipped.
- Formatter/linter passed for all nine changed/new GDScript files, and diff
  whitespace checks passed.

All listed cases had zero errors, failures, skips or orphans and processes exited
zero. Counts overlap inherited coverage; they are not unique earned journeys.
No native/Rust code, simulation/RNG behavior or visible frontend changed.
Automatic slow-peer preparation and the ending-to-effects/high-score handoff
remain the next owner work. A local commit before peer failure can remain on
disk; no distributed rollback is claimed. Normal player files and APK/physical
phones/internet were not used. Changes after `89969e3` remain uncommitted.

### Automatic restored-ending effect handoff plan before implementation (2026-12-04)

Explicit effects are pushed as `8d448d9`. Connect the existing held original
ending to comparison, reconciled profile execution and one-time publication.
Keep the already approved black frame after both ending fades; no new screen,
banner playback or high-score entry in this increment. A separate coordinator
must bind backend identity, exact ending/descriptor and a fixed deadline, request
comparison preparation once, let only the host offer, wait for the held receipt,
prepare effects once, wait for both profile receipts/ACKs, publish once and expose
a separate local held checkpoint. Do not rewrite the shared ending receipt with
asymmetric local profile data, and do not claim distributed rollback.

Session dispatch must be deferred and guarded by backend ID, original ending
scene ID, progression generation, current scene and source. Arm only the owned
restored ending for automatic buffering. Queue after its existing both-finish
checkpoint and drive until publication; stop on error/focus/disconnect/replacement,
clear coordinator/queues/checkpoint on stop and keep original guest Back. Missing
observed history must fail without guessing context or writing a profile.

For asynchronous setup, allow at most one identical initial OT2O host offer
before guest comparison preparation, only in the armed original ending after
its local final fade and exact session/epoch/terminal tick checks. Retain no peer
objects; enforce a non-refreshing deadline, reject conflicts/other kinds, and
consume only when the session explicitly prepares its own verified descriptor.
Similarly buffer at most one OTE2 Ready from the other role after a complete local
OT2O receipt and exact descriptor/context validation, until explicit local writer
preparation. Incoming packets must never create the flow/writer. Unarmed explicit
APIs retain their current rejection behavior. Poll cached deadlines, clear on
stop, and drain through the existing validated handlers at preparation boundaries.

Test coordinator order/exactly-once requests and publication, missing/changed
source, timeout/replacement/callback errors and copy isolation. Exercise real
ENet comparison/profile flow through the coordinator and production deferred
session scheduler using controlled complete descriptors and isolated real profile
files; delay each local setup to force both early buffers. Verify no writes
before both explicit preparations/Ready, asymmetric final receipts, duplicate and
conflicting early traffic, bounded expiry and cleanup. Existing manipulated
native ending fixtures must hold their previous endpoint explicitly; their
missing observed history still cannot become effect authority. Run ordinary
transition/executor/observer/startup regressions, relevant ending checks,
formatter/lint/diff. No mechanics/native/RNG change, high-score route, APK or
physical/internet validation is claimed.

### Automatic restored-ending effect handoff evidence (2026-12-04)

Implemented `network_mini_game_effect_handoff.gd` and the session's deferred
ending-effect dispatch. The coordinator binds exact backend/ending/descriptor,
orders comparison preparation and host offer once, waits for the held comparison,
prepares effects once and waits for profile completion before publishing once.
Its fixed 90-second deadline and source/profile/publication checks fail closed.
A separate local effect checkpoint includes the peer comparison, local profile
receipt and applied/published state; the existing shared ending receipt remains
unchanged. The original black frame and Back behavior are retained; no high-score
screen, banner playback or flight is entered.

The original session ending entry explicitly arms buffering. OT2O offer buffering
requires the exact current ending/session/epoch/tick, guest role and completed
local final fade. OTE2 Ready additionally requires the full verified descriptor
and completed input comparison. Each buffer retains at most one exact packet,
duplicates do not refresh its 30-second deadline, and conflicting/expired or
wrong-stage traffic fails. Only later explicit local preparation consumes the
buffer; arrival never prepares observation, comparison or a writer. Unarmed
explicit API behavior remains unchanged. Preparation checks expiry even if no
process poll happened first; stop/failure clears both buffers.

Deferred session work checks backend ID, original scene ID, progression generation,
current scene, source and held ending checkpoint. Stop clears coordinator, queued
work and local checkpoint. The mini-game return branch now drives the handoff
after both ending fades. Missing observation fails without inventing an award
context. Existing endpoint tests explicitly hold automatic effects because their
manipulated source terminal does not supply complete episode observation.

Windows/Godot 4.7.2 validation, isolated APPDATA and profile paths:

- **128 executions** passed in the first handoff/ordinary-transition/ordinary-
  executor run (`build/restored-handoff-unit-report`). This includes inherited
  source/comparison/profile cases and the real ordinary session transition.
- **71 executions** passed in the final handoff/native-observer/startup run
  (`build/restored-handoff-final-report`). New coverage includes fixed request/
  publication order, guest-only preparation without host offer, timeout, missing/
  changed/backend-replaced inputs, dependency failures and checkpoint isolation.
  Production deferred dispatch over real ENet forces a slow guest's early offer
  and early Ready; neither profile exists before the guest explicitly prepares.
  Real files, profile receipts and one-time publication then complete. Duplicate
  early controls preserve deadlines; offer/Ready conflicts, expiry, missing local
  final fade, focus loss, stale backend/scene/generation/source callbacks and
  missing observation fail without early writes. Test ending/history authority
  is explicitly controlled, not a naturally earned restored campaign.
- **1 targeted original ending/ENet regression** passed with the manipulated
  source fixture explicitly holding automatic effects at its prior endpoint
  (`build/restored-handoff-ending-report`). It still checks both fades, receipt
  agreement, missing-history refusal and guest Back; inherited cases were
  excluded from this targeted run, not skipped.
- Formatter/linter passed for all five changed/new GDScript files; diff
  whitespace checks passed.

All listed reports have zero errors, failures, skips and orphans and process
exit zero; inherited execution counts overlap. No Rust/native/simulation/RNG or
visible screen change. The next owner is restored high-score routing, followed
by credits/reward/episode continuation; restored level loading is separate.
The prior independent guest/physical presentation limit remains. Changes after
`8d448d9` are uncommitted.

### Restored high-score routing plan before implementation (2026-12-04)

Automatic effects are pushed as `f527b63`. Reuse the already approved original
name/table views on both phones, host enters both names and advances tables,
host saves only its own high-score file, and both final fades precede a held
post-score checkpoint. Preserve the approved black-frame wait after ending
effects. No new layout, controls, credits/reward or next-episode route here.

Separate restored qualification from ordinary completion validation. Extract
only the pure shared model initialization from validated source/table/difficulty/
mutators/two cash bit patterns/eligibility. Original begin must still validate an
ordinary ending; a restored subclass validates the sealed rebuilt ending plan,
saved settings/history/cash and original high-score eligibility. Convert saved
hex cash back to the exact signed native bit pattern before the existing ranking
and multiplier logic, matching ordinary record.stats.cash/cash2 behavior; do not
introduce unsigned ranking rules. Keep original tie ordering, strict qualification,
cancel shift, mutator marking and table selection from initial episode.

Add narrow flow/connection initialization and encode seams so the restored path
can retain its own plan instead of fabricating config/result/proposal inputs.
Use separate bounded OTH2 stage controls (same primitive payload validation as
OT2H, decision one only), original host profile writer and guest no-writer rule.
Recheck current ending/effect publication before prepare, receive, actions and
persistence; ordinary APIs retain their own source contract. Original detached
views use the backend's selected owned high-score flow; a dedicated restored
owner binds its restored source and overrides only effect/score preparation.

When a slower guest receives authenticated host OPEN after its profiles finish
but before its deferred scene starts, permit idempotent publication of that
already-owned local effect bundle and prepare only the high-score backend. Do
not create a view or mark it Ready from a packet. Both original view Ready gates
still precede host commits. Reject other premature controls and changed sources.
Poll existing stage deadlines, clear on stop/replacement and bound startup routing
to OTH2's existing maximum size. Preserve profile conflicts and no duplicate saves.

Session dispatch after the local effect checkpoint must be deferred and guarded
by backend/source/ending-scene/generation/current scene. Release the ending owner
only at the guarded original high-score replacement, track its new owner and
both-finish checkpoint separately from ordinary episode progression, and preserve
focus/disconnect/Back cleanup. Existing endpoint tests explicitly hold this new
route at their prior boundary. Source/profile failure must not open the screen.

Test pure original-rule equivalence including high-bit cash, eligibility, rows,
ties/mutators/cancel; separate wire/context/host-only writes; real ENet names,
tables, slow guest preparation and both final fades using real original owners
with clearly controlled ending authority and isolated files. Include changed
effects/source, duplicate controls, profile conflict, stale deferred work and
cleanup; ordinary model/flow/connection/owner and startup regressions, lint/diff.
Do not claim earned full restored campaign, APK or two-phone/internet proof.

### Restored high-score routing implementation evidence (2026-12-04)

Implemented dedicated restored qualification, flow, connection and original
screen owner, with separate OTH2 controls and a guarded deferred session route
after effect publication. The original name/table renderers and host-only score
writer are reused. Shared pure initialization and narrow flow/encode/prepare
seams retain ordinary validation defaults; no ordinary result is fabricated.
Restored inputs bind the rebuilt sealed plan, saved settings/cash/history and
eligibility. Context must match its session/epoch/terminal tick and decision one.

Saved hex cash is reversed into native byte order and decoded as signed 64-bit
bits before the unchanged player ordering, multiplier/zero clamp, tie/strict
qualification, cancel shift and mutator-name rules. The initial hex_to_int
implementation failed high-bit tests because Godot rejects out-of-range positive
signed parsing; the bit decode fixes this without changing ordinary arithmetic.
The parity fixture now uses matching difficulty, so its saved rows compare too.

Backend preparation, receive, input actions and persistence revalidate current
effect publication and ending ownership. UI snapshots check cached source identity
without hashing content every render frame; snapshots grant no write authority.
A slower guest may publish only its already-completed owned effect bundle and
prepare its backend on authenticated initial OPEN, while view creation and Ready
remain local. Only the host binds a profile. Both names, tables and final fades
are coordinated through the existing stage barriers. Failures and scene cleanup
are deferred/guarded by backend, owner and progression identity. The resulting
shared high-score checkpoint stays held, separate from ordinary episode routing.

Windows/Godot 4.7.2 checks, isolated APPDATA/profile/score files:

- **52 executions** passed for ordinary high-score model/flow/owner and startup
  connection regressions (`build/restored-scores-pure-report`).
- **78 executions** passed for restored high scores plus original name/table
  view checks (`build/restored-scores-complete-report`), including inherited
  mini-game/effect/source coverage. The production restored scene owner and
  deferred session scheduler use real original views and real ENet/files with
  clearly controlled ending/history contracts. Host name submission waits for
  the delayed guest view before writing; guest submit is refused, guest has no
  writer/file, both names save to the host's correct table, and the last guest
  table fade blocks both final checkpoints. The test initially watched the
  first table fade; it now deliberately holds the second table's final fade.
  Pure comparison covers high-bit/positive/tied cash, mutators, cancel and
  duplicate submissions against ordinary rules. Rehashed eligibility, wire/
  context mismatch, pre-effect OPEN, changed source and external profile conflict
  cannot authorize a score write.
- **70 executions** passed in the final restored suite after adding deferred
  backend/owner/generation/current-scene replacement negatives
  (`build/restored-scores-verified-report`). Counts overlap the earlier run.
- **1 targeted live ordinary connection regression** passed on the final source
  (`build/restored-scores-ordinary-report`): host names/persistence still wait
  for the guest and preserve other tables. Other inherited tests were excluded,
  not skipped; this is distinct from the earlier stopped broad run.
- Formatter/linter passed for all 14 changed/new GDScript files and diff
  whitespace checks passed.

Listed completed reports have zero errors, failures, skips and orphans and exit
zero. An earlier broad ordinary connection run was stopped while correcting the
new high-bit conversion; it is not counted as a completed suite. No Rust/native
or gameplay/RNG change, new artwork or phone/internet/package handover. The
original-renderer checks do not establish independent guest-phone visuals.
Credits/reward/next-episode ownership is the next restored route; native level
loading remains separate. Changes after `f527b63` remain uncommitted.

### Restored post-score credits routing plan before implementation (2026-12-04)

Restored high scores are pushed as `4bd1c23`. The next route preserves the
maintained credits condition: only an ending that jumps back to episode one and
finishes episode 3, 4 or 5 displays credits. Record an explicit source-bound
no-credits checkpoint for other endings; do not invent a credits screen for a
normal episode transition. Keep rewards and next-episode preparation held.

Extract only the pure credits descriptor composition from the ordinary validated
ending builder, retaining its script, assets, palette, original cosmetic seed
derivation and host skip. Add a restored post-score ledger built from the sealed
locally rebuilt ending and exact final high-score stage. Verify stage shape,
hash, source, rows and done state; the backend separately requires actual
both-finish high-score agreement and published profile effects, never a stage
hash alone. Bind the route to session/epoch/terminal tick and high-score source.
Eligible routes retain the descriptor; ineligible routes explicitly retain none.

Reuse the original credits connection and view with a distinct OTC2 fixed
72-byte story-control domain and restored-specific owner APIs. Ordinary defaults
remain OT2C and ordinary prerequisites. Prepare only from the owned route, bind
the exact descriptor/context, send no remote scripts/pixels, permit only host
advance, and require both final fades/finish receipts before the continuation
checkpoint. A slow guest may prepare the backend on a valid first Ready after
local high-score/effect prerequisites are complete; arrival must not create a
scene or mark it locally Ready. Reject unaccounted/premature controls. Poll cached
timeouts, revalidate route at prepare/receive/action/final receipt boundaries,
and clear on stop/replacement. Add only narrow codec/owner adapter seams rather
than forge an ordinary completion.

Session routing after the shared high-score checkpoint must be deferred and
guarded by backend/scene/source/generation/current scene. No-credits stays on its
existing black done frame. Credits reuses the approved original scrolling view
on both phones with host skip, local guest Back and both fades, then holds a
separate shared post-score checkpoint. Existing high-score endpoint tests hold
the new route explicitly. No reward roll, equipment write, new epoch/runner,
profile reapplication or episode/level load here.

Test actual native-derived restored endings for correct credits/no-credits
selection, sealed stage/route tampering and copy/RNG isolation. Exercise eligible
credits with a clearly labelled synthetic restored wrap context where shipped
mini-game sources do not reach one; use real original rendering/ENet/session
owners and controlled waits to prove late guest readiness, host-only skip, both
fades and final receipt. Test no-credits session ownership, premature packets,
source loss, stale callbacks and cleanup; run ordinary credits/owner/startup and
relevant restored regressions plus formatter/lint/diff. No APK, physical phones,
internet or naturally earned wrap is claimed.

### Restored post-score credits routing evidence (2026-12-04)

Implemented the sealed post-score ledger, explicit no-credits branch, separate
OTC2 credits controls and restored original credits owner. The pure credits
descriptor composer is shared with the ordinary builder after each caller's
source validation; ordinary OT2C/default owner APIs retain their behavior. The
restored ledger requires valid session/epoch/tick, the locally rebuilt ending,
and an exact hashed done-stage snapshot with valid rows. Backend access further
requires real high-score both-finish agreement and effect publication. A local
stage hash alone is not permission to enter credits.

Session routing is deferred and tied to backend/old scene/generation/current
scene/source. No-credits keeps the existing black done frame. Eligible credits
reuse original scrolling/music/assets/cosmetic seed, shared Ready, host-only
skip and both final fades. A valid first Ready may prepare only the slower
peer's eligible backend; no view or local Ready is created from the packet.
Received controls and actions revalidate route ownership, timeouts remain cached
and stop clears the scene/receipt. Both branches produce a shared held post-score
checkpoint; no reward draw/equipment change/episode/native activation occurs.

Windows/Godot 4.7.2 validation with isolated APPDATA and profile paths:

- **76 executions** passed in the final restored suite before the last context-
  bound rerun (`build/restored-credits-final-report`), including inherited
  restored effects/high-score/source tests. Native-derived direct TIME WAR and
  post-shop endings select no credits. A clearly synthetic restored wrap tests
  the eligible branch; it is not claimed as a shipped mini-game route.
- **25 executions** passed for original credits connection/view/model and startup
  regressions (`build/restored-credits-original-fixed-report`). Original credits
  renderer comparisons and ordinary host/guest agreement remain covered.
- Real ENet/session tests verify no screen/profile change for no-credits; delayed
  guest backend readiness without a view; host skip blocked until both Ready;
  guest inability to skip; host-only final fade insufficient; matching receipts
  after both final fades; copy isolation, context/stage/domain tampering,
  premature/ineligible packets, changed source and stale deferred identity.
  Profile hashes remain unchanged through both route branches. Test high-score/
  ending authority is explicitly controlled, while flows, rendering, transports
  and files are real.
- **101 executions** passed on the final source with explicit context bounds and
  native no-credits assertions (`build/restored-credits-verified-report`): the
  restored suite plus original credits and startup regressions. Formatter/linter
  passed for all 11 changed/new GDScript files; diff whitespace checks passed.

The initial codec injection needed explicit Dictionary/PackedByteArray return
types for Godot's dynamic Script calls; the compile errors were corrected before
the passing runs. Listed completed reports have no errors, failures, skips or
orphans and process exit zero; inherited execution counts overlap. No native/
Rust/gameplay/RNG, artwork or phone/internet/package handover is involved.
Reward agreement and next-episode planning are the next restored dependencies.
Changes after `4bd1c23` remain uncommitted.

### Restored reward and next-episode backend plan before implementation (2026-12-04)

Conditional credits are pushed as `5a8f698`. Implement explicit, source-bound
restored reward/next-episode agreements from the completed post-score route.
Require real high-score agreement, published effects and, when selected, both
credits finish receipts. This increment produces held data only: no live reward
application, announcement/story/menu, native load/adoption, new epoch or profile
write. No commit is authorized by the request to continue.

Preserve the prior full-checkpoint restoration and reward approvals. Reward
equipment/cash/carry come from the exact applied saved campaign, never temporary
mini-game earnings. Extract only the approved pure reward-equipment calculation
for shared ordinary/restored use: original one-in-six roll on wrap, exact P1
SuperCarrot/Banana fields and P2 rear Banana field, unchanged P2 power/lives.
Non-wrap requires roll -1 and no entropy. Models do not sample randomness; an
explicit host backend retains at most one unbiased cryptographic roll on wrap
using the existing rejection helper and one 64-bit next-level seed, not gameplay
RNG or repeated polling draws. Duplicate preparation reuses those choices.

Bind a restored reward to the ending, saved state/checkpoint, completed post-score
route and credits receipt (or explicit no-credits branch). Validate sealed data,
full raw equipment, settings/cash/carry/history and exact script inputs locally.
Keep ordinary source validation unchanged. A separate restored next-episode
builder reuses the native campaign parser for section one: agreed target episode,
original initial difficulty, rewarded ship, retained explicit alive/cube inputs,
two-player/action true and Timed Battle off. Preserve saved adjusted difficulty
without a second cash-based adjustment; carry forward both raw equipment/cash,
initial history and repeated flag. Reject unavailable episodes, mini-game/unknown
entry stops or invalid settings, retain full display/music/map effects and never
project an unaccounted entry directly into a live level request.

Reuse existing offer/ACK/commit engines with narrow validated-input/build/codec
seams and separate OTR2 (96-byte reward) / OTJ2 (104-byte seed/plan) domains,
decision one only. Both peers independently build outcomes from local owners and
compare digests; never decode remote equipment/scripts. Results are withheld
until required sends complete. Revalidate sources before prepare/propose/receive/
settle/result access; cached polls only enforce deadlines. Slow guests may
initialize backend data on the authenticated first host offer only after their
own post-score/credits prerequisites finish; no packet creates a scene, writer or
runner. Failed/changed/stale/conflicting controls remain bounded and fail closed.

Expose explicit backend prepare/result APIs with a complete prerequisite
descriptor and retained seed/roll choices, clear on stop/replacement, and bound
startup forwarding by exact magic/size. Do not automatically start these APIs
from the session yet; later orchestration will consume their matched results and
reuse the already approved original announcement. Test native restored sources
and explicit synthetic wrap contexts, reward parity for all rolls, exact saved
values/inputs, no extra difficulty/RNG changes, peer send barriers and real ENet,
late guest data preparation, failures/timeouts/source changes and absence of
live adoption/files. Run ordinary reward/next-plan and relevant restored/startup
regressions, formatter/lint/diff. No APK/phone/internet or earned full journey.

### Restored reward and next-episode backend evidence (2026-12-04)

Implemented the preceding plan with explicit backend preparation/result APIs.
`network_mini_game_reward.gd` rebuilds the prerequisite envelope from saved
campaign/ending/post-score/credits owners and calls the pure shared ordinary
equipment helper. `network_mini_game_next_episode.gd` independently invokes the
native section-one parser, retains source and target script inputs separately,
and preserves saved adjusted difficulty without another adjustment. Models do
not sample randomness or apply equipment. The backend retains host-only wrap
entropy and the agreed next seed, with no draw on non-wrap reward preparation.

Separate restored agreement subclasses reuse the ordinary offer/ACK/commit
engine through narrow configuration/build/codec seams. OTR2/OTJ2 controls are
fixed-size and decision-one only; startup forwards only their exact sizes.
Guest first-offer handling prepares local data only after its prerequisites.
Repeated calls retain choices; source changes, failed entropy, deadlines and
stop revoke results. Result access keeps local references across source checks
because failed source validation can close and clear the backend.

Validation:

- **87 executions passed** in `build/restored-reward-verified-report`: 83 in the
  restored suite (including inherited prerequisites) and four startup transport
  regressions, with process exit zero and no errors, failures, skips or orphans.
  Coverage includes all six wrap rolls, non-wrap rejection, unchanged GDScript
  RNG state, source copies, missing/changed credits, native alive/death entries,
  exact raw cash/carry/settings/script inputs, send barriers, cross-domain and
  truncated controls, conflicting choices, timeout, entropy failure, real ENet
  late guest preparation, retained choices and source-loss revocation after
  agreement. No epoch or runner is allocated and no simulation advances.
- **49 ordinary reward/next-plan regression executions passed** in
  `build/restored-reward-original-report`, with process exit zero and no errors,
  failures, skips or orphans, including approved reward parity and real ENet.
- Formatter/linter passed for all 12 changed/new GDScript files. Godot used
  absolute isolated APPDATA profiles under `build/`; no normal user profile or
  physical device was involved. Diff whitespace checks passed.

Native mini-game-return fixtures cover both supported source branches; wrap and
completed-authority peer fixtures are explicitly controlled contracts, not an
earned full campaign. Real native parsing, agreement engines and ENet transport
are exercised. Initial Godot test discovery found two declaration/type issues;
these were corrected. A later added invalidation assertion expected the outer
plan error and a retained epoch after cleanup; the test now checks the earlier
reward-source failure and verifies epoch preservation before invalidation.

Automatic restored reward/plan orchestration into the approved original shared
announcement is next, followed by story/shop/loading ownership. This increment
does not open those scenes, apply the held reward, write profiles, load native
state, or claim phone/internet/package validation. Changes remain uncommitted.

### Restored automatic transition / announcement plan before implementation (2026-12-04)

Reward/next-plan backend work is pushed as `7f65985`. Connect the held restored
post-score checkpoint to those APIs automatically, then reuse the already
approved original palette-5 announcement on both phones, host advance, and both
final fades. Keep the restored lineage separate; never manufacture an ordinary
ending record or use ordinary next-episode authority. This increment stops at a
receipt-bound held announcement checkpoint. Story/shop/load/adoption remain later
work; no equipment/native/profile application, epoch allocation or simulation.

Add a restored controller which freezes the complete prerequisite digest,
requests reward then plan once, accepts existing guest-first results, checks
ending/prerequisite/reward bindings on each call, and uses one bounded deadline.
The session queues deferred work only from its completed post-score checkpoint,
with backend/current-scene/generation identity guards and source revalidation.
Retain the black finished owner until a matched plan exists; then open the
original announcement once. Stop/replacement/source loss clears queued authority.

Reuse the original announcement descriptor, page flow and view. Add narrow
codec and owner-operation hooks with ordinary defaults intact; a restored owner
uses dedicated backend methods. Use a distinct OTA2 fixed 72-byte control domain,
decision one. A first readiness control may prepare local backend data only
against an already agreed local restored plan. Require exact session/epoch/tick,
local descriptor and both completed fades for a receipt; no packet opens a scene.
Session completion records plan plus receipt and holds, rechecking their sources.

Test controller ordering/duplicates/copies/deadline/source loss, premature/wrong
controls and domain isolation, real ENet with a late guest, original host-only
advance and both-fade barriers, deferred identity/replacement and no new runner,
epoch or file effects. Explicit controlled ending prerequisites are not an earned
campaign. Run restored/backend/ordinary announcement regressions and formatter,
linter, diff checks with isolated APPDATA; no phone/internet/package handover.
The single commit authorization was spent on `7f65985`; new work stays uncommitted.

### Restored automatic transition / announcement evidence (2026-12-04)

Implemented the preceding plan. The production session prioritizes its completed
restored post-score checkpoint, schedules identity-checked deferred transition
work, and keeps the completed original owner until reward and plan agree. The
restored controller freezes prerequisite/ending identities, requests each stage
once, accepts pre-existing agreed results, and enforces a single deadline and
unchanged reward/plan. Replaced scenes close progress instead of retaining queued
authority; stale backend/owner/generation callbacks cannot open a scene.

The restored announcement owner reuses the existing original palette-5 view,
fonts, centered episode name, prompt, navigation and fades. Narrow operation
hooks on the ordinary owner and an injectable codec on its connection preserve
their original defaults. Dedicated OTA2 controls bind the agreed local restored
plan and exact session/epoch/tick/decision; first readiness can initialize backend
data only, never a view. A guest can wait before entering its view without losing
the host readiness. Host-only advance still requires both ready pages; a single
final fade does not complete the route. Both finishes record a copied, revalidated
plan/receipt checkpoint with `restored_episode_announcement_agreed`.

**128 executions passed** in `build/restored-announcement-verified-report`:
88 restored transition executions (including inherited source/reward/credits/
return checks), 36 ordinary episode-transition executions and four startup
regressions. Actual process exit is zero with no errors, failures, skips or
orphans. The earlier ordinary announcement connection run also passed 22
executions (`build/restored-announcement-fixed-report`; counts overlap).
Tests cover ordering, retained copies/choices, timeout, altered/lost sources,
reward/plan conflicts, wrong decision, closed backend, separate/truncated and
premature controls, stale deferred identities, scene replacement, late guest,
host-only input, both fades, single scene entry, exact receipts and source-loss
revocation. Production session polling is exercised against an explicitly
supplied completed return owner; completed ending/credits authority and synthetic
wrap remain controlled fixtures, not an earned full-campaign claim. Agreement,
native plan derivation, ENet, original view and ownership methods are real.

Formatter/linter passed for all nine changed/new GDScript files; diff whitespace
checks passed. Godot used an absolute isolated APPDATA profile under `build/`.
Initial discovery caught inferred Variant types in two test declarations; explicit
types fixed them before passing runs. No Rust/native mechanics, gameplay RNG,
profile write, reward application, new epoch/runner or simulation advance was
added. No phone, internet or exported-package handover was performed.

The next restored dependency is receipt-gated next-episode story/shop ownership,
then independent native preparation/load agreement/adoption. This work stops at
the announcement checkpoint and remains uncommitted after `7f65985`.

### Restored next-episode entry/story plan before implementation (2026-12-04)

The shared restored announcement is pushed as `8c04734`. Implement its next
receipt-gated dependency: a separate restored entry ledger plus the already
approved original story screens on both phones, host advance and both final
fades. Stop at a held shop/direct-level route; the actual next shop menu/Start,
post-shop story and native loading/adoption remain subsequent increments. This
keeps the next frontend work to the original story screen and adds no new design.

Derive only from the independently agreed restored plan and exact both-finish
announcement receipt. Preserve complete script effects, settings, saved carry,
history and explicit source/target script inputs; do not invent an ordinary
result/configuration identity to call the ordinary loader. Validate story/music
accounting using the existing original helpers. Explicitly hold unsupported
scripts, autosave and unaccounted direct-level map/music effects. No request,
reward application, profile write, new epoch, native allocation or ticking is
permitted. Direct-level and shop routes carry held data only.

Reuse the original entry-story view/connection with narrow backend-operation and
codec hooks retaining ordinary defaults. A dedicated OTI2 fixed 72-byte domain
binds session/epoch/tick and decision one. Freeze initial story context and the
same cleared original background on both phones. Before the guest view prepares
its background, retain only one exact first-page readiness control, bounded by
the existing render timeout; do not create a view or guess its background from a
packet. Duplicate exact readiness is harmless, conflicting or premature controls
fail closed. Both page-ready/host-advance and both completed fades are required
for the final receipt. All access/actions revalidate restored plan and announcement
ownership, including source checks that may close/clear the backend.

Session polling prioritizes a completed announcement, queues deferred routing
with current backend/scene/generation guards, opens the original story owner once
when needed and otherwise seals the held destination. Changed/replaced sources
or scenes cannot activate or complete a route. Stop clears owners, queued work
and receipts. Preserve ordinary episode flow and the finished black-frame handoff.

Tests use exact native plans/receipts and explicitly controlled story/ending
contracts, real ENet/view/page flow, late guest preparation, host-only advance,
both fades, music/context isolation, source loss, protocol/domain/tampering,
bounded early readiness, stale deferred identities and held destinations without
loader/native/file effects. Run relevant restored and ordinary entry-story and
startup regressions, formatter/linter/diff with isolated APPDATA. No earned full
campaign, phone/internet or exported-package claim. The one commit authorization
was spent on `8c04734`; new work remains uncommitted.

### Restored next-episode entry/story evidence (2026-12-04)

Implemented the preceding scope. `network_mini_game_episode_entry.gd` requires
the restored plan domain and exact original announcement receipt, preserves the
script/settings/carry/history and both source/target script inputs, and shares
ordinary story/music accounting. Its route is held data: `request` stays empty
even for a supported direct level. Unsupported story, autosave, mini-game and
unaccounted map/music effects remain explicitly blocked. It does not forge
ordinary result/configuration identities or apply the reward.

The original entry-story owner and connection now have narrow operation/codec
hooks with their ordinary defaults unchanged. The restored owner reuses the
original renderer, fonts, artwork, palette, navigation, warning/context changes
and fades. OTI2 is a separate fixed-size 72-byte domain; exact session/epoch/tick
and decision one are required. An early first-page readiness packet is retained
once without guessing a background or creating a view; exact duplicates do not
refresh its timeout. Conflicting duplicates, mismatched backgrounds, expired
readiness and missing/changed announcement sources cannot yield a receipt.
Initial story context and background stay frozen; final cosmetic context is
retained in the owned story receipt for the later destination consumer, without
changing the prior campaign context.

Android session polling now defers the completed restored announcement into the
shared original story exactly once, with backend/current-owner/generation checks.
The host advances waiting pages after both peers are ready; existing automatic
context-change pages retain their original behavior. Both final fades are needed
before `restored_episode_entry_agreed` seals the held route. Entries without a
story seal their destination directly, without opening another view. Stop/source
loss/scene replacement revoke authority. Non-Android automatic entry routing is
left at its existing checkpoint, consistent with ordinary episode entry routing.

**128 executions passed** in `build/restored-entry-final-report`: 95 restored
entry executions (including inherited announcement/reward/return prerequisites),
29 ordinary entry-story/backend regressions and four startup regressions. Actual
process exit is zero with no errors, failures, skips or orphans. Tests cover exact
native-plan values/receipts, controlled shop/direct-level/story contracts,
unsupported effects, tampering/domain/truncation, real ENet with a delayed guest,
host-only advance and both fades, bounded/conflicting early controls, background
mismatch, timeout, source loss and stale/replaced scene callbacks. Production
session polling is exercised with explicitly supplied completed return/plan/
announcement authority; this is not an earned whole-campaign claim. Native plan
derivation, original story presentation, page agreement and transport are real.

Formatter/linter passed for all nine changed/new GDScript files; diff whitespace
checks passed. Godot ran with an absolute isolated APPDATA profile under `build/`.
An initial fixture attempted to replace the typed transition controller; it now
supplies the retained plan to the actual controller. Another assertion waited on
an automatically advancing context-change page; the test now preserves that
original behavior and waits for both final fades. No production mechanics were
changed to accommodate either fixture correction.

No Rust/native simulation, gameplay RNG, profile writes, live reward application,
epoch/runner adoption or simulation advance was added. No phone/internet or
exported-package handover was performed. Next is the original host-operated
next-episode shop/guest wait and source-bound Start agreement, followed by
post-shop story and native load/adoption. New changes remain uncommitted after
`8c04734`.

### Restored next-episode shop / Start plan before implementation (2026-12-04)

Entry/story ownership is pushed as `e692641`. Add the next dependency using the
already approved original host-operated Arcade menu, original Options and guest
waiting lobby. Consume the completed restored entry checkpoint only when its
stage is shop. Keep existing layout/navigation/disabled rows; adapt the existing
owned menu data path rather than create a second UI. Show the agreed target
episode's original shop music, rewarded raw equipment and both exact cash values.
Do not mutate Game, equipment, profiles, autosaves or native simulation.

Create a restored next-episode shop model with no ordinary result identity.
Bind menu/Start to the complete local restored prerequisite/reward/plan and exact
entry-story receipt ledger; verify saved settings/carry/history/script inputs.
Native default Start uses the last map target, otherwise shop section plus one,
with agreed target episode, initial difficulty, rewarded ship and retained
explicit alive/cube inputs, two-player/action true and timed zero. Preserve the
complete destination script (including post-shop screens/effects), target inputs,
seed/equipment/cash/history/carry. Reject unsupported mini-game activation; retain
supported level/shop/ending/title/eof destinations as held data, never a loader
request or authority to advance native simulation. No extra difficulty or RNG.

Reuse the ordinary source/digest-only shop offer/ACK/commit engine through a narrow
codec injection retaining its default behavior. Separate OTS2 controls are fixed
96 bytes and decision one only. Backend prepare is explicit; only host UI Start
proposes. An authenticated first offer may prepare a slower guest's local
candidate after its own entry receipts complete. Validate local candidate and
context before every receive/result; duplicates are idempotent, deadlines and
send failure fail closed, and source changes revoke held results. No packets
open scenes or manufacture missing receipts. Reset on stop/replacement.

Android session polling queues the current held entry owner with backend/scene/
generation guards, opens the host's existing menu or guest lobby once, routes
existing Options and Start through this new source, and holds the matched choice
in the lobby. Preserve older restored-return and ordinary campaign menu paths.
Keep the post-shop story/native preparation/load/adoption for subsequent work.

Test native default routing and retained explicit inputs (including death), map
and no-map targets, menu cash/equipment/music, original Options/Start navigation,
source/receipt/domain/context tampering, peer send barriers, slow guest, timeout,
source loss and stale/replaced deferred scenes. Use controlled eligible sources
where a full run is not earned, real ENet/menu/native parser, isolated APPDATA,
relevant restored/ordinary shop and startup regressions, formatter/linter/diff.
No phone/internet/package handover; no native gameplay policy changes. Commit
authorization was spent on `e692641`; this increment remains uncommitted.

### Restored next-episode shop / Start evidence (2026-12-04)

Implemented the preceding scope. `network_mini_game_episode_shop.gd` derives a
menu only from the validated restored reward/prerequisite and a completed shop
entry ledger. It checks exact source/ending/campaign identities, saved settings
with only the agreed episode/seed/reward changes, history, carry and explicit
script inputs. The original entry/music/story-receipt validators are reused.
The complete raw equipment and cash strings are copied into the existing menu
data path; no live equipment or Game/profile mutation occurs.

Default Start invokes the native campaign parser with the last map target or
section plus one, retaining exact alive/death and cube inputs, initial difficulty,
rewarded ship, two-player/action and timed-zero policy. The held choice preserves
the complete entry and destination scripts, explicit target inputs, settings,
equipment/cash/carry/history and lineage. No ordinary result identity or loader
request is created; unsupported mini-game activation is refused. The target may
retain pending screens/effects for its subsequent owner.

The existing ordinary shop agreement now accepts an injected codec while keeping
OT2S as its default. Restored OTS2 is fixed 96 bytes and decision one only. Host
Start alone proposes; a slower guest can initialize its independent local
candidate from a valid first offer only after its own completed entry receipts.
Local candidate/context checks precede receiving or exposing results; send
barriers, timeout and stop/source-loss failure remain enforced. Duplicate host
intent reuses the candidate and never samples a seed or changes difficulty.

Android session polling queues current entry ownership with backend/scene/
generation guards, then opens the already approved host-operated original Arcade
menu or guest waiting lobby once. The existing Options route and original
target-episode shop music are retained. Original menu fonts/art/navigation and
disabled rows are unchanged. Matched Start results hold both peers in the lobby
with `restored_episode_shop_start_agreed`; the old restored-return choice accessor
returns empty while this new shop is active. Backend packets never open a scene.

**147 executions passed** in `build/restored-episode-shop-complete-report`: 102
restored shop executions (including inherited entry/announcement/return coverage),
36 ordinary shop-agreement executions, five original Arcade/menu/Options
regressions and four startup regressions. Actual process exit is zero with no
errors, failures, skips or orphans. Coverage includes distinct map/no-map native
targets, both native alive/death input cases, exact raw cash/equipment/carry/
settings/history, original menu music/navigation/Start, real ENet with a delayed
guest, send barriers/domain/truncation/mismatched digests, send failure, timeout,
rehashed source changes, missing local receipts, stop/source loss, stale deferred
identity and replaced-scene cleanup. No epoch or simulation runner is allocated
and no simulation advances.

Eligible completed entry/plan/reward authority and shop-script contracts are
explicit fixtures; native default parsing, backend/ENet agreement, production
session polling and original menu are real. The local-driver menu test uses
placeholder Options/lobby scenes; the separate original menu regression exercises
the real Options/lobby flow. This is not an earned full-campaign or phone claim.

Formatter/linter passed for all seven changed/new GDScript files; diff whitespace
checks passed. Godot used absolute isolated APPDATA profiles under `build/`.
Initial discovery needed an explicit Dictionary return and a test score-helper
constant. A test model name collided with an inherited ordinary model constant;
its distinct name now selects the restored builder. The dummy UI lobby's polling
was disabled because the backend owns the real ENet connection. Later assertions
were corrected to compare the distinct map target and expect the safe lobby
transition after scene replacement. No gameplay behavior was changed to satisfy
these fixture corrections.

No Rust/native mechanics, gameplay RNG, profile/autosave write, live reward
application, epoch/runner adoption, phone/internet or exported-package handover
was added. Next is receipt-gated post-shop story ownership, followed by independent
native preparation/load agreement/adoption. New work remains uncommitted after
`e692641`.

### Restored post-shop story plan before implementation (2026-12-04)

Restored shop/Start is pushed as `0667521`. Add a separate receipt-gated restored
post-shop ledger and reuse the already approved original shared story screens,
host advance, both final fades. This increment stops at held destination data;
independent target native preparation/load/adoption remains subsequent work. No
new screen design, gameplay rule, reward application, ordinary result identity,
loader request, profile write, epoch allocation or simulation advance.

Derive from the independently agreed restored Start and its exact completed entry
ledger. Validate seals/domains and source entry/plan/prerequisite/campaign/reward,
settings/equipment/cash/carry/history/script-input linkage. Preserve the complete
destination script and all source/target data. Use original story/music accounting;
block unsupported ending/title/eof/nested shop, mini-game, autosave and unaccounted
map/music effects. Direct supported levels hold with an empty request; pending
screens require their exact both-finish receipt before holding the level route.

Reuse the existing entry-story owner-operation hooks and injected page-connection
codec with a distinct OTT2 fixed 72-byte domain, decision one. Backend methods
revalidate the current Start and entry owners, freeze initial context/background,
and retain only one exact first-page readiness packet before the guest prepares
its own cleared original background. Use the existing bounded render timeout,
idempotent exact duplicates, conflicting/background/context/source failure and
page-ready/host-advance/both-finish barriers. Derive initial cosmetic context from
the completed entry-story receipt if present, otherwise the retained prior
context; do not overwrite earlier ownership context. Keep final context in the
new receipt for its later consumer. Packets never create scenes or fill missing
local prerequisites. Stop clears receipts and pending controls.

Android session polling queues matched Start only from its owned waiting lobby,
checks backend/scene/generation identity and opens the original shared story once
when needed. Both final fades seal a copied revalidated held destination; without
screens seal the direct/blocked route without a new scene. Source/scene loss,
stale callbacks or missing receipts cannot activate or complete a destination.
Retain source shop/Start checkpoints for independent later loading validation.

Test native destination preservation plus explicit synthetic multi-page story
contracts with real page agreement/ENet/original view, staggered guest readiness,
host-only advance, both fades, inherited cosmetic context, no-story and blocked
routes, wrong source/domain/context/background, early duplicates/conflicts/
timeouts and deferred scene identity. Run restored and ordinary post-shop/story
and startup regressions, formatter/linter/diff under isolated APPDATA. Label
controlled completion authority honestly; no earned full campaign, physical
phone/internet or exported-package claim. The commit authorization was spent on
`0667521`; new work remains uncommitted.

### Restored post-shop story evidence (2026-12-04)

Implemented the preceding scope. `network_mini_game_episode_after_shop.gd` binds
its held destination to the sealed restored Start and completed entry ledger,
checking their domains/source links, settings/carry/history, raw equipment/cash
and chosen script inputs. The backend independently revalidates Start against
its current native candidate and original entry receipts. Full destination and
lineage data survive the ledger; `request` remains empty even for a supported
level. Original story/music accounting is reused. Autosave, mini-game, unaccounted
map/music, nested shops and unsupported ending/title/eof stops remain blocked;
this ledger does not silently discard those effects or authorize a loader.

The restored post-shop owner reuses the existing generic entry-story operation
hooks and original story renderer. Its backend uses the existing injectable page
connection with separate OTT2 fixed-size controls, decision-one context checks,
a single bounded early first-page readiness packet, duplicate/conflict handling
and exact locally prepared background/context. No additional ordinary view or
connection changes were necessary. Initial cosmetic context comes from the
completed entry-story receipt when present; prior story ownership is unchanged,
and the new final context remains in its receipt for the later consumer.

Android polling queues only an owned matched Start in the waiting lobby, validates
backend/current-scene/generation identity and opens the approved original shared
story once. Host advance requires both ready peers, and both final fades precede
`restored_episode_after_shop_agreed`. No-story destinations seal directly without
another scene. Session and backend accessors return copied, currently revalidated
held data; stop, changed prerequisites, early control conflicts/timeouts and scene
replacement cannot produce or retain destination authority. Source shop/Start
checkpoints remain available for later independent loading validation.

**149 executions passed** in `build/restored-post-shop-final-report`: 108 restored
post-shop executions (including inherited restored shop/entry/announcement/return
coverage), 37 ordinary post-shop/entry regressions and four startup regressions.
Actual process exit is zero with no errors, failures, skips or orphans. Tests
cover real matched Start agreement and ENet, retained native destinations, explicit
multi-page script fixtures, inherited warning context, late guest readiness,
host-only advance, automatic context pages, both fades, no-story/blocked routes,
rehashed source changes, separate/truncated controls, early duplicate/conflict/
timeout/background/source failures, missing matched Start and stale/replaced
scene callbacks. The ordinary receipt-gated native load-manifest regression also
passes. No new epoch or simulation runner is allocated and no simulation advances.

Eligible prior episode completion/plan authority and added post-shop story pages
are controlled contracts, not an earned full campaign. Default native destination
parsing, actual Start agreement, page connection, original presentation and
production session polling are exercised. The earlier shop test now accepts the
new post-shop held state after a no-story destination; its previous Start-only
expectation was the sole failing assertion in the first run. No production
behavior was changed to accommodate that expectation.

Formatter/linter passed for all eight changed/new GDScript files. Resource paths
and diff whitespace checks passed. Godot used an absolute isolated APPDATA profile
under `build/`. No Rust/native mechanics, gameplay RNG, profile/autosave write,
live reward application, epoch/runner adoption, phone/internet or exported-package
handover was added. Next is source-bound target preparation and load agreement,
then atomic native adoption through the original player entry/readiness barrier.
New work remains uncommitted after `0667521`.

### Restored target preparation / load agreement plan before implementation (2026-12-04)

Post-shop story ownership is pushed as `eec0eef`. Add explicit backend target
preparation and digest-only load agreement for both completed direct entry and
completed post-shop level destinations. Stop at held preparation/receipt data;
no automatic session loading screen, runner/observer/history adoption, fresh
epoch, tick, profile write or live reward application in this increment.

Build a separate restored load manifest/request, never invent ordinary result or
source-core identities. Bind the current restored prerequisite/reward/plan,
announcement/entry/Start/post-shop receipt lineage, exact saved settings/carry/
raw equipment/cash/history, chosen explicit script inputs and all accounted
scripts. Require supported level destinations and exact both-finish story
receipts; reject pending/blocked effects, mini-games, autosave, maps or unaccounted
music. Preserve full source/target script data and final cosmetic context. Use the
agreed seed/difficulty without additional RNG/difficulty calculation.

Anchor preparation to the retained source preparation's current content/build
identity and configuration digest, plus the independently revalidated restored
source owners. The discarded temporary mini-game/old campaign native is not a
source-core claim for the saved-state continuation. Add a detached preparation
subclass using the existing capture/content validation and approved native
`prepare_network_continuation` path unchanged. Independently recapture the target
episode and compare native/client/engine identities, attach the exact mods,
prepare at tick zero with configuration/carry/bonus, retain the source lifetime,
and verify both source and target content/preview/request on diagnostic access.
No native mechanics or loader policy change; earlier scoped carry/difficulty
approval applies to this same supported configuration path.

Expose explicit manifest/prepare/diagnostic/discard/offer/receipt APIs. Reuse the
existing five-message target-load comparison via injected OTL2 fixed 96-byte
codec, decision one. A first authenticated host offer may create only a locally
verified pending preparation, never a scene/epoch/runner. Compare full manifest
and independently derived diagnostic digests; enforce sends, deadlines and
idempotent duplicates. Source/target drift, identity/config/native state changes,
conflicts/send failure/stop revoke pending receipts and free target resources.
Retain no authority after a source verification check closes the backend.

Test strict manifests, direct and post-shop receipt gates, exact native pending
configuration/carry/bonus diagnostics and source isolation, independent target
content, duplicate preparation/discard, real ENet load agreement with delayed
guest, malformed/premature controls, domain/source/target mismatches, timeout/send
failure and cleanup. Native/content sources are real; prior completion authority
may be explicitly controlled, never described as an earned full run. Run relevant
ordinary preparation/agreement and startup regressions plus formatter/linter/
resource paths/diff with isolated APPDATA. No frontend change, physical phones,
internet or exported-package handover. Commit authorization was spent on
`eec0eef`; new work remains uncommitted.

### Restored target preparation / load agreement implementation (2026-12-04)

Implemented the preceding scope. `network_mini_game_episode_load.gd` builds a
separate manifest/request from current restored prerequisite/reward/plan and
completed direct-entry or matched-Start/post-shop ledgers. It checks exact saved
settings, carry, equipment/cash, initial/repeated history and script inputs,
retains receipt/script lineage and final presentation context, and rejects
pending/blocked effects. Its strict data grammar has no ordinary source-result
or source-core identities; a valid sealed manifest alone is not earned ownership.

`network_mini_game_episode_preparation.gd` retains the actual source preparation
and checks its content/build identity and configuration digest. It independently
captures the target episode with the same mod directories/enabled selection,
checks native/client/engine equivalence, then uses the unchanged approved
continuation capture/content/`prepare_network_continuation` path. Configuration,
carry and bonus are explicit, with the previously agreed seed and difficulty.
The target remains a detached tick-zero native; it never replaces the source
preview or allocates a runner. Diagnostics recheck manifest/request/configuration/
entry, source ownership/content/configuration, target identity/content and native
state. Drift or discard frees the target; the backend also rejects replacement
of the source preparation object even if its data identity matches.

Explicit backend manifest/prepare/diagnostic/discard/offer/receipt APIs bind that
pending target to the independently revalidated restored owners. OTL2 is a distinct
fixed-size 96-byte, decision-one codec injected into the existing five-message
agreement. A guest first offer can prepare only its own locally valid target;
missing story/Start receipts cannot be supplied by a packet. Matching manifest
and diagnostic digests and required sends produce held receipt data, including
a proposed next epoch; the actual epoch/runner/history/observer is unchanged.

Preparation and packet handlers reuse a verified snapshot only within the same
synchronous operation, with no yield or scene/profile/native mutation between
validation and sending the pure agreement message. This removes redundant full
lineage checks from nested prepare/settle calls; checks remain fresh across calls,
packets, and all public receipt/diagnostic accesses. The original 30-second
agreement deadline remains unchanged. An initial real ENet test closed during
repeated verification; after removing those synchronous duplicates it passes
with the original timeout. No across-frame cached authority was introduced.

The new tests use actual captured source/target content and native nodes,
independently prepared native equality and real ENet, with explicitly controlled
prior completion authority and optional story scripts. A retained source preview
can still be returned by the existing view accessor; tests verify that it remains
the same source and that the pending target is never exposed there. The first
assertion incorrectly expected no source preview and was corrected without
changing that production behavior. No full naturally earned campaign or phone
performance is claimed. No frontend/session automatic loading, Rust/native
mechanics, gameplay RNG, live reward application, profile write or native
adoption was added. Automatic loading/adoption through the original player
entry/readiness barrier is the next dependency. New work remains uncommitted
following `eec0eef`.

Validation for restored target preparation/load agreement:

- **206 executions passed** in `build/restored-load-final-report`: 115 restored
  load/earlier-owner executions, 42 ordinary preparation executions, 45 ordinary
  load-connection/preparation executions and four startup regressions. Inherited
  cases overlap; these are execution counts, not unique coverage. Actual process
  exit is zero, with no errors, failures, skips or orphans.
- New coverage includes strict manifest/direct-entry grammar; exact source and
  target content/configuration; independently prepared pristine native equality;
  retained source isolation; duplicate preparation/discard; real ENet five-message
  agreement and held receipts; target stepping/configuration/build identity drift;
  source preparation replacement and saved-source loss; missing/both-finish story
  gates; protocol domain/truncation/state mismatch; send failure, timeout and
  premature offers. Pending targets are freed on revocation and actual epoch,
  runner/view source and history/observer ownership are not adopted.
- Ordinary regressions verify source-core protection, changed enabled content,
  native state drift, real peer mismatch/timeout and default-codec behavior.
  Source/native nodes are real; earlier restored completion/plan authority and
  optional presentation scripts remain explicitly controlled fixtures.
- Formatter/linter passed for all six changed/new GDScript files. Resource-path
  and diff whitespace checks passed. Godot used absolute isolated APPDATA profiles
  under `build/`; no normal user profile, physical phones, internet bootstrap or
  exported-package handover was involved.

The first real ENet run failed during nested verification. The final implementation
retains fresh checks at operation/receipt boundaries and reuses checks solely
within a synchronous handler; the original production deadline is unchanged.
The test's bounded wait allows native preparation/verification overhead without
changing that deadline. Final passing runs include all new cases and regressions,
with no ignored tests. No new commit is authorized for this work after `eec0eef`.

### Restored explicit native adoption plan before implementation (2026-12-07)

Target preparation/load agreement is pushed as `dbd5716`. Implement explicit
backend adoption through the existing fresh-runner and two-view readiness rules;
automatic Android scene routing remains the following increment. No new frontend
presentation or native mechanics. Reuse the approved continuation activation,
original two-player view/fade/Ready behavior and saved carry/difficulty policy.

Require the current restored load receipt, exact pending target/manifest/source
preparation, tick-zero diagnostic and no live view borrows. Validate the separate
restored request with a narrow runner entry method that invokes the existing
continuation activation implementation unchanged; do not forge ordinary result
identities. Prepare a new pause controller, campaign cursor and fresh episode
observer against that same target before mutation. Recheck receipt, pending
ownership and source lineage, then atomically replace runner/preparation/context/
request/history/observer. Release old source native only after views detach;
consume the pending target without freeing it through mini-game cleanup. Clear
retired mini-game/input/progression owners and old completion/story state.

Retain source-independent target verification after adoption: source lifetime
checks apply to pending preparation only, and must be explicitly detached after
consumption, otherwise clearing the old source would invalidate the new context.
Use the new active request/presentation/history for future continuation and
observer accounting. Preserve pending notifications. No reapplication of profile
or reward hooks and no RNG draw/tick during adoption. Duplicate adoption refuses.

Stage only an exact peer Ready for the agreed future epoch/configuration while
the other phone has adopted first; reject tick/sequence/digest/context drift.
After adoption ticks remain held until both original views report Ready. Test
real native pending targets/receipt/runner/observer, staggered adoption with view
borrows, early Ready, identical ticks, source/target drift and cleanup, plus
ordinary adoption and runner regressions. Prior completion authority may be an
explicit fixture; never claim an earned full campaign. Use isolated APPDATA and
formatter/linter/resource/diff checks. No phone/internet/package handover. Commit
authorization was spent on `dbd5716`; new work stays uncommitted.

### Restored explicit native adoption evidence (2026-12-07)

Implemented the preceding backend scope. `adopt_restored_episode` requires the
current load receipt and unchanged pending target/manifest, removes expired weak
view borrows and refuses any live borrow. It constructs the runner, pause
controller, campaign cursor and fresh native episode observer before the final
receipt/source check. The runner's separate restored-request grammar delegates
to the unchanged continuation activation; no ordinary result identity is forged.

A successful consume detaches pending-source dependencies before the old source
is released. The pending native is removed from cleanup ownership before clearing
mini-game/input/progression state, then becomes the active preparation/runner with
the agreed epoch/request/history and final presentation context. Completion and
continuation owners reset; pending notifications survive. No profile/reward hook
or gameplay RNG/tick is invoked during the swap. Repeated adoption refuses.

Consumed preparations retain ordinary content/preview verification and future
continuation behavior. Pending diagnostic/consume/re-prepare operations refuse
without freeing the active native. The final re-prepare test supplies the other
peer's still-valid source and original manifest, proving the consumption guard
rather than relying on an already-cleared source to reject the call.

Exact future Ready can stage against the completed restored load receipt and
pending configuration before the slower peer adopts. Its branch precedes older
mini-game Ready routing, since those retained owners may still exist. Wrong tick,
sequence, configuration or context cannot stage Ready. The actual runner remains
at tick zero until both views are ready; new inputs use the fresh epoch/buffer.

**11 focused test executions passed** in `build/restored-adoption-final-report`:
two restored native adoption cases, three ordinary adoption regressions and six
runner cases, including native/direct-reference equality under delayed,
duplicated and reordered delivery. Actual process exit is zero with no errors,
failures, skips or orphans. Inherited load/preparation suites were explicitly
excluded from this final focused run; their broad source coverage was completed
in the preceding increment. An earlier expanded run was stopped after the new
adoption cases passed, to add the consumed re-prepare guard instead of repeating
all inherited load cases. It is not counted as a completed passing run.

The restored cases cover detached-view refusal, staggered adoption, retained
early Ready, source lifetime, duplicate refusal, fresh observer/history/context,
notification retention, no ticks/input before both Ready views, 20 identical peer
ticks, changed target rejection and invalid future Ready cleanup. Prior earned
completion/plan authority is an explicit fixture; target/source native nodes,
load receipt agreement, adoption, readiness, observer and ticks are real. This
is not an earned complete campaign or a rendered two-phone journey.

Formatter/linter passed for all five changed/new GDScript files. Resource paths
and diff whitespace checks passed. Tests used absolute isolated APPDATA under
`build/`. Initial discovery required an explicit Node type in the test fixture;
that was corrected before the passing runs. No Rust/native mechanics, artwork,
scene routing, profile write, phone/internet or package handover was changed.
Automatic Android scene orchestration through the original player entry/fade/
Ready barrier remains the next step. Changes remain uncommitted after `dbd5716`.

### Restored automatic Android player handoff plan before implementation (2026-12-07)

Explicit adoption is pushed as `30dbc72`. Wire completed direct-entry and post-shop
level checkpoints into automatic Android load agreement/adoption and the already
approved original full two-player view, entry fade and both-view Ready barrier.
Reuse the current completed original story/announcement or waiting lobby while
loading; no new screen, overlay, artwork, menu or input layout is introduced.

Queue only a current held level route, using backend/current-owner/generation
identity guards. The deferred transaction verifies receipt-gated manifest before
starting. Host offers once; guest can prepare its local target from the matching
offer. While waiting use only a non-authoritative agreement-complete hint, keeping
expensive manifest/native revalidation at offer, final receipt and adoption
boundaries instead of every presentation frame. No hint alone authorizes action.
Validate current scene/session and bounded elapsed time throughout the wait.

Once matching receipt and manifest are verified, release the completed source
owner, detach old native view borrows and call the tested atomic adoption API.
Bind the existing player through `_prepare_player`, preserving original entry
fade, full HUD, assigned controls, local tick pacing and readiness gating. Clear
retired restored checkpoints/owners/queues without stopping the newly adopted
backend; otherwise the old mini-game return branch would close the new player.
Preserve new backend history/observer/notifications and session rate ownership.
Failed preparation/adoption/bind, disconnect, focus loss, stale callback, replaced
scene or changed source must stop safely and return to the existing lobby.

Test production session polling and original player presentation for direct and
post-shop routes with real source/target native nodes, peer agreement, adoption,
fades/Ready and matching presented ticks. Prior completion authority remains an
explicit fixture, not an earned campaign. Cover incomplete/blocked checkpoints,
Android scope, stale backend/scene/generation, failure and cleanup; run focused
ordinary scene/adoption/runner regressions as appropriate. Use isolated APPDATA,
formatter/linter/resource/diff checks. No native mechanics/profile changes,
physical phones, internet or exported-package handover. Commit authorization was
spent on `30dbc72`; new changes remain uncommitted.

### Restored automatic Android player handoff implementation (2026-12-07)

Implemented the preceding scope. Production session polling now queues a current
completed direct-entry or post-shop level checkpoint with backend/scene/generation
checks. The deferred boundary validates the receipt-gated manifest, retains the
completed original screen/lobby and starts a bounded load wait. Host offers once;
the guest can prepare from the valid peer offer. A cheap agreement-complete hint
only schedules final manifest, receipt and checkpoint verification; it grants no
adoption permission. The session wait is bounded at 120 seconds while the
existing backend agreement deadline remains unchanged.

After final verification the session releases the completed owner, detaches old
player input/views and calls the tested atomic adoption API. `_prepare_player`
binds the existing original full two-player HUD, assigned controls, entry fade
and local tick pacing. Retired restored progress/checkpoints/queues clear without
stopping the adopted backend, including the mini-game return checkpoint that
would otherwise route the next frame back into retired ownership. Both new views
still must finish entry and report Ready before input/ticks are admitted.

Restored cleanup was extracted from `stop` into a shared owner-release/reset
helper. Backend-change callbacks never drive adoption reentrantly; frame polling
owns the wait/transition. Disconnect, source drift, timeout, stale deferred
identity, scene replacement and failed player binding stop and return to the
existing lobby. The original waiting frame, player presentation and failure
presentation are reused without new UI assets, controls or overlay.

The test fixture's earlier completed-layer sessions explicitly hold at their
layer boundary unless player handoff is enabled; production has no such feature
flag. New tests enable real production polling and original player rendering with
real source/target native nodes, load agreement and adoption; only prior episode
completion/plan/checkpoint authority is controlled. Direct and post-shop routes
both present ten matching peer ticks after the original entry/readiness barrier.
This is not a naturally earned complete campaign or a physical two-phone claim.

Initial discovery found a helper name collision with an inherited fixture; its
name was made specific. Review caught the loading driver in the change callback
rather than the frame loop; it was moved before final tests to avoid reentrant
adoption. A failure fixture then dereferenced an already-freed backend after the
session correctly stopped, causing a native Godot crash. It now checks object
validity instead; production behavior was unchanged for that fixture correction.
The earlier interrupted/crashed runs are not counted as passing validation.

No Rust/native mechanics, gameplay RNG, profile writes, new artwork or package
handover were introduced. Physical phones and internet bootstrap remain pending;
remaining same-episode mini-game restored return loading is the next route to
complete. New changes remain uncommitted after `30dbc72`.

Validation: **seven focused scene executions passed** in
`build/restored-scene-verified-report`: four restored cases and three ordinary
scene regressions. Actual process exit is zero, with no errors, failures, skips
or orphans. Inherited backend/preparation/adoption cases were explicitly excluded
from this scene-focused run; those have their preceding increment evidence.
The restored cases cover direct and post-shop original player binding, original
entry fades, Ready/input gating, ten presented matching ticks, Android-only scope,
incomplete checkpoint and stale generation/backend refusal, replaced current
scene, bounded wait timeout, failed player binding, freed backend/native cleanup
and return to the lobby. Ordinary scene cases also cover focus loss, source
changes and failed transitions through the unchanged default flow.

Formatter/linter passed for all four changed/new GDScript files. Resource paths
and diff whitespace checks passed. Tests used absolute isolated APPDATA profiles
under `build/`; no normal user profile, physical device, internet or exported
package was involved. Automatic restored next-episode handoff is source-tested;
same-episode restored return loading and end-to-end physical/internet validation
remain outstanding. No additional commit is authorized after `30dbc72`.


### Same-episode restored return loading plan (2026-12-07)

Automatic cross-episode handoff is committed/pushed as `ce77a8d`. The remaining
same-episode path starts with an applied saved mini-game campaign and a held
OT2K original shop Start checkpoint. It must not impersonate an ordinary level
result or use the cross-episode loader's fresh observer reset.

Implement in bounded increments: (1) a detached native-rederived route ledger
binding the saved state, menu, complete Start choice and structural agreement
receipt; admit only a plain supported level destination, preserving saved seed,
cash/equipment/carry/history and explicit script inputs, with no epoch or native
allocation. Reject story/music/save/mini-game effects until an owned receipt flow
exists. A structural receipt is not live authority: callers must independently
revalidate the current backend checkpoint. (2) Capture independently owned target
content/native preparation and compare complete diagnostics through a separate
wire domain, binding the retained source content/configuration and ledger.
(3) Adopt atomically only after agreement and released view borrows, retain the
existing episode observer/history, begin its next level as ordinary continuation
does, and retire old mini-game controls. Investigate observer lifecycle and saved
checkpoint semantics before that mutation; ask for express approval if mechanics
equivalence remains uncertain. (4) Route the Android session into the already
approved original player/HUD, fade and both-Ready barrier, with generation/scene
checks, bounded waiting and safe lobby cleanup. Reuse original waiting screens;
no new presentation is designed here.

First increment tests native script rederivation, exact saved-value retention,
independent returned data, RNG nonconsumption and changed/missing checkpoint,
receipt, source and unsupported destination rejection. Later increments require
real-native preparation, peer comparison/adoption, observer/tick and original
scene regressions. All tests use isolated absolute APPDATA. No profile writes,
physical/internet claim or package handover. The commit authorization was spent
on `ce77a8d`; subsequent work remains uncommitted.


### Restored destination ledger and native audit (2026-12-07)

Implemented the first detached increment in `network_mini_game_destination.gd`.
It rederives the original default Start from the saved campaign with the native
parser, matches the complete held choice, validates the sealed OT2K receipt
shape/menu/choice binding, and returns owned copies of exact saved values,
script and history. It neither allocates an epoch/native runner nor grants load
or observer-reset authority. Its receipt check is structural; subsequent backend
integration must compare the current live checkpoint independently.

Investigation corrected the preceding plan's assumption: all three shipped
returned shops (episode/section 1/40, 4/44 and 4/39) reach `episode_end` via their
original default map destination. The test covers each dead-player return and
also an alive abandoned return. Complete ending screens/music remain in the
ledger with `effects_pending = true`; they are not discarded or treated as a
level. The initial plain-level-only builder was broadened into a destination
ledger after this native evidence. Live restoration/loading is not implemented
by this increment. Optional map selection may expose level targets, so future
work should audit those targets and direct successful mini-game returns before
building a loader for a route that the default shop does not take. Existing
ending ownership remains unchanged.

Validation: `build/restored-destination-verified-report` has **11 focused test
executions**, actual Godot exit zero, no errors/failures/skips/orphans: three new
destination cases and four shop regressions inherited into the new suite and
also run explicitly. Deeper ancestors were excluded. Tests cover native default
ending routes, exact retained values and independent copies, no Godot RNG draw,
missing/resealed wrong choices/receipt bindings, malformed epoch/extra fields
and changed source. Receipts are detached fixtures, not earned network receipts.
An initial inferred-type compile error and incorrect test assumptions about a
level destination were corrected before the passing run; earlier runs are not
passing evidence. Formatter/linter/resource/diff checks pass. Isolated APPDATA
was used; no physical phones, internet or package handover. New work is uncommitted
after `ce77a8d`.


### Optional-map and successful-return audit plan (2026-12-07)

Destination ledger is pushed as `40e761c`. Before adding any loader, enumerate
every native map pair in the three restored shops for death and abandonment,
and independently run each section with the retained original script inputs.
Do not alter the chosen map, expose new UI, synthesize an OT2K receipt, or
activate a target. Audit each alive non-abandoned mini-game return through the
existing owned return policy, recording stop, section, screens/music/autosave
and whether another mini-game is encountered. Verify saved values and RNG
remain unchanged. Use native scripts plus the existing controlled terminal
fixtures; these tests are route coverage, not earned flights. Record concrete
results and choose the next implementation from actual reachable destinations.
Run focused audit/return regressions in isolated APPDATA and formatter/linter,
resource and whitespace checks. No native mechanics, profile or frontend edits;
no package handover. New work remains uncommitted after `40e761c`.


### Optional-map and successful-return audit evidence (2026-12-07)

Implemented `network_mini_game_route_audit_test.gd`, using native script reads
and controlled terminal fixtures, with no production or frontend change.

| Returned shop | Original map pairs (label, section) | Replay target | Default destination |
|---|---|---|---|
| Episode 1 section 40 | (5,41), (21,26) | Mini-game level file 18, next section 26 | Episode end section 26 |
| Episode 4 section 44 | (5,45), (21,42) | Mini-game level file 18, next section 43 | Episode end section 42 |
| Episode 4 section 39 | (5,40), (21,42) | Mini-game level file 17, next section 41 | Episode end section 42 |

All six map targets were independently read for death and abandonment (12
reads). First choices are explicitly mini-games, never ordinary flight; second
choices are endings retaining original effects. No ordinary level loader is
needed for these shipped map choices. Selecting the first choice would require
a fresh mini-game checkpoint/entry/peer agreement using the restored campaign,
not reuse of the completed mini-game's terminal or handoff receipt. This audit
does not implement selection or grant replay authority.

The only supported alive/non-abandoned restore completion is TIME WAR at episode
4 section 40, as explicitly restricted by the existing restore policy. It runs
section 41 with terminal cube count and alive=true, reaches episode-end section
43, and retains ten screens and music indices [36,7]. Both Galaga-style live
completion fixtures are rejected with `unsupported_mini_game_completion`; no
new terminal semantics are inferred for them. Saved cash/carry/history remain
unchanged. These are structural terminal fixtures, not naturally earned wins.

Next implementation: establish a detached restored-shop replay intent bound to
an explicitly selected native map pair and the applied saved campaign, then
compare/own a fresh checkpoint/entry before any existing mini-game preparation
or handoff is reused. Audit checkpoint capture's dependency on native terminal
stats first: retained saved values must be used without reviving the completed
runner or borrowing its mini-game earnings. A subsequent original map-selection
screen still requires the repository's frontend design choice before UI work.
The previously proposed ordinary same-episode loader is deferred because none
of these audited routes needs it; custom content is outside this route evidence.

Validation: **14 focused executions passed**, actual Godot exit zero, no errors,
failures, skips or orphans, in `build/mini-route-audit-final-report`: two new audit
cases plus six inherited return cases, and those six return regressions explicitly
run again. Deeper ancestors were excluded. Exact map pairs, target classification,
TIME WAR ending/effects, saved values and RNG nonconsumption are asserted.
Initial discovery corrected an unavailable assertion helper and the assumption
that all three live terminal fixtures were supported; failed runs are not counted.
Formatter/linter/resource/whitespace checks pass. Absolute isolated APPDATA was
used. No physical devices, internet, profile writes or package handover. New work
remains uncommitted after `40e761c`.


### Detached restored replay intent plan (2026-12-07)

Route audit is pushed as `50a5b6f`. Existing CampaignCheckpoint.capture derives
its stats and provenance from an ordinary cursor/result agreement, and Entry
requires that checkpoint and cursor. A restored shop has the approved applied
saved campaign, not a new ordinary result. Do not fabricate a result/core or
reuse completed mini-game checkpoint/terminal authority to satisfy those APIs.

Add a separate detached replay intent owner. Validate the current sealed applied
saved state and exact original restored menu, require an explicit in-range native
map-pair index, and independently parse its target using retained script inputs
with only section changed. Reuse the existing mini-game script grammar; reject
ordinary levels/endings, unsupported effects, unknown indices and changed menus.
Seal a distinct domain descriptor retaining the complete saved campaign, menu
identity, selected label/section/index, exact native script and inputs. It grants
no checkpoint, epoch, peer receipt, native preparation, save or activation rights.
Do not alter existing default Start, UI or restore behavior. Preserve all saved
equipment/cash/carry/history and never draw a seed or borrow temporary earnings.

Test all three native map choices under death/abandonment, exact script comparison,
source/copy isolation and RNG nonconsumption; reject end/default choice, arbitrary
index, malformed/changed menu and state, and poison conflicting recapture while
allowing idempotence. Run focused existing entry/checkpoint regressions as needed
with isolated APPDATA plus formatting/lint/resource/whitespace checks. Future work
must compare the replay intent and establish a distinct fresh saved-checkpoint
owner before preparation/adoption; any uncertain gameplay adaptation or new UI
still needs the repository's express approval/design process. This increment is
backend-only, no profile writes or device/package claims, and remains uncommitted.


### Detached restored replay intent implementation (2026-12-07)

Implemented `network_mini_game_replay.gd` and its native tests. The owner validates
the sealed applied saved state through the existing restored shop/menu derivation,
requires the exact menu and an explicit native pair index, then re-parses the
selected section with retained original script inputs. The existing mini-game
entry grammar validates the native target; unaccounted screens/music are rejected.
A distinct `restored_mini_game_replay_intent` descriptor retains the complete saved
campaign, menu digest, selection index/label/section, script inputs and native
script. Returned data is deeply copied, repeated identical capture is idempotent,
and conflicting/invalid recapture poisons the owner. No seed draw, disk write,
native runner, epoch or peer receipt is created. Default Start and live menus
are unchanged. This does not make the existing ordinary checkpoint API applicable
or authorize a replay; live saved-state provenance must still be revalidated.

Validation: **32 focused executions passed**, actual Godot process exit zero,
no errors/failures/skips/orphans, in `build/restored-replay-report`. This includes
the two new cases, entry/checkpoint cases inherited into the new suite and
explicit entry/checkpoint regressions; deeper fixture ancestors were excluded.
Six native replay captures cover all three mini-games under death/abandonment,
exact scripts and complete saved campaigns, retained inputs, RNG nonconsumption,
copy isolation and idempotence. Rejection cases cover invalid indices, ending
selection, changed menu and conflicting resealed source. Formatter/linter,
resource paths and whitespace checks pass. Absolute isolated APPDATA was used;
controlled terminal fixtures are not earned replay/network authority. No physical
phones, internet, APK or exported-package handover.

Next: independently compare the new intent on both peers and bind a fresh retained
saved-checkpoint owner to that receipt and the current applied campaign. Preserve
its distinct provenance rather than fabricating ordinary result stats. Only then
adapt preparation/handoff/return to consume the new owner, with original saved
values and no reuse of old terminal receipts. Original map-selection UI remains
pending its frontend design choice. New work remains uncommitted after `50a5b6f`.


### Restored replay peer comparison/checkpoint plan (2026-12-07)

Replay intent is pushed as `c85826d`. Add a detached agreement wrapper with a
separate OTR1 fixed-size digest-only packet domain, reusing the existing five
message comparison engine without changing its ordinary/default codec. Begin
from independently native-derived intent and current saved state/menu. Compare
full intent digest and saved campaign digest; validate session/player/epoch/tick
through the codec and require epoch at least the retained return epoch. Every
offer/receive/send/receipt boundary receives current saved state/menu and checks
against captured values; final receipt independently rederives the native intent.
Expose only a held receipt, removing the generic engine's next_epoch field.
No checkpoint/native/epoch/scene authority follows merely from packet arrival.

Add a distinct retained replay checkpoint owner which accepts the local agreement
object, current saved campaign/menu and its completed receipt, not an arbitrary
receipt dictionary or ordinary result. Capture the full saved campaign and agreed
intent/receipt in a distinct domain. Revalidate on access, deep-copy output,
permit idempotent capture and poison conflicts/source drift. This is retained
in-memory saved-state ownership only: existing ordinary checkpoint/entry APIs
are unchanged, no terminal stats are invented, and no preparation/handoff/return
consumer is adapted in this increment. Later live integration must supply the
actual current backend state/session and retire prior owners explicitly.

Tests use independently native-derived three-game intents and controlled saved
sources, transport packet queues for full handshake, no early checkpoint, matching
peer checkpoints, source drift, mismatches, malformed/cross-domain messages,
duplicate handling, copied data, and no next-epoch/activation permission. Run
focused existing replay/protocol regressions with absolute isolated APPDATA and
format/lint/resource/diff checks. No frontend/mechanics/profile changes, physical
phones/internet or package handover. New work remains uncommitted after c85826d.


### Detached replay agreement and retained checkpoint evidence (2026-12-07)

Implemented `network_mini_game_replay_protocol.gd` (OTR1, 96 bytes),
`network_mini_game_replay_agreement.gd` and
`network_mini_game_replay_checkpoint.gd`. The wrapper derives an independent
native intent, compares its full digest and saved campaign digest through the
existing five-message engine, checks supplied current state/menu at each boundary,
and rederives the native intent before exposing a held receipt. Its receipt
has no next_epoch. The default engine and other packet codecs are unchanged.

The distinct retained checkpoint owner requires a completed local agreement
object, owns the exact campaign/intent/receipt, revalidates on access and rejects
replacement agreement owners, source drift and conflicting captures. It exposes
copied data only, creates no ordinary result/stats and grants no load, native,
epoch, scene or restore authority. Live backend provenance is not inferred from
a matching local dictionary: future integration must supply the actual current
session/saved-state/menu, guard owners/generation and retire prior mini-game
controls. No live backend routing, preparation or consumer adaptation is added.

Validation: **21 focused executions passed**, actual Godot exit zero, no errors,
failures, skips or orphans, in `build/replay-agreement-final-report`. Five new
agreement/checkpoint cases cover independent native intents for all three games,
full queued-transport handshake, identical peer checkpoints, idempotence/copies,
no early receipt/checkpoint or next_epoch, duplicates, changed source/menu,
replacement owner, mismatched intent, older-than-return epoch, cross-domain and
wrong-sender rejection, send failure and timeout. Existing replay and shop cases
were also included (some inherited and repeated explicitly); deeper ancestors
were excluded. Packet queues are controlled transports, not ENet or internet
validation. A discovery compile error from a native-class-shadowing constant was
renamed before passing runs. Formatter/linter/resource/diff checks pass. Absolute
isolated APPDATA was used; no normal profile, physical phones or package handover.

Next: wire detached OTR1 comparison/current-state ownership into the gameplay
backend with explicit replay-selection hooks and held checkpoint access; cover
real ENet routing and stale session/owner cleanup before adapting preparation,
handoff or return to consume the new checkpoint. The original map-selection UI
still needs its separate design choice. New work remains uncommitted after
`c85826d`; no further commit is authorized by that spent direction.


### Backend restored replay routing plan (2026-12-07)

Detached comparison/checkpoint is pushed as `1245a52`. Add explicit gameplay
backend prepare/propose replay hooks and held checkpoint access. Require current
applied campaign and phase-three return provenance, derive the original menu and
native replay intent locally, and bind comparison to current session/pause epoch
and terminal tick. Exclude a concurrently proposed default Start; preparation of
the original menu alone remains allowed. No UI selection is introduced.

Route OTR1 before retired flight input. Ignore valid foreign-session/old-epoch
controls; reject malformed, future/conflicting controls. A slower peer may retain
one exact bounded offer only after local phase-three shop-return ownership; it
must explicitly prepare/select locally before processing it. Never force saved
campaign application or infer a selection from packet arrival. Poll deadlines,
settle outgoing controls, and clear replay flow/checkpoint/early packets with
mini-game ownership on stop/adoption. Final checkpoint access revalidates actual
saved campaign provenance through existing apply/return checks. No native/epoch,
scene, preparation/handoff/restore authority or new input is granted.

Test real ENet with existing native campaign/terminal contract fixtures: explicit
local selection, delayed guest, matching held checkpoints, no input/epoch adoption,
source corruption, conflicting default Start, old/foreign/malformed packets and
cleanup. Run focused detached comparison and original Start regressions with
isolated APPDATA and lint/format/resource/diff checks. No frontend/mechanics or
profile edits, physical/internet claims or package handover. Work remains
uncommitted after the single authorized commit `1245a52`.


### Backend replay routing and ENet evidence (2026-12-07)

Implemented explicit `prepare_restored_replay`, `propose_restored_replay` and
`restored_replay_checkpoint` backend APIs. Local preparation requires the applied
campaign, existing phase-three return/source revalidation and original restored
menu. The native intent is compared against session/pause epoch/terminal tick.
Default Start and replay proposals exclude each other; preparation of the original
menu without a Start proposal remains valid. No menu/scene was changed.

OTR1 is forwarded only as a 96-byte gameplay packet after startup reaches RUNNING,
then decoded/routed before retired flight controls. Valid old/foreign controls
are ignored; malformed, changed/future context and conflicting offers fail closed.
A single bounded early offer can be retained at the phase-three shop return,
without application or inferred local selection; explicit local preparation is
required before it can enter the comparison. Replay deadlines are polled and
owners/selection/early packets clear with mini-game cleanup. Final checkpoint
access revalidates actual saved-source provenance through the existing campaign
apply checks. Receipts remain held: no native, new epoch, input, load or scene
activation follows from the comparison. The existing session has no replay UI.

Validation: **12 focused executions passed**, both actual Godot process exits zero,
no errors/failures/skips/orphans. `build/replay-backend-verified-report` contains
three real ENet cases with actual native mini-game terminal/restoration and
controlled prior campaign/clock boundaries: delayed explicit guest selection,
matching held checkpoints/exact saved state, unchanged epoch/no simulation input,
source corruption, mutual exclusion with default Start, ignored old/foreign
controls, bounded early-offer timeout, malformed packets and owner cleanup.
The retained campaign/route is a fixture, not a naturally earned whole campaign.
`build/replay-backend-regression-report` contains five detached comparison and
four actual startup-connection regressions, including build/content identities.
Deep inherited suites were excluded. Formatter/linter/resource/diff checks pass.
Tests used absolute isolated APPDATA; no normal profile, physical phones,
internet connection or exported-package handover was used.

Initial ENet attempts exposed the missing startup forwarding entry, which rejected
OTR1 before backend routing and freed the backend through normal session cleanup.
The fixture's subsequent unguarded object reads caused repeated errors; those
runs were stopped, forwarding was added and the wait was guarded before the clean
run. No interrupted attempt is counted as passing evidence.

Next: derive replay preparation/input policy from the distinct agreed retained
checkpoint, with target content/native-state ownership and comparison, before
adapting fresh-epoch handoff and terminal restoration consumers. Do not forge an
ordinary checkpoint/result or reuse previous terminal/handoff receipts. Original
map-selection UI remains pending its design choice. New changes remain uncommitted
after `1245a52`.


### Replay native preparation/comparison plan (2026-12-07)

Backend routing is pushed as `6667192`. Add a detached replay preparation owner
using the unchanged native prepare_network_mini_game API. Require a callable
which returns the current backend-owned retained replay checkpoint; revalidate
it at preparation/current/final verification boundaries rather than accepting an
unowned dictionary snapshot. Bind complete checkpoint, original selected script,
saved adjusted difficulty and explicit seed; derive the already approved host
primary/ending and conditional Galaga companion policy in the existing profile
schema, keyed to the replay intent digest. No new input behavior is activated.

Capture independent content from retained source dirs/mods/episode and require
identical content/build identity. Bind retained source configuration and native
diagnostic without inventing an ordinary result. Prepare a fresh native at tick
zero; retain full target diagnostic and preserve source state. Detect checkpoint,
source/content/target drift and release owned native on failure/clear/destruction.
No consume/adopt API is added in this increment.

Compare the complete prepared descriptor and target diagnostic in a separate OTR3
five-message domain, with context exactly bound to replay agreement session,
epoch and tick. Full verification before offer/final receipt, current ownership
checks during exchange; expose held receipt only with no next_epoch. Existing
backend routing/ordinary preparation are unchanged; live OTR3 forwarding and
native adoption are later work.

Tests use real independently prepared source/target natives and agreed replay
checkpoint fixtures for all three games, explicit seeds and approved profiles,
identical peer diagnostics/full receipts, source preservation, failed/missing
checkpoint, changed target/source/seed and cleanup, plus focused prior agreement
regressions. Isolated APPDATA and formatter/linter/resource/diff checks apply.
No native mechanics, profile/frontend changes, flight activation, physical phone,
internet or package handover. New work stays uncommitted after `6667192`.


### Detached replay native preparation/comparison evidence (2026-12-07)

Implemented `network_mini_game_replay_preparation.gd`,
`network_mini_game_replay_load.gd` and its separate OTR3 codec. Preparation uses
an explicit current-checkpoint callback, binds the complete retained checkpoint,
agreement, selected script, saved adjusted difficulty and explicit seed, and
captures independent matching content/build identity. The input profile retains
the approved P1 primary/ending and conditional P2 Galaga companion rules, keyed
to the new replay intent rather than a fabricated ordinary entry.

The unchanged native mini-game API prepares a fresh tick-zero target. The owner
binds source configuration/native diagnostic and target diagnostic; source,
checkpoint, content or target drift invalidates it and releases its native node.
Clear/destruction release owned targets without stepping or freeing the source.
The full prepared descriptor/native diagnostic comparison is bound to the prior
replay agreement's session/epoch/tick, and final verification returns a held
receipt without next_epoch. No consume/adopt, backend OTR3 forwarding, native
runner, scene or new input activation is added. Live callers must provide the
actual backend checkpoint callback and retain its source lifetime.

Validation: **nine focused executions passed**, both actual Godot exits zero,
no errors/failures/skips/orphans. `build/replay-native-final-report` contains four
new cases: independently prepared real source/target natives for all three games,
matching diagnostics and exact approved mode profiles, saved difficulty/alive/cube
inputs, no Godot RNG draw, source preservation and native cleanup; queued-transport
full comparison with no early receipt or next_epoch; missing checkpoint/bad seed,
changed checkpoint/source/target; and mismatched seeds/parent context failing
closed. `build/replay-native-regression-report` contains five existing detached
agreement/checkpoint regressions. Deeper inherited suites were excluded. These
are controlled prior checkpoint/terminal fixtures and queued OTR3 transports,
not earned live replays or ENet OTR3 routing. Earlier three-case native execution
also passed before the explicit seed/context/RNG assertions were added; it is
not added to the final count. Formatter/linter/resource/diff checks pass.
Absolute isolated APPDATA was used; no physical phones, internet, profile writes
or exported-package handover was involved. Rust/native mechanics are unchanged.

Next: integrate preparation ownership and explicit seed input into the gameplay
backend, route bounded OTR3 controls through RUNNING startup, compare independently
owned target natives over real ENet, and expose a held prepared checkpoint. Only
then implement fresh-epoch adoption and adapt terminal restoration to the distinct
replay checkpoint. Original map-selection UI remains pending its design choice.
New work is uncommitted after `6667192`.


### Backend replay native preparation/comparison plan (2026-12-07)

Detached native preparation is now committed. Add explicit backend preparation
and host-offer hooks accepting a caller-supplied seed, with retained source
Preparation and current backend replay-checkpoint callback. Refuse missing replay
agreement, invalid/conflicting seed or owner drift; do not draw a seed. Keep the
native target owned until explicit clear/stop; no consume/adopt is introduced.

Forward only 96-byte OTR3 packets in RUNNING startup and route to a distinct
backend owner. Bind offer/session/epoch/tick to the agreed replay checkpoint.
Stage one bounded exact early offer only after a local replay agreement exists;
require explicit local seed/preparation before consuming it. Neither packet nor
its digest conveys a seed or permits automatic native allocation. Validate full
owner/content/native state at preparation, offer, packet and final receipt
boundaries. Frame polling checks deadlines only, avoiding expensive checkpoint
callback/content revalidation every presentation frame; this hint grants no
permission. Expose a held prepared checkpoint binding replay checkpoint,
preparation and peer receipt. Clear targets/controls on mini-game owner cleanup.

Test independently owned source/target natives and real ENet using existing
native-terminal/return fixtures, delayed local preparation and matching receipts,
no new epoch/input, explicit seed refusal, source/target drift, old/foreign and
malformed controls, early timeout and native cleanup. Run focused detached/native
and startup regressions as appropriate, isolated APPDATA, formatting/lint/resource/
diff checks. No frontend/mechanics/profile changes or physical/internet/package
handover. The one commit direction is spent; new changes remain uncommitted.


### Backend replay prepared-state ownership and ENet evidence (2026-12-07)

Implemented explicit `prepare_restored_replay_level(seed)`, host-only
`propose_restored_replay_load(seed)` and `restored_replay_prepared_checkpoint`.
Targets use the retained source Preparation and actual backend checkpoint callback,
with explicit seed validation and refusal of conflicting seeds. RUNNING startup
forwards only 96-byte OTR3 packets; backend routing binds them to current session,
epoch and terminal tick. A single bounded early offer remains held until local
seed/preparation. No packet selects a seed or allocates a native target.

The backend owns preparation/comparison lifetimes and exposes a held checkpoint
binding replay, full preparation and peer receipt, without next_epoch. Stop/failure
clears targets and early controls. Old/foreign packets are ignored; malformed or
conflicting context fails closed. Original player input, epoch, menus and native
mechanics remain unchanged; flight still cannot activate from these APIs.

ENet testing exposed an unused default-Start comparison timer surviving explicit
replay selection. Selection now retires that unproposed comparison while keeping
the original menu/state. A later trace identified `episode_load_timeout`: full
saved-source validation was repeated inside nominally cheap preparation ownership
checks. Preparation now has separate cheap and full checkpoint providers. The
backend cheap provider checks exact replay owner/flow, saved campaign and menu;
native source/target and content identity checks still bind the owner. Full
backend checkpoint/content validation remains at preparation, offer and final
receipt. Begin binds a current prepared owner without redundantly repeating its
just-completed full verification. Polling checks deadlines only and grants no
permission. Existing 30-second exchange deadlines were not increased.

Final review guarded both providers against synchronous cleanup/reentrancy:
checkpoint comparison uses a retained expected snapshot and checks owner fields
after callbacks, so callback-triggered session cleanup cannot lead to null-source
access or an empty-snapshot match. Separate callback regressions cover this.

Validation: **18 focused executions passed incrementally**, all actual Godot exits
zero, no errors/failures/skips/orphans in their passing reports:

- `build/replay-load-backend-snapshot-report`: two real ENet cases with actual
  native terminal/restoration and independent replay targets. Delayed local guest
  seed/preparation, host-only proposal, matching held receipts, unchanged epoch,
  no flight ticks, source preservation, target drift, conflicting seed refusal,
  old/foreign controls, bounded early timeout, malformed controls and native
  cleanup are covered. Prior campaign/clock authority remains a controlled fixture.
- `build/replay-load-native-regression-report`: five native preparation cases,
  including all three modes, seed/context mismatch, source/target/checkpoint drift
  and a cheap hint unable to bypass final full validation.
- `build/replay-load-stable-regression-report`: five detached replay comparison
  and four startup/actual build-content identity regressions.
- `build/replay-callback-report`: two final callback cleanup regressions after
  the reentrancy guards were added. The preceding suites were not rerun for this
  isolated guard addition; their nominal preparation checks remain prior evidence.

Deep inherited suites were excluded. An initial run was stopped to add a host-only
proposal guard; subsequent timer/timeout/unguarded-wait failures were corrected
and are not counted. The fixture records intentional backend errors in negative
cases; passing reports have zero test errors. Formatter/linter/resource/diff checks
pass for all seven changed/new GDScript files. Tests used absolute isolated APPDATA.
No physical phones, internet path, profile writes or exported-package handover.

Next: implement fresh-epoch replay adoption and terminal restoration consumers
for the distinct retained checkpoint before enabling live map-selection UI. Do
not fabricate ordinary checkpoint/result/entry provenance or reuse retired
mini-game terminal/handoff receipts. The original map-selection UI still needs
its separate frontend design choice. New changes remain uncommitted after
`b00c3c2`.


### Replay terminal/return ownership plan (2026-12-07)

Prepared backend integration is pushed as `ab015d0`. Before granting replay flight
adoption, establish its distinct terminal/return ownership; the ordinary terminal
and restore APIs require an ordinary Entry/Checkpoint and must not be forged.
Add a detached owner taking a current retained replay-checkpoint callback and the
locally owned final native node/presented tick. Use unchanged native stat reads
and the existing terminal stat grammar, verify diagnostic/tick before and after
reads, and seal a replay-domain terminal record bound to replay intent/checkpoint.
The caller must later bind actual prepared/handoff/native ownership and agree the
terminal; this local capture alone grants no network or restoration authority.

Derive the approved held return policy from the complete retained campaign.
Death/abandonment returns to its original shop; successful TIME WAR alone uses
the selected script's next section and terminal cube count. Preserve the existing
abandonment alive=true rule, reject mixed survivors/bonus and unsupported live
Galaga completions, keep temporary terminal earnings only in separate debrief,
and retain exact saved equipment/cash/carry/history/difficulty. Parse the native
return script with these explicit inputs; preserve its effects without applying
anything. Reject unsupported stops/another mini-game. Compare checkpoint identity
before/after derivation; access revalidates callback and weak native final state.
Poison stale/conflicting captures and deep-copy returned data; never step/free
native or write Game/profile/epoch. No flight, new screen or input change.

Test all three games under death/abandonment, original script comparison, exact
saved fields and separated earnings, successful TIME WAR ending, unsupported
terminal modes, changed checkpoint/native, conflicting captures, copy and RNG
isolation. Controlled terminal/native-stat fixtures are explicit, not earned
flights. Focused prior terminal/return regressions, isolated APPDATA and format/
lint/resource/diff checks apply. Next integrate this provenance into replay
terminal peer comparison before activation/adoption and final restore application.
New work remains uncommitted after the single authorized commit `ab015d0`.


### Detached replay terminal/return evidence (2026-12-07)

Implemented `network_mini_game_replay_return.gd` and its tests. The owner captures
a replay-domain final native record bound to the retained checkpoint/intent,
using the existing terminal stat grammar and stable before/after diagnostic and
tick reads. It derives the unchanged approved death/abandonment/TIME WAR policy,
keeps the entire saved campaign separate from terminal debrief earnings, and
retains the independently native-parsed return script and its effects. Callback
identity is checked around capture; descriptor access revalidates the checkpoint
and weak native final state, without freeing/stepping native or applying changes.
Conflicting/stale recapture poisons the owner; output copies cannot mutate it.

This owner deliberately does not accept or impersonate an ordinary Entry/result.
It is local evidence only. Future backend integration must bind the exact adopted
prepared native and new handoff/terminal agreement before any restore can occur.
The retained replay checkpoint must survive adoption under its distinct owner;
its preflight callback must not depend on retired original mini-game controls.
No flight activation, epoch allocation, network receipt or restoration authority
is added in this increment. The original UI and profile remain unchanged.

Validation: **16 focused executions passed**, actual Godot exit zero, no errors,
failures/skips/orphans, in `build/replay-return-final-report`: four new cases and
six original return cases inherited into the new suite and repeated explicitly.
Deeper ancestors were excluded. Native campaign scripts cover all three games'
death/abandonment returns, exact retained campaign/cash/carry/history, original
alive/cube inputs and RNG nonconsumption; TIME WAR success preserves ending
section 43 and temporary debrief cash separately. Unsupported live Galaga,
mixed survivors, bonus exits, changing stat reads, missing checkpoint, wrong
presented tick, native/checkpoint drift and conflicting capture are rejected.
Native stat nodes and prior agreements are controlled fixtures, not an earned
replay or real replay-terminal ENet agreement. The earlier 15-case pass preceded
the extra rejection case and is not added to this count. Formatter/linter/resource/
whitespace checks pass. Absolute isolated APPDATA was used; no physical device,
internet, profile write or exported-package handover was involved.

Next: compare this distinct replay terminal/return proposal on both peers and
bind its provenance to the fresh-epoch replay handoff, before adapting restoration
application or enabling live flight. Native runner/adoption and original
map-selection UI remain pending; frontend selection still needs its design
choice. New work remains uncommitted after `ab015d0`; the subsequent user
`continue` did not authorize another commit.


### Detached replay terminal/return peer agreement plan (2026-12-07)

Return owner is pushed as `29126f6`. Compare independently owned replay terminal
and complete held return policy through a separate OTR4 digest-only five-message
exchange. Accept the local ReplayReturn owner plus a current-flight callback;
never deserialize a remote native/checkpoint or accept a receipt dictionary as
activation authority. Pin a strict sealed flight identity contract containing
session, current epoch, replay checkpoint/entry and new handoff/preparation/
prepared-receipt hashes. Bind terminal tick and exact session/epoch; require an
epoch later than the retained campaign epoch and matching checkpoint/entry.
The future replay backend must supply this from its actual adopted new handoff
and native lifetime. In this increment it is an explicit contract fixture, not
an implemented flight owner or proof of an earned replay.

Hash the full return descriptor with the flight contract, compare its manifest
and final native diagnostic, and revalidate both local providers on protocol and
receipt access. Poison native/checkpoint/flight drift and owner changes; allow
final duplicates. Expose only a held terminal/return receipt without next_epoch,
restore, native, scene or profile permission. Keep startup/backend routing and
ordinary mini-game codecs unchanged until live integration is ready.

Test independent native-script/controlled-terminal owners for all three games,
full queued-transport exchange, identical receipts, no early/next-epoch authority,
wrong source/flight/epoch/tick, mismatched terminal policy, cross-domain/malformed
controls, duplicates, timeout and local native/checkpoint/flight drift. Use focused
return regressions, absolute isolated APPDATA, format/lint/resource/diff checks.
No new frontend/mechanics, actual flight/adoption, internet/device/package claim.
New work remains uncommitted after the one authorized commit `29126f6`.


### Detached replay terminal/return agreement evidence (2026-12-07)

Implemented `network_mini_game_replay_terminal_agreement.gd`, its separate OTR4
codec and tests. A local ReplayReturn owner and current-flight callback pin the
full terminal/return policy to a strict sealed replay flight identity: session,
epoch, replay checkpoint/entry and handoff/preparation/prepared-receipt digests.
Context must match the exact flight epoch/session and native terminal tick; epoch
must be later than the retained campaign epoch. Every protocol/receipt boundary
revalidates return/native/checkpoint and flight ownership, including callback
cleanup. The full proposal hash and final native diagnostic are compared by the
existing five-message engine. Receipts bind flight/handoff/checkpoint/terminal/
return identities and remain held without next_epoch or restoration authority.

The flight identity is a local provenance contract, not a remotely supplied
object or a new handoff implementation. Its hashes are explicit fixtures in these
tests. Actual replay adoption must construct it from verified new flight owners
and bind the exact adopted native before this exchange is used live. No startup
forwarding, gameplay backend terminal routing, native activation or profile/scene
mutation is added. Ordinary OT2Q and other codecs are unchanged.

Validation: **12 focused executions passed**, actual Godot exit zero, no errors,
failures/skips/orphans, in `build/replay-terminal-final-report`: four new cases,
four return cases inherited into the new suite and those four repeated explicitly.
Deeper ancestors were excluded. Tests use native campaign scripts and controlled
terminal nodes for all three games, independent proposals and complete queued
transports, identical/copied held receipts, no early or next_epoch authority,
duplicates, mismatched terminal policy, cross-domain/wrong-sender/malformed
controls, wrong checkpoint/flight/context, timeout, callback stop and revoked
native/checkpoint/flight ownership. This is not ENet terminal routing or an earned
replay/handoff. The earlier 12-case pass preceded additional malformed/source
assertions and is not added to the final count. Formatter/linter/resource/diff
checks pass. Absolute isolated APPDATA was used; no normal profile, physical
phones, internet or exported-package handover. No gameplay/RNG changes.

Next: implement the actual source-bound replay handoff/adopted flight identity,
retain its checkpoint independently of retired preflight callbacks, then wire
OTR4 terminal/return agreement into that backend and the approved restore flow.
No ordinary entry/result provenance may be fabricated. Live replay flight,
restoration application and original map-selection UI remain pending (UI needs
its design choice). New work is uncommitted after `29126f6`.


### Replay handoff/retained flight owner plan (2026-12-07)

Terminal agreement is pushed as `9280833`. Add an OTR5 handoff comparison bound
to the actual local ReplayPrepared and completed ReplayLoad objects, not a raw
receipt dictionary. Compare the full preparation/checkpoint/entry/profile/native
and prior prepared-receipt identity, exact session/epoch/tick and proposed next
epoch. Reject epoch overflow, wrong prepared owner or prior receipt/context drift.
Use the existing five-message exchange under a separate domain. Final receipt
requires current full verification; no global backend epoch/view/runner changes.

Add explicit one-time preparation consume under a completed handoff claim.
Capture full checkpoint/preparation/receipt before consume, verify again, then
retire source/checkpoint callbacks while keeping the target native/content owned.
Consumed preparation refuses preflight verification/reprepare without freeing
the active node. Clear/destruction still free its owned target exactly once.
A new retained replay flight owner accepts the local handoff object and exact
prepared owner, claims once, retains independent checkpoint data and derives the
strict flight identity consumed by OTR4. Its native binding verifies pointer,
consumed state and content identity, while allowing ticks after transfer. It
never steps native or installs a runner/scene/global epoch. Failure/clear releases
only the target, preserving original campaign source and observer ownership.

Retain final handoff control accounting for duplicates after a successful claim;
claim cannot be repeated, renewed or inferred from a copied receipt. Callback
cleanup during verification must fail closed. Tests use real independent native
preparations, completed prior comparison and queued controls for matching handoff,
wrong owner/context/overflow, early/repeated claim, post-consume source/callback
retirement, native/checkpoint identity isolation, cleanup and terminal ownership
through the actual retained flight identity. Source campaign authority remains a
fixture; no live backend handoff or earned replay is claimed. Run focused native,
callback and terminal regressions with isolated APPDATA and format/lint/resource/
diff checks. No frontend/mechanics/profile changes, phone/internet/package build.
New work remains uncommitted after `9280833`.


### Source-bound replay handoff and retained flight evidence (2026-12-07)

Implemented OTR5 `network_mini_game_replay_handoff.gd` and codec, plus
`network_mini_game_replay_flight.gd`. Handoff requires the exact local prepared
owner and completed prepared-comparison object, binds full checkpoint/entry/
profile/native/parent-receipt identities and exact session/epoch/tick, and agrees
one next epoch with overflow rejection. It cannot be constructed from a copied
receipt alone. Final verification precedes an explicit one-time claim.

Preparation now supports one-time consume: it retires preflight source/callback
references while retaining target native/content ownership. Consumed preflight
verification/reprepare refuses without freeing the transferred native. The
retained flight owner claims only through the agreed handoff object, owns the
exact target/preparation, retains independent checkpoint data and derives the
actual strict replay-flight identity expected by OTR4. It remains valid after
preflight source/flow retirement, and allows native ticks after ownership moves.
Clear/destruction release the target without clearing an unrelated replacement
preparation or freeing the retained original campaign source.

Handoff keeps final control accounting for duplicates after claim; it cannot be
claimed twice or renewed from its latched receipt. Callback cleanup during poll,
verification or consume fails closed; if a handoff stops during consume, the
pending target is released instead of granting a flight owner. Flight generation
checks also guard cancellation during claim. No backend epoch/runner/view/scene
swap, startup OTR5 forwarding, Ready barrier or UI activation is wired here.
The backend must retain original source/observer ownership when integrating this
local transfer; no gameplay/RNG or presentation behavior was changed.

Validation: **nine focused executions passed**, both actual Godot exits zero,
no errors/failures/skips/orphans:

- `build/replay-handoff-report`: three new real-native cases. All three mini-games
  transfer identical native pointers/checkpoints once after queued handoff,
  refuse early/repeated claims, preserve source diagnostics, survive retired
  preflight callback state and accept final duplicates. The actual retained
  TIME WAR natives are then manually stepped to terminal, captured by ReplayReturn
  and compared through OTR4 using the real derived flight identities, with matching
  held receipts. Wrong prepared owner/context, overflow and callback stop during
  the consume boundary fail closed and free the pending target.
- `build/replay-handoff-regression-report`: four detached terminal-agreement and
  two callback lifetime regressions. Deep inherited suites were excluded.

These use actual native preparation/readback but controlled prior campaign
agreements and queued transports. Direct native stepping is not an earned live
network replay, ENet OTR5 routing or physical-phone verification. Formatter/linter,
resource paths and whitespace checks pass for all six changed/new GDScript files.
Tests used absolute isolated APPDATA; no normal profile, internet path, disk
restore/profile write or exported-package handover.

Next: integrate OTR5 and the retained flight into the gameplay backend with a
fresh-epoch runner, released-view guard and existing both-view Ready barrier;
retain campaign source/observer and checkpoint through adoption, then route
OTR4 terminal evidence and agreed restoration. Do not reuse ordinary Entry/result
provenance. Original map-selection UI remains pending its frontend design choice.
New work remains uncommitted after `9280833`.


### Backend replay adoption/Ready plan (2026-12-07)

Handoff ownership is pushed as `66ed104`. Wire 96-byte OTR5 RUNNING startup
forwarding and explicit backend prepare/host-propose/receipt hooks. Bind the
existing local prepared/load owners and exact pause epoch/session/terminal tick.
A bounded early offer may wait for explicit local handoff setup only after the
prepared agreement is complete; no native allocation or adoption follows from
arrival. Poll deadlines without repeating filesystem verification each frame.

Add explicit backend adopt requiring a completed current handoff, no active
replay and no live view borrows. Claim the exact native into the retained flight,
configure the existing mini-game runner with its strict identity/profile/script,
and create a new pause/input epoch. Reuse the existing start-mode/loadout checks,
conditional Galaga frame projection and P1 ending input path; inspect/share these
checks rather than alter movement, timing, RNG or mechanics. Preserve the original
campaign Preparation/native/observer/history; retain replay checkpoint under the
flight owner rather than preflight callbacks. Detach the consumed pending target
before any cleanup. Reset old terminal evidence and local view Ready, and stage
only the matching peer's exact tick-zero Ready for the new handoff digest. No
input/tick is admitted until both new views report Ready.

Extend view/native/profile/config-digest accessors for the replay flight. Keep
unrelated original paths unchanged. While replay is active, old applied-state
flags must not suppress the new native/Ready or route input to retired controls.
Hold the new terminal frame via the replay-specific local return owner, never
pass it into ordinary Entry-based terminal APIs. OTR4 and restored Statistics/
application are follow-up work; this step exposes local terminal evidence only.
Stop/failure clears owned replay targets, handoff controls, staged Ready and
terminal owner. No automatic UI/session handoff or new screen is enabled.

Test actual ENet/prepared natives using existing native terminal/return fixtures:
early handoff, source/observer/history preservation, view-borrow refusal, repeated
adopt refusal, early Ready staging, both-Ready/input gating, matching controlled
network ticks, old input/epoch isolation and cleanup. Use focused existing runner/
callback regressions, isolated APPDATA and format/lint/resource/diff checks. No
frontend design, profile/native mechanics, physical/internet or package handover.
New work remains uncommitted after `66ed104`.


### Backend replay adoption/Ready evidence (2026-12-07)

Implemented RUNNING 96-byte OTR5 forwarding and explicit backend handoff prepare,
host proposal, receipt and adoption APIs. Current prepared/load ownership is
required; bounded early handoff controls wait for explicit local setup. Adoption
refuses live view borrows, claims the exact native under the retained flight,
configures a fresh pause/input epoch, resets terminal/Ready state and keeps the
original campaign Preparation/native, observer and history. Consumed pending
preparation is detached from pending cleanup so it cannot free the active target.

MiniRunner now accepts the distinct retained replay flight and shares the exact
original start-mode/loadout checks, neutral frames, conditional Galaga projection
and P1 ending-input behavior. No ordinary Entry is fabricated. Native/profile/
script/config accessors use the active replay owner. Matching future tick-zero
Ready is staged before retired input handling; both new original views must
finish entry and report Ready before input or simulation advances. Existing
ordinary and first-mini-game paths keep their prior behavior.

Replay terminal capture now binds the actual retained checkpoint/native to the
local replay return owner and holds the final frame/input. Ordinary restore APIs
are explicitly blocked for that replay terminal. Live OTR4 terminal agreement,
Statistics/restoration application and automatic session UI handoff remain
follow-up work; no new menu, frontend layout or automatic replay selection is
introduced. Stop/failure releases new target/control ownership. Original native
mechanics, tick rules and RNG are unchanged.

The first ENet run exposed a handoff timeout caused by repeated full parent
file/content verification on every message. ReplayLoad now exposes a cheap
current-owner receipt comparison for handoff polling; full verification remains
at offer/final receipt/claim. Existing deadlines were not increased. The fixture
also stops processing after a failed owner instead of reading a cleared native.
An existing cancellation regression was changed from counting verification calls
to a test-only post-consume callback, so it exercises the ownership boundary
independently of validation implementation. No production feature flag was added.

Validation: **18 focused executions passed incrementally**, all actual Godot
exits zero, no errors/failures/skips/orphans in passing reports:

- `build/replay-adoption-current-report`: two real ENet/native cases. Released-view
  guard, early explicit handoff, repeated adoption refusal, staged peer Ready,
  both original view entry fades/input gating and ten matching presented ticks
  are verified. Original source/observer/history survive. Actual replay native
  terminals remain locally owned/held and ordinary restoration refuses them.
  Prior campaign/clock boundaries are fixtures; the terminal case explicitly
  aligns its runner clock after direct native stepping.
- `build/replay-adoption-regression-report`: seven existing mini-game input/runner,
  two callback lifetime and four startup/build-content identity cases.
- `build/replay-adoption-handoff-report`: three retained-flight/native transfer
  and terminal agreement cases, including the post-consume cancellation hook.

Deep inherited suites were excluded. The initial timeout run failed and is not
counted. Formatter/linter/resource/diff checks pass for all nine changed/new
GDScript files. Absolute isolated APPDATA was used; no normal profile writes,
physical phones, internet path or exported-package handover. Source-level ENet
flight is tested; this is not a naturally earned entire campaign/replay journey.

Next: route OTR4 from the actual local replay terminal/flight owner over ENet,
then adapt agreed Statistics/restore application and session checkpoint/scene
ownership before enabling original map-selection UI (still needs its design
choice). Automatic session replay entry is not wired by the backend-only APIs.
New work remains uncommitted after `66ed104`.


### Live replay terminal agreement plan (2026-12-07)

Backend replay adoption is now committed/pushed. Forward only 96-byte OTR4
controls in RUNNING startup and route them to the active retained replay flight.
After the existing presented terminal boundary, create TerminalAgreement from
the actual local ReplayReturn owner and actual flight-identity callback, using
current session/epoch and terminal tick. The host offers; guest initializes its
own terminal evidence locally. A single bounded early offer may wait only when
the adopted native is already ended at that exact tick, with both views Ready;
it must not capture a terminal before local presentation or trigger restoration.

Validate source/native/flight at protocol and final checkpoint boundaries. Frame
polling checks deadlines only; receipt access still fully checks the local owner.
Ignore valid foreign-session/old-epoch packets and reject malformed/future,
conflicting or pre-terminal controls. Keep input/native terminal held throughout.
Expose a held backend checkpoint binding exact flight, local return and agreed
receipt, with no next_epoch or application permission. Clear flow/early controls
on stop/failure/new replay. Do not route replay through ordinary Entry-based
Statistics/restoration APIs or change any screen/profile/game mechanics.

Test real ENet with actual adopted native terminals and controlled presentation
clock boundaries: delayed guest local capture, matching full held checkpoints,
no premature receipt/application/ticks, duplicate/idempotent local capture, wrong
or old contexts, early timeout, malformed controls, source drift and target
cleanup. Include focused detached terminal/startup/callback regressions, isolated
APPDATA and formatter/linter/resource/diff checks. Existing HUD/Ready is reused;
Statistics and actual restoration remain a subsequent step. New work stays
uncommitted after this single authorized commit.


### Live replay terminal agreement evidence (2026-12-07)

Implemented RUNNING 96-byte OTR4 forwarding and backend terminal agreement using
the actual adopted ReplayReturn owner and retained flight identity callback.
Presented terminal capture creates the local agreement; the host offers and the
guest must capture its own final presentation boundary. A single bounded offer
may be staged only after both views are Ready and the actual native is ended at
the exact tick. It never captures locally on behalf of the guest or applies a
restore. Foreign/old controls are ignored; malformed/future/pre-terminal or
conflicting controls fail closed. Frame polling checks deadlines; protocol and
checkpoint access fully revalidate local native/flight/checkpoint ownership.

`restored_replay_terminal_checkpoint` exposes the matching flight, complete local
return and terminal receipt as held data, without next_epoch/application authority.
Local capture is idempotent, terminal input/ticks stay held, and stale native
ownership revokes the checkpoint. Stop/failure clears early packets/agreement
and releases owned target state. Ordinary restoration is still blocked for this
replay domain. No Statistics, profile write, restored campaign application or
new UI/session routing is introduced; the agreed checkpoint is their prerequisite.

Validation: **12 focused executions passed**, both actual Godot exits zero,
no errors/failures/skips/orphans:

- `build/replay-terminal-live-report`: two real ENet cases with actual prepared/
  adopted replay natives and terminal readback. Delayed guest presentation,
  matching complete held checkpoints, no early receipt or next_epoch, idempotent
  local capture and final duplicates, copied saved cash, held ticks/input,
  ordinary apply refusal, native-owner loss, old/foreign controls, bounded early
  timeout, malformed control and cleanup are covered. Native final ticks are
  directly stepped/aligned by the fixture; prior campaign authority is controlled,
  not a naturally earned whole replay journey. Negative cases intentionally log
  backend errors; the test report itself has zero errors.
- `build/replay-terminal-live-regression-report`: four detached terminal comparison,
  four startup/actual build-content identity and two callback lifetime cases.

Deep inherited suites were excluded. Formatter/linter/resource/diff checks pass
for all four changed/new GDScript files. Tests used absolute isolated APPDATA;
no normal profile writes, physical devices, internet path or exported-package
handover. Native gameplay/timing/RNG and presentation assets remain unchanged.

Next: bind the agreed replay checkpoint into the approved original Statistics
flow (including host-owned elapsed time) and its both-fade receipt, then implement
exact saved-campaign application/source-content revalidation and returned shop/
ending ownership. The target must remain owned until those restore prerequisites
are met. Automatic session replay entry and original map selection remain pending;
map UI still needs its separate design choice. New work remains uncommitted after
`eafbb8e`.


### Replay original Statistics coordination plan (2026-12-07)

Terminal backend work is pushed as `0ac1de6`. Reuse the previously approved
original mini-game one-player Statistics on both phones, host-only advance and
both final fades. No new layout/art/font/control direction is introduced. Add
a replay-specific typed binding derived from the existing original mini-game
view; reject ordinary result/return binding and dead/abandoned replay routes.
Read the same temporary debrief data, selected native level name, episode and
agreed host elapsed time, keeping full saved campaign values separate.

Add OTR6 (68/72-byte original completion codec) backend screen coordination,
separate from ordinary OT2D. Require the exact current agreed replay terminal
checkpoint and bind its digest/tick/session/epoch in the existing Completion
state machine. Host elapsed time is authoritative; guest sends zero and learns
host time before screen binding. Guest may prepare its local completion owner
when a valid peer result arrives only after terminal agreement; no screen or
restore is created by that packet. Summary, Statistics and final-fade stages
use existing readiness/host-advance rules; stage three gates the final held
screen checkpoint. Death/abandonment has no Statistics view but still needs the
explicit existing no-view phase/fade accounting before restoration.

Expose backend APIs for proposal/readiness/advance/host-clock, a current replay
Statistics owner and a phase-three held checkpoint. Revalidate terminal/native/
flight on source boundaries and final checkpoint; poll existing deadlines without
frame-loop filesystem work. Clear screen ownership with terminal cleanup. No
actual saved-state application or automatic session scene/map entry is added.
Tests cover actual ENet terminal-to-screen agreement/host clock, slow readiness,
host-only progression, final fade barrier and held target; render both roles'
original replay Statistics with controlled successful TIME WAR evidence and
verify original navigation/single-player data/time. Include original screen/return
regressions, isolated APPDATA and format/lint/resource/diff checks. No native
mechanics/RNG/profile writes, device/internet/package handover. New work stays
uncommitted after the single authorized commit `0ac1de6`.


### Replay original Statistics coordination evidence (2026-12-07)

Implemented `network_mini_game_replay_debrief.gd` as a typed binding over the
approved original mini-game one-player Statistics. It accepts only a live replay
return owner with successful Statistics data, rejects ordinary result/return
binding and death/abandonment, and reuses the exact fonts, palette, background,
phase navigation, host-only input and original final fade. Replay debrief metadata
now includes the selected native level name, matching the existing mini-game
binding; terminal native stats and saved campaign values are unchanged.

OTR6 uses the existing 68/72-byte completion codec under a separate domain,
forwarded only in RUNNING startup. Backend screen coordination binds the exact
current OTR4 terminal checkpoint digest/tick/session/epoch, negotiates the host's
elapsed time (guest sends zero), and uses the unchanged summary/Statistics/final-
fade readiness and host-advance state machine. A guest can prepare its local
completion owner from a valid result only after terminal agreement; no view or
restore is created by reception. Death returns expose no Statistics owner and
still require explicit no-view/final-fade accounting. Phase three produces a
held screen checkpoint retaining terminal and agreed host clock. Native and
saved campaign remain owned; no application or automatic session/map entry occurs.

Validation: **19 focused executions passed**, both actual Godot exits zero,
no errors/failures/skips/orphans:

- `build/replay-statistics-final-report`: two new binding/rendering cases, six
  original return/Statistics cases inherited into the suite and repeated
  explicitly, and four startup/actual build-content identity cases (18 total).
  Both replay roles render original one-player TIME WAR statistics, score and
  2:05 time; only host input requests advance. Wrong role/elapsed/dead or ordinary
  binding is refused. Original palette/fade-exit regressions also pass. Images
  `build/replay-statistics-1.png` and `-2.png` were visually inspected: original
  layout/art/font, host Continue and guest waiting prompt are preserved.
- `build/replay-screens-live-report`: one actual ENet/adopted-native death-return
  case agrees host time 125, rejects guest advance, waits for slow peer readiness
  and both phase-three completions, returns identical held checkpoints, preserves
  the ended native and blocks ordinary restoration. Native-owner loss revokes the
  final checkpoint. Prior campaign/presentation boundaries are controlled fixtures;
  no-view readiness explicitly models this death path's final fade accounting.

Deep inherited suites were excluded. An initial render test expected an extra
array layer in its text assertion; the UI already rendered correctly, and the
assertion was corrected before the passing run. That failed run is not counted.
The successful TIME WAR rendering uses controlled terminal evidence; this is not
a naturally earned successful replay-to-Statistics live journey or automatic
session scene handoff. Formatter/linter/resource/diff checks pass for all seven
changed/new GDScript files. Absolute isolated APPDATA was used; no normal profile,
physical phones, internet or exported-package handover. No gameplay/RNG changes.

Next: apply the exact retained saved campaign only after the current phase-three
checkpoint, released view borrows and source/content/native revalidation. Retire
replay input/target ownership atomically, preserve source observer/history and
wire returned shop/ending plus session/debrief ownership. Automatic replay entry
and original map-selection UI remain pending (map UI needs its design choice).
New work remains uncommitted after `0ac1de6`.


### Replay saved-campaign application plan (2026-12-07)

Statistics coordination is pushed as `5c006ec`. Add a pure replay application
state builder which binds the sealed phase-three screen checkpoint, actual
retained replay checkpoint, terminal/flight/return receipt and full saved values.
Use the existing 19-field campaign-value schema for downstream state inspection,
but retain a distinct replay application ledger/provenance; never claim an
ordinary Entry/result or original restore comparison. Preserve exact saved
settings/raw equipment/cash/carry/history/seed, copy approved return script/inputs
and keep temporary earnings only in separate debrief. Route remains pending.

Add explicit backend apply requiring current phase three, no live view borrows,
current exact terminal native/runner tick/core, matching flight/checkpoint, and
unchanged original source Preparation object/content identity/configuration/native
diagnostic. Full source filesystem/content verification precedes all ownership
mutation. Build and revalidate candidate/checkpoints first. Stop replay input,
release only its owned target, install copied session state/history, clear Ready
and pending preflight owners and retain original source/observer. No disk/Game
writes, new native, source stepping, global epoch change or scene occurs.

Retain a sealed application record and source anchor for idempotent revalidation;
post-apply terminal/screen checkpoint access uses this verified retained evidence,
not a freed native callback. Keep completed screen control accounting and validate
late exact OTR4 duplicates against retained receipt without native access. Drop
live terminal owner/flow. Ordinary restore/return/screen entry APIs must reject
this provenance even after active target is retired; returned shop/ending owners
are follow-up work, not silently delegated to old ordinary owners. Cleanup clears
application/anchor with mini-game ownership. Input and views remain quiesced.

Tests cover pure saved-state derivation/altered seals and parent binding, then
actual ENet phase-three application: premature/borrowed refusal, unchanged native
until guards pass, exact raw saved state versus temporary earnings, source/
observer/history preservation, target release, idempotence/copies, late final
controls, no input/views or ordinary restore authority, source-drift rejection
and cleanup. Use isolated APPDATA, focused campaign/terminal regressions and
format/lint/resource/diff checks. No mechanics/UI design, native code/profile
writes, physical/internet/package handover. New work remains uncommitted after
the single authorized commit `5c006ec`.


### Replay saved-campaign application evidence (2026-12-07)

Implemented the planned pure builder and explicit backend application. The
sealed application ledger retains screens/terminal/flight/agreement, original
replay checkpoint, source preparation descriptor and exact applied state.
The existing 19-field value schema is reused without ordinary Entry provenance.
Source object/configuration/diagnostic and full content verification, terminal
runner/native tick/core, current phase three and view-borrow guards all precede
mutation. Replay target/input/preflight owners are retired; original campaign
Preparation/native, observer and saved history remain retained. No native tick,
RNG, disk/profile write, global Game mutation, new scene or next epoch is added.

Idempotent application and copied accessors revalidate the retained source.
Terminal/screen checkpoint reads after application use the retained ledger,
never freed native callbacks. Exact late OTR4 and OTR6 controls remain accounted
for without reopening views/input; ordinary restoration/route APIs reject this
replay provenance. The returned route remains explicitly pending.

Validation: **7 focused executions passed**, actual Godot exits zero, no errors,
failures, skips or orphans. `build/replay-application-values-report` contains two
new pure builder cases plus two inherited original campaign cases repeated
explicitly (six executions): full-width cash/raw equipment/carry/history and
separate temporary earnings, copy isolation and altered parent/receipt guards.
`build/replay-application-live-report` contains one actual ENet/adopted-native
case: premature and borrowed-view refusal, both-finish application on both peers,
identical saved values, target release, source/observer/history preservation,
idempotence, copied accessors, retired final controls, no input/view revival,
ordinary-route refusal and deliberate source corruption rejection/cleanup.
The expected corruption diagnostic is printed by the fixture; the test passed.
Prior campaign/presentation boundaries are controlled fixtures and this native
case is a death return, not a naturally earned successful Statistics journey.

All four changed/new GDScript files pass formatter/linter and resource-reference
checks; `git diff --check` passes. Absolute isolated APPDATA was used. No normal
profile, physical phones, internet or exported-package handover. The new work is
uncommitted after the single authorized/pushed commit `5c006ec`.

Next: give the applied replay state its own returned shop/ending route ownership,
then integrate automatic session/debrief handoff. Original map-selection UI and
automatic replay entry remain pending; any new frontend direction needs its
required choice before implementation.


### Applied replay return route ownership plan (2026-12-07)

Application is pushed as `3ff68aa`. Next add a detached replay-specific route
owner bound by a live provider to the complete verified application ledger.
Rebuild its saved state from the retained screens/checkpoint and require equality
with the ledger state; reject incomplete/resealed mismatches. Resolve only the
already captured original return script: for shop, reuse the existing strict
Shop.menu/start native-script derivation; for direct episode ending, validate
original ending structure and music accounting. Keep the complete application,
session/epoch/tick, saved state and destination in a sealed held route descriptor.
This grants no peer Start receipt, scene/load/epoch or profile/effect authority.
Do not manufacture ordinary Entry/result provenance. Refuse unsupported stops.

The owner retains copied evidence plus its current-provider callback. Every
access checks provider equality before returning a copy; source drift, changed
application, invalid callback or clear revokes it. Backend explicit prepare/read
APIs use restored_replay_campaign_application (full original source/content
revalidation), retain the route owner, and clear it with mini-game ownership.
No implicit apply, frontend screen, packet domain or original route API reuse.
Existing approved original host shop/guest wait and both-phone host-advanced
ending choices remain for later scene integration, one screen at a time.

Test all three original replay death-return shop paths, original native default
Start destinations, direct successful TIME WAR ending via controlled final
native evidence, copy isolation, invalid application/state/phase, changed
provider and cleanup. Extend the existing ENet application case to exercise
backend refusal before application, successful held route access after apply,
no scene/native/input revival and source-drift revocation. Isolate APPDATA and
exclude deep inherited suites. Run format/lint/resource/diff checks. No gameplay,
RNG, native code, profile/disk changes or phone/internet/package handover. New
work stays uncommitted after the single authorized commit `3ff68aa`.


### Applied replay return route ownership evidence (2026-12-07)

`network_mini_game_replay_route.gd` now retains a sealed, copied route descriptor
bound to the exact verified application provider. Capture reconstructs the saved
state from its screens/checkpoint, derives the existing original shop menu and
native default Start or validates the direct ending/music grammar, and rereads
the provider before retaining ownership. Descriptor reads revalidate provider
equality; clear and reentrant callback cleanup revoke access. Backend explicit
prepare/read APIs use the full application/source/content validation and clear
this owner with mini-game ownership. No ordinary return owner, new native,
packet domain, scene, profile/effect write or gameplay/RNG change is introduced.

Four focused cases passed in `build/replay-route-final-report`, actual Godot exit
zero with no errors/failures/skips/orphans. Three model/native-script cases cover
all three death-return shop paths and default Start ending destinations, direct
successful TIME WAR ending (section 43), exact saved values/separate earnings,
copy isolation, mismatched applications, provider drift and callback cleanup.
These use structural application/phase-three and controlled terminal fixtures;
they prove no earned flight/presentation authority. The fourth actual ENet/native
application case additionally verifies pre-application refusal, backend held shop
route ownership after both-finish application, unchanged source/observer/input
invariants and revocation after deliberate source corruption. Its expected
corruption diagnostic is printed; the test passed. The first run was interrupted
to remove unrelated formatter churn, and is not counted in these final results.

All four changed/new GDScript files pass project-configured formatting, lint and
resource-reference checks; diff whitespace checks pass. Isolated absolute APPDATA
was used; no normal profile, phones/internet or exported-package handover. New
work remains uncommitted after authorized/pushed `3ff68aa`.

Next: compare the replay-owned shop Start between peers under its own provenance,
then wire the approved original host shop/guest wait. Direct and post-shop replay
ending presentation/effects require their own retained owner binding; automatic
session/debrief handoff and original map selection remain pending. The held route
added here intentionally grants none of those subsequent authorities.


### Replay returned-shop Start agreement plan (2026-12-07)

Return-route ownership is pushed as `19a782f`. Add a replay-specific OTR7
96-byte digest-only comparison using the maintained five-message agreement.
Bind the actual current replay Route owner and its complete descriptor (including
application/state/menu/native default Start), session, replay epoch and terminal
tick. Compare a sealed proposal digest plus original menu digest. Revalidate
owner at begin/offer/receive/settle/receipt; retain deadline-only frame polling.
A completed held receipt binds application/route/menu/choice and strips next_epoch.
It grants no load, ending, profile/effect or scene authority. Direct endings
cannot enter this shop agreement; ordinary OT2K remains isolated.

Backend explicit prepare/propose/checkpoint APIs require locally applied campaign
and its verified route. Route OTR7 only in RUNNING startup/gameplay. A single
bounded early host offer may wait only at current replay phase three and exact
session/epoch/terminal tick; reception must not force guest application or route
creation. Guest explicitly applies and prepares, then compares its own derived
route before responding. Conflicting early controls/future contexts fail closed;
old/foreign controls are ignored consistently with existing protocols. Cleanup
retires flow/early state and deadline polling detects incomplete exchanges.

Test queued full exchange/duplicates, codec domain isolation/wrong sender and
malformed packets, mismatched route/context, owner drift/clear and timeout. Test
actual ENet with host already applied and guest phase-three held: offer stages,
guest stays unapplied, explicit application/preparation completes identical held
checkpoints, no next epoch/native/scene/input authority and source drift revokes
receipt. Use isolated APPDATA and exclude inherited suites. Run configured
format/lint/resource/diff checks. No frontend or gameplay changes; original shop
scene integration is a later step under its existing approved direction. New
work remains uncommitted after single authorized/pushed `19a782f`.


### Replay returned-shop Start agreement evidence (2026-12-07)

Implemented OTR7 codec, `network_mini_game_replay_shop_agreement.gd` and explicit
backend prepare/propose/checkpoint APIs. The actual retained replay Route owner
is revalidated at each comparison boundary; sealed full-route proposal and menu
digests cover applied values and original native default Start. The held receipt
binds application/route/menu/choice, retains replay session/epoch/terminal tick,
and strips next_epoch. Ordinary OT2K and direct ending paths remain separate.
RUNNING startup forwards only the exact 96-byte domain. Backend stages one bounded
phase-three host offer without forcing local application; explicit guest prepare
consumes it only against its own applied route. Deadline-only frame polling and
cleanup retire incomplete flows/early offers. Receipt reads safely handle source
validation clearing backend ownership during the callback. No scene, loading,
epoch, profile/effect, gameplay/RNG or native code changes are included.

Seven focused cases passed in `build/replay-shop-report`, actual Godot exit zero,
with no errors/failures/skips/orphans. Two queued/native-script fixture cases
cover full five-message exchange/duplicates, held copied receipts, wrong sender,
reserved-byte/truncation and ordinary-domain isolation, mismatched routes/context,
direct-ending refusal, source-owner drift/clear and timeout. One actual ENet/native
case adopts and ends replay, completes phase-three coordination, applies host
only, stages its offer while guest remains unapplied with its target alive,
then explicitly applies/prepares guest and agrees identical held Start checkpoints.
It verifies no next epoch/native/view/input or ordinary-route authority and
revocation after deliberate source corruption. The expected source-corruption
fixture diagnostic is printed; this is a passing rejection check. Four existing
startup/real build-content identity regressions also pass. Deep inherited suites
are excluded. Prior campaign/presentation boundaries are controlled fixtures,
not a naturally earned complete phone journey or automatic shop scene handoff.

All six changed/new GDScript files pass configured formatter/linter,
resource-reference and diff whitespace checks. Tests used isolated absolute
APPDATA. No normal profile, phones, internet or package handover. New work is
uncommitted after the single authorized/pushed `19a782f`.

Next: bind the approved original host-operated shop/guest-wait scene to this
replay-owned menu and explicit Start checkpoint, preserving retained autosave
semantics. Direct/post-shop ending ownership/effects and automatic session/
debrief handoff remain pending; map-selection UI still needs its design choice.


### Replay returned-shop original scene handoff plan (2026-12-07)

OTR7 is pushed as `c557bd0`. Implement explicit Android session entry for the
already approved original host-operated Arcade menu/guest lobby wait. Reuse
network_arcade_menu and its restored-menu contract, original fonts/palette/music,
raw equipment, full-width cash, unavailable original device rows and original
Options; do not add artwork/widgets or change desktop/local shop behavior.
The existing choice covers this same screen and ownership direction.

Retain replay route/menu and agreed Start separately from ordinary restored
mini-game/episode fields. Explicit entry requires live backend, current applied
phase-three replay application and successful local route/OTR7 preparation; it
must not silently consume ordinary return provenance or auto-apply on reception.
Use existing scene replacement/detach and progress generation guards. Session
process/backend-change routing must prioritize this owner over old retained
mini-game checkpoints, including disconnect/source change, replacement and stop.
Expose the replay menu through the existing original Arcade/Options read API and
full-width cash helper only while backend route matches. Host Start proposes
OTR7; guest cannot start. Completed receipts move both to existing lobby and
retain exact checkpoint with no automatic ending/load/epoch/effects. Keep
Options/Ready/navigation semantics and retained in-memory autosave without disk.

Test actual ENet phase-three replay/application with explicit host scene entry,
real original Arcade touch press/release Start, guest offer staging before local
entry, explicit guest entry and shared checkpoint/lobby outcome. Verify exact
cash/equipment, dimmed device rows, duplicate entry/copies, Options state/return,
no Ready or flight/native revival, original source preservation, invalid platform
or pre-application refusal and cleanup/source drift. Capture and inspect host
menu; use controlled guest scene adapter (existing lobby tested independently).
Run original menu regression, configured format/lint/resource/diff checks with
isolated APPDATA. No mechanics/RNG/native/profile changes or phone/package claim.
Automatic replay terminal/debrief scene scheduling and replay ending ownership
remain follow-up work. New work stays uncommitted after single authorized commit.


Scene integration investigation: the first fixture polled an inactive dummy
Options lobby and falsely disconnected; disable polling on that test-only peer.
A subsequent live run exposed a real 30-second agreement timeout from per-frame
full content revalidation. Before implementing the correction, use a backend
current-owner route hint for frame/render checks only (exact cached route,
source object/native/configuration/state/history/context, no filesystem hash).
Full application/content verification remains at actual entry/proposal/receipt
boundaries. Poll readiness cheaply before reading a final receipt and stop
revalidating an empty receipt each frame. Create OTR7 only on host Start or an
early offer after explicit local application/entry, so arbitrary menu/Options
waits do not start a handshake deadline. This hint grants no receipt/scene/load
authority. Guard synchronous backend-change emission during entry against an
unrelated automatic player handoff. Validate all corrections with the scene test.


### Replay returned-shop original scene handoff evidence (2026-12-07)

Explicit Android session `begin_restored_replay_shop` now consumes only an
already applied replay route, retains its menu/choice independently of ordinary
mini-game state, and enters the existing original host Arcade or guest lobby.
The shared Arcade/Options menu contract supplies exact raw equipment, original
shop music and full-width cash with no new layout/artwork or profile writes.
Host touch release requests OTR7; an explicitly entered guest prepares against
its own route when the offer is pending. Both sessions retain the same final
checkpoint and move to the existing lobby. The destination stays held: no ending,
new native, Ready/flight, epoch, disk autosave or profile/effect authority.

Backend-change/frame routing prioritizes replay shop ownership over old retained
ordinary mini-game checkpoints. Entry suppresses reentrant unrelated player
handoffs. Stop/disconnect/source drift/replacement revoke the route and ordinary
shop checkpoint reads remain empty during replay ownership. Lightweight exact
route/source/state/history/context hints support rendering/scheduling without
filesystem hashing; full content validation remains at actual entry/Start/
receipt boundaries. OTR7 is created on Start/pending offer, not idle menu/Options,
and the session only reads a final receipt after cheap complete readiness.

Eight focused cases passed in `build/replay-shop-scene-owned-report`, actual
Godot exit zero, no errors/failures/skips/orphans. The new actual ENet/native
scene case covers pre-application/platform refusal, idempotent original host
entry, raw equipment/full-width cash, unavailable device rows, Options state/
return, absent idle handshake deadline, copied menu data, real touch press then
release Start, slow guest remaining unapplied, explicit guest entry and identical
held checkpoint/lobby outcome. It also checks no unrelated player handoff,
ordinary checkpoint/Ready/start/native revival and retained autosave without disk
writes, then deliberate original-source corruption cleanup. Its expected source
rejection diagnostic is printed; the test passed. Five original Arcade menu
regressions (including Options/continuation/next-episode paths) and two OTR7
exchange/mismatch/timeout regressions pass on the final source as well.

Earlier runs were interrupted for guards or failed: the inactive test-only lobby
peer caused a false disconnect, and repeated full content verification during
frame polling caused a real agreement timeout. Neither failed/interrupted run is
counted. The successful scene run disables dummy lobby polling and retains full
checks at ownership boundaries; it does not extend protocol timeouts. Prior
campaign/terminal/presentation boundaries remain controlled fixtures. Host uses
the actual Arcade scene; guest uses an isolated scene adapter because the real
lobby's singleton ownership is tested separately. This is explicit entry, not an
automatic earned replay-to-shop phone journey.

The host capture `build/replay-return-shop.png` was visually inspected: original
320x200 Game Menu artwork/font/highlights, dimmed device rows, Start/Options/Quit
and phone ownership labels are preserved. Full-width artificial cash values are
retained in the original score lines. All four changed/new GDScript files pass
project-configured format/lint/resource-reference and diff checks. Tests used
absolute isolated APPDATA; no normal profile, phone/internet or package handover.
New work is uncommitted after the single authorized/pushed `c557bd0`.

Next: bind direct and post-shop replay endings to their own current replay
route/Start provenance and original both-phone host-advanced ending owner.
Automatic replay terminal/debrief/application/shop scheduling remains pending,
as does original map-selection UI (which needs its design choice).


### Replay ending ledger and original presentation plan (2026-12-07)

Shop scene handoff is pushed as `000da43`. Add a detached replay Ending owner
bound to the actual current Route owner. Direct ending requires no shop receipt;
post-shop ending requires the current complete OTR7 checkpoint from a retained
provider, with exact route/application/menu/choice/proposal/session/epoch/tick
binding. Reject ordinary receipts, held-but-incomplete or resealed mismatches.
Retain copied source/choice, original ending script, exact saved cash/settings/
carry/history, replay session/epoch/terminal tick and declarative unapplied effect
intent using the maintained ending rules. Never fabricate ordinary completion
or mini-game Entry provenance. Revalidate route/Start providers on access and
clear/reentrant callback cleanup. This ledger grants no effect writer or load.

Reuse existing Hint/Score helpers and StoryScript preparation to expose the
original story pages, original music order and final score/hint page, with shared
cosmetic hint derivation and no gameplay/global RNG consumption. Backend explicit
prepare/plan/presentation APIs retain this owner, use full source/content checks
at boundaries, reject missing post-shop Start and clear with mini-game ownership.
No frame-poll filesystem checks, live page protocol, automatic scene transition,
profile write, next epoch, reward or new renderer/layout is added. The approved
both-phone host-advance flow is retained for later live page coordination.

Test direct successful TIME WAR and all three post-shop death-return endings,
full-width cash/settings/history, original script/music and deterministic hint/
score derivation, wrong/missing/cross-domain/resealed receipts, source/Start drift
and cleanup. Bind the existing original detached score view to this prepared
presentation for both roles; verify host/guest input and rendering with existing
view regressions. Extend the actual ENet OTR7 case to verify backend refusal
before agreement, identical plans after agreement and source-drift revocation.
Use isolated APPDATA, exclude inherited suites and run configured format/lint/
resource/diff checks. New work stays uncommitted after single authorized commit;
no phone/internet/package/profile/gameplay claim.


### Replay ending ledger and original presentation evidence (2026-12-07)

`network_mini_game_replay_ending.gd` retains a current Route owner and optional
current OTR7 checkpoint provider, revalidating both around capture and on reads.
Post-shop plans require exact sealed application/route/menu/choice/proposal and
session/epoch/tick receipt binding; direct endings require no shop choice. The
copied replay-specific ledger preserves original ending scripts/music, saved
cash/settings/carry/history and declarative unapplied ending-effect intent.
Original Hint/Score/StoryScript helpers prepare the shared original story and
score/hint descriptor with replay plan provenance, without ordinary completion
or Entry impersonation. Explicit backend prepare/plan/presentation accessors
retain/clear the owner and fully revalidate original source/content at their
boundaries. No new frame poll, renderer, live page protocol, profile/effect write,
reward, native tick, RNG consumption, epoch or load authority is added.

Seven focused cases passed in `build/replay-ending-final-report`, actual Godot
exit zero with no errors/failures/skips/orphans. Three new cases cover direct
successful TIME WAR and all three post-shop death-return endings, exact saved
values versus temporary earnings, original screens/music, deterministic cosmetic
hint and full-width score lines, missing/wrong-domain/resealed receipts, route/
Start drift and cleanup, copied plans, and existing original detached score
rendering for both roles with host-only advance requests. Those use native-script,
queued OTR7 and structural application/terminal/presentation fixtures. The final
score-page rendering deliberately omits earlier story-page playback, which stays
unchanged and is checked as retained script data. Controlled button flags verify
role gating; original input adapters are covered independently.

The actual ENet/native OTR7 case additionally rejects ending preparation before
Start agreement, derives identical backend plans/prepared presentations after
agreement, then verifies source-corruption revocation. Prior campaign/presentation
boundaries remain fixtures; no automatic earned replay-to-ending journey is
claimed. Three existing score-view cases also pass: original labels/limits/cash,
normal/red frame equality and replacement-frame preservation during final fade.
Deep inherited suites are excluded. An initial rendering fixture omitted the
existing tests' fast warning/text wait override and timed out; that run was
interrupted, corrected in test code only and is not counted in the final result.

Both `build/replay-ending-score-1.png` and `-2.png` were visually inspected:
original text/palette/placement, full-width scores, secret hint and host Press a
key versus guest Waiting prompt are preserved. All four changed/new GDScript
files pass configured format/lint/resource-reference and diff whitespace checks.
Tests use absolute isolated APPDATA; no normal profile, phone/internet or package
handover. New work is uncommitted after single authorized/pushed `000da43`.

Next: add replay-specific live ending page/readiness/host-advance/both-finish
agreement and bind the existing original ending scene to it. Then integrate
session direct/post-shop ending handoff and separately bind completion/profile
effects to retained campaign observation. Automatic replay return scheduling and
original map-selection UI remain pending.


### Live replay ending coordination plan (2026-12-08)

Ending ledger/presentation is pushed as `ea321fc`. Add separate OTR8 72-byte
story controls reusing the maintained StoryPages readiness/host-commit/final-
context/both-finish model. Bind exact replay ending plan/prepared descriptor,
replay session/epoch/terminal tick and decision one. Preserve original story,
music, score/hint, entry/final fades and host-only advance on both phones.
Add a typed original ending scene adapter by reusing the existing score/story
owner behavior, with replay-specific backend APIs and no session auto-routing.
Existing approved original both-phone/host-advance direction covers this screen.

Backend explicit page preparation freezes plan, initial story context and surface
hash. Source/route owner hints gate frame/receive/view checks without filesystem
hashing; full current ending/Start/content verification stays at preparation,
local/remote finish and exported final checkpoint. A single bounded early first
Ready may wait for local presentation only after deriving the current eligible
ending ledger; it cannot open a scene, apply saved state or create effects.
Wrong source/context/order/future packets and conflicting early readiness fail
closed; old/foreign packets follow existing ignore rules. Poll model/early
render deadlines, clear all fields with mini-game ownership and retain final
controls safely. Both final fades plus exact final story context produce a
sealed held checkpoint retaining ending and descriptor/receipt, with no next
epoch, profile/effect, reward, load or new native authority. Only then update
session story context. Ordinary OT2Z and completion APIs remain separate.

Tests cover fixed codec/domain/role bounds, queued page agreements/wrong context/
timeout, backend actual ENet post-shop plan with delayed guest presentation,
host advance waiting for guest Ready, every original page and one delayed final
finish, identical held checkpoints and source revocation. Exercise typed owner
binding/release and original rendering regression separately; don't claim a full
earned phone journey. Use isolated APPDATA, stable sources during native tests,
configured format/lint/resource/diff checks. No gameplay/RNG/profile writes,
physical/internet/package handover or automatic session scene progression.
New work stays uncommitted after single authorized/pushed `ea321fc`.


### Live replay ending coordination evidence (2026-12-08)

Implemented separate fixed 72-byte OTR8 controls, RUNNING startup routing,
replay-specific backend page APIs and a typed
`network_mini_game_replay_ending_owner.tscn` adapter reusing the original
story/score owner. Exact ending plan, initial story context, background surface
hash and prepared descriptor bind maintained StoryPages readiness/host advance/
final-context/both-finish behavior. Current-route/source hints gate view/frame
checks; full ending/Start/content validation remains at entry, local/remote
finish and exported final checkpoint. One bounded first Ready can wait for local
presentation only against an eligible applied ending ledger. It does not create
a scene or apply campaign/effects. Original OT2Z remains separate. Polling and
mini-game cleanup retire page/early state. The final held checkpoint retains
ending, presentation and exact receipt; story context changes only after both
finishes. No next epoch, native/flight, profile/effect writer or load is granted.

Seven focused cases passed in `build/replay-ending-live-final-report`, actual
Godot exit zero, no errors/failures/skips/orphans. Two queued cases cover OTR8
length/sender/domain/non-story rejection, original page readiness/host gating,
both final contexts, invalid finish and rendering timeout. One actual ENet/native
case completes replay and OTR7, binds both typed original ending owners, delays
guest entry, accounts early Ready, plays all original story/score pages using
host key input and rejects guest advance. It holds the guest final fade after
host finish, verifies no premature checkpoint, then releases it and obtains
identical held checkpoints/valid receipts with unapplied effects and no flight
or ordinary ending authority. Release disconnects the owner; deliberate retained
source corruption revokes the exported checkpoint (expected fixture diagnostic).
Four startup/actual build-content identity regressions also pass, including new
explicit OTR8 forwarding coverage. Deep inherited suites are excluded.

An initial queued run passed but was interrupted when review found the missing
new-domain startup forwarding entry; forwarding and its regression were added
before the counted final run. Prior campaign/terminal/presentation boundaries
remain controlled fixtures; owner text waits are accelerated by test subclasses.
This proves actual scene-adapter/page/ENet coordination, not automatic session
routing or a naturally earned two-phone journey. `build/replay-live-ending.png`
was inspected: both test views share one process-wide VGA surface, so simultaneous
host/guest prompts overlap in this diagnostic capture. It is not per-phone pixel
or screenshot evidence. Earlier isolated original score rendering regressions
remain the visual reference; no painting/layout code was changed here.

All seven changed/new GDScript files and the scene's resource references pass
configured formatter/linter/resource/diff checks. Absolute isolated APPDATA was
used; no normal profile, phones/internet or exported-package handover. New work
is uncommitted after the single authorized/pushed `ea321fc`.

Next: integrate explicit Android session direct/post-shop ending scene handoff,
retain the both-finish checkpoint and route cleanup with generation/source guards.
Then bind completion/profile effects to original retained campaign observation;
automatic replay terminal/debrief/application scheduling and map-selection UI
remain pending. Do not route this checkpoint into ordinary restored effect APIs.


### Replay ending Android session handoff plan (2026-12-08)

Live OTR8 coordination is pushed as `034662c`. Add explicit Android session
`begin_restored_replay_ending` for current applied direct endings and agreed
post-shop endings, using the approved original both-phone host-advance scene.
Keep replay scene/source/checkpoint/queued entry separate from ordinary restored
ending/effect fields. Require current backend/ledger, suppress reentrant ordinary
player handoff during preparation/bind and preserve old player detach. Idempotent
entry must match the same source and current scene. Backend-change/frame routing
prioritizes ending ownership over replay shop and old retained mini-game fields.
Use cheap route/source hints per frame, full checkpoint validation at completion
and explicit accessor, and exact scene/backend/progress-generation guards on
all deferred entry/finish/failure callbacks. Stop/replacement/Back/disconnect/
source drift release owner signals and clear replay state.

An agreed replay shop Start to episode_end queues guarded entry from the existing
lobby; direct ending entry stays explicit until terminal/debrief scheduling is
implemented. Hold the final scene and copied both-finish checkpoint, with no
automatic effects/high scores/load or ordinary ending checkpoint authority.
Reusing the existing original scene adds no artwork/layout/input changes.

Test actual ENet replay/application/shop Start through session-created typed
ending owners, delayed guest entry and final fade, original host key advance,
identical session checkpoints, copy isolation, stale callbacks, no ordinary
ending/effect/flight authority and Back/source cleanup. Keep the earlier shop
checkpoint fixture held by an explicit test-only queue override. Add direct
session-routing contract coverage with real native-derived ending descriptors
and controlled owner/backend completion (not live successful native flight).
Use isolated APPDATA, exclude deep inherited suites, run format/lint/resource/
diff checks and report limits. No gameplay/RNG/profile changes or phone/internet/
package handover. New work stays uncommitted after the single authorized commit.


Session integration investigation: the held-shop regression and direct contract
pass, but automatic ending entry loses its ENet transport while retained route,
context and replay epoch still match. Session preparation plus scene binding
repeat the same full source/content checks synchronously before the entry fade.
Plan correction: a backend-owned exact entry binding (plan/current route) is
created only after full ending preparation. The typed scene consumes that exact
binding with cheap owner/source hints, rather than repeating filesystem checks
in its bind call. The binding is presentation-only, copied, checked against the
backend's retained value and cleared with mini-game ownership. Actual page
preparation and final checkpoint retain full validation. Do not alter ENet or
page timeouts, gameplay, final receipt checks or ordinary provenance. Re-run the
actual session case to validate this bounded entry path; failed/interrupted runs
are not passing evidence.


### Replay ending Android session handoff evidence (2026-12-08)

Explicit Android `begin_restored_replay_ending` now owns a current applied direct
or OTR7-agreed post-shop ending through the existing typed original scene.
Post-shop Start queues guarded entry from the lobby. Replay scene/source/backend
identity/route/binding/checkpoint and generation remain separate from ordinary
restored endings/effects. Backend-change/frame routing prioritizes this scene;
frame checks use current-owner hints. Entry and callbacks reject stale source,
scene, backend identity or generation. Both-finish completion retains a copied
fully validated replay checkpoint and holds the scene. Stop, Back, disconnect,
replacement and failed scene creation release/clear ownership. No ordinary
completion/effect, profile, load, reward, next epoch or flight authority is added.

A fully validated backend-owned entry binding removes duplicate synchronous
filesystem verification between session entry and renderer bind. The renderer
accepts only the backend's exact retained binding plus current source/route hints;
page preparation and final receipt/checkpoint still validate full source/content.
Binding is cleared with mini-game ownership and grants presentation only. No
network timeout was increased. Original scene painting/input/navigation remain
unchanged; direct terminal/debrief scheduling is still explicit/pending.

Both new focused cases passed in `build/replay-ending-session-bound-report`,
actual Godot exit zero with no errors/failures/skips/orphans. The native ENet
case starts from replay/application fixtures, operates the existing host Arcade
Start, delays guest local entry, automatically creates both original ending
scenes, waits for guest rendering, advances original pages using host key input,
and holds the guest final fade after host completion. It obtains identical
session checkpoints, checks copy isolation/unapplied effects/no ordinary ending,
Ready or flight authority, ignores stale callbacks and verifies guest Back
cleanup. Existing campaign/presentation boundaries remain controlled fixtures;
text waits are accelerated and the lobby uses an isolated adapter. This is not
a naturally earned successful TIME WAR run or two-phone/internet evidence.

The direct-entry case uses native-derived successful TIME WAR descriptors with
controlled backend/owner/final receipt authority. It covers platform refusal,
idempotent entry, copied held checkpoint, stale generation/backend identity and
scene replacement cleanup. After adding cleanup for a null scene-change result,
that direct case passed again in `build/replay-ending-session-failure-report`
(actual Godot exit zero), including the scene-failure branch. This final small
failure-branch change was checked by that targeted case; the native success path
was not redundantly repeated. The held-shop regression also passed earlier in
`build/replay-ending-session-owned-report` before the entry-binding correction;
that report includes a failing automatic-ending case and is not counted as an
all-passing final run.

Earlier interrupted/failed/debug runs are not passing evidence. Automatic entry
initially disconnected its ENet transport while route/context/epoch matched;
tracing found repeated full validation in session preparation plus renderer
binding. The retained entry-binding correction passed the actual native session
case without changing timeout or final validation rules. Temporary diagnostic
logging was removed. All seven changed/new GDScript files pass configured
formatter/linter/resource and diff checks. Absolute isolated APPDATA was used;
no normal profile, gameplay/RNG/native changes or phone/package handover.
New work remains uncommitted after the single authorized/pushed `034662c`.

Next: bind replay completion/profile effects to the original retained campaign
observer and exact both-finish ending checkpoint. Automatic replay terminal/
Statistics/application/direct-entry scheduling and original map selection remain
pending. Do not feed replay ending receipts into ordinary restored effect APIs.


### Replay completion-effect provenance plan (2026-12-08)

Session ending handoff is pushed as `213652b`. Add a replay-specific read-only
effect-input builder binding the actual current replay Ending owner, exact
both-finish checkpoint/presentation/receipt, verified replay application/retained
checkpoint and the original saved campaign checkpoint/result. Rebuild application
state and compare source application/route/campaign/checkpoint/terminal identity;
validate exact original restored settings/raw equipment/cash/carry/history against
the retained original checkpoint. Verify original score/story receipt and final
context, not merely a sealed hash. Reuse maintained original source/run matching
rules for the observer, while keeping original observed tick/core/result distinct
from replay terminal/ending transaction tick. A missing observed prefix must
return no descriptor. Never fabricate ordinary completion or original Entry.

Expose separate backend read-only run-context/effect-descriptor APIs, gated by
the current held OTR8 checkpoint and full source/content verification. Obtain run
only from the retained original observer/native and source result; no replay
runner or local achievement cache contributes history. Validate before attaching
original result/configuration provenance and recheck owners after callbacks.
Keep a separate replay effect-input domain so existing ordinary/restored effect
validators/writers cannot consume it. Do not automatically prepare/send/apply
comparison, profile effects, high scores, banners or rewards; these require their
own retained-source adaptation after the descriptor is proven.

Tests cover direct and post-shop endings with structural completed-screen/run
fixtures, full-width saved values, original result tick versus replay terminal,
RNG/copy isolation, missing/changed/resealed application/checkpoint/receipt/source/
run, and ordinary domain rejection. Run existing original effect-input and real
observer regressions. Extend the actual ENet session ending case to prove its
unobserved-source fixture still cannot authorize run context/effects despite
successful OTR8 completion. Use stable source and isolated APPDATA; configured
format/lint/resource/diff checks. No gameplay/native/profile writes, frontend
changes, phone/internet/package handover. New work stays uncommitted after the
single authorized commit `213652b`.


### Replay completion-effect provenance evidence (2026-12-08)

`network_mini_game_replay_effects.gd` now derives separate read-only replay
completion inputs from the actual current Ending owner, exact held OTR8 ending/
presentation/final-context receipt, verified application/retained replay state,
original campaign checkpoint/result and run context. It reconstructs application
state, binds replay session/epoch/terminal identity, checks original restored
settings/raw equipment/full-width cash/carry/history, original result provenance
and exact observer tick/core/mutator rules. The replay transaction tick is kept
separate from the original observed tick. A new domain is rejected by existing
ordinary/restored effect validators. Backend run-context/descriptor accessors
require the current fully validated ending/application and obtain history only
from the retained original native/observer; no replay runner, local tracker or
profile cache supplies observation. No comparison/writer/banners/rewards/profile
mutation, native code, gameplay timing or RNG change is added.

Fourteen focused test executions passed in `build/replay-effects-verified-report`,
actual Godot exit zero with no errors/failures/skips/orphans. Two new pure cases
cover direct successful TIME WAR and all three post-shop paths, exact saved
values, RNG/copy isolation and explicit replay tick 91 versus original source
result/observation tick 47. Missing/changed run fields, resealed wrong application,
source result/checkpoint/receipt and missing history, plus revoked ownership fail
closed. Their run and final-screen evidence are structural fixtures, not earned
observer/write authority. The shared fixtures now accept an optional terminal
tick, defaulting to the unchanged 47 for existing cases.

Four original effect-input regressions and three actual native observer cases
pass, including genuine observed bonus completion, gaps/foreign/missing ticks,
final-state mutation and original source separation from temporary native.
The actual ENet session-created replay ending case passes with new assertions:
even after OTR8 both-finish completion, its deliberately unobserved campaign
prefix yields neither replay run context nor effect descriptor. This is rejection
evidence, not a positive fully observed replay-to-profile journey. Two shop
agreement regressions are selected explicitly and also inherited into the pure
suite (four executions); other deep inherited suites are excluded. Earlier runs
were interrupted to strengthen distinct-tick and malformed-history coverage;
they are not included in the counted passing run.

All eight changed/new GDScript files pass configured formatter/linter/resource
and diff whitespace checks. Tests use absolute isolated APPDATA. No normal
profile, physical phones, internet or package handover. New work remains
uncommitted after the single authorized/pushed `213652b`.

Next: compare these replay-specific inputs between peers while retaining actual
ending/observer provenance, then adapt conflict-checked local profile application
and existing cache synchronization under that separate receipt. Positive earned
campaign/replay/profile integration, automatic terminal/debrief/application entry
and original map selection remain pending. Do not pass a structural descriptor
alone to an ordinary or restored profile writer.


### Replay completion-effect peer comparison plan (2026-12-08)

Provenance inputs are pushed as `cc1344b`. Add separate OTR9 96-byte digest-only
five-message comparison of current locally derived replay effect inputs. The
agreement retains a local provider, revalidates exact descriptor equality at
begin/offer/receive/settle/receipt and uses deadline-only frame polling. Bind
session/replay epoch/terminal transaction tick/decision, complete input digest
and ending receipt digest. Strip next_epoch and export only a sealed held replay
comparison receipt binding input/ending/application/original campaign checkpoint.
Keep ordinary OT2O and writers isolated. Provider loss/drift/reentrant stop,
context mismatch, malformed/cross-domain controls and timeout fail closed.

Backend explicit prepare/propose/receipt APIs use the retained original observer
through the current descriptor provider. A single bounded early host offer may
wait for explicit guest preparation only when its exact local finished ending
and observed input descriptor already match. Reception cannot create observation,
profile effects or a scene. Old/foreign controls follow existing ignore rules;
future/conflicting/premature controls fail closed. Cleanup retires flow/buffer;
no session automatic comparison or profile writer is added.

Before wiring repeated boundary checks, avoid duplicated synchronous filesystem
validation inside the descriptor pipeline: obtain one fully validated held ending
checkpoint, use its immutable plan/current application snapshot, then derive and
check the original observer context plus a pure structural builder. Recheck exact
owner/source/record/application hints after derivation. Keep the existing typed
owner builder wrapper for standalone callers; a clearly labeled pure verified-
snapshot helper grants no authority alone. Standalone run-context reads still
require the full ending boundary. Do not weaken actual entry/final source checks,
change timeouts or count replay ticks as campaign observation.

Test queued exchanges/duplicates, codec/role/domain/context/mismatch guards,
provider drift/clear/reentrant stop and timeout. Test real ENet backend staging,
explicit guest preparation and identical held receipts with controlled current
Ending/run providers (not earned observer authority), plus staged conflict/timeout
and cleanup. Run original effect/observer regressions and extend the actual native
ending case to prove an unobserved prefix cannot prepare/receive an agreement
receipt. Use isolated APPDATA and stable sources; configured format/lint/resource/
diff checks. No gameplay/native/profile/frontend changes or phone/package claim.
New work remains uncommitted after the single authorized/pushed `cc1344b`.


### Replay completion-effect peer comparison evidence (2026-12-08)

Implemented OTR9 fixed 96-byte controls, current-provider comparison model,
RUNNING startup forwarding and explicit backend prepare/propose/receipt APIs.
The five-message exchange compares the complete input/ending receipt digest at
replay session/epoch/transaction tick/decision. Each boundary revalidates the
retained local provider; source loss/drift, reentrant stop, context/codec mismatch
and timeout revoke agreement. Deadline-only frame polling avoids filesystem work.
Guest may retain one bounded, locally matching early offer until explicit prepare;
receiving it cannot manufacture observation, create a writer/scene or mutate a
profile. Held receipts bind input/ending/application/original checkpoint and
strip next_epoch. Ordinary OT2O and effect executors remain isolated.

The backend descriptor pipeline now performs one full held-ending/source/content
validation per query, then uses immutable plan/application snapshots and native
original observation. It rechecks owner/observer/result/application/source hints
and observer context after pure derivation. The typed standalone builder still
checks its current Ending owner; the structural verified-snapshot helper is
explicitly not authority alone and rejects malformed plan/domain/effect fields.
No entry/final source rules, timeouts, gameplay/RNG/native code or profile behavior
were changed. Comparison is explicit; no session auto-comparison was added.

Twenty-two focused executions passed in
`build/replay-effect-comparison-final-report`, actual Godot exit zero, no errors,
failures, skips or orphans. Suite counts are 5 agreement (three new plus two
inherited input cases), 7 connection (two new plus selected inherited agreement/
input cases), 4 startup, 2 explicitly repeated input, 3 native observer and 1
actual native session ending. Other deep inherited suites are excluded.

New cases cover complete exchanges/duplicates and copied held receipts,
wrong-role/truncated/reserved-byte/ordinary-domain controls, context/input
mismatch, provider drift/clear/reentrant stop, model deadlines and malformed
snapshot handling. Real ENet/backend tests stage an offer without creating guest
comparison, complete only after explicit guest preparation, agree identical held
receipts and revoke them on source drift. Staged mismatch/deadline cases fail
closed. These positive ENet cases supply current owned Ending/run contracts as
controlled fixtures, not earned observer or profile authority. Four startup
regressions include explicit OTR9 forwarding; three actual native observer cases
prove original coverage/state checks. The native replay ending/session case now
also refuses comparison preparation and exposes no comparison receipt after
successful OTR8 completion with its deliberately unobserved original prefix.
This is rejection evidence, not a positive earned replay-to-profile journey.

The earlier fast run passed 16 executions before the malformed-snapshot guard
was added; only the final 22-execution run is counted above. All nine changed/new
GDScript files pass configured format/lint/resource-reference/diff checks. Tests
use absolute isolated APPDATA; no normal profile, phone/internet or package
handover. No profile/cache/banner/reward write path is introduced. New work stays
uncommitted after single authorized/pushed `cc1344b`.

Next: adapt conflict-checked local profile application and existing-cache
synchronization to the actual current replay descriptor/held comparison owner.
Revalidate observed source and receipt before preparation and commit; structural
snapshots alone must not open a writer. Per-peer application receipts, banners/
high scores, positive earned integration, automatic terminal/debrief entry and
original map selection remain pending.


### Verified replay local profile application plan (2026-12-08)

Comparison is pushed as `72d543e`. Adapt the maintained reconciled episode
profile executor to the exact current replay descriptor and OTR9 held comparison.
Require complete sealed context/input/ending/application/original-checkpoint
matching before begin and every live boundary. Reuse TyrianNetworkEpisodeProfile
prepare_reconciled/commit unchanged: current disk/cache origin/generation checks,
unsaved local cache reconciliation, atomic local replace, idempotence and cache
synchronization retain their maintained behavior. A current owned source bundle
obtains comparison/provider validation once per executor boundary, avoiding a
second duplicate content query. Structural descriptors/receipts alone cannot be
used by the production backend to prepare a writer.

Add a separate ORP1 fixed 96-byte ready/applied/ack receipt domain and flow using
the maintained both-ready-before-write/per-peer application receipt barrier.
Backend explicit prepare/receipt/complete APIs use Game.ach_dat_path, with isolated
path overrides in tests only. Stage at most one bounded matching early Ready only
after current local OTR9 completion; staging creates no writer or file. Explicit
local preparation consumes it. Poll deadlines without filesystem hashing; source
loss, wrong contexts, conflicts and failed writes/sends revoke completion. Clear
session owners/buffers without undoing an already legitimate local disk commit.
No distributed rollback or global atomic-write claim is introduced; maintained
per-peer failure semantics remain. No automatic session persistence, metadata/
banner publication, high scores, reward or new epoch/flight authority is added.

Test real isolated native profile writes/cache synchronization behind controlled
current replay contracts: no file before comparison and both Ready, complete
per-peer receipts/ACKs, idempotence, unsaved cache survival/ordinary save, changed
comparison and source immediately before commit, disk/cache conflicts, corrupt
profile, write/send failures and post-write revocation. Real ENet/backend tests
must stage slow guest Ready without creating a writer, then explicitly prepare
and complete isolated files. Run existing native profile/cache and original
executor regressions, plus the actual replay ending case denying persistence for
its unobserved prefix. Positive profile tests use structural observation/ending
contracts, not earned campaign authority. Isolate APPDATA and stable sources;
run configured format/lint/resource/diff checks. No Rust/gameplay/UI changes,
normal profile modification, phone/internet/package handover. New work stays
uncommitted after single authorized/pushed `72d543e`.


### Verified replay local profile application evidence (2026-12-08)

Implemented replay profile executor/flow and ORP1 fixed 96-byte Ready/applied/ACK
controls. The executor reuses the maintained reconciled native writer unchanged,
binds the exact current replay descriptor/OTR9 comparison, and checks ownership
before preparation and immediately before commit. Backend source bundles obtain
one authoritative comparison/provider validation per boundary and retain exact
input/ending/application/original-checkpoint context; no structural snapshot alone
opens the production writer. Explicit prepare/complete/receipt APIs use the
maintained local achievement path. A bounded matching early Ready creates no
writer/file; explicit local prepare consumes it. Deadline polling and mini-game
cleanup retire temporary owners/buffers. Ordinary domains remain separate.

Both Ready messages precede local application, and local disk receipt plus both
peers' receipt/ACK accounting precede exported completion. Native origin/cache
reconciliation, generation/source conflicts, atomic local replacement and retry
semantics are unchanged. A legitimate local write may remain when later transport
or peer accounting fails; no distributed rollback/global atomicity is promised.
No automatic session persistence, Game metadata/banner publication, high scores,
reward, gameplay/RNG change, Rust rebuild or new epoch/flight authority is added.

Forty-five focused executions passed, both actual Godot exits zero and no errors,
failures, skips or orphans:

- `build/replay-profile-fast-report` (44 executions): five new replay executor
  cases; two new real ENet/backend cases plus those five inherited executor
  cases; six original native profile cases; seven original reconciliation cases
  plus six inherited profile cases; nine original restored executor cases; four
  startup/build-content cases including explicit ORP1 forwarding. Other deep
  inherited suites are excluded.
- `build/replay-profile-native-report` (one actual native ENet/session ending
  case): successful OTR8 completion still cannot prepare a replay writer or
  expose a persistence receipt for the fixture's unobserved campaign prefix.
  It also retains the original delayed-guest/final-fade and cleanup regression.

New isolated native writes verify no file before comparison/both Ready, complete
per-peer receipts, correct player/file hashes, repeated prepare/settle idempotence,
unsaved local unlock/counter survival and ordinary save consistency. Missing/
resealed comparisons and immediate precommit source loss cannot write. Corrupt
profiles are preserved; missing parent directories and send failures deny
completion; post-write source revocation hides receipts without erasing the
legitimate file. Codec checks reject previous domains, wrong senders and nonempty
Ready receipts. Real ENet stages slow guest Ready with no guest executor/file,
then explicitly prepares and completes both isolated files; early-Ready timeout
cannot create the guest file. Existing native profile/reconciliation tests cover
disk/cache generation/origin and committed-output conflicts.

Positive write tests supply controlled current Ending/run/comparison contracts,
not a naturally earned observer or full campaign-to-profile journey. The native
ending case is rejection evidence only. All temporary profiles and APPDATA are
isolated under build-owned test locations; normal profiles were not modified.
All ten changed/new GDScript files pass configured formatter/linter/resource and
diff whitespace checks. No frontend or phone/internet/exported-package handover.
New work stays uncommitted after the single authorized/pushed `72d543e`.

Next: publish the owned per-peer completion metadata/banner bundle once after
verified profile receipt agreement, then bind the original high-score/credits
continuation under replay provenance. Automatic terminal/Statistics/application
scheduling, positive earned campaign integration and original map selection
remain pending. Existing writer completion is not permission to bypass those
presentation/ownership steps.


### Replay completion metadata publication plan (2026-12-08)

Verified profile application is pushed as `4595ebf`. Add replay-specific explicit
backend publication APIs using the existing executor publish/owned-bundle retry
and one-time banner claim behavior. Source hash, current replay descriptor/OTR9
comparison, local profile/file and both-peer ORP1 receipt barrier must remain valid
before delivery. Reuse _apply_episode_metadata atomically: original Completed
names and unique local unlock IDs enter the backend-owned notification queue;
Game.ach_pending stays untouched. Existing original banner rendering/Ready/view
ownership gates remain unchanged and the held ending grants no banner claim.
The already approved existing banner-after-both-views direction is preserved;
there is no new visible layout or immediate ending overlay.

Add a sealed copied publication checkpoint from the executor after successful
publication, retaining descriptor/comparison/profile receipt and held/published
flags. One authoritative receipt validation suffices per checkpoint query; no
frame filesystem polling or new packet is needed. Wrong-source/early/invalid
publication, rejected callbacks and lost ownership cannot transfer or duplicate
bundles. Repeated publication must not requeue already consumed IDs or overwrite
later legitimate Game metadata. Source/disk revocation hides checkpoints without
undoing a previously legitimate disk or metadata event.

Add explicit Android session publication requiring its current ending scene,
backend identity/source and both-finish checkpoint. Validate profile/source
agreement before publication and retain a separate copied session checkpoint.
Stop/replacement/source changes revoke it. Do not add automatic comparison/write/
publication scheduling or enter high scores/credits yet; those consume this
checkpoint in a follow-up step. No epoch/load/flight authority is added.

Test isolated real profile-backed executor rejection/retry/one-time delivery;
real ENet backend publication after both receipts with per-peer queues, wrong/
early sources, copy isolation, no local-queue changes, no held-ending notification
claim, unchanged disk hash and preserved later names on retry. Test session
publication guards/current checkpoint using controlled ending/run contracts and
actual isolated profile receipts. Extend native ending rejection to deny
publication for its unobserved prefix. Run original publication/notification
regressions as appropriate, configured format/lint/resource/diff checks, isolated
APPDATA and stable source. No new renderer/mechanics/RNG/Rust code or normal
profile/phone/internet/package handover. New work remains uncommitted after the
single authorized commit `4595ebf`.


### Replay completion metadata publication evidence (2026-12-08)

Explicit replay backend publication now reuses the maintained executor's owned
bundle/retry callback and atomic metadata validator. Current source/comparison,
local disk receipt and both-peer ORP1 completion are required. Completed names
and unique local unlock IDs are published once into the backend notification
queue; Game.ach_pending is untouched. Repeating a successful publication cannot
requeue consumed IDs or overwrite later names. No immediate ending overlay is
introduced; existing player-view/Ready/fade notification gates remain intact.

The executor exports a sealed copied replay_completion_publication checkpoint
only after publication and one current receipt validation. The explicit Android
session action requires its exact current backend, ending scene/source and
both-finish checkpoint, then retains a separate publication checkpoint. Scene/
backend/source loss hides it; ordinary session cleanup clears it. No automatic
comparison, profile write, publication or high-score transition is scheduled.
Legitimate prior local disk/metadata events are not rolled back on revocation.

Final validation: build/replay-publication-final-report/report_1, actual Godot
exit zero, 15 cases, no errors/failures/flaky/skips/orphans. These comprise two
new publication cases, nine maintained executor cases, three existing native
notification cases and one native ENet/session replay ending case. Ancestor
suites are excluded. Initial discovery caught and fixed an inferred Variant
warning; an intermediate run found and fixed the test session's unattached lobby
cleanup. The final run is clean.

New positive cases use real isolated native profile files and real OTR9/ORP1
ENet agreement with controlled ending/run ownership. They verify early/wrong
source refusal, copied retry delivery after callback rejection, per-peer queues,
no Game pending mutation, unchanged disk hashes on publication, idempotence after
queue consumption, preserved later names, copied checkpoints, held-ending claim
refusal, session backend/scene guards and disk/source revocation. The actual
native ending still refuses profile/publication/session receipt authority for
its intentionally unobserved campaign prefix. Positive naturally earned campaign
to profile integration is not claimed. Existing notification tests preserve text/
duration, peer isolation and view/fade/Ready gates without core/profile mutation.

Six changed/new GDScript files pass configured formatter/linter and resource
reference checks; diff whitespace passes. APPDATA and temporary profiles are
isolated under build-owned locations. No normal profile, Rust/gameplay/RNG,
frontend renderer, phone/internet or exported-package handover. This work remains
uncommitted after the single authorized/pushed 4595ebf.

Next: bind original high-score/credits continuation to this replay publication
checkpoint. Automatic terminal/Statistics/application scheduling, naturally
earned positive campaign integration, original map selection and device/internet
validation remain pending.


### Replay high-score input ownership plan (2026-12-08)

Publication is pushed as e4c1d2a. First implement the detached high-score input
boundary before wiring live screens/credits. A replay-specific model validates
the original both-finish ending checkpoint and sealed published ORP1 checkpoint,
matching replay descriptor, OTR9 comparison, ending/presentation/application and
local receipt shape. It then reuses the maintained restored score initializer:
same initial-episode table, signed full-width cash, difficulty, mutators, player
order, eligibility and cancel/name rules. It does not reinterpret replay earnings
as campaign cash. Profile receipt seals are structural evidence only; backend
access must fetch current executor publication authority and current ending.

Expose an explicit read-only backend input tuple with those freshly validated
snapshots. No cached dictionary grants file/current-source authority. Return
copies; missing/unpublished/revoked/mismatched inputs return empty. No writer,
score-table/cache mutation, packet, view, automatic scheduler or epoch authority
is introduced. Preserve the prior host-enters-both/host-saves frontend decision;
this step changes no screen. Live replay score flow/host file persistence and
both-final-fade ownership, then credits routing, remain separate follow-ups.

Test real isolated profile-backed/ENet publication inputs against maintained
restored ranking, copy isolation, before-publication refusal and source loss.
Test mismatched/resealed/partial receipts, ending/campaign lineage, signed cash,
invalid rows and repeated initialization. Use current native-derived controlled
ending fixtures; do not claim earned observer integration. Run focused profile/
publication and original ranking regressions, configured format/lint/resource/
whitespace checks, with isolated APPDATA and stable source during identity tests.
New work remains uncommitted after the single authorized commit e4c1d2a.


### Replay high-score input ownership evidence (2026-12-08)

network_mini_game_replay_high_scores.gd now validates the exact sealed published
checkpoint, current replay input/comparison lineage, full original both-finish
ending checkpoint, application/presentation binding and local receipt shape.
After validation it delegates to maintained begin_restored, preserving original
signed cash, initial table, ranking, eligibility, difficulty, mutators and
name/cancel behavior. It owns only detached rows; no profile/cache writes occur.
The read-only backend replay_high_score_inputs fetches current executor/file
publication authority and current ending, validates the tuple and returns copies.
A structurally resealed snapshot alone cannot grant current backend authority.

Final build/replay-scores-final-report/report_1: actual Godot exit zero, nine
cases, no errors/failures/flaky/skips/orphans. Three new cases cover detached
signed-negative ranking parity, repeated initialization/invalid rows, missing/
resealed/mismatched publication and comparison/ending evidence, and real isolated
profile/OTR9/ORP1 ENet publication before read-only score access, deep-copy safety
and source-loss refusal. Six existing original score cases cover positive
qualification/order/multiplier/name marking, cancel/idempotence, host table-only
writes, conflicts, unsupported rows and missing directory refusal. Controlled
Ending/run providers are used for positive replay cases, not earned observation.
The preceding run also passed both publication regressions (13 executions total,
including two inherited publication cases and two selected directly). A lint
preload-name issue was corrected before the clean final run.

All three changed/new GDScript files pass configured format/lint and resource
reference checks; diff whitespace passes. Isolated APPDATA/profile files only;
no normal profiles, new score writer, packet, screen, gameplay/RNG, epoch or
phone/internet/package handover. The existing frontend ownership choice is
retained. New work stays uncommitted after pushed e4c1d2a.

Next: replay-specific peer-agreed host name/table flow and host-only file owner,
then original both-finish scene/session ownership and credits continuation.
The detached model and read-only tuple do not activate those later stages.


### Replay high-score agreement and writer plan (2026-12-08)

Input ownership is pushed as 458ea4f. Add detached replay-specific stage flow,
codec and connection owner. Use ORS1 as a separate bounded packet domain, adapting
the maintained restored primitive codec without accepting OTH2/ordinary packets.
Reuse original ready/edit/submit/table/advance/both-finish stage semantics and
the replay ranking model. Context must match the local published ending and
always use decision one. Local publication receipts differ per player and must
not become a shared stage digest; the original common ending remains the model
source. Both providers independently validate publication/ending evidence.

The connection captures a current provider tuple, validates it and rechecks exact
local ownership before receive/settle and host persistence. Only player one binds
a fresh conflict-checked original score profile at an explicit path. Guest never
reads or writes a score file. Repeated begin requires the same context/input/path;
source loss, changed file, malformed/cross-domain packets or send failure cannot
advance completion. A legitimate host write remains on later disconnect. Export
copied stage/held completion state only while provider ownership stays current.
Do not wire gameplay packet forwarding, original views, session scheduling or
credits yet. No frontend presentation or gameplay/RNG/timing changes.

Tests: isolated real profile-backed controlled replay sources, queued ORS1
exchange through complete Ready/finish stages, delayed guest readiness, wrong
context/role/domain, duplicate binding and source revocation. Exercise actual
host score transaction/file preservation using a valid qualifying replay source
where practical; otherwise state covered limits and run original writer/flow
regressions. Preserve shared score cache before/after tests. Use isolated APPDATA,
stable source, configured formatter/linter/resource/whitespace checks. Document
actual evidence; leave new work uncommitted after 458ea4f.


### Replay high-score agreement and writer evidence (2026-12-08)

Detached replay high-score flow/connection and ORS1 codec are implemented.
The codec adapts maintained bounded primitive framing, rejecting restored OTH2
and wrong senders; original row/name/role checks are retained. Flow uses the
validated local replay input pair and common ending-source stage identity,
keeping local publication receipts out of shared stage hashes. Original stage
logic is unchanged: Finish may be declared locally after local readiness, but
completion requires both finishes. This is protocol completion only, not proof
that live screen fades have run.

The connection captures an explicit current provider/context/path; rebinds must
match. Only the host reads/binds the maintained score profile and applies its
pending transactions. Current provider equality and host file hash are checked
before receive/settle and exported copied snapshot/completion. Guest has no score
writer. File/source/send failure denies progress; a legitimate earlier host write
is not rolled back. Host candidates are validated before becoming the retained
writer, avoiding an uninitialized file-hash check. No gameplay forwarding,
scene/session activation, credits or automatic scheduler is added.

Final build/replay-score-flow-verified-report/report_1: actual Godot exit zero,
20 executions, no errors/failures/flaky/skips/orphans. Four new cases cover queued
ORS1 no-qualification Ready/finish and copied completion, rebind/source/role/
domain/send failure, two qualifying host names with peer-readiness-gated actual
file saves and other-table preservation, and external host-file conflict without
replacement. Ten maintained flow executions include six inherited original score
cases; six original score cases are also selected directly. Thus counts include
inherited repetition rather than 20 distinct cases. The original regressions
cover ranking/multiplier/cancel/idempotence and profile conflict/write failures.

Native isolated achievement profile receipts are used to construct controlled
providers. The qualifying case deliberately reseals synthetic positive cash and
eligible history into matching structural ending/publication snapshots; it is
an actual host score-file transaction test, not naturally earned replay observer
or live backend/ENet evidence. ORS1 transport is queued, not real ENet. Initial
test assumptions about early Finish and inherited ineligible history were fixed;
a task-specific intermediate run was stopped before an initialization fix.
The final report is clean. Four new GDScript files pass configured format/lint,
resource reference and whitespace checks. APPDATA/files are build-isolated and
shared score memory restored after each test. No normal profile, screen change,
Rust/gameplay/RNG/timing, phone/internet or package handover.

New work is uncommitted after pushed 458ea4f. Next: explicit gameplay backend
packet routing/current-provider ownership with real ENet tests, then original
name/table scene and both-fade session handoff, followed by credits routing.


### Live replay high-score backend routing plan (2026-12-08)

Detached flow/writer is pushed as d5cc1b0. Add explicit gameplay APIs to prepare,
read copied stage, perform host/guest allowed actions and query held completion.
Bind the existing detached owner to current replay_high_score_inputs via Callable;
use current role/session with replay ending epoch/tick/decision one. Only the
host's explicit path binds a score writer. No original/restored score owner is
reused, and no automatic publication or persistence preparation is scheduled.

Route ORS1 separately in gameplay and bounded startup forwarding (<=2048 bytes).
Validate decode/sender/session/epoch before dispatch. Ignore stale foreign session
or prior epochs; reject future/mismatched active contexts. With published current
local inputs but no owner, permit one locally verified guest Open packet: validate
using a detached guest probe, retain exact bytes and bounded deadline; duplicates
are idempotent, conflicts fail. Explicit guest preparation consumes it. Missing
publication cannot create an owner/file or trigger automatic publication. Poll
only deadlines/flow timers, not files/core every frame. Stop/mini-game reset drops
owner/buffer/deadline. Before action/export, current owner/provider/file validation
continues through the detached connection. Completion grants no scene/fade/credits
or epoch/flight authority.

Test actual ENet/startup/gameplay routing using isolated native profile-backed
controlled ending providers: slow guest, both Ready/finish, per-peer copied
receipts, guest writer absence, early timeout, source revocation, bounded/domain
forwarding. Synthetic qualifying providers may exercise actual host file writes;
retain their structural provenance caveat. Run detached replay/maintained score
regressions, formatter/linter/resource/diff checks, isolated APPDATA and stable
source during identity tests. Document actual counts and limits; no frontend,
Rust/gameplay/RNG/timing, normal profile or phone/package claims. New work stays
uncommitted after the single authorized commit d5cc1b0.


### Live replay high-score backend routing evidence (2026-12-08)

Explicit prepare/view/action/completion backend APIs now own the detached replay
score connection through the current publication/ending provider. Host path uses
the maintained score location; tests override it with isolated files. ORS1 has a
separate gameplay route and bounded startup forwarding. A valid current published
guest may retain one locally verified Open packet without creating a score owner
or writer; explicit preparation consumes it. Exact duplicates do not extend its
deadline. Stale contexts are ignored and mismatched active stages fail. Deadline/
flow polling adds no per-frame file/core validation. Mini-game cleanup removes
the owner, early packet and deadline. No automatic guest publication is performed.

Final build/replay-score-live-verified-report/report_1: actual Godot exit zero,
17 executions, no errors/failures/flaky/skips/orphans. Five new real ENet/backend
cases plus four inherited detached replay cases run in the connection suite;
the four detached cases are also selected directly. Four startup cases include
2048-byte ORS1 forwarding, transport refusal of a 2049-byte send, and preserved
existing malformed OT2J receiver rejection. Counts include inherited repetition.
An intermediate boundary assertion wrongly expected the transport to send an
oversized packet; it was corrected to assert rejection at the actual boundary.
The configured duplicated-resource lint issue was fixed before the final run.

Real ENet verifies slow guest Open holding, explicit preparation, local Finish
without premature completion, both-finish receipts, deep-copy/idempotence/source
loss/cleanup, timeout without a guest file, and refusal to auto-publish an
unpublished guest. Controlled positive cash/history providers perform two actual
host name saves only after guest readiness, with no guest writer/file. Their
publication/ending snapshots are synthetic qualifying structural contracts over
real isolated native profile evidence, not an earned campaign observer journey.
The unmodified negative-cash path uses the actual read-only backend derivation.
Duplicate/stale/changed-stage early controls are checked directly on the routed
backend handler after real ENet delivery. Existing detached tests cover host-file
conflict, other-table preservation and source/send/domain failure. All temporary
profiles/APPDATA are build-isolated and shared score memory is restored.

Four changed/new GDScript files pass configured formatter/linter/resource and
whitespace checks. No original scene/fade/session handoff, credits, new epoch,
Rust/gameplay/RNG/timing, normal profile, physical phone/internet or package
handover is claimed. New work remains uncommitted after pushed d5cc1b0.

Next: bind the approved original host-operated name/table views and both-finish
fades to these replay APIs, retaining scene/backend/source/generation ownership;
then add replay credits continuation. Protocol completion alone is not a fade
receipt or permission to advance those screens.


### Replay original high-score scene ownership plan (2026-12-08)

Live backend routing is pushed as f429619. Implement one detached original
name/table owner scene before Android session handoff. Reuse the existing
network_high_score_owner and exact NameView/TableView through a replay-specific
Node adapter exposing their existing connection contract. The adapter binds one
backend, role and ending source plus local publication identity; forwards changed
with guarded lifetime; maps only replay prepare/stage/action/completion APIs;
returns copied story context; releases signals on owner exit/release. It never
redirects the backend's ordinary/restored APIs or starts effects/publication.

A replay owner binds only current published high-score inputs, delegates the
original name/table/Ready/host-advance machinery unchanged and exposes a copied
held checkpoint only after its own completion report and current backend score
receipt. Original per-view final fades precede view completion; the final done
stage requires both phones' finishes, so no early scene completion while a guest
final fade is held. Retain exact backend/source/publication ownership, reject
rebinding and guard released/deferred callbacks. Scene stays on the existing
black final frame without new artwork/widgets. This reuses the approved original
both-phone host-name/table flow and existing black-frame handoff. No new frontend
direction, gameplay/mechanics or original view layout change.

Test real ENet backend with detached typed original owner/views: controlled
qualifying profile sources, original keyboard host names, guest no submit and
host-only advance, real host files, held guest final fade, no early checkpoint,
both completed checkpoint and copy/release/source/disconnect guards. Override
only wait durations in test renderers as existing suites do; retain original
rendering/fade code. Include no-qualification and released owner refusal as
appropriate. Use isolated APPDATA, restore score/metadata, run original owner/
view regressions where useful, format/lint/resource/diff checks and stable source.
No session automatic scheduling/high-score entry, credits, epoch or device/build
handover yet. Next step binds the scene to exact Android session ending ownership.
Leave new work uncommitted after the single authorized commit f429619.


### Replay original high-score scene ownership evidence (2026-12-08)

A typed detached replay high-score owner scene and replay-specific Node adapter
now reuse the unmodified original network high-score owner/name/table rendering
and input paths. Adapter binding retains exact backend/source/local publication
identity, maps only replay controls, and disconnects signals on release/exit.
The owner binds only published current inputs, rejects rebinding, guards deferred
generation/source callbacks and exports current copied completion only after its
own original view sequence reports complete. It does not start publication.
No new fonts/artwork/widgets or original view/layout changes were introduced.

Final build/replay-score-scene-clean-report/report_1: actual Godot exit zero,
20 executions, no errors/failures/flaky/skips/orphans. Three new actual ENet scene
cases cover both original name/table pairs and host keyboard names/file saves,
held guest final fade blocking both owner checkpoints, release/copy/source-loss
and typed no-qualification scene, and disconnect while original name input is
active. Seventeen existing owner/name/table cases also pass, including original
pixel comparisons, guest input restrictions and release/fade behavior. Counts
include inherited owner cases. An intermediate run passed all assertions but
reported queued removed view nodes as orphans in the disconnect test; teardown
now waits two frames for queued cleanup, and the final run is clean.

Test renderers change wait durations and hold the guest's final table fade, while
calling the original fade/render/input implementations. They use controlled
qualifying ending/publication providers with real isolated native profile/host
score files and real ENet; this is not earned observer/campaign completion or
per-phone visual proof. Both same-process views share VGA, so source/pixel tests
and held-fade assertions are not independent physical phone screenshots. The
no-qualification case instantiates the actual packed replay scene. Shared score
memory/metadata are restored and APPDATA/profile paths are isolated under build.

Three new GDScript files pass configured format/lint; scene/script resource
references and diff whitespace pass. No ordinary source view code changed.
No Android session transition/scheduler, credits, new epoch/flight, mechanics/
RNG/timing/Rust, normal profile or device/internet/exported-package handover.
New work is uncommitted after pushed f429619.

Next: guarded explicit Android session ending-to-score handoff and retained
scene/backend/source/generation checkpoint, then replay credits continuation.
A detached scene's completion is not yet a live session continuation authority.


### Android replay ending-to-high-score session plan (2026-12-09)

Original replay score scene is pushed as d423fce. Add an explicit Android session
entry method requiring the exact current replay ending scene/backend/source,
both-finish ending checkpoint and session-owned published completion checkpoint.
Compare current backend score inputs to both retained receipts before releasing
the ending; capture the full entry tuple and backend identity separately. Bind
the typed original replay score scene through scene_change initialization. Retain
existing host-only names/advance and both-fade behavior without view changes.

Give active replay score scene priority over replay shop/ordinary progress in
backend-change/process routing. Guard callbacks and deferred failures by exact
scene ID, backend ID, source and progress generation. Completion requires the
owner's current scene checkpoint to equal the current backend score checkpoint;
retain a separate copied session checkpoint tied to the frozen entry tuple.
Read access revalidates current scene/backend/provider/owner receipt. Repeated
entry is idempotent only for that current scene. Stop clears scene, entry, receipt
and entering flags. Scene replacement/disconnect/source loss cannot continue.
Cheap process ownership/route checks must not add full filesystem checks every
frame; full receipt checks occur at explicit entry/completion/access boundaries.

Do not auto-prepare comparison, profiles or publication, auto-enter scores,
route credits, allocate an epoch or resume flight. Existing black ending-to-score
frame and original scene are approved; no new frontend direction/artwork/input
change. Test actual ENet backend/profile receipts with controlled completed-ending
session authority and actual typed score scene: refusal before session publication,
slow guest entry, both-finish receipt, exact-once scene transition, copied results,
release/stop cleanup, stale generation/backend/scene failure callbacks and scene
creation failure. Positive original names/fades already have detached scene tests;
reuse them as regression, and do not imply naturally earned campaign observation.
Use isolated APPDATA, stable source, configured format/lint/resource/diff checks.
Leave new work uncommitted after single authorized commit d423fce.


Session investigation adjustment before implementation: the first real delayed
scene test exposed a live routing gap. An original no-qualification owner sends
Open followed immediately by Ready/Finish; buffering only Open rejects those
valid controls before guest scene entry. Extend early staging with at most 64
follow-up Ready/Edit/Finish packets, bound to the exact first current input tuple
and original deadline. Reconstruct a detached guest probe from Open plus retained
controls to validate ordering/stage/context before appending. Exact duplicate
bytes do not consume capacity or extend time; commits/advance remain forbidden
before actual local readiness. Explicit preparation revalidates source, consumes
Open and follow-ups in order, then settles the real owner. Cleanup drops all
snapshots/packets; no file/owner or automatic guest publication is created by
staging. Add delayed no-qualification scene and existing live buffer regressions.


### Android replay ending-to-high-score session evidence (2026-12-09)

Explicit begin_replay_high_scores now requires Android, the exact current ending
scene/backend/source and both session-owned ending/publication receipts. It
captures a full current entry tuple, releases the ending, initializes the typed
original replay score owner and gives it process/backend-change priority. Entry
is idempotent only for the same current owner; ending re-entry is denied while
scores are active. Callbacks/deferred failures check scene/backend/generation;
completion compares the original owner's current receipt to backend agreement.
replay_session_high_score_checkpoint returns a copied current held receipt;
source/scene/backend loss revokes it and stop clears entry/scene/checkpoint.
The original screen/layout/input/fade implementations are unchanged. No automatic
comparison/profile/publication/score entry or credits transition is scheduled.

The delayed original no-qualification scene exposed and fixed the previous live
Open-only staging gap. Guest staging now binds the exact current published input
pair, retains Open plus at most 64 validated Ready/Edit/Finish controls, and
reconstructs a detached original guest flow to check every appended packet.
Duplicate bytes neither consume slots nor extend the first deadline. Host commit/
advance before actual guest readiness remains invalid. Explicit guest preparation
revalidates, replays the retained controls in order and settles its actual owner.
No pre-entry score owner/file or auto-publication is created. Cleanup clears the
entire queue/source snapshot. Queued Finish still grants no local readiness or
completion before the original local view/fade finishes.

Final build/replay-score-session-verified-report/report_1: actual Godot exit zero,
35 executions, no errors/failures/flaky/skips/orphans. Suite counts are 14 session,
eight connection, eleven scene and two publication executions; these include
inherited repetition, not 35 distinct cases. Three new session cases use actual
typed score scenes/ENet/profile receipts with controlled completed-ending session
authority, testing publication prerequisite, delayed guest/early Ready+Finish,
exactly-once scene entry, copied completion, process priority, stale generation/
backend/replaced-scene callbacks, source/stop cleanup, creation failure and
Back/disconnect through normal session polling. A new direct routed-handler case
fills all 64 edit slots, checks duplicate/deadline behavior and overflow without
creating a guest writer/file. Existing scene cases retain original keyboard names,
real host files, guest final-fade hold and release/disconnect checks; publication
and other connection regressions pass unchanged.

Investigation first corrected a test type inference error, then traced actual
Open/Ready/Finish rejection and fixed the production staging gap. A Back test
initially disabled both the fixture's inherited transport-change notification
and session polling; enabling normal session polling for that case fixed its
missing guest disconnect observation. The final run is clean. Controlled positive
cash/history and completed-ending contracts remain structural fixtures, not a
naturally earned campaign observer journey. Same-process VGA is not independent
physical-phone visual proof. APPDATA/temp profiles are build-isolated and shared
metadata/score memory restored.

All four changed/new GDScript files pass configured formatter/linter/resource
reference and diff whitespace checks. No Rust/gameplay/RNG/timing, new epoch/
flight, normal profile or phone/internet/exported-package handover. New work stays
uncommitted after pushed d423fce.

Next: source-bound replay credits/post-score routing using the retained session
score checkpoint and approved original both-phone/host-skip credits, preserving
both final fades. Automatic terminal/Statistics/application/comparison/profile
scheduling and naturally earned campaign integration remain later work.


### Replay post-score credits route/agreement plan (2026-12-09)

Replay score session ownership is pushed as 2982757. Implement the next backend
boundary before scene/session routing: a pure replay post-score builder requires
the validated replay high-score input tuple and sealed local both-finish score
checkpoint (context/role/ending/publication/stage match). Reuse maintained original
post-score eligibility: credits only for episode >2 and jump_back_to_episode1;
reuse the original descriptor/cosmetic seed. Bind route to local score/publication
and shared replay effect/application/ending provenance, retain held/no-reward flags.
Local receipt identities must not alter the shared credits descriptor/control hash.
Pure seals grant no live authority: backend getter must fetch current score and
input receipts, including native profile/file and host score-file ownership.

Add ORC1 fixed 72-byte credits framing and bounded startup/gameplay dispatch.
Reuse maintained CreditsConnection/Pages for both Ready, host skip, and both final
finish receipts. Explicit preparation owns a current local route; current route
comparison gates actions/readback/receipt/settle. Allow one validated early Ready
for an explicitly completed local score route, retaining exact route/bytes and
original bounded deadline with idempotent duplicates. It creates no credits owner,
view or persistence; explicit preparation consumes it. Reject wrong context/domain/
page/source, timeout, or pre-score controls. Poll only deadlines/flow timers; clear
owner/route/early state on stop/mini-game cleanup. No session transition, credits
view, reward, next episode or new epoch/flight authority in this step.

Test pure prerequisite/role/resealed mismatch and original credits/no-credits
condition, deterministic descriptor/copy behavior without RNG consumption. Use
actual ENet backend/native-profile/high-score completion with controlled synthetic
wrap inputs to exercise slow guest preparation, early Ready, host-only skip,
committed page and both finish receipts; no-credits and source revocation refuse
activation, early timeout creates no guest owner. Test ORC1 isolation and startup
fixed-size forwarding. Restore score/metadata, isolate APPDATA, keep source stable,
run relevant score/credits regressions, format/lint/resource/diff checks. Positive
wrap provenance remains structural, not a naturally earned observer campaign.
Use the approved original both-phone/host-skip direction when later wiring scenes.
Leave new work uncommitted after the single authorized commit 2982757.


### Replay post-score credits route/agreement evidence (2026-12-09)

network_mini_game_replay_post_scores.gd now binds validated replay score inputs
to sealed local score completion/context/role/stage and reuses maintained original
post-score eligibility/credits descriptor composition. The route retains original
episode >2 plus jump-back condition, shared cosmetic seed and held/no-reward state,
with explicit replay ending/effect/application/publication/score-checkpoint lineage.
Local publication identities stay outside the shared credits descriptor. Backend
replay_post_score_route fetches actual current receipts; seals alone do not grant
live source or persistence authority.

Explicit backend replay credits APIs reuse maintained CreditsConnection/Pages with
ORC1 fixed 72-byte startup/gameplay routing. Current local route gates prepare,
actions, committed page, settlement and copied finish receipt. One matching early
Ready is staged without owner/view/file; duplicates keep the original deadline
and explicit preparation consumes it. Timeout/stop clears early route/packet and
owner. Host skip requires both readiness; completion waits for both finish
receipts. Polling only advances timers. A source query may synchronously invalidate
and clear the owner; _replay_credits_current retains/rechecks owner identity and
nonempty current route to return safely on that cleanup path.

Final build/replay-credits-final-report/report_1: actual Godot exit zero, twelve
cases, no errors/failures/flaky/skips/orphans. Three new replay cases cover pure
receipt/context/role mismatch and original credits/no-credits condition without
RNG consumption, actual ENet slow guest explicit preparation/early Ready/host-only
skip/both finish receipts, copy/source-loss behavior and no-credits/early timeout.
Four startup cases include fixed 72-byte ORC1 forwarding. Five maintained credits
cases cover all five original endings, original seeded scroll frames, host skip/
both final fades, wrong/early commits/assets and release during final fade.
Ancestor suites are excluded; these twelve cases are not inherited repetitions.

An initial task-specific run was stopped to correct a test's private readiness
field name. The next run exposed the owner-cleared-during-validation edge case,
which was fixed before the clean final run. The replay wrap is a deliberately
synthetic qualifying ending/publication provider over real isolated native
profile evidence and host score files, not naturally earned observer provenance.
New replay tests drive backend finish receipts, not a live replay credits scene;
maintained original credits tests supply frame/fade regression evidence. No
per-phone visuals or full campaign completion are claimed. APPDATA/files are
build-isolated and shared score/metadata state restored.

All six changed/new GDScript files pass configured formatter/linter/resource
reference and diff whitespace checks. No credits scene/session transition,
renderer/layout, reward/profile effect, new epoch/flight, Rust/gameplay/RNG/timing,
normal profile or physical-phone/internet/exported-package handover. New work
stays uncommitted after pushed 2982757.

Next: replay-owned adapter for the approved original both-phone host-skip credits
scene with both final fades, then guarded session score-to-credits/no-credits
handoff and retained post-score receipt. Automatic campaign/profile scheduling,
reward/next-episode continuation and earned observer integration remain pending.


### Original replay credits scene ownership plan (2026-12-09)

Route/agreement is pushed as 0fb6032. Add a typed replay credits owner subclass
using the original CreditsOwner's existing virtual connection hooks. Bind exactly
one current required replay post-score route and decision one, rejecting released,
failed/rebound/noneligible inputs. Override only descriptor/prepare/action/page/
completion mapping to replay backend APIs; no copied renderer or generic overlay.
Every hook remains tied to the captured local route, including publication/score
receipts, so replaced ownership cannot silently rebind an in-flight credits view.

Expose a copied held scene checkpoint only after this owner's actual local final
fade/finish and both peer finish receipts, retaining route identity and validated
original credits receipt. A protocol-only receipt cannot bypass local view state.
Release/Back/source loss/disconnect cancels input, signals and receipt access;
stale callbacks must not republish completion. Existing source owner behavior
provides this lifetime; keep base/original classes unchanged. Preserve the already
approved original both-phone scrolling credits with host-only skip and both fades.

Test real ENet replay backend and actual original scrolling renderer/input with
controlled synthetic wrap provenance and isolated real profile/score files. Hold
the guest final fade while host finishes, assert neither scene checkpoint reports
early, then let the original fade finish and compare current receipts/copies.
Check host-only skip, guest release during final fade, source/disconnect cleanup,
no-credits/pre-score rejection and signal/input release. Instantiate the typed
packed scene for coverage; test subclasses may hold the fade but call original
fade/render methods. Run original credits frame/fade tests, source-bound backend
regressions, format/lint/resource/diff checks and stable isolated APPDATA. No
session transition, automatic scheduling, reward/epoch/flight or device/build
handover. Leave new work uncommitted after single authorized commit 0fb6032.


### Original replay credits scene ownership evidence (2026-12-09)

The typed network_mini_game_replay_credits_owner scene now subclasses the original
CreditsOwner through its virtual connection hooks. It binds one current required
replay post-score route/decision, rejects rebind/released/noneligible sources and
maps preparation, descriptor, actions, page commits and completion to replay APIs.
No renderer, scrolling, palette, ship artwork, fonts, input or fade implementation
was copied or changed. Host skip and guest wait retain the approved original flow.
The copied replay_credits_scene_checkpoint requires local original final fade/
finish, reported completion, current route and the exact backend credits receipt.
A protocol-only receipt grants no early scene checkpoint. Release/source loss/
Back/disconnect suppress later completion and preserve original input/signal cleanup.

Final build/replay-credits-scene-final-report/report_1: actual Godot exit zero,
nine cases, no errors/failures/flaky/skips/orphans. Four new real ENet typed scene
cases exercise actual original scroll/input and host skip, a held guest final fade
blocking both scene checkpoints, unchanged isolated native/score file hashes,
copied receipts, release/rebind refusal, cancellation during the guest final fade,
noneligible route refusal, source revocation and explicit disconnect cleanup.
Five maintained credits cases also pass, covering all original episode conditions,
seeded original frame parity, both-ready skip/final fades, missing assets/invalid
commits and release during fade. Ancestor suites are excluded; these nine cases
are not inherited repetitions. An initial test expected source_changed, while
maintained validation correctly closes the backend first and reports session_closed;
that assertion was corrected before the clean final run.

The production packed scene is instantiated directly; the held guest test changes
only fade waiting and calls the original fade afterward. Positive wrap inputs
remain controlled synthetic ending/publication contracts over real isolated native
profile evidence/host score files, not naturally earned campaign observation.
Same-process VGA is not independent phone visual proof. APPDATA/temp files are
build-isolated and shared score/metadata restored; queued view cleanup gets two
frames before teardown. Both new GDScript files pass configured format/lint;
scene/script resource references and diff whitespace pass.

No session credits transition, automatic scheduling, reward/next-episode/profile
effect, new epoch/flight, mechanics/RNG/timing/Rust, normal profile or device/
internet/exported-package handover. New work remains uncommitted after pushed
0fb6032. Next: explicit guarded session score-to-credits/no-credits handoff using
the retained score scene checkpoint, then a held post-score receipt after both
credits fades. Reward/next-episode and automatic campaign scheduling remain later.


### Replay session score-to-credits/no-credits plan (2026-12-09)

Original replay credits scene is pushed as 3f459b1. Add explicit Android session
begin_replay_post_scores requiring its exact current score scene/backend/source,
retained entry tuple and scene-owned score completion matching backend agreement.
Capture the current source-bound backend route. For no-credits endings, retain
the existing original score scene and publish a held no-credits post-score checkpoint
without creating a credits owner/scene. For credits endings, increment generation,
release the score view, initialize the typed original replay credits scene and
retain the score entry/checkpoint as its prerequisite. Existing black frame and
approved original host-skip/both-phone scrolling presentation stay unchanged.

Give replay credits priority in process/backend-change handling. Guard callbacks,
deferred failures and receipt getters with exact scene/backend/source/generation.
Credits completion must include the scene-owned actual final-fade checkpoint and
current matching backend receipt/route. Copied held post-score output binds route,
score receipt and credits scene receipt (empty only when not required). Explicit
entry/retry must be exactly-once/idempotent; source/scene/backend replacement,
Back/disconnect and stop revoke/clear authority. Preserve cheap existing route
hints in frame polling; full input/file receipt checks remain at explicit boundaries.
Prevent backward ending/score re-entry after post-score routing. No automatic
entry, reward application, next episode, new epoch or resumed flight yet.

Test actual ENet/typed scene session routing for both branches, publication/score
receipt prerequisite, slow guest, held final fade, exact-once entry, copied held
output, stale callbacks and scene creation failure. Bootstrap the already completed
score protocol using controlled source contracts and actual typed score owner;
do not claim full UI score entry/earned observer traversal. Credits tests use
original renderer/fades with only a guest hold. Include Back/disconnect cleanup
and retained no-credits scene/source revocation. Use isolated APPDATA/native and
score files, restore shared state, stable source, configured format/lint/resource/
diff checks and existing credits/score session regressions where appropriate.
Leave new work uncommitted after the single authorized commit 3f459b1.


### Replay session score-to-credits/no-credits evidence (2026-12-09)

Explicit Android begin_replay_post_scores now consumes the current scene-owned
score checkpoint and current replay route. A no-credits route retains the exact
original score scene and creates no credits owner/view. A credits route increments
generation, releases that score owner and initializes the typed original replay
credits scene, retaining source/score prerequisites. Repeated entry is idempotent
only for the exact current route/scene. Backward score/ending entry is blocked after
routing. Credits has process/backend-change priority and uses existing cheap
route hints for frame scheduling, with full receipt validation at explicit boundaries.

replay_session_post_score_checkpoint binds copied route/high-score/credits-scene
receipts and held state. Credits output requires the scene's actual local fade
checkpoint and matching current backend finish receipt; no-credits output requires
the still-current retained score owner and empty credits evidence. Scene/backend/
source/generation guards cover completion and deferred failure; stop clears all
post-score state. Old score completion callbacks cannot overwrite the new held
status. No automatic entry, reward/next-episode effect, new epoch or flight resumes.

Validation passed with both actual Godot exits zero and no errors/failures/flaky/
skips/orphans: build/replay-credits-session-report/report_1 has four new cases;
build/replay-credits-session-regression-report/report_1 has three existing score
session cases. Ancestor suites are excluded; seven distinct cases, no inherited
repetition. New cases use actual ENet, typed score and credits scenes, held guest
final fade and isolated native/score files. They verify score prerequisite and
Android gate, no-credits exact scene retention/no credits owner, delayed guest
entry, both-fade completion, exact-once/retry/copy behavior, process priority,
stale generation/backend/replaced-scene callbacks, scene creation failure and
Back/disconnect cleanup. Existing tests preserve prior ending/publication-to-score
entry, failure, copied receipts and Back behavior.

The test bootstraps controlled already-completed score protocol, then instantiates
its actual typed score owner; it does not replay full UI name entry or naturally
earned campaign observation in the new session case. Positive wrap provenance is
synthetic over real isolated profile/score evidence. Original renderer/input/fades
remain unchanged; the guest test only holds its final fade before calling the
original fade. Same-process VGA is not independent phone visual proof. APPDATA/
files are build-isolated, shared score/metadata restored and queued teardown allowed
two frames. Both changed/new GDScript files pass configured format/lint/resource
reference and diff whitespace checks.

No renderer/layout, mechanics/RNG/timing/Rust, normal profile, device/internet or
exported-package handover. New work stays uncommitted after pushed 3f459b1. Next:
source-bound replay reward/next-episode continuation from the held post-score
checkpoint, reusing the maintained approved original reward rules after source/
parity audit. Automatic campaign/comparison/profile scheduling and naturally
earned observer integration remain pending.


### Replay reward provenance/proposal plan and rule audit (2026-12-09)

Session post-score ownership is pushed as 83915ab. Maintained
network_episode_reward.equipment_outcome remains the approved rule: explicit wrap
roll 0..5, win only on zero; P1 first five equipment bytes [2,23,1,24,1], P2 rear
weapon byte 24 only. P1 rear power is co-op lives and becomes one; P2 powers/lives,
other equipment, cash and carry remain unchanged. Prior express approval covered
this original adaptation, including unavailable frozen c-final equivalence. This
step reuses that exact pure function and adds no entropy draw or live mechanics
application; no new reference-parity claim is made.

Implement a detached replay reward context requiring a valid full replay campaign
application/state, current replay high-score input tuple/completion and required
credits receipt. Validate ReplayPostScores.build and plan/application/state linkage,
then reuse maintained RestoredReward.context with the canonical original post-score
route. Retain full local evidence separately, but derive a shared prerequisite
from common ending/application/effect/stage/credits identities. Player-local profile
and score receipt hashes must not diverge the shared reward proposal across peers.
Build an immutable replay-domain outcome for a supplied roll using maintained
RestoredReward.build/equipment_outcome and explicit replay shared prerequisite/
application/effect/original-campaign lineage. Validate by exact recomputation.

Add only a read-only backend context accessor: actual current campaign application,
installed state, score/input/credits receipts and running/source identity must all
remain valid. Structural dictionaries alone grant no live authority. No agreement
wire, random draw, profile write, saved-state mutation, reward application, scene,
next-episode load or epoch/flight change. Next steps add peer comparison and bind
actual session post-score receipts before any future application.

Test native-derived controlled no-wrap/resealed wrap sources, all six outcomes,
original byte equivalence, full-width signed cash/carry preservation, independent
peer-local receipts yielding identical shared outcomes, source/copy/receipt/application
rejections and unchanged global RNG. Test the actual backend refuses when current
replay application/installed state is missing; keep positive ownership caveats
explicit. Run maintained original reward regressions, isolated native profile files
and APPDATA, configured format/lint/resource/diff checks with source stable. Leave
new work uncommitted after the single authorized commit 83915ab.


### Replay reward provenance/proposal evidence (2026-12-09)

network_mini_game_replay_reward.gd now requires full valid replay application/
installed campaign values, validated replay high-score inputs/completion and
accounted credits. It derives the canonical original post-score context through
maintained RestoredReward.context while retaining full local replay evidence.
A separate shared prerequisite excludes player-local profile/score receipt hashes
but binds common ending/application/effect/original-campaign/stage/credits lineage.
Replay-domain immutable outcomes reuse maintained RestoredReward.build and exact
approved equipment_outcome for a supplied roll. No RNG/entropy is drawn, saved
state is not changed and no agreement/application/load authority is granted.

The read-only backend replay_reward_context accessor requires current actual
replay campaign application and matching installed state, live profile/input/
score/credits receipts and retained application/state identity. Missing application
cannot be bypassed by an already completed score route. Pure seals alone do not
supply that ownership. Peer reward comparison will consume the common prerequisite;
local context remains distinct for each peer's verified profile/score evidence.

build/replay-reward-report/report_1: actual Godot exit zero, eleven cases, no errors/
failures/flaky/skips/orphans. Four new replay cases verify all supplied wrap rolls
and no-wrap sentinel against maintained original outcomes, exact approved winning
bytes including P1 rear-power/lives one and unchanged P2 powers/lives, full-width
signed cash/carry preservation, source/copy isolation and unchanged global RNG.
Different player-local profile hashes/score receipts yield distinct local context
hashes but identical shared prerequisites and all six outcomes. Rehashed wrong
application/state/completion/credits/source/outcome proposals are rejected. An
actual ENet/profile-backed completed score fixture still cannot export a reward
context without owned actual replay application/installed state, and its files
stay unchanged. Seven existing original reward tests also pass, covering original
roll/equipment, unbiased entropy handling, retained-choice/send agreement, actual
ENet, timeout/conflicts/stale traffic and equipment/life-byte boundaries. Ancestors
are excluded; eleven distinct cases, no inherited repetition.

Positive replay contexts are native-derived controlled application/ending fixtures;
wrap provenance is synthetic and positive live backend ownership/earned observer
integration is not claimed. Frozen c-final remains unavailable as recorded in the
prior approved audit; these tests establish maintained-rule reuse, not new frozen
C parity. APPDATA/profile files are build-isolated and shared metadata/score/cache
state restored. All three changed/new GDScript files pass configured format/lint,
resource reference and diff whitespace checks.

No actual replay draw, wire/peer reward agreement, live reward/state/profile
application, next-episode load, UI change, new epoch/flight, Rust/mechanics/timing,
normal profile or device/internet/exported-package handover. New work remains
uncommitted after pushed 83915ab. Next: replay-specific peer reward agreement with
one retained host roll/common proposal and independent current local provenance,
then session post-score binding and source-bound next-episode continuation.


### Replay reward peer agreement plan (2026-12-09)

Reward proposal is pushed as 19a2603. Add replay-specific agreement/codec/backend
APIs reusing maintained original offer/ack/commit and unbiased roll_from_bytes.
Use ORR1 fixed 96-byte framing distinct from ordinary/restored rewards. Agreement
binds independent current local reward-context providers, validates role/session/
epoch/tick/decision one and uses the shared replay prerequisite as wire identity.
Revalidate exact local provenance before propose/receive/send/result/checkpoint;
copy held outcome/receipt only after original commit/send boundaries. Poll only
timers, not files. No peer-local receipt hash may diverge the shared proposal.

Backend explicit preparation retains one owner/choice: host wraps draw Crypto
entropy once through maintained unbiased selector, non-wrap uses -1 without a
draw, guest never draws. Invalid/rejected entropy fails without fallback. Repeated
prepare must not reroll. One validated source-bound early guest offer may wait
without creating an agreement or drawing entropy; duplicates keep the original
deadline, explicit guest preparation consumes it. Require matching current source
before routing. Ignore foreign session/prior epochs; reject malformed/future/
conflicting/premature traffic. Clean owner/source/early state on stop/reset and
route fixed-size ORR1 through startup/gameplay. Source loss/send/timeout denies
outcome export; no live equipment/profile/state application or epoch/flight change.

Test queued and actual ENet backend agreement with independently supplied valid
local replay contexts, different local receipts/common outcome, slow guest offer,
all send boundaries, first-roll retention, wrong role/domain/context/source,
source revocation, timeout, invalid entropy and no-wrap zero draws. Positive live
providers are controlled contracts; actual application/observer authority remains
covered by prior refusal tests, not claimed by these handshake fixtures. Preserve
metadata/cache/source and global RNG, isolate APPDATA/files, run original reward
and startup regressions plus configured format/lint/resource/diff checks with
stable source. Next step binds actual session post-score checkpoints and then
source-bound next-episode preparation. Leave new work uncommitted after 19a2603.


### Replay reward peer agreement evidence (2026-12-09)

Replay reward agreement/ORR1 codec/backend APIs now reuse the maintained original
offer/ack/commit and send boundaries. Each agreement captures an independent
validated current local replay reward-context provider; wire identity is the common
shared prerequisite rather than a player-local receipt. Exact local provenance is
rechecked before propose/receive/send/result/checkpoint. Copied agreement receipts
retain local source/context plus shared outcome identity and held state.

Explicit backend preparation draws Crypto entropy once only for the host's wrap,
using maintained unbiased roll_from_bytes; non-wrap uses -1 without entropy and
the guest never draws. Repeated preparation settles the retained choice without
rerolling. Invalid/rejected entropy has no fallback. One locally validated early
guest offer retains exact source/bytes/deadline without an owner or draw; explicit
guest preparation consumes it. Exact duplicates do not extend the deadline.
ORR1 routes separately through fixed 96-byte startup/gameplay forwarding. Polling
only checks timers; stop/reset clears owner/early source/packet/deadline. Source
loss/send failure/timeouts deny outcome export. No equipment/state application,
profile write, next-episode preparation or epoch/flight activation is added.

Final build/replay-reward-agreement-final-report/report_1: actual Godot exit zero,
sixteen cases, no errors/failures/flaky/skips/orphans. Five new queued/actual ENet
replay cases verify different local receipt contexts/common outcomes, all original
send boundaries and copied held checkpoints, wrong role/domain/context/premature
ACK and send refusal, slow guest explicit preparation, duplicate early offer and
first-roll retention. Host wrap draws once, guest/non-wrap never draw; invalid
entropy/source revocation/early timeout cannot export a result. Direct routed
handler checks ignore foreign/prior context, reject a future epoch and preserve
early deadline/state without guest draw. Global RNG, Game metadata/local pending
queue and empty live campaign state remain unchanged during agreement. Seven
maintained original reward cases and four startup cases also pass, including
ORR1 96-byte forwarding. Ancestor suites are excluded; no inherited repetitions.
An initial discovery error from a test constant colliding with an ancestor was
fixed before the clean runs.

Positive replay handshake providers are controlled valid independent contexts
built from native-derived/synthetic-wrap fixtures with isolated profile evidence;
they override live context acquisition and do not prove actual application/observer
ownership or UI/session traversal. Prior production accessor refusal tests retain
that boundary. Actual ENet is used for backend packet delivery, not a physical
phone/internet test. APPDATA/profile files are build-isolated and shared metadata/
cache restored. Six changed/new GDScript files pass configured format/lint/resource
reference and diff whitespace checks.

No session-owned post-score-to-reward handoff, live equipment application, new
frontend, Rust/mechanics/timing changes, normal profile, device/internet or exported
package handover. The approved reward equipment rule and unavailable frozen
c-final caveat are unchanged. New work remains uncommitted after pushed 19a2603.
Next: explicit current session post-score receipt binding to this held reward
agreement, then source-bound next-episode proposal/load progression. Automatic
campaign/profile scheduling and earned observer integration remain pending.


### Session replay post-score-to-reward binding plan (2026-12-09)

Peer reward agreement is pushed as e9b7ada. Add explicit Android session reward
preparation requiring the actual current session post-score checkpoint (including
original credits scene/fades when required). Validate current reward context and
its exact local inputs/completion/credits against the retained score entry and
post-score route; a common shared hash alone is insufficient. Capture backend ID,
current owner scene ID, progress generation, full local source and post-score
checkpoint before calling existing backend preparation. Retry is idempotent for
that exact binding only and must not reroll.

Observe backend changes through a guarded deferred refresh rather than adding
filesystem validation to frame polling. Refresh only the captured backend/scene/
generation and current source/post-score binding. Build a copied held session
reward checkpoint containing post-score/source/shared identities, exact backend
agreement receipt and independently validated immutable outcome. Reject receipt
or outcome mismatch; getters revalidate current ownership and backend result.
Stop clears binding/checkpoint/queued observation, stale callbacks cannot recreate
it, source/scene/backend replacement revokes readback. Preserve the existing held
original score/credits scene; no automatic preparation, new UI, equipment/profile
application, next-episode load or new epoch/flight. Duplicate old post-score finish
callbacks must not overwrite later reward status.

Test real ENet/session with typed retained score/credits scenes and independent
valid reward providers assembled from controlled replay application evidence.
No-wrap requires explicit preparation/no draws; credits path refuses during held
guest final fade and draws once only after both completed session checkpoints.
Test alternate valid local receipt rejection despite same shared lineage, slow
guest, retry/copy behavior, stale generation/backend/scene observation, source
revocation, stop and old callback guards. Positive application ownership remains
controlled; no earned observer/full campaign claim. Run existing credits-session
and reward-agreement regressions as appropriate; use isolated APPDATA/files,
restore shared state, stable source, configured format/lint/resource/diff checks.
Leave new work uncommitted after the single authorized commit e9b7ada.


### Session replay post-score-to-reward binding evidence (2026-12-09)

Explicit Android prepare_replay_session_reward now requires the current session
post-score scene/checkpoint and an independently valid reward context whose exact
local inputs, score completion, credits and route match that checkpoint. Alternate
valid local profile evidence with the same shared lineage is rejected before
backend preparation. Binding captures backend/scene/generation, full local source
and copied post-score evidence. Retry preserves that exact binding and retained
backend choice, without rerolling or replacing the original held scene.

Backend changes schedule a generation/backend/scene-guarded deferred observation,
not per-frame filesystem checks. replay_session_reward_checkpoint exports copied
held data only after the current immutable outcome validates and the backend
agreement receipt exactly matches source/shared/outcome/context identity. Source/
scene/backend replacement denies readback; stop clears binding/checkpoint/queued
observation and stale callbacks cannot recreate them. Existing post-score finish
is retained once so duplicate old credits completion cannot overwrite reward status.
No new screen, automatic reward preparation, equipment/profile application,
next-episode loading or epoch/flight activation is introduced.

Validation passed with both actual Godot exits zero and no errors/failures/flaky/
skips/orphans: build/replay-reward-session-report/report_1 has three new cases;
build/replay-reward-session-regression-report/report_1 has four existing credits
session cases. Ancestors are excluded; seven distinct cases, no inherited repeats.
New actual ENet/typed scene/session cases test no-wrap explicit preparation/zero
draws, alternate local receipt refusal, slow guest, retry/copy behavior and held
outcomes without installed campaign mutation. Wrap preparation is denied during
the guest's original final fade, then allows exactly one host draw after both
session post-score checkpoints; global RNG and Game metadata/pending queue stay
unchanged. Stale observer generation/backend/scene, scene replacement, source
revocation, stop and late old credits completion cannot recreate/overwrite the
held receipt. Existing no-credits/credits entry, both fades, stale callbacks,
creation failure and Back/disconnect cases remain green.

The replay application source is deliberately supplied from native-derived
controlled application evidence rather than actual owned live backend application;
wrap presentation is synthetic while saved cash/history stay unchanged. Positive
results prove session/receipt/protocol coupling, not a naturally earned observer
or full campaign journey. Actual original credits renderer/fades are used, with
only a guest final hold; same-process VGA is not independent phone visual proof.
APPDATA/native/score files are build-isolated and shared state restored. Both
changed/new GDScript files pass configured formatter/linter/resource reference and
diff whitespace checks.

No live reward/equipment/profile mutation, new frontend, Rust/mechanics/timing,
normal profile, phone/internet or exported-package handover. New work stays
uncommitted after pushed e9b7ada. Next: source-bound replay next-episode proposal
from this held session reward checkpoint, followed by peer agreement and original
next-episode entry/loading. Automatic campaign/profile scheduling and earned
observer integration remain pending.


### Replay next-episode proposal audit and plan (2026-12-09)

Session reward binding is pushed as c72cb52. Maintained
network_mini_game_next_episode projects section one using next episode, saved
initial difficulty, rewarded P1 ship, saved alive/cube inputs, two-player true and
timed zero. It preserves active saved difficulty, full-width cash, carry and
initial history, marks repeated on wrap, and supports native shop/level entry only.
Reuse that implementation unchanged through a detached replay wrapper: independently
validate replay context/outcome, recompute the equivalent canonical maintained
reward for the same retained roll, invoke the existing native projector, then
replace only proposal domain/prerequisite/reward identifiers and attach explicit
replay application/effect/original-campaign lineage. Full equipment/cash/history/
script/entry values must stay identical to the maintained projection. No new
mechanics/timing adaptation or frozen-reference parity claim.

Proposal shared identity must exclude local profile/score receipts. Require an
explicit supplied 16-hex seed, no random selection, and valid replay outcome. Native
availability/unsupported entry failures return empty. Expose a read-only backend
plan accessor requiring current reward agreement result/context and revalidate both
after projection. Expose a session preview only after its current scene-owned held
reward checkpoint, independently validate the returned proposal and recheck the
same session checkpoint afterward. Do not cache/mutate session progress or apply
settings/reward, switch scenes, load/adopt a runner, allocate epochs or add wire
agreement in this step. Next step will agree a retained shared seed/proposal.

Test actual native campaign projection via recording oracle for no-wrap and every
wrap roll, exact eight script args, active-vs-initial difficulty preservation,
rewarded equipment, cash/carry/history, native entry and source immutability/global
RNG. Different valid local receipts must produce identical proposals. Test wrong
seed/reward/source/plan, unavailable episode and unsupported native entry refusal.
Test guarded backend/session preview via real ENet/typed retained scenes using
controlled replay application providers, including pre-agreement refusal and copy/
source/scene revocation. Avoid earned observer/full campaign/device claims. Use
isolated APPDATA/files, stable source, configured format/lint/resource/diff checks
and maintained reward/next-episode regressions where useful. Leave new work
uncommitted after the single authorized commit c72cb52.


### Replay next-episode proposal evidence (2026-12-09)

network_mini_game_replay_next_episode.gd now validates replay source/reward and a
supplied 16-hex seed, recomputes the same canonical maintained reward for that
retained roll and delegates unchanged native projection to RestoredNext. It then
changes only domain/prerequisite/reward identifiers and adds replay application/
effect/original-campaign lineage. Settings, equipment, cash/carry/history, script
arguments, entry and supported shop/level condition remain the maintained values.
Different local profile/score receipts produce the same shared proposal. No seed
is drawn, reward applied or live campaign mutated.

Read-only backend replay_next_episode_plan requires current reward agreement and
source, and rechecks both after projection. Session replay_session_next_episode_preview
requires its current scene-owned held reward checkpoint, independently recomputes
the plan and rechecks that checkpoint. Returned data is copied; session generation,
scene/progress/status, files and reward choice remain unchanged. No plan wire,
peer agreement, announcement/scene transition, loader/adoption or epoch/flight
authority is introduced.

build/replay-next-proposal-report/report_1: actual Godot exit zero, four distinct
cases, no errors/failures/flaky/skips/orphans. Three detached native-oracle cases
cover no-wrap and all six wrap outcomes, exact eight native script arguments,
maintained full projection field equivalence, saved active/initial difficulty,
rewarded ship/equipment, full-width cash/carry/history, source immutability and
unchanged global RNG. Independent local receipts yield identical proposals;
invalid seeds/rewards/sources/resealed plans, unavailable episode and unsupported
native entry refuse projection. The fourth actual ENet/session/typed held scene
case refuses pre-agreement preview, verifies copied same-seed plans on both peers,
unchanged scene/generation/status/files/Game metadata/RNG/live campaign state and
source/scene revocation. Ancestor suites are excluded, no inherited repetition.

Positive source/application and completed-score provenance remains controlled;
wrap context is synthetic. Actual native campaign parser/availability checks and
original typed held score scene are used, not earned observer/full campaign
traversal or physical-device performance proof. The native oracle directly compares
against maintained RestoredNext, not unavailable frozen c-final. APPDATA/native/
score files are build-isolated and shared state restored. All five changed/new
GDScript files pass configured format/lint/resource reference and diff whitespace
checks.

No actual reward/equipment/profile mutation, UI change, new seed draw, new epoch/
flight, Rust/mechanics/timing change, normal profile or device/internet/exported
package handover. New work stays uncommitted after pushed c72cb52. Next: replay
next-episode peer agreement with one retained host seed/proposal and independent
current source/reward verification, then session-owned original announcement and
entry/loading. Automatic campaign/profile scheduling and earned observer
integration remain pending.


### Replay next-episode seed/plan agreement plan (2026-12-09)

Proposal is pushed as 99924e3. Add replay-specific next-episode agreement and ORJ1
fixed 104-byte codec using maintained offer/ack/commit/send boundaries. Independent
current local providers must supply valid replay reward context, exact agreed reward
and sealed current reward agreement receipt matching role/context/source/shared/
outcome. Bind full local tuple but compare only shared reward/proposal identity.
Reuse the actual replay native projector. Validate source before/after native build
and before propose/receive/send/result/checkpoint; result rederives the native plan.
Polling must remain timer-only.

Backend explicit preparation retains one owner and host seed: Crypto eight bytes
once, guest none, invalid entropy fails without fallback. Repeat preparation cannot
redraw. Add read-only agreed plan/checkpoint APIs. One verified source-bound early
guest Offer may wait without an owner/seed draw; exact duplicate keeps deadline,
conflicts/source loss/timeout fail and explicit guest preparation consumes it.
Route ORJ1 only at exact 104 bytes through startup/gameplay; ignore foreign/prior
contexts and reject future/malformed/premature traffic. Reset/stop clears agreement,
builder lifetime and early state. No session handoff, announcement, settings/reward
application, loader/adoption, new epoch or flight in this step.

Test queued native-derived agreements and actual ENet backend with controlled local
reward providers: distinct local receipts/common plan, all send boundaries, first
seed retention, explicit slow guest, duplicate deadline, invalid entropy/no guest
draw, source/reward/receipt/domain/role/context refusal, native rederivation failure,
timeout and send failure. Keep controlled application/observer caveat explicit.
Run maintained next-episode/startup regressions where useful, isolated APPDATA/files,
restore shared state, stable source, format/lint/resource/diff checks. Next bind
actual session held reward receipt to this agreed plan, then the approved original
announcement/entry flow. Leave new work uncommitted after single commit 99924e3.

### Replay next-episode seed/plan agreement evidence (2026-12-09)

Implemented replay-specific agreement/protocol and explicit backend preparation in
network_mini_game_replay_next_episode_agreement.gd,
network_mini_game_replay_next_episode_protocol.gd and network_gameplay_connection.gd.
ORJ1 is forwarded only at 104 bytes by startup and independently decoded by gameplay.
Current local reward context, outcome and exact sealed agreement receipt bind each
owner. Independent native projection compares one shared plan while keeping local
receipt identities separate. The host captures eight Crypto bytes once; retries
retain the owner/seed, guest draws nothing, invalid entropy fails without fallback.
A verified early guest offer retains its complete source and original deadline;
explicit preparation consumes it. Polling checks timers only. Source changes hide
results; complete results rederive native entry, and stop clears retained ownership.
Copied checkpoints remain held and grant no scene/settings/load/epoch authority.

build/replay-next-agreement-final-report/report_1: actual Godot exit zero,
16 distinct cases, no errors/failures/flaky/skips/orphans. Five new cases cover
queued send boundaries, independent receipts/common plan, copied checkpoints,
native availability revalidation, source loss, invalid and resealed reward receipt,
role/domain/size/future context, premature ACK, failed send, timeout/conflicting
seed, actual ENet slow guest/duplicate deadline/explicit prepare, one host draw,
no guest draw, entropy failure, foreign/stale context and stop cleanup. Seven
maintained next-episode and four startup regressions also pass, including exact
ORJ1 forwarding. An earlier 15-case run passed before adding the final receipt/
future-context case; the final run supersedes it. Ancestor suites excluded.

Positive application/observer/reward provenance is controlled and wrap source is
synthetic. Native campaign projection and real ENet are exercised; no naturally
earned full-campaign path, physical phones, internet or visual/performance proof.
APPDATA is isolated under build/replay-next-agreement-profile. All six changed/new
GDScript files pass configured formatting/lint and resource-reference checks;
diff whitespace passes. No Rust/mechanics/timing, live equipment/profile mutation,
UI/announcement, session binding or loader/adoption added. Work remains uncommitted
after pushed 99924e3. Next: bind the actual current session held reward receipt to
the agreed plan, then the approved original announcement/entry/loading flow.

### Replay session next-episode agreement binding plan (2026-12-09)

Agreement is pushed as 0057bf3. Before any new scene, add explicit Android session
prepare_replay_session_next_episode and copied replay_session_next_episode_checkpoint.
Require the current session reward checkpoint and exact backend source/reward/
agreement tuple. Bind backend ID, actual held score/credits scene ID, progress
generation and full reward receipt before asking the backend to prepare. Retries
must match this binding and reuse the existing agreement/seed. Reject missing or
replaced receipts, unsupported platform, stopping, changed scene/backend/generation.

Observe backend changes through one deferred callback carrying the captured IDs and
generation. No per-frame native/hash work. Revalidate current held reward, local
source tuple, agreed native plan and exact sealed next agreement receipt before
recording a held session checkpoint. Independently validate projection with the
maintained replay builder and recheck current binding after projection. Return
copies and compare against recorded value; source loss hides results. Clear binding,
checkpoint and queued flag in existing progress cleanup; late callbacks do nothing.
No settings, reward equipment, profile, scene transition, loading or epoch authority.

Test actual ENet with existing typed held scene and controlled application/observer
provenance: refuse before session reward, hold slow guest until explicit preparation,
one host seed/no guest draw, exact-once copied agreement/plan, unchanged current
scene/generation/files/metadata/RNG/state, source/scene/backend/generation revocation,
late callback and stop cleanup. Existing reward-session tests cover wrap credits
fade gating; run those regressions with the new suite, isolated APPDATA and stable
source. Format/lint/resource/diff checks and document real evidence/limitations.
Next is approved original announcement ownership; leave this step uncommitted.

### Replay session next-episode agreement binding evidence (2026-12-09)

network_session.gd now exposes explicit Android prepare_replay_session_next_episode
and copied replay_session_next_episode_checkpoint. Preparation requires the current
session reward receipt and matching complete backend source/reward/agreement tuple.
It retains exact scene/backend IDs, generation and receipt before backend prepare;
retries reuse that binding and the retained host seed. Deferred backend observation
checks captured IDs/generation, independently validates the agreed native proposal,
checks the exact sealed local agreement receipt and rechecks current source before
recording. The result stays held on the original score/credits view. Stop clears
binding/checkpoint/queued state, late callbacks are ignored, and changed local source
or ownership hides the result. Recording returns early once complete; public reads
still revalidate current source and native plan. No frame polling was added.

Final source-stable, build-isolated runs both exited Godot zero:
- build/replay-next-binding-final-report/report_1: two new distinct cases, no
  errors/failures/flaky/skips/orphans. Actual ENet plus typed original held score
  scene covers prerequisite refusal, explicit slow guest, one host seed/no guest
  draw, copied same-plan results, retries, unchanged scene/generation/files/metadata/
  global RNG/live campaign state, platform/scene/backend/generation/source guards,
  stale callbacks and stop cleanup.
- build/replay-next-binding-regression-report/report_1: three existing reward-session
  cases pass cleanly, including no-wrap ownership, wrap both-original-credits-fade
  gating, one reward draw, source/deferred cleanup. Ancestor suites excluded in
  separate invocations, five distinct final cases without inherited repetition.

Initial combined run was stopped for diagnosis. Two diagnostic runs exposed test
wait starvation/insufficient callback wait, including secondary empty-result debug
access errors; those are not passing evidence. The final wait observes recorded
checkpoint presence without repeatedly deriving native plans, permits 120 seconds
for the expensive validators between transport frames, and still asserts public
results. Production agreement deadline is unchanged. Tracing was removed. Final
new suite took 3m08s and reward regressions 1m45s on this host. Validation cost and
phone responsiveness need measurement before automatic live scheduling; these runs
are correctness evidence, not performance acceptance.

Positive application/observer/wrap authority remains controlled by existing fixtures.
No naturally earned campaign/observer traversal, physical phones, internet, APK or
exported package handover. APPDATA profiles are build/replay-next-binding-profile
and build/replay-next-binding-regression-profile, not normal player profiles. Both
changed/new GDScript files pass project format/lint/resource checks and diff whitespace.
No Rust/mechanics/timing, live settings/reward/profile application, new frontend,
announcement, load/adoption or epoch/flight authority. Work stays uncommitted after
pushed 0057bf3. Next: approved original replay next-episode announcement ownership,
then entry/loading and automatic orchestration; retain performance investigation.

### Replay announcement control ownership plan (2026-12-09)

Session binding is pushed as fb72eec. Split announcement work at a reviewable
backend boundary before attaching the approved original scene. Add ORA1 exact
72-byte control codec reusing maintained announcement/story controls and a
provider-bound announcement connection. The independent local source tuple binds
current replay reward provenance, agreed next plan and exact local next agreement
receipt. Validate its sealed receipt and independently derive native plan on begin;
context must match the local role/session/epoch/tick/decision. Derive the unchanged
original announcement descriptor from the shared plan. Revalidate full current
source at prepare, action, receive, settle, complete/receipt boundaries; results
copied and held, no settings/profile/load/epoch authority. Timer polling must not
hash/project native state.

Expose explicit backend prepare/action/view/committed/complete/receipt APIs. One
verified source-bound early READY may wait without constructing a retained owner;
exact duplicate keeps deadline, conflict/source change/timeout fail. Explicit
preparation consumes it. Route ORA1 only at exact 72 bytes through startup/gameplay;
foreign/prior context ignored, malformed/future/wrong role denied. Stop/reset clears
owner and early source/deadline. No automatic scene or session transition yet.

Test queued and actual ENet independent native-derived controlled sources: initial
readiness, guest advance refusal, host advance only after both ready, send boundaries,
both finish receipts, copied descriptor/receipt, source/receipt/context/domain/role
refusal, slow guest explicit preparation, duplicate deadline, early timeout and stop.
Run existing announcement/startup regressions, isolated APPDATA and stable source.
Format/lint/resources/diff and document actual results and controlled provenance/
performance limits. Next attach the approved original both-phone host-advance scene
to current session binding, then entry/loading; leave work uncommitted.

### Replay announcement control ownership evidence (2026-12-09)

Implemented network_mini_game_replay_announcement_connection.gd, separate ORA1
72-byte protocol and explicit network_gameplay_connection.gd source/prepare/action/
view/committed/complete/receipt APIs. Local providers bind full current reward and
next-plan agreement evidence. Begin validates exact sealed local receipt and native
projection; actions/receive/send/results recheck current provider identity. The
unchanged maintained announcement descriptor/pages supply readiness, host advance
and both finish agreement. Copied receipt remains held and disappears on source
loss. Timer polling checks page/early deadlines only. Startup forwards ORA1 only
at exact size. One independently verified early READY retains source and deadline;
explicit preparation consumes it, duplicate does not extend it, and reset clears
owner/early state. No scene was attached and no session transition was added.

build/replay-announcement-report/report_1: actual Godot exit zero, 13 distinct cases,
no errors/failures/flaky/skips/orphans; four new replay-control cases, five maintained
announcement connection/view-owner cases and four startup regressions. Ancestor
suites excluded. Native-derived queued cases cover independent common descriptor,
host request held until both ready, guest advance refusal, send boundaries and both
finish receipts, copied receipt/source loss, resealed receipt mutation, wrong domain/
role/size/future context and failed send. Actual ENet covers prerequisite refusal,
explicit slow guest preparation, duplicate deadline, host advance/both finish,
unchanged retained seed counts/live campaign state, source loss, early timeout,
foreign/stale packet handling and stop cleanup. Existing owner tests retain their
original fade and scene ownership regressions; replay-specific original scene/fades
are not yet attached or proven. All six changed/new GDScript files pass configured
format/lint/resource-reference and diff whitespace checks.

Positive replay application/observer/reward provenance remains controlled, wrap
synthetic, with actual native campaign projection and ENet. No earned full campaign,
per-phone visual/performance, internet, APK or exported-package handover proof.
APPDATA is build/replay-announcement-profile. Validation remains expensive and no
production timeout was extended. No Rust/mechanics/timing/RNG changes, new seed or
reward draw, profile/settings/equipment application, epoch or native load authority.
New work remains uncommitted after pushed fb72eec. Next: attach the approved original
both-phone host-advance announcement scene to the current session's held plan, with
both actual final fades and guarded cleanup before entry/loading.

### Replay original announcement scene/session handoff plan (2026-12-09)

Controls are pushed as fd952bb. Reuse the approved original palette-5 announcement
on both phones, host advance and both final fades; no new frontend direction.
Create a replay-specific subclass of the maintained original announcement owner
and typed scene, adapting only its owned backend API methods. Reuse artwork/font/
palette/input/navigation/fade implementation unchanged. Test original indexed pixels
and palette against the maintained original view and held-final-fade behavior.

Add explicit Android begin_replay_announcement requiring the current session held
next-plan checkpoint and exact backend announcement source/plan/agreement. Capture
full source plus prior session checkpoint and backend ID before releasing prior
score/credits owner. Advance generation once; enter only the typed new owner, with
reentrant scene/backend signals suppressed during scene creation. Retire the old
scene-bound reward/plan observation bindings after capture. The announcement owns
its new scene/generation; old callbacks must not regain authority. Retry succeeds
only for that same current scene/source, never enters a second scene. Failed scene
creation/bind ends progress with guarded cleanup; original score/credits release
happens only after prerequisite verification.

Completion callback requires current backend/scene/generation, current exact source,
backend both-finish receipt bound to plan/descriptor and local finished ownership.
Retain copied sealed session announcement checkpoint; public read revalidates it.
No entry/loading/automatic transition or settings/reward/profile/epoch mutation.
Backend changes/disconnect/Back/focus/scene replacement/stop use existing progress
cleanup and source checks. Per-frame driver checks only liveness/scene identity;
full native/source validation remains at event/API boundaries. Reset releases typed
owner and clears binding/checkpoint/entering state, stale completion/failure ignored.

Tests use actual ENet/native-derived controlled plan provenance and original typed
announcement scene: host/guest input, exact pixels/palette, slow guest, both actual
fades, copied receipt and no live state/file/seed changes; release/disconnect/source
change cleanup. Session handoff tests may supply the already separately tested held
session-plan contract to isolate scene ownership, and must label that limitation.
Exercise scene factory failure, exact-once handoff, stale callbacks, generation/
backend/current-scene revocation, stop and final receipt checks. Run existing
session binding regressions with isolated APPDATA/stable source; format/lint/
resources/diff and record real evidence/performance limits. Next entry/loading;
leave all new work uncommitted after single commit fd952bb.

### Replay original announcement scene/session handoff evidence (2026-12-09)

Added network_mini_game_replay_announcement_owner.gd and its typed scene by adapting
only the maintained original owner's backend API calls. Original palette-5 drawing,
font, music, navigation/input and fades remain inherited. Explicit Android session
begin_replay_announcement requires the current held next-plan checkpoint and exact
backend source/plan/agreement, captures them before releasing score/credits, advances
generation once and validates the returned typed scene/source. Old scene-bound
reward/plan observations are retired. Reentrant creation signals are suppressed.
Completion requires current backend/scene/generation/source, local final fade and
both-finish backend receipt matching the original descriptor. A sealed copied
session checkpoint stays held; retries do not enter another scene. Cleanup covers
factory failure, source loss, Back, focus, disconnect and stop. Frame checks inspect
liveness/current scene only, with full validation at event/API boundaries.

build/replay-announcement-handoff-report/report_1: actual Godot exit zero, six
distinct cases, no errors/failures/flaky/skips/orphans, 4m45s. Four new scene/handoff
cases and two existing held-plan binding regressions; ancestors excluded without
inherited repetition. Real ENet/native-derived agreed plans and original typed
announcement scene verify host indexed pixels/RGBA palette and guest indexed pixels
against maintained original rendering, guest advance refusal, host advance, both
actual final fades before receipt, copied checkpoint/exact-once retry, unchanged
profile/score files, retained seed counts and live campaign state. Scene/backend/
generation revocation, prerequisite refusal before old owner release, source loss,
stale callbacks, factory failure, deferred focus cleanup, guest Back and remote
disconnect all pass. Existing session binding regressions retain prerequisite,
source/receipt ownership and cleanup checks.

Scene tests explicitly supply the already separately tested held session-plan
contract; the prior owner is a release-tracking fixture. This is not naturally
earned observer/campaign evidence or one uninterrupted production score/credits/
plan-to-announcement traversal. Actual original announcement rendering, key events,
fades, peer control protocol and session scene ownership are exercised. No physical
phones, OS-delivered touch, internet, responsiveness or exported package proof.

Earlier runs found fixture cleanup of an already freed backend, an immediate
assertion against deferred focus cleanup, and disabled session frame checks in a
fixture suppressing normal disconnect signals; tests now reflect those lifetimes.
One later prerequisite run exceeded inherited waits before scene entry; diagnostic
rerun passed, and final fixture waits allow 60 seconds while production deadlines
are unchanged. Tracing removed. Validation remains expensive; investigate live
responsiveness/timing before automatic orchestration, not a performance acceptance.
APPDATA is build/replay-announcement-handoff-profile. Three changed/new GDScript
files pass configured format/lint; four script/scene resource checks and diff
whitespace pass. No Rust/mechanics/timing/RNG change, new seed/reward draw, profile/
equipment/settings application or epoch/runner/load authority. Work remains
uncommitted after pushed fd952bb. Next: source-bound replay entry routing/loading
from the held announcement receipt, then automatic orchestration and earned-run/
device/internet validation.

### Replay receipt-gated episode entry ledger plan (2026-12-09)

Announcement handoff is pushed as c59eeab. Before live entry/loading, derive a held
replay-specific entry ledger from the exact current reward/next-plan agreement tuple
and completed original announcement receipt. Pure model validates full local reward
agreement evidence, independently rebuilds the native replay plan and checks exact
sealed next-plan receipt. Announcement receipt must match its original descriptor.
Preserve shared actual plan digest as story/route source, all native script inputs,
settings, carry/history, map, music and replay application/effect/checkpoint lineage.
No canonical/fabricated receipt remapping and no ordinary loader request authority.

Factor the existing restored held-entry router into an internal domain-parameterized
helper, leaving its public restored behavior unchanged. Reuse its original story,
shop/direct-level and blocked-effect rules for replay, then seal added replay local
agreement/application provenance. Default route.request stays empty for every stage.
Autosave, nested mini-game, unsupported story, unplayed songs and unapplied direct-
level maps remain blocked. Story receipt checks are pure validation of supplied
receipts only, not proof that a live view ran or permission to apply its effects.

Expose read-only backend replay_episode_entry_preview(initial context/background)
after current completed replay announcement; no story receipt argument on the live
backend API before owned story controls exist. Recheck full source/announcement
before return and copy output. Do not mutate session, render, choose another seed,
write profile/settings, create a runner/epoch, prepare or adopt native content.
No automatic scene transition or new frontend this step.

Tests: native-derived current local tuples yield held routing with original exact
fields and distinct local receipts/common destination; pure synthetic sealed plans
exercise direct level, story gate/receipt, shop and each blocked-effect rule against
the shared maintained held router. Reject stale/missing/forged plan/announcement/
reward/agreement/source/context/background. Inject campaign oracle where needed for
synthetic native outputs; distinguish these fixtures from shipped native paths.
Actual ENet backend refuses preview before both announcement finishes, then returns
copied current route and revokes it on source loss/stop without files/RNG/live state
changes. Run restored entry routing regressions, isolated APPDATA and stable source,
format/lint/resources/diff. Next owned replay entry story/shop selection and loading/
adoption, then automatic orchestration and performance/earned/device validation.
Leave new work uncommitted after single commit c59eeab.

### Replay receipt-gated episode entry ledger evidence (2026-12-09)

Implemented network_mini_game_replay_episode_entry.gd and read-only backend
replay_episode_entry_preview(context/background). Full current reward and next-plan
receipt evidence is validated through the existing announcement source validator,
with optional genuine replay projector injection for controlled native-output tests;
production callers retain actual native projection by default. The maintained
restored held-entry derive wrapper now delegates to a domain-parameterized internal
helper; restored public behavior remains unchanged. Replay shares those exact held
story/shop/level/effect guards, retaining actual replay plan/story source digest,
all native inputs/settings/carry/history and added local agreement/application/
effect/checkpoint lineage. Local receipt IDs may differ while shared destination
fields match; the full local route digest is not a shared peer-agreement digest.
Every route keeps request empty. No ordinary native loader authority is produced.

Backend preview requires both completed announcement finish receipts and rechecks
current full source/announcement before returning a copied initial route. It accepts
no story receipt argument: future live story effects need an owned story flow.
Pure model can validate supplied story receipts without claiming a view ran.
Autosave, unplayed music, unsupported story and unapplied direct-level maps remain
blocked; nested mini-game native projection refuses before ledger construction.
No timer/frame polling, scene/session transition, profile/settings/equipment
application, seed choice, native runner/epoch/preparation/adoption was added.

build/replay-entry-report/report_1: actual Godot exit zero, 19 executions representing
15 distinct cases (four new, seven restored-entry regressions, four announcement
regressions). Announcement cases ran once inherited and once explicitly selected;
those four repeats are not extra coverage. No errors/failures/flaky/skips/orphans,
2m26s. New native-derived cases verify exact original fields/local lineage/common
destination, empty requests, unchanged sources and global RNG. Synthetic native
campaign oracle outputs verify direct level/shop, story receipt gating, blocked
unaccounted effects and rejection of missing/resealed/changed plan/announcement/
agreement, invalid story context/background and unavailable native episode. These
forced script outputs are not shipped-campaign traversal proof. Actual ENet verifies
preview refusal before both finishes, copied stable route, unchanged profile/score
files/RNG/seed counts/live campaign state, source revocation and stop cleanup.

Positive application/observer/reward provenance remains controlled, wrap synthetic;
actual native parser and ENet are exercised. No naturally earned whole-campaign,
physical-phone, internet, performance or exported package handover proof. APPDATA
is build/replay-entry-profile. All five changed/new GDScript files pass configured
format/lint/resource-reference checks and diff whitespace. Validation cost still
needs measurement before automatic scheduling. Work remains uncommitted after
pushed c59eeab. Next owned replay entry-story flow, original shop/direct-level route
consumption and loading/adoption; automatic orchestration/earned/device validation
remain pending.

### Owned replay entry-story control plan (2026-12-09)

Entry ledger is pushed as bcc4729. Add a source-bound adapter over the maintained
entry-story page agreement and distinct ORI1 exact 72-byte controls. Explicit backend
prepare captures current full replay plan/reward/next agreement source, completed
announcement receipt, current original story context and caller-captured background.
Require a supported story-stage ledger and a valid background hash. Bind the exact
local source tuple; independently derive the descriptor through the replay ledger.
Freeze context/background through all pages, retries and receipt checks. Revalidate
source before/after derivation and at action/receive/send/result boundaries. Reuse
host advance, both-ready per-page agreement and both-finish receipt/send boundaries.
No frame polling of native projections/hashes: timer polling only.

One bounded first-page READY may arrive before explicit preparation. Validate wire,
role/session/epoch/tick/decision, current announcement and supported local story route;
retain full source/announcement/initial context and original deadline. Background
and page digest cannot be verified before local capture: defer that check until
explicit prepare rather than claim early render proof. Reject conflicting early
traffic, source/context change, timeout and premature controls. Exact duplicate does
not extend deadline. Prepare consumes only after current independent captured
background/descriptor matches the peer page hash. No remote-triggered preparation.

Expose initial/owned entry route, explicit story prepare, descriptor/action/
committed/complete/receipt APIs. Only the owned both-finish story receipt may advance
the backend ledger to shop/direct-level, with loader request still empty. Reset/stop
clears owner, frozen binding and early state. Route ORI1 separately through startup/
gameplay and preserve all restored protocols. No new frontend/scene/session route,
profile/settings/equipment mutation, seed choice, epoch, runner or loader/adoption.

Test queued and actual ENet source-bound synthetic native story scripts (clearly
not shipped traversal): per-page ready/host advance, frozen context/background,
send boundaries/both finish, copied receipt/held destination, source loss and wrong
receipt/domain/role/context/background; explicit slow guest/duplicate deadline,
early source/timeout/premature controls and cleanup. Use genuine replay projector
with controlled campaign oracle; completed announcement contract may be supplied
for this layer, with actual prior protocol coverage recorded separately. Run existing
restored entry-story/startup regressions, isolated APPDATA/stable source and format/
lint/resources/diff. Next attach approved original entry-story view/session handoff,
then original shop/direct-level routing and loading/adoption. Document real evidence
and performance/earned/device limits; leave changes uncommitted after bcc4729.

Entry-story validation investigation: the inherited _pure_completion fixture calls
Bank.default_high_scores separately for peer evidence. That default uses current
Unix seconds XOR process ID unless Capture's rng-seed option is set; crossing a
second boundary creates different score tables/shared reward digests. This explains
prerequisite failures before the new story protocol. Pin only the new test suite's
Capture rng-seed to zero before fixture creation and restore its complete options
after each case. Production default score generation/RNG remain unchanged. Retain
single verified synthetic prerequisite per negative-packet loop and fresh peers.

### Owned replay entry-story control evidence (2026-12-09)

Implemented network_mini_game_replay_entry_story_connection.gd, distinct ORI1
72-byte protocol and explicit gameplay prepare/action/descriptor/committed/complete/
receipt/entry APIs. The initial preview now uses the same genuine replay entry
builder as owned preparation. Frozen current source/announcement/context/background
independently derive the original descriptor. Actions/receive/send/receipt/route
boundaries revalidate it; poll checks timers without native/hash work. Only the
owned both-finish receipt advances the held ledger; requests remain empty. Local
finish must match the descriptor's exact final context. One bounded early first-page
READY retains current provenance/context without remote preparation, deferring
background/page-hash proof to explicit local capture. Duplicate keeps deadline;
source/context/background conflicts, timeout, future/premature controls and malformed
traffic fail closed. Stop clears owner/binding/early state.

build/replay-entry-story-deterministic-report/report_1: actual Godot exit zero,
16 distinct cases, no errors/failures/flaky/skips/orphans, 1m11s. Five new controlled
queued/native-oracle/actual ENet cases plus seven restored entry-story and four
startup regressions. All ancestors excluded without inherited repeats. New cases
cover common descriptor with independent local receipts, per-page ready/host-only
advance, exact finish context and send/both-finish boundaries, copied receipt/held
shop with empty request, native/source loss, wrong domain/role/size, failed sends,
timer-only polling, explicit slow guest/duplicate deadline, frozen inputs despite
later global context change, background hash mismatch/retry, early timeout/context
change/conflict, ignored foreign/prior context, refused future/premature controls,
no extra seed draw/live campaign application and stop cleanup. ORI1 exact-size
startup forwarding and maintained restored view/fade ownership regressions pass.

Earlier discovery rejected a nonconstant test String.repeat expression; fixed to a
literal. An intermediate 15-case run passed before preview alignment/additional
packet cases. Later prerequisite failures were traced to wall-clock default score
tables in the inherited fixture: separately generated peer tables could cross a
Unix-second boundary and disagree before story preparation. New suite pins Capture
rng-seed only during each test and restores all options afterward; production
high-score randomness is unchanged. Negative packet cases reuse one verified
synthetic prerequisite with fresh ENet peers. Final report supersedes earlier runs.

Positive application/observer/reward/announcement authority is controlled; synthetic
native entry scripts are not shipped campaign traversal. Actual native projection
and ENet are exercised, not a replay-specific rendered entry view, naturally earned
whole campaign, phone/internet/performance or exported package handover. APPDATA is
build/replay-entry-story-profile. All six changed/new GDScript files pass configured
format/lint/resource checks and diff whitespace. No Rust/mechanics/timing change,
profile/settings/equipment application, new frontend/session transition, epoch/runner
or loader/adoption authority. Validation cost remains pending before automatic
orchestration. Work remains uncommitted after pushed bcc4729. Next attach approved
original entry-story view/session handoff, then shop/direct-level loading/adoption.

### Replay original entry-story view/session handoff plan (2026-12-09)

Controls are pushed as 997b293. Reuse the approved original both-phone story view
with host advance and both final fades. Add replay-specific original entry-story
owner subclass and typed scene by adapting only maintained backend API hooks; no
new drawing/fonts/palettes/input behavior. The original entry owner clears/captures
its starting surface and supplies its background hash to explicit preparation.

Explicit Android begin_replay_entry_story requires the current session announcement
checkpoint and exact current backend source/announcement. Independently obtain the
initial supported story-stage route and current story context before releasing its
prior scene. Capture full provenance, initial context, prior checkpoint and route;
advance generation once, suppress reentrant creation signals, retire old announcement
ownership, and admit only the typed new scene with post-creation source/scene guards.
Retries must keep the same current owner/source and cannot enter twice. No automatic
route scheduling or shop/level scene yet.

Completion requires the actual local finished flag, current scene/backend/generation/
source/context, owned both-finish receipt, descriptor matching captured script/source/
initial context, and current backend held route containing that exact receipt and
original plan inputs/settings/carry/history. Hold shop/level/blocked destination with
empty request, preserving blocked-effect rules. Copy/seal session checkpoint and
revalidate on read. Per-frame driver checks liveness/current-scene identity only;
full source checks stay at event/API boundaries. Cleanup handles stale callbacks,
source/context/backend/scene/generation replacement, factory failure, guest Back,
focus/disconnect and stop, including release during a final fade. No profile/settings/
equipment application, new seed, epoch, runner, preparation or native load/adoption.

Test actual ENet/ORI1 and original typed story scene using supplied prior-session
announcement authority and genuine synthetic native-story projection (clearly not
naturally earned full campaign). Compare original rendering where practical, host/
guest input, initial background capture and both actual fades, copied exact-once
held route and no live state/seed changes; direct/blocked/no-story prerequisite
refusal, source/late callback/factory/Back/focus/disconnect cleanup. Pin/restore
Capture rng-seed for inherited wall-clock default-score fixtures. Run existing
entry-story controls/restored-view regressions, isolated APPDATA/stable source and
format/lint/resource/diff. Next consume held original shop/direct-level destination
and implement loading/adoption; performance/earned/device validation pending. Leave
new work uncommitted after single commit 997b293.

### Replay original entry-story view/session handoff evidence (2026-12-09)

Added network_mini_game_replay_entry_story_owner.gd and typed scene by changing only
maintained original entry-owner backend hooks. Original clearing/background capture,
fonts/palettes/artwork, host prompt/guest waiting prompt, navigation and fades remain
inherited. Explicit Android session begin_replay_entry_story verifies the current
session announcement and backend source/receipt plus supported story-stage route
before release, captures initial context/provenance/route, advances generation once
and admits only the typed returned scene. Old announcement ownership is retired;
reentrant scene construction signals are suppressed. Completion requires actual
local finished ownership, current backend/scene/generation/source/context, exact
original descriptor and both-finish receipt, matching backend held route and original
plan settings/inputs/carry/history. A copied sealed session checkpoint holds the
shop/level/blocked destination with empty request. Retries do not enter twice.
Frame checks inspect liveness/scene only; full validation stays at event/API boundaries.

Source-stable final runs both exited Godot zero:
- build/replay-entry-view-clean-report/report_1: four new cases, no errors/failures/
  flaky/skips/orphans, 36s. Real ENet/ORI1, genuine synthetic native entry projection
  and typed original entry scene verify serialized host indexed pixels and RGBA
  palette against the original renderer, captured common background, guest advance
  refusal/host input, both actual fades before held receipt, copied exact-once
  destination, retained seed counts/no live campaign application, generation/scene/
  context revocation, missing/no-story/blocked prerequisite refusal, stale callbacks,
  source loss, factory failure and focus during final fade/guest Back/disconnect.
- build/replay-entry-view-regression-report/report_1: five existing replay controls
  and seven restored entry/view-owner cases pass cleanly, 45s. Sixteen distinct
  final cases total; ancestors excluded in separate invocations, no inherited repeats.

Initial pixel fixture incorrectly compared the shared in-process VGA surface after
both views rendered different prompts. It now compares the host serially before
starting the guest; concurrent peers test ownership/fades, not surface isolation.
A boundary fixture also aliased its saved announcement dictionary while mutating
negative inputs; restoring deep copies fixed the test without weakening guards.
Inherited Capture rng-seed pin/restore keeps wall-clock default-score fixtures stable.
These earlier failed runs are not final passing evidence.

Positive prior-session announcement/owner authority is supplied by fixtures, not
naturally earned whole-campaign or uninterrupted announcement-to-entry traversal.
Native story outputs are synthetic; actual original renderer, key events, fade and
peer/session ownership are exercised. No OS-delivered Android touch, physical-phone,
internet, responsiveness/performance or exported-package handover proof. APPDATA
profiles are build/replay-entry-view-profile and build/replay-entry-view-regression-
profile. All three changed/new GDScript files pass configured format/lint; four
script/scene resource-reference checks and diff whitespace pass. No Rust/mechanics/
timing/RNG change, extra seed, profile/settings/equipment application, automatic
route scheduling, epoch/runner/preparation/load/adoption authority. Work remains
uncommitted after pushed 997b293. Next consume held original shop/direct-level
routing and loading/adoption, then automatic/earned/device validation.

### Replay episode shop/Start derivation plan (2026-12-11)

Entry-story handoff is pushed as 826887b. Add detached read-only replay shop/menu
and default Arcade Start derivation from current full announcement/next-plan reward
evidence plus the receipt-gated held entry route. Validate the full route with the
replay entry model, including any owned story receipt/context/background; require
shop stage and independently current native plan. Preserve original equipment,
full-width cash, carry/history, initial/active difficulty, exact eight script inputs,
map/default destination policy and supported native stop handling.

Factor only already-validated menu-data formatting and native Start projection from
the restored shop model into internal helpers, retaining its public validators and
behavior. Reuse those helpers for replay without fabricating plan/announcement/story
receipts or changing mechanics. Derive a shared entry identity by omitting only
peer-local reward_source/next_agreement receipt IDs from a validated route. Menu and
Start proposals use this common identity while their caller retains full local
validation; both peers must derive identical proposals. Retain shared replay
application/effect/checkpoint lineage. These held descriptors grant no purchases,
save, profile/settings/equipment application, peer Start agreement or loader authority.

Expose read-only backend replay_episode_shop_menu/preview APIs, rechecking current
source and owned entry before return, copying results. No new frontend/menu scene,
session scheduling, seed draw, epoch, runner or native adoption. Direct-level,
story-pending, blocked/unaccounted effects and malformed/resealed source/menu refuse
shop derivation. Native unsupported/nested mini-game Start refuses; supported stops
remain held, including story effects still needing ownership after Start.

Test native-backed and controlled synthetic initial shop scripts with independent
local receipts, shared menu/Start identity, exact original native fields/section
choice, no global RNG or source mutation, both players' preserved saved values,
refused incomplete/forged lineage/route/menu/unsupported native results. A current
backend contract may be supplied for read-only API guards, clearly labeled; previous
scene/ORI1 tests cover actual receipt creation separately. Run restored shop/Start
regressions, pin/restore Capture rng-seed for inherited fixtures, isolated APPDATA
and stable source, format/lint/resources/diff. Next peer Start agreement and approved
original shop session handoff, then loading/adoption/automatic/device milestones.
Leave changes uncommitted: commit authorization was spent on 826887b.

### Replay episode shop/Start derivation evidence (2026-12-11)

Implemented network_mini_game_replay_episode_shop.gd and read-only backend menu/
preview APIs. Full current replay source/native plan, announcement and entry/story
receipt validate before shop-stage derivation. Internal restored menu-data/Start
helpers are reused after public restored validators; restored behavior is unchanged.
A validated route's shared identity excludes only local reward_source/next_agreement
IDs, so independent peers derive equal menu/Start proposals while full local proof
is still checked. Shared application/effect/checkpoint lineage, saved cash/equipment/
carry/history/difficulty and exact original native script inputs remain intact.
Backend returns fresh copies and rechecks current source/announcement/entry before
return. No live menu, writer, agreement packet, settings/equipment application,
new seed/epoch/runner or loader authority is added; all proposals remain held.

build/replay-shop-report/report_2: actual Godot exit zero, eleven distinct cases,
no errors/failures/flaky/skips/orphans, 29s. Four new plus seven restored shop/Start
regressions; ancestors excluded without repetition. New native-backed post-shop
cases cover section+1/last-map default choice, exact eight native arguments/script
output, both players' saved values, unchanged source/global RNG and common proposals
from different local receipts. Synthetic initial shop scripts/announcement/entry
contracts are supplied, not naturally earned campaign evidence. Pending-story,
missing/resealed route/menu/source, direct-level route and nested mini-game native
Start refuse; episode_end stays held. Actual ENet connects read-only API fixtures
with supplied current entry authority: missing prerequisites refuse, results copy,
source loss/stop revoke and no live campaign/seed application occurs. This is not a
new peer Start agreement or a live replay shop scene test.

Existing original restored menu/Options/Start and agreement/source/failure tests
pass. Capture rng-seed is pinned/restored through inherited fixtures; APPDATA is
build/replay-shop-profile. Four changed/new GDScript files pass configured format/
lint/resource checks and diff whitespace. No Rust/mechanics/timing, extra RNG draw,
profile/settings/equipment or native adoption changes. No device/internet/performance
or exported package handover proof. Completion assessment at the top now separates
LAN source progress from remaining campaign integration, internet services and
acceptance milestones. New work remains uncommitted after pushed 826887b. Next peer
Start agreement and approved original shop handoff, then route loading/adoption.

### Replay shop Start peer agreement plan (2026-12-11)

Shop derivation is pushed as 7a9e89b. Reuse maintained episode-shop offer/ack/commit
and actual-send barriers through a replay-specific provider-bound adapter and ORK1
fixed 96-byte codec. Independent current providers supply full announcement source,
completed announcement receipt and held entry route, including any owned entry-story
receipt. Require exact local role/session/epoch/tick/decision context and a genuine
replay shop builder; independently derive and retain the complete shared native
Start choice. Revalidate source and native candidate before propose/receive/send/
result/checkpoint, with source checks after derivation/send. Only host proposes;
result requires committed/flushed send accounting. Return copies and a sealed local
held checkpoint; no settings/profile/equipment or epoch/runner/loader authority.

Do not override base complete with expensive validation: base poll uses it, so timer
polling must remain native/hash-free. Explicit result/action checks perform full
validation. Backend preparation refuses missing shop prerequisites without remote
activation, retains one owner and candidate across retries. A verified early host
Offer may wait for explicit guest preparation; snapshot complete local source and
candidate, retain original deadline, duplicates do not extend it. Reject conflicts,
source/native change, future/malformed/premature traffic and expiry. Decode/forward
ORK1 only at exact size, preserve old domains; ignore foreign/prior sessions/epochs.
Reset/stop clears owner/early state. No automatic menu/session handoff or new UI.

Test queued/native and real ENet controlled sources: independent local receipts/common
candidate, host-only propose, offer/ack/commit actual-send boundaries, receipt/result
copies, source/native revocation, wrong role/domain/size/context/digest, premature
ACK/commit, send failure and timer-only poll. Backend slow guest/explicit preparation,
retained candidate/deadline, early conflict/source/timeout and stop checks. Use pinned
Capture rng-seed/restored options, isolated APPDATA and stable source. Existing
restored-shop and startup regressions, format/lint/resources/diff. Positive prior
route/receipt contracts remain supplied, not naturally earned campaign/phone proof.
Next approved original shop scene/session ownership, then loading/adoption and
end-to-end/internet milestones; leave work uncommitted after single commit 7a9e89b.

### Replay shop Start peer agreement evidence (2026-12-11)

Implemented network_mini_game_replay_episode_shop_agreement.gd, ORK1 fixed 96-byte
codec and explicit backend prepare/propose/result/checkpoint APIs. Maintained actual-
send offer/ack/commit barriers compare one independently derived shared native Start
choice. Full local source/announcement/entry evidence is retained; candidate/native
source is rechecked at action/send/result boundaries and source after send. Copied
results and sealed local receipt stay held. Base complete/poll remain cheap transport
state, with no native/hash polling; verified result/checkpoint APIs enforce current
candidate. A verified early host Offer retains full local source/candidate and original
deadline until explicit guest preparation; duplicates cannot extend it. Source/native
change, timeouts, wrong/future/premature controls and conflicts refuse authority.
Stop clears new owner/early state. Existing older replay-shop fields/protocol routing
are preserved under distinct new ReplayEpisodeShop names. No new UI/session menu
handoff, profile/settings/equipment/epoch/runner or load/adoption authority.

build/replay-shop-agreement-verified-report/report_1: actual Godot exit zero,
15 distinct cases, no errors/failures/flaky/skips/orphans, 46s. Four new queued/native/
real ENet cases plus seven restored-shop and four startup regressions; ancestors
excluded without repeats. New cases verify independent local receipts/common choice,
host-only propose, result hidden until actual offer/ACK/commit sends, premature ACK/
commit refusal, copied held result/receipt, native/source revocation, wrong role/domain/
size, failed send, timeout and timer-only poll. ENet covers missing prerequisite,
explicit slow guest/retained candidate/duplicate deadline, native change while early,
ignored foreign/prior contexts, future/premature/bad-digest rejection and stop cleanup.
ORK1 exact-size startup forwarding passes. Positive prior announcement/entry authority
and synthetic initial shop scripts are supplied contracts, not earned traversal or
live replay shop tests; post-shop native projection is exercised. No device/internet/
performance or exported-package handover proof.

Initial discovery found naming collisions with the older replay-shop path; distinct
ReplayEpisodeShop names fixed these without changing the older path. Direct isolated
--check-only diagnostics also lack the Game autoload; the full project test run above
is the compilation/execution evidence. Inherited Capture rng-seed pin/restore keeps
score fixtures deterministic; APPDATA is build/replay-shop-agreement-profile. Six
changed/new GDScript files pass configured format/lint/resource checks and diff
whitespace. No Rust/mechanics/timing or extra seed/RNG behavior introduced. Work
remains uncommitted after pushed 7a9e89b. Next approved original shop session handoff,
then post-Start routing/loading/adoption and automatic/end-to-end/internet milestones.

### Replay episode original shop session handoff plan (2026-12-11)

After pushed dc82d17, implement explicit Android begin_replay_episode_shop using
only the approved original host Arcade menu and guest lobby; existing original
Options remains host-local audio. Require the current held session announcement
(no entry story) or completed entry-story checkpoint, exact backend entry stage
shop, full local source/announcement/route tuple and independently derived menu.
Capture these before releasing the prior view; bind backend identity and progress
generation. Retain original loadouts, signed cash, episode music, navigation and
rows. No new widgets, purchases, settings/profile writes or gameplay changes.

Opening the menu must not prepare Start: its agreement deadline is only 30 seconds.
Host Start explicitly proposes ORK1 and returns to the original lobby. Backend
notifies changed after retaining the first verified early offer and exposes a cheap
pending hint. Only the bound guest session then explicitly prepares via a deferred
backend/generation-checked observer; a late explicit menu entry also observes the
retained hint. Duplicate offers preserve their original deadline. Idle Options/menu
navigation creates no agreement timer. Native/source checks occur at API/event
boundaries, never each frame; frame checks only backend liveness/identity and allowed
original Arcade/Options/lobby scene paths. Suppress reentrancy while entering.

On matched Start, retain a copied sealed session checkpoint binding prior session
receipt, complete source/menu, shared candidate and local agreement receipt; both
remain in the existing lobby. Revalidate on access, ignore stale deferred callbacks,
clear on stop/focus/disconnect and fail safely on source/scene/backend/generation
replacement or scene creation failure. No after-shop story, loading, native adoption,
epoch allocation or automatic next-stage routing in this step.

Tests use the actual original host Arcade scene and real ENet ORK1 with supplied
prior session/entry contracts (not earned traversal). Cover no-story and completed
story gates, original cash/equipment/music and host Start/Options, idle no-owner,
slow guest/retained early offer, held copied results and no native/epoch advance,
source/scene/generation revocation, deferred ownership and cleanup. Options/lobby
fixtures are path-tagged placeholders because their production scripts use the
autoload. Run targeted new tests plus prior agreement/restored-shop regressions,
configured format/lint/resource and whitespace checks with isolated APPDATA and
stable source. Leave new work uncommitted; next is post-Start routing/loading.


### Replay episode original shop session handoff evidence (2026-12-11)

Pushed dc82d17 (Start agreement), then implemented explicit Android
begin_replay_episode_shop in network_session.gd. Current held session announcement
or completed entry-story receipt and exact backend source/route/menu gate release
of the prior view. Reuses unchanged original network_arcade_menu and guest lobby,
saved cash/loadouts, episode shop music and host Options/Start. Session binding
retains complete prior evidence, backend identity and progress generation. Only
host Start creates the ORK1 owner/deadline; idle menu/Options does not prepare it.
The first verified early Offer emits changed and exposes a cheap pending hint;
a deferred bound guest observer explicitly prepares, including late scene entry.
No remote backend auto-preparation or per-frame native/hash work is introduced.

Both matched results remain in the existing lobby with a copied sealed
replay_session_episode_shop checkpoint, full binding/menu/common choice and local
agreement receipt. Access revalidates current source/native result. Source/scene/
generation/liveness guards and stop/focus cleanup revoke ownership; deferred stale
observations cannot revive it. No automatic post-Start route, settings/profile,
equipment, epoch/native runner/loading or adoption authority was added.

build/replay-shop-scene-verified-report/report_1: actual Godot exit zero, 19 distinct
cases (four new original scene/ENet cases, seven restored-shop, eight startup),
33s, no errors/failures/flaky/skips/orphans. New tests cover exact original host
loadout/cash/music, Options return and idle no-owner, host-only Start, retained
early offer with slow explicit guest entry, copied matched held checkpoints and
no simulation advance, announcement/platform/unfinished-story gates, completed
entry-story route, native/source loss, path/generation replacement, failed scene
factory, focus cleanup and stale callbacks. Guest lobby/Options are path-tagged
fixtures; prior session/story receipts and initial shop scripts are supplied, not
naturally earned traversal or independent phone proof. Existing typed entry-story
fade tests remain the actual prior-view coverage.

build/replay-shop-scene-agreement-regression-report/report_1: actual Godot exit zero,
four ORK1 queued/native/ENet regressions, 47s, all clean. Total 23 distinct cases.
Earlier three-case development scene run also passed. Inherited Capture seed pin/
restore and isolated build/replay-shop-scene-profile APPDATA used; source stable
through each run. Configured format/lint, literal preload/load resource references
and diff whitespace pass. Final test formatting only was normalized to the project
config after the scene run; implementation unchanged. No device/internet/exported
package/performance acceptance claimed. Plan preceded implementation. New work is
uncommitted after dc82d17; next post-Start route ownership/loading/adoption.

### Replay post-Start route ledger plan (2026-12-11)

After pushed d971f68, implement the next backend boundary: a detached native-
validated replay_episode_after_shop ledger, and read-only backend preview gated by
its actual matched ORK1 result/local receipt. No frontend change in this step.
Reuse the maintained restored after-shop classification through an internal
parameterized helper; retain the public restored derive wrapper and strict domain
guards unchanged. Replay model requires a genuine replay shop builder, independently
rederives menu and native Start from the complete current source/announcement/entry,
and compares the whole candidate. Validate the exact sealed local agreement tuple
(source, next agreement, local entry, common candidate, context and held flag).
The caller still owns actual transport commitment; seals alone are not authority.

Use the replay shop's same normalized shared entry when checking Start linkage,
then preserve settings, cash/loadouts, difficulty, explicit script inputs, carry,
history and replay provenance. Seal copied results including local receipt bindings.
Retain original post-shop script, story descriptor/context/background/final-receipt
semantics and conservative blocked reasons: unsupported stop, autosave, mini-game,
unsupported story, unaccounted music, nested shop and unapplied map. A valid detached
story receipt may classify the held destination; backend preview supplies no receipt
and cannot skip a live story. Level stage remains held with request {}, no ordinary
loader conversion, epoch/seed/native allocation, scene action or profile/settings
write. Do not poll this derivation per frame.

Backend captures full tuple, actual result and local receipt, derives with its
current genuine shop builder, then rechecks source/result/receipt after native work.
Missing/partial commitment returns {}; changed native candidate/source revokes it.
No new wire domain, startup forwarding, timers or automatic progression is needed.

Test genuine native default/map Start, exact preserved fields and RNG neutrality,
entry receipt normalization, independent local receipts, detached original story
receipt and context/background mismatch, all blocked routes and cross-domain/
resealed stale input refusal. Real ENet test hides backend route before actual
offer/ACK/commit, returns copies afterward, revokes source/native changes and stops;
prior campaign authority remains supplied, not an earned run. Pin/restore fixture
Capture seed, isolated APPDATA, stable source during native identity runs. Run new
suite plus restored after-shop and shop agreement regressions, configured format/
lint/resource and whitespace checks. Update this ledger and AGENTS evidence. Leave
new changes uncommitted; subsequent work owns original post-shop story controls/
view, then receipt-gated load/adoption and automatic/earned/device/internet proof.


### Replay post-Start route ledger evidence (2026-12-11)

Pushed d971f68, then added network_mini_game_replay_episode_after_shop.gd and explicit
read-only replay_episode_after_shop_preview/replay_episode_after_shop backend APIs.
The genuine replay shop builder independently validates full source/announcement/
entry and native Start, compares the whole candidate and exact sealed local ORK1
receipt. It normalizes the same shared entry used by Start, preserves original saved
settings/equipment/cash, explicit script inputs, carry/history and replay lineage,
and adds copied local entry/agreement bindings. Public restored derive retains its
original strict domains; an internal parameterized helper shares classification.

The ledger preserves maintained original story/context/background/final-receipt
semantics and conservative blocked reasons for unsupported stops/effects, nested
shop and unapplied map. Native mini-game Start remains rejected before route creation.
A detached valid story receipt can classify level but returns held=true/request {}.
Backend accepts only its actual matched result/local receipt, supplies no story-finish
receipt and rechecks full source/result/receipt after native derivation. Copies revoke
on native/source changes and stop. No new wire controls, scene/UI, automatic route,
seed draw, epoch, native runner/load/adoption, profile or settings writer was added.

build/replay-after-shop-verified-report/report_1: actual Godot exit zero, ten distinct
cases (four new native/data/ENet, six restored after-shop regressions), 70s, no errors,
failures, flaky, skips or orphans. Covers native default/map Start and exact preserved
values/RNG, common choice versus distinct local receipt bindings, detached final story
receipt/context/background, blocked effects and resealed stale/cross-domain refusal.
Real ENet hides backend routes before matched Start, then verifies copied held routes,
no simulation/seed advancement and native/source/stop revocation. Prior campaign and
initial shop contracts remain supplied, not naturally earned or independent-device
proof. Controlled post-shop scripts cover negative/story effects; native post-shop
projection covers the actual default/map script path.

build/replay-after-shop-agreement-regression-report/report_1: actual Godot exit zero,
four ORK1 queued/native/ENet cases, 40s, all clean; total 14 distinct passing cases.
Configured format/lint, literal preload/load resource references and diff whitespace
pass. Capture seed pin/restore inherited; isolated build/replay-after-shop-profile
APPDATA and stable source used. Initial negative-fixture runs failed because adding
a new autosave key through dictionary dot syntax produced a StringName key; canonical
hashing correctly refused that seal. Explicit string-key fixture assignment fixed
it without relaxing production guards. Temporary diagnostic suite/prints removed
before the verified runs. No exported-package/device/internet/performance proof.
Plan preceded code. New work remains uncommitted after d971f68. Next original
post-shop story controls/view, then receipt-gated loading/adoption and automatic/
earned/device/internet acceptance.

### Replay post-shop story coordination plan (2026-12-11)

After pushed 52a5ae7, add a separate ORT1 fixed-72-byte story-control domain using
maintained page readiness/host advance/both finish and actual-send accounting.
No frontend/view changes in this step. Bind an owned connection to the complete
current local source/announcement/entry tuple, actual matched Start/result receipt,
frozen original story context and explicitly captured background. Require a genuine
replay after-shop builder and independently derive the exact story descriptor from
native Start. Revalidate source/native descriptor on action/receive/send/result,
including source checks after send. Poll remains timer-only/native/hash-free.
Preserve original final-context rules; only both accounted finishes expose a copied
receipt and held destination (request {}). No ordinary loader/epoch/runner authority.

Backend explicit prepare requires running, actual ORK1 commitment and eligible story.
Capture one immutable context/background; retries must match background and revalidate
source. Return descriptor/page/action/complete/receipt and owned route through guarded
APIs. Before preparation accept only first-page READY for the current session/epoch/
tick/decision and eligible native story, retaining full source/context and a bounded
original deadline. Duplicates cannot extend deadline; conflicts, premature ADVANCE/
DONE, source changes, wrong domain/role/size/future context or expiry fail closed.
Early READY never captures background, prepares an owner or grants progress; explicit
local preparation checks its digest against captured background. Ignore foreign/prior
contexts. Route ORT1 separately and add only exact-size startup forwarding. Stop
clears owner/binding/early data. No automatic session/view entry, new controls,
settings/profile writes, native adoption or RNG/mechanics changes.

Test queued actual-send page/finish barriers and host-only advance, source/native/
context/background revocation, copy isolation and final-context validation, wrong
role/domain/size/context, failed sends and timer-only polling. Real ENet tests earn
ORK1 Start (prior campaign contracts supplied), delayed guest explicit preparation,
bounded early duplicate/source/deadline/background/premature guards, both finishes,
held route/no native/seed advance and stop cleanup. Pin/restore Capture fixture seed,
use string dictionary keys, isolated APPDATA and stable source through native identity
runs. Run new suite plus restored story and startup regressions, configured format/
lint/resource and whitespace checks. Update docs/map with actual evidence; leave new
work uncommitted. Next original post-shop story view/session handoff under existing
both-phone/host-advance approval, then loading/adoption and earned/device/internet QA.


### Replay post-shop story coordination evidence (2026-12-11)

Pushed 52a5ae7, then added network_mini_game_replay_after_shop_story_connection.gd
and separate ORT1 fixed-72-byte protocol. Maintained page readiness, host advance,
final-context comparison and both-finish/send accounting bind complete local replay
source/announcement/entry, actual matched ORK1 result/local receipt and independently
rederived native story. Source/native checks occur at action/receive/send/result
boundaries with source checks after send. Timer polling remains native/hash-free.
Descriptors/receipts/destinations are copied; completed routes remain held/request {}.

Backend explicit prepare freezes one captured background and original initial story
context. The maintained restored context helper inherits a completed entry story's
final context when present, otherwise the current session context; this does not
write global context. Provider checks use frozen context after preparation. Retry
background changes fail. A first-page READY may wait without creating an owner:
full local source/context and original bounded deadline are retained, exact duplicate
cannot extend it, and explicit preparation validates captured-background digest.
Native/source conflict, timeout, wrong/future/premature controls or changed background
refuse progress; foreign/prior context is ignored. ORT1 routing/size-only startup
forwarding is separate from old entry/restored domains. Stop clears all new state.
No live view, automatic session progression, profile/settings/equipment writer,
epoch/new native runner, loader/adoption or gameplay/RNG behavior was introduced.

build/replay-after-story-verified-report/report_1: actual Godot exit zero, 14 distinct
cases (four new queued/native/ENet, six restored story, four startup), 4m03s, no errors,
failures, flaky, skips or orphans. New tests verify common descriptor despite local
receipts, timer-only poll, host-only advance, actual-send finish barriers, copied held
destination and source/native revocation; role/domain/size/background/final-context/
failed-send guards; actual ENet ORK1 followed by delayed explicit guest ORT1 preparation,
duplicate deadline, inherited entry-story warning colour, frozen inputs, both finish,
no native/seed advancement and stop cleanup. Seven ENet negative variants cover early
timeout, captured background, premature advance, future epoch, conflicting digest,
changed pre-prepare context and retry background. Startup exact-size ORT1 forwarding
passes alongside existing domains. Prior campaign/entry receipts and post-shop scripts
are supplied controlled contracts; tests earn ORK1/ORT1 transport, not a naturally
earned campaign or original rendering/fades on two devices.

An initial 14-case run also passed. Final review found the missing inheritance from
the preceding entry-story receipt; the context helper and positive ENet fixture were
updated and the full 14 cases rerun above. Configured format/lint on six GDScript
files, literal resource references and diff whitespace pass. Capture seed pin/restore,
string dictionary keys, isolated build/replay-after-story-profile APPDATA and stable
source during each run used. No phone/internet/performance/exported-package proof.
Plan preceded implementation. Work remains uncommitted after 52a5ae7. Next approved
original post-shop story view/session handoff, then receipt-gated loading/adoption
and automatic/earned/device/internet acceptance.

### Replay original post-shop story view/session handoff plan (2026-12-11)

After pushed a829354, reuse the approved original both-phone/host-advance story
presentation through a typed replay post-shop owner/scene extending the maintained
entry-story presentation adapter. Override only owned backend route/prepare/page/
finish accessors to ORT1; preserve original rendering, fonts/palette/art, inherited
warning context, navigation, entry fade, captured blank original background and
both actual final fades. No new layout, prompt or controls; prior approval applies.

Add explicit Android begin_replay_after_shop_story to NetworkSession. Require a
current held session shop-Start checkpoint in its owned lobby, no menu/Options
selection, full current source/announcement/entry, exact actual ORK1 result/local
receipt/menu, and native held after-shop stage story. Capture complete source,
prior checkpoint, route and original initial context before retiring the shop
binding. Bind backend identity/progress generation and exact typed scene; mark
original lobby handoff before replacement and suppress reentrant backend events
while entering. On creation failure cleanly stop/return to existing lobby. Retire
shop observers so stale deferred callbacks cannot revive them.

Prioritize the new owner in session backend-change/process/cleanup paths. Per-frame
session checks remain liveness/scene/backend identity only, not native/hash work;
API/action/event boundaries independently revalidate complete current source/result/
local receipt. Freeze context from preceding entry-story receipt or session context
at entry, consistent with ORT1; do not re-read mutable globals afterward. On completed
signal require exact owner/backend/generation, local final fade done, both-accounted
backend receipt and original expected descriptor/final context. Compare retained
route values and copied final held destination, preserve request {}, seal a session
checkpoint. Return copies only while current; no automatic next scene/load/epoch/
runner/adoption/profile/settings or gameplay/RNG change. Stop/focus/Back/disconnect,
source replacement, foreign scene/backend/generation and late callbacks revoke it.

Test typed original scene and real ENet ORK1/ORT1 with supplied prior campaign and
session-shop contracts clearly labeled. Compare original host pixels serially
before guest draws (in-process VGA is shared), common captured background/inherited
context, host-only input and both actual final fades with guest fade held. Check
copied held receipts and preserved values, no new seed/native advancement, explicit
retry idempotence, source/scene/generation/backend/callback guards, missing/mismatched
shop checkpoint/non-story gates and factory/focus/Back/stop cleanup. Use pinned
Capture seed/restored options and isolated APPDATA; keep source stable throughout
native identity tests. Run new suite plus existing replay entry-view/restored-story
regressions, configured format/lint/resource and whitespace checks. Update ledger/map
with actual evidence and leave new work uncommitted. Next receipt-gated native
loading/adoption, then automatic/earned/device/internet acceptance.

Post-shop handoff plan refinement: inspection of the prior session shop checkpoint
found its embedded full binding/source proof exceeds canonical_bytes depth 8. Keep
the full validated proof in the private session binding; seal the public checkpoint
with a compact binding of backend/generation, prior checkpoint digest and verified
component identities (local reward source/reward/agreement, next plan/agreement,
announcement and entry). Add canonical-seal checks when creating/accessing/consuming
shop and new story checkpoints, without changing the global canonical depth limit.
Update the supplied-prior fixture and actual shop regression to assert nonempty
valid seals. This is local receipt metadata only; gameplay/native/wire unchanged.


### Replay original post-shop story view/session handoff evidence (2026-12-11)

Pushed a829354, then added typed network_mini_game_replay_after_shop_story_owner.gd/
scene extending the maintained original entry-story adapter with ORT1 accessors.
Explicit Android begin_replay_after_shop_story requires the current session shop
Start checkpoint in its lobby and exact native-validated full source/result/local
receipt/menu. Captures prior evidence, inherited original context, backend/generation
and held route before retiring shop ownership and marking the original lobby handoff.
Original fonts/palette/pixels, host-only advance, entry fade/captured background and
both final fades are reused. No new layout or input direction; prior approval used.

Session backend/process/cleanup prioritize the typed owner. Frame checks only inspect
liveness/scene/backend/generation; API/event boundaries compare complete current
source evidence. Completed signal requires local fade done and exact independently
expected original descriptor/final context/both-finish receipt, unchanged retained
route values and held request {}. Copied sealed replay_session_after_shop_story stays
on that completed scene; source/scene/generation/backend and stale callback guards,
factory failure, focus/Back/disconnect/stop revoke ownership. No automatic load/epoch/
runner adoption, settings/profile/equipment write or gameplay/RNG change added.

Checkpoint review found the earlier session shop checkpoint embedded a full binding
whose proof depth exceeds canonical_bytes limit 8. Full proof remains in the private
binding and is independently compared; public checkpoint now binds compact verified
reward source/reward/agreement, next plan/agreement, announcement and entry digests,
backend/generation and prior checkpoint digest. The global canonical limits are
unchanged. Creation/access/consumption verify seals; actual shop and new story tests
assert valid nonempty canonical checkpoint digests. This is ephemeral local metadata,
not a wire/gameplay or persisted-save format change.

build/replay-after-story-scene-verified-report/report_1: actual Godot exit zero,
eight distinct cases (four new post-shop scene/ENet, four existing replay shop),
4m52s, no errors/failures/flaky/skips/orphans. New cases exercise actual ORK1/ORT1 and
typed original scene, serialized host original-pixel/RGBA comparison, shared captured
background, inherited context, host-only input, held guest actual final fade before
both receipts, valid copied sealed destination/no new seed/native simulation,
idempotent explicit entry, generation/scene/backend/stale callback guards, source
loss, missing/mismatched prior checkpoint, Options/platform/factory refusal and
focus/guest Back cleanup of both sessions. Shop regression verifies the compact
checkpoint seal and existing Options/slow guest behavior. Prior session shop and
campaign/entry authority/script contracts are supplied; transport commitment and
render/fade behavior are exercised. In-process VGA is shared, so serialized host
pixels do not prove independent phone surfaces or naturally earned campaign flow.

build/replay-after-story-scene-regression-report/report_1: actual Godot exit zero,
ten distinct existing entry-view/restored-story cases, 1m39s, all clean; total 18
passing distinct cases. Configured format/lint on four GDScripts, literal resource
paths (including typed scene) and diff whitespace pass. Capture seed pin/restore,
isolated build/replay-after-story-scene-profile APPDATA and stable source used.
Initial discovery had a detach-helper name typo, corrected before successful runs;
one development scene run was deliberately stopped before checkpoint-seal refinement
and is not counted as validation. No phone/internet/performance/exported-package
acceptance. Full plan/refinement preceded corresponding edits. New work remains
uncommitted after a829354. Next receipt-gated native loading/adoption, then automatic/
earned/device/internet acceptance.

### Replay episode load manifest plan (2026-12-11)

After pushed bf8ccfe, implement the first loading boundary as a detached read-only
manifest/request builder and backend accessor. No native target preparation, wire
load agreement, epoch/runner adoption or UI/session change in this step. A genuine
replay entry projector independently validates full current source/announcement and
completed entry receipt. Direct entry must be held stage level with no shop data;
shop entry requires independently rederived native Start, exact local ORK1 proof and
exact completed after-shop route/receipt from the genuine replay after-shop builder.
Pending story/blocked/map/mini-game/autosave/unaccounted music never become requests.

Share maintained restored request construction/strict grammar only via internal
parameterized helpers; public restored build/valid_manifest/valid_request retain
their strict domains. Replay request/load domains remain distinct and refused by
ordinary/restored loaders until a separately owned preparation adapter exists.
Preserve exact configuration, active/initial difficulties, already agreed seed,
11-value loadouts/lives, signed cash bits, carry, explicit eight script inputs,
pre/post-shop script receipts/presentation context, bonus flag and episode history/
observer-reset intent. Normalize only local receipt lineage for shared entry/after
identities so independent peer-local proofs derive one common manifest; retain
source_application/effect_inputs/campaign_checkpoint and verified original anchor.
Do not raise canonical limits or hash the deeply nested full proof into the manifest.
Full current evidence remains required to build; grammar/seals alone grant no authority.

Backend requires running and a current source preparation, captures its identity/
configuration plus actual announcement/entry/Start/after route receipts, derives with
the genuine current native projector, then rechecks all source values and preparation
identity/configuration/currentness. No frame polling or caller-supplied finish receipt.
Return copies; source/native/anchor changes, missing commitment or stop revoke access.

Tests cover native direct and shop destinations, completed pre/post-shop stories and
pending-story rejection, shared identity despite local receipts, exact preserved
request fields/RNG, strict missing/extra/resealed/domain/history/script/receipt
refusal and unchanged old public grammar. Real ENet earns ORK1/ORT1 where needed
with supplied prior campaign contracts, verifies the backend manifest gate/copies/
revocation and no new runner/epoch/seed effects against real captured source content.
Use pinned Capture seed, isolated APPDATA and stable source. Run new tests plus
restored load regressions and configured format/lint/resource/whitespace checks.
Update evidence/map and leave new work uncommitted; next detached native preparation,
then peer agreement/adoption and automatic/earned/device/internet acceptance.

Load-manifest validation refinement: the restored-load regression's wait loop repeatedly
invoked full native/content receipt verification between packet processing turns.
Diagnostic comparison against the HEAD builder proved both peers' manifests exactly
equal before/after helper extraction. That polling run dropped the host preparation;
using the existing timer-only completion hint allowed the same five-message exchange
and both final fully validated receipts to complete. Change only the test scheduling
condition to the existing hint, retaining all receipt/equality/target-drift assertions;
do not extend production deadlines or weaken receipt validation. Remove temporary
baseline/diagnostic scripts before final runs and rerun new/restored suites on stable
source. This extra validation work adds no production flow or mechanics change.


### Replay episode load manifest evidence (2026-12-11)

Pushed bf8ccfe, then added network_mini_game_replay_episode_load.gd and read-only
backend replay_episode_load_manifest. Genuine entry/native projection validates
complete source/announcement/completed entry; shop routes independently validate
native Start/local ORK1 proof and exact completed after-shop route/receipt. Pending
stories and blocked destinations produce no request. Original internal construction/
grammar helpers are shared while restored public build/valid_manifest/valid_request
retain strict domains. Replay request/load domains and three replay lineage fields
are separate; grammar/seals alone do not grant loader or adoption authority.

Requests retain original saved equipment/lives/cash/carry, both difficulty values,
agreed seed, explicit eight script inputs, bonus flag, pre/post-shop receipts and
final presentation context. Manifests bind source content/configuration, original
history/observer-reset intent and replay application/effect/checkpoint identities.
Only peer-local receipt lineage is normalized for common entry/after identities;
full native/source/actual receipt verification precedes construction. Backend captures
current preparation/identity/configuration and actual owned route evidence, then
rechecks them after derivation. Returns copies; source/native changes or stop revoke
access. No target runner, load wire/epoch/adoption, scene/UI, writer or gameplay/RNG
change is implemented in this step.

build/replay-episode-load-verified-report/report_1: actual Godot exit zero, 11 distinct
cases (four new replay intent/native/ENet, seven restored-load), 5m20s, no errors,
failures, flaky, skips or orphans. New tests cover shared manifests despite local
receipts, exact preserved data/RNG, direct entry and completed pre/post-shop story
receipts, pending/stale refusal, missing/extra/resealed fields/history/inputs/domains,
old public grammar refusing replay domains, and actual ORK1 then ORT1 backend gates
with real captured source content/configuration. Manifest stays absent before both
finishes; copied output/current anchor and unchanged source config/no simulation/
seed advance, native/source revocation and stop are checked. Initial shop/maps/direct
entry and story effects are controlled contracts around native level projection;
prior campaign authority is supplied, not a naturally earned independent-phone run.

Existing restored tests verify independent native target parity/source preservation,
actual five-message agreement/held receipt and target drift, strict/direct manifests,
source/owner/configuration/identity changes, story receipt gates and protocol failures.
A regression wait loop repeatedly called full receipt/content/native verification
before processing packets and timed out/dropped host preparation. Temporary comparison
against HEAD's builder proved identical old/current manifests for both peers. Waiting
on the existing lightweight completion hint allowed the same exchange and full final
receipt validation; only test scheduling was changed, retaining equality and target-
drift assertions. Production deadlines/full validation remain unchanged. Temporary
baseline/diagnostic scripts were removed before final tests. Earlier discovery also
caught an inherited ReplayLoad name collision, a missing explicit bool annotation,
and a fixture defaulting to another shop; corrected before the verified run. Nested
shop rejection remains intact. One compile-broken exploratory run was stopped and
is not validation; an earlier four-case new-suite run separately passed.

Configured format/lint on five GDScripts, literal resource paths and diff whitespace
pass. Inherited Capture seed pin/restore, isolated build/replay-episode-load-profile
APPDATA and stable source through each native run used. No phone/internet/performance/
exported-package acceptance. Plan/refinement preceded corresponding edits. Work
remains uncommitted after bf8ccfe. Next detached native target preparation, then peer
load agreement/adoption and automatic/earned/device/internet acceptance.

### Replay episode native loading, agreement and adoption plan (2026-12-14)

Implement the next backend boundary as one contribution after 91cd258. Keep the
existing approved native continuation loading and input/tick rules unchanged.
No screen, layout or automatic session routing change is included: the Android
session must later consume its actual held view checkpoints before requesting this
explicit backend handoff. Existing frontend approvals are retained.

1. Share detached target preparation through an overridable strict manifest check;
   the restored adapter continues accepting only restored manifests, while a separate
   replay episode adapter accepts only replay manifests. Independently capture target
   episode content/native state, preserve source identity/configuration, exact agreed
   seed, equipment/lives/cash/carry/difficulties/script inputs/history/presentation.
   Verify source and target at each authority boundary, return copied diagnostics,
   invalidate/free drifted pending targets, and consume exactly once without stepping
   or mutating the old source. Grammar alone is not backend authority.
2. Add a separate ORL1 fixed 96-byte digest-only five-message codec using the existing
   send-accounted agreement state machine. Explicit local preparation is required
   before an incoming offer; a packet must never create missing story/view authority
   or prepare a target. Bind current replay next-agreement session/epoch/tick/decision,
   full current manifest and independent diagnostic. Timer polling stays cheap, final
   receipts revalidate state; reject mismatches/invalid send order/timeouts/send failure.
   Route through bounded startup forwarding and clear pending owners on stop.
3. Add explicit replay episode runner activation and adoption with its own strict
   request grammar. Refuse live view borrows; stage future Ready only after a current
   completed load receipt. Construct fresh runner/pause/cursor/episode observer before
   the final source/receipt recheck and one-time consume. Atomically replace source,
   history and context, retire mini-game/input/control owners and preserve pending
   notifications. Hold tick zero until both new views are ready. No new RNG draw,
   gameplay policy or profile/settings writer. Do not share restored wire/request
   domains or accidentally clear/free the newly active target.
4. Test independent native parity and unchanged source/RNG, strict cross-domain
   refusal, actual ENet five-message commitment, no remote preparation, copies and
   source/target/owner drift, send barriers/invalid packets/mismatch/timeout/failure,
   atomic adoption/borrow refusal/early Ready and matching deterministic ticks after
   both views. Earlier campaign and entry/shop authority remains explicitly supplied
   fixture evidence, not an earned campaign. Run new suites and restored preparation/
   adoption regressions; configured format/lint/resource/whitespace checks. Keep source
   stable during identity tests, pin Capture seed and isolate APPDATA under build.
5. Update evidence and repository routing with actual results, leave work uncommitted.
   Next: session checkpoint consumption/original player handoff and automatic route
   orchestration, earned/adverse-network/device/internet/release acceptance.

Loading validation refinement (2026-12-14): the first independent native parity case
passed, but the in-process ENet fixture prepared both peers synchronously without
transport turns. A diagnostic reached host Offer/guest Ready with no protocol error
and lost transport connectivity before completion. Separate phones do not share one
main loop. Yield normal process turns between explicit heavy peer preparations and
before offering; keep actual send-accounted receipts and all final source checks.
Also eliminate repeated full manifest derivation within the same synchronous prepare
stack: reuse its already rechecked snapshot, and use the pending diagnostic directly
when beginning an existing prepared load. Do not cache across API/event boundaries,
weaken source/native verification or extend production transport/agreement deadlines.
Native content hashing cost remains a performance acceptance limitation. Remove the
temporary diagnostic before final stable-source verification.


### Replay episode native loading, agreement and adoption evidence (2026-12-14)

Implemented the planned backend boundary after 91cd258. The separate
network_mini_game_replay_episode_preparation.gd adapter uses an overridable strict
manifest check in the maintained restored preparation; restored public acceptance
still rejects replay domains. Independent target capture/native continuation loading
preserves the agreed seed, saved equipment/lives/cash/carry, both difficulties,
script inputs, history and presentation. Current native-validated replay receipts
and source content/configuration are required by backend prepare/diagnostic/receipt
boundaries. Pending drift frees the target. Freshly checked manifests are reused only
inside their synchronous preparation stack, with no cross-call validation cache.

network_mini_game_replay_episode_load_protocol.gd introduces separate fixed 96-byte
ORL1 digest controls through bounded startup forwarding and the existing five-message
send-accounted agreement. Both peers prepare locally; receiving an offer cannot
prepare a missing target or invent a prior story receipt. Session/epoch/tick/decision,
manifest and independent diagnostic must match. Polling is timer-only; receipt access
fully revalidates current native/source state. Existing deadlines remain unchanged.
Explicit backend APIs: prepare_replay_episode_level, replay_episode_level_diagnostic,
discard_replay_episode_level, offer_replay_episode_load, replay_episode_load_receipt
and the scheduling-only replay_episode_load_complete_hint.

adopt_replay_episode refuses live view borrows, constructs a fresh runner/pause/
cursor/episode observer, rechecks the current receipt/source, consumes the pending
preparation once and atomically adopts context/history. It retires old mini-game/
input/control owners and preserves pending episode notifications. The runner's new
strict replay-request activation delegates to the unchanged continuation input/tick
path. Exact future Ready can stage during staggered adoption; ticks remain held
until both replacement views are ready. Consumed pending APIs cannot free the active
native. Stop/discard/failure cleanup retains the same ownership rules. No screen,
automatic session routing, profile/settings writer or gameplay/RNG policy changed.

Validation on stable source with isolated build APPDATA and inherited Capture seed
pin/restore:

- build/replay-episode-target-verified-report/report_1: actual Godot exit 0, five new
  cases, 5m05.898s, zero errors/failures/flaky/skips/orphans. Independent native target
  equality and unchanged source/RNG, restored-domain refusal, copied diagnostics,
  idempotent preparation/discard, actual ENet five-message held receipts, target drift,
  configuration/identity/source-owner/route changes, unprepared remote offers, codec
  domain/role/length/context/digest refusal, premature sends, send failure and timeout.
- build/replay-episode-adoption-verified-report/report_1: actual Godot exit 0, four
  cases (two new replay, two existing restored), 6m28.411s, all clean. Both paths refuse
  live borrows, atomically replace only after current agreement, retain history/context/
  notifications and a fresh observer, stage early Ready, prevent duplicate consume or
  adoption, hold tick zero for both views and match diagnostics after 20 input-driven
  ticks. Changed targets and invalid future Ready never swap the active native.
- build/replay-episode-load-regression-report/report_2: actual Godot exit 0, seven
  existing restored preparation/load cases, 3m23.924s, all clean. Native parity/source
  preservation, direct strict manifests, actual ENet held receipt/drift, configuration/
  identity/source/owner mutation, both-story-finish gates and protocol errors remain
  intact. Total: 16 distinct passing cases, not repeated inherited test counts.

The first development run passed native parity then failed the ENet receipt wait.
A temporary trace showed host Offer/guest Ready with no protocol error and transport
loss after back-to-back heavy preparations on one main loop. Final fixtures yield
ordinary transport turns between explicit peer preparations and expensive adoption
checks; redundant synchronous manifest work was removed as documented above. No
production deadline or authority check was weakened. The exploratory diagnostic
reported its states only and is not acceptance evidence; it was removed before final
runs. The initial failing run is not counted among the 16 passes.

Configured format/lint on eight changed GDScripts, 161 literal resource references
and diff whitespace pass. Previous campaign/entry authority and script effects are
controlled fixtures around genuine native preparation and actual ORK1/ORL1 ENet;
this is not an uninterrupted earned campaign or independent-phone proof. Native/
content identity validation is expensive in this source checkout; device and exported
performance acceptance remain pending. No APK/exported package, phone or internet
validation was performed. Plan/refinement preceded edits; work remains uncommitted.
Next actual session checkpoint consumption/original player handoff and automatic
orchestration, then earned/adverse-network/device/internet/release acceptance.

### Replay session player handoff and asynchronous preflight plan (2026-12-14)

After pushed 38a647a, implement session checkpoint consumption, independent loading,
peer coordination, adoption and original player entry as one contribution. Reuse the
already approved full original two-player HUD, assigned touch input, existing player
scene, entry fade and both-view Ready barrier without new artwork/prompts/navigation.
Keep the existing completed original scene (or guest lobby) during preparation, as
in the maintained restored handoff. No new frontend direction or mechanics change.

Add an independently owned ORV1 preparation-ready exchange before ORL1 Offer. Both
peers explicitly prepare their native target from their own completed session view
checkpoint; neither remote readiness nor an early packet creates a target, scene,
receipt or adoption authority. Bind source session/epoch/tick/decision, common manifest
and native diagnostic. Permit only one bounded early ORV1 packet with current local
manifest/context; compare its diagnostic after explicit local preparation. Identical
duplicates do not extend its deadline; conflicting/invalid/missing-source packets,
timeout and send failure fail closed. Local readiness must actually be sent and
remote readiness received before the host offers ORL1. Retain the existing unprepared
ORL1 rejection and deadlines. Polling/hints remain cheap, final APIs revalidate source
and target. Clear preflight/early state on discard, stop or adoption.

Add explicit Android begin_replay_episode_player plus deferred automatic scheduling
from newly held announcement/direct-entry, completed entry story, shop Start/no-story
and completed post-shop story checkpoints. A cheap checkpoint identity prevents
repeated native investigation every frame when its route needs another screen.
Require actual existing session getter/seal, exact current owned scene/backend and
generation, local final fade where applicable, no Arcade/Options selection, current
backend level destination and native-validated manifest. Retain complete checkpoint,
route, manifest, owner/backend/generation privately and independently revalidate them
at authority boundaries. No supplied external receipt may substitute for a held view.

Separate prepare, readiness announcement, host Offer and final adoption across normal
processing turns, preserving transport servicing between heavy native/content checks.
Waiting frames check only liveness/owner/generation/deadline and completion hints.
Before adoption require unchanged checkpoint/manifest, complete preflight and current
ORL1 receipt. Release completed view borrows, detach retired progress player, then
explicitly adopt and bind the existing original player scene/controller with its
entry fade. Mark lobby handoff where applicable, clear retired replay/restored owners
without stopping the adopted backend, increment generation and restore ordinary
session driving. Preserve exact settings/history/context/notifications and keep tick
zero until actual entry fades and both Ready views. Back/focus/disconnect/foreign
scene/backend/generation, stale deferred callback, timeout and bind failure stop and
return through the existing lobby path. No new save/profile writer, seed or RNG draw.

Test bounded readiness/duplicates/mismatch/send/timeout and no remote preparation,
real ENet asynchronous slow guest and native diagnostics, production session explicit/
automatic handoff from supplied earlier view contracts for direct/shop/post-story
routes, original player binding/fades and both-Ready tick hold, exact state and matching
network ticks. Where practical earn actual original post-shop view completion rather
than supplying it. Include missing seals/fades/checkpoints, stale source/owner/backend/
generation callbacks, selection/platform gates, timeout/focus/Back/factory failure and
cleanup. Clearly label controlled prior campaign authority and shared in-process VGA.
Run focused new suites plus relevant restored session and replay original-view/backend
regressions; configured format/lint/resources/whitespace checks. Keep source fixed
through native tests and APPDATA isolated under build. Update evidence/map, leave new
work uncommitted; next broader automatic campaign orchestration and earned/adverse/
device/internet/exported acceptance. User's one commit authorization was consumed.

Session plan refinement: the new view-preparation exchange gets its own bounded
120-second deadline and the new whole-session load owner a 240-second deadline,
covering independent content/native preparation plus final view/state checks. These
are menu/loading ownership bounds, not simulation timing. Existing ORL1 (30 seconds),
restored loading and transport deadlines remain unchanged. The source checkout's
measured heavy identity checks motivate explicit transport turns and separate bounds;
these values are not device performance acceptance.

Session fixture refinement: two simulated phones share one SceneTree/VGA in this
suite. Run their production session processing on alternating ordinary frames so
independent heavy preparations get transport turns; transport/scene processing itself
continues normally. This does not change production pacing or replace native/receipt
checks, and is explicitly not independent-process/device performance evidence.

Session review refinement: prioritize an active load owner before the ordinary
setup-error/backend guard so disconnects cannot strand loading. Suppress already
queued shop observations while loading. Check the announcement's existing
_finished_here flag (entry/post-shop owners use _local_finished). Split final
receipt verification and adoption into separate processing turns; adoption still
rechecks the exact current view checkpoint and its fully validated backend receipt.
Use the ORL1 receipt's current manifest/diagnostic to avoid re-verifying the same
native state redundantly in one stack. Add fixture stage/error traces and transport
turns during controlled prior-view setup. The first exploratory scene run was
explicitly stopped on review before any successful result; it is not validation.

Entry contract refinement: the maintained held direct-entry ledger intentionally has
request {} and no held member; post-shop routes have held true. Require the held flag
only for post-shop destinations, retain prior session held/seal and native rederivation
for every route. The announcement's original fade flag remains _finished_here. The
second exploratory scene run was stopped after its trace showed no entry rather than
waiting out an ineligible direct route; add an immediate eligibility assertion before
automatic handoff. Do not add fields to or change the existing route formats.

Post-story validation refinement: the direct/shop case passed on the revised source,
but the actual-story case returned to lobby with owner_changed and its generic long
wait obscured the preceding barrier. Isolate that case in its own suite, serialize
the two in-process original VGA entry presentations as the existing reference fixture
does, log each view/receipt boundary, and make presentation waits fail promptly with
owner/backend/transport state. Keep actual both-final-fade and native load assertions;
do not replace them with supplied story completion or relax production ownership.
The 10m53s exploratory run failed (one runtime error/four assertions) and is not final
acceptance, despite its passing direct/shop case.

Isolated story trace: both original views and ORT1 were complete and connected;
the fixture waited for fade_black although its controlled script contained only
W10 and never invoked that hook. Include the original ]C clear directive in the
controlled post-shop script before earning ORK1, as the maintained original-view
fixture does. This exercises an actual held guest final black fade and both-finish
receipt; no campaign data or production presentation/timing changes. Keep the
short fail-fast diagnostic waits. The isolated failure is fixture evidence only.
Use the runner's documented per-case ignore option to isolate this case; an attempted
extra inherited test wrapper could not resolve its base class and was removed.

Transport investigation plan: the corrected held-fade fixture reached both local
finishes, but P2 completed ORT1 while P1 disconnected before its receipt. Verify the
installed Godot API, then flush already queued reliable session packets immediately
after successful put_packet, before synchronous source/receipt callbacks can delay
the next poll. ENetConnection.flush is available in the actual Godot 4.7.2 runtime
(probed locally); it sends queued traffic without polling or reentering handlers.
Preserve packet bytes/order, reliable channel, send return values, failure paths,
all validation and all transport/protocol deadlines. Compare the same actual-story
case before/after, then run LAN/startup regressions as this touches shared session
transport. Do not claim a cause or acceptance unless the original case passes.

Verified-evidence snapshot refinement: flushing passed the previously missing both-
finish checkpoint, but the actual-view handoff still disconnected during repeated
entry validation. Expose the already captured/rechecked source/announcement/entry/
Start/after/menu evidence beside the native-validated manifest in one read-only
backend snapshot. Preserve all existing native/content and before/after source checks;
manifest-only access delegates to that snapshot. The session compares its private
completed checkpoint, exact view/backend/generation/fade and full retained local
source/receipt lineage against that single fresh evidence object instead of calling
several public getters that repeat the same native derivation. Do not cache evidence
across processing turns or accept caller-provided evidence. Existing public checkpoint
getters remain unchanged. Add faithful private binding fields to controlled prior-view
fixtures. Exact actual story/fade evidence and backend adoption checks remain mandatory.

Scene validation scope refinement: exported players use a fixed packaged build stamp;
the editor repeatedly scans loose source files. For scene orchestration tests, capture
one real native/client/engine identity from the frozen checkout, then provide that
fixed build stamp through test-only preparation subclasses while still capturing and
verifying fresh real content and native state. Add narrow overridable identity and
replay-target factories whose production defaults are exactly the existing strict
Identity.from_content/new preparation behavior. Keep all default source-identity,
content/owner drift, native preparation and protocol regressions on the unmodified
verification path. Label scene results as export-style fixed-build identity tests,
not loose-source-drift, performance, exported-package or phone acceptance. Test source
remains frozen through each run. This isolates UI/session ownership without extending
ENet/protocol deadlines or hiding content/native mutations.

Loading liveness refinement (supersedes unchanged-timeout proposal): the fixed-build
probe did not resolve transport loss, so remove its test provider/factory seams and
retain strict live identity/content checks everywhere. Native validation can block
packet servicing long enough to trip ENet acknowledgement timing while the original
view is held. Add an idempotent campaign-loading transport mode with 30-second minimum
and 120-second maximum reliable ACK silence, restoring ENet defaults after both new
views Ready and on close. No hello/connect timeout changes; focus/explicit failure
still closes immediately. Menu loss detection may consequently take longer.

For ORL1 only, subclass the existing agreement with 30-second progress deadlines and
an absolute 150-second cap; actual phase advancement/new successful sends reset the
progress deadline, identical duplicates never do. Preserve the original default
ordinary/restored agreement, strict mismatch/source/state checks, send accounting and
240-second whole-owner bound. This changes loading liveness only, not simulation tick
rules or RNG. Test progress vs duplicate/cap expiry and grace restoration, plus real
original story/native/ENet flow, default source drift and LAN/startup regressions.

Installed APIs are verified against Godot runtime/reflection. ENet timeout semantics
and zero-argument default restoration follow the upstream implementation:
https://github.com/godotengine/godot/blob/master/thirdparty/enet/peer.c and
https://docs.godotengine.org/en/4.4/classes/class_enetpacketpeer.html . The narrow flush
change remains; prior probes are exploratory, not acceptance/performance evidence.

Progress-bound refinement: the actual original-view path now reaches ORL1, but its
heavy receive/source checks exceed a 30-second progress leg. Use 60-second progress
legs with an absolute 180-second ORL1 cap, still inside the 240-second session owner.
Only fresh phase progress/new successful sends extend a leg; duplicates never do.
The guest's stage-two scheduling uses the completed preparation hint and waits for
the host's offer, whose receive/receipt/adoption APIs still fully verify current
source/native state. Arm transport grace immediately when continuing becomes true,
not after a later frame. Preserve backend error causes when loading cleanup runs.
Add explicit progress/duplicate/cap and both-Ready grace-restoration assertions.

Final timer-test refinement: store the ORL1 absolute expiry directly rather than
subtracting a synthetic start time in the cap test. This preserves the same
180-second cap and 60-second progress legs while allowing deterministic expiry
checks even when process uptime is less than 180 seconds. Rerun focused preflight/
progress tests and the existing replay manifest suite after this equivalent change.


## Replay session loading and original player handoff evidence (2026-12-14)

Implemented the planned next large contribution after pushing `38a647a` (independent
replay target preparation/agreement/adoption). This session handoff contribution
reuses the approved original screens; no Rust gameplay, ticks,
movement, damage or RNG rules changed.

`network_session.gd::begin_replay_episode_player` and its guarded deferred scheduler
consume a completed direct announcement, entry story, shop Start or post-shop story
checkpoint. Eligibility requires Android, the exact current view/backend/generation,
original local fade completion, a valid private checkpoint seal and full retained
source/route/receipt lineage. Active Arcade/Options, stale callbacks, foreign scenes
and altered seals cannot start loading. One fresh backend `replay_episode_load_snapshot`
returns the native-validated manifest and captured/rechecked proof together; no proof
is cached across turns and no caller-supplied proof grants authority.

Explicit local preparation precedes the separate fixed-size ORV1 readiness exchange
(`network_mini_game_replay_episode_view_protocol.gd` and `_view_load.gd`). Both peers
must actually send and receive matching preparation identities before the host offers
ORL1 loading. A slower guest may retain one bounded early readiness packet without
allocating a target; only explicit local preparation consumes it. Conflicts and expiry
fail closed; identical duplicates do not extend deadlines. ORL1 receipt/source/native
checks still precede one-time adoption. The session releases the old view, adopts the
fresh native/context/history/observer, and binds the existing original player. Original
entry fades and both-view Ready hold tick zero; tests then advance ten equal ticks.
Timeout, focus loss, owner drift and binding failure use the existing lobby cleanup.

Loading liveness is deliberately scoped: successful reliable sends flush queued
traffic before expensive synchronous validation; campaign continuation enables ENet
30-second minimum/120-second maximum ACK silence, restored to defaults after both
new player views Ready or cleared on close. Hello/connect deadlines remain unchanged.
A lost peer during held menus may therefore take longer to detect. ORV1 readiness
has a 120-second bound. The replay-only ORL1 subclass allows 60 seconds per fresh
progress leg and an absolute 180-second cap; only actual new sends/phase advancement
extend progress, never duplicates. The whole session loading owner has a 240-second
bound. Checks run between synchronous calls, so these are scheduling bounds rather
than hard real-time interruption guarantees. Ordinary/restored agreement deadlines
remain unchanged. This supersedes the initial unchanged-timeout and fixed-stamp test
proposals above; all fixed-identity test seams were removed. Live source/content/native
verification remains enabled in every successful run.

Successful isolated Windows Godot runs (actual OS exit 0, no errors, failures, flaky
cases, skips or orphans; independent absolute APPDATA test profiles):

| Report under build/ | Distinct cases | Duration | Coverage |
|---|---:|---|---|
| replay-player-scene-complete-report/report_1 | 4 | 15m54.367s | Automatic direct/shop entry, actual original post-shop story and held guest final fade, ORT1/ORV1/ORL1, original player/Ready/equal ticks, ownership/refusal and cleanup |
| replay-loading-protocol-verified-report/report_1 | 14 | 2m47.121s | Four readiness/progress cases plus six LAN and four startup regressions |
| replay-session-regression-verified-report/report_1 | 14 | 10m13.081s | Four restored scene, four replay post-shop scene and six ordinary gameplay regressions |
| replay-final-manifest-report/report_1 | 4 | 2m10.780s | Existing strict replay manifest/native/source/ENet regression after snapshot refactor |
| replay-final-focused-report/report_1 | 4 repeated | 2m48.818s | Final readiness/progress suite after equivalent absolute-expiry storage cleanup |

Total: **36 distinct cases**, plus the four-case final rerun. The full scene/regression
runs preceded the equivalent expiry-storage cleanup; the focused protocol and manifest
runs followed it. Ten changed GDScripts pass formatter check and lint; all 177 literal
load/preload resources exist; `git diff --check` passes. Source files remained frozen
through native identity/content runs. Exploratory failed/stopped probes described above
are excluded from these counts.

Prior campaign/session contracts in these fixtures are supplied. The post-shop test
uses actual original views, both final fades and actual ORK1/ORT1 receipts, but shared
in-process VGA requires serialized setup and alternating driver frames. This proves
source integration, not independent-process performance or a naturally earned complete
campaign. Native/content validation is expensive in this loose-source environment;
Android timing/performance still needs measurement. No APK/exported package was handed
over and no physical-phone, separate-network, NAT or relay acceptance is claimed.

Next: complete the remaining automatic replay campaign ownership/orchestration from
prior stages, then earn and repeat uninterrupted campaign/mini-game/replay journeys.
Follow with independent-process long/adverse/lifecycle runs and loading performance
work. Physical phones and the unimplemented internet transport/signaling/NAT/relay
milestone remain separate, substantial work; see the current assessment at the top.

## Automatic replay continuation plan (2026-12-14)

Start from an existing published replay completion in a live Android session.
Keep publication explicit. Dispatch one deferred action per owned checkpoint,
rechecking the current scene, backend, generation, selection and stage on delivery.
Use the existing high-score and optional credits owners. Wait for their completed
receipts, prepare reward and next episode once each, observe the existing peer
agreements and open the approved announcement. Derive entry story, Arcade or
level from the current backend route. After host Start, dispatch any required
post-shop story before the existing player preparation and both-Ready barrier.
Never advance an active view, repeat entropy draws, or infer a destination for
a blocked route. Reuse existing failure cleanup and keep manual APIs available.
No new screens, simulation, profile writes or wire formats are introduced.

Check routing with controlled session stages, stale callbacks and waiting owners.
Exercise automatic post-Start entry using the existing ENet/native scene fixture,
including delayed guest fade and equal flight ticks where the runtime is available.
Record limits separately from naturally earned journeys and device acceptance.

## Automatic replay continuation evidence (2026-12-14)

The session dispatches one deferred transition per current owner, generation
and action. It rechecks eligibility on delivery. Existing stage methods validate
the receipts and perform all work. Waiting bindings suppress repeated reward
and seed preparation. A blocked destination stays held. The original host still
controls screen advances and Start. Earlier comparison, application and explicit
publication must be supplied before the automatic high-score transition.

All three isolated headless Godot runs exited zero with no errors, failures,
skips, flaky cases or orphans. Reports under build/ were auto-route (2),
auto-owners (16) and auto-route-scenes (4). Controlled score completion through
reward and plan used scheduled calls with a delayed guest and one host seed.
Selection, platform and scene changes canceled queued work. The four owner
suites exercise existing credits, announcement, entry story and shop APIs.
The player suite exercised direct and shop loading, scheduled post-shop story
entry with delayed guest fade, matching ticks and failure cleanup. It serializes
story startup and supplies earlier authority. These cases do not exercise every
automatic edge together or prove an uninterrupted earned campaign.

In the shared-process story test the host logged loading at 506988 ms and
continuation at 763163 ms. The final synchronous call crossed the 240 s
deadline checked between stages. Measure and reduce repeated native validation
in independent processes before drawing conclusions about Android latency.
No timeout, transport, game tick or RNG policy changed.

## Replay ending through automatic profile publication plan (2026-12-14)

Use the existing deferred Android session scheduler only after the current
ending owner has both final receipts. Revalidate the exact owned ending and
route for each action. Hold an ending with no verified run, without opening a
writer. Compare observed completion inputs over OTR9, host proposing and guest
preparing. Only a current comparison authorizes preparation of the existing
ORP1 executor. Preserve both Ready before local reconciliation and commit,
disk verification, acknowledgment, metadata and one-time banner ownership.

Both applied receipts can be acknowledged while the other session still has
publication queued. Extend replay-only ORP1 with kind 4 (published), retaining
the 96-byte layout and existing kind numbers. Bind it to the sender's already
acknowledged applied digest and exact context. Require a successful local send
and matching remote publication before automatic high-score entry. Reject
premature, foreign or changed evidence. Bound the wait from the first local
or remote announcement without extension on duplicates. No writes on packet
receipt alone before local preparation. Retain manual APIs and prior successful
local writes on failure. Require matching client builds.

Test isolated two-peer progression from supplied ending evidence through the
original high-score owner with delayed guest preparation and publication.
Exercise invalid evidence, duplicate packets, timeout, failed send, source loss,
and unobserved endings. Run targeted publication, profile and progression
regressions. No simulation, profile format, gameplay or new screen changes.

## Replay ending through automatic profile publication evidence (2026-12-14)

The Android session now dispatches from the current completed ending through
OTR9 comparison and ORP1 local profile preparation, publication and the existing
score owner. Missing observation evidence holds the ending without opening a
writer. Cheap stage hints select work. The existing source, route, comparison,
writer and publication APIs validate it before each handoff.

ORP1 now accepts kind 4, published. It repeats the sender's applied digest
after both write receipts and local metadata delivery. Each automatic score
transition requires a successful local send and matching remote confirmation.
The 30-second publication wait starts on the first local send or incoming
confirmation. Exact duplicates cannot restart it. Both phones need matching
builds. A disconnect after a local commit leaves that commit in place.

Isolated headless Godot runs under build/auto-completion-*-report/report_1
all exited zero for live (5), profiles (33 executions including inherited
repeats, 12 distinct), ending (3) and next-solo (2). Across the four reports
22 distinct cases passed without errors, failures, skips, flaky cases or
orphans. The new live suite supplies prior ending and observer inputs, uses
real ENet and native isolated files, and runs both schedulers to the original
nonqualifying high-score completion. It also separates guest comparison, Ready
and publication, verifies unchanged files at score entry, stale scene refusal,
receipt conflicts, premature messages, single send, timeout and send failure.
The native ending regression separately checks missing observation authority.
An initial test read a deferred owner too early and was corrected. A concurrent
port collision invalidated the first downstream run, replaced by next-solo.

No naturally earned uninterrupted run, phone, exported build or internet test
was performed. The earlier synchronous loading overrun remains open.

## Replay load validation performance plan (2026-12-14)

Measure script projections per fresh post-shop manifest using the existing
counting campaign fixture. Record wall time for context. Compare identical
fixtures before and after changing validation. Consolidate menu and Start
derivation, obtain choice and receipt from the same live agreement, and
avoid recursive story completion checks while preserving exact final context.
Use paired fresh reads around manifest construction. Keep owned copies,
current content, native script, scene, source, peer receipt, history and
pending-target checks. Do not cache across calls or change timeout, tick,
RNG or protocol behavior. Exercise stale sources, changed native results,
unfinished stories, receipt copies and the existing two-peer scene journey.
Report shared-process limits separately from device or network performance.

## Replay load validation performance evidence (2026-12-14)

Replay shop project_start derives menu and choice together. Agreement
current_start checks the live provider around that projection and returns
owned source, menu, committed choice and receipt together. The backend checks
the owner and rereads the proof around load construction. The story destination
uses the page owner's completion flag, reconstructs the final receipt and
checks the freshly derived story against the owned descriptor. The load builder
validates a shop entry through that Start projection. Direct entry retains
its independent check. No result survives as a cache between operations.

The same controlled post-shop manifest test counted campaign run_script calls
per peer. Both dropped from 108 to 18. Times in milliseconds were 7685 and
6922 before, 1947 and 2024 after. The regression allows 1–20 projections
and checks changed native output and revoked authority. These counts include
fixture script responses. Wall time is diagnostic, with no timing assertion.

Shared-process headless Godot scene measurements from stage 0 to continued,
in seconds, compare build/auto-route-scenes.log with build/replay-faster-scenes.log.

| Route | Host before | Host after | Guest before | Guest after |
| --- | ---: | ---: | ---: | ---: |
| Shop | 177.46 | 109.28 | 133.88 | 81.82 |
| Post-shop story | 256.18 | 109.85 | 238.29 | 80.87 |

The story route stayed within the existing 240 s deadline in this run. These
are single observations with supplied prior authority, alternating drivers,
shared VGA and concurrent regression work. They exclude later Ready and tick
checks, which passed separately in the same cases. Loading remains slow.
The timeout still only checks between calls. Independent processes, earned
runs and physical Android timing remain open.

Headless Godot exited zero for manifest-before (4 baseline), manifest-after
(4), replay-faster-shop (40 including inherited repeats, 16 distinct) and
replay-faster-scenes (4). All 24 distinct final cases passed without errors,
failures, flaky cases, skips or orphans. See the matching build/ report
directories. Formatting, lint and whitespace checks passed.
