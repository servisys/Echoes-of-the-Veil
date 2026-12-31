# Recovery
The restored workspace had no commits. Reconstruct from the approved design and conversation, revalidate every feature. Previous local history through 1cb92f3 unavailable. Read git log -1 for current HEAD. No remote writes without explicit permission.

## 2026-12-13
User approved pushing reconstructed commits to main on servisys/Echoes-of-the-Veil. Initial recovery push succeeded. Local branch work, use git push origin HEAD:main and compare remote hash. No release authorization.
Rebuilt solo campaign, bridge, village, abbey, spirit realm, character paths, gear, talents, save/load and touch HUD. Web export succeeded. Next restore authoritative multiplayer, guilds, crypt, events, expand region and content, validate mobile exports. Pre-reset test results do not apply.

Added route indicator, synthesized bell and tests/traversal.gd. Web package generated outside git in /workspace/shared/downloads/Echoes-web.zip. Rebuild if cloud resets using README. Next priority is restoring co-op with a separate server-side save and repeatable localhost tests. No online service deployed.

Local WebSocket host and clients restored. Four persistent seats, leader, readiness, rally, six roles, Sentinel and abbey oath. Two native clients passed battle and restart tests. See README. Next work crypt, guilds and estuary event.

Crypt and persistent Prism integrated. Two native clients passed the full journey and restart. Remaining shared systems include guild membership, invitations, glory and the timed estuary event. See ARCHITECTURE.md for authority boundaries and KNOWN_ISSUES.md for release gaps.

Restored persistent local guilds, invitations, succession, glory and timed estuary event. Web exported successfully. Two native clients earned five total glory, transferred leadership and restored state on a new host. Next work mobile packaging, regional content, network beyond localhost and improved visual fidelity.

## Mobile development packaging
Added an original SVG icon and ARM64/x86-64 Android preset. Exported, signed with a development certificate and verified the APK. Exported unsigned iOS Xcode project with simulator and device libraries. No Android device, KVM or macOS/Xcode here. Device execution, profiling, production signing and distribution are pending. Web rebuilt. Archives live under /workspace/shared/downloads and are disposable. Sources and export presets tracked in Git.

For this Linux workspace use /tmp/gdmobile with bash for headless exports, /tmp/data/godot/export_templates/4.7.2.stable, /tmp/apktools/usr/lib/android-sdk and LD_LIBRARY_PATH=/tmp/apktools/usr/lib/x86_64-linux-gnu/android. These temporary dependencies can disappear. See README for standard setup. Do not commit keys. Further priorities include expanded original regional content, online identity, private multi-machine testing, multiplayer HUD and controls, performance and release QA.

Valbruma extends the continuous south road to z=118. Leda's solo quest unlocks on completion of the ferry story. Memory discovery, wave hazards, shelter and two persistent choices integrated. tests/hamlet.gd PASS. Rebuilt Web only for this change. Android and Xcode downloads still correspond to the earlier mobile packaging checkpoint.

Phone testing requested. scripts/preview.py serves only index.* assets from the Web export on 0.0.0.0:3000. Current Cloud configuration exposed SSH only on last check. Owner needs HTTP Previews 3000 applied to this chat. Check environment status and the listener before sharing the actual portal URL. Do not deploy publicly. scripts/standalone.py also generates build/Echoes.html.

## Touch and navigation checkpoint
All development archives now include Valbruma and the visible stick, simultaneous action handling, orientation toward the next waypoint and automatic solo save on focus loss. Android development signature and APK content checks passed. The unsigned Xcode project passed structural checks. Physical device and iOS compilation still pending. Native and Chromium checks in TEST_RESULTS.md. The preview server supports SIGHUP to reload the latest exported files. On last portal check only SSH was configured. Confirm HTTP 3000 before giving the owner a link. See ROADMAP.md for outstanding milestones.

## Local reconnect checkpoint
Automatic reconnect and 20-second seat reservation now tested, including duplicate rejection and server restart. Full tests/party.sh passed again. Web and standalone HTML rebuilt. The Cloud editor reports a locked draft and possible publication in progress. HTTP 3000 remains unapplied at last check. Changes retained per editor. No public deployment or configuration writes made. Recheck portals and restart scripts/preview.py if publication restores the workspace.

## Public browser playtest • 2026-12-13
User explicitly requested public access from outside home. Published the single-player Web export from 1d8d3cc via the public repository's separate gh-pages branch at https://servisys.github.io/Echoes-of-the-Veil/ . No changes to Cloud configuration required. GitHub Pages deployment 8511268306 succeeded at 2bd47acad1246291990aa985f295e69110423120. The cloud draft issue is separate. No multiplayer host, signing materials, mobile artifacts or user saves included on Pages. Main does not automatically publish. scripts/public_web.py prepares a separate static directory after a Web export. Include matching Godot LICENSE.txt and COPYRIGHT.txt in the static package. Additional releases require appropriate authorization.

## Private transport checkpoint
Added optional WSS private hosts, four reusable seat credentials, explicit endpoint confirmation and return to campaign. The public GitHub Pages playtest still runs the solo version from 1d8d3cc. No remote multiplayer service deployed. The standard host is still loopback only. See README and tests/private.sh. Development downloads refreshed. Next work remains cross-device testing, durable identity and revocation, further region and gameplay content, visual and performance polish and device QA.

## Solo transformations checkpoint
Vampire wings and animated wolf form integrated with combat, HUD, light sources, Patto, death and persistence. 180 path combinations tested. Refreshed Web, standalone HTML, development APK and unsigned Xcode project. Android signature and content verification plus Xcode structural and archive checks passed. No device execution. Public playtest unchanged. Next priorities include regional combat variety, more discovery routes, art refinement and streaming. Continue to separate solo progression from the authoritative party.
Implemented camera-driven static scenery streaming before visual redesign. See tests/render.cjs for draw counts, tests/scenery.gd for boundaries.

## Third-person fantasy art pass • 2026-12-13
Following the player's visual references, the valley now has original layered armour, a moving gold-bordered cloak, a closer camera, flowering meadows, pine groves, a cloud sky and a northern citadel. A camera-relative compass shows the route, enemies and party. Vista still switches to an elevated view. The distant citadel is scenery beyond the abbey boundary. Web and private port 3000 refreshed. The public Pages build remains at 2bd47ac. No public redeployment. See tests/capture.gd for reproducible native screenshots with and without the HUD.
Next priorities are device profiling, material and foliage detail, distinct NPC silhouettes, combat readability at close range and regional content. Physical mobile QA and full distribution remain open.

## Standing public Web release instruction • 2026-12-13
The owner requested that every new version update the same public link. This supersedes earlier notes limiting public updates to the first playtest. Published the tested a0f1dc8 game at https://servisys.github.io/Echoes-of-the-Veil/ on gh-pages commit a43bdd5. GitHub Pages reported built and deployment 8515411302 succeeded. No multiplayer service was deployed. The public package loaded in local Chromium with touch emulation. The cloud network proxy returned HTTP 403 for direct requests to the Pages domain, so external device access remains unverified.
Run scripts/release-web.sh --publish after pushing each new playable revision to main. It checks the source, tests an isolated export, updates gh-pages and polls GitHub. No background job runs on ordinary source pushes. The public HTML references a content-specific pack filename to reduce stale mobile caches.

## Abbey guardians • 2026-12-13
The solo guardians now have separate attacks, danger footprints with a timer, a focus panel and automatic combat framing. Last-moment evasion restores Echo cooldown and can charge a dormant curse. The abbey replay uses the same mechanics. No migration needed. Group Sentinel rules are unchanged. Added tests/guardians.gd to the Web release gate and tests/capture_combat.gd for visual checks.

Public Web update d17a399 deployed to gh-pages 3a5e83d, GitHub Pages deployment 8515550266. The release script reported built. Development Web, standalone HTML, Android dev APK and iOS Xcode archive refreshed in the cloud. Next steps include expanded regional encounters, improved character variety and device validation. The project is still in development.

## Passo del Sale • 2026-12-13
Extended the southern boundary from 118 to 181 metres for solo saves with either Valbruma outcome. The pass adds a warm canyon, moving salt winds, two recoverable voices and a permanent fast travel link to Mira. The salt save section defaults to an unexplored pass. The original multiplayer boundary remains unchanged. Added tests/salt.gd to the release gate and tests/capture_salt.gd for visual checks.
Published 132c24a as gh-pages ccd4a36. Deployment 8515625778 succeeded at https://servisys.github.io/Echoes-of-the-Veil/. Updated development downloads. Next work includes NPC variety, multiplayer progression and persistent identity. Distribution and physical device testing are still open.

## Residents and testimonies • 2026-12-13
Mira, Ivo, Leda and three villagers now use original single-mesh outfits, faces and role-specific styling. Solo residents turn to nearby travellers. Speaker names and contextual buttons use interaction range. After the well decision, collect Toma, Ari and Nilo's accounts by speaking to survivors or listening to memories. Unheard accounts have turquoise map dots. The journal and one-time +3 renown reward persist via valbruma.heard. Old saves default to zero accounts. tests/residents.gd and tests/salt_route.gd now gate Web releases.
Published a93dfdf at gh-pages c5284fe, GitHub Pages deployment 8515691423 succeeded. Web, standalone HTML, development Android APK and unsigned Xcode project refreshed. Next work includes private roster revocation and shared progression. Mobile device QA and production readiness remain open.

## Private access control • 2026-12-13
Added live per-seat revocation and renewal for private WSS sessions. The server polls a local roster, rejects admissions during an invalid update, removes stale reservations on key changes and leaves unrelated players connected. No external host was provisioned and no real invitation was changed. The host command and test procedure are in README.md.
Published 83da980 as gh-pages b154c55. GitHub Pages deployment 8515746900 succeeded. Web, standalone HTML, development APK and unsigned Xcode project refreshed. Durable identity independent of roster position, shared progression and physical device testing remain open.

## Company sigils • 2026-12-13
Bastion, Resonance and Current are earned through the Sentinel, Prism and successful estuary deliveries. Solo progression remains independent. Group members may change one active sigil near Mira. The host checks eligibility, range and movement or skill effects. Old profiles use existing wins and relic fields. Previous individual estuary contributions were not stored, so Current requires a new successful event. tests/sigils.gd covers host mechanics. tests/party.sh now performs a third host launch to check both players' saved choices.
Published 2a39f49 as gh-pages 8c3cf54. Deployment 8515801258 succeeded. Web, standalone HTML, development APK and unsigned Xcode project refreshed. No shared server deployed. Next priorities include identity outside assigned seats, regional party encounters and device QA.

## Private profiles • 2026-12-13
The private server now separates persistent identities from connection slots. Operators can use --assign to issue a fresh invitation for another profile and recover a previous profile on a different seat. Original profiles 1–4 remain compatible. Durable guild ownership and estuary progress follow the player. Operators must retain a private index of assigned numbers. Tests use disposable profiles only.
Published 5bba180 as gh-pages 8888a83. GitHub Pages reported built. Verified all ten release checks and WebGL rendering.

## Coro di Valbruma • 2026-12-13
Repeatable solo event after the Salt Pass and cooperative event at the fifth party rally. The host checks distances, sequence, time and distinct profiles. Successful responses count toward guild glory. The 120-second Echo healing effect and event progress expire on session end. The party test now plays through the event after restoring two profiles. Remaining work includes device playtests, wider encounter variety and shared hosting.
Published 7b94145 as gh-pages 0d0032a. GitHub Pages deployment 8520763711 succeeded. Staged WebGL startup passed in Chromium. Direct public HTTP check blocked by the Cloud proxy. The public game remains solo.

## Village and abbey art • 2026-12-13
Original slate, timber and masonry shaders use per-instance finish data on the existing sector batches. The landscape grain texture is shared across the new surfaces, soil and sky. Added a stained glass portal, framed lanterns and halos, scattered flowers, wind and distant grass fade, worn stone paving, embroidered cloth and new armour profiles. The initial camera is slightly farther back. Health and cooldown ornaments use the existing HUD and ignore pointer input. Compare tests/capture.gd at z=10 and -12. Next work includes richer tree silhouettes, character animation and device profiling.
Published 9efc7fa as gh-pages 648976a. GitHub Pages deployment 8521233345 succeeded. First Web sample increased geometry cost. Recheck after simplifying redundant subdivisions and hidden vegetation.
The follow-up trims cylinder rings, skips vegetation under houses and clips meadow strips after the wind fade ends. The sector test now runs in the public release checks.
Published 3460ee5 as gh-pages 1d131c9. GitHub Pages deployment 8521268482 succeeded. Staged and local Web samples agree. The optional profile touch test passed. The next visual priorities are pine silhouettes and character motion. Test on hardware before treating browser rendering counts as a performance result.

## Pine canopy and character movement • 2026-12-13
Near pines use layered boughs, serrated edges and wind. Distant crowns share branch directions and switch to simpler geometry. The player's running cycle follows actual displacement. Knees, elbows and torso now move during running, dodging, striking and Echo. Private clients derive poses from host positions and ability clocks without new network messages. An actor stops running when samples go stale. tests/stride.gd exercises these rules, and tests/capture_stride.gd captures four phases from the side. Further work includes terrain relief, richer encounter animation, content and physical hardware checks.
Published fc249a8 as gh-pages 73b85c6. GitHub Pages deployment 8521330470 succeeded. Both party seats passed the full regression and WebGL started in Chromium. Next target is guardian movement and encounter identity, followed by terrain and exploration.

## Guardian silhouettes and warnings • 2026-12-13
The pine warden has a forked crest and sunburst, the weaver a turning halo and interlaced squares, and the bell keeper a brass mantle and inward chevrons around a safe center. Pursuit uses the articulated gait. The warning uses the same progress and radii as damage. Grass responds separately to each zone. Rooted casts pause, turn blue and now consume only time after the root expires when a frame crosses that boundary. The combat panel accounts for pauses when prioritizing simultaneous attacks. Next work is terrain relief and explorable regional routes.
Published 92cacfd as gh-pages 0912415. Pages deployment 8521394835 succeeded. Next HUD refinement should round positive sub-tenth warnings upward. The current countdown can display 0.0 shortly before impact.

## Alise's observatory • 2026-12-13
A continuous 41 m eastern extension rises 8 m above the ford. The solo journal pins the route from the village. Echo at two lenses in either order restores the astrolabe. The player chooses a permanent perfect-dodge heal or shorter dash cooldown, plus three renown once. State is stored under stars. Private parties can rally at the summit with host-authoritative elevation. The narrative and rewards are solo only. Visibility checks hide the moving astrolabe when it blocks the downhill camera. Guardian countdowns now round remaining positive time upward.
Published 720d376 as gh-pages 1dbd2d7. GitHub Pages deployment 8521488073 succeeded. WebGL and journal touch verified in Chromium. Next work includes the spirit realm and class discovery routes, followed by more regional encounters and mobile testing.

## Sunken cloister • 2026-12-14
Solo M06/M07 adds a second spirit area with an arched gallery, animated lake, spectral sky and motes. Speak to the Guide, collect the moon seal, then interact at its portal. Follow the three voices in class order, then activate the center and return with F. At the bell with three renown, Patto switches between the original hybrid, new discipline and base class. The path save stores verses and secret. Existing profiles default to zero verses. Tests cover six routes, resuming after two voices and each discipline in combat. Published 04f834f as gh-pages 4c4fdf7. GitHub Pages deployment 8527455031 succeeded. The remote HTML references the tested veil-09fdf9d7c434296d.pck. The cloud proxy returned 403 when fetching the live URL. Next work includes contact shadows and foot ripples, more regional encounters and device testing.

## Ground contact and spirit wakes • 2026-12-14
Articulated figures have a soft contact shadow following the two eastern slopes. The wolf keeps a longer shadow while human meshes are hidden. The cloister samples the planted boot at alternating stride peaks. Six reusable planes carry cyan foam and gold dash ripples. They fade in 0.92 seconds and clear on exit. No gameplay or profile data changes. The Web release includes the wake test.
Published 374c81a as gh-pages ba60f26. Pages deployment 8527548237 succeeded. A disposable Chromium run showed the center crystal obscuring the hero. The follow-up camera change hides intervening gems, stops the camera short of the outer pillars and clamps restored lake positions to the walkable circle.
Published 0fd55e8 as gh-pages 2e670bc. GitHub Pages deployment 8527575699 succeeded. Remote HTML references the tested veil-b9333e7b93388a88.pck. The 480×240 browser comparison confirmed the crystal no longer blocks the hero. Next work is new regional encounters and character variety. Device QA and online hosting are still outstanding.

## Archive of Bells • 2026-12-14
Fixed the post-Salt loop reported at 48 renown. The old objective kept pointing back to the abbey with no quest continuation. E within eight metres now opens the Archive. F still reaches the spirit realm. Match three voices to sun or moon, with Leda tied to the Valbruma ending. At the altar choose protection or stronger Echo and receive four renown once. The journal allows an early exit. Tests import a profile without the archive section and resume in the chamber. Class silhouettes now vary across six jobs. Party members retain their seat colors.
Published d145e68 as gh-pages 6a8d3d8. GitHub Pages deployment 8527682697 succeeded. The entrance is active at the reported distance of six metres.

## Combat and Echo • 2026-12-14
Solo basic strikes turn toward the closest in-range foe and hit that foe only. Consecutive hits alternate hands and add eight damage on the third within a 0.93 second window between hits. Misses break the sequence. Echo retains area effects. Animated ribbons, class colors, torso motion, reactions, particles and synthesized audio replace the flat attack disk. Private party clients render actions from snapshots. No new server damage bonus. Hit resolution remains immediate, with animation follow-through.
Published e28cce0 as gh-pages dc40c9c. GitHub Pages deployment 8527745027 succeeded. The remote HTML references the staged veil-c172ef7d75d109a7.pck. The 480×240 touch run showed Echo cooling down after Colpo and Eco. Next work includes encounter variety, combat timing and mobile readability. Archive completion currently leads to free play.

## Contact timing • 2026-12-14
Solo damage, sparks, hit sound and reactions follow the attack motion. Basic attacks resolve after 130 ms. Dash can cancel the windup. Echo uses the same expanding radius for rendering and contact after 90 ms of preparation. Each cast tracks guardian identities and awards transformation charge at most once. Opening a menu pauses the wave. Defeat and realm transitions discard it. Existing quest interactions and caster benefits still resolve on input. Party damage remains server-authoritative and immediate. The prior traversal test checked victory while the final strike was still winding up. It now waits eight ticks without giving the player any further attacks.
Published 52cef77 as gh-pages d7b364b. GitHub Pages deployment 8527829674 succeeded. The remote HTML references the staged veil-b376f81407ee3364.pck. The follow-up test-only change is excluded from all build presets. Next work includes post-Archive encounters and legibility of the combat HUD on phones.

## Vesper • 2026-12-14
After either Archive ending, the solo journal can summon the winged Serafide del Vespro on the abbey approach. Saved in the existing battle dictionary at key -23, the encounter has 320 HP. The first phase alternates a cross and a hollow ring. At 160 HP the shorter cycle adds a diagonal cross and a close pulse. Defeating her adds five renown and a permanent shoulder feather with eight healing on perfect evasion. Previous Archive saves need no conversion. The encounter bar uses larger type, and the top HUD adjusts its text size to the available width.

Published 4fcfeda as gh-pages 2894002. GitHub Pages deployment 8527929188 succeeded.

## Solo mission guidance • 2026-12-14
The HUD and journal share contextual objectives, nearby actions and travel hints. Follow the gold diamond or tap Orienta when off camera. Highlighted keys use actual interaction ranges. The journal includes both brazier orders based on the saved oath and explains the Archive clues. Crossing the well no longer changes the objective unless the player opts into the timed Chorus. At six metres from the abbey after the Salt Pass, old saves show E Entra. No save schema change. Party rally guidance is separate.

Published 44948a5 as gh-pages d8ad690. GitHub Pages deployment 8528048616 succeeded and remote index.html points to the tested veil-727622973a2304ec.pck. The following test cleanup and documentation changes do not affect player builds. Next priorities include extending contextual guidance to party play, physical mobile QA and expanding the region. Production multiplayer hosting and store distribution remain outstanding.

## Party navigation • 2026-12-14
Added camera-relative offscreen chevrons in solo and party play. The group menu and HUD use a per-player objective updated from server snapshots. Crypt assignments account for occupied circles and nonconsecutive seats. The Chorus separates the caller from responders, and the ford guides light carriers to an unlit brazier. No change to network packets or saved profiles. Both local WebSocket clients passed battle, restore and sigils, including the crypt and timed events.

Published 721ae9c as gh-pages 16bccfd. Deployment 8534357772 succeeded. Remote index references the staged veil-73df8a590ed08c89.pck. The follow-up adds the guided walk regression and rejects mixed PASS and error output from Godot tests. These changes do not affect exported gameplay. Next work includes expanding regional content and progression, continued mobile QA and multiplayer load testing.

## Echo resonance • 2026-12-14
Six cached class meshes and distinct tones accompany the expanding Echo in solo and party play. Solo hybrids add a counter-rotating motif and a violet strand. Owning the bronze seal lets a third consecutive melee contact prime the next Echo for five seconds, adding 12 damage per target and a gold strand. Transient charge pauses in menus and clears on expiry, death, entering the Veil or Archive, and reload. The Pact panel displays base Echo damage and range. No save format change.

Published 89697d3 as gh-pages 69fc92e. Deployment 8537839789 succeeded and the remote game page references veil-b39a6a8314a360c1.pck. The local two-client battle, restore and sigil runs passed. Continue with new regional encounters and player progression. Shared hosting, physical mobile QA and store distribution are still pending.

## Brina • 2026-12-14
After the solo Vesper encounter, return to Mira and use Echo at three tracks. A spirit fox guides the player, then follows them outside the Veil. The permanent Dawn bond heals six on a third melee hit. Night removes 0.75 seconds of Echo cooldown instead. Either grants three renown once. The optional brina save section stores the current track and bond and is restored only after the feather. Missing data starts at Mira. The fox and track meshes are built on demand.

Published c70f8ca as gh-pages abe73df. All 25 staged checks passed. GitHub Pages deployment 8538002930 succeeded and remote index.html references veil-807afb37641732ff.pck. The next gameplay priorities are equipment synergies and more varied regional encounters. Mobile device validation, iOS compilation and public multiplayer hosting remain outstanding.

## Equipment and treasure • 2026-12-14
Solo Journal now opens a dedicated equipment panel with base stats, individual item cards and four one-touch combinations. Ash and Tide change the cloak dye and embroidery. Bronze pairs grant guard or dash reset on a finisher. Lunar pairs extend immobilization or reset Echo on a perfect dodge. Pair effects at contact are captured on launch. Track any reachable chest from its card and cancel by touching it again. The optional progress.seeking save field defaults to zero. The active story or observatory route resumes after pickup. Redesigned the three chests with curved lids and gem clasps.

Published 372ebeb as gh-pages e7aad67. All 27 staged checks passed. GitHub Pages deployment 8538214379 succeeded and remote index.html references veil-ceddf0446e2356bf.pck. The two local clients passed battle, restore and sigils. Next address close residents obscuring the camera, observed when targeting Ash from the spawn point with Mira behind the hero. Continue extending regional encounters. Mobile device validation, iOS compilation and public multiplayer hosting remain outstanding.

## Camera visibility • 2026-12-14
Mira, Ivo, Leda and the three residents of Valbruma now fade individually when they obstruct the view of the player. Dialogue and interaction eligibility are unchanged. The floating name disappears for a strongly faded resident. Tracking a visible chest raises the camera and offsets the view for the last eight metres. The stored yaw, movement direction and manual zoom are preserved. The view eases back after opening the chest or cancelling tracking.

Published fc35fc6 as gh-pages f2d8c88. All 28 staged checks passed. Deployment 8538354724 succeeded with the expected veil-8a5993f758ccb214.pck. Two local clients passed battle, restore and sigils. Next extend regional gameplay and encounter variety. Physical device validation, iOS compilation and public multiplayer hosting remain outstanding.

## The debt of Valbruma • 2026-12-14
Both well endings now unlock a Journal challenge near the school. The Collector alternates a locked fan and a broad sweep with a rotating escape sector. At half health the windup and recovery shorten. The HUD reacts to the player's actual position and available actions. Abandoning restores campaign guidance and resets boss health. Victory grants four renown and a persistent half-second dash refund once per successful Echo cast.

Native captures exposed an inherited half-turn on the warning mesh. The plane now uses world axes. The collector test exercises both endings, geometry and cues, save restoration, abandonment and the multi-target reward limit.

Published 8abc718 as gh-pages 220fb84. All 29 staged checks passed and deployment 8538576077 succeeded. The remote HTML references veil-eac07f55099ba491.pck. Two local clients passed battle, restore and sigils. Next extend position-aware combat help to the opening guardians and Serafide, including transformed states, Echo availability and overlapping attacks. Physical device validation, iOS compilation and public multiplayer hosting remain outstanding.

## Directional evasion • 2026-12-14
Added a camera-relative turquoise escape chevron to solo combat. It checks sixteen directions against active attack footprints and static movement constraints, preferring short exits and existing movement. It gives a direction, without predicting whether the player can get there in time. When the search finds no route it leaves the attack cue visible. The first guardian wave, Serafide and the Collector share the encounter bar's threat ranking. Action tips account for actual melee and Echo ranges, cooldowns, beast form and the secret life cost.

The new combat_guide test covers overlapping casts, a frozen attacker, camera rotation, a blocked exit, available buttons, safe positions and spirit mode. Native rendering inspected both Serafide patterns from dangerous and safe positions.

Published 742e8fd as gh-pages 4ca9041. All 30 staged checks and battle, restore and sigils on two local clients passed.

## Gothic dusk art direction • 2026-12-14
The user requested a darker, less cartoon-like visual direction while retaining third-person MMO play. The valley now uses slate fog, copper cloud breaks and cold directional light. Warm, distance-faded lantern lights are independent of spirit-only markers. Leaded windows, stained stone, wet road joints, autumn grasses, bare trees, weathered steel, narrower articulated limbs and torn cloth share the existing Godot Compatibility pipeline. The warrior wears a ribbed helm and a wine-red mantle. World collisions, mission markers and attack timing are unchanged.

The art test checks physical light visibility, shaders and spirit-to-valley fog restoration. Captured the same five viewpoints before and after the change. Characters and buildings remain procedural stylized meshes. Continue refining resident faces, silhouettes and animation, and profile real mobile devices.

Published ba69c57 as gh-pages f20a3d1. All 30 staged checks passed. GitHub Pages deployment 8545400844 succeeded and the remote index references veil-a0225c75f8ed5b01.pck. The two local clients passed battle, restore and sigils. Next focus on the faces, hair, cloth and gestures of the six residents and closer combat animation. Real mobile testing, iOS compilation and public multiplayer hosting remain open.

## Movement and smoother silhouettes • 2026-12-14
C toggles running and Shift temporarily runs. Space now jumps, L rolls toward the movement input or current facing. Three separate touch controls support simultaneous movement. The campaign and local party host compute the same decelerating 3.5 m roll and 0.72 s jump. The early 0.26 s dodge window is independent of the half-second roll animation. Timed jumps clear the two solo boss rings and the party crypt wave. Other attacks still need evasion. Ground coordinates remain authoritative for navigation and saves.

The articulated pose uses a moving pivot, folded legs, bent elbows and a gathered cloak, leaving the contact shadow on the ground. Smoother elliptical normals and denser profiles round armour, boots, NPC faces, stone and columns. Resident proportions and clothing are more subdued. The existing stylized meshes and buildings remain works in progress.

## Character, satchel and valley traders • 2026-12-19
Resumed from main c69bb9c. The gh-pages head 88132e3 explicitly publishes that source and Actions run 49368697206 succeeded. Running, jumping and rolling remain in the release regression gate.

The solo Diary and Pact now open a character sheet with an isolated, rotatable 3D portrait, current combat stats and equipped hand, seal, cloak and feet. The existing relic cards and pair effects are retained. The satchel stores a reusable starting blade, purchased iron blade (+4 melee), ash staff (+6 Echo), traveller boots (−0.15 s dodge cooldown) and up to nine healing tonics. Hand-held meshes follow the articulated elbow and boots have visible straps. The character portrait uses its own world, lights and materials.

Rugo and Ada have physical stalls south of Mira and before the bridge. E trades within 2.6 m. The satchel validates the merchant, distance, safe state, price, funds and stock limits before changing state. Ada buys tonics at half price. Tonics restore up to 35 health on the ground, outside the Veil and at least 12 m from enemies. A new campaign begins with 24 crowns and one tonic. Twelve persisted milestone flags award 12 crowns each, including completed old saves; replaying encounters cannot farm the same rewards. New optional save data validates ownership before restoring equipment. The authoritative party economy and network packets are unchanged.

The art follow-up narrows the shoulder pieces and helmet slits, removes armour rim emission, reduces glowing cloth, gives residents a fine cloth grain, slightly desaturates their surfaces and reduces their eye size. Geometry remains original procedural stylized art; this is a further refinement, not a finished realistic asset pass. Native character, satchel, trader and village captures inspected. Physical mobile QA and iOS compilation remain outstanding. No paid services or remote multiplayer host were used.

The release gate includes tests/satchel.gd for transactions, old saves, one-time rewards, equipment effects, healing restrictions and persistence. The two-client harness now requests a clean test-host shutdown instead of killing the Windows console launcher and uses an explicit isolated save path on Windows.

Published a2bfdd99832f431fab18e7e57e6690bbd2fd10af as gh-pages 56f923dc689a108a95d3eea3dc2dc8b21f5907e1. All 32 staged checks and the 480×240 touch browser gate passed. Two local clients passed battle, restore and sigils. GitHub Pages reported built and [deployment run 50535814256](https://github.com/servisys/Echoes-of-the-Veil/actions/runs/50535814256) succeeded. The live HTML references the expected veil-f241687a87008a99.pck at https://servisys.github.io/Echoes-of-the-Veil/. The release used installed Edge Chromium 159 after the downloaded Chromium executable could not start on this Windows host. Next work includes further character and resident art, richer equipment and encounters, and physical mobile profiling. Public multiplayer hosting and store distribution remain outstanding.

The public URL itself then passed WebGL startup, profile open/close and touch transitions between Character, Satchel and Merchants in a fresh 480×240 browser profile, with no page or console errors. The final documentation-only commit records this deployed gameplay revision and does not require a separate Web export.

## Interactive equipment and armour • 2026-12-20
Rechecked c69bb9c in an isolated worktree with Godot 4.7.2. The movement test passed and GitHub confirmed the successful 88132e3 deployment in run 49368697206. Main already included the satchel and traders from a2bfdd9.

The solo portrait now breathes and turns by horizontal drag or the two rotation buttons. Tap Hand, Seal, Shoulders or Feet to cycle owned items, including removing relics or reverting to the starting kit. Slots without alternatives lead to the relevant relic hints or trader list. The helmet has a raised brow, nasal guard and vented bevor. Blades have a tapered diamond section, the staff has a shaped shaft, and the gait adds lateral weight transfer and stronger knee flexion at speed. The art remains procedural and stylized.

Published 77dd265b4e48d611736fcf70be273e0b3174d77b as gh-pages 7bb279093dea935c3da5f2b2b9d48e70c121cd31 at https://servisys.github.io/Echoes-of-the-Veil/. All 32 staged tests passed, including slot changes and portrait isolation. Two local clients passed battle, restore and sigils. [Pages run 50617803727](https://github.com/servisys/Echoes-of-the-Veil/actions/runs/50617803727) succeeded. The public HTML and downloaded pack digest matched veil-e7b607c9727375c3.pck. The live 480×240 Edge test passed WebGL startup, profile open and close, touch portrait rotation and navigation to Satchel and Merchants. Physical mobile validation remains outstanding.

## The Descent • 2026-12-20
Solo Diary now opens two short combat arenas outside the valley. The Ossuary pairs a melee foe and a ranged caster. Its gate leads to the Throne, where the King alternates targeted blasts, rings and close strikes, accelerating below half health. First clears grant 12 and 24 crowns plus 1 and 2 renown. The second floor unlocks permanently. Saves keep the valley position and campaign enemies, not a partially completed fight. Returning restores the previous camera. A perfect roll opens a 2.5 s melee counter with +14 damage and a stagger throughout solo play.

The satchel accepts drags to four highlighted equipment slots and returns equipped items via Riponi. Tap controls remain available. The UI test exercises invalid drops, all seven optional items, restoration of base damage and layout at three sizes. The valley has a darker sky and fog. Both arenas use original procedural meshes and lighting. These are brief encounters, not full dungeon maps.

Source c70c5e208c71feaa331e32aa3b0fb8199e89e081 was published as gh-pages 10744feb0073099b0da58df7173098451916ab6e at https://servisys.github.io/Echoes-of-the-Veil/. All 34 staged tests passed. Two local clients passed battle, restore and sigils during this revision. The first browser checks exposed a missed touch target in the test and a lingering combat zoom. After both fixes the valley comparison changed by 2.4% on return. [Pages run 50620068408](https://github.com/servisys/Echoes-of-the-Veil/actions/runs/50620068408) succeeded. The public HTML and downloaded pack digest matched veil-f003d436a77d53f2.pck.

The live 480×240 Edge test passed profile, inventory tabs, a touch drag preview, Ossuary entry and return. A rapid return can leave the entry tip visible until its three-second timer expires. Physical mobile QA remains outstanding.

## Keyboard camera orbit • 2026-12-20
Hold Q to look left or E to look right at 120 degrees per second, including during camera-relative movement. Both keys together cancel rotation. Menus suspend orbit. T now interacts. Updated solo and party hints and README. The touch button and multiplayer command retain the existing internal interaction ID. The input map also binds the right stick and primary gamepad button. Physical gamepad testing is outstanding.

Published b5694a7f841feef550fee53d2d211cd3903f51e1 as gh-pages fae2faab42247b6295fdc6b1fc0a1018cc788e47 at https://servisys.github.io/Echoes-of-the-Veil/. All 35 tests including camera_keys and the staged touch browser check passed. Two local clients passed battle, restore and sigils. [Pages run 50620618349](https://github.com/servisys/Echoes-of-the-Veil/actions/runs/50620618349) succeeded. The public HTML and pack digest matched veil-e9309bb3aaf979fc.pck. On the live Web build in Edge, Q turned left, E returned the view toward the road without starting a conversation and T then spoke to Mira.

## Right mouse free look • 2026-12-20
Hold the right mouse button to look around horizontally and vertically. The pointer is captured during the drag. Release keeps the chosen angle and frees the pointer. N or Orient restores automatic framing toward the objective. Vertical travel is limited to 55 degrees up and 80 degrees down. The camera moves closer at ground level. The same controls work in the Descent. Keyboard orbit and touch gestures remain available.

Published 4726bd185d83e4aefc37d0aa5a27269cfbc0af28 as gh-pages 3e023119a28dd4bf4406a5f37ae62ba029e5867c at https://servisys.github.io/Echoes-of-the-Veil/. All 35 tests and the touch browser checks passed. The camera test covers both axes, release, menu and focus loss, reset, zoom, arena framing and matching motion at 30 and 144 updates per second. Two local clients passed battle, restore and sigils. [Pages run 50636127775](https://github.com/servisys/Echoes-of-the-Veil/actions/runs/50636127775) succeeded. The public HTML and downloaded pack digest matched veil-4064cd81797fa82c.pck. The live Edge test at 800×450 confirmed pointer lock while dragging, upward and downward views, release without drift and reset with N.

## The urn bridges and the thorn crown • 2026-12-20

The valley has low mist and moving standards. The traveller has fluted armour, cloth embroidery and revised running motion. Residents now use a five-bone rig for breathing and greetings. Their silhouettes and materials are still stylized.

The solo bag has illustrated cards and a fifth drop target, Collo. Cleared rooms grant their amulets retroactively. Dente di cenere restores 4 health on a landed combo finisher. Cuore di spine increases the perfect dodge counter bonus from 14 to 32. Equipping another charm after launching an attack does not change that attack.

After clearing the Ossuary, return to the valley and use B → Via delle urne. T takes one blessing for this attempt. Brace adds 5 melee damage and Brina adds 12 Echo damage. Cross the bridge and use T at the red gate. Direct entry to the throne is still available. F leaves the dungeon and removes the blessing. At half health the king becomes untargetable until both shadows fall. The hound now telegraphs a leap. Room kills restore 5 base health. In scripted starter runs the hero finished with 14 health without rolling and 100 with timed rolls. This comparison covers one attack and movement pattern.

Published source 860ce806e5770440b15d9cd2c8c2bb6b50e4eb42 as gh-pages 86857d3b33636277edb02b5f7169d7c7c09a2a18 at https://servisys.github.io/Echoes-of-the-Veil/. [Pages run 50643040626](https://github.com/servisys/Echoes-of-the-Veil/actions/runs/50643040626) succeeded. Live HTML referenced veil-3917e53201e56854.pck and the downloaded file matched the deployed Git blob.

All 35 release tests passed, including traversal of both bridges and both attack bonuses, gear drag targets, movement and camera controls. Two local clients passed battle, restore and sigils. Staged and live touch emulation in Edge at 480×240 passed profile, character, bag, merchants, Ossuary entry and return. The initial Web scene measured 446 draw calls and 333667 triangles. Small text and performance still need checking on physical phones.

## The Black Sundial and the sun crypt • 2026-12-20

Solo play now has three ranked Descent encounters. The optional urn path remains available after the Ossuary and does not increase the cleared-room count. The Reaper unlocks after the king. Her first cross is centered on her, the second is a diagonal cross locked to the player's position, and the ring ends in a teleport. Her attack intervals shorten below half health. The first clear grants 36 crowns, 3 renown and Sole sepolto. Echo with this legendary amulet immobilizes targets for 1.4 seconds. The two older amulets are marked rare and epic.

Use T at the extinguished urn, jump the spikes and open the chest. The private save stores descent/mastery as 0 for locked, 1 for unlocked, 2 for offense or 3 for utility. Old saves default to locked. Switch branches in P Patto when safe in the valley. The README lists both options for all six classes. The sword hand now drives both sweep directions and the third swing starts overhead.

The initial two arenas still cleared at 4.92 and 18.60 seconds cumulatively in the scripted starter run. A separate run from the Diary beat the Reaper in 14.97 seconds with four timed rolls. The same attack strategy without rolls lost. These timings describe one simulation. Native checks covered the crypt, new encounter, save reload, all twelve branch effects and amulet drag and drop. Two local clients passed battle, restore and sigils.

Published source df21b6808371ce405804264345852f66d6b13abf as gh-pages 54c87192166cb0902e78f69a264508e08e968e31 at https://servisys.github.io/Echoes-of-the-Veil/. All 35 release tests passed. [Pages run 50648585932](https://github.com/servisys/Echoes-of-the-Veil/actions/runs/50648585932) succeeded. The public HTML referenced veil-400f8cc458d917e1.pck and the downloaded file matched the deployed Git blob. Staged and live Edge touch emulation at 480×240 passed profile, character, bag, merchants, Ossuary entry and return. The initial scene still measured 446 draw calls and 333667 triangles. The Reaper fight and secret crypt were tested in native Godot. Physical phone testing is outstanding.

## Transept of Seals • 2026-12-20

After clearing the throne, T at the red gate now enters the Transept. F still exits to the valley and the unlocked Sundial remains in the Diary. The gold chapel houses the Boia votivo with an axe, round shield and committed sector swing. The blue chapel houses the Veglia di gelo with a targeted ice circle and a jumpable ring. Each kill breaks a seal. The second opens the north bridge and heals up to 25 extra health. T at the north gate starts the Reaper encounter. Both seals reset on retreat. No new save keys or ranked-room rewards are required.

The chapel warning shader and escape arrow use the same floor rectangles as movement. The traveller has visor hinges, cheek guards and a leather baldric. The shoulders now follow torso lean in running, recoil and the combo. The start scene measured 446 draw calls and 335107 triangles in Edge at 480×240.

Scripted native runs from the Diary completed the full route in both orders at 50.98 and 51.20 seconds with 12 timed dodges. The prior route returned to the valley after the throne at 18.60 seconds. These are scripted simulation times. Both local clients passed battle, restore and sigils. An isolated local Web export starting in the east chapel confirmed Echo damage, ice warning clipping at the floor edge, the escape arrow, F return and B Diary. Physical mobile QA is pending.

Published source a84c82edff5a56aebc4d307588e4034bc285dbdd as gh-pages 2402fe007940f6dda1ee08dbdf1a2bca3de9289d at https://servisys.github.io/Echoes-of-the-Veil/. All 35 release tests passed. [Pages run 50650331452](https://github.com/servisys/Echoes-of-the-Veil/actions/runs/50650331452) succeeded. The public HTML referenced veil-65793b1621ed37db.pck and the downloaded file matched the deployed Git blob. Staged and live Edge touch emulation at 480×240 passed profile, character, bag, merchants, Ossuary entry and return.

## Ossuary creatures and armour fitting • 2026-12-20

In the solo Descent the ash hound now has a quadruped rig with a folding foreleg and hind leg pair on each side, moving jaw, brush and crouch, leap and landing poses. A counter interrupts the pose as well as the attack. The blind cantor is a hovering four-winged moth. Its thorax and wing markings brighten as its rune charges. Both forms return in the king's crown phase. The valley guardians keep their human bodies. The Ossuary draws five variations of broken plinths, skulls, ribs and tangled roots. The central approach to the portcullis is clear.

The traveller has longer legs, narrower shoulders, tapered headgear and closed boot soles. The portrait uses the dressed armour bounds to keep tall headgear visible. A new layout regression checks the six classes at eight rotations each. The two scripted routes through the full dungeon still took 50.98 and 51.20 seconds with twelve timed rolls each. Native checks covered leap interruption, touchdown, telegraph placement and charge reset. Both local party clients passed battle, restore and sigils on the creature revision.

Source 8fc556f1a43d049ecd626fd8e0b1e7a5ba4bc4e5 was published as gh-pages 67fc47e0a7d459c53d31f2eb5b49462f5cd7bed9 at https://servisys.github.io/Echoes-of-the-Veil/. All 35 release tests passed. [Pages run 50651631882](https://github.com/servisys/Echoes-of-the-Veil/actions/runs/50651631882) succeeded. The public HTML and downloaded Git blob matched veil-e5a4e6365856464d.pck.

Source 9b6857760d5ee4ff896cd61ac83cf0804a8a4b52 was published as gh-pages 83de0d988828f79ee69c8c120878d954f8894369 after checking the mage and warden portrait framing. All 35 tests passed. [Pages run 50652066971](https://github.com/servisys/Echoes-of-the-Veil/actions/runs/50652066971) succeeded. The public HTML and downloaded Git blob matched veil-20bd12b5b49b58c0.pck.

On the first public build a stationary player and the hound remained overlapped after a hit. The hound now bounds away for 0.27 s when landing too close. It tries a diagonal first and stays within the arena and melee reach. Damage and dodge timing are unchanged. The updated scripted routes finished in 51.02 and 51.23 seconds with twelve rolls each. Six successive enter and retreat cycles released both creatures and returned to the same scene node count.

Published source f604cbe6548b0561b2fb9d1999d6d1b6f26acf62 as gh-pages 5ac2ff90e21c76624481fc9d0619632eb995459d at https://servisys.github.io/Echoes-of-the-Veil/. All 35 tests and two local party clients passed. [Pages run 50652554469](https://github.com/servisys/Echoes-of-the-Veil/actions/runs/50652554469) succeeded. The public HTML and downloaded Git blob matched veil-6e059cae17158ef5.pck. On the live Web build at 480×240, Edge touch emulation passed profile, character, bag, merchants, Ossuary entry and return. A stationary character took the same 16 damage and the hound was visibly clear of the player during the next rune. The scene remains stylized. Mobile hardware performance is unverified.

## 2026-12-20 — Valley houses and abbey

The four houses near Mira now have weathered plaster over masonry, timber frames, shutters and individual entrances. Eight houses beyond the bridge have closed gables, braces and warm leaded windows. The bronze bell has a hollow rim and a clapper. The rose window sits above it so that both shapes are visible from the starting road. Three shared mountain meshes use a separate random seed to leave prop placement unchanged.

Four visual iterations included matching native camera views at 960×540. The scenery test now checks the bell height and mountain meshes alongside sector eviction, camera bounds and walkable paths. All 35 release tests passed. Two local clients passed battle, restore and sigils.

Published source f4f7bb693be0eef76258e428cdd5a6c691637577 as gh-pages be11f4156777f1eae9cf717a63908f149e22ef66 at https://servisys.github.io/Echoes-of-the-Veil/. [Pages run 50654522358](https://github.com/servisys/Echoes-of-the-Veil/actions/runs/50654522358) succeeded. The public HTML referenced veil-dc482dbc1913e40f.pck and the downloaded pack matched the deployed Git blob.

Live Edge checks at 1024×600 showed Q and E turning in opposite directions and right-button dragging from sky to ground. At 480×240 with touch emulation the profile, character, bag, merchant tabs and Ossuary round trip passed. The initial touch view used 453 draw calls and 349,751 triangles. Physical phone performance remains untested.

## 2026-12-22 — Market by the bridge

The solo merchant tab shows prices and distances. Segui temporarily points the gold diamond at either trader. Opening the selected shop or cancelling restores the previous objective, including treasure and observatory tracking. The detour is session-only and yields to combat, timed events and separate realms. No save schema change. Rugo has a red awning, blades, hammer and anvil. Ada has a green awning, stoppered bottles and bowls of herbs. Both stalls have lanterns and hide when the camera line crosses them.

Published 500268d as gh-pages 7d44f48f7d0bf75c51018c2c524ab2b2389468bd. [Pages run 51126079626](https://github.com/servisys/Echoes-of-the-Veil/actions/runs/51126079626) succeeded and the public HTML referenced veil-3ef39a053abec4fb.pck. All 35 release checks passed. The satchel regression approaches the shops from spawn and across the bridge, checks the interaction and verifies restoration of earlier targets. Two local clients passed battle, restore and sigils. Native captures cover the road, each stall and the merchant tab.

The live 480×240 Edge touch run passed WebGL startup, profile, character, bag, merchant tabs and the Ossuary round trip. Physical phone performance remains untested.

## Merchant sales and action buttons

Published e06164e as gh-pages 49918b5d227652a076ac512a10f6274c1422c17d. [Pages run 51139268925](https://github.com/servisys/Echoes-of-the-Veil/actions/runs/51139268925) succeeded. The public HTML and Edge client loaded veil-4c85be79c23675d1.pck.

Action labels fit their assigned buttons, including T Commercia beside L Schiva. Both stalls accept one tonic, iron blade, ash staff or pair of boots per drop at half price. Equipped gear must be removed first. Tapping the item and then the sale button is also supported.

All 35 release checks passed, including canceled drops, sales to both merchants and save restoration. Two local clients passed battle, restore and sigils. Live Edge at 480×240 passed character, bag, merchant navigation and the Ossuary round trip. A simulated touch drag on the live site sold a tonic at Rugo, changing 24 crowns to 28 and one tonic to zero. Physical phone performance remains untested.

## Valley materials and residents

Published 8d97995 as gh-pages 00794ff24671c70cc2659f022284c65425bc43ad. [Pages run 51142066995](https://github.com/servisys/Echoes-of-the-Veil/actions/runs/51142066995) succeeded. The public HTML loads veil-64132cbe37a6f9f2.pck.

The stalls use draped canvas, directional timber grain, metal and glazed wares on one mesh surface per stall. The shader shares the valley grain texture. Resident silhouettes, facial features, beards, boots and pleats were revised. Bent grass is mixed with single-triangle blades. Native Godot captures cover both merchants and the village.

All 35 release checks and the two-client battle, restore and sigil tests passed. Live 480×240 Edge touch checks passed startup, menus and the Ossuary round trip. Startup drew 392,927 triangles per frame versus 349,751 previously with the same 452–453 draw calls. Physical phone performance remains untested.

## Valley sightlines and grass detail

Published cd1bbc7 as gh-pages 017673d984904875f9d3e23a2a742c0b2c10952b. [Pages run 51195651342](https://github.com/servisys/Echoes-of-the-Veil/actions/runs/51195651342) succeeded. The public HTML loads veil-be2ce1e8661d4e09.pck.

Automatic valley framing now raises the camera around obstructing guardians. Manual pitch and the Ossuary retain their own framing. Needles thin between the camera and hero, while distant grass strips use a lighter mesh with separate entry and exit thresholds. Solid tree trunks and very close enemies can still obscure the player.

All 35 checks passed, including automatic lift and recovery, manual pitch and near/far grass transitions. Both party clients passed battle, restore and sigils. The public 480x240 Edge touch run passed startup, menus and the Ossuary round trip. Startup drew 371,199 triangles per frame compared with 392,927 previously (5.5% fewer), with 453 draw calls. This does not measure phone frame rates.

## Merchant commissions, guardian variations and the crossing

Published db4c478 as gh-pages 505e50a498047ad9f709e28d5f96ef7ee63e7869. [Pages run 51197384898](https://github.com/servisys/Echoes-of-the-Veil/actions/runs/51197384898) succeeded. The public HTML loads veil-f7af122d1f4e7401.pck.

Two optional solo jobs use the opening battle record to recognize trophies in old and new saves. Rugo takes the cracked horn and Ada takes rune dust. Each pays 16 crowns and 1 renown once. The Pine Guard uses a frontal sweep and the Rune Weaver a hollow ring on every third cast in the valley. The bridge water uses moving grain and approximate highlights from the four fixed lanterns.

All 35 checks passed, including attack geometry and reset, old-save hand-ins, reload and duplicate prevention. Both local party clients passed battle, restore and sigils. The public 480x240 Edge touch run passed startup, character, bag, merchant navigation and the Ossuary round trip. Native captures cover both commissions, a full backpack at the counter and the bridge. Physical phone performance remains untested.

## Articulated strides and resident gestures

Published 8a2421b as gh-pages baa18f94d545bc57e5f7ec0f68f27387187e131b. [Pages run 51295523159](https://github.com/servisys/Echoes-of-the-Veil/actions/runs/51295523159) succeeded. The public HTML loads veil-4d6b167064a43736.pck.

The shared armoured rig now solves stance and swing with an articulated boot, uniform joint scale, torso banking and staggered arm motion. Residents use ten bones with eye blinks, elbow and wrist articulation, gaze and proximity-triggered greetings. Native comparison clips were captured at 24 pose samples per second using tests/capture_motion.gd.

All 35 checks passed, including planted boot displacement and level, turn recovery, resident rig and greetings. Two local clients passed battle, restore and sigils. Public Edge touch checks at 480x240 passed startup, menus and the Ossuary round trip. Startup drew 371,487 triangles with 458–459 calls. Physical phone performance remains untested.

## Right mouse orbit and Up recentering

Published dfee083 as gh-pages 01843601279d1e901cb54252dabbfb4c7572266b. [Pages run 51421921102](https://github.com/servisys/Echoes-of-the-Veil/actions/runs/51421921102) succeeded. Public Edge loaded veil-c8e913432953e582.pck. With W held continuously, the right mouse drag showed the hero in profile and Up restored the rear view while the hero continued toward the abbey. Up alone keeps the hero stationary and preserves zoom.

All 35 release checks passed including movement at 30 and 120 Hz, diagonal travel, held right button, release and directional dodge. Both local party clients passed battle, restore and sigils. The live 480x240 touch run passed startup, menus and the Ossuary round trip.

## Solo combat and parries

Published f4dda9a as gh-pages c4f684162a3e0b6f21cd60206d8ebaf72ada4778. [Pages run 51424426749](https://github.com/servisys/Echoes-of-the-Veil/actions/runs/51424426749) succeeded. The public HTML loads veil-02d33a950688cef2.pck.

Hold J, the left mouse button in the scene or the touch attack button to chain strikes. One follow-up can be queued in the final 160 ms of recovery. V can parry a non-ring hit from melee range in the last 240 ms while grounded, granting a 1.8 s counter window. A miss costs 1.4 s of parry recovery. Valley finishers can interrupt non-ring windups once per target every 4 s. The enemy panel shows timing, delayed damage and chain progress. Co-op rules are unchanged.

All 35 release checks passed including parries, missed timing, ring exclusion, held inputs and menu cancellation. Two local clients passed battle, restore and sigils. On live Edge the held mouse attack defeated the Pine Guard and awarded the cracked horn. This run also exposed overlap during the approach.

## Valley melee spacing

Published 3f178c3 (gameplay babd0ff) as gh-pages 2d3aea9098a0bad49cca17b1040ed62d3fb43129. [Pages run 51426233216](https://github.com/servisys/Echoes-of-the-Veil/actions/runs/51426233216) succeeded. The public HTML loads veil-fe7851ea810a7ca6.pck.

Grounded valley movement now stops against approaching guardians while allowing lateral movement, retreat and rolls. The automatic camera pitches higher at close range. The traversal check now waits for arrival within 0.3 m of the abbey with a 900-tick limit so the hero can finish the fights along the way. All 35 release checks and both local clients passed. Live Edge at 640x360 approached the Pine Guard, parried with V and held left mouse for 42 and 28 damage, earning the cracked horn at 100 HP. The 480x240 touch run passed startup, menus and the Ossuary round trip.

## Solo targets, action bar and quest signs

Published 9de3405 as gh-pages 499db4644b254795397ff37408960bff930d55cf. [Pages run 51431600576](https://github.com/servisys/Echoes-of-the-Veil/actions/runs/51431600576) succeeded. The public HTML loads veil-321329d68ad665d9.pck.

Tab cycles targets within 28 m. Shift+Tab reverses and Escape clears selection. Clicking a foe selects it. The solo action bar supports an auto-attack toggle, Echo, parry, dodge and six class-specific techniques on a shared 12 s cooldown. Incoming attack hints remain independent from selection. Mira, Ivo and merchants show state-dependent quest signs. Co-op rules are unchanged.

All 35 release checks passed including target switching, skill effects, range loss, simultaneous threats and touch. Two local clients passed battle, restore and sigils. Public Edge at 720x405 selected the guard at 15 m, enabled auto with 1 and used Fermezza with 5. Two automatic 28 damage hits defeated the guard and cleared the target. Live 480x240 touch checks passed startup, menus and the Ossuary round trip. Startup drew 372,316 triangles and 517 calls, up from about 459 calls. Physical phone performance remains untested.

## Solo experience, talents and item quality

Published 57602c1 as gh-pages 484d2b26fbbb09703dd5caabfedbf20b60428a16. [Pages run 51433683881](https://github.com/servisys/Echoes-of-the-Veil/actions/runs/51433683881) succeeded. Public HTML and Edge loaded veil-680b67b3268b7bff.pck.

Existing fame yields 50 XP each up to level 7. Click the XP strip or use Personaggio → Talenti for nine passive nodes across Lama, Velo and Guardia. Six points are available at cap and can be refunded free in the valley outside combat. Diary training is separate. Equipment cards now identify quality with text and border color. Party rules are unchanged.

All 35 release checks passed including migration, branch limits, refunds, technique cooldown and 180 character combinations. Both local clients passed battle, restore and sigils. Live Edge at 720x405 defeated the first guard and displayed +50 PE. Clicking the strip opened the tree with 50/100 PE and zero points. Live 480x240 touch checks passed startup, tabs and the Ossuary round trip. Startup drew 372,346 triangles and 519 calls. Physical phone performance and long-term build balance remain untested.

## Guardian loot, crafting and combat stance

Published 8996411 as gh-pages d8c589241b61952c47fa6e6f0f2fcd992c4aa535. [Pages run 51435846389](https://github.com/servisys/Echoes-of-the-Veil/actions/runs/51435846389) succeeded. Public HTML and Edge loaded veil-2093ba8800cc3ed9.pck.

In solo play, press O or tap a drop notice to choose a bound ring. The five valley enemies grant rings and silver, including retroactive rewards for older saves. Complete both merchant jobs and spend three silver at either stall for the sixth ring. Silver also sells by drag or tap. The hero and humanoid opponents blend into a planted guard stance. Hit positions and party rewards are unchanged.

All 35 release checks passed including attack foot placement, saved equipment, crafting, migration and silver drag sales. Two local clients passed battle, restore and sigils. Live Edge at 720x405 collected Pino d’ambra and one silver from the Pine Guard, opened the notice and equipped the ring. The sheet showed Colpo 30 and Eco 42. The 480x240 touch simulation passed startup, tabs and the Ossuary round trip. Physical phones and long-term economy balance remain untested.

## Sample stretch art, interface, sounds and classic controls

Published e690305 as gh-pages e66313f. Pages run 51627247473 succeeded. The public HTML loads veil-2a94c6e45591e3be.pck.

The hero, Mira and the Pine Guard are skinned characters with authored clips. The village uses layered baked materials. Life and Echo globes, a target frame and a quest tracker replace the desktop button cluster. Combat and footsteps use recorded sounds. The right mouse button steers, the left one looks around, A and D turn, Q and E sidestep. Asset sources and licences are in assets/ASSETS.md. The other guardians, merchants and trees are still procedural.

All 35 release checks and both local clients passed. Startup drew 493,262 triangles and 534 calls. Physical phones and a hardware GPU remain untested.

## Visible equipment

Published 3105411 as gh-pages 82c2df6. Pages run 51628213408 succeeded. The public HTML loads veil-f4ac6cf50691acb7.pck.

The solo hero shows every worn item: weapon model, boots, gauntlets with the ring stone, pauldrons for seals, collar and cape for mantles, amulet for charms. The portrait uses the same rules. Co-op players keep the full armour.

All 36 release checks, including the new outfit test, and both local clients passed. Physical phones remain untested.

## Weighty hits and field loot • 2026-12-24
Published 1a2af7a as gh-pages 7cff6a1. Pages run 51631923714 succeeded.

Hits kick the camera, pause both fighters briefly, push and flash the target and throw directed sparks. `heft.gd` changes no timer, reach or damage. Solo enemies leave coins and items on the ground with a light of their quality. `loot.gd` holds fifteen items (six weapons, four helms, five armours) with critical, defence and life bonuses, and saves them in the `loot` section. Old saves start with none. Co-op is unchanged.

All 37 release checks, both local clients and a Chromium play-through to the first drop passed. Drop odds and bonuses have not been balanced by a player. Physical phones and sound by ear remain untested.

## Guardians, residents and pines • 2026-12-24
Published 5cfbb37 as gh-pages 45f7819, Pages run 51638262787.

The Rune Weaver, Bell Ringer, Collector and Serafide, and the main foes of the halls, are skinned characters with their own weapons. All residents and merchants have bodies, dyed coats and conversation clips from three shared models (`mira`, `smith`, `ferry`). Pines are built from textured boughs. Chest bands and lids now sit correctly. Rules, saves and co-op are unchanged.

All 37 release checks, both local clients and the Chromium start passed. Startup draws 663,980 triangles, up from 493,262, with 552 calls. Physical phones and a hardware GPU remain untested.

## The road of gravestones • 2026-12-24
Published 1b638da as gh-pages 311a949, Pages run 51645597913 succeeded. The public HTML loads veil-fab47ab7491df70f.pck.

After the Archive choice, the gate behind the abbey bell opens on a new solo zone: common enemies that return after a rest, nine names to free, the Gravedigger, ground loot and a locked village gate. `lapidi.gd` holds the zone and saves in the `road` section, `husk.gd` the enemies. The crypt, archive and cloister rooms moved farther north to make space. Co-op is unchanged.

`?prova=strada` on the public address starts at that gate with a level 5 hero and its own save.

All 38 release checks, both local clients, a Chromium fight on the road and the trial address on the published files passed. Startup draws 694,306 triangles and 591 calls. A scripted player who never dodges loses 92 life over nine names; a person has not judged the difficulty. Physical phones, a hardware GPU and sound by ear remain untested.

## Senzavolto • 2026-12-24
Published ecba876 as gh-pages 82579c2, Pages run 51650275875 succeeded. The public HTML loads veil-d555f7d99d24ddfd.pck.

The gate at the end of the grave road opens on a hamlet. Three errands return names (echo under the bell tree, a riddle on three graves, a duel with the face thief), a ragman sells found items and tonics, and four stones allow fast travel. The faces of the residents are covered by wax masks until their name is back. After the third name Oda tells who she was. The court door stays shut. `senzavolto.gd` holds the hamlet and saves in the `senzavolto` section. The Gravedigger now returns after 15 minutes instead of about 5.

`?prova=villaggio` starts at the gate with its own save.

All 39 release checks, both local clients and a Chromium walk through the gate passed. Startup draws 698,308 triangles and 623 calls. Prices, the thief's difficulty and the riddle have not been judged by a person. Physical phones and a hardware GPU remain untested.

## The court and the Herald • 2026-12-24
Published 30226ce as gh-pages 4c625a8, Pages run 51654492445 succeeded. The public HTML loads veil-a9ac32a6c0eb19b2.pck.

After Oda's third name the door above the square opens on a raised court. The Herald alternates a fan, a circle, a ring and a roll call. Striking or using Echo during the call wounds the player and heals him; silence leaves him open for 2.2 seconds. He summons two more at two thirds and one third of his life. `corte.gd` holds the court and saves in the `corte` section. The Herald's life, damage and call are constants at the top of `husk.gd`. The tower door stays shut until the last chapter.

Fixed: a save made in the northern half of Senzavolto reloaded at the abbey.

`?prova=corte` starts at the stair with its own save.

All 40 release checks, both local clients and a Chromium fight passed. In simulation the fight lasts 53 to 71 seconds for a careful player and costs 0 to 36 life. One who never dodges loses about 260 life, so is defeated. No person has judged it. Physical phones and a hardware GPU remain untested.

## The tower, the Nameless King and three endings • 2026-12-24
Published 6ef8ab5 as gh-pages 78be822, Pages run 51660448303. The public HTML loads veil-08819fa7bc309096.pck.

`torre.gd` holds the terrace at z -500, the three phases, the endings and what they change in the valley. It saves in the `torre` section. The king kneels with a quarter of his life left, three shades of the guardians rise, then the bell itself is the target. Defeat returns to the court door and keeps the phase reached. A save made on the terrace reopens at that door. Freed souls heal at each phase, a bound Veil takes a quarter of the king's life, Ivo at home heals once and the ford lights slow the bell. The third ending needs the three testimonies of Valbruma. Each ending sets sky, mist, light, dialogue and one permanent bonus.

`?prova=finale` starts at the tower with its own save.

All 41 release checks, both local clients and a Chromium fight passed. In simulation a player who dodges needs about 73 seconds and loses no life, one who only walks away late loses about 270. Physical phones were first tried by the owner on this date: the touch interface is uncomfortable.

## Touch controls, equipment page and lighter phone build • 2026-12-24
Published 31d76d3 as gh-pages 1b89ea3 (Pages run 51664707878): round touch controls in `touch_deck.gd`, visual equipment and bag in `wardrobe.gd`, a new fox and wolf in `beasts.gd`. Published 1d51cf7 as gh-pages c53e66b (run 51667550029): a phone pack with compressed pictures, picture quality that adapts (`quality.gd`), effects prepared behind a curtain (`overture.gd`). The owner still saw stutters on an iPhone 16 Pro Max.

## Interface painted once, readout, breakable things • 2026-12-24
Published 2fc9eb8 as gh-pages 076b8f3, Pages run 51673407145.

The interface was drawn again every frame with hundreds of small strokes, each with buffers of its own. `plate.gd` and `ornaments.gd` now paint them once into a picture. With the phone pack in Chromium, graphics calls per frame fall from about 23,000 to 7,000, interface draws from 326 to 40, new buffers from about 195 to under 20. The depth prepass is off on phones. Shadows stay on when quality adapts, because switching them off made the browser prepare new effects during play.

A phone in low power mode shows 30 frames whatever is drawn. `quality.gd` now recognises that and restores the better picture. Diario → Diagnosi, or `?diagnosi` in the address, shows a readout (`gauge.gd`) with frame rate, long pauses and the time the game itself worked.

`breakage.gd` adds crates, barrels, jars and fences that break under blows, Echo and rolls, with coins or a drop of life, and return after four minutes.

All 43 release checks and both local clients passed. One earlier release attempt stopped on a browser message about a malformed text character; it has not come back and its cause is unknown. Fluency on a real phone after this change is not yet measured.

## New wings • 2026-12-24
Published 9ae7cec as gh-pages 97af087, Pages run 51674760735. `pinions.gd` builds the vampire's wings as one mesh on the spine: arm, claw, four bent fingers and veined skin that beats and folds. The velvet collar and fur ruff were back to front and are now turned the right way. All 43 release checks passed and the published files start in Chromium with the phone pack without errors.

## Broken ground under enemy blows, smoother edges • 2026-12-24
Published 020e1fe as gh-pages fd6772a, Pages run 51677482967. The owner reports that 2fc9eb8 runs much better on the iPhone 16 Pro Max.

The geometric signs under enemy attacks are gone. `omen.gdshader` breaks the ground inside the struck area: cracks run outward and glow, embers rise, the mark cools after the blow. `champion.gd` heats the weapon with the wind-up. Bounds and timing of the blows are unchanged. The Valbruma wave and the co-op sentinel use the same ground.

Phones now smooth edges (4x on the three better steps). `quality.gd` judges the usual frame instead of the average, needs two slow readings before lowering the picture, and climbs back after a smooth spell. All 43 release checks and both local clients passed.

## Menus made of symbols • 2026-12-24
Published 47c7712 as gh-pages 919940d, Pages run 51681424661. Bag, talents, pact, journal, merchants, bonds, options, waystone and the ragman share one frame (`folio.gd`): medallions with a symbol (`emblem.gd`), and one card that explains the medallion just touched. `pages.gd` holds the entries as data. Story answers carry a symbol. The bag notice no longer names a keyboard key on phones. Symbols come from Material Design Icons under Apache 2.0, see `assets/ASSETS.md`. `tests/menus.gd` opens every page early and late in the story. All 44 release checks and both local clients passed.

## The Echo wakes the ground • 2026-12-24
Published 27bfb3c as gh-pages 78a7b99, Pages run 51683061768. The Echo is now a curtain of light (`resonance.gdshader`), a front that runs over the ground and leaves glowing veins (`echo_field.gdshader`), pieces that break out of the earth in a shape of their own for each class, and a cluster that bursts under every enemy hit. `echo_light.gdshaderinc` lends the colour of the front to paving, gravestones and trunks without adding lamps. Timing, reach and damage are unchanged. In Chromium with the phone pack an Echo links no new shaders. All 44 release checks and both local clients passed. Fluency on a real phone is not yet measured.

## Origins with a face • 2026-12-25
Published 290c82c as gh-pages 3a99cf6, Pages run 51690391129. `kin.gd` gives each origin a build, a head and a trait that survives a helm; `art/kin.py` reshapes the heads. Without a found helm the hero's face is visible. `?prova=origini` opens a fresh start with its own save. Co-op figures keep the closed helm. All 44 release checks and both local clients passed.

## Steel in flesh, adults only • 2026-12-25
Published 900b1a3 as gh-pages 714d98c, Pages run 51696776980. `gore.gd` shows melee contact, wounds, blood and severed parts; `sightline.gd` lowers the camera to the flank at sword distance and adds one lamp without shadows; `scripts/public_web.py` asks for 18 years once per browser, and leaving stops the page before the game starts. `overture.gd` keeps the short-lived shaders alive. All 45 release checks and both local clients passed. Checked in Chromium with the phone pack; fluency on a real phone is not yet measured.

## Cut deeper, two rites, the walk back to the body • 2026-12-25
Published 46afc65 as gh-pages 9fccedc, Pages run 51701369967. Bodies can be torn at the waist or by the Echo, blood reaches the screen, the hero's clothes and the soles, and a deciding blow slows time. Vampirism and lycanthropy are earned with two rites (`bane.gd`). Defeat outside descents and the king's hall lets the spirit walk back to its body (`passage.gd`). The release script now imports before exporting, because the engine's parallel import crashed once on a fresh copy. All 47 release checks passed. In Chromium with the phone pack a fight links seven new shaders; fluency on a real phone is not yet measured.

## The island of the Six and the music • 2026-12-25
Published e2c37c7 as gh-pages f849666, Pages run 51704773847. The black boat opens the chapter of the six masters (`isola.gd`), which now teaches the hybrid paths. Six original pieces (`art/score.py`) follow places and fights (`score.gd`); the page streams them from `music/`, outside the packs. All 50 release checks passed; both local clients passed before the release. In Chromium with the phone pack the first arrival on the island links 38 shaders, hidden behind a dark crossing since the next release. The music was checked by measurement, not by ear.

## Three sides and an oath • 2026-12-25
Published b3e14c9 as gh-pages 8831568, Pages run 51707534728. `fazioni.gd` adds the Keepers of the Bell, the people of wax and the Black Shore: esteem fed by earlier choices, nine errands, one oath with its power, hunters on the road and the night of the three banners. All 51 release checks and both local clients passed. In Chromium with the phone pack the battle links eight shaders at its start and none afterwards. Fluency on a real phone is not yet measured. `tests/senzavolto.gd` failed once in eleven runs, because its automatic player depends on chance.

## Real fires • 2026-12-25
Published 830b9c7 as gh-pages e4a8b4b, Pages run 51761919966. `hearth.gd` replaces every flame made of cones with one shader card (`flame.gdshader`), a bed of coals and burning wood; drifting cinders are round. The objective on phones starts clear of the life globe. All 51 release checks and both local clients passed. In Chromium with the phone pack the court links no new shader once loaded.

## Merchants readable on the phone (25 December)
The Mercanti page shows the goods of Rugo, Ada and (once met) the ragman from anywhere, with names and prices; "Mostra la via" points to the counter. At a counter two titled rows separate what is sold from what the hero can sell, and the first affordable good is selected. Tested by touch in the phone package: page, walk, "Commercia", purchase. 51 release checks PASS. Source 76f7f1f, site 587f67c.

## Several characters on one device • 2026-12-25
Published c1539c9 as gh-pages 957dd78. `heroes.gd` keeps up to six characters as plain JSON, `roster.gd` chooses, creates, renames, deletes, exports and imports them; see ARCHITECTURE. The earlier single save becomes the first character, called Viandante, and its file is left untouched. All 52 release checks and both local clients passed. In Chromium with the phone pack: an old save adopted, renamed, exported, imported, a new character created and one deleted, all still right after reloading. Sharing the file and the keyboard on a real iPhone are not yet tried.

## A button for the door of Senzavolto • 2026-12-25
Published 7bbe6d9 as gh-pages e2a6b05, together with f2cebd3 (wider view while travelling). The thumb controls hide an action key still called "Agisci", and the door of Senzavolto never gave it a name, so on phones nobody could knock. `senzavolto.gd` names it, and `speaker.gd` now takes the word from the quest whenever a quest asks for a key that no place names. Saves made at the door need no change. `tests/road.gd` reloads such a save and knocks with a finger. All 52 release checks passed.


## Wider view and the last plain zones • 2026-12-25
f2cebd3 moves the travelling camera to 7.4 m with a 52° field; close fights ease back to 6 m. fae9187 rebuilds the archive (`archive.gd`, `art/rug.py`, try it with `?prova=archivio`), the halls below the abbey, the salt pass and its storm, the crystals (`crystal.gdshader`) and the well. `scenery.settle()` gives any plain room the stone, wood and slate of the valley in few batches, cut in quarters because phones light each batch with four lamps. Both are live since gh-pages 025ba5c (source fed9b19), Pages run 51780765621. The archive was checked in Chromium with the phone pack; frame rate on a real phone is not measured.

## Tonics in the field, more places for equipment • 2026-12-25
Published 5082e73 as gh-pages 3028d8d, together with fae9187. A button (key H) drinks a tonic without opening the bag, also in a fight: one every 20 seconds while enemies are near. New places for gloves, trousers, two earrings and a second ring, with thirteen new finds left by enemies; Rugo and Ada always sell five of them. `art/wear.py` makes the models, which show on the hero. Saves from before load unchanged and travel through export and import. The ragman's stock check no longer assumes fifteen finds. All 53 release checks and the co-op battle passed. The strength added by the new places is not yet judged in play.

## Classes and origins told apart, and their arts • 2026-12-25
Published fed9b19 as gh-pages 025ba5c, Pages run 51780765621. `calling.gd` and `art/calling.py` give each class gear, cloak and weapon seen from behind, `kin.gd` stronger builds per origin, `arts.gd` two arts per class and one per origin (keys 5, 6, 7). All 53 release checks and both local clients passed. In Chromium with the phone pack: a character created, its art of the origin used, no console errors. Balance and fluency on a real phone are not yet measured.

## The sea without water • 2026-12-25
Published fd25ca8 as gh-pages dcfe93d. The salt arch opens it once the tower has its ending and the Salt Pass is complete. Shore (`mare.gd`), town of Secca (`secca.gd`), hold, Helmswoman and three ends (`stiva.gd`). Six enemies: statue of salt, harpooner, boatswain, reflection, the hero's own reflection, Saverna. All 56 release checks and both local clients passed. In Chromium with the phone pack the shore starts at about 170 draw calls and 254,000 triangles, Secca at 135 and 221,000, the hold at 135 and 274,000, against 465 and 556,000 in the valley. The arts of all classes and origins were tried against Saverna. An automatic player that dodges two marked blows in three loses 44 to 75 life to the boatswain and 39 to 45 to Saverna (measured with 2300 life, now 2500); one that never dodges falls to both. Level cap and loot tables are unchanged. No person has judged the difficulty, and fluency on a real phone is not yet measured.

## Five qualities and the loot of enemies and bosses • 2026-12-25
Published cc06676 as gh-pages 285efd7, Pages run 51789319365: grey, green, blue, purple and orange, the name of the quality on the ground, one to five stones on every icon, separate odds for common enemies, chosen ones and bosses. The owner then asked for no guaranteed thing: d85b860 gives each boss a pool of four rare ones and keeps epic and legendary finds for the raids to come. Things already owned stay. The life given back by equipment now comes on the third blow only and armour stops at most 60% of a blow; bosses keep their life. Balance is calculated, not judged in play. In 37 runs `tests/senzavolto.gd` failed once because its automatic walker stopped beside the tree of bells; the version before showed no failure in 12. Published a7561a8 as gh-pages 669a3e5, Pages run 51790795147; all 56 release checks passed.

## A map of the world and of the regions • 2026-12-25
Published a3a4bd9 as gh-pages f9f44a8, Pages run 51795733141. The button under the compass, key M or the menu opens it: the world and each region, painted from aerial pictures of the game, with mist over ground never walked, the goal, the hero and a sign of one's own that the compass shows in turquoise. The map never moves anybody. Names of places appear on entering. Saves from before get their seen ground from the progress of the story. All 57 release checks and the co-op check passed. In Chromium with the phone pack: the button opens it, a finger moves it, no console errors. Pinching is covered by a test only; fluency on a real phone is not measured. The regions of the sea and the island are painted but were not each looked at in the browser.

## Horse, cart and boat • 2026-12-25
Published 0b94955 as gh-pages 2e61ddc, Pages run 51797081993. Nobody is moved in an instant any more on the open roads: a horse answers key X or its button (`ride.gd`, `steed.gd`, `art/horse.py`), Ivo's cart (`cart.gd`) replaces the step stones and the shortcut of the salt arch, the black boat crosses river and lake. The hull of every boat had never been drawn, because `append_from` dropped the planks without an index; now it is. The map shows the stops in service. Old saves load unchanged. All 58 release checks and both local clients passed. In Chromium with the phone pack the horse was called by touch without console errors; the waiting cart adds about 24 draw calls. Fluency on a real phone is not measured. `tests/senzavolto.gd` failed once in about fifty runs: its automatic walker got stuck near the tree of bells and the cause was not found.

## Fewer things from common and chosen enemies • 2026-12-25
Published 412e0dc as gh-pages 2d0aa2b, Pages run 51800701265. Common enemies leave a thing 7 times in a hundred instead of 20, chosen ones 35 instead of always; the pools of the bosses are unchanged. Reference, measured by players: a Defias Pillager of World of Warcraft leaves wearable things about 4 times in a hundred (2,188 kills), the elites Scholomance Handler and Dark Iron Dwarf about 19 (377 and 321 kills). All 58 release checks passed. Not yet judged in play.

## Open lands beside the road • 2026-12-25
Published 6a0a1dc as gh-pages 43a9a7b, Pages run 51806366793. Valle di Mira and Valbruma grow from 26 to about 332 walkable metres in width, thirteen times the ground; see "The open lands" in ARCHITECTURE. Crossing them sideways takes about 61 seconds walking, 40 running and 23 at a gallop, against 5 before; the length is unchanged. Eleven camps of wolves, toll men, Drowned and Prefiche, four errands, four signal towers, eight chests. No place of the story moved: saves from before load where they were, also through export and import. The map widens with them. All 59 release checks and the co-op check passed. In Chromium with the phone pack `?prova=lande` was ridden by touch without console errors, with frame work equal to the old road under software drawing. The start in the village draws 818,000 triangles in 522 calls, before 556,000 in 465. Fluency on a real phone and balance in play are not measured. The owner accepted the next goal: every region two or three minutes across on foot, with something to find every 20 or 30 seconds.

## The far lands • 2026-12-25
Published 887a9d5 as gh-pages 8b2866c, Pages run 51810291665. Valle di Mira and Valbruma reach 652 walkable metres in width: measured along the guided way, from one end to the other they take 656 and 713 metres, 121 and 132 seconds on foot. New: Selva Alta, Piana dei Mietitori, Delta, Colli dei Cipressi, eleven camps, four errands with rules of their own (a trail, stray sheep, lanterns against time, four stones in order), four towers, eight chests of which two hold a thing to wear. The map keeps 68 columns and converts older saves. Straw and cloth got a pale material. The finer grass is no longer drawn from the middle of the road. All 59 release checks and the co-op check passed; in Chromium the phone pack started and opened the map by touch. The start in the village stays at 818,000 triangles in 511 calls. Fluency on a real phone is not measured: hear from the owner before repeating the technique beside the Strada delle lapidi.

## Monte Corvo • 2026-12-25
Published 4b598d4 as gh-pages 2ea2669, Pages run 51819426883. The owner asked for mountain scenes where one really climbs. West of Selva Alta and the Delta a mountain rises to 92 m: a spiral path of 745 m, about 138 seconds on foot at an even pace, and a shorter pilgrims' way from the delta. Refuge, waterfall, mine, shrine, viewpoint, frozen camp, wolf den and a signal tower on the top; four camps, two errands (Agnese, Martino), three chests, rocks that roll down the path twice. Sheer rock cannot be climbed and nobody can fall. The horse leans and slows uphill. From the edges the camera rises and shows the lands and the citadel. `?prova=monte` starts at its foot. The map has a page of its own for it; older saves are converted. All 59 release checks and the co-op check passed. In Chromium with the phone pack the trial was ridden by touch without console errors. The start in the village is unchanged at 818,000 triangles in 511 calls; views on the mountain draw 90,000 to 300,000. Fluency on a real phone and balance in play are not measured.

## The ash lands • 2026-12-25
Published 3a5e581 as gh-pages 35de613. The Strada delle lapidi is now 652 m wide between z -147 and -54: Dune di Cenere to the west, Terre Spaccate to the east. Twelve places, twelve camps, four errands (Ersilia, Rocco, Zaira, Ubaldo), four towers, eight chests. New enemies: the Ardenti burst a moment after they fall and hurt whoever stays near, friend or foe, without killing; their chief is the Fonditore. The only way in is the road, once the gate of the abbey is open. `?prova=cenere` starts among the dunes. Repaired on the way: `corte.gd` removed the enemies of the ash lands at every physics step and they were made again, 50 ms each time. All 60 release checks and the co-op check passed; in Chromium the phone pack was ridden by touch without console errors.
After playing Monte Corvo on an iPhone 16 Pro Max the owner wrote: "scatta un po ma niente di terribile". Where was not said.

## Larger dialogue on phones • 2026-12-25
Published fff7d50 as gh-pages a688f9f, Pages run 51827267139. Story pages live in `tale.gd`: on a touch screen the words go from 20 to 31 units and the answers from 19 to 27, the page takes the height of the glass, long words scroll under the finger and an arrow says that there is more. Three or more answers stand in two columns. Short sentences grow from 24 (often shrunk to 15) to 27–32 units on up to two lines, and stay up to about six seconds when long; the name of a place moves down to leave them room. All 61 release checks passed. In Chromium with an iPhone-sized touch screen a long page was scrolled by touch and answered. The quest text at the top left and the cards of the menus are unchanged. Not yet judged on the owner's phone.

## The salt lands and fewer stops • 2026-12-25
Published d2b2c25 as gh-pages 86ba390, Pages run 51829531444. The Passo del Sale is now 652 m wide between z 129 and 187: Saline di Ponente to the west, Calanchi to the east, behind four breaches of the cliffs that open when Nera and Elio are home and the wind drops. Fourteen places, eleven camps, four errands (Gaspare, Mirta, Ulisse, Donata), four towers, seven chests. New enemies: statues of salt that move only when nobody looks and whose crust breaks with Echo or the third blow; their chief is the Voltata. A wind comes back every 36 seconds, announced, and pushes whoever has no shelter. `?prova=sale` starts at the first breach. With this all the regions along the road are wide.
Stutter: a camp coming into sight stopped the game for 100 to 280 ms on a desktop processor, because every enemy was modelled anew and its textures were read at that moment. Now 4 ms. It costs a little more loading at the start. Not measured on a real phone.
All 62 release checks and the co-op check passed; in Chromium the phone pack was ridden by touch without console errors.

## The slow fight, on trial • 2026-12-25
Published 7413c6e as gh-pages ef7fb2d, Pages run 51831588929. The owner finds the fights too hack and slash and would like the pace of World of Warcraft. `?prova=scontro` opens four packs on the grave road with other rules: the weapon strikes by itself, energy pays for every decision, cracks, chants to interrupt, ground to leave. See "The slow fight" in ARCHITECTURE. The public fight is unchanged until the owner has tried it. A scripted player takes 13 to 18 seconds for the first enemy, 20 to 32 for the pair, about 30 for the Becchino and 61 to 87 for the boss; one who ignores the warnings falls. Fluency and touch on a real iPhone are not measured yet.

## Fight sounds from recordings • 2026-12-25
Published 2aacb35 as gh-pages f776a42, Pages run 51838662145. The owner found the fight sounds false and unrelated to what happens. The tone generated by code under every blow is gone, and with it the synthetic flesh, severing, howl and heart. `art/strikes.py` layers CC0 recordings: air, blade, bone, mace, parry, armour, falls, the Echo. Enemies cry when they gather a blow, are wounded and die, by kind of throat; their blows sound when they arrive. A sound classifier (YAMNet) called the old parry a telephone and calls the new one a clang (0.80 to 0.89). All release checks and the co-op check passed. Nobody has judged it by ear yet, nor on a real phone. The release checks now stop a hung test after 150 s instead of 40: `cloister` takes 47 s on a slow machine, with or without this change.

## The slow fight, roles and abilities • 2026-12-25
Published a1304ec as gh-pages fe534a0, Pages run 51840433267. The owner liked the first trial but pressed the abilities at random. In `?prova=scontro` each class now has a role (tank, melee, ranged, two casters, healer with a squire) and two main blows of its own; the screen says which ability to use and why; abilities are presented two at a time before each fight; the report at the end counts the good choices. A scripted player who follows the advice beats the boss in 48 to 73 seconds depending on the class, one who presses at random in 85 to 139. The public fight is unchanged. All 63 release checks passed. Not measured on a real iPhone.

Published 9873ca7 as gh-pages 6d70d3c, Pages run 51846664941. The owner approved the classes and asked for a melee blow with a weapon for every one of them, also to break crates, and for controls of one size: "Arma" (key U) and `SIZE` in `touch_deck.gd`.

Published 95dd33f as gh-pages 24a51f9, Pages run 51849715874. The slow fight is now that of the whole game for named characters; co-op keeps the quick one. Chosen here: saves keep the enemies' old life and `duel.gd` converts the damage; gifts tied to the third blow now answer to an opened crack; whoever has a level sees one page about the new way, a new character learns two abilities before each of the first fights. With a bot that follows the advice, the three guardians take 7 to 36 s, the Herald 61 to 94 s, the King 90 to 127 s, for all six classes. Pressing at random takes about twice as long. Never measured in the owner's hands.

## Twenty-one classes • 2026-12-25
Published 8d4e3a2 as gh-pages 07f10c0, Pages run 51862669257; all 70 release checks passed. Twenty-one classes to choose from at creation, each with a resource, a rule of its own, two main blows and two arts; 63 paths from level 3, each with an art and a change in how one fights; 12 secondary disciplines learnt in the world; 15 secret evolutions with clues, conditions and rites; class, path and evolution decided by the host in a group. See CLASSES.md. They live in the slow fight; the group keeps the quick one, and disciplines are learnt only alone. Saves from before load: a Custode is now a Ranger. `?prova=classi` tries any class, path and evolution.
A bot that follows the advice on the screen beats the last enemy of the trial with all 63 paths in 28 to 68 seconds, and with the 15 evolutions in 27 to 63. Nobody has judged the balance by playing. The rules of the classes cost less than half a millisecond a step on a desktop processor; not measured on a real phone.
On a Pixel 8 Pro the owner saw creation small in the middle of the glass with the gesture bar over its buttons. Creation, Classe and Velo now stand in columns with larger letters, and Android goes to the whole screen at the first touch; see "The glass of a phone" in ARCHITECTURE. Tried in Chromium with the window and the name of that phone, not on the phone.

## The look of a character • 2026-12-26
Published 4b37795 as gh-pages 3ae5794, Pages run 51871461980; all 71 release checks passed. The owner asked for eyes, nose, mouth, hair, size, male or female and different models for each origin, and approved the release. Creation ends with "Aspetto"; the same page is on existing characters. Saves from before load unchanged, their default face is redrawn. Chosen here: "size" is height and build; skin, colours and beards added. Co-op does not show the looks: everybody wears the closed helm there. Tried by touch in Chromium with the window and the name of a Pixel 8 Pro, not on a phone.

## Ten characters, and a clear way to delete one • 2026-12-26
Published d381fe5 as gh-pages ad6a9e5, Pages run 51876873369; all 71 release checks passed. The owner asked for ten places and for a way to delete a character. Deleting existed, as a small symbol followed by typing the name, and went unnoticed: it is now the button "Elimina personaggio" and a page that asks. Saves from before stay in their places. In Chromium, by touch, a deleted character also left the storage of the browser; like every save, that happens a moment after the tap. Not tried on a real phone.

## Creation one question a page • 2026-12-26
Published e8c9959 as gh-pages caa9c40, Pages run 51921850396; all 71 release checks passed. On an iPhone 16 Pro Max on the whole screen the owner saw everything too small: that glass is long but its notch leaves 1225 units, less than the 1290 the wide page asked for, so the old page stood in the middle. Creation is now four steps (race, class, looks, name) with the figure as tall as the glass, the characters stand in one list, and Classe and Velo show one part at a time on phones. All 71 tests and `tests/party.sh` passed; in Chromium with the window of that iPhone a character was made by touch from the first step to the last and the list was scrolled by a finger. Not tried on a real phone.

## The arrow of the compass • 2026-12-26
Published 7fe9279 as gh-pages 6173762, Pages run 51928479022; all 71 release checks and `tests/party.sh` passed. The owner noticed that the arrow in the middle of the compass followed the view. It was always drawn upwards; it now points where the hero faces, while the map keeps turning with the view. Not tried on a real phone.

## The key that listened only from close by • 2026-12-26
Published ca725d0 as gh-pages a559974, Pages run 51931982615; all 71 release checks passed. On an iPhone the owner tapped "Ascolta" in "Il ladro alla porta" and nothing happened: the quest named the key within 4.6 m of the three, who listened only within 1.65 m. The closest now answers within `EARSHOT` (2.8 m), the quest counts who has spoken and leads to the next. "L’ordine dei nomi" and "Tre ometti di pietra" had the same dead ring. When a quest names a key, its range must not exceed that of `verb()`. Tried with a simulated touch, not on a real phone.
On this kind of cloud machine the release script needs `CHROMIUM=/opt/pw-browsers/chromium`, and its last step cannot read the Pages build: check the Pages run instead.

## Effects with their time, enemies that answer, steps after a lunge • 2026-12-26
Published f5987c5 as gh-pages 7f0451d, Pages run 51935434479; all 73 release checks and `tests/party.sh` passed on the three together. None was tried on a real phone.
- Buffs, wounds over time and debuffs show the seconds left (`auras.gd`, drawn by `duel_hud.gd`), as the owner asked: below the life globe for the hero, below the cracks for the chosen enemy, symbol and seconds over the others. Co-op does not show them.
- The guardians, the Collector, Vesper and the two guardians of the transept chase whoever strikes them from afar, and go back healed if the hero gets 26 m away; companions near whoever is struck come too. With a warlock the owner had killed them standing still.
- The hero walks again after every lunge: a remainder of the step below a thousandth of a metre used to hold them in place.

## Bag, talents and journal on a phone • 2026-12-26
Pull request 12, published in 4c312df as gh-pages 9f59094, Pages run 51937608990. The owner had found everything too small on an iPhone 16 Pro Max; creation had been redone, these three pages had not. On phones they now take the whole glass, one part at a time with the card beside: Indosso, Zaino, Valori; Talenti, Allenamento; Missione, Luoghi, Sfide. Dragging clothes stays on common screens, where the pages are as before. All 73 tests passed on the merge with f5987c5, and a run by touch in Chromium at the size of that phone gave no errors. Not tried on a real phone.

## Clothes, hair and a Ranger of its own • 2026-12-26
Published 4c312df as gh-pages 9f59094, Pages run 51937608990, together with the pages above; all 73 release checks, `tests/party.sh` and `tests/private.sh` passed. The owner asked for characters that look better and differ from each other, found the Ranger equal to the Druid and the hair like toy bricks. Each class now wears its own set of about ninety modelled pieces on a real body (`garb.gd`); the Ranger is a hooded archer; hair and beards are fine locks; the Beastkin have a feline muzzle. Same frame, same scene: about 45,000 triangles more in a million, no more draw calls. The packs grew (see the next release if they come near the 100 MB that GitHub allows for a file: the phone pack is at 76 MB). Not tried on a real phone.

## Strigi, wax copies, champions and levels up to 12 • 2026-12-26
Published 66218e3 as gh-pages 4418353, Pages run 51938685935; all 75 release checks and `tests/party.sh` passed, and the owner approved the release. Fourteen new camps with strigi and wax copies, champions with gifts, six of them with a name, levels 8 to 12 with six new talents, and a range of levels for every land (`ranks.gd`). Up to level 7 nothing changes and saves from before load. A bot won every fight, named champions in 18 to 70 seconds; nobody has judged the difficulty by playing. Not tried on a real phone. `?prova=campioni` tries it at level 12.
The release script was run with its checks four at a time, each with its own data folder, and took less than ten minutes.

## The first raid • 2026-12-26
Published f141e00 as gh-pages 9e511ed, Pages run 51940706913, approved by the owner; all 76 release checks passed. The Fonderia delle campane, under the Dune di Cenere, is the first raid: Mastro Ferrante in three parts, with a tank, a healer and strikers guided by the game according to the role of the player. The only place where epic and legendary things fall. `?prova=raid`; see "The first raid" in ARCHITECTURE. A bot that follows the advice wins with ten classes in 3 and a half to 5 minutes, and on top of the levels in 3 and a half to 4 and a half at level 7, 3 to 4 and a half at level 12; one that misses three marks in ten won 10 attempts of 12; one that ignores them fell at the first stroke of the bell with three classes of four. Never tried on a real phone nor judged by playing.

## The shore of the dawn • 2026-12-26
Published 39b9347 as gh-pages c214a4d, Pages run 51942664843, approved by the owner. Rules in ARCHITECTURE.md, "The eastern shore"; story in GAME_DESIGN.md, "The shore of the dawn". All 77 release checks and `tests/party.sh` pass on the merged code. In Chromium at 956 x 440 both trials open and the crossing was made with touches only; no real phone has run it. The balance was judged by the automatic check, not by a player.

## Packs in parts • 2026-12-26

Published fd8d2f5 (PR 18) as gh-pages 20a1091 with the owner's approval. Pages run 51955375908 succeeded. All 78 checks passed, four at a time with a data folder each, then `tests/render.cjs` and `tests/parts.cjs` on the staged site. The public HTML loads veil-5678ea9f4b9dc3f0.pck and veil-phone-cad30259cdb4dca3.pck, two parts each. Not yet tried on an iPhone.
## Slow on a strong computer • 2026-12-26
Published 20360ec as gh-pages 7c79ab0, Pages run 51974076068, pull request 19; all 78 release checks passed. The owner found the game very slow on Windows with an RTX 3060. `scripts/desk.js` leaves out shaders that are never drawn and a stretched depth copy, `quality.gd` has a list for computers, `battle_bar.gd` draws again only when it changes; see "Computers and Direct3D" in ARCHITECTURE. Measured on that computer in the browser of the Claude app, in a hidden pane at 2560 x 1300: start from about 130 s to between 33 and 43 s, the depth copy 70 to 80 ms each before and none now. With the card free the game ran at 47 frames a second. Something else on that computer keeps the card busy much of the time: a small drawing without the game takes 5 ms or 70 ms by turns, and the game then falls to 8 frames. What it is was not visible from there. Not tried in the owner's own browser.

## The pauses left on Windows • 2026-12-26
Published f9291f5 as gh-pages 67f2692, Pages run 52006462798, pull request 20; all 78 release checks passed. The slowness above was made worse by another game open on the same card; with it closed the owner still saw pauses. Three causes, removed in `scripts/desk.js` and `quality.gd`: shaders prepared only when a thing is first seen, a wait for the drawing at every frame, every material prepared again when the 3D resolution goes down. See "Computers and Direct3D" in ARCHITECTURE. Measured on the owner's computer in the browser of the Claude app, in a hidden pane at 2560 x 1300, `?prova=lande`: in the first fifteen seconds after loading the longest pause was 5.7 to 6.9 s and is 1.1 s; lowering the picture no longer stops the game. A walk of 14 s still had two pauses, 0.2 and 0.5 s: about half of the shaders are asked for before they are ready. Frames per second changed too much from one run to the next to compare. Not tried in the owner's own browser.

## The dark fantasy look • 2026-12-27
Published 039c9a7 as gh-pages a1883d7, Pages run 52082146327, pull request 22, approved by the owner. All 79 release checks passed, `tests/render.cjs` with `wrong` 0, `ready` 69 and `late` 40. Rules in ARCHITECTURE.md, "The look of the picture". Against the version before, in the Web export: draw calls 4 to 15 % more, software drawing 15 to 30 % slower, textures 1 MB more, phone pack 78.8 MB. Real frame rates, Safari and iPhone were not measured. The version before is gh-pages 67f2692.

## People who vanished when approached • 2026-12-27
The owner found that people often vanish when walked up to. Whoever stood between the camera and the hero faded, and the skinned bodies went out altogether: it happened at 6 of 48 directions of approach, at every zoom, whenever the hero walked towards the camera. Now a resident is hidden only when the lens is inside the body, and `sightline.gd` turns the camera round the hero, at most 1.8 radians a second and without touching the yaw, until both are seen (`detour`). In the same 48 approaches nobody is missing at talking distance; at the closest zoom one body in 48 still goes out for a moment while the lens passes through it.

## The installed game, Windows and Android • 2026-12-27
First installable games, version 0.1.360.81 from 231f5c25c7: an installer and a zip for Windows, a package for Android signed with a trial key. Not published anywhere. All 79 release checks, `tests/party.sh` and the browser checks of the page pass on the same commit; the page has not been released again. Under Wine the installer, the notice about age, creation, the valley, the options, leaving with a save, updating over a copy and removing it were tried; Wine 9.0 needed a correction of its own `kernelbase.dll` to start any Godot 4.7.2 program. Never run on a real Windows computer nor on a phone: sound, speed, the Back button and the choice of files on Android are to be tried. See "The installed game" in ARCHITECTURE.

Version 0.1.360.621 from 540a4c0a57 follows with the dark look, the residents in sight and the graphics that come back. All 80 release checks, `tests/party.sh` and the three browser checks pass on that commit; under Wine it was installed over the first version, found its character and entered the valley. Still never run on a real computer or phone.

Version 0.1.360.808 from d38d74dac0 enters with the account of the player, at the address of the trial. All 80 release checks, `tests/party.sh`, the checks of the accounts with the new `tests/app.mjs` and the four browser checks pass on that commit. Under Wine it was installed over the version before; a copy of the program pointed at a local service showed its code, entered once it was confirmed and sent the character found on the device. The true Entra, a real computer and a real phone are still to be tried, and the service of the trial has to be updated before these files can enter.

## Coming back after "WebGL context lost" • 2026-12-27
Published 31d2a13 as gh-pages 6afbfc8, Pages run 52089624869, pull request 25; all 79 release checks passed, and `render.cjs`, `parts.cjs` and the new `lost.cjs`. The owner's iPhone took the graphics away while they played in Secca, shortly after the dark look was published. The cause is not known: in Chromium with the phone pack the version before the look and the one after it need about the same video memory. The game now saves and comes back by itself; see "When a phone takes the graphics away" in ARCHITECTURE. If it happens again, `?diagnosi` says when and with how much memory. Not tried on a real iPhone.

## Sharp figure in the menus, women told from men • 2026-12-28
Published 632cfda as gh-pages 1192608, Pages run 52291795926, pull request 27 together with pull request 26 (the smaller action bar); all release checks passed. The owner found the picture on the computer made of small squares and men and women alike. The figure of the menus was drawn on the 648 lines of the interface: it now has the lines of the screen, with smoothed edges. Women have an outline of their own under any clothes and hair of their own when none was chosen; hair shows under hoods. See "The looks of a character" in ARCHITECTURE. The world on the two lightest steps for computers is smoothed too. Frame rates on a slow computer and memory on a real phone were not measured.

Published a3af122 as gh-pages 8def134, Pages run 52327639930, pull request 28; all release checks passed. The starting look of every warrior is now a set of armour and a sword generated on the owner's computer with open models: see art/README.md for the way they are made and assets/ASSETS.md for the licences. Same two draws as before, 25,171 triangles against 20,696 for a dressed warrior. The generated helmet is not in the game. Speed on real phones was not measured.
## Equipment with C, hero and bag together • 2026-12-28
Published f635e79 as gh-pages 0ba6de5, Pages run 52332552782, pull request 29; all release checks passed. The owner wanted C to show what is worn, and found hero and bag on two screens: on a computer window wider than 1.82 to 1 the page took the layout of a phone. See "Glass.pocket" in ARCHITECTURE. The run toggle moved from C to Y. Not tried on a real phone nor in the owner's browser.

## Finds sold at the counters • 2026-12-28
Published 74d2f19 as gh-pages 37f403d, Pages run 52336073165, pull request 30; all release checks passed. The owner could not sell things to the merchants: the counters bought only the four wares of the road and silver, while the 40 finds of the field were not even listed. Now Rugo, Ada and the ragman of Senzavolto buy them for `WORTH` in loot.gd, once for every copy. A find goes with all its temper; rare and tempered ones ask for one more touch; what is worn stands last and cannot be sold. The bag at the counter scrolls, and a window that changes size, or a phone that turns, no longer sends the hero out of the shop. Checks: test_ui_layout, menus.

## Many tasks at once • 2026-12-28
The owner chose one list of the tasks in hand in the diary, and an errand for each of the three sides at the same time. `fazioni.gd` keeps a step for each side (`stage`); journeys saved before are read as they were, and `job` and `phase` are still written for the installed games of before. A curse rite and a place of Velo stay where they are when something else is followed. The diary has its three pages on the computer too. `tests/quests.gd` tries the list, what the screen follows, the errands side by side, the rites and the old journeys.

## A loading page that says what happens • 2026-12-28
Published 649f749 as gh-pages a5865d7, Pages run 52349477059, pull request 33; all release checks passed. Some players said that the game did not work; which devices they use is not known. The old page had a bar without numbers or words, hidden on an upright phone by the invitation to turn it, and nothing for the preparation after the download. Behind it there were real faults: a break while `index.wasm` arrived, or a browser too old for it, left the bar still for ever, and a page open during a release asked for packs that were gone. See ARCHITECTURE.md, "The loading page" and "Packs in parts". Checks: load, parts, lost and render in Chromium; Safari and real phones not tried.
The owner then sent a picture of an iPhone turned during the wait, with the old page cut and shifted. The likely cause is that the page cannot be laid out while the engine starts; now an upright phone is asked to turn before that. Published 4bead81 as gh-pages 5259b4a, Pages run 52354930703, pull request 34. Not yet tried on a real iPhone.

## Heroes dressed by what they find • 2026-12-28
Published 71c38f3 as gh-pages 83696ed, Pages run 52351671211, pull request 31; all release checks passed. The owner found that heroes started already dressed, so progress could not be seen. Every class now starts in a linen shirt, wool trousers, plain shoes and a plain weapon; chest, hands, legs, feet and weapon show the clothes of the class once something is worn there, for heroes made before too. While a visible place is bare, finds that cover it come first; how often things fall and their quality are unchanged. The thief and the mage have generated pieces, as the warrior. Not tried on a real phone.

## Gear for the ranger, the cleric and the necromancer • 2026-12-28
Published 551c3ce as gh-pages b677adb, Pages run 52385528401, pull request 35; all release checks passed. The six classes of the beginning now all have generated pieces, each shown when something is worn in its place; the bow of the ranger comes with the weapon. The pieces were made on the owner's second computer, whose card has 8 GB: free memory of the computer, not of the card, is the limit there. Not tried on a real phone.

## A new Guide beyond the Veil • 2026-12-29
Published 7dd284b as gh-pages 5cfec01, Pages run 52469981540, pull request 37; all release checks passed. The owner found the Guide still drawn as the blocky knight of the first version. `pilgrim.gd` now draws a hooded keeper of the border with a lantern, only from pieces already in the game. In the same release the "Torna" button is no longer cut in two on phones and the broken pillars have no gaps. Not tried on a real phone. The hound and the moth of the crypt, the last beasts of the first version, follow in a release of their own.

## New bodies for the hound and the moth of the crypt • 2026-12-29
Published 83ee952 as gh-pages fb55edd, Pages run 52471920022, pull request 39; all release checks passed. They were the last beasts of the first version. No new files to download; fights and movements are unchanged. Not tried on a real phone.

## The silent snow and the low land of lights • 2026-12-29
Published 296668b as gh-pages 1e641fa, Pages run 52475216839, pull request 23, approved by the owner. Two far lands on a common base; rules in ARCHITECTURE.md, "Far lands on a common base", stories in GAME_DESIGN.md. All 82 release checks, `tests/party.sh`, `tests/render.cjs` and `tests/parts.cjs` pass. In Chromium at 956 x 440 both journeys were made with touches only and both last fights open; no real phone has run it. The balance was judged by the automatic checks, not by a player. Their errands are in the list of the diary. Older saves load, the shore of the dawn is unchanged.

## A map that begins with the world • 2026-12-29
Published ceace54 as gh-pages ff010dd, Pages run 52479007568; all 82 release checks passed. The owner wanted to see how large the world is, go into a zone by touching it, zoom in both maps, and see the details only of zones already visited. The page now opens on a picture of the world put together from those of the lands, to scale, with 25 zones; the ones never visited are dark shapes with a name and a size. See "The map" in ARCHITECTURE.md. Tried in Chromium at 956 x 440 with touches and a two-finger pinch, not on a real phone.

## Edges and cloth without square pixels on a computer • 2026-12-29
Published 0046ba7 as gh-pages 48b2d8d, Pages run 52484182545, pull requests 40 and 41; all release checks passed. The owner saw pixels and hard edges on everything on a computer. Two causes: the automatic picture gave up the smoothing of edges first and then went down to 640 lines, and the threads of the older clothes were two centimetres wide. Edges are now smoothed at every step, the automatic choice stops at 1080 lines, threads and hairs of fur are finer. Frame rates on a real computer were not measured. A trial of the warrior with pictures of 4096 and 2.4 times the triangles, and of the wolf with three times, looked almost the same at 2560 x 1440 and is not in the game.

## Every client asks for the newest version • 2026-12-29
The owner asked for it: Windows, Android and the page. How it works is in docs/ARCHITECTURE.md, "The installed game" (`renew.gd`, `versione.json`, `FRESH` in `scripts/public_web.py`). Tried: `tests/renew.mjs`, `tests/renew.cjs`, and under Wine a real installed 0.1.362.587 that became 0.1.362.597 by itself and opened again. Not tried: a real Windows, a real phone. The games installed before this one do not ask, so the first update is still by hand.

## Installed games take only what changed • 2026-12-29
The owner asked for it: the installer only for who has never installed, updates by themselves for the others. See docs/ARCHITECTURE.md, "Updates in pieces". Updates are signed with a key that is on no server. The first version with it still arrives as a whole installer, because 0.1.362.627 does not know the pieces. Tried under Wine with real installers: 0.1.362.832 opened as 0.1.362.842 after two seconds and 80 kB, then as 0.1.362.863 with a new class and a new picture; a pack broken on purpose was given up at the third start. On Android the packages were compared, but none was run: no real phone and no real Windows has tried it.

## Living Valbruma • 2026-12-29
Goes to the trial first; not on the public site. The owner found the fights won by pressing anything, enemies back too soon, the same missions for everybody. Valbruma now has hours, thirteen people with a day of their own, a wood, a custom house in five states, a ruin of the Veil, an optional red glade, six events, three chains and three class stories, and enemies with four habits led by Vidone Lamanera. See "Living Valbruma" in ARCHITECTURE.md. Only automatic players have tried it.

## A phone turned during the preparation • 2026-12-30
On the trial 0.1.362.941 the owner's iPhone still showed the upright page cut, at step 2: the engine had started before the page was laid out again, either on the early word of the phone or with the button "Avvia comunque". See ARCHITECTURE.md, "The loading page". `tests/load.cjs` tries the early word, a phone that cannot be turned and a width that never comes. Not tried on a real iPhone. The compressed pack for phones, pull request 36, was published as gh-pages 095d446, Pages run 52393322925.

## Mounts to buy, and a rider who sits • 2026-12-30
Goes to the trial first; not on the public site. The owner found the rider hanging over the neck of the horse: a hero who had faced an enemy at another height stayed tilted, and the saddle was too low. Then they asked for mounts from level 10, bought, one kind for each origin until level 20 and any after, with at least three or four variants each. Characters who had the free horse lose it until level 10, as the owner chose. Rules in ARCHITECTURE.md after "ways to travel"; `tests/mounts.gd`, `tests/ride.gd`. Prices (90 to 280 crowns) are a first guess. Not tried on a real phone. The owner refused the first look of the animals, sculpted by code: they are now made from ready models, and the ram is generated (`art/ready.py`, `assets/ASSETS.md`). Windows has the same models as the page for now. The white stag of the first chapter of the Elves is the same animal, without its tack.

Then the seven peoples that came later got an animal each: boar for the Orc, wolf for the Goblin, pony for the Poggiano, bear with helm and greaves for the iron Orc, moose for the half Elf, bison for the half Orc, woolly rhinoceros for the Troll. All generated, four coats each, 48 mounts in all. Every people was seated on every animal by `tests/ride.gd`. Waits for the owner's yes.

## Production made ready, not opened • 2026-12-30
The owner asked for the privacy notice, the production environment and the sign at the old address, without publishing. See accounts/README.md, "Il giorno della produzione". The owner approved the notice the same day. The production database does not exist, and wrangler refuses until then. The public apps still need a name and keys of their own. `scripts/pc/build.sh` with `produzione` has not been run.
## Living regions, all of the green valley and the far lands • 2026-12-30
Branch claude/project-thread-xeahoe, commit 9846b0c, not published. Fourteen regions besides Valbruma have people with hours, stories, a stronghold, events and enemies that come back slowly; Il Largo and Le Affiorate are new lands. Trials `?prova=<id>viva`. All 168 checks pass. Without it: the borgo, the story road, Isola dei Sei and the sea places. In groups the living side stays off. No person has played it yet, and no browser or phone has been tried.

## Sky, water and light by rays • 2026-12-30
On a branch, not online. The owner sent the techniques of a video and asked for them in the style of the game, with path tracing for the computer only. New for everybody: computed clouds, water that repeats the sky, light that bounces in the archive, spray of the waterfall, a colour cast for each land. On computers also a true mirror in the water and rays of the sun. In the Windows game an option, off at first: light by rays, on the Vulkan renderer of the engine. See ARCHITECTURE.md, "The look of the picture". Measured on one card only (RTX 5060); the restart, other cards and trails in movement were not tried on a real Windows.

## Living borgo, island of the Six and sea without water • 2026-12-30
Branch claude/project-thread-xeahoe, commit cab6ffd, not published. Seventeen regions live besides Valbruma. Rivastorta is a lane on the river beside the borgo, with the pawnbroker of memories beyond the ford; Rimasciutta and Bonaccia are born when the story of the island and of the sea is over. Trials `?prova=borgoviva`, `isolaviva`, `mareviva`. All 183 checks pass. Without a living side: the story road, the Secca and the ship. In groups it stays off. No person has played it yet, and no browser or phone has been tried.

## Great stories from level 25 to 38, living Secca and ship • 2026-12-31
Branch claude/project-thread-xeahoe, not published. Twelve great stories for levels 25 to 38 in Mare senz'acqua, Il Largo, Terre dell'Alba, Nevi Mute and Bassa dei Lumi, each with two ends and a boss (`*_grandi.gd`). Reckoned from the points, not played by people: everything done once is worth about 98,600 of the 79,285 that level 40 asks for, so nothing has to be repeated. The Secca is the eighteenth living region (Sottovento on stilts, the Mutua del Naufragio), born when the story of the ship is over; two people and a story are in the hold. The guide arrow goes round the dunes on the island, the sea and the Secca. From level 25 the diary says who looks for the hero and marks them on the map. Trials: `?prova=marealta`, `largoalta`, `albaalta`, `nevialta`, `paludealta`, `seccaviva`. See TEST_RESULTS. Without a living side: the story road, the Cittadella, Fondocorvo, the raid; in groups it stays off. No person, browser or phone has tried it.

## Soprabruma, the town above the clouds • 2026-12-31
Branch claude/project-thread-xeahoe, not published, meant for the version after the one of the morning of 31 December. The nineteenth living region: a town of old bells on terraces round the king's tower, born when the tower has its ending, with other words for each of the three. Fourteen people with hours, five stories and a return, the Anticamera of Ser Cerimonio (by force, by three queue numbers, or with a letter of the king), wind to shelter from, seven hidden places, fourteen herbs, a champion, a page of the map. Trial `?prova=cieloviva`. See TEST_RESULTS. No person and no phone has tried it.

## Bassavolta, the lower quarter of Fondocorvo • 2026-12-31
Branch claude/project-thread-xeahoe, not published, meant for the version after the one of the morning of 31 December. The twentieth living region, the first under a roof: the dwarves open their door to everybody once the aviary of Monte Corvo is free. A square with its inn, the dig where Mastro Ancora makes sleepers work (by force, by three winches, or with the plaque of the founder), a garden of mushrooms round a black lake, a vein of crystal, corridors that make a ring. Twelve people with hours, five stories and a return, a ceiling that settles, seven hidden places, fourteen herbs, a champion. Trial `?prova=fondoviva`. See TEST_RESULTS. In groups the living side stays off. No person and no phone has tried it.

## Facciavista and the Guardaroba del Re, both sides of Senzavolto • 2026-12-31
Branch claude/project-thread-xeahoe, not published, meant for the version after the one of the morning of 31 December. The twenty-first living region: when the tower has its ending the boards of Senzavolto come down. To the east Facciavista, where the houses have a face and people learn to use their own, with a theatre and the yard of the moulds; to the west the cloakroom where the king left his mantle, kept by Madama Gruccia (by force, by three racks, or with the coat she had lent to a theatre), and the old waxworks. Twelve people with hours, five stories and a return, statues that see whoever moves, seven hidden places, fourteen herbs, a champion, the map drawn again there. Trial `?prova=cittaviva`. See TEST_RESULTS. Without a living side now: the story road and the raid; in groups it stays off. No person and no phone has tried it.

## Lands outgrown teach less • 2026-12-31
Branch claude/project-thread-xeahoe, not published, chosen by the owner on 31 December, for the version after 0.1.364.202. From five levels above a land its quests and finds give fewer points, a tenth at the least; fame stays whole and no character loses a level. The map says the levels of each zone and the diary greys the tasks of easy lands. Reckoned, not played: everything done once, each enemy once, gives about 82,000 points, where level 40 asks 79,285. See ARCHITECTURE.md, levels.

## A public app for Android • 2026-12-31
The owner asked for it. `VEIL_PUBLIC=1 scripts/apps.sh` and `scripts/pc/build.sh … produzione` make "Echoes of the Veil", `it.layertre.echoes`, with keys of its own; the trial is now called "Echoes (prova)" when it is installed again. The page of the production offers it. Not run on a phone yet: no emulator here. From 2027 Google wants developers of apps outside the store to register name and key; Italy has no date.

## What one sees is what one wears • 2026-12-31
The owner could not stand the bones on the back of the necromancer, and saw no sense in things on the back of who has just started: the look depends on what is found. Before, the first good weapon brought a shield, a book, wings of bone or a lute, a chest brought a hat and a cloak, and humans, Poggiani and Morvani started with a bedroll, a pan, a lantern. All of that is gone from the heroes; only the Guide keeps the lantern. The hats of nine classes (mage, monk, sorcerer, warlock, bard, pack, dreamer, forger, cartographer) had no find of their own, so players would not have seen them: nine uncommon finds bring them back, one for each class, from enemies, from the ragman and always from Rugo. Not published here.

## Gear for the other fifteen classes • 2026-12-29
Published 8bfcac1 as gh-pages 3c2e47c, Pages run 52466747533, pull request 38, approved by the owner; all release checks passed. All 21 classes now have generated chest, shoulders, bracers, boots and weapon, each shown when something is worn in its place. The pieces were made on the owner's second computer and fitted by `art/forged.py`, one row of `PLAIN` for each class. The site went from 193 to 215 MB (pack for phones 69 to 81, for computers 77 to 87), under the project's own limit of 235. The hats, cloaks and pieces for the back are still the drawn ones. Not tried on a real phone.

## More missions in every zone, 2026-12-31
62 new handwritten missions open to every class: three in each of 17 lands and in Valbruma, two in Secca, Soprabruma, Bassavolta and Facciavista, which had five already. They are in `<id>_altre.gd`. The first of a land is offered at once, the others after an older story or once the stronghold is free. Reckoned, not played by people: everything done once gives about 89,000 points (82,000 before), and level 40 still comes in the last land. Not yet played by the owner.
