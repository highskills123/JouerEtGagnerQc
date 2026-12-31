# Shadow Siege — standalone Godot prototype

Separate native Godot 4 project; the legacy Play & Earn application is untouched.
This first native vertical slice loads the existing 25 realms, 33 guardian definitions,
hero/enemy catalog and real campaign wave queues. Basic placement, upgrades, wave
simulation, damage, shields, slows, burns and hero movement/skill targeting work.
Special boss/tower mechanics, save compatibility, cosmetics, full polish and Android
export remain to be ported and tested; this is not yet a replacement APK.

Reference inspected: Quiver Outpost Assault (Godot 4, MIT), pinned 9f5cc040da4eca020afd8b10afefc238dd30708d,
https://github.com/quiver-dev/tower-defense-tutorial. Architecture reference for separate
spawner, slot interaction and HUD signals; no source/assets/audio copied from Quiver.
Sprites and campaign data are the existing original Shadow Siege resources.

Run: open project.godot in Godot or run the headless smoke:
`godot --headless --path shadow-siege-native --editor --import`
`godot --headless --path shadow-siege-native --script res://tests/smoke.gd`.

V439 native milestone: headless Godot 4.8 smoke completed Sakura Gate wave 1
(7 defeated, shrine 15/15), and scene smoke checked all wave queue IDs, native
screen-touch placement, start wave and return to the menu. Not an Android APK.

V440: native offline campaign progression, sequential realm unlocking, best
1–3-star wins, atomic save with one previous backup, no downgraded stars, and
paused confirmation before leaving an unfinished battle. All four headless
tests passed. Sakura Gate's complete ten-wave battle won 15/15 (three stars);
realm two unlocked and the result reloaded from disk. No Android export yet.

V441: standalone illustrated home, native purple/gold control theme, original
realm-specific scenery for all 25 battlefields, map-colored routes and portal
markers, and real guardian atlas portraits in the deployment tray. Five Godot
headless tests passed, including actual scene texture identity and portrait
coverage across all realms. No physical device or rendered Android capture yet.

V442: native application lifecycle pause and explicit resume, launcher icon,
Android test export preset with distinct package com.shadow.siege.nativev442test,
ARM64 and x86_64, no Internet permission, and pinned Godot 4.8 Android CI.
Six local Godot headless tests passed; Android export pack includes the actual
campaign JSON. CI must build, sign, install and pass real offline Android
touch checks (including background pause) before delivering the APK.
No production sign key, ads, purchases or store upload.

V443: seven free native hero cards with their original atlas portraits and
actual attack, range, skill damage and cooldown values. The chosen hero is used
in battle; no hero substitution mid-battle. Seven Godot headless tests passed.
Android V442 CI downloaded and verified the engine/template and passed source
tests, but export refused missing ETC2/ASTC support. V443 enables that project
setting and retries with a separate V443 package. No APK is claimed until
signature and installed offline smoke succeed.

V444: selected guardians display their true attack range on the native field
and live level, range and upgrade price. Upgrades use the same cost and range
functions as combat and display, with disabled unavailable actions and no
double spend on re-selection. Eight Godot headless tests passed.

V445: first three distinct native hero skill mechanics: Akira burn, Yuki
freeze and single-use frost shatter, Ren shield-piercing damage and temporary
guardian damage mark. Effects have distinct combat rings; skill cooldown is
shown and unavailable casts disabled. Nine Godot headless tests passed.
The remaining four special mechanics and Akira ember chaining are not yet ported.

V446: remaining hero distinction (Sora pushes ordinary foes with resistance,
Hana halves supported guardian cooldowns, Aiko weaves range for four seconds,
Mira refreshes movement), plus single-use Akira ember chaining up to three
nearby enemies. Ten native tests passed, including full Sakura Gate.
Special boss/anchor interactions still require the corresponding enemy mechanics.

V447: first offline cosmetic collection, five color styles with original sprite
previews for hero and guardians, unlock thresholds of 0/3/6/9/15 campaign stars,
independent equip and persisted selection. Applied to actual native sprites
without changing damage, range, gold or progression. All eleven tests passed.
No paid purchases, ads, currency or real money.

V448: Campaign Backup screen with copy/paste and validated restore into only
fresh installs. Accepts native V443 schema-1 records and new equipped cosmetics;
rejects empty, malformed, out-of-sequence or unearned skin data and existing
save overwrite. Twelve Godot tests passed. V443 itself did not have an export
screen, so this does not establish a convenient V443 on-device export.

V449: native Void Lord two-phase fight, shield at half health, three-second
Eclipse Ward below 22% HP, countered by a real hero skill or restores shield.
Larger boss sprite, HP/shield HUD and charge ring/countdown, reserved HUD space.
Thirteen Godot tests passed including successful and failed interruption.
The other bosses still use their base stats until ported.

V450 native milestone: separate signed debug-test Android package, full 13-test
source verification, original campaign data export pack, and added installed
Android cosmetic checks with a disposable V443 schema fixture. Real touch
selects both earned skins and captures the native battle; the test validates
saved cosmetics and no campaign mutation. No live ads or payments, no legacy
app modifications. APK delivery awaits exact signed build and emulator success.

V451: independent Eclipse Trial training opens directly from home, fixed Yuki,
Void Citadel route, two pre-deployed guardians and a one-wave Void Lord
challenge. Goal: survive and interrupt the ward. Training result never changes
campaign stars or unlocks. Fourteen native tests passed, including an actual
15/15 trial victory with one ward interrupted and unchanged campaign backup.

V452: actual guardian tactical effects, including Prism/Rift shield multiplier,
Rift shield-break knockback, Gale push and Tempo Dial resistance reduction;
Glacier chill, Cinder burn, Twilight combination, Tide slow and Phoenix burn,
Gate last-path and Oath active Eclipse-charge damage bonuses. Boss/Titan and
shielded Anchor push immunity. Fifteen Godot tests passed including the
actual full Eclipse Trial and Sakura battles. Other support effects remain.

V453: first V450 Android build signed and installed, but the touch test found a
stale deferred layout point (logged 1,1; actual tap placed 1,6). Debug-only
coordinate reporting now waits for container layout to settle and validates
the visible control; installed CI captures the actual screens after settling.
Native Shadow Siege launcher splash uses a rasterized original icon instead
of Godot's generic splash. Fifteen source tests passed. New separate APK V453
must pass the real installed touch + cosmetics checks before delivery.

V454: native guardian targeting cycles First, Strong, Near, Weak, Shielded,
Boss and Support with fallback to reachable enemies; Oath defaults to Boss,
Hunter to Support and gains its support damage bonus. Selection is shown on
the actual battle HUD. Sixteen tests passed, including a real boss-priority
shot, shielding, support selection and native button behavior.

V455: native momentary attack streaks, impact glow and hero skill rings emitted
only by real simulated attacks, using the original tower/hero colors. Effects
expire in planning/victory, stay paused with combat, and are capped at 96
records. Seventeen Godot tests passed, including real shot origins and expiry.

V456: scout upcoming waves from native planning HUD. Actual queue counts,
scaled HP/shields and tactical counter tips, including boss warning; read-only
dialog is disabled during a wave and does not spend gold or start combat.
Eighteen Godot tests passed.

V457: actual V453 Android render revealed a serious SVG importer defect:
nested viewport coordinates were ignored (only 1/7 hero and 1/33 guardian
rows visible, plus 16 missing enemy rows). Normalize only the original
native copies to translated groups without altering the actual art. Godot
pixel-import checks now verify all 577 frames nonempty and 115 distinct
first-frame row portraits. Guardian tray uses larger top-aligned icons.
Nineteen source tests passed; V453 touch and skins succeeded but this visual
defect means a corrected APK is required before delivering the next milestone.

V458: separate Android milestone candidate after visual atlas correction.
Installed smoke now also reads the native packaged texture pixels at launch
and requires all 577 visible frames and 115 visible rows before testing
real touch, cosmetic equips and screenshots. Nineteen Godot source tests
passed. Exact signed Android build and installed visual verification pending.

V459: native Eclipse Trial journal persists clear and perfect-shrine counts
separately from campaign stars, visible on home. No duplicate result if a
finished battle callback repeats; unreadable records are preserved. Twenty
Godot headless tests passed, including actual trial victory and reload.

V460: native guardian selling returns exactly 60% of invested battle gold;
confirmation pauses combat, cancel preserves guardian and gold, confirmed
sale cannot duplicate refunds. 21 Godot tests passed. Separate debug-signed
native Android milestone CI includes all 21 plus actual offline touch,
equipped skins and atlas pixel verification. No production ads/payments.

V461: Shaman now heals surviving nearby allies by 8% maximum HP every
2.3 seconds (radius 1.45), never itself or defeated enemies. A green
real combat pulse appears only on actual healing; wave scouting names the
Support counter. Dedicated native test and full campaign regression.

V462: Jade Scarab restores 25% maximum shield per second after a 2.5s
no-hit delay, disabled by burning or Obsidian Needle three-second marking.
Native field indicates shields, repair suppression and active recharge;
scout provides the real counter. Boss wards are not affected by Obsidian.

V463: native terrain draws continuous layered rounded roads with directional
chevrons instead of opaque tile chains, quieter pads for deployment that
recede in combat, and color-ringed guardian bases. All 25 route geometries
are tested against actual battle path and touch-cell centers; next signed
Android milestone must verify the visual result with installed screenshots.

V464: Tempest King now has two actual charge phases at 65% and 30% HP,
1.2s warning followed by 1.8s triple movement. Slow/freeze cancels either
phase, tracked separately; native HUD/ring signal warning and dash, and
scouting names the counter. Regression verifies both interruption and
uncountered movement with actual battle steps.

V465: Storm Trial in Scarlet Skyline with fixed Yuki, Frost Mage and Tide
Keeper, six foes including Tempest King, and objective to interrupt both
charges. Separate mastery record and perfect-shrine count, direct home
entry, no campaign/star or Eclipse changes. Full actual battle tested.

V466: hero-art-first native home, wide highlighted gold Play action,
compact hero/realm and collection/backup rows, plus separate Storm and
Eclipse training cards with live mastery counts. Larger illustration
space while preserving actions and actual button signal navigation.

V467: Sun Herald accelerates nearby other guardians by 15% (1.6 tiles),
nonstacking and excluding Sun Heralds and hero. Native field shows active
golden links and selected guardian SUN status, selling the last source
removes the bonus for future attacks. Tested actual shot cooldown.

V468: Moon Lance doubles every third consecutive hit on the same foe.
Stable enemy identity resets the chain on target change or wave start;
selected guardian shows progress and third strike emits a real moon pulse.
Actual shot sequence and reset conditions tested.

V469: exact synthetic backup exported by the V460 native campaign class
at 4a8a681d3857df616042cedbb3b231c7693972fc. Eight completed realms,
20 stars, Royal Eclipse hero and Lotus Jade guardians restore via the
actual native backup screen; menu opens realm 9 with correctly equipped
skins and refuses overwriting a restored campaign. Test fixture only,
not personal data. Storm/Eclipse records remain separate from campaign.

V470: Thunder Monk now chains a real shot to two distinct nearby enemies
within 1.7 tiles per jump, each jump deals 76% of the previous hit and
shows a visible lightning trail. Android milestone updated to the unique
V470 test package. 30 native tests include actual Storm victory, terrain
geometry and V460 campaign transfer; installed screenshot proof pending.

V471: native deployment tray filters All / Affordable / Control,
updates affordability using actual current gold and dims unaffordable
choices without spending anything. Actual filtered Frost Mage deployment
verified. The Android milestone workflow remains pinned to V470; next
milestone adds new tests and unique identity.

V472: Dusk Binder raises nearby guardian shot intervals by 25% within
1.45 tiles, nonstacking. Burn, freeze and Seal Monk silence suppress the
source; adjacent Briar Warder protects others within 1.8 tiles. Purple
links and selected BOUND/WARD status show actual condition. Real shot
and sell/disable counters tested. No time-lock mechanisms claimed yet.

V473: native foreground notification refreshes the same paused HUD and
field without advancing combat; test asserts elapsed battle time remains
unchanged through actual scene notification. Future Android smoke requires
the engine foreground event before explicit resume. V470 first installed
attempt showed black surface on Android Home return despite successful
menu/placement/wave and background pause. Exact V470 rerun pending;
this change improves lifecycle handling/evidence but does not claim an
engine surface fix without a successful installed run.

V474: four original transparent ornament designs (Ember flames, Moon
crescent, Lotus petals, Royal crown/crystals) are composited over the
actual chosen hero and guardian sprites in collection preview and combat.
Original remains undecorated; skins still alter no stats. Exact imported
pixel checks verify four distinct nonempty ornaments, equipment persists.
Installed screenshot validation pending the next Android milestone.

V475: skin collection now previews each of the seven heroes and all 33
guardians via touch arrows, showing the actual atlas row plus selected
ornament, independent of the chosen battle hero and equipment. Wrap-around
selection and unchanged campaign/equipment verified.

V476: Lantern Warden now protects nearby ordinary allies with 30% damage
reduction within 1.6 tiles, never other wardens or bosses, nonstacking.
Prism Scribe silences the link for 2.4 seconds, freezing disables it,
Ren bypasses it. Amber field links and scouting show the real counter.

V477: realm browser offers Story, Elite and Nightmare selectable for
actual campaign battles, using original HP, speed, gold and shrine lives.
Home and battle header indicate selection; fixed training remains Story.
Campaign stars are shared across difficulty choices (no separate rankings
claimed), and choosing difficulty alone never modifies saves.

V478: Glass Mender repairs nearby ordinary shielded foes by 20% max
shield every 2.4s within 1.6 tiles. Obsidian mark prevents repair, while
freeze and Seal Monk silence suspend the source. Actual green pulse,
scout counter and cap/exclusions verified through native battle steps.

V479: exact synthetic V470 export from commit da737a5b275b4e3f8593e8702f43609603cf3d1b,
11 completed realms, 28 stars, Moonlight hero and Royal Eclipse guardian.
Actual native backup screen restores realm 12 and both ornament IDs,
refuses overwrite, and persists. No user data used.

V480: Ash Hound now sprints 50% faster at half HP unless chilled/frozen.
Thorn Netter hits sprinting Hounds harder and slows them; scout and
combat arc expose the actual state. Separate V480 native Android APK
workflow runs every Godot smoke script, verifies the four original
ornament textures at installed runtime as well as 577 sprite frames.

V481: standalone 200-wave Sakura Survival mode, with deterministic
progressively populated waves and boss waves, available directly from
home using the selected hero and fixed Story settings. Real wave scouting
and combat, independent from campaign stars. First actual wave clears
15/15; future versions add independent survival records.

V482: survival best completed wave saved locally in an independent
monotonic record after each cleared wave, including final 200. Home
shows the actual record; defeat does not count an unfinished wave.
Reload, cap, no downgrade, corrupt-file preservation and actual
first-wave persistence tested. Campaign saves unchanged.

V483: first Sakura battle provides action-aware opening hints for
deploying a guardian, starting a wave, casting a hero skill and upgrading
a tower, without blocking input or altering progression. Move, skill
and pause instructions show immediately in every mode.

V484: two additional original cosmetics, Frostspire Crystal (24 stars)
and Solar Ascendant (36 stars), with distinct ice-crystal and sun/star
ornaments over the actual sprites. Seven collection looks including
Original; all earnable offline, no stats or payments. Unlock thresholds,
reload, transfer and six unique imported ornament pixels verified.

V485: game-first combat HUD replaces the long status sentence with four
colored live stat panels, compact menu and prominent realm title. Shrine
value changes to high-contrast warning at three lives; real deploy/launch
and pause keep values synchronized. Native layout/values tested; installed
visual check planned for V490.

V486: Debug-only cosmetic shop sandbox with explicit simulated optional
reward completion/cancellation, 20 test tokens, 40-token preview unlock,
and duplicate callback prevention. No SDK, network, ad impression,
actual purchase, persistent balance or campaign/equipment mutation;
real skins remain earnable through gameplay. Tests exercise the actual
sandbox UI and reject duplicate/cancelled credits.

V487: Jade Sovereign has two actual healing rituals (68% and 32% HP).
2.6-second warning, 55% movement speed, break with 8% max health damage
or the boss restores 12%. Oathbreaker gets its charge bonus, HUD shows
progress/countdown and field shows ritual ring. Both counter and missed
ritual tested, with real movement and damage.

V488: fixed Ren Jade Trial, preplaced Prism Scribe/Sun Herald, six enemies
including Sovereign and Scarabs, goal to break both rituals. Independent
perfect-shrine mastery journal and direct home training card. Actual
reference battle clears 15/15 and both rituals, no campaign change.

V489: exact synthetic export produced by delivered V480 source
563104038ef3a7734019a8104765611b65724500. Fourteen cleared realms,
35 stars, Lotus hero and Royal guardian restore to next realm 15,
both ornaments; Frostspire is correctly unlocked and Solar remains
locked. Native backup interface refuses overwriting. Survival and trial
journals are separate; no personal data used.

V490: Mist Courier death gives nearby ordinary escorts +25% movement
for 2.4 seconds, nonstacking. Slow/freeze including lethal Frost/Tide
shots suppress the pulse; Tide clears existing haste. All periodic
damage and death pulses resolve before movement. Separate V490 signed
Android milestone includes native HUD, six ornament textures, isolated
optional reward/shop simulation and actual Survival entry/deployment/wave
checks, in addition to the campaign and lifecycle tests.

V491: Harmony Harp marks a surviving enemy for 3s, and the next direct
shot from a different guardian consumes the mark for +30% damage. Same
source refreshes without bonus; hero and periodic hits do not consume.
Unique deployment ID distinguishes sold/replaced guardians, pink mark
ring shows expiry. Actual damage and timeout tested.

V492: Runic Quill marks surviving enemies for 2.8s; next normal hero
attack consumes the mark for +40% damage. Skills, other guardian hits
and periodic effects do not consume it. Cyan duration ring and actual
hero attack damage/expiry regression.

V493: Android cold launch correction/diagnostics after V490 failed twice
before the game menu (activity recreated while its first surface was
initializing). Set portrait emulator geometry before installing, wait for
configuration to settle, use explicit Android launcher with -W, and retain
failure screenshot/activity stack. Keeps the same actual touch/lifecycle
and test-store assertions; V490 withheld. Exact V493 Android run required
before delivery. Includes V491 Harmony Harp and V492 Runic Quill.

V494: Mirror Empress summons two owned Crown Reflections once below 60%
health. One or both surviving reflections give the boss a nonstacking
45% normal damage ward, with visible links, cyan ring and HUD count.
Shield-bypassing hero skills remain effective. Defeating both reflections
restores normal damage; summons give no bounty. Actual stepping and
damage regression includes both summons and their removal.

V495: Mirror Trial on Crystal Abyss with fixed Akira, Prism Scribe and
Frost Mage, one playable encounter and 1800 starting gold. Win and defeat
the Empress plus both owned reflections, without a reflection escaping.
Four trial cards arranged in two balanced rows; separate persistent trial
mastery. Reference actual fight 15/15, both reflections defeated and
campaign backup unchanged; duplicate completion does not count twice.

V496: Original illustrated native vector landmarks replace the two plain
endpoint rings: realm-colored arched portal and crystal sanctuary with
pedestals, faceted jewel, health arc, and coral warning at critical shrine
health. Landmarks stay inside endpoints; all 25 routes and actual health
threshold tested.

V497: Mist Regent now charges two 2-second veils at 65% / 30% HP.
Slow or freeze interrupts; otherwise nearby non-boss escorts within
2.25 tiles receive at least 20% max HP in shields without reducing or
stacking existing shields. Native HUD countdown and affected-radius
ring, pre-movement pulse and actual frost-hit regression.

V498: Survival escalates from the early Void Lord to a rotation of five
fully implemented tactical bosses every five waves from wave 20:
Mirror Empress, Jade Sovereign, Mist Regent, Void Lord and Tempest King.
Mist Couriers join from wave 22; each scout uses actual queue data. All
200 wave queues validated and actual wave-20 Empress spawn observed.
Does not claim a full 200-wave clear.

V499: Actual V490 campaign exporter produced a 16-realm / 40-star
fixture with Solar Ascendant hero and Frostspire Crystal guardian.
The new UI restores the exact fixture into a fresh test save, opens
realm 17 with both equipped ornaments, refuses overwrite, and leaves
independent training, Survival, and test shop state untouched.
Earlier V480 transfer regression remains in the full suite.

V500: Native milestone adds installed Mirror Trial touch entry/wave and
capture alongside the full campaign, background/resume, skin, sandbox-shop
and Survival coverage. V493 reached actual native placement but the isolated
Android runner recreated the Godot activity during delayed SIM provisioning.
Configure display and offline state first, wait for boot/configuration to
settle before installing, then require a live launched process. This is
a test-runner stabilization and not a claim of a physical-device fix.
Includes V491–499 tactics and illustrated landmarks. V490/V493 withheld
pending verified replacement APK and real Android screenshots.

V501: original generated painterly Sakura Gate terrain (moonlit moss,
Japanese garden, cherry blossom edge, lanterns); new 960×768 WebP asset
used in native first campaign realm and Sakura Survival. Road geometry,
towers, touch coordinates and other realm assets are unchanged, and the
deployment grid remains readable. Native actual scene/import test. Artwork
prompt: overhead dark-fantasy Japanese garden, low-contrast unobstructed
center, no UI, paths or units; built-in image generation.

V502: Native road rendering now uses layered cut-stone paving with
rounded darker edges, pairs of perpendicular stone joints between cells,
small highlights and contrasting direction marks. Slightly narrower
visual road leaves more painted terrain visible; underlying route and
placement coordinates untouched. Geometric regression across all 25
maps verifies stone joints and endpoint alignment.

V503: original generated Crystal Abyss painted terrain with cool
basalt, luminous cyan/violet crystals and broken ancient stone architecture
along the borders. Used on the actual Crystal Abyss campaign map and
Mirror Trial, preserving the path and fixed kit. 960×768 WebP, tested
actual import, scene and wave entry. Prompt: overhead dark-fantasy
crystal ruin, unobstructed low-contrast center, no path, characters or UI;
built-in image generation.

V504: More space for the playable field by compacting battle-only
spacing and deploy cards, preserving 72px primary touch targets. Gold
launch button, selected guardian card stays visibly highlighted, and the
speed button shows the active 1× / 2× / 3× setting. Native viewport,
touch-ready controls, actual selection and placement regression.

V505: Mirror Husk now splits into two fast zero-bounty Mirror
Splinters on normal defeat, at the impact point and slightly behind.
Burning at death, a lethal Flame/Phoenix hit, or Akira's fire skill
prevents splitting (including final burn tick). Native scout counter tip
and distinct split / fire effect; tested actual death processing.

V506: native Guardian Codex reachable directly from Home, with all
33 actual base-stat cards, atlas portraits, costs, ranges, attack
intervals, and verified mechanic notes. Search by guardian name or
implemented counter tactic (e.g. Mirror Husk). Unported mechanics
are not presented as working abilities. No unlock, purchase or campaign
mutation; actual search and home navigation tested.

V507: Star Weaver's passive native support is now active. Hero skill
cooldown recovers 20% faster within 2 tiles of at least one Weaver,
nonstacking and independent of normal attack/movement cooldowns.
Visible lavender link to hero, codex and skill-button explanation;
actual recovery, move in/out and selling tested.

V508: Lotus Bell now rings a fixed target zone, with a visible native
1.2-tile warning ring and 0.55s countdown, then damages and slows
surviving enemies still inside for 1.8s. Misses enemies that leave;
the already-rung echo retains its source id and damage when sold.
No lingering echoes between waves. Actual delayed damage, multiple
targets, escape and sell tested; codex explains the counterplay.

V509: exact delivered V500 campaign exporter creates a fixture with
18 cleared realms, 45 stars, Solar Ascendant hero and Frostspire
Crystal guardian. Native restore in a fresh V509 save resumes realm 19
with both ornaments live, refuses overwrite, and does not change distinct
training, Survival or test-shop data. V480/V490 historical regressions
remain in the suite.

V510: Native visual milestone includes two original painted terrain
backdrops, new paved routes and landmarks, larger battlefield and visible
guardian selection. Installed test retains V500's proven offline Android
boot stabilization and all actual campaign, lifecycle, skin, sandbox,
Survival and Mirror Trial touch assertions. New assertions require the
two 960×768 textures loaded in the real app and actual native codex
entry/search and screenshots. APK delivery requires exact Android
run and visual evidence. V500 campaign transfer verified.

V511: Original generated high-resolution transparent Akira character
art, chibi anime samurai in crimson/navy armor, preserved alpha in a
384×384 lossless WebP. Used consistently in hero menu, hero selection,
skin previews/sandbox shop and real native field. Native visual idle
motion and short attack lunge are cosmetic only; actual hero coordinates,
hit rules and legacy atlas for other heroes are unchanged. Prompt:
full-body adult chibi samurai, readable game silhouette, transparent
background, no terrain or text; built-in image generation.

V512: Campaign realm selection becomes an illustrated gallery using
all 25 actual map textures, including the new painted Sakura and Crystal
backdrops. Each large card shows realm number, name, biome subtitle,
wave count and stars or lock status; next available realm accented in
gold. Native portrait/gallery, locks and actual campaign entry tested.

V513: Moonlight Akira now has a genuine separately painted armor outfit,
not merely a tint: navy/silver armor, crescent engravings and cyan accents,
while preserving identity, pose and transparency. Full alpha 384×384
alternate character art is used in locked collection preview, equipped
hero card and actual battle. Earned for six campaign stars as before,
no stats or payment changes. Actual unlock/equip/persist and distinct
pixel data tested. Built-in edit of original Akira asset, prompt:
preserve pose and identity, replace crimson/bronze with moonlight armor.

V514: Original painted Blade Guardian sprite (compact armored helmet,
gold visor, sword and shield) replaces the starter tower's low-resolution
picture consistently in codex, cosmetic preview, deployment tray and
native battlefield. Transparent 384×384 lossless WebP with subtle
attack lunge linked to actual shot effect; no range, placement, cost or
damage changes. Other guardians retain their original atlas art.
Built-in image generation prompt: compact chibi armored guardian,
readable silhouette, no background/terrain/text.

V515: Native Training Hall with five illustrated fixed-kit encounters
and dedicated records, preserving prior quick trial buttons. New Mist
Trial on Eclipse Throne uses Yuki, preplaced Frost Mage/Tide Keeper and
2100 starting gold. Objective win and disperse both Regent shields;
actual reference fight clears 15/15 with both veils stopped, separate
persistent mastery and unchanged campaign.

V516: Original painted Yuki Winter Oracle sprite (silver hair, layered
navy/white robes, crystal staff), transparent 384×384 WebP, consistently
used in hero selection, cosmetic preview and battle including fixed
Storm/Mist/Eclipse trials. Cosmetic visual motion only; Frozen Realm and
all hero stats unchanged. Other unpainted heroes retain atlas art.
Built-in generation prompt: adult chibi ice mage, full-body,
clear silhouette, no scenery or text.

V517: First-wave Shadow enemy gains a fully painted original violet
hooded creature sprite, transparent 320×320 WebP with a shadow and
distance-synced walking bob; freezes naturally when progress stops.
Actual spawned enemy, unchanged path coordinates and original atlas
fallback for all other types tested. Built-in generation prompt:
compact hooded supernatural chibi humanoid with glowing lavender eyes,
no ground, scenery or text.

V518: Native wave scout is now an illustrated monster roster instead
of a text wall. Real queue counts, HP/shields, actual enemy portraits and
implemented counter tips; boss cards use a gold accent. First-wave
Shadow uses the new painted art. Actual first/Mirror Trial queues and
non-spending scout dialog tested.

V519: Actual V510 campaign exporter made a 20-realm / 50-star
fixture with Moonlight hero and Solar guardian. New native restore opens
realm 21 and uses the genuine painted Moonlight outfit with the original
saved skin ID; refuses overwrite and leaves independent training,
Survival and sandbox data unchanged. Exact prior-version fixture and
actual entry tested.

V520: Native sprite milestone. Actual Android test now checks original
painted Akira, Blade Guardian and first spawned Shadow textures in the
installed field, earns no fake real rewards, uses the isolated six-star
fixture to equip Moonlight separately painted armor, takes collection
and actual combat screenshots, then enters Mist Trial with painted Yuki
and its fixed kit. Retains all tested V510 campaign, lifecycle, shop
simulation, skin, Survival, Mirror Trial, terrain and codex checks.
No real ads/payments, no stats changes from skins; exact V510 backup
transfer tested. APK delivery only after real Android and visual proof.

V521: Phase Stalker now gains its one-time 1.4-second veil at 55%
health. Direct guardian targeting skips it while veiled, while hero
skills, existing area effects and burn can still damage it. Native
translucent sprite and lavender countdown, scout tip, actual direct
target selection and expiry tested. Moon Beacon reveal is a subsequent
feature, not claimed here.

V522: Moon Beacon now passively ends Phase Stalker veils within 1.8
tiles, even while its own attack cooldown is active. Reveals are counted
once per foe, multiple Beacons do not stack, and a pale reveal beam
indicates the actual source. Codex and enemy scout include the real
counter. Actual inside/outside, cooling tower and nonrepeat regression.

V523: Moonwatch, sixth native training encounter, in Lunarglass
Observatory. Fixed Ren and preplaced Moon Beacon/Spirit Archer,
1650 starting gold, four Phase Stalkers and tactical goal reveal
at least three. Training Hall scrolls independently as its
illustrated roster grows. Actual reference perfect fight and
separate persistent record; no campaign rewards or mutation.

V524: Astral Moth now receives 30% less direct damage while the
hero is more than 2.4 tiles away. Moving the hero immediately removes
or restores its visible violet veil; periodic burn and existing piercing
hero ability bypass it. Scout forecasts explain the movement counter.
Actual near/far hits, burn tick and normal-enemy comparison tested.

V525: Astral Matriarch has two actual constellation stages at 65% and
30% health. During each 2.6-second charge, moving the hero within
2.4 tiles interrupts it; otherwise two real Astral Moths appear
behind the Matriarch. Visible ring and countdown indicate the
danger and counter, with no repeated threshold. Tests exercise actual
battle step, hero relocation, summoned enemies and two-stage limit.

V526: Astral Trial, seventh native Training Hall encounter in
Aurora Observatory. Fixed Yuki and preplaced Tide Keeper/Spirit
Archer, 2100 starting gold, challenge break both constellations.
Reference fight wins 15/15, actual hero movement interrupts both
charges; independent persisted training record and no campaign
mutation or duplicate records.

V527: Original high-detail Frost Mage sprite (384×384 transparent
WebP; navy hood, silver frost armor, bright crystalline staff).
Same original art in live field, deployment tray, guardian guide
and skin previews; existing guardian tint/ornaments remain visible.
Attack pose movement is visual only; unchanged damage/slow/range.
Generated original illustration, no imported third-party artwork.

V528: Hero movement and skill are explicit, cancelable targeting
modes. Valid road destinations glow teal and cells with real enemies
in the selected area glow violet. Invalid taps retain targeting
without spending gold or cooldown; pressing the active command
cancels. Paused field ignores taps, no accidental deployment.
Reference touch-control tests confirm highlights, valid action and
cancel without changing core battle or field dimensions.

V529: Actual UI campaign export from exact signed V520 source
(7ac15e14dc737e66763e1907f3e08ca92399d014); synthetic save with
22 cleared realms / 55 stars, Moonlight hero and Frostspire guardian.
Fresh native import restores upcoming realm 23 and equipped artwork,
persists the exact campaign, refuses overwrite; training, survival and
test-store records remain separate. No personal save was accessed.

V530: Android native milestone for Phase Stalker/Moon Beacon,
Moonwatch and Astral Trial (seven real training encounters), distance
veil and Astral Matriarch's constellation, original painted Frost Mage,
and direct road/skill targeting with cancel and pause protection.
83 local source smoke tests and exact V520 campaign export fixture;
CI verifies signed independent Godot package, actual installed
Frost Sprite, native Astral Trial, touch movement highlight and
Matriarch render, plus previous skin/shop/offline/input checks.
No production ads or purchases. Emulator results separate from
physical-phone testing; preserve earlier installation.

V531: Native Survival now rotates six fully implemented tactical
bosses, adding the Astral Matriarch at wave 45 after the previous five.
Astral Moths (from wave 31) and Phase Stalkers (from wave 37) enter
the procedural mixed waves. All 200 real queues stay capped with
one boss at most; actual wave-45 boss spawn and interruption, wave-20
Mirror spawn, and real scout counters tested. Not a claimed full
200-wave playthrough.

V532: Chronarch's actual 65/30% phases charge a 2.8-second time
lock. Three distinct guardian damage sources interrupt; repeated
hits from one guardian or unrelated hero damage do not count.
Failed interruptions freeze nearby guardian cooldown/attacks and
auras for 2.2 seconds; distant guardians unaffected. Visible gold
countdown, locked-tower ring and selected HUD, exact scouting tip.
Reference tests cover real hits, failed lock, pause and recovery.

V533: Clockwork Trial, eighth native Training Hall challenge in
Clockwork Bastion. Fixed Sora, preplaced Harmony Harp, Frost Mage
and Rift Hammer, 2300 gold. Target BOSS with multiple distinct
guardians to interrupt both time locks. Reference real wave ends
15/15 with two interrupted locks; independent persistent training
record and no campaign mutation or duplicate record.

V534: Original painted Aurora Observatory landscape (960×768 WebP),
frosted stone plaza with observatory domes, telescopes and an aurora.
Actual field in Astral Trial and realm 13 campaign, plus gallery
and training card share this texture. Route, valid deployment, stats
and movement unchanged. Third painted environment after Sakura and
Crystal. Original generated artwork; no third-party assets.

V535: Original painted Astral Matriarch boss sprite (448×448 alpha,
violet celestial moth queen with golden constellation wings). Same
portrait in Scout and actual boss in field, route-synced floating
motion pauses when frozen and leaves collision/health/spawn data
unchanged. The existing threat countdown, health and radius overlays
remain readable. Original generated art, no external material.

V536: Home progression now reflects real unlocked realms, total
available stars, the next earnable cosmetic by actual star deficit,
and all-cosmetics-unlocked state. Training Hall tally derives
from the same live catalog and saved unique trial clear records,
rather than stale hard-coded counts. No reward rules, purchase or
campaign-save format changes. Confirm fresh/mid/max progress with
actual native home and separate trial journal.

V537: Blade Guardian Ember Gold is an actual different illustrated
384×384 armor set (vermilion flame lamellar plates, gold lion helm
and sun shield), not a simple tint. Earned at the existing three
campaign-star tier; preview works before unlock, equipped costume
persists and is visible in deployment and combat. Other guardians
keep original tint/ornaments. No stat or price changes, no payments.

V538: Native campaign victory/defeat result overlay with earned
stars, actual best/new campaign stars, completed waves, shrine health,
defeated enemies and direct next realm/replay/home controls.
Defeat preserves all prior progress; result never claims new stars
when a save fails. A lower replay score does not reduce existing
stars. Real complete first realm and defeated retry UI tested.

V539: Actual UI campaign export from exact signed V530 source
(97d73d7b959af3789678b8f274a3298abe03609c), synthetic fixture with
24 realms cleared / 60 stars, Moonlight hero and Ember Gold guardian.
Fresh native restore leads to realm 25, displays both distinct
painted costumes, refuses overwrite and persists exact data.
Training, Survival and test-shop records remain independent.
No personal data was accessed.

V540: Signed native Android milestone with Chronarch and Clockwork
Trial (eight independent encounters), Aurora painted terrain,
original painted Astral Matriarch, real Blade Guardian Ember Gold
armor, accurate cosmetic progress and campaign result/retry overlay.
91 local Godot smoke tests and exact V530 backup migration.
Android installed verification includes actual Aurora trial, painted
boss, Ember armor, movement highlights, real unprotected campaign
defeat and retry without changing campaign stars, prior skin/shop
and native lifecycle checks. No production ads or purchases.

V541: Moon Etcher now has a real nonstacking 3.5-second Moon mark
on surviving foes. The next active hero skill hit does +25%
damage and consumes the mark; ordinary hero attacks leave it
intact. Repeat hits refresh, timer expires naturally, visible pale
violet countdown and real codex tip. Opal Ward removal/Opal Spear
pairing remain subsequent features, not claimed in this version.

V542: Opal Spear now deals +50% actual direct damage to etched
foes without spending or refreshing their Moon marks. New ETCHED
priority favors marked targets in range with normal fallback when
none; Opal Spear defaults to it. Distinct marked foes counted once,
visible opal hit effect/codex. Tests cover actual selection, damage,
mark preservation, hero consumption and no duplicate counts.

V543: Opal Manta's ward now reduces active hero skill damage by
60% until Moon Etcher lands a real hit. Etching permanently strips
the ward, applies its normal mark, and counts each distinct removed
ward once. Ordinary hits are not reduced. Visible blue ward ring,
actual scout counter, test for reduced/full/marked damage and
persistent ward removal.

V544: Opal Vanguard, ninth native Training Hall encounter in Opal
Cathedral. Fixed Aiko, Moon Etcher/Opal Spear preplaced, 2200 gold.
Objective: strip four distinct Opal Wards and land bonus hits on
six distinct marked foes. Reference full fight wins 15/15 with
six wards stripped and eight marked foes, separate persistent
record and no campaign mutation or repeat record.

V545: Original painted Spirit Archer (384×384 alpha): silver-haired
spectral ranger, pink embroidered cloak and crescent blossom bow.
Artwork shared by actual deployed unit, tray, codex and skin
previews, with nonmechanical attack motion. Existing armor piercing,
price and range remain unchanged.

V546: Native campaign battle-checkpoint storage and validation base.
Writes only between waves, never active combat, training, Survival
or campaign progress. Keeps exact realm/difficulty/hero/position,
tower formation, levels, paid costs and priority, gold/lives,
completed wave and cooldowns. Atomic separate file with previous
valid backup; strict schema/cell/cost/ID validation, corrupt file
preserved and backup recovery tested. Actual wave clear, save,
reload, start following wave. Home/resume wiring follows separately.

V547: Campaign auto-saves native preparation state on placement,
priority, upgrade, movement and each cleared wave. Home resumes
saved realm and next wave, including after app process restart;
active waves restart from their last saved build phase, never
invented mid-combat state. Starting another campaign battle requires
explicit replace confirmation; cancel keeps it. Training/Survival
leave the separate checkpoint intact, victory/defeat clears it.
Actual cold-scene resume and replacement cancellation tested.

V548: Home's saved-battle card now shows exact upcoming wave,
shrine health, formation size and gold before starting. The saved
checkpoint includes the selected guardian, and any save failure
warning is drawn after the save attempt rather than a stale update.
Clear explicit replacement and Android touch targets for future
cold-process resume verification. Actual saved-card contents and
resume tested; no game economy change.

V549: Exact signed V540 UI campaign export
(e1f56e828e178862deb0b2ad10f12369818f276d), synthetic all 25
completed realms / 63 stars, Moonlight and Ember Gold cosmetics.
Restores into fresh native V549, actual realm 25 replay and both
painted outfits. No phantom battle checkpoint from the earlier
campaign-only format; new preparation checkpoint begins after
actual battle entry. Existing data refuses overwrite and
training/Survival/test-shop remain independent.

V550: Android milestone with Opal Etcher/Spear synergy and Opal
Manta ward, ninth challenge (Opal Vanguard), painted Spirit Archer,
native auto-saved campaign preparation checkpoints and cold-resume,
plus explicit replacement and next-wave formation summary. 99
isolated source smoke tests, exact V540 all-25-realm migration.
Installed CI verifies actual force-stop/resume with exact gold and
formation, confirmed replacement, new skin/terrain and native
defeat/retry with distinct screenshot. Active waves restart from
last saved preparation; no mid-wave reconstruction. No production
ads or real purchases.

V551: A won battle no longer discards the preparation checkpoint
before the campaign save succeeds. If writing campaign stars
fails, last preparation remains available on Home and the result
explains it. A real full first-realm win against a deliberately
unwritable synthetic save path verifies no invented stars and
successful replay of the last wave. Defeat and saved victories
still remove the separate checkpoint.

V552: Original painted Moon District environment (960×768 WebP),
a moonlit lantern courtyard framed by Japanese rooftops. Both
actual realm two battle and its gallery illustration use this
fourth painted map. Existing winding route, deployable tiles and
10 waves stay unchanged. Original generated art.

V553: Native battle HUD now uses four original game pictograms
(wave, coin, shrine and defeated foes), plus live completed-wave
and shrine health meters. Critical shrine meter turns red. The
existing numeric values and 72px command buttons remain intact,
with no gameplay or save changes. Tested actual responsive field
height and live stat updates.

V554: Real campaign guardian progression: 13 starters, six more
at three stars, five at six, five at nine, final four at twelve.
All 33 available in Training/Survival to experiment freely.
Locked cards show exact earnable star thresholds and cannot spend
gold; affordability excludes them. Existing restored formation
grandfathers its guardians for that battle. No currency purchases,
premium-only units or save-format changes. Verified locked placement,
progress unlocks, actual training access and migrated checkpoint.

V555: Cleaner game-first Home gives the hero artwork more space:
one row featuring the newest drill and Mirror Trial, older drills
remain accessible in the full Training Hall. Shows next free
guardian unlock count and remaining stars alongside cosmetics.
Codex rows display actual campaign access and unlock thresholds.
No content removed, no pricing or rewards altered. Actual shortcuts,
archive access and progressive goals tested.

V556: Campaign victory screen now reveals genuinely newly earned
guardian names and cosmetics based on the actual total star change
and successful persistence. First perfect realm unlocks six guardians
and Ember Gold; no duplicated announcement for a repeat score, or
false rewards on a write failure or loss. Actual complete first
realm, reward panel and failed-save regressions.

V557: Original painted Crimson Shrine (960×768 WebP), red maple
courtyard, torii, fox statues and warm dusk. Fifth painted battle
environment and completes dedicated artwork for the first three
campaign realms. Real gallery, campaign and road/destination
unchanged; original generated art.

V558: The native route uses varied beveled stone blocks cut from the
actual path, fine seams and deterministic chips, with softer colors
integrated into painted terrain. No new path cells, changed
placement or modified enemy speeds; original route remains
continuous with direction arrows. All 25 route meshes verified.

V559: Separate native Battle Preparation Backup copy/paste screen
for future app-version transfers, independent of campaign stars.
Restore campaign first, then the prep into an empty checkpoint;
malformed, locked realm or existing checkpoint is rejected without
overwrite. Exact V550 source synthetic campaign (25 cleared/63 stars)
and preparation file (Crimson, Aiko, Etcher/Spear, 0 gold, edited
targeting and hero position) restored via real UI, followed by
actual wave start. V550's prior UI exports only campaign; from
this version keep both backups if transferring a saved formation.

V560: Android milestone with real earnable guardian tiers, improved
home/codex and victory reward announcements, new painted Moon
District/Crimson Shrine and beveled routes, graphic native HUD,
and separate portable battle-preparation backup. 106 isolated source
tests including exact V550 campaign+prep compatibility. Installed
CI verifies newly earned guardian access, actual locked codex,
preparation backup, graphic HUD and painted Crimson in battle,
cold restore and visually distinct retry. No paywalled units or
real ads/payments. Preserve previous test APK.

V561: Rune Leech's real nonstacking aura reduces hero skill
recovery to 60% within 1.6 tiles. Star Weaver multiplies recovery
to 72% when both apply; freezing, Seal Monk silence or movement
out of radius restores normal recovery. Hero movement/attack
timing unchanged. Visible drain beam and battle hint, live
cooldown/scout/counter test.

V562: Rune Watch, tenth native Training Hall encounter, fixed
Yuki/Star Weaver/Spirit Archer in Celestial Archive, 2000 gold.
Actual objectives defeat six Rune Leeches and recover active skill
for five seconds while Weaver-supported and not drained. Reference
full encounter 15/15, six defeated and 10.3s supported recovery;
independent record, no campaign or wallet reward.

V563: Null Scribe now sends an actual 2.2-second cleansing pulse
to nearby nonboss allies within 1.6 tiles, removing Ren/Harmony/
Runic Quill/Moon Etcher damage marks but not burn, chill or shields.
Freeze or Seal Monk silence pauses pulse timing. Real visible
pulse and scout/codex counter; tested near/far, boss immunity,
actual mark removal and silence/freeze interruption.

V564: The Archivist now charges two 3.2-second archive seals at
65/30% HP. Two real normal hero attacks during a charge interrupt;
guardian strikes or active skills do not count. Failure halts only
hero skill recovery for four seconds, normal attacks/movement
remain available. Actual countdown, hero seal ring and scouting.
Test real two hits, failed seal, timed recovery and no third phase.

V565: Archive Trial, eleventh native Training Hall encounter,
fixed Ren at Celestial Archive, Runic Quill/Spirit Archer preset,
2300 gold. Objective interrupt both archive seals by two normal
hero hits; move hero into range, use formation strategy, and
achieve a real 15/15 independent record. Also correct V560 Android
search expectation: query Moon Etcher matches both original tower
and Opal Spear's actual tactic, both correctly locked. Exact
original V560 signed artifact rechecked by immutable artifact ID
17771285990 and SHA-256 of the original ZIP, never a rebuilt
or renamed package. Future V570 release workflow returns to
normal signed build/installed jobs.

V566: Third original painted hero Ren (384×384 transparent),
violet thunder ronin with silver lightning armor and glowing sword.
Actual hero selection, collection preview and live Archive/Moonwatch
trials use the same sprite; attack lunge is purely visual. Ren's
existing skill, damage and targeting unchanged.

V567: Native Survival expands to eight fully implemented tactical
bosses: Chronarch at wave 50, Archivist at 55, alongside the prior
six. Rune Leeches from 41, Null Scribes from 47 and Opal Mantas
from 53 add mix-and-counter decisions. Checks all 200 queues and
actual boss spawns on 20, 45, 50 and 55, no full 200-wave
completion claim.

V568: Original Solar Ascendant Akira costume, ivory/golden
sun armor (384×384 transparent) as a truly distinct outfit.
Normal campaign earns it at the existing 36-star tier. Debug
cosmetic shop's 40-test-token preview now opens a real one-wave
no-reward sandbox battle wearing Solar, without changing campaign,
checkpoints, saved equipment or real ownership. Cancel/failure
still earns zero demo tokens. No genuine ad or purchase integration.

V569: Actual exact V560 source export via both campaign and native
battle-preparation UI (7c4a3fee62ebb28a3c5c94ae1a12aa19fc0553c7).
Synthetic 25 cleared / 63 stars, Solar Akira/Ember guardian and
Moon District prep with Frost/Etcher, 20 G, Boss priority and
hero position (1,1). Fresh native restoration shows both painted
costumes and exact formation in battle, actual wave starts, refuses
overwrite. No user save was accessed.

V570: Signed native Android milestone with Rune Leech, Null Scribe,
Archivist, eleven independent training encounters, original Ren
and Solar Ascendant Akira artwork, eight tactical Survival bosses,
and actual debug-only test-costume arena. 114 isolated source tests
including exact V560 campaign/preparation transfer. Restored full
build+installed workflow, retains corrected Moon Etcher search
expectation. Actual installed checks of sandbox Solar after
voluntary demo rewards, archive Ren, cold preparation restore,
existing paid-nothing progression/skins and tactile defeat/retry.
No real production monetization or ads.

V571: Sandbox rewarded-ad adapter now models a separate verified
earn callback and close callback. Dismissal/failure cannot earn;
wrong, stale and duplicate ticket callbacks cannot award again,
even before dismissal. Existing opt-in sandbox buttons still
simulate these events only; no internet permission, ad SDK or
production IDs added. Earlier Flutter AdMob adapter has debug
sample units and consent but remains separate/unmodified. A future
native test-only Android Gradle plugin must use Google's sample
unit and SDK earned callback, explicit consent, and remain
optional/offline-safe. Technical references:
https://developers.google.com/admob/android/rewarded
https://docs.godotengine.org/en/stable/tutorials/platform/android/android_plugin.html

V572: Full-view native costume inspection from tapping any
thumbnail, including unearned skins. Large artwork and actual
ornament, character name, exact remaining free stars, ownership,
and no-stat-change reminder. Equip only if earned; locked preview
never mutates campaign or selection. Real touch/mouse preview
navigation and saved equip tested.

V573: Native hero skill command now displays the actual equipped
hero portrait and a compact charge/recovery meter along its bottom
edge. Progress tracks real cooldown, changes color during archive
seal or Rune Leech drain, never intercepts touch. Existing 72px
command area, explicit targeting/cancel and field dimensions stay
intact; actual cast and cooldown progress verified.

V574: Native route geometry caches the actual continuous path,
seams and beveled blocks per battle and field dimensions, avoiding
recalculating geometry for every redraw. Rebuilds only when field
size, width or battle changes. Same visuals and game path; all
deterministic geometry and cache invalidation tested.

V575: Original painted Frozen Peaks environment, with icy stone,
snow-covered pines, a mountain shrine and cool lanterns. The sixth
painted realm appears both in the campaign gallery and the actual
battlefield. Route, build pads, hero and wave gameplay remain unchanged.
Built-in image generation: top-down fantasy winter plateau with a
quiet central combat surface and decorative perimeter; no path or UI.

V576: Tactical skill-target heatmap shows the best currently available
multi-enemy targets in gold, with the actual maximum enemy count in
the live hint. Other valid tiles remain purple; empty areas still do
not consume cooldown. Counts follow actual moving foes and the same
2.1-tile skill radius, excluding dead enemies and active cooldowns.
Verified all 80 tile counts against real targets, actual cast and
untouched out-of-range enemy.

V577: Celestial Archive now uses original painted violet and silver
library terrain, with a moonlit astral window, bookshelves and quiet
usable stone floor. This seventh painted realm appears in both
campaign and the fixed Rune Watch/Archive Trial arena. Verified actual
campaign gallery, 26-wave route, Ren fixed kit and first wave.
Built-in image generation: moonlit magical archive, perimeter detail,
uninterrupted central combat surface, no route or UI.

V578: Original painted Archivist boss: floating indigo-and-gold
armored librarian, orbiting tomes and a luminous moon seal. Genuine
448px transparent sprite shared by the scout/codex and actual boss
battle, with progress-driven hovering animation and original tactical
cast indicators unchanged. Tested real Archive Trial spawn and
freeze stopping visual and logical movement. Built-in image generation,
original fantasy boss, transparent background.

V579: Exact V570 source campaign and preparation UI exports tested
as separate synthetic fixtures: 25 cleared realms, 65 stars, Solar
hero/Ember guardian selection, Ren preparing Celestial Archive with
three guardians (Quill, Spirit and Etcher), 335 gold, boss priority
and moved hero. Restored without overwrite, verified updated archive
terrain and real first-wave start while both backups stayed intact.

V580: Signed Android test milestone integrates the seven original
painted realm scenes, painted Archivist, live skill heatmap and
full costume inspection. Exact V570 campaign and preparation
compatibility and all isolated source smoke tests required.
Android acceptance additionally touches full costume inspection,
verifies no campaign change, enters painted Celestial Archive,
waits for the actual Archivist spawn and touches the skill
targeting control. No production ads, transactions or legacy changes.

V581: Ink Shade's native Ink Veil restores its original tactical
role: 40% resistance to guardian direct hits until two successful
normal hero attacks. Hero skills and periodic burn do not count
toward breaking it. The field shows remaining seal hits and a
break effect; wave scouting explains the counter. Added Ink Shade
to Survival from wave 36 on every fourth wave. Actual hits and skill
cast, restored full guardian damage and campaign queue tested.

V582: Cog Revenant's adaptive armor is now native: consecutive direct
hits from the same guardian deal 35% less damage, but a different
guardian immediately restores full damage. This uses real unique
guardian IDs, including area/chain impacts, and a segmented gold
guard indicator. Scout recommends alternating guardians. Adds Cog to
Survival every fourth wave from 32. Tested actual two placed towers.

V583: Ember Gold Akira is now a true alternate original 768px
transparent outfit, with molten obsidian armor, phoenix shoulders
and incandescent katana. It appears as genuine artwork in the
collection, full inspection, equipped hero command and live battle,
rather than tinting the default portrait. The full inspection and
battle no longer obscure this painted Ember outfit with enlarged
pixelated ornaments. Free star unlock and combat stats unchanged.
Built-in image generation, original transparent anime samurai skin.

V584: Existing original costume ornament SVGs now rasterize at 4x
resolution (256px per row) instead of 64px, with exact six-row atlas
coordinates shared across collection, inspection, sandbox and actual
battle. Inspection overlays are slightly translucent for clearer
character art. Six transparent, distinct layers and precise crop
regions verified without changing any cosmetic ownership.

V585: Inkbreaker is a new fixed-kit Ren training challenge in
Celestial Archive. Break at least three Ink Veils using normal
hero attacks, then protect the shrine through the real wave. Starts
with Frost Mage and Runic Quill, 1450 initial gold before their cost;
independent persistent clear/perfect record. The trial is accessible
from the Training Hall without campaign progression requirements.

V586: Inkbreaker is now directly featured on Home. Training Hall
uses compact, touch-sized cards and three filters (All, New/not yet
cleared, Perfect) driven by actual independent mastery records.
Empty categories show an explicit message; switching resets scroll
without changing progression. All existing trials remain accessible,
with the previous Archive placement preserved in the default view.

V587: Sora Wind Dancer now has original painted transparent hero art,
with silver hair, jade scarf and twin crescent fantasy blades.
Fourth painted hero, used in hero selection, cosmetic portraits,
live battle and hero skill command, with visual lunge and character
stats unchanged. Real Clockwork Trial and wave entry verified.
Built-in image generation, original wind-themed anime hero sprite.

V588: Clockwork Bastion receives original painted mechanical
fortress artwork, brass gears, amber clock face and dark stone.
Eighth painted realm in the campaign gallery and actual Clockwork
Trial, keeping the original 24-wave route and Sora fixed kit.
Built-in image generation; quiet central combat surface with
architectural perimeter, no path or UI. Real terrain and wave tested.

V589: Exact V580 source UI exports verified into the updated native
game: synthetic 25 cleared realms, 67 campaign stars, Ember hero
and Frostspire guardian cosmetics, Sora preparing Clockwork Bastion
with Harp/Frost/Rift, 300 gold, boss priority and moved hero.
Separate campaign and preparation restore refuses overwrite; new
painted Sora/Clockwork art appears with no save alteration and a real
wave begins. No old installation or original save is removed.

V590: Native signed Android milestone includes true high-resolution
Ember Akira, fourth painted hero Sora, eighth painted realm Clockwork
Bastion, 12 independent trials including Inkbreaker, tactical Ink
and Cog enemy mechanics, crisp ornaments and record filtering.
Exact V580 campaign/preparation compatibility and all isolated
source tests required. Installed Android accepts actual Ember art,
featured Inkbreaker touch, record filter and painted Sora/Clockwork
battle. Cosmetic test sandbox remains offline and non-monetary.

V591: Hourglass Sprite regains the original native tactical dash:
after a four-second cycle, an 0.8-second warning precedes a 1.1-second
65% movement boost. Slow or freeze prevents or interrupts it, and
Netter does extra damage to a surging Sprite and slows it. The field
shows warning/dash rings and the scout explains the counter. First
stop per distinct enemy is recorded. Survival includes Hourglass
Sprites from wave 34 every fourth wave. Real movement verified.

V592: Hourglass Run adds a fixed Yuki challenge on Clockwork
Bastion: stop four distinct Sprite dashes and defend the shrine.
Starts with Frost Mage and Netter, 1700 gold before kit cost.
The Training Hall exposes the new independent persistent record,
without affecting campaign saves or the existing Clockwork Trial.

V593: Frostspire Monarch now has two original native crystal wards
at 65%/30% HP. Each grants 12% max-HP shielding and a 3.4s warning;
breaking it interrupts the summon, otherwise two Lattice Sentinels
join behind the boss. The shield disappears on release; scout,
live boss HUD and countdown ring explain the counter. Actual
campaign final-wave queue, Prism break and failure escort tested.

V594: Lattice Sentinel now has its actual formation guard: nearby
non-Lattice, non-boss escorts within 1.05 tiles reduce damage to the
Sentinel by 25%, never to the ally. Freezing or separation exposes it;
Glacier Ronin gains its existing 50% chilled bonus against frozen
Sentinels. Live ring and ally link, scout counter, Survival wave45+
rotation, actual damage and freeze interaction tested.

V595: Frostspire Court adds a playable Yuki boss trial with Prism,
Rift and Glacier already deployed and 2350 initial gold. Defeat
the Monarch and break at least one actual crystal ward, while
protecting the shrine. Independent persistent clear/perfect record,
featured Home entry and all Training Hall filters. No campaign
reward or preparation changes.

V596: Frostspire Citadel gets original painted glacial-palace art,
with crystal columns, aurora and an icy combat floor. Ninth painted
realm in both campaign gallery and actual Frostspire Court, preserving
the original 28-wave route and playable fixed Yuki encounter.
Built-in image generation, original tactical winter palace with
quiet central battle surface and no route/UI. Tested real wave-start.

V597: Original painted Frostspire Monarch, a crystal-crowned
armored ice sovereign, appears as a transparent 448px sprite in
scout and battlefield. Visible ward countdown and freeze behavior
remain intact. The implemented Monarch also joins Survival from
wave 59 on each wave ending in nine, without replacing the existing
eight-boss rotation. Actual Frostspire Court and Survival spawn tested.
Built-in image generation, original ice boss on transparent background.

V598: Glacier Ronin has an original painted 384px transparent
guardian sprite, silver-haired ice samurai and frost katana.
The artwork appears in guardian codex/roster and deployed battle
with the existing movement and hit visuals. Tested the actual fixed
Frostspire kit and 50% bonus on a chilled Lattice foe. Unlock costs
and stats remain unchanged. Built-in image generation, original
transparent game sprite.

V599: Exact V590 source UI exports restored separately in the current
native release: synthetic all 25 cleared realms, 69 stars, Solar hero
and Ember guardian cosmetics, Yuki at Frostspire, Prism/Rift/Glacier
formation with 390 gold, boss priority and moved hero. Refuses
overwrite and validates the new painted Glacier/terrain on a real
wave-start; original backups remain intact.

V600: Signed native Android milestone features Frostspire Court,
original painted Frostspire landscape, Monarch and Glacier sprites,
nine tactical Survival bosses, Hourglass Run and actual Lattice and
Hourglass counter mechanics. Fourteen independent trials. Exact V590
campaign/preparation restore verified. Installed acceptance additionally
opens featured Frostspire terrain with deployed Glacier, launches the
wave and verifies actual painted Monarch; checks the 14-trial filter.
No production payments/ads or legacy app changes.

V601: Native enemy encyclopedia accessible from Guardian Codex.
54 actual enemy types (not animation variants), base HP/shields/armor,
shared battle-scout counters, painted portraits and combined search
with Boss/Support filters. No campaign side effects.

V602: Rime Shell now gains a visible six-segment ice guard and
35% damage resistance while slowed or frozen; real Ember Witch or
Phoenix fire melts it, and it reforms if still chilled when burn ends.
Rime enters Survival wave 50 and every fifth wave thereafter. The
shared native scout/codex displays this exact counter.

V603: Rime Dragon now has two real 3-second breath warnings at 65/30%
HP. Burn interrupts the charge; failure grants nearby unburned non-boss
escorts 4 seconds of 25% frost-armor resistance. Visible countdown and
radius, tactical scout/codex guidance and actual guardian fire counter
tested in both outcomes.

V604: Original hand-painted transparent 448px crystalline Rime Dragon
replaces the fallback atlas sprite in live Emberglass campaign, scout
and enemy encyclopedia. Existing movement, hit/freeze visuals and
breath warning remain functional. New image generated specifically
for Shadow Siege; actual spawned boss and alpha texture tested.

V605: Emberglass Court is a fifteenth separate fixed-kit training
trial, with Akira, Ember Witch, Cinder Duelist and Frost Mage.
Defeat the Rime Dragon and interrupt both breath charges with fire.
Native battle goal and local independently persisted perfect record.
Frostspire remains the featured trial while Emberglass art is prepared.

V606: Original painted Emberglass Palace is the tenth native
landscape, with molten-glass gothic perimeter and dark open battle
floor. Reused by the 30-wave campaign realm, training gallery and
new featured Emberglass Court on Home. Frostspire stays in Training
Hall and its independent records remain untouched.

V607: Rime Dragon joins Survival at wave 64 and each later wave
ending in four, without replacing Monarch or earlier boss rotations.
Ten mechanically distinct native Survival bosses, including actual
wave-64 spawn and successful live fire interruption.

V608: Original 384px transparent hand-painted Ember Witch joins the
guardian roster, collection and actual Emberglass Court field. Real
fire hits melt the Rime Shell guard; combat stats and star unlocks
unchanged. Original artwork generated for this native game.

V609: Separate synthetic campaign and preparation exports obtained through
the exact V600 UI (immutable checkout 24e72f2acd9761ccfa10c0243a7c90b6a888de52).
Restores 25 cleared realms/71 stars, Solar hero and Ember guardian,
Akira's Emberglass Flame/Cinder/Frost formation with 460 gold, boss
priority and moved hero. New painted terrain and Ember Witch are
present on actual wave-start. Invalid/overwrite paths preserve data.

V610: Signed native Android milestone with enemy encyclopedia search,
Rime Shell and Rime Dragon tactics, ten painted landscapes and ten
tactical Survival bosses. Fifteen independent fixed-kit challenges,
including new featured Emberglass Court; original Dragon and Ember Witch
art. Exact V600 campaign/preparation export/restore validated. Installed
acceptance checks actual filtered Rime boss codex, Emberglass landscape,
predeployed painted Ember Witch and spawned painted Rime Dragon.
No production ads, payments or legacy app changes.

V610 touch fix (physical user feedback): guardian roster captures finger gestures
before card Buttons, scrolls horizontally, and does not select a card during a
drag. Visible previous/next arrows provide an alternative. Tapping still
selects a guardian. Added source touch event and actual Android swipe acceptance.

V611: Spirit Archer fires a genuine travelling arrow in the native
battle simulation. The visible arrowhead, shaft and fletching follow
a target while it moves, and damage/armor penetration are resolved only
on arrival, with impact effect. No instant laser-like line for this
guardian. The new combat animation pipeline retains target IDs and
isolated source snapshot and clears pending arrows at battle end.

V612: Akira's original/default costume now uses four distinct illustrated
sword animation poses (windup, horizontal slash, follow-through and
recovery), facing the actual target. Normal Akira attacks resolve damage
at the swing impact, not at windup, and render a directional slash.
Moving during windup cancels that attack. Alternate costumes keep their
own art with slash effects until separate matching attack poses are made.
Hero skill, stats and other heroes remain intact.

Exact V610 acceptance retry: original signed APK build passed, but Android
test Python passed integer arguments to subprocess before a swipe occurred.
Retry pins the immutable original artifact 17791960123 and exact digest,
then uses the same test with only adb argument conversion corrected.

V613: Rebuilt the title screen after direct physical-player feedback.
The original large anime key art dominates, Play/Continue is the single
primary action, and only Adventure, Armory and a small Options control
remain. All campaign realms, modes and trials move to Adventure; hero
choice, skins and both codices move to Armory; save transfers move to
Options. Safe resume remains a single tap and no feature is lost.

V614: Spirit Archer has four original bow animation frames (nock,
draw, release, recover), facing the actual target. The arrow launches
at the release frame and only applies damage upon arrival. Guardian
skin tint remains visible over the poses; sold guardians cancel an
unreleased shot. Source tests verify each frame and actual timing.

V615: Immediate player-feedback Android milestone (rather than waiting
until V620). Adventure exposes clear Story/Elite/Nightmare controls
with actual HP/speed/shrine differences; existing saves and campaign
routes remain intact. V610 swipe/arrow navigation, V611 travelling arrows,
V612 four Akira sword poses, V613 simplified title and V614 four Spirit
Archer bow poses are included. Installed acceptance records a real fresh
battle, verifies all eight rendered animation frames and both impact
events, and captures a silent Android screen recording.

V616: First genuine two-entrance native trial, Sakura Crossroads.
Three mixed waves, short upper route and winding lower route sharing one
shrine; alternating real enemy lanes, independent remaining distances,
five blocked deployment tiles and only ten shrine lives. Hero can move
along both roads. Target priority uses distance remaining, boss summons
inherit parent's lane. Campaign maps and existing saves are unchanged.
Reference validation: a real lower-only formation loses on wave 2;
a mixed two-lane formation with reinforcements wins all 3 waves at
10/10 shrine. The record is independent from campaign.

V617: Crossroads now previews exact enemy counts for each entrance in
the illustrated scout cards, and displays live lower/upper threats during
battle. Queue lane assignment resets each wave independently of boss
summons or spawned children, so forecasts remain truthful.

V618: New selectable Siege campaign difficulty (145% enemy HP, 110%
speed, 10 shrine and adjusted starting gold). Sakura Gate and Moon
District each have authored second entrances, short alternate routes and
blocked pads. These variants use a separate difficulty ID and preserve
old Story/Elite/Nightmare active saves and layouts. Deterministic route
restore and blocked-pad validation are tested. Other realms currently
use Siege stat difficulty with their original routes.
Both real 10-wave Siege campaigns are beatable using only earned gold
and base guardians. Reference Sakura cleared 10/10; shorter-route Moon
survived with only 2/10, a materially harder tactical challenge.

V619: Exact V615 UI-exported synthetic progress (73 stars, 25 cleared,
Moon hero/Solar guardians) and separate Moon District Nightmare
preparation: Akira, Spirit/Frost, 33 gold, boss priority and moved
hero. New Siege difficulty cannot change this restored old layout.
Actual resume and wave start verified; invalid backups preserve data.
V615 signed build succeeded but installed harness waited for Collection
and Realms before their newly required parent screens; exact original
artifact retry changes only those two wait labels, preserving digest.

V620: Signed native milestone adds the actual two-entrance Crossroads
trial and new Siege campaign variants in Sakura and Moon District,
per-lane scouting, real left/right guardian swipe, streamlined home,
four-pose melee and archer animations, flying arrows and impact, 16
independent training challenges. Keeps the beautiful original key art,
reframed to include Akira and Yuki on phones. Exact V615 old Nightmare
preparation migration validated. Installed acceptance covers real
swipe, eight actual drawn combat poses/impacts with screen recording,
distinct Siege difficulty, actual blocked pad refusal and two live lanes.
No production ads/payments or legacy app changes.

V621: Adventure features a direct, touch-sized Crossroads card
(two entrances, three waves, ten shrine lives, personal perfect count).
No additional title-screen controls; the drill remains accessible in
Training Hall and never changes campaign progress.

V622: Crimson Shrine has a separate authored northern Siege route,
four blocked pads, and a shared shrine. The original three difficulty
layouts stay unchanged. Full ten-wave reference with earned gold
survives at 3/10 shrine; checkpoint restores the exact alternate route.

V623: Yuki now uses four distinct original illustrated ice-casting
poses (windup, channel, staff release and recovery). The moving ice
crystal launches on release and deals the normal hero damage only on
arrival, with an impact effect; costume tint, skill and normal hit
interactions remain intact.

V624: Every branching field labels its actual entry portals A and B
with gold and blue badges. Scout cards and live campaign/trial HUD use
the same labels and exact counts, regardless of route orientation.
Single-lane maps retain their original presentation.

V625: Frozen Peaks is the fourth authored Siege field. The northeast
entrance joins the winding primary route beyond the ice shelf; four
pads are blocked. The full twelve-wave reference clears with earned
gold and 5/10 shrine, and alternate entry checkpoint restores exactly.

V626: The standard Blade Guardian now visibly winds up, swings, follows
through and recovers with four original illustrated poses. Its melee
hit occurs at the swing impact instead of a beam; timing follows the
actual guardian interval. Selling or time-locking a guardian cancels
an unreleased strike. The distinct Ember costume keeps its own art and
the hit arc until matching painted frames are available.

V627: The combat HUD now hides unavailable upgrade, targeting and sale
controls until an actual guardian is selected. During deployment,
the selected guardian's cost/range and next action are prominent and
hero movement/skill buttons expand. Reserved row heights prevent a
jump in battlefield coordinates when selection changes.

V628: Spirit Forest is the fifth authored Siege layout. The northern
shortcut and long southern route need separate defenses, with four
blocked tiles. Real twelve-wave earned-gold reference survives at
4/10 shrine; earlier difficulty geometries and saved routes remain safe.

V629: Exact V620 UI synthetic export (25 cleared realms, 75 stars,
Yuki Moon and Solar guardian skin) plus Sakura Siege preparation:
31 gold; Spirit, Frost and Blade; boss priority and Yuki at northern
gate route. Restores original dual-path geometry and five blocked
pads, refuses overwrite/invalid backup, then spawns actual foes on both
gates. Added Siege fields do not change the prior Sakura save.

V630: Native Android milestone with five authored dual-route Siege
campaign maps (Sakura, Moon, Crimson, Frozen, Spirit Forest), A/B gate
labels and scout counts, direct Crossroads shortcut, context-sensitive
combat actions, four matching Yuki cast poses with a flying ice shard,
and four distinct Blade Guardian attacks with timed impact. Earlier
Akira/Spirit animations remain. Exact V620 Siege preparation recovered
with original geometry. Installed acceptance now includes Crimson
alternate routes and actual rendered Yuki/Blade frames and impacts in
a second silent gameplay recording.
The two hero actions now retain their exact touch coordinates during
tower selection: a quiet BUILD label takes the context slot when no
tower is selected. The field and controls do not jump.

V631: Real post-armor HP and shield loss now appear as small rising
damage values above enemies (gold HP, blue shield). Hits arriving close
together coalesce and periodic burn ticks are not spammed; overkill is
clamped to the true loss, readouts expire and remain bounded at 48.
Only presentation changes, with no extra damage or save state.

V632: Shadow scouts visibly walk through four original painted gait
frames, slightly larger on phones. Animation follows actual path
distance, so slowed and frozen enemies slow or stop the walk naturally.
Horizontal facing follows either lane, and codex art remains unchanged.

V633: Defeated enemies now leave a short anchored shrinking silhouette
and dissolving colored motes. Only actual kills trigger the effect;
escaped enemies do not. The effect expires while in preparation and is
bounded; it never changes targeting, rewards or save state.

V634: Void Citadel is the sixth branching Siege campaign realm, with
a new northern/eastern route and four locked pads. A real fifteen-wave
earned-gold reference wins at 5/10 using deliberate boss priorities,
hero relocation and timed skill casts. Exact dual-route save tested.

V635: Void Citadel has an original painted 960×768 purple gothic
fortress backdrop with open slate battle floor. Campaign gallery and
live field share the image in both original and Siege layouts.

V636: Spirit Forest gains an original painted 960×768 emerald
woodland with luminous spirit lanterns and clear terrain. All six
authored dual-route Siege realms now have unique original painted maps.
The gallery, campaign and actual two-lane field share the artwork.

V637: Impassable Siege pads become real original painted terrain
obstacles instead of large black X squares: boulders, ice crystals,
roots and obsidian obelisks. Subtle blocked badges preserve legibility;
collision/placement rules remain unchanged on all six layouts.

V638: Neon Harbor becomes the seventh authored Siege realm with an
original painted cyberpunk dock, lower freight route and four blocked
pads. Gallery and battlefield share the art. A genuine 15-wave
earned-gold reference with deliberate boss skill timing survives by
one shrine life; existing campaign layouts and saves remain untouched.

V639: Exact V630 UI synthetic export (25 cleared, 74 stars, Frostspire
Yuki / Ember guardian) and Moon District Siege preparation at 48 gold:
Spirit, Frost and Prism, boss priority, Yuki at southeastern Gate B
(9,7). Restores original 7-tile second route and 4 blocked cells,
rejects locked/invalid overwrite, then spawns actual foes on both gates.

V640: Native signed milestone featuring actual damage readouts,
painted four-frame Shadow walk and defeat dissolve, original Void
Citadel, Spirit Forest, Neon Harbor landscapes, painted terrain
obstacles and seven authored Siege maps. V630 Moon Siege save transfer
verified. Installed acceptance checks real walking frames, actual
damage/defeat effects, visible A/B gates and obstacle graphics and
live authentic Neon Harbor two-lane battle. No monetary transactions,
paid ads or changes to the old application.

V641: Neon Harbor's blocked deployment tiles use a matching original
painted steel cargo and industrial barricade prop instead of forest
rocks. Actual placement rules remain unchanged; all seven Siege themes
are validated for transparent artwork and refused blocked placements.

V642: Frost Mage guardian has four original casting frames and a
moving ice crystal. The normal attack's damage and two-second slowing
trigger on crystal impact, not at windup. Its faster cast cycle keeps
the original attack interval and stats; direct hit mechanics are intact.
The exact Neon Harbor earned-gold reference is replayed with the new
impact timing and survives at 4/10 lives instead of 1/10.

Moon District also requires the hero to guard the lane convergence:
the revised earned-gold reference finishes at 5/10.

V643: Ashen Temple is the eighth authored Siege layout, with a
northern second gate, a winding exposed approach, four new blocked
pads and 5% additional enemy health unique to this Siege realm.
The reference campaign win uses legitimately earned resources and
boss timing, finishing all 15 waves at 4/10. The original Story,
Elite and Nightmare layouts and save compatibility remain unchanged.

V644: Ashen Temple receives its own original painted 960×768
volcanic monastery courtyard, quiet ash-stone terrain and ember-lit
ruins. The realm preview and both actual battle routes use the same
map art with unobstructed tactical overlays.

V645: Jade Labyrinth becomes the ninth authored two-gate Siege
realm. Its lower lane folds through the center and across the
primary road; five obstructed pads demand different tower choices.
The earned-gold reference survives 16 waves at 4/10 with boss
targeting and hero skill timing; the original layout remains intact.

V646: Ember Witch uses four original full-body staff-casting
poses with a moving flame orb and genuine synchronized impact.
Direct damage and existing burning activate on projectile arrival,
rather than merely showing a static hit flash. Existing damage and
burn values, cooldown interval, and direct combat rules are retained.
With the new projectile timing, references for Ashen Temple and Neon
Harbor require proactive cluster skills in addition to boss interrupts:
earned-gold verified replays finish at 10/10 and 5/10 respectively.

V647: Original painted heroes and guardians are 14–19% larger
on interior tiles so their actual attack poses read better on small
phone screens. Their feet keep the same ground anchor; border
sprites retain the existing size to prevent new cropping. Combat
range, placement, collision and economy remain unchanged.

V648: original painted Jade Labyrinth terrain joins the campaign
preview and the actual 16-wave two-gate battle. Mossy jade masonry,
bamboo, ancient bronze fittings and restrained vivid inlays give
the ninth Siege realm its own readable visual identity.

V649: Exact V640 UI export and new restore test with 73 synthetic
campaign stars, Solar Ascendant Akira, Ember guardians and Neon
Harbor Siege preparation at 156 gold. Spirit Archer, Frost Mage,
Prism Scribe (boss priority), Ember Witch and Akira moved to
Gate B are restored without overwrite. Both authentic lanes spawn
after restore; backup identities and cosmetics stay intact.

V650: signed standalone native milestone includes nine authored Siege
layouts, painted Ashen Temple and Jade Labyrinth, four-pose Frost Mage
and Ember Witch casting, actual ice and fire projectile impacts,
larger interior painted units and exact V640 campaign/preparation
transfer. A separate exact V640 two-caster preparation is restored
on Android and records real gameplay showing both four-frame attacks,
not synthetic mid-wave state. Every prior native acceptance check
continues; Jade Labyrinth is the new live two-gate scenario.

V651: siege preparation snapshots now mark their layout explicitly.
A historical unmarked preparation with a guardian legally placed
before a later dual-route expansion is restored on its original
single-route geometry rather than being discarded or moving the
guardian. New explicit dual-route snapshots never relax blocked
or road placement checks; compatible old exports remain unchanged.

V652: Crystal Abyss becomes the tenth authored Siege realm.
Its second gate begins below the primary route, crosses the
central lane and bends toward the shrine from the north.
Five crystal obstacles create actual deployment constraints.
The 16-wave reference uses earned gold, boss targeting and
cluster skills to survive at 6/10; earlier explicit single-route
preparations remain on their original geometry.

V653: Crystal Abyss gains genuine tactical terrain. Two teal
crystal focus pads grant +15% guardian range; two red unstable
pads reduce it 20%. Actual target selection, selected range rings
and HUD all use the modifier; effects reconstruct from the
layout on restore and do not affect other modes or legacy layouts.
With the new terrain multipliers, the same earned-gold reference survives at 7/10.

V654: Prism Scribe now has original painted ivory-and-teal art
with a distinct floating prism and spellbook, visible in guardian
cards, collection/codex and actual field combat. Its existing
shield-breaking mechanics and cosmetic rules remain unchanged.

V655: Prism Scribe's illustrated pose now tracks the actual
attack cycle. It prepares during the last 0.22s of cooldown,
emits a directional teal beam at the existing immediate
shield-breaking hit, then recovers. Four original poses appear
without changing attack rate, damage, shield multiplier or targeting.

V656: Scarlet Skyline becomes the eleventh authored dual-gate
Siege map. A winding lower rooftop route crosses the main road,
and five cargo barriers restrict placements. The 18-wave earned
gold reference survives at 4/10 using deliberate cluster skills
and boss targeting; earlier single-lane saves retain their geometry.

V657: Original Scarlet Skyline art brings a crimson twilight
city rooftop into the realm gallery and the real 18-wave
dual-gate map, with quiet slate paving and genuine cargo obstacles.

V658: The player's explicitly chosen campaign difficulty and hero
persist locally across app restarts. Siege and the selected hero
appear on the existing dominant Play action, without adding first
page clutter. Independent preferences do not modify campaign stars,
cosmetic backups, training or saved battle preparation.

V659: Exact V650 UI export confirms 72 synthetic stars, Moon Yuki
and Lotus guardians, Jade Siege formation (Spirit/Frost/Prism
boss priority/Ember, 237 gold, Gate B hero) and real two-lane
restart. A separate V650 Crystal preparation with two towers
previously legal on the old single route restores at 568 gold
without relocation; original geometry and no terrain modifiers
are retained despite the new authored two-lane layout.

V660: Signed native milestone with eleven authored Siege layouts,
Crystal tactical range terrain, actual animated Prism beam,
Scarlet Skyline art, persistent campaign preference and strict
legacy preparation preservation. Android acceptance checks
actual cold-restart Siege selection, Scarlet dual-gate combat,
the exact previous Prism preparation and real attack frames,
plus a genuine Crystal focus-pad touch placement and range HUD.
Compact milestone evidence is uploaded separately from full
historical regression evidence to keep it practical to inspect.

V661: Eclipse Throne is the twelfth authored Siege realm: twenty
waves, a winding lower gate, five obsidian obstacles and 5%
extra local Siege health. Earned-gold victory finishes at 6/10
with cluster skills and boss targeting. Existing prior explicitly
single-route preparations continue without geometry or stat changes.

V662: Eclipse Throne waves 4+ rotate concentrated assaults,
sending two enemies through the emphasized gate for every one
through the other. The emphasized gate switches each wave;
the Scout title and per-enemy counts expose the exact lane
assignment from the very same planner used by real spawning.
First three waves and all other layouts retain their prior routing.

V663: Original painted Eclipse Throne courtyard, black marble
arches and a visible lunar eclipse give the campaign preview
and actual 20-wave siege battlefield a distinct atmosphere.

V664: Ren now uses four original directional violet-katana poses,
preparing during the last 0.22 seconds of his normal attack
cooldown, sweeping at the real damage event and recovering.
His original attack timing, Archivist interruption and Ink Veil
rules remain intact; the actual impact draws a distinct violet arc.

V665: Siege HUD now forecasts the exact next wave's Gate A/B
counts, while the live header distinguishes enemies on the field
from remaining queued arrivals. The more heavily targeted gate
gets a visible gold ring. Forecast and live reserve are calculated
from actual queue and the same route planner, including rotating
Eclipse assaults, rather than approximate labels.

V666: Aurora Observatory becomes the thirteenth authored Siege
realm. An intricate lower entrance intersects the long primary
route, five crystal barriers restrict tactical placement and
the region has +40% enemy health (shown in Scout). The actual
22-wave reference uses earned gold and skill timing to finish
at 3/10; the old single-route mode remains unchanged.

V667: The armored Oni gains four original painted heavy walk
poses, direction-aware route movement, frozen gait lock and
matching native Scout/Codex portrait. Its 38% armor, bounty,
health and actual movement mechanics remain exactly the same.
The real defeat dissolve also uses its new body art.

V668: Clockwork Bastion becomes the fourteenth authored Siege
realm. Its northern mechanism corridor is shorter than the
main road, and five industrial obstacles restrict positions.
Regional health +20% is shown in Scout; earned gold and tactical
skills survive 24 waves at 6/10. Explicit legacy single routes
resume on their original geometry and health.

V669: Exact V660 native UI export restores 71 synthetic campaign
stars, Ember Ren/Solar guardians and Crystal Siege marked dual,
278 gold, Spirit/Frost/Prism (boss priority)/Ember Witch on both
positive and negative terrain pads, Ren at Gate B. Actual range
multipliers, costumes, route and both live lanes survive without
overwriting existing state.

V670: signed native milestone with fourteen authored Siege realms,
twenty-four-wave Clockwork Bastion, Eclipse rotating pressure,
precise gate forecasts, Ren's genuine katana attack and original
Oni walk cycle. Exact V660 Crystal terrain transfer and a separate
V660 preparation after two earned waves validate the previous
saves; installed Android records real wave three with all Ren
strike and Oni gait frames. Legacy game and transactions unchanged.

V671: Celestial Archive becomes the fifteenth authored Siege
realm with two winding gates, five blocked pads, alternating
assaults from wave four and +5% regional health. The genuine
26-wave earned-gold reference barely survives 2/10 using
Nova/Tide crowd control, Star Weaver support, Prism and Seal
Monk support targeting, and boss-priority Spirit Archers.

V672: Frostspire Citadel is the sixteenth authored Siege realm.
A northern gate winds through the main corridor toward the
shrine, five ice barriers constrain deployment, and regional
health rises 15%. The real earned-gold 28-wave reference
defeats Frostspire Monarch at 8/10 shrine with deliberate
hero and guardian tactics. Story and older single saves unchanged.

V673: Frostspire Citadel includes two warm amber pads that
reduce the actual guardian attack interval by 10%, and two
frozen blue pads that increase it by 25%. The field labels,
selected cooldown HUD and scouting explanation match the
real combat interval; saved dual layouts reconstruct modifiers
while prior single routes and other modes remain unchanged.
The new terrain demands relocating Spirit and Prism away from frozen pads; the earned-gold reference narrowly wins at 1/10 with the Monarch defeated.

V674: Shield Sentinel becomes a distinct original painted
jade-armored monster with four real walking poses, direction
and freeze-linked gait, actual defeat art and matching Scout
portrait. Its armor dims only when its actual shield is depleted;
real shield health, rewards and stats remain unchanged.

V675: A real shield depletion now produces a distinct crystalline
shatter burst and six animated shards at the actual enemy position.
Partial shield damage and shield-bypassing hits never trigger it;
a genuinely recharged shield can break again. No damage, reward or
cooldown changes, only the bounded combat presentation.

V676: Ember Gold Akira now has four original costume-specific
directional sword attack frames. The special armor and phoenix
ornament remain visible through the entire real sword hit
cycle, rather than reverting to the idle image. The original
Ember portrait returns in idle; gameplay effects and stats are
identical to the default costume, with no real purchase activity.

V677: Emberglass Palace is the seventeenth authored Siege realm.
A short northern pressure route and six obsidian obstacles
force early coverage and careful concentration near the shrine.
The real earned-gold 30-wave reference wins at 3/10 and
defeats Rime Dragon through actual skill and support targeting.
No global difficulty or saved single-route changes.

V678: Emberglass Siege roads now have two orange lava tiles
that increase actual enemy movement 25%, and two blue cooling
tiles that reduce movement 15%. Both are visibly labeled on
the roads and explained in Scout. Freeze still stops movement;
ordinary modes, preserved older single routes and all other
maps remain unchanged.
The earned-gold reference with the new road terrain defeats Rime Dragon at 5/10.

V679: Exact V670 UI exports restore 70 synthetic stars,
Ember Gold Akira/Moon guardians and marked dual Clockwork
Bastion formation at 507 gold (Spirit, Frost, boss-priority
Prism, Ember Witch, Akira at Gate B). Regional health, route,
cosmetics and both actual live entrances remain intact after
restore; existing progress and formations are never overwritten.

V680: signed native milestone with seventeen authored Siege
layouts, challenge terrain for actual tower cooldown and enemy
movement, Sentinel walk and shield-break presentation, plus
real costume-specific Ember Gold sword animation. Installed
Android acceptance restores exact V670 earned-wave saves,
records the new animated costume and armored Sentinel in
genuine wave five, checks visual Frostspire warm-pad cooldown
and Emberglass lava/cooling movement, and preserves prior
tactile regression tests. Compact new evidence is separate
from the full earlier regression archive.

V681: Prismforge Bastion is the eighteenth authored Siege realm.
Its second gate crosses the primary lane, six crystal barriers
limit placement, alternating assaults start at wave four and
regional health rises 10%. The genuine 32-wave earned-gold
reference barely survives at 1/10 using support targeting,
crowd control and hero timing; prior layouts remain intact.

V682: Original painted Prismforge Bastion art adds a crystal
foundry and quiet green-gray tactical paving to the campaign
gallery and the real 32-wave dual-gate battlefield.

V683: Prismforge gains two teal prism focus pads (+20% actual
shield damage) and two violet interference pads (-20% shield
damage). These affect only damage absorbed by real shields,
not ordinary unshielded HP; selected HUD and Scout communicate
the effect. Legacy single layouts and other modes are unchanged;
real terrain is reconstructed on restore.
Relocating the Nova area guardians out of the interference pads yields an earned-gold 32-wave win at 3/10.

V684: Dawnwatch Keep becomes the nineteenth authored Siege
realm. Its northern gate is markedly shorter than the main path,
six barriers remove convenient deployment pads, and enemy
regional health rises 18%. The legitimate 34-wave replay with
earned gold, support/area towers and correctly timed skills
wins at 4/10. Prior single saves retain their original layout.

V680 exact Android recheck: the prior run rendered Clockwork Trial
with correct terrain 13, but the acceptance check mistakenly expected
Emberglass terrain 16. Correct only that assertion; preserve the
original immutable signed V680 artifact and verify its ZIP and APK
SHA-256 before rerunning the entire Android acceptance.

V685: A warm sunrise sandstone fortress is the original painted
Dawnwatch Keep battlefield and campaign preview. The new scene
preserves a clear central play area for the real 34-wave siege.

V686: Lunarglass Observatory is the twentieth authored Siege
realm. Its second gate enters from the northeastern corner,
opposite the main gate; six crystal constraints and rotating
pressure force repositioned defenders. The earned-gold
36-wave reference narrowly survives at 2/10 with support,
area control, boss targeting and actual hero skill timing.

V687: Original Lunarglass Observatory art adds a silver lunar
courtyard, glass arches, astronomical instruments and cold moonlight
to the campaign gallery and authentic 36-wave Siege battlefield.

V688: Briar Crown Garden is the twenty-first authored Siege map,
with 38 waves, a winding southern gate, six root obstacles and
+20% regional enemy health. Earned-gold victory uses deliberate
late-wave reinforcement purchases, upgrades and tactical skills
to survive at 6/10; no changes to old single-layout preparations.

V689: Exact V680 native UI exports restore 69 synthetic stars,
animated Ember Gold Akira/Frostspire guardians and Emberglass
dual Siege formation, 663 gold, Spirit/Frost/boss-priority
Prism/Nova and Gate B hero. Both genuine path-speed modifiers
and both authentic live spawn lanes survive; corrupt replacement
and existing progress are preserved.

V690: signed native milestone completes 21 authored Siege realms
and adds original painted Briar Crown Garden as the final new
battlefield of this batch, with 38 waves, six real root constraints
and a winding southern gate. The Android suite retains all prior
acceptance, corrects V680's Clockwork terrain check, then verifies
actual Prismforge shield-pad effects and Briar dual-gate combat.

V691: Abyssal Harbor becomes the twenty-second authored Siege
realm. Its northeastern gate winds toward the harbor shrine,
six cargo barriers limit deployment, rotating gate assaults
begin from wave four and health increases 15% regionally.
A genuine 40-wave earned victory finishes at 8/10 with support
targeting, late reinforcements and regular hero skills.

V692: Abyssal Harbor Siege uses a strategic maximum of eighteen
deployed guardians. The deployment panel and Scout communicate
the current formation limit, an over-cap placement spends
nothing, and selling a tower makes a slot available. Checkpoint
validation enforces the same rule. Earlier single-layout and
all other modes retain their previous capacity.

V693: original painted Abyssal Harbor terrain, wet dockstone and luminous
coral framing the actual forty-wave dual-route battle. The same asset
appears in the unlocked realm card and the live combat field; no map
geometry or difficulty has been changed.

V694: Coral Sanctum is the twenty-third authored Siege map: 42 waves,
new southern entrance, six blocked pads, alternating lane pressure,
regional +18% HP, and actual currents (+20% enemy speed) and sheltered
reef (-10%). Field labels show the actual terrain percentage. A full
earned-gold strategy clears with 5/10 shrine health, no injected funds.

V695: an original illustrated Coral Sanctum with pink sea fans,
submerged ivory ruins and pearl-lit edges. The unlocked realm card and
actual 42-wave Siege field share the terrain; live road art, six
obstacles and current indicators remain independent and readable.

V696: Sakura Gate high-definition visual redesign, original newly
generated 1402x1122 artwork, not merely an enlargement of the old
960x768 terrain. In-game compressed 1920x1536 texture (four times the
previous pixel count), 3840x3072 width-4K artist master upscaled from
the new source, explicitly not native generated 4K. The master lives
under art_masters (ignored by the game importer). Identical route,
placement and campaign geometry.

V697: Akira default red/black samurai armor completely redrawn in
a more mature, detailed premium anime style, with consistent ready,
wind-up, slash and recovery poses. Native 1312x1199 transparent original
sheet separated into four 768x768 alpha textures with shared scale and
feet baseline; 3840x3840 hero and 4096-wide sheet upscaled reference
masters (not independently generated 4K detail). Same real target-timed
normal sword attack and damage, skins and statistics unchanged.

V698: new 1024x1024 original painted weathered stone path texture,
mapped continuously across the native primary and alternate route
polygons and rounded corners. Distinct warm/cool lane tints, subtle
trim and directional signs; no flat opaque block tiles. Geometry,
collision, gate badges and placement legality preserved.

V699: cinematic effects are synchronized with real combat events: 
layered crescent sword ribbon and spark burst, distinct fiery Akira,
crystalline Yuki and lightning Ren hero skill patterns, plus arrow,
fire and frost projectile impacts. Genuine successful casts carry
hero-specific metadata, no effects are created on empty casts.
Detailed rendering limited to sixteen events per frame with existing
fallback for crowded battles; no gameplay/stat changes.

V700: signed Android milestone for the first quality-first visual
upgrade: redrawn Sakura field, mature detailed Akira animated poses,
painted primary and secondary paths, real cinematic sword/projectile
impacts and hero spell rendering. Exact source/installed APK tests
include a tactile live Dragon Slash successful cast and Android FPS/
static-memory instrumentation; 4K art masters excluded from mobile APK.

Exact V690 campaign and preparation exported from the prior native
UI: 72 stars, Prismforge Siege, 940 gold, 3 guardians, default Akira
and Frostspire guardians. Restored without overwrite and actual dual
wave started; HD Akira renders while saved shield terrain is preserved.

V701: second high-definition redesign, Moon District. New original
1402x1122 celestial-city artwork, rendered 1920x1536 on mobile with
3840x3072 upscaled master kept separately. Moon District gallery,
campaign and tactical topology preserved; previous save unchanged.

V702: game-oriented illustrated guardian draft cards: much larger
86px portrait instead of 48px, left aligned with damage/control/support
role label, integer gold price, role-specific frame and gold selection.
Locked and unaffordable states remain legible; actual horizontal touch
swipe and roster filtering are unchanged. Battlefield retains its space.

V703: Crimson Shrine gains its newly painted premium red-maple and
volcanic-stone sanctuary courtyard, source 1402x1122, runtime
1920x1536, 3840x3072 upscaled master. The authentic single and
dual paths, blockers and battle placement remain unchanged.

V704: one-shot static terrain compositing on graphical clients: the
background, illustrated roads, build grid, fixed blockers and terrain
modifiers render in an offscreen SubViewport only when phase/size/map
changes. Dynamic attack art, units, selection and shrine health stay
independent. Headless direct rendering remains available. Android
measurement at the next signed milestone will verify actual gains; no
physical-phone FPS claim.

V705: combat HUD repaint cadence is decoupled from simulation ticks.
Gold/lives/kills/phase/ready-state changes and user commands update
immediately; unchanged wave HUD refreshes at most every 0.12 simulation
seconds, avoiding repeated text/layout updates for every enemy movement.
No slowdown or alteration of combat timing.

V706: original illustrated violet rune gate and floating turquoise
crystal shrine replace generic vector symbols. 768px alpha game
textures and 3840px upscaled reference masters. One physical shrine
rendered on dual lanes; authentic health arc, red low-health state,
pulsing entry accent and A/B lane badges remain visible.

V707: make the actual interior hero silhouette 25% larger than
the preceding battle art presentation and illustrated guardians 9%
larger, both grounded at the same feet/world anchor, edge-safe
original extents retained. Gold hero footing makes the player
character easy to identify. Same tile, target and placement cost.

V708: event-driven battlefield redraws while idle or paused. Live
simulation elapsed time and effect clocks drive animation, build
placements, selection, phase and resizing still queue immediate
redraws. Frozen frames no longer ask the renderer to recreate the
same units and effects every idle tick. FPS logging only samples
changing battle frames.

V709: Frozen Peaks high-detail alpine sanctuary, original 1402x1122
source, native runtime 1920x1536 texture and 3840x3072 upscaled
reference master. Campaign gallery, road geometry and deployed
guardian legality remain the same.

V710: quality-first milestone with new Moon/Crimson/Frozen HD artwork,
large role-aware guardian cards, larger hero, original portal/shrine,
static field compositing and throttled HUD and idle redraws. Exact V700
UI backup restores 72 stars, 136 gold, three guardians, Frostspire
cosmetics, Akira at Gate B in Frozen Peaks Siege. Installed test
requires one-shot terrain cache and actual dual lane spawn, cinematic
cast and FPS/static-memory sample before claiming Android results.

V711: Yuki's snow mage identity redrawn in mature, detailed robes and
sapphire staff. New 1217x1293 transparent original animation sheet,
four separately isolated and baseline-aligned 768px game frames,
3840px character and 4096px upscaled sheet masters outside APK.
Actual moving ice crystal and damage-on-arrival timing unchanged.

V712: original illustrated gold-filigree dark metal battle frame,
480x160 optimized nine-slice texture. Native HUD stats and contextual
combat controls use ornate frame with untouched labels, health/cooldown
meters and touch areas. Start Wave retains its distinct gold emphasis.
No menu functions removed.

V713: Spirit Forest original premium jade-moss and spirit-lantern
environment, source 1402x1122, 1920x1536 game texture and
3840x3072 upscaled reference master. Actual route, guardian pads and
campaign unlocks are unchanged.

V714: optional Options > Visual Effects preference: Cinematic default
or Balanced reducing decorative particles, ribbon segments and
concurrent deluxe effects. Both preserve HD terrain, hero frames,
spell silhouettes and exact gameplay. Saved with adventure prefs;
old/missing/malformed values safely default to Cinematic.

V715: Void Citadel gains a newly painted high-detail amethyst and
obsidian fortress environment. Original 1402x1122 image, 1920x1536
mobile texture, width-4K upscaled 3840x3072 art master. Authentic
route layout, terrain and campaign remain intact.

V716: genuine successful Akira Dragon Slash additionally renders
a newly painted golden serpentine spirit-fire ribbon, rotating and
expanding from the exact spell target with fade as the real combat
event expires. Transparent center preserves enemies and terrain.
768px runtime texture and 3840px upscaled art master. Balanced
mode keeps the painted silhouette; no change to range/damage.

V717: Yuki Frozen Realm additionally displays its original detailed
crystalline snowflake mandala, expanding and rotating counterclockwise
from the actual successful skill target. Transparent center preserves
combat visibility, 768px game texture and 3840px upscaled master. Real
freeze and shatter damage mechanics, skill cooldown and radius unchanged.

V718: Ren Stormfall now renders an original gold-violet electric
spiral texture, rapid rotating expansion at its real cast target,
transparent central opening, 768px mobile art and 3840px upscaled
master. Shield-piercing damage and real storm mark remain intact.

V719: original HD Neon Harbor cyber-fantasy dock with teal, rose
and wet slate reflections. 1920x1536 runtime texture and 3840x3072
upscaled master sourced from newly generated detailed art. Genuine
dual gates, cargo blockers, campaign card and wave start preserved.

V720: premium art milestone with redrawn Yuki, ornate native HUD,
three additional high-definition worlds, optional Balanced effects,
and original painted Dragon Slash, Frozen Realm and Stormfall. Exact
V710 UI campaign/preparation restored: 72 stars, Yuki Moonlight,
Frostspire guardians, 3 towers, 291 gold, Neon Harbor Siege with
true Gate B positioning and live dual lanes. Android acceptance
requires each actual tactile spell cast, real HD terrain/cache and
prior save, video and FPS samples; no production payments or ads.

V721: original remastered Ashen Temple, detailed basalt temple architecture
and charcoal volcanic courtyard. New 1920x1536 game texture and 3840x3072
upscaled reference master, unchanged deployment and authentic dual road.

V722: the common Shadow enemy has been completely repainted with
detailed violet hood, crystal armour and four authentic walk poses,
640px transparent mobile sprites from a new 1263x1246 original sheet.
Separate 3840/4096 upscaled masters. Same enemy speed, hitbox, freeze,
route facing and kill logic.

Exact V720 Android retest: original signed artifact preserved; Akira/Yuki
painted spells passed, but original Ren scenario one-shot all scouts
before the touch cast. The recheck moves Ren to the real far road tile
using measured touchscreen coordinates, then casts on live enemies.
No gameplay code or V720 APK binary is changed for this recheck.


V723: redesigned Jade Labyrinth, luminous jade pavilion and carved
verdant stone environment. Detailed 1920x1536 game texture, 3840x3072
upscaled art master; genuine campaign and dual Siege path preserved.

V724: armored Oni has a newly painted high-detail copper-trimmed armor
and four true walking poses. 640px mobile frames from the new 1217x1293
transparent source, 3840px character and 4096px sheet upscaled masters.
Actual armor, movement, freeze and codex identity are unchanged.

V725: Crystal Abyss has a new original jewel-toned geode courtyard,
1920x1536 mobile art and 3840x3072 upscaled reference master.
Original map and legitimate crystal focus/interference remain intact.

V726: original new detailed mossy bronze-and-jade Sentinel crystal ward
construct. Four 640px authentic walk poses, 3840/4096 upscaled art
masters, real shield exhaustion, freeze, route and stats preserved.

V727: Sentinel truly loses its painted crystal ward when its real
shield reaches zero. Four original unwarded walking poses align to
the same body and foot anchor as warded art; freeze and neutral codex
portrait remain unchanged. 640px mobile frames + 4096-wide upscaled
reference master; no real combat mechanism or shield values changed.

V728: remastered Scarlet Skyline rooftop sanctuary, red-and-gold
architectural detail and dark slate courtyard. 1920x1536 texture
and 3840x3072 upscaled master; both original roads and blockers intact.

V729: original premium full-figure Void Lord ceremonial monarch
illustration, 896px alpha game art and 3840px upscaled master. True
spawn, codex and defeat silhouette share it; large interior boss
visual and edge-safe extent, route-synced movement and existing
Eclipse Ward charge and HP mechanics untouched.

V730: complete premium enemy-art milestone with remastered Shadow,
Oni and Sentinel 640px walk sprites; genuine unwarded Sentinel
texture after shield is depleted, original painted Void Lord boss.
Three more worlds redrawn in HD, 4K upscaled masters excluded from
mobile. Exact V720 UI Scarlet Skyline transfer, 72 stars 453 gold
Yuki with Ember guardians, actual two gate wave. New Android
acceptance includes real shield-loss and real Void Lord spawn.

V731: the Eclipse Throne gets a completely new premium dark-gold lunar
ceremonial courtyard, 1920x1536 mobile art and 3840x3072 upscaled
reference master. Genuine path, blockers and alternating lane pressure intact.

V732: the first deployable Blade Guardian gets a completely redrawn
mature armored sentinel with detailed gold and scarlet trim, original
1312x1199 alpha sheet and four 768px combat poses, width-4K upscaled
character and sheet masters. Actual hit timing, cost and custom Ember
outfit remain unchanged.

V733: original remastered Aurora Observatory nocturnal celestial plaza.
1920x1536 mobile field texture, 3840x3072 upscaled artist master.
Genuine campaign, Astral Trial geometry and boss mechanics unchanged.

V734: Frost Mage guardian redrawn as mature detailed hooded caster with
embroidered navy/silver robes and sapphire staff. Four 768px authentic
cast poses, 3840/4096 upscaled art masters; true frost projectile and
slow only on actual arrival, same cost and role.

V735: remastered Clockwork Bastion with detailed brass machinery,
copper and carved stone. 1920x1536 mobile terrain and 3840x3072
upscaled reference master. Authentic Clockwork Trial, campaign roads
and time-lock mechanics unchanged.

### V736 — Painted frost projectile
Original detailed icy comet texture (768px game asset, 3840px upscaled art master). Frost Mage and Yuki’s actual moving projectiles use direction-aligned art; hits, damage, chill and timing remain unchanged.

### V737 — Painted fire comet
The real Flame Mage projectile now uses a directional hand-painted comet and gold-hot core (768px game texture, 3840px upscaled art master), without changing targeting, timing, burn or damage.

Exact V730 signed artifact recheck is separate from V737 source: prior installed suite stopped on training-list scroll; direct real scrollbar touch and final imported Scarlet checks are independently re-attempted.

### V738 — Celestial Archive remastered
Original high-detail library courtyard in 1920x1536 optimized game texture and 3840x3072 upscaled master (generated source 1402x1122); route, pads and Archive Trial mechanics remain unchanged.

### V739 — Painted sword impact
Real melee hit effects now use an original high-detail directional painted flame crescent (768px alpha texture, 3840px upscaled art master), replacing many individually drawn polygons for premium attacks; impacts remain strictly synchronized to the attack and budgeted.

### V740 — Premium combat artwork milestone
Exact V730 campaign and separate three-tower Eclipse Throne preparation exported through the previous UI (75 stars, moon guardian cosmetics, Akira, 527 gold). Imports validate before replacing data and confirm the new HD map and painted combat assets on genuine battle start. Android validation checks actual painted projectile and melee effects and dual-lane restoration.

Training Hall now owns vertical touch drags (no accidental open of a trial while scrolling); tested scrolling and actual Eclipse selection, with the same explicit touch technique as the horizontal tower roster.

### V741 — Frostspire Citadel remastered
Original detailed glacial citadel texture (1920x1536 in-game, 3840x3072 upscaled master from 1402x1122 source). The Frostspire routes, warm pads and training mechanics remain unchanged.

### V742 — Ember Witch remastered
Detailed original Ember Witch with four consistent full-character cast poses, 768x768 alpha textures and upscaled 4K art masters. Actual timed cast and burning projectile behavior remain unchanged.

### V743 — Emberglass Palace remastered
Original detailed volcanic obsidian court, 1920x1536 optimized runtime texture and 3840x3072 upscaled reference master (source 1402x1122), preserved paths and real road-speed modifiers.

### V744 — Shaman enemy remastered
Original four-frame animated goblin healer with detailed ritual mask and glowing staff, 640px alpha game textures and upscaled 4K masters. Route-synchronized walking, frozen pose, codex portrait and defeat art use the same character, actual healing unchanged.

### V745 — Painted healing spell
A genuine healing pulse now receives an original emerald runic spell effect (768px alpha and 3840px upscaled master). Rendered only for a real existing heal event, scaled to its actual radius, fades and stays within the effects budget; no simulation changes.

### V746 — Prismforge Bastion remastered
Original iron-and-crystal forge courtyard in 1920x1536 optimized runtime texture and 3840x3072 upscaled master (1402x1122 generated source). Preserved tactical route, prism shield pads and all existing mechanics.

### V747 — Painted archer projectile
The actual arrow flight now uses a gold-and-violet fletched shaft and visible arrowhead, 768x256 transparent texture and 3840px upscaled reference. The effect follows the genuine projectile target and flight duration, preserving damage timing.

### V748 — Dawnwatch Keep remastered
Original golden dawn citadel detailed 1920x1536 game terrain and 3840x3072 upscaled reference master from 1402x1122 source. Preserved dual-path campaign geometry and 34-wave challenge.

### V749 — Spirit Archer remastered
Original detailed Spirit Archer, 768px alpha idle and four bow-draw/release poses with matching art masters upscaled to 3840px. On release the real painted projectile moves toward the live target; armor piercing and impact timing unchanged.

### V750 — Premium combat milestone
Exact V740 source UI campaign and independent Dawnwatch Siege preparation export (75 stars, Ren moon, lotus guardians, three towers, 1010 gold and move to second lane) re-imported safely. Real Crossroads trial test spawns an actual Shaman and triggers genuine healing with legal Frost placement, proving all four painted gait frames and the new healing effect without injected damage or enemies. Android verification also checks genuine painted archery projectile and remastered terrain.

### V751 — Combat clock independent of rendering cadence
The native battle advances at a bounded fixed 30 Hz using monotonic elapsed time rather than the engine's capped render delta. At 4–6 FPS normal elapsed time still advances combat; pauses, background transitions, replaced battles and wave boundaries discard pending debt. A stall longer than 250 ms is deliberately capped to avoid unbounded catch-up. Regression checks compare the genuine first-wave Dragon Slash and resulting battle state at 60/6/4 FPS, 3× speed, pause/resume and wave completion. This is not a physical phone FPS guarantee.

Reproducible headless diagnostic (without video recording): `godot --headless --path shadow-siege-native --script res://tests/clock_pacing_benchmark.gd -- 6 cinematic` (also run with `4`, `60`, and `balanced`). In the same capped headless scene, an actual first-wave Dragon Slash after two simulated seconds occurred at approximately 3.33s before and 2.32s after at 6 FPS, 4.99s before and 2.50s after at 4 FPS, in both effects settings. At 60 FPS approximately 2s. These are clock-cadence tests, not rendered Android or physical-phone benchmarks.

### V752 — Coalesce render-frame HUD updates and measure real frame intervals
During catch-up, HUD updates are coalesced to at most one refresh per rendered frame; authoritative campaign/checkpoint and battle signals remain unchanged. debug Android records actual monotonic frame-interval mean and p95 in milliseconds for active combat, as well as FPS/memory. Long gaps and sustained no-motion intervals are discarded; benchmark comparisons are performed without pausing or recording.

An optional recording-free emulator benchmark is provided in tests/android_pacing_benchmark.py. It uses actual touch controls, the second normal sword impact and first real Dragon Slash draw in a fresh Sakura wave, in cinematic and balanced modes. It resets only disposable versioned test packages on a detected emulator. Compare the same script and emulator configuration against an immutable V750 baseline and a later verified signed APK; no physical handset FPS claim. The script is not part of this source-only test pass.

### V753 — Lunarglass Observatory remastered
Original moonlit observatory courtyard detailed 1920x1536 game terrain and 3840x3072 upscaled master from 1402x1122 source. Preserved alternating lane pressure and all existing campaign paths.

### V754 — Wisp creature remastered
Original spectral fox-like Wisp with four route-synchronized hovering silhouettes, 640px alpha texture set and upscaled 4K art masters. The actual swift enemy retains its speed, freeze behavior, HP and other mechanics. Shared codex, live and defeated creature art.

### V755 — Briar Crown Garden remastered
Original enchanted rose-and-thorn garden, detailed 1920x1536 game texture and 3840x3072 upscaled master (generated 1402x1122 source). Preserved Briar Crown dual paths and gameplay.

### V756 — Abyssal Harbor remastered
Original drowned fortress dock detailed 1920x1536 game terrain and 3840x3072 upscaled reference master from 1402x1122 generated source. Preserved dual routes, wave pressure and gameplay.

### V757 — Coral Sanctum remastered
Original luminous coral sanctuary with 1920x1536 mobile terrain and a 3840x3072 upscaled 4K reference master (1402x1122 generated source). Preserves alternating lane pressure and tactical movement modifiers.

### V758 — Original Opal Cathedral battlefield
New hand-painted opalescent gothic cathedral replaces the generic field fallback in realm 24 and Opal Vanguard training. 1920x1536 runtime texture, 3840x3072 upscaled master (1402x1122 original source), actual campaign gallery/field and training use the same artwork. The existing path, winning conditions and 44-wave Nightmare challenge remain unchanged.

### V759 — Original Threefold Citadel finale
New original final fortress battlefield replaces the generic field fallback in the 25th realm. 1920x1536 mobile runtime texture and 3840x3072 upscaled master (1402x1122 source). Actual 46-wave Nightmare finale, route and legal deployment remain unchanged. All 25 campaign terrain backgrounds now have distinct original HD artwork.

### V760 — 25 HD realms, lighter gallery and combat pacing benchmark
All 25 distinct original painted 1920x1536 terrain backgrounds remain full HD in the battlefield. Menu and training thumbnails are separate 480x384 versions, 16× fewer pixels per thumbnail than loading the full terrain texture; this is a pixel-count reduction, not a measured device RAM claim. Exact V750 UI campaign and separate final-realm Nightmare preparation (Solar Akira, Frostspire guardian cosmetics, 4 towers, 1527 gold) safely restore into the newly painted Threefold Citadel. Real Android verification covers gallery textures, live Opal trial, new Wisp, Shaman healing and restored finale. Optional separate emulator pacing job compares V750 immutable signed artifact and V760 candidate in recording-free cinematic/balanced settings using real first-wave combat markers. Retain actual Android/physical-device distinction.

### V761 — Opal Cathedral Siege challenge
A genuinely new second approach, six blocked pads, four tactical range modifiers, alternating entrance pressure and a 22-guardian cap. Original Story/Elite/Nightmare routes stay unchanged and old single-route Siege saves restore safely, including older unmarked saves with towers on a later blocked pad. Actual full earned-gold 44-wave strategy victory verified alongside undefended loss and genuine two-lane spawn.

### V762 — Threefold Citadel Siege finale
The last realm gains a genuine north entrance and 24-guardian cap, alternating pressure, legal positive and negative range/cooldown/shield pads, and actual faster/slower road cells. Old single Siege saves, Story/Elite/Nightmare paths remain unchanged. Full ordinary earned-gold 46-wave final Siege victory at five lives, an undefended defeat, real path speed and dual waves tested. All 25 realms now have hand-authored Siege routes, verified geometrically and shown in the native menu.

### V763 — Original Opal Sphinx boss illustration
Detailed opalescent winged Sphinx, 896px transparent runtime boss sprite and 3840px upscaled art master. Live boss, codex and defeated silhouette share original artwork, with a more prominent battlefield silhouette; preserves existing HP, armor, speed, bounty and finale challenge.

### V764 — Original Prism Oracle finale boss illustration
Detailed armored crystalline final Oracle, 896px alpha runtime texture and 3840px upscaled master. Original silhouette shared between real battle, codex and defeated creature. Existing final wave, HP, armor, speed, bounty and damage remain unchanged.

### V765 — Opal Sphinx Riddle mechanic and painted telegraph
Two actual 2.6-second ward rituals at 68% and 32% HP. A live Moon Etcher mark or hero skill interrupts; missing the riddle raises a 12%-max-HP shield. Charge visibly slows the boss and triggers a dedicated 768px painted opal sigil, shrinking countdown arc and status prompt. Original master upscaled to 3840px, no change to base stats or saved preparation format.

The old final Threefold Siege reference strategy still wins all 46 waves, but now finishes with 1/10 lives when it allows the two actual Sphinx wards in wave 36 (previously 5/10). This verifies the new ward matters, and the final challenge remains winnable. The Opal Siege reference remains a genuine 44-wave 10/10 win.

### V766 — Prism Oracle threefold boss seals
At 75%, 50% and 25% HP the final boss telegraphs three different real seals: ward, lock up to two nearby guardians, and an escort/boss surge. Each 2.8-second cast can be broken by a genuine hero skill or 2/3/4 distinct damaging guardians (repeated hits from one do not count). Unique painted tri-prismatic 768px sigil, colored countdowns and readable boss status; 3840px upscaled art master. Base boss stats and save schema unchanged.

With the three new final-boss seals active, the genuine 46-wave Threefold Siege reference strategy now finishes with 1/10 shrine life and all three seals interrupted (previous V762 5/10). This is a deliberately tougher but verified winnable finale, not a guaranteed player outcome.

### V767 — Opal Riddle Training Hall challenge
Seventeenth independent tactical trial with fixed Ren, Moon Etcher, Opal Spear and Prism on the actual HD Cathedral field. Win while breaking both Sphinx riddles; the campaign and old training records are untouched. Real earned-gold strategy interrupts both and clears 15/15, with independent perfect record/filter. The title remains simple; access via Training Hall vertical scroll.

The recording-free same-emulator V750/V760 comparison produced complete measured JSON for both settings: second normal impact Cinematic 1.450→1.243 s, Balanced 1.482→1.255 s; first Dragon Slash draw Cinematic 2.294→2.295 s, Balanced 2.527→2.292 s. Software emulator FPS samples remain low and variable; these measurements establish improved combat timing, not a physical-phone rendering-speed guarantee. Both scripts produced valid evidence; the optional CI final exit-status check lost shell variables between runner lines. The new single-shell tests/android_pacing_pair.sh preserves each actual exit status for future comparable measurements.

### V768 — Threefold Seals Training Hall challenge
Eighteenth independent tactical trial, fixed Akira/Spirit/Frost/Blade/Prism kit and the newly painted final citadel. Use multiple distinct guardians or the hero skill to break all three genuine final boss seals. The actual one-wave strategy clears 15/15 with three interrupts and no completed seals, separately recorded with no campaign rewards, saves or other trial records modified.

### V769 — Graphical live boss health and charge meters
Compact fixed-height native HUD slot displays real boss health and charging countdown for the same living boss named in the status; hides the charge when genuinely interrupted and hides the meter if no boss remains, without shifting the touch field. The new gauges reflect actual simulation state, no dummy animation.

### V770 — Finale boss milestone and exact legacy Siege transfer
The previous V760 source UI exports a 75-star campaign and 2368 gold single-route final Siege preparation with Ren moon, lotus guardians and four existing towers (two cells become blocked/road in the expanded modern challenge). Restore retains its exact old layout and towers; a new battle uses the new dual approach. Real training Hall boss charges are tested by visible scroll, legal sales and placements, genuine spawned boss and live health/charge HUD. Dedicated Android footage captures the actual Sphinx riddle and Oracle seal, rather than concept animations.

### V771 — Sora dual-dagger animation
Four original transparent, separately rendered poses from a generated 1234×1275 sheet, sliced and converted to 768px mobile textures; the preserved 3840px master is an upscale, not native 4K. Real normal attack timing and damage remain unchanged. Wind-up, double blade impact and recovery follow live attack cooldown and impact state.

### V772 — Aiko Lantern Architect
Four original transparent portrait/combat poses from a generated 1312×1199 sheet; 768px game textures, preserved upscaled 3840px master. The former atlas sprite is replaced in selection, skin preview and battle. The normal hit triggers a warm lantern beam and pulse; her existing damage, attack interval, movement and Beacon Weave mechanics are unchanged.

### V773 — Mira Tide Dancer
Four original transparent, painted trident poses from a 1536×1024 generated sheet; 768px mobile textures and preserved upscaled 3840px sheet master. Portrait, combat and actual normal hit animation now use the painted heroine. The actual attack hit generates three tidal traces and a water pulse. Existing damage, timing and Riptide Step are unchanged.

### V774 — Hana Lotus Conductor
Four original transparent lotus staff poses from a 1293×1217 generated sheet; 768px mobile textures and upscaled 3840px sheet master. Selection, collection and battle now show the painted Lotus Conductor. A real normal attack creates a green lotus beam and five-petal impact ring, while damage, attack interval and Lotus Pulse remain unchanged. The seven heroes now all have painted combat art.

### V775 — HD Ren katana animation
Four original painted transparent poses from a generated 1199×1312 source sheet, converted to 768px mobile textures and a preserved upscaled 3840px master. Ren now uses the matching higher-detail portrait and combat poses. Existing real windup, impact, recovery, damage, cooldown, range and storm skill timings unchanged. Original older textures remain available as archived assets.

### V776 — painted Lotus Pulse
Hana now has a dedicated 768px transparent, hand-painted lotus spell ring from original 1263×1246 source, with preserved upscaled 3840px art master. The ring expands and rotates on genuine successful Lotus Pulse casts; separate petals move along the live effect radius. The real tower cooldown reduction and damage are unchanged; failed casts remain silent.

### V777 — painted Riptide Step
Mira now has a 768px transparent hand-painted water cyclone ring from original 1261×1247 source (upscaled 3840px master). Waves and droplets follow live spell radius, preserving actual damage, movement refresh and empty-cast behavior.

### V778 — painted Beacon Weave
Original 1263×1246 lantern mandala transparently rendered as a 768px mobile texture, with an upscaled 3840px master. Aiko's authentic successful cast produces a luminous woven ring, moving gold diamonds and lantern motifs; the actual range buff, damage and cooldown logic are unmodified.

### V779 — painted Wind Dancer Gale
Original 1269×1240 transparent gale ring converted to 768px mobile texture with an upscaled 3840px master. Sora's true successful push/slow cast now renders expanding jade winds with moving crescent trails. All seven native heroes now have dedicated painted skill effects.

### V780 — seven fully painted heroes and native spell proof
Promoted exact signed Android milestone. All seven original heroes now use painted combat art, with high-detail poses for Sora, Aiko, Mira, Hana and upgraded Ren. Four new painted skill-ring effects are triggered only by genuine casts. Exact V770 UI export with Hana at Threefold Citadel dual Siege restores unchanged 75 stars, four-tower formation, 2368 gold and cosmetics; both lanes spawn. Android test corrects the previous stale 16/18 challenge count and portrait-size assertions, adds actual touch-cast and attack evidence for four new heroes. No production ads, payments or music added.

### V781 — load only the selected hero animation set
The mobile battle field previously preloaded all eight four-frame hero pose arrays. Now it loads only the selected hero/costume's four frames before combat, keeps idle portraits for selection, and retains the same full-resolution 768px art. Actual asset memory consumption still needs Android measurement; structural test verifies one selected four-frame set instead of all 32. No gameplay or portrait changes.

### V782 — load only the active hero spell + memory evidence
The field now loads one full-resolution skill texture instead of all seven. Real cast source and seven-hero structural test ensure no lost effects. The same Android pacing benchmark now additionally captures Godot static allocation samples and Android total proportional-set memory after the same combat measurement; no physical phone or memory-reduction claim until actual comparable data.

### V783 — animated Moon Etcher guardian
Original four transparent hooded mage/engraving poses generated from 1264×1244 sheet, 768px mobile textures and preserved upscaled 3840px master. Guardian guide, placement and real cast use the painted unit; real Moon Etcher attack creates a lunar mark and directional pulse on target, with unchanged 3.5s mark, actual Opal Ward strip and damage/cooldown.

### V784 — animated Tide Keeper
Four original transparent water-staff poses (1312×1199 generated sheet) converted to 768px mobile textures, upscaled 3840px master. Real water strike displays traveling cyan pulse, expanding ring at the existing area radius and droplets. Genuine clustered enemies take damage and slow; no change to combat stats or haste-clearing mechanics. Painted tower appears in guide and battlefield.

### V785 — painted Thunder Monk and true chain lightning
Four original transparent martial-arts poses (1312×1199 generated sheet), 768px runtime with upscaled 3840px master. New gold jagged bolts follow the real primary hit and each actual chained target, unchanged three-target cap and 0.76 decaying damage. Real cast drives pose animation; painted guide and battlefield.

### V786 — hero spotlight
The native hero screen now highlights the actual selected full painted hero in a large accent-colored portrait card, with accurate attack/range/skill and real tactical ability description. Scrolling list and existing free selection stay intact. No new menu clutter, purchase pressure or combat changes.

### V787 — illustrated Adventure mode cards
Campaign, Survival, Training Hall, featured and Mirror challenges, Crossroads now each show actual original realm artwork rather than text-only buttons. Uses existing lightweight 480×384 gallery thumbnails (including featured preview) instead of loading full map textures for this small screen. Existing mode layout and launch controls remain unchanged.

### V788 — Opal Manta crystal wing animation
Original four transparent faceted manta poses from a 1312×1199 generated sheet, 640px mobile textures and upscaled 3840px master. Actual movement progress drives wings and tail, frozen targets hold their pose, defeat uses the same creature, guide uses the matching art. Genuine Moon Etcher strip removes the live Opal Ward ring and leaves the same manta; no change to enemy HP, speed or ward balance.

### V789 — daily tactical challenge
A compact illustrated Today card shares the existing Training Hall header with Home. Local calendar date deterministically rotates all 18 genuine fixed-kit trials, no network requirement, no new currency, no pay-to-win reward, no altered campaign stars or save schema. Real challenge starts with its existing tactics and independent record; existing challenge filters and cards stay intact.

### V790 — premium guardian/monster art and daily replayability
Exact V780 UI export restores Opal Cathedral dual Siege, 75 stars, 1880 gold, Aiko, four guardian formation and previous skins. Actual native wave shows genuine Etcher mark, Tide area pulse, Thunder direct/chain lightning and both lanes. Hero animation/spell selection loads only active assets; new spotlight and illustrated mode cards, painted Opal Manta gait, daily rotating real training challenge. Android milestone tests actual touch paths and installed evidence, not fabricated gameplay. No real payment, ads or music.

V790 Android source CI uses two isolated workers, each with private Godot data/config/cache; reports every exact smoke test and fails on assertion/script errors or timeouts. This avoids shared test data and retains readable verification output.

### V791 — optional battle camera
Zoom + enlarges the actual rendered battlefield and all combat art by 35%, with the original uncluttered overview one tap away. The clipped view supports bounded touch dragging, distinguishes a swipe from a deployment tap, and maps taps to the original tactical grid. The HUD and controls remain fixed, and no gameplay statistics or save format change.

### V792 — illustrated Dusk Binder and real magical chains
Four original transparent floating mage poses (1312×1199 source sheet) converted to 640px mobile frames from the same artwork; preserved 3840px upscaled master. Paint appears in the enemy guide, walking and defeat. A luminous braided chain and target ring connect only the actual guardian affected by the Binder's cooldown penalty; freeze, burn, silence or Warder immediately removes that relationship. No stat changes.

### V793 — tactical zoom overview
The enlarged battle view now includes a compact interactive inset of the actual paths, both gates on dual-route maps, current guardian/hero/enemy positions and camera bounds. Tapping or dragging the inset repositions the view without deploying through it. It disappears in the normal full-map view; no new HUD row or gameplay changes.

### V794 — living battle environments
All 25 existing HD maps now have their own subtle animated atmosphere during actual combat: drifting petals, ice motes, embers, spectral lights or water bubbles. Motifs remain below units and tactile overlays, follow battle time (therefore freeze when paused), avoid covering silhouettes and use a strictly capped 12-mote cinematic or 4-mote balanced budget. The original map artwork and layout, progression and mechanics are unchanged.

### V795 — painted Jade Scarab and readable shield recovery
Four original detailed jade-and-bronze insect poses (1536×1024 generated sheet) converted to 640px mobile frames with preserved upscaled 3840×2560 master. Movement drives the gait, same art in codex and defeat. Six luminous segments accurately represent actual shield refill; the recharge indicator is absent when full or when the existing burn, hit-delay or Obsidian repair block suppresses regeneration. No balance change.

### V796 — first-battle tactical guidance
For an uncompleted first campaign map and its initial deployment only, a gold corner marker recommends a genuinely legal affordable tile maximizing coverage of the real route with the currently selected guardian and terrain range modifiers. Every other legal tile remains available; no automatic placement or costs. The cue disappears after deployment, when moving the hero, when paused, or in Survival/training.

### V797 — illustrated campaign result and shareable score
Victory/defeat uses actual realm artwork and the equipped hero illustration, plus difficulty and real lives/waves/KO. On victory, a local Copy Result action copies the actual score to the clipboard for manual sharing, marking unsaved campaign progress honestly. It does not send anything, publish posts or access contacts. Existing retry, next realm, unlocks and return actions remain intact; defeat has no misleading victory share button.

### V798 — genuine boss defeat spectacle
Real boss kills now produce a 0.96-second color-matched shockwave, two expanding rings, flying luminous shards and the existing dissolving original creature silhouette at its exact last position. Normal foes retain their original 0.52-second dissolve; balanced quality caps the burst at six shards rather than twelve. Effects are triggered by actual defeat bookkeeping, never shrine leaks or fabricated damage, with no change to rewards or stats.

### V799 — exact V790 save compatibility and two live creature encounters
Using the exact V790 source (f2c1cf830c4546f4e765f0055108a5897303b512), cleared Dawnwatch Keep's first five and first seven Story waves genuinely with 15/15 shrine, then exported both preparations through V790's backup UI: 75 stars, Ember Akira, Moonlight guardians, 429/735 gold respectively. New native tests restore fresh isolated saves, refuse overwrite, resume both preparations, use the new camera without altering backups, and observe actual wave-six Jade Scarab and wave-eight Dusk Binder including its genuine guardian binding. No schema change.

### V800 — camera, living environments and premium visual milestone
Signed Android milestone retains all previous genuine combat and touch checks. New checks also use original V790 preparations after five/seven completed Dawnwatch waves: zoom/pan, inset recentering, no unintended purchase or save change, full-map reset, actual wave-six Jade Scarab and wave-eight Dusk Binder gait and live binding chains, and map atmosphere. Recording-free pacing compares the immutable V790 APK to V800 on the same emulator. Real result art, manual copy score, opening deployment cue and longer real boss defeat spectacle tested at source. No live payments, ads, external music, or physical phone test claim.

### V801 — readable premium costume crests in combat
Instead of repeating each full-size collection ornament around every guardian and hero, combat now displays its unique flame, moon, lotus, crown, frost or solar crest as a compact lower-pedestal emblem, with preserved original art aspect ratio, color tint and separately illustrated hero outfits. Distinct full costume ornaments remain in Collection. This reduces visual overlap with adjacent enemies and attack trails without removing owned looks, changing combat stats or altering saves.

### V802 — batched atmosphere rendering
The five original subtle weather motifs now use tiny purpose-built transparent vector stamps and one reusable 2D MultiMesh per battlefield. Twelve cinematic or four balanced instances keep the same deterministic positions, tint, opacity and pause timing instead of issuing separate polygons, lines and circles per particle. This structurally reduces atmosphere draw commands to one batch; actual Android frame pacing must be measured before claiming a speed improvement.

### V803 — enemy animation assets loaded on demand
Codex and idle art use the original first-frame textures; the remaining three full painted gait textures per enemy are loaded only when that family is needed in a real wave. The Start Wave action prewarms the actual queued enemy species (including both Sentinel shield states), and summoned or otherwise unexpected types populate the same per-battle cache on demand. Leaving a battle releases the cache; no frame, enemy behavior, save, or art quality is removed. Actual startup, PSS and frame pacing need Android measurement.

### V804 — on-demand guardian attack frames
The eight painted four-pose guardian attacks are no longer eagerly loaded together. Actual deployed guardian species warm their complete frame set while visible in preparation (before attacking); restored formations warm the same way. Collection portraits keep their original lightweight art, and battle replacement releases the pose cache. Every original attack frame and hit timing remains unchanged. This is a structural memory/initialization improvement pending on-device measurement.

### V805 — cached route-facing calculation
Animated enemies and defeat silhouettes now use precomputed per-segment facing tables for the two immutable battlefield routes rather than scanning backwards through corners on every render. Vertical segments retain exactly the previous initial/last horizontal direction. Tested against the original algorithm across all 25 Story and Siege maps, including both lanes and a vertical-first edge case. No movement, sprite or combat change.

### V806 — zoomed combat rendering skips safely off-camera units
When the actual clipped camera is enlarged, guardian and enemy drawing is skipped only outside a conservative silhouette margin; bosses retain a substantially wider margin for large charge visuals. Attack trails, status links, defeat spectacle and actual simulation are still independent of the camera. Placed guardian animations warm during preparation even if outside the camera. Full overview renders every unit as before. Source tests check real clipped geometry plus near-edge silhouettes, large boss margin and unchanged battle state; Android measurement remains required.

### V807 — actual animated Ember Gold Blade Guardian
The existing individually painted red-and-gold samurai skin now has four matching original anticipation/strike/recovery poses, generated referencing the exact same character and aligned to retain sword, shield and foot placement. Generated source sheet 1339×1174; preserved upscaled 3840px master, four transparent 768px runtime textures. The equipped costume remains visible through its real normal attack, direction and existing hit timing; its own frames load only when deployed, no default-pose recolor or stat boost.

### V808 — full Akira Moonlight and Solar Ascendant combat animation
Both individually illustrated costumes now retain their exact moonlit blue/silver and ivory/gold identity during real sword anticipation, impact and recovery: four new original 768px alpha poses each from the corresponding reference character, with 1254×1254 and 1312×1199 generated sources and preserved upscaled 3840px masters. Other tinted (non-individually-painted) Akira skins now also use the underlying original sword poses with their existing tint instead of becoming static. The actual hit timing, stats and one-selected-four-frame memory budget stay intact.

### V809 — exact V800 premium costume transfer and genuine first-wave combat
The exact V800 source (12c65a92f74472a520887d7f8675036bc5fa28c5) restored a genuine 75-star campaign, equipped the existing earned Moonlight or Solar hero costume and Ember Gold guardians through actual campaign ownership, placed a real Blade Guardian on Sakura's legal pad, then used the original backup screen to export campaign and preparation. Each isolated fixture begins with 175 gold and one Blade, exact hero/cosmetics. New source test accepts both originals, refuses overwriting existing data, resumes and zooms without altering saves, then verifies all four matching hero and guardian attack poses in a genuine wave with a real enemy defeat, no injected enemies or damage.

### V810 — premium skin animation and performance verification milestone
The optional battle zoom now culls conservatively off-camera art; distinctive compact costume crests, batched atmosphere, lazy per-battle pose families and cached path facing retain real combat and saves. Original V800 UI-exported Moonlight/Solar + Ember Blade preparations verify all four matching costume-specific attack frames and actual hit timing on the installed signed Android test build. Recording-free pacing compares immutable signed V800 and V810 on the same emulator in cinematic/balanced overview AND zoomed combat, with menu/battle readiness and preparation/active PSS measured. Results must be checked before claiming speed improvements; no physical handset, live ads/payment, music or store deployment.

### V810 exact Android continuation — test-only correction
The original installation run passed all actual-touch scenarios through the Sphinx trial, then the second Oracle sale reused a stale SELL_CONFIRM coordinate before its second confirmation dialog had appeared. The failed screen showed the correct second selected Prism Scribe and its still-open confirmation, and logcat recorded the new marker after the premature tap. The harness now waits for newly emitted SELL and SELL_CONFIRM coordinates on each sale. Exact V810 source/APK remain unchanged; the recheck pins the signed artifact SHA and continues all original installed checks from the interrupted Oracle scene through the premium-skin footage. No APK is rebuilt or replaced.

### V811 — incremental preparation of the actual upcoming wave
During build mode the next wave's genuine enemy families now warm at most one additional pose texture per idle interval, retaining partial families privately until complete. Immediate launch finishes only the still-missing textures without changing wave composition, attack timing or battle state. Survival uses the same deterministic real next queue. This reduces synchronous work at Start Wave structurally; actual latency must still be measured on Android.

### V812 — separate wave command timing from real impact simulation
The actual Start Wave action completes residual animation prewarming before switching into the wave and resetting the monotonic simulation clock. Logs distinguish input-to-start duration, missing texture count and warmup cost, and record actual simulation time for normal Akira impacts and painted spells. No attack cadence, simulation tick, wave queue, gold or save change. Warm and cold start source tests prove the same genuine queue and unchanged starting simulation time.

### V813 — more battlefield in the existing zoom mode
Zoom now also tightens battle-only spacing, the reserved goal row and the guardian strip, preserving all 33 cards, readable actual role/price/unlock text, fixed large Start/Move/Skill controls and sell/upgrade/target actions. The expanded viewport reveals more of the same proportional +35% map rather than stretching its artwork. Camera resize preserves the previous view anchor and normal mode restores its original layout. Tested actual deployment and coordinate mapping with the larger clipped viewport, no new menu or save changes.

### V814 — native battle action iconography
Eight original small fantasy-vector emblems identify the actual march, pause/resume, speed, scout, hero move, upgrade, targeting and sale controls alongside their labels; resume uses the actual play glyph and the hero-skill button retains the equipped portrait. All controls keep their established touch sizes/actions; both overview and focus preserve the existing menu and pause state. No new buttons, assets at heavyweight sizes, or game-state changes.

### V815 — individually painted Moonlight Spirit Archer
The existing earned Moonlight guardian outfit now gives Spirit Archer a distinct silver/navy lunar costume and recurve bow with four original ready/draw/release/recover poses. Based on the exact current character and actual bow timing, the generated 1254×1254 source sheet has a preserved upscaled 3840px master and four transparent 768px game frames. Collection, portrait and combat use the same outfit; the real arrow still flies separately and damages only on arrival. Unlocks, attack stats and existing saves are unchanged.

### V816 — matching Moonlight Spirit Archer projectile and lunar impact
An original silver/navy/cyan enchanted arrow (2172×724 generated artwork, upscaled 3840×1280 master and transparent 768×256 game texture) belongs to the equipped Moonlight Spirit Archer costume. The live moving projectile selects that art from the real source guardian, and its actual collision produces a matching cyan impact and budgeted lunar sweep. Other arrows retain the original art. The real arrow path, arrival-only damage, stats and saves are unchanged.

### V817 — held skill targeting preview with exact real radius
In both overview and zoom, pressing a skill target shows its genuine circular affected area and live target count, with a clear gold reticle when foes are actually in range. Damage still occurs only on a valid released tap; dragging cancels the cast (and pans when zoomed), mode changes or camera resize clear pending previews. Regular placement and movement retain their original controls. Tests verify live counts, drag cancellation, release-only skill activation and no premature cooldown.

### V818 — skill contacts tied to actual affected enemies
Each real hero cast now records its exact affected target count and up to eight pre-status/pre-push target positions in the existing visual-only spell event. During the initial spell flash, a bounded set of gold/hero-colored contact rings and grouped rays connects the central effect to genuine hit locations (six cinematic, three balanced). No invented enemies, extra damage, or new save data; target selection, shield/health calculations and cooldown remain exact.

### V819 — exact V810 earned Moonlight costume save compatibility
The immutable V810 source (c77a41b8d9c2b198b3748ea88d78ea16f7904ada) restored a genuine 75-star backup, equipped the already earned Moonlight hero and guardian cosmetics, deployed a real Spirit Archer at Sakura's legal (1,1) pad and exported the exact campaign/preparation through its original UI. New native test restores both, refuses overwrite, zooms into the taller proportional view, sees all four new matching Moon archer poses, real flying arrow and lunar hit, then holds/releases a real skill with exact live affected targets. Saves are untouched by camera, costume art or live combat.

### V820 — cinematic focus, lunar archer and measured response milestone
The signed Android milestone adds true pre-wave asset preparation, proportional expanded zoom with preserved roster and action targets, iconographic battle controls, original matching Moonlight Archer pose/projectile/impact art, held skill radius/count and actual spell contact rings. Exact V810 Moonlight saves are restored in genuine Android combat and the new hold/release gestures, larger viewport and real arrow are captured. Recording-free V810/V820 pacing compares overview/zoom and cinematic/balanced modes, including residual load and actual simulation-time diagnostic without changing hit mechanics. No real phone test, music, payment, ads or store deployment.

### V821 — bespoke Frostspire and Frozen Peaks entrance
An original 1254px source illustration is formatted with transparent margins, upscaled to a 3840px archival master, and imported as a 768px alpha-painted mobile prop. Both actual winter realms select the frozen silver-and-cyan entrance; other battlefields retain the original portal. The selected asset alone loads for the frost field, with untouched route geometry, dual-lane badges, spawn behavior, health and save data.

### V822 — bounded exact lane pressure counts
Live gate badges and the dual-lane HUD now count complete alternating lane cycles algebraically and inspect at most two residual queue indices, instead of rewalking the full upcoming queue on every render/refresh. Fixed campaign waves avoid duplicating their actual queue solely for a count; procedural Survival keeps its actual generated queue. Exhaustive offset/count parity and real spawn queue tests preserve the existing Siege lane pattern exactly, without changing enemies, timing, rules or saves.

### V823 — batched cinematic impact ribbons
The existing deterministic spark tails and luminous cores retain their exact positions, direction, thickness, color, alpha and count; two multiline batches replace two separate drawing commands per spark. A typical 10-spark effect submits 2 line batches rather than 20 individual lines, preserving tip dots and expanding ring and the current balanced/cinematic budgets. The impact remains tied to the existing real combat event; no damage or simulation changes. Device-level performance improvement still requires comparable Android measurement.

### V824 — softer grounded character and entrance shadows
A tiny original radial-alpha contact-shadow texture replaces solid flattened circle geometry under the animated enemies, actual hero, portal and shrine. It follows their exact existing ground contact centers and proportions, uses the same map coordinates, and shares one texture across the field. The hero's gold identification halo, guardian colors, gate labels and shrine integrity ring stay intact. No change to unit size, movement, targeting or saves. Actual texture alpha and moving enemy shadow coordinates are tested; Android visual review remains part of the next milestone.

### V825 — one current support-link snapshot per rendered frame
Ordinary waves without a Lantern Warden avoid repeated scans for nonexistent protection links. For actual support creatures, the renderer calls the unchanged gameplay source methods once and uses the same render-local result for their links and ward rings. Live freeze, death, range and ownership are evaluated anew each draw, not cached across simulation ticks. Real spawned warden, lattice and mirror allies prove parity before and after status/range changes; no combat calculations or saves modified.

### V826 — reuse stable targeting geometry without stale aim counts
The pressed skill radius and selected guardian range now reuse their exact local ellipse points until the relevant tile, field size, radius or resolution changes. Panning does not rebuild the geometry; zoom resizing and real range changes do. The held target label reads the same fresh target-count dictionary as the heatmap in each draw, avoiding a redundant enemy scan without caching damage targets. The actual release validation and combat are unchanged, with exact geometry, invalidation and live count tests.

### V827 — painted molten-glass gates in Ashen Temple and Emberglass Palace
An original 1254px volcanic portal illustration, with a 3840px upscaled archival master and 768px alpha-painted mobile texture, identifies actual fiery maps. The frost entrances remain distinct and ordinary realms retain their original purple portal. Only the selected alternate prop loads. Actual dual-lane enemy spawn geometry and all previous mechanics are unchanged; the older frost portal test's ordinary comparison moves from Emberglass to Prismforge because Emberglass now intentionally receives its own original entrance.

### V828 — separate render-submission and real simulation CPU measurements
Recording-free Android debug instrumentation now emits bounded mean/p95 CPU time for the actual field draw-command submission and actual simulation/HUD work alongside the existing frame interval measurements. The separate sample buckets reset at the same active-wave window and on interruptions, and are off outside debug Android by default. These are CPU-side measurements, not GPU completion time or physical-phone FPS, and will clarify whether future work should target gameplay scripts, rendering workload or emulator/GPU behavior. No timing, damage or visual quality changes.

### V829 — exact V820 winter and volcanic campaign preparation compatibility
The immutable V820 source (bb24fcdced4adf794b4e45d4413a2adb2d167f5d) restored the original 75-star campaign using its own backup UI, selected Siege via its real Adventure difficulty button, opened actual Frozen Peaks and Emberglass realm buttons, deployed Spirit Archer and Blade Guardian on legal pads, moved the earned Moonlight hero and exported the campaign and both genuine preparations from the original backup screens. V829 restores both exact fixtures, refuses overwrite, preserves gold, hero position, skins and formation, then starts actual dual-lane combat with matching new portal art and real lunar arrow/impact. The backup format does not change.

### V830 — signature milestone with real winter/inferno gameplay and measured CPU work
The exact new Android package retains the full installed regression suite and adds a separate installed-emulator job exercising both genuine V820 preparations, the correct original painted portal, soft contact shadows, actual foes on both gates, lunar bow/arrow and real batched impacts, and a genuine touch Dragon Slash. Original V820 is the immutable signed pacing baseline; V830 captures the same four views with real frame intervals, actual impact timing and new CPU submission/simulation metrics, without recording. Preserve prior installs and backup data. No production ads, purchases, publishing, external music or physical-device claim.

### V831 — matching winter sanctuary, not just a different entrance
Frozen Peaks and Frostspire Citadel now defend an original illustrated icy crystal sanctuary, distinct from their entrance portal. Source 1254px, 3840px upscaled archival master and 768px alpha runtime prop, with the default shrine retained in other realms. The real common route endpoint, live integrity ratio, critical tint and health ring remain separate and untouched; a genuine enemy leak proves that the new art still represents the actual defended shrine. Only the selected alternate shrine loads.

### V832 — matching Emberglass and Ashen sanctuaries
Two fiery battlefields now have their own original defended molten crystal shrine (1254px source, upscaled 3840px master and 768px alpha runtime) complementing the lava entrance, not reusing the default violet prop. Winter and ordinary maps retain their separate shrine art. Both real Siege routes converge on the actual shrine; authentic leaks from both routes reduce the unchanged health meter and critical glow. This is a distinct environment illustration, not a colorized frost asset or altered gameplay.

### V833 — real shrine damage impact and readable loss feedback
A genuine enemy leak now produces a bounded red-orange shock ring and batched sparks at the actual shared shrine endpoint, with a rising label for the exact lives lost. Same-step and near-simultaneous leaks coalesce without restarting their animation; killed foes never trigger the effect, and the final loss is clamped to the remaining integrity. Existing defeat/wave flow, tower damage, lives, campaign and backup rules are unchanged. The short effect remains distinct from normal enemy HP readouts.

### V834 — real animated entry pulses on each live gate
When the actual wave queue releases a foe, its specific gate flashes with an original palette-matched expanding pulse and batched particles: icy cyan, molten amber or arcane violet. In Siege, each lane animates independently; idle gates and generic boss summons do not pretend an enemy entered there. Two bounded visual timers expire naturally and drive redraw only while active. No additional enemies, altered wave timing, route changes, damage or save fields.

### V835 — responsive hero relocation effects
A successful move to a different legal road cell now displays a short hero-color departure/arrival trace, with a small directional afterimage for nearby moves. The hero's actual destination remains active immediately, so attack targeting and movement cooldown stay exact; no visual implies walking across blocked cells on long relocations. Invalid/cooldown-limited and same-cell commands create no effect, and the bounded visual state expires independently of damage events and save data.

### V836 — genuine guardian deployment and upgrade feedback
Successful paid-with-game-gold placement now emits a short guardian-colored materialization ring; a real purchased upgrade shows a restrained rising gold-chevron pulse. The selected guardian remains immediately usable, no new stats or delay. Occupied/blocked/unaffordable actions yield no cue or extra charge, and selling removes that guardian's cue. At most eight active timers expire independently of attacks and do not enter save data.

### V837 — a real skill-ready rune and HUD pulse
When actual ability recovery crosses from positive cooldown to ready, a brief gold-and-hero-color ring identifies the hero and the existing skill readiness meter momentarily glows gold. Initial free skills, sealed cooldowns and invalid casts do not invent a readiness event; a successful cast clears the cue. The ability is not activated automatically, game timing is unchanged, and the subtle signal expires without adding a new button or saved field.

### V838 — retain the cached battlefield quad instead of resubmitting it
V830's real Android draw-submission CPU samples dwarfed simulation work. The already existing one-shot terrain SubViewport is now presented by a noninteractive retained TextureRect behind the dynamic field, so repeated hero/monster/effect redraws no longer resubmit its large quad from script. Phase and resize changes hide the stale layer and preserve the direct-render fallback until the exact new cache is ready. The visible map coordinates and texture are identical; actual device-level improvement and layering must be verified at V840. This does not change combat, difficulty or saves.

### V839 — exact V830 Ashen and Frostspire preparation migration
The immutable V830 source (d13b0ced7d95082aa5164e8c534597145396eb31) imported the original earned 75-star campaign, selected real Siege difficulty and realm buttons, deployed two actual guardians, upgraded the Blade through its real button, moved the hero, and exported both original preparations through its backup UI. V839 restores both exact saves with the original Moonlight cosmetics, prior upgraded guardian, hero position and gold; new matching entrance and sanctuary art loads. Actual next placement and upgrade produce cues and charge only their real costs; actual wave emits both lane pulses and a subsequent legal hero move produces the relocation trace without writing animation state into the campaign or prep.

### V840 — genuine sanctuary, action cue and retained-terrain Android milestone
The full installed regression remains intact. A separate isolated Android job restores exact V830 Ashen and Frostspire formations and verifies both matching portal and shrine textures, actual retained terrain in preparation and combat, real paid-with-game-gold deploy/upgrade, independent queued-spawn gate pulses, actual lunar projectile/impact, legal relocation and true touch skill. A separate disposable unprotected round records actual shrine loss rather than manufacturing damage. V830's immutable signed APK is the recording-free four-case baseline for the retained-terrain change and continued CPU measurements; visual layering and actual pacing require review before delivery.

### V841 — one shared ground-shadow mesh for visible illustrated enemies
All existing soft enemy contact shadows are now submitted together beneath their actual moving sprites, with the same ellipse size, alpha, color, location and camera culling. One shared MultiMesh replaces one textured quad call per visible illustrated foe; it grows only when necessary and hides all instances when no foes remain. Hero and landmark contact shadows are unchanged, and the original battle logic, enemy art, damage and saves never depend on the visual batching. Genuine Android performance/visual comparison will determine the device-side benefit.

### V842 — batched live enemy health bars above the silhouettes
The actual post-damage HP fractions, green and dark colors, positions and four-pixel height are preserved. Visible enemies now contribute solid rectangles to one shared health-bar MultiMesh, submitted after the sprites rather than issuing two draw calls per enemy. Zero health does not add a zero-width fill, and later overlapping sprites no longer obscure earlier bars. Real damage, bar geometry, mesh expansion and reset are source-tested; Android visual layering and speed remain to be measured.

### V843 — retained illustrated guardian foundations
The existing guardian-colored ground indicators gain an original tiny ornamental ring and soft contact shadow while retaining their real tower anchors and distinct role colors. Two shared meshes replace the per-tower circle/arc commands, and their instance transforms/colors are reused until actual visible formation or geometry changes. Placement/upgrade flashes, levels and selected range still draw independently. Real placement, colors, stable reuse, resize and sale are source-tested; actual Android layering and speed remain milestone checks.

### V844 — separate terrain, character, enemy and effect CPU submission costs
The debug Android-only render profile now subdivides actual draw-command submission into terrain/targeting, guardian/hero, enemy/status, and projectile/effect sections. Bounded samples share the existing active-wave timing window and reset behavior. This can distinguish whether a large map, many illustrated units or the effects themselves cause slower frame submission instead of guessing or reducing art blindly. These remain CPU-side measurements, not GPU completion or physical-phone FPS. Actual gameplay and visuals do not change.

### V845 — the Frostspire Monarch visibly raises his crystal ward
Four original painted charge poses preserve the silver crown, crystal staff, shield and navy armor. Source sheet 1261×1247, upscaled 3840px master and separately padded 768px runtime frames; the pose details are original, not a recolor of idle art. The actual 3.4-second crystal ward timer selects the visible stance, progressing from braced preparation through raised staff to shielded casting. Real interruption or release returns to the original idle texture immediately. Only waves containing the Monarch prewarm the new family; ordinary battles do not load it. Actual shield, escort summon, interruption, timing and saves are unchanged.

### V846 — original painted crystal ward spell
The Monarch's genuine shield ritual now rotates a crystalline cyan lattice with an open transparent center around his actual position, retaining the readable countdown arc and character silhouette. Source 1254px, upscaled 3840px master, 768px runtime. The texture is included in the actual Monarch wave's incremental prewarm and residual work count, never loaded by ordinary waves. Actual shield break or escort release removes the painted ward immediately. No extra shielding, damage or changes to ritual timing or saves.

### V847 — measured terrain-presentation rollback, not a claimed speedup
The immutable V830/V840 emulator comparison showed V840's mean frame intervals and draw-submission CPU cost worsened across all four scenarios (roughly 6–19% higher mean frame interval depending on window). This does not isolate a single cause, but the experimental retained TextureRect added another presentation layer without proving a benefit. V847 deliberately restores the previously verified direct single cached terrain quad from the one-shot SubViewport, keeping the same exact map geometry and cache invalidation while removing the extra child. The new visual art and gameplay cues remain. Regression tests are updated explicitly for this intended rollback; real Android pacing will determine the result rather than claiming it in advance.

### V848 — keep the real gate pulse, remove repeated spark geometry
V840's measured rendering cost rose after adding new environment cues. This version replaces the frequent queued-entry pulse's multiple arcs, spark lines and dots with a small original transparent runic pulse texture, drawn once per active gate using the same actual realm tint, radius progression and 0.46-second gameplay-driven timer. The center remains clear, and ordinary enemies/ward summons still never falsely activate a gate. More expensive painted hero/boss impacts remain intact. Actual emulator pacing will be compared at the next milestone.

### V849 — exact V840 formation transfer and real Monarch training
The immutable V840 source (a6f1107d2591754cedd5350e057121cfcd25458d) restored the original earned Frostspire preparation, then placed and upgraded a third actual Blade in its real UI. Its own backup screens exported the unchanged 75-star campaign and 653-gold formation with two upgraded Blades and one Spirit Archer. V849 restores the exact original prep, refuses overwrite, preserves the Moonlight equipment and hero position, proves new batched foundations, shadows and health bars from actual live foes, and separately wins the genuine Frostspire Court training with the real ward charge selecting its new illustrated animation and effect. Visual state is not included in campaign/preparation backups.

### V850 — animated Frostspire Monarch and measured render optimization milestone
The signed Android milestone retains the full installed touch regression and adds an independent real-emulator check for the exact V840 preparation and actual Frostspire Court training. The real scroll, original legal sale and placements are exercised; the chosen formation was tested at source to allow all four true 3.4-second crystal ward poses before release. Actual painted ward art, batched foundations/shadows/HP, dual gate pulses, lunar arrows, and four CPU draw-stage categories are checked. V840's immutable signed APK is the recording-free baseline for the deliberate terrain rollback and simpler gate pulse, not a promise of speedup; inspect real measurements and visuals before delivery. No production ads, purchases, external music, physical-phone claim or save-format changes.

### V851 — Rime Dragon actually inhales, raises wings and braces to breathe
Four original illustrated poses of the existing blue-silver dragon preserve armor, horns, tail and wing identity. A clean transparent source sheet, upscaled 3840px master and separately padded 768px runtime poses replace a static bob only during the real three-second rime charge. The actual timer selects all four stances, fire interruption or release returns to the original idle art, and only waves with the Dragon prewarm the pose family. No new damage, buff, foe or changed boss timing.

### V852 — real Rime Dragon breath release and actual affected allies
The released three-second breath now emits an original expanding frost-mist illustration with a clear alpha center (1254px source, 3840px upscaled master, 768px runtime). Small secondary rings mark only actual nearby non-burning escorts receiving the existing temporary frost protection; the effect does not damage them or the player. Interrupted breath never produces the release art. The real Dragon wave prewarms this texture as a separately counted step. Actual buff targets, exclusion of distant/burning foes, unchanged HP and original fire interruption are tested.

### V853 — animated Opal Sphinx ritual stances
Four new original painted poses preserve the regal opal sphinx, pearlescent wings, gold jewelry and violet crest. A real 1536×1024 transparent sheet was inspected on a solid battlefield-colored composite, then archived as an upscaled 3840px master and four 768px runtime frames. The actual 2.6-second Opal Riddle timer controls preparation, raised paw, opened wings and maximum ritual stance, returning to the existing idle immediately when marked, interrupted or completed. Only a queue containing the Sphinx prepares the family. Actual raised ward, mark interruption and save/game rules stay unchanged.

### V854 — truthful Opal Riddle completion and interruption feedback
A completed Sphinx ritual now uses the existing original opal sigil as an expanding violet ward effect instead of the generic healing effect. The label shows only the actual positive shield gained; it never claims health healing or invents a gain when a larger shield already exists. A genuine skill/mark interruption instead produces a short gold-violet shattered-riddle pulse. Both outcomes are visual only and reuse the existing art, with real ward and interruption mechanics unchanged.

### V855 — prepare the live-wave terrain while the player is building
V850 stage profiling identified terrain and effects as the largest CPU-side submission categories. The existing one-shot terrain cache now prepares its alternate no-build-pad surface during the preparation phase. At wave start and return to building, a ready exact phase/geometry cache can be exchanged immediately, instead of redrawing the entire field in the transition frame. Pending or stale size/geometry surfaces are refused and the direct draw fallback stays intact. At most two surfaces exist, so memory and real timing must still be measured on Android before claiming a speedup.

### V856 — preserve Dragon Slash spectacle with a simpler moving ring
Akira retains his original 768px painted Dragon Slash artwork, actual affected-radius boundary, real contact sparks and hit positions. The additional moving energy front and repeated flame/shard geometry now use one original transparent flame-ring texture selected for cinematic (10 motifs) or balanced (5 motifs), rotated and expanded by the actual existing effect time. This removes many repeated draw submissions in the measured expensive effects stage without altering the skill, damage, cooldown or saves. Other heroes are unchanged here; device-level performance is not claimed until measured.

### V857 — all seven heroes retain distinct spectacle with one moving ring
The existing original painted hero skill art, exact affected-radius line, genuine target contacts and real damage remain intact. Each hero now has its own transparent 256px moving motif ring, with five balanced or ten cinematic motifs (dragon flames, ice shards, lightning, lotus petals, tidal crescents, sun diamonds and jade winds). Only the selected hero's two ring textures load with their existing painted spell. One textured ring draw replaces repeated small procedural motif commands and the moving arc pair; actual spell timing, targeting, cooldown and saves are unchanged. All fourteen distinct textures are verified against actual casts; device-level performance remains a milestone comparison.

### V858 — reuse deterministic impact vectors, not stale hit positions
Real sword, arrow and other impact sparks previously recomputed deterministic trigonometry and normalization on every rendered frame. Their fixed sample vectors/unit directions are now reused in a bounded 32-entry cache keyed by count and seed. Each effect still computes its own exact current position, extent, alpha, trail endpoints and actual hit attribution. Geometry parity, repeated reuse, eviction and bounded memory are source-tested; the real Android benchmark will measure the effect-stage result.

### V859 — exact V850 save migration and real two-boss animation training
The immutable V850 source (e37996c45d8e36511c890854108f5472c29345d3) imported the prior Frostspire formation, selected its existing Blade, upgraded it through the actual original UI to level 3, deployed another Spirit Archer and exported the real 75-star campaign and 423-gold four-guardian preparation from its backup screens. V859 restores the exact save, refuses overwrite, retains all earned Moonlight gear and upgrades, and casts a genuine skill using the optimized ring. Two independent actual training challenges with legitimate bought/sold game-gold guardians then show all four new Rime Dragon and Opal Sphinx charge poses and their real release outcomes, winning with the original intact shrine. No fabricated damage or changed save format.

### V860 — original Rime Dragon and Sphinx animations plus measured terrain/spell work
This signed milestone keeps the complete installed Android regression and adds an independent focused emulator job. It restores an exact V850 earned formation, checks genuine prewarmed terrain phase swap and actual optimized Dragon Slash ring with the original painted effect, then plays the existing Rime Dragon and Opal Sphinx training challenges by real scrolling and legally selling/placing the source-tested guardian kits. Four actual charge poses and genuine breath/ward releases must be seen. Recording-free comparison uses the immutable signed V850 artifact and separate render-stage CPU measurements; memory and real performance remain measured rather than presumed. Existing backups and offline play are preserved.

### V861 — an original tidal gateway for the ocean realms
Abyssal Harbor and Coral Sanctum now use a distinct transparent painted turquoise portal with nacre, coral, gold filigree and a bright tidal vortex; the genuine wave spawn pulses take the same turquoise palette. Other realm themes are isolated and the underlying lane entrance coordinates, gameplay and real spawn times are unchanged. The field chooses only the current realm's asset, not a collection of all landmark textures.

### V862 — a coral Heartstone sanctuary the player actually defends
The two ocean realms now have their own original illustrated sanctuary with a luminous aquamarine heart-gem. It retains the distinct source portal and a real health arc keyed to actual shrine damage from either lane. The art is lazy-selected for the active realm; other environments retain their existing sanctuary and mechanics.

### V863 — original cinematic boss defeat shockwaves
A boss's actual final position now anchors an original transparent 768px hand-painted crystal-energy shockwave, tinted to that enemy and expanding during the existing real defeat event. The dying sprite remains visible through a transparent center. Balanced uses one texture; cinematic adds a delayed echo. This replaces repeated procedural shock arcs and shards rather than adding to their draw count; no combat timing, rewards, spawn or ordinary-enemy dissolve changes. Verify visuals and CPU timing on the signed milestone before asserting better performance.

### V864 — Tide Keeper's actual attack becomes a painted wave
A real Tide Keeper cast still strikes and slows the real targets on its existing cooldown. Its drawn impact now uses an original transparent foamy sea-ring, expanding around that actual target, with the real radius outline preserved in field coordinates and the existing line to the casting guardian. This replaces procedural moving arcs and six individual dots, not damage or attack logic. The transparent center keeps enemies readable.

### V865 — Moon Etcher's real ward-breaking strike has a lunar glyph
An original transparent purple crescent-and-facet glyph now flares at the real struck target, replacing the temporary drawn circle and diamond while keeping the actual casting line. The existing persistent timer ring still communicates the real vulnerability duration; a transient painted mark is not an invented damage event. No effect on rates, ward mechanics or rewards.

### V866 — ocean roads are finally part of the painted environment
A distinct original 1024px dark turquoise underwater paving texture now runs continuously through the genuine masked roads in Abyssal Harbor and Coral Sanctum. Primary and secondary routes retain different edge colors and subtle surface tint, with both lane arrows, terrain modifiers, entrance/exit coordinates and blocked placement intact. The current realm loads the texture; other maps retain the original stone rather than pulling all variations into memory.

### V867 — Frozen Peaks and Frostspire Citadel use original frozen slate
The winter battlefields now replace the generic brown stone with original hand-painted frosted blue-slate paving. Both routes have subtly differentiated icy edge and surface colors; real terrain bonuses, arrow direction, touch coordinates and geometry are unchanged. This completes the winter visual theme alongside the existing original portal and sanctuary. Other artwork remains isolated per active realm.

### V868 — Ashen Temple and Emberglass Palace gain original volcanic paving
The two volcanic realms have distinct original charred basalt paths with fine glowing ember seams and warm primary/violet-secondary edges. Road masks, gate badges, directional arrows, path modifiers and all supported deployment rules remain the real game's geometry. Four visual road themes now select only the active texture without introducing extra animated terrain draw work.

### V869 — actual V860 ocean formation transfer and real painted effects
The exact V860 candidate used the original campaign and preparation backup UI to export an earned 75-star campaign and legitimate Abyssal Harbor formation (Mira, Moonlight gear, four bought guardians including a level-2 Tide Keeper, an Etcher with Strong targeting, and 1014 gold). V869 restores the exact original UI exports without overwriting, starts both genuine water-map lanes and verifies real Tide Keeper, Moon Etcher and Mira events, then plays the independent Sphinx trial using the previously validated legal kit to see the actual boss defeat ghost. Existing campaign and preparation remain unchanged by independent training. Source test uses no fabricated boss damage.

### V870 — ocean, frozen and volcanic art themes with real painted combat impacts
This milestone retains all existing full installed Android tests and adds an independent focused scenario with actual V860 preparation restoration, real dual-lane wave starts, painted Tide Keeper and Moon Etcher attacks, Mira's actual spell and a genuine Sphinx defeat with the new painted shockwave. The three new route themes and ocean landmarks are selected on actual maps. Recording-free pacing compares exact signed milestone APKs, not marketing mockups. No production ads or payment.

### V871 — one-tap battle focus without losing deployment
The existing guardian row heading becomes a real reversible drawer button. Hide the horizontal roster to enlarge the live battlefield, then reopen at the prior scroll position and filter without losing the selected guardian, purchased towers, or available gold. It does not hide pause, skill, movement, upgrade, or targeting. The default remains open and the existing roster and zoom work unchanged. Hidden card gestures cannot consume battle taps.

### V872 — Glacier Ronin finally swings the frost katana
The original white-haired ice swordsman now has four genuinely distinct illustrated 640px frames (idle, overhead windup, diagonal strike and recovery), with corrected shared alignment. His existing real chilled-damage attack creates a dedicated visual event without delaying, increasing, or duplicating damage. The guardian faces the genuine target, uses the original cooldown, and returns to his new detailed portrait. Other guardians and cosmetic tint remain unchanged.

### V873 — the Glacier Ronin's real katana strike leaves a painted ice crescent
A distinct hand-painted transparent 768px ice slash appears along the direction of the actual Glacier Ronin strike, with a small contact flash at the actual target position. It replaces that guardian's previous generic beam visual; the four real attack frames and existing chilled-damage mechanic remain tied to the same attack event. No decorative attacks or damage are generated.

### V874 — avoid rendering the same pending terrain twice at launch
When the exact live-wave terrain surface has been requested but its graphical frame is not finished, wait for that already scheduled surface rather than requesting a second identical SubViewport render. The existing direct field draw remains the correct temporary fallback. Resize/key mismatches and a 500 ms recovery guard still allow normal rendering. This is a targeted correction for V860's mixed first-window frame pacing, not a claimed speedup until measured on Android.

### V875 — lazy-load painted attacks only for guardians used in the current battle
The larger Tide Keeper, Moon Etcher and Glacier Ronin impact artworks are selected when the corresponding actual guardian is prepared for drawing, reused thereafter and scoped to the field. A fresh map without those guardians no longer eagerly retains all three textures. Legitimate attack rendering has a safe exact-kind fallback load, ordinary effects cannot trigger them, and the real sprites, attack events and cooldowns are unchanged. Memory savings must be confirmed on Android, not presumed from source.

### V876 — the first map has its own petal-covered garden path
Sakura Gate now uses original Japanese garden slate with moss and scattered cherry blossom petals instead of the generic stone. Its pale rose primary edges and cooler alternate edges retain the true route distinction; all lane entrance/exit geometry, terrain bonuses and placement rules remain intact. The road is clipped to the actual map, not a painted fake path. Other themes still load only the corresponding active texture.

### V877 — the opening Sakura Gate has a hand-painted magical torii
The first realm's actual enemy entrance now uses a distinct original lacquered red and gold Japanese torii gate with glowing pink vortex and warm lanterns. Real spawn pulses use the new blossom palette, and the same original portal appears at both genuine Siege entrances. The placement grid, enemy route and timing remain unchanged; other realms retain their own assets.

### V878 — the player's first objective is a distinct Sakura reliquary
A premium hand-painted red-and-gold shrine, with jade fox guardians and a radiant blossom crystal, now represents the actual Sakura Gate objective. It is distinct from the new torii entrance and belongs to the same original garden art theme. Existing true shrine health indicator and damage feedback remain; actual enemies from either lane can damage the same shared objective. No artificial health, geometry, or reward changes.

### V879 — actual V870 preparation in the new Sakura battlefield
The original V870 candidate's live backup UI exported a legal earned 75-star two-lane Sakura formation (Yuki, Moonlight cosmetic choices, Frost Mage, Glacier Ronin, Blade Guardian, 11 remaining gold, original hero relocation). V879 restores those exact exports, refuses overwrite, folds the optional guardian drawer without spending or changing selection, then starts a genuine wave with both lane entrances and actual Glacier Ronin poses, cold slash and Yuki cast. Source verification checks real attacks, no artificially created damage, and preserves the saved preparation.

### V880 — more room for the battle, more detail in the first map and real Glacier Ronin strikes
The signed milestone preserves historical source and full installed Android regression. It adds a focused real Android scenario restoring the exact V870 lawful Sakura formation, showing the new Sakura routes and landmarks, tapping the reversible guardian drawer and proving a bigger actual viewport, then running a real wave with both entrances, four actual Glacier Ronin attack poses, the original painted ice slash, real Yuki spell and reopened roster. Compare exact signed APKs without recording; no physical-phone performance claim until tested there.

### V881 — high-detail maps with a much smaller Android texture payload
Five of the largest existing 1920×1536 painted realms retain their exact original WebP artwork and native display dimensions but import with Godot's high-quality (0.99) lossy compression instead of large lossless texture payloads. The actual generated import files shrink from approximately 17.2 MB to 5.9 MB; sampled PSNR of the decoded result against the source is 46.7–48.2 dB with no sampled channel difference above 10/255. Visual side-by-side inspection on Sakura Gate showed no obvious lost detail. This is not native 4K or a claim of identical pixels; original files remain untouched, and the texture payload, not yet signed APK or phone speed, is the measured saving.

### V882 — keep the five next largest maps detailed while reducing packaged texture bytes
Abyssal Harbor, Coral Sanctum, Prismforge Bastion, Frostspire Citadel and Neon Harbor retain their untouched originals and 1920×1536 decoded dimensions, now with the same high-quality 0.99 Godot import setting. A shared source-only pixel/size probe checks both groups individually against the original decoded WebPs. Any image below 44 dB sampled PSNR or failing the size budget blocks the version; signed APK size and Android load/visual quality still require real milestone verification.

### V883 — high-quality compression extends to the gardens and peaks
Lunarglass Observatory, Briar Crown Garden, Jade Labyrinth, Frozen Peaks and Ashen Temple keep their untouched original paintings at 1920×1536. The texture importer uses the same 0.99 setting, with a separate pixel/size parity probe using the real imported assets. This brings the number of audited high-quality compressed realms to fifteen, without changing any map geometry or source artwork.

### V884 — detailed cathedral, archive and city maps keep their full native dimensions
Opal Cathedral, Celestial Archive, Aurora Observatory, Crimson Shrine and Scarlet Skyline are now imported with the audited 0.99 high-quality setting. The originals, colors, dimensions and map design are unchanged in source; the separate pixel comparison and actual imported-byte budget validate each realm before the milestone. Twenty of the twenty-five illustrated battlefields now have this verified texture optimization.

### V885 — all twenty-five painted realm backgrounds retain native dimensions while reducing texture payload
Clockwork Bastion, Crystal Abyss, Void Citadel, Moon District and Eclipse Throne finish the per-realm high-quality 0.99 import pass. Each group's source comparison is independently testable, and this final source test also opens all 25 actual battlefields, checking their true backdrop dimensions and import configuration. The original source art has not been recompressed or replaced; only Godot's imported payload is different. Signed Android APK footprint, visible quality, load timing and frame pacing remain milestone measurements, not an assumed benefit.

### V886 — cinematic terrain cache follows device pixel density
The existing one-shot logical terrain no longer needs to remain a lower-resolution texture on a denser display. Cinematic mode can render the same unchanged logical coordinates into a physically denser SubViewport (up to 1.5×, with a 2-million-pixel cap for added scaling); Balanced retains the established 1× behavior. The cache key includes the actual pixel size and camera/layout changes invalidate it. This is actual higher-resolution drawing from the original terrain and route art, not an invented 4K claim. Android evidence should verify a real 1080×1920 emulator alongside the usual 720×1280 comparison before claiming phone quality or performance.

### V887 — render real impact sparkle tips in one retained batch
The tiny bright endpoint circles of the existing deterministic impact sparks retain their real positions, radius and alpha, but are submitted through one shared white-dot MultiMesh rather than an individual draw call for each tip. Dynamic spark lines, radius arcs, projectile/skill contacts and real combat timing are unchanged. Empty frames clear visibility and later frames reuse the retained mesh. Any CPU improvement must be measured in the signed Android milestone.

### V888 — cache the permanent painted gate artwork, not the live spawn animation
A gate's painted prop and shadow are fixed to the real entrance, so they now become part of both existing one-shot terrain surfaces (or the accurate direct-draw fallback). The live rotating rune and genuine spawn pulses keep their original phase, palette, geometry and timing; the shrine's state remains live. This removes repeated gate texture submission during battle without reducing the actual original art. The source geometry is compared for real single/dual lanes; actual Android screenshots and timing remain required.

### V889 — preserve the actual V880 formation across the lighter, denser renderer
The exact V880 candidate's real backup UI restored the earlier Sakura formation, changed the Glacier Ronin targeting priority through the actual button to Strong, folded/reopened the roster and exported the earned campaign and changed preparation. V889 restores those exact files, refuses overwrite, verifies the original full 1920×1536 compressed backdrop and logical/physical cache size calculation, actual two gate positions and larger drawer viewport, then plays genuine Glacier and Yuki attacks with unchanged saves. Actual denser Android pixels require the signed focused run; this is a source integration proof.

### V890 — high-density actual combat and substantially smaller terrain payload
The native signed milestone keeps the full historical Android regression and adds an independent focused run at a real 1080×1920 emulator display. It restores the actual V880 changed formation, verifies actual Cinematic terrain cache pixel dimensions and Balanced 1× behavior, captures the real Sakura field and real Glacier/Yuki attacks, and measures the actual 25 imported full terrain resources contained in the signed APK. The original source art stays intact, no resolution is reduced, and the 720×1280 recording-free pacing comparison remains separate. A 1080×1920 emulator is not a physical phone or a native 4K master.

### V891 — source regression now uses the real Android Sphinx combat clock
The exact signed V870 visual validation revealed that a formation which survived at an artificial 0.025-second source test step could leak the boss at the game's actual fixed 1/30-second simulation tick. A stronger legal formation was proven on the original immutable APK with 15/15 shrine and actual defeated-boss effect. This new independent source regression now uses the actual engine tick and exactly that lawful Android-tested formation, with no gameplay change or artificial damage. It prevents the same harness mismatch in future visual verification.

### V892 — original game wordmark for the simplified title screen
The first screen now uses a high-detail original transparent engraved-steel Shadow Siege wordmark instead of a plain text application heading. The existing original hero illustration, progress line, dominant Play/Resume, Adventure, Armory and Options remain in place; no new menu choices or screen detours. The game identity art is separate from unrelated app branding and its transparent mobile export preserves the generated original master. Verify first-screen readability on signed Android before shipping.

### V893 — four home actions look like game controls
The simplified title screen gains three original high-resolution vector emblems: map/waypoint for Adventure, a shield for Armory, and a gear-and-gem for Options. The existing gold Play/Resume uses its familiar real march arrow. These are the same four real actions, no new menu clutter; original wordmark, hero artwork and save/resume logic remain. Icons have transparent backgrounds and scale cleanly; Options retains its descriptive tooltip.

### V894 — Akira's original armor now has genuine dash-arrival poses
The default red-armored Akira gains four original illustrated movement/arrival frames (dash start, stride, slide, ready), following a legal actual relocation and facing the true movement direction. On short moves a restrained painted afterimage follows the existing endpoint trace; on all moves the actual hero stays at the true destination from the same gameplay tick. Actual sword attacks retain priority and unchanged timing, no false hit or delayed position. Other equipped costumes retain their existing correct visual rather than silently showing the wrong outfit. The selected movement family is loaded only on its actual first use.

### V895 — the Moonlight costume keeps its own real relocation animation
Akira's earned Moonlight outfit now has four matching original sapphire-and-silver dash/arrival poses, separate from the default red armor. The selected movement family loads only when used; actual sword attack poses take priority and the real movement endpoint/cooldown remain exact. The painted movement does not borrow the wrong costume or generate an extra attack. Other earned cosmetics still retain their correct idle/attack visuals.

### V896 — Ember Gold moves in its own original phoenix armor
The earned Ember Gold costume receives four original painted movement frames with its warm gold and black phoenix armor and glowing katana. The animation family stays separate from Moonlight and the default outfit, correct facing follows actual movement, and the existing actual attack frames retain priority. No extra damage, movement speed, economy or cosmetic purchase changes.

### V897 — Solar Ascendant moves in its matching white-and-gold outfit
Four new original Solar Ascendant movement/arrival poses complete the default, Moonlight, Ember Gold and Solar Akira relocation families. The renderer selects only the actual equipped outfit supported by these families; earnable cosmetics remain purely visual and old backup formats are unchanged. Correct real destination and genuine sword attack priority are tested independently for the four costumes.

### V898 — Yuki moves with her own graceful staff animation
The frost mage Yuki now has four original illustrated movement/arrival poses with her actual crystal staff and flowing lavender mage robe. Her existing equipped tint/ornament remain correct, her real location is unchanged, and actual casting frames override cosmetic movement. The selected hero movement family never borrows Akira's costume or sword and the same legal movement cooldown and existing endpoint trace remain.

### V899 — real V890 cosmetic and hero choices survive the new movement animation
The exact V890 candidate's actual collection and hero-selection buttons equipped the default and Moonlight Akira outfits and then Moonlight-tinted Yuki, created legal three-guardian Siege formations in Sakura Gate (31 gold), and exported three campaign/preparation backups via its actual UI. V899 restores each independently without overwriting. The new title artwork remains present, and a real movement command during a genuine wave moves to a legal route destination and produces all four appropriate frames at the actual fixed tick. The stable saved preparation and earned cosmetic selection remain unchanged; movement adds no damage. The actual Android scenario will exercise the original source-tested preparations.

### V900 — game-style title, real movement and measured physical terrain density
The signed milestone retains the full historical native Android regression, with an independent live focus scenario for the original title wordmark and three real V890 save preparations: default Akira, Moonlight Akira, and Yuki. Actual wave touches relocate each hero to legitimate route cells and require all four genuinely distinct illustrated frames; costume families and actual combat timing remain correct. Existing earned Ember Gold and Solar Ascendant animation families are also source-verified. Recording-free comparison uses the exact signed V890 baseline. No production ads, purchase or physical-phone claim.

The original V890 1080p emulator recheck proved that the actual resume touch was mapped from 720 logical to 1080 physical pixels, but the cache remained 692×599. V900 corrects this using valid fullscreen window/display dimensions relative to the logical root, caps Cinematic at 1.5× and keeps Balanced at 1×. The separate 1080p installed scenario must verify actual cache pixels, truthful restored combat and screenshots; the debug harness calibrates actual touch coordinates and always saves failure evidence. No density claim before installed proof.

### V901 — original Ren relocation animation
Four genuine illustrated lightning samurai movement poses (push-off, airborne stride, brake, arrival) animate only a real legal relocation. The same 768px runtime sprite family preserves cosmetic tint and correct facing; normal katana windup, hit and recovery keep priority and unchanged simulation damage. Original transparent 1254×1254 master archived separately, not claimed to be native 4K.

### V902 — original Sora relocation animation
Four distinct newly painted jade wind-dancer movement poses, preserving the twin blades, scarf, facing and cosmetic tint. Real route relocation animates the correct destination and does not change real damage; the existing Sora windup, strike and recovery always take priority. Source master is 1254×1254 transparent and individual runtime textures 768px, not native 4K.

### V903 — original Aiko relocation animation
Four distinct newly painted lantern mage movement poses with her gold filigree and flowing cloak. Legal hero movement uses the correct actual destination, direction and cosmetic tint; existing lantern casting phases retain priority without changing real damage or skill timing. Original transparent 1254×1254 master preserved and individual 768px game textures, not native 4K.

### V904 — original Mira relocation animation
Four original painted tide warrior movement poses preserve her trident, flowing blue hair and costume tint. Actual legal relocation, correct facing, and real attack priority are retained. No changes to damage or gameplay. The transparent sheet is 1254×1254 with 768px runtime sprites; original master archived.

### V905 — original Hana relocation animation; all seven heroes
Four newly painted lotus priestess movement poses with correct staff, hood, tint and facing, visible only on legitimate relocation. Existing normal casting phases and battle simulation remain unchanged. All seven playable heroes now have original distinct movement art (including four Akira armor families). The original transparent source sheet is 1254×1254 and game textures 768px, not native 4K.

### V906 — road-following relocation echo
A visual afterimage now traces the existing exact road edges, including dual-lane junctions, rather than creating a straight line across walls or omitting distant relocations. A short fading ribbon follows the most recent two edges. The hero remains at the real destination immediately and existing attacks and cooldowns are unchanged; no duplicate unit or extra damage.

### V907 — original short combat sound effects
Optional original, nonmelodic percussive effects for actual blade strikes, arrows, spells and shield shatters. The event is emitted by the live combat model, not by drawing or collecting a reward. Per-family 95ms rate limit, two-voice cap and subdued volume. Sound effects can be turned off in Options; compatible preferences keep the choice. No music, samples from other games, production ads or network.

### V908 — real optional sound volume
A touch-size Options volume control changes existing combat audio players immediately, with 0 genuinely silent. Turning sound off also disables the slider while preserving its chosen volume. Compatible old preferences default to a subdued 65%; both mute and volume survive reopening. No music or external audio.

### V909 — exact V900 campaign and five movement formations
Actual V900 collection, hero selection, roster, preparation and backup UI exported five separate earned Moonlight-tinted Ren/Sora/Aiko/Mira/Hana preparations, each with a 75-star campaign, three legally purchased guardians and 31 gold. The new version restores each independently, refuses overwrite, resumes the exact formation and then exercises a genuine legal wave move with all four correct new frames and a verified road echo. Campaign and preparation save remain stable.

### V910 — all seven heroes, road echoes and optional real combat sound
The signed milestone retains historical native Android regression, exact V900 pacing baseline and actual 1080p terrain density proof. The additional live Android focus exercises five separate exact V900 earned Moonlight formations, requires all four new movement poses for each, road-following echoes, original sound player dispatch from real wave effects, actual touch volume and mute controls with restart persistence. Sound effects are optional nonmelodic original samples; emulator proof does not claim audible playback on a physical phone.

### V911 — actual boss entrance identity
The first living boss now reveals its actual portrait and a brief gold arrival badge in the existing fixed-height combat header, with current HP, shield, and charge instructions intact. The portrait follows the next real boss when the first falls and hides when none remains. No modal, no pause, no touch obstruction, no altered combat.

### V912 — genuine boss gate burst
A short violet-gold portal burst appears under a real boss at its actual entrance, including the alternate siege lane. The bounded visual event expires independently of damage, never affects health, targeting, wave timing or touch controls, and Balanced uses a reduced single-ring effect.

### V913 — original boss arrival sound
A distinct low, airy percussive cue announces only a genuine live boss arrival. It is an original 0.46-second synthetic effect, not music. One voice and a 400ms rate limit avoid stacking, obeying the existing mute and slider. The effect changes no gameplay, health or wave timing.

### V914 — local daily challenge mastery streak
Only an actual successful designated daily trial (including its specific mastery objective) records a day. The local journal is idempotent per day, improves a perfect clear without duplicating it, maintains a consecutive local-day streak, preserves unreadable records, and does not touch campaign stars or grant cash, paid currency or online ranks. Training Hall shows today checked and the local streak; ordinary training does not count.

### V915 — share a genuine daily result
After the actual designated daily mastery is saved, a single Copy Daily Result control offers the real trial name, local calendar date, perfect/clear result, surviving shrine lives, selected hero and local streak. No score is fabricated, no campaign stars or rewards change, and no message is sent automatically. Players choose whether to paste or share it.

### V916 — Rift Duelist enemy
A new original crystal-armored monster gains 35% resistance to guardian damage while fewer than two actual damaging, unlocked-in-combat guardians cover its current cell. Overlapping two guardians removes the veil immediately; hero damage is unaffected. The turquoise veil is visible, counter shown in the codex, four genuine original walking textures and portrait/defeat silhouette are used. Introduced in Survival from wave 62; no campaign wave replacement or extra rewards. Original transparent 1254×1254 master preserved, 768px game sprites.

### V917 — mobile Options fits the actual screen
The V910 real emulator screenshot revealed a long explanatory line that expanded the Options container past the right edge. Both help labels now wrap within the available portrait width; the actual volume slider remains fully visible and touchable. The copy accurately explains that Cinematic has a denser terrain cache and extras while Balanced maintains gameplay with lighter rendering. No horizontal scrolling needed.

### V918 — Rift Watch training trial
A new independent two-wave tactical challenge introduces the original Rift Duelist before Survival wave 62. Ren and a small fixed kit defend Sakura; at least four distinct actual Duelists must take damage while covered by two damaging guardians plus the shrine must survive. The Training Hall now has 19 challengers; the original 18-day daily rotation and existing local dates remain unchanged. No campaign or daily record mutation from ordinary Rift Watch.

### V919 — actual V910 source UI export compatibility
The exact V910 collection, hero, formation and backup UI exported a 75-star campaign, genuine Moonlight Ren with three legally purchased guardians and 31 gold, plus the separate existing Options preference file (sound muted at 50%). V919 restores the two backups without overwriting, reads the old preferences on startup, resumes a real wave and lawful road relocation, and verifies actual game effects remain muted. New daily and Rift Watch journals stay empty. These settings are separate from the campaign/preparation backup; no fabricated transfer or automatic overwriting.

### V920 — Rift Watch, genuine boss presentation and mobile UI
This signed milestone retains the complete historical Android regression, the actual 1080p terrain proof and recording-free comparison to exact signed V910. Focused real Android touches must reveal the new Rift Watch card by genuine scroll, buy five legal guardians, render all four original Rift Duelist gait frames, expose at least four actual foes, and win two waves. In an independent genuine Eclipse Trial, the living boss must produce its actual portrait, gate burst and original sound player event. Options must fit the viewport; the daily streak UI is visible. Source also verifies a real daily clear, idempotent streak and explicit share control. No physical phone, production ads, payment or online ranking.

The actual Yuki airborne texture also had a tiny detached sprite-sheet spill beneath the feet. The V920 asset preparation removes only that isolated transparent-border spill without altering the genuine airborne pose; source pixel bounds verify it is gone.

### V921 — gate badge render stamps
The A/B gate identities now use two small original vector stamps with the exact existing positions, approximate inset circle radius, gold/cyan palette and dark outline. They still overlay the real gates, with the actual dynamic lane pressure ring drawn separately. Replaces repeated two-circle plus text layout/draw submissions per gate with one texture quad. Source verifies colors, geometry and actual gate identities; no faster-FPS claim until a paired installed test.

### V922 — cache the real shrine base
The actual painted shrine image, contact shadow and dark circular outline now render into the existing one-shot terrain surface, alongside the painted gates. Only the current HP arc stays live. A low-health threshold bit invalidates both terrain signatures when the shrine tint genuinely changes, not on every lost life. The source test verifies identical geometry, tint, stable cache within each health band and invalidation at the threshold/phase. No unmeasured FPS claim.

### V923 — late Nightmare Rift pressure
The last two waves in the final five campaign realms now replace at most two existing shield escorts with the genuine Rift Duelist, only on Nightmare. Original boss positions and wave lengths are unchanged; Story, Elite and Siege queues and all earlier waves remain exactly as before. A source simulation verifies the actual spawn and the untouched original queue data. No claim every new Nightmare wave has been cleared.

### V924 — actual boss charge warning
A new brief original nonmusical warning cue and warm portrait pulse announce the actual first living boss entering a real charge, once per transition. Repeated HUD redraws cannot replay it; actual cancellation/expiration resets the cue, and global sound mute/volume applies. Existing precise HP, charge bar and combat timing are untouched.

### V925 — original build feedback
Two subtle nonmusical original sounds accompany actual successful guardian placement and upgrades, never failed placement, insufficient gold or a preview. This uses the same optional volume/mute and bounded per-family player voices. Tests verify genuine gold deductions, level changes, invalid controls and mute; no change to prices or damage.

### V926 — first-wave contextual skill coaching
The first campaign battle now says to wait while no enemies are present, highlights the actual special button only with a live target and genuine ready cooldown, and displays the real recharge after a successful cast. It does not force a tutorial popup, advance simulation, add rewards or affect later battles.

### V927 — bounded damage label cache
Actual post-armor damage and shield absorption popups reuse immutable formatted glyphs, font width and color per amount. Positions, rising animation and fade are still calculated live, and real coalesced damage immediately selects a new label. The cache is capped at 96 and resets if font identity changes. Source verifies exact numeric text and widths on genuine hits, mixed/shield styles and bounded reuse; paired Android pacing is required to quantify speed.

### V928 — historical Android catalog contract
The V920 installed regression stopped on the obsolete 54-enemy assertion: its actual native log showed all 55 enemy cards; focused installed evidence also showed 19 training trials. Update those exact historical count assertions (not the player-facing data), preserve the distinct original 18-day daily sequence, and add a source contract comparing the actual visible catalog against the Android harness before another APK is built. The V920 candidate is deliberately withheld pending the complete corrected installed regression.

### V929 — exact V920 late Nightmare transfer
Fixtures were exported by the actual V920 source UI after restoring the prior test campaign, choosing Yuki/Nightmare, toggling Balanced, setting sound to 35%, and legally purchasing the Frost and Blade guardians on realm 25 with a changed target priority. V929 restores the exact distinct campaign and preparation text through the real backup controls, checks the separately saved preferences loader, refuses a corrupt overwrite, then resumes genuine combat and validates a paid upgrade plus its real sound. No claim that the campaign-only backup contains separate daily/training journals or phone preferences.

### V930 — combat polish and corrected installed regression
This milestone builds a distinct signed Android APK, with the correcting catalog contract, full historical installed regression, Rift Watch actual two-wave victory, boss portrait/burst and real Sphinx/Oracle charge warnings, actual paid guardian upgrade and placement sound, and real first-wave ready/cast/recharge coaching. The 1080p Cinematic/Balanced density proof remains independent, and recording-free pacing compares against the exact signed V920 candidate, whose historical check had a stale catalog count. Gate/shrine caching and bounded damage labels are evaluated without promising phone FPS. No production advertising, payments, store publication or physical phone claims.

### V931 — real Siege gate pressure forecast
The native Scout now shows side-by-side illustrated-color gate pressure cards with actual foe and boss counts plus exact total queued HP and shields, calculated using the same wave scaling and planned lanes as real spawns. The proportional bars are a raw durability estimate before armor, summons, healing or other mechanics; no difficulty or combat state changes. The pressure summary is evaluated only when scouting, not in the live frame loop.

### V932 — large original enemy artwork inspection
Tap the actual enemy portrait in the Codex to reveal a much larger inspection of its genuine runtime artwork, real base attributes and tactical counter, with a clear distinction between base and scaled wave stats. The dialog preserves the previous search, filter and scroll underneath, and does not change campaign state or claim that low-resolution legacy atlas art is native 4K. The Rift Duelist and Opal Sphinx source tests inspect the actual high-detail textures.

### V933 — play genuine monster movement and boss charge previews
The detail view now offers an explicit motion button only for enemy types with real combat pose families. It lazily loads the four exact runtime frames on demand; movement loops until stopped, while Monarch, Rime Dragon and Sphinx charge previews play once at their actual per-pose durations and return to the original idle portrait. The timer and frame references are released on closing, and the viewer never mutates combat or runs in the background.

### V934 — optional actual boss camera focus
Tap the living boss portrait to enlarge and center the true battlefield on that boss, using the existing 35% geometric zoom, compact controls and interactive mini-map. It follows no automatic camera movement or simulation changes: pan freely, tap again to recenter on the current living boss, or zoom out. This allows close inspection of actual boss attack art without covering the road or intercepting unrelated touch controls.

### V935 — separate offline mastery backup validation
Introduce a strict, bounded format for the existing local training clears/perfects, daily dates and independent Survival best. This intentionally excludes campaign stars, battle formation, preferences, cosmetics shop, money or identity, and refuses malformed, unknown, excessive or empty-as-progress payloads. No new storage writes or import UI yet; the isolated source contract validates actual recorded journals and preserves existing save flows.

### V936 — atomic separate mastery restore
A validated nonempty mastery pack can be saved once in a genuinely fresh local install as a single atomic baseline, without overwriting or partially rewriting nineteen journal files. On later startup, real journal files override their matching baseline, and normal record wins advance from the imported counts. Existing, corrupt or interrupted staging files are preserved rather than overwritten; campaign and preparation remain independent. UI follows separately.

### V937 — player-accessible third backup
The existing Campaign Backup screen now has a separate Training / Daily / Survival backup page with clear copy, paste and restore controls. It refuses empty or corrupt data and any attempt to replace nonfresh mastery, keeps the other two backups independent, and is reachable without adding options to the startup screen. The source test verifies both real earned data export and fresh restore, duplicate protection and touch-safe bounds.

### V938 — actual boss defeat impact sound
A short original nonmusical rubble-and-impact sound plays when a real living boss is defeated and removed, synchronized with the existing painted defeat shockwave. Ordinary monsters do not trigger it, and mute, volume, voice bounds and cooldown remain enforced. No external recording, copied music or production-network dependency.

### V939 — exact earned V937 mastery transfer
The fixture comes from V937's actual backup UI after deterministically playing and winning the genuine two-wave Rift Watch, a perfect three-wave daily Sakura Crossroads and Survival wave one. V939 restores that exact exported text, rejects corrupt overwrite, replays and wins a real Rift battle to advance the clear/perfect record, then reloads to confirm every independent record and untouched campaign/formation.

### V940 — genuine enemy artwork, mastery and boss focus milestone
The fresh third backup editor is now empty until earned mastery actually exists. The native signed milestone retains corrected historical regression, real Rift victory, 1080p spell/attack/density evidence and recording-free pacing against the exact signed V930 baseline. A dedicated installed touch-check exercises enlarged original Rift/Sphinx Codex artwork and genuine pose previews, the exact earned V937 mastery export typed and restored through native UI, duplicate protection and reopen, actual dual-gate pressure, and actual boss camera focus and defeat sound using legal Sphinx battle formation. No fake 4K assets, phone-level FPS, real ads, money or publication.

### V941 — true cinematic spell-edge accent
A brief hero-colored original rune vignette now highlights the outer edges of the actual battlefield only after a successful real hero skill, synchronized with existing impact and cooldown. One transparent UI texture fades in 0.62 seconds, outside the interactive unit geometry; no extra particles or screen shake, no change to targeting, and Balanced renders the original battle unchanged. This is an original vector accent, not a 4K character asset or an unmeasured FPS claim.

### V942 — visible cinematic danger at genuine boss charge
The actual first living boss charge now colors the transparent outer battlefield edges with an amber warning whose intensity uses the real remaining charge. It disappears immediately when interrupted or resolved, leaving the center, touch controls and gameplay timing untouched. The existing boss portrait and charge bar remain, and Balanced mode keeps the original lighter rendering. Source demonstrates the real Tempest threshold, increasing urgency and actual Frost interruption.

### V943 — original guardian artwork and equipped cosmetic inspection
The Guardian Codex now opens a large portrait detail when its art is tapped. It accurately uses the currently equipped cosmetic, including genuinely distinct Moonlight Spirit Archer and Ember Blade Guardian textures, with normal skin tint for other guardians. Real role, gold cost, base damage, range, interval, tactical tip and earned-star unlock status remain visible; locked guardians remain freely inspectable and playable in training. No purchase, artificial stat bonus or change to loadout.

The artifact inspection uses a native game-styled centered overlay rather than the default platform popup. The real V940 Android screenshot showed the platform popup's footer at an offscreen coordinate; this shared overlay bounds both the artwork and its actual Back/Close controls inside the logical viewport, with the game's original dark/gold palette. The source contract exercises genuine dismissal of the enemy and guardian views, while their original card art remains verified through the nested touch button.

### V944 — real guardian attack pose previews
The large Guardian artwork inspection offers an optional one-shot preview only when that guardian has a genuine four-pose combat family. The installed cosmetic selects its actual distinct attack art (Moonlight archer and Ember Blade), with lazy loading, a clear stop control and return to idle. Atlas-only guardians stay static instead of faking an animation. Actual arrow flight, sword strike and impact remain in real battles; a portrait preview does not imply live damage or simulated projectiles.

### V945 — single textured guardian range indicator
Replace the repeated selected-guardian 64-point filled polygon and outline with one original transparent vector ring texture. Its 250-pixel centerline is mapped to the exact real guardian range in either rectangular native grid dimension, preserving the existing gold palette and translucent fill, with padding for the stroke. Skill targeting and actual range calculations remain unchanged. Source verifies pixel alpha and geometry; paired installed benchmark is needed before claiming speed.

### V946 — actual arrow and elemental bolt wake
Cinematic mode adds a short tapered luminous ribbon behind the actual flying arrow, ice bolt or fire bolt, using at most four real simulation positions of that exact projectile and the appropriate original cosmetic color. It cannot precede launch, predict a future path, persist after impact or deal damage. Twelve visible ribbons maximum per draw, no additive particles, and Balanced omits the wake. Source verifies a moving enemy, actual sample geometry and genuine impact-only damage.

### V947 — real projectile heading
Painted arrows and bolts now point along the actual most recent rendered movement between simulation positions, rather than a hypothetical line from the launch tile to a foe that moved. The zero-motion launch fallback uses its actual origin/target. This aligns the visible projectile with its genuine wake while preserving the existing shot duration, damage and impact.

### V948 — genuine Yuki ice-shard ribbon
Yuki's normal ice shard now retains the same bounded four actual flight samples, uses a pale ice-blue wake and follows its true latest heading against moving opponents. It shares the total Cinematic projectile ribbon cap with guardian arrows and bolts. The actual normal hit remains on impact only; Balanced retains the original artwork without extra ribbons.

### V949 — satisfying real wave-clear feedback
The true completed wave now shows a short gold-accented battlefield toast with the exact existing in-battle gold bonus (+29 G at wave one), derived from the same unchanged model formula. It fades and disappears on the next wave without intercepting touches or adding gold. This is real local battle progression, not a monetary reward, advertisement, duplicate payout or extra first-page option.

### V950 — original combat accents, actual projectile wakes and guardian motion
The signed milestone keeps all previous source and actual installed historical regression, Rift Watch and new mastery/scout/Sphinx checks, independent 1080p terrain density, and recording-free paired pacing. Actual Android touch proof now includes the equipped Moonlight archer's genuine four runtime attack poses, real boss danger edges, actual Yuki shard wake synchronized with live hits, hero spell edge and actual wave-clear in-battle gold feedback. Debug touch reporting safely ignores disposed controls during fast navigation. All effects render only where actual game events occur; no new fictitious art, native-4K claim, real money, production ads or phone-performance promise.

### V951 — genuine Mirror Empress reflection ward visual
An original luminous mirror-glass vector prism surrounds the actual guarded Mirror Empress, its brightness matching the remaining real Crown Reflections. It uses the already computed real support snapshot and a transparent center, with one rotating texture quad and the existing genuine support links. When the final reflection is defeated, the visual immediately vanishes. No new armor or change to the actual 45% ward reduction, and no fabricated extra enemies.

### V952 — actual Mirror Empress ward shatter
A distinct original mirror-fragment texture expands and fades at the real boss position only when the final owned Crown Reflection is destroyed and the genuine ward ends. It never fires for the first remaining reflection or repeated phase updates. The effect uses the live phase transition and existing combat FX timing; damage, ward reduction, and reward rules are unchanged.

### V953 — inspect all seven genuine hero attack and move poses
Tap the existing Armory hero spotlight for a large original portrait with the equipped cosmetic, actual hero attributes and skill details. Opt-in attack and movement previews use the exact four runtime frames of that hero and supported cosmetic, including genuinely distinct Moonlight, Ember and Solar Akira art. Unsupported movement variants do not pretend to animate. The view loads only the chosen pose family, returns to idle, frees its timer and frames, and never changes loadout or battle data. The real attack and relocation mechanics remain in actual combat.

### V954 — game-styled tactical Scout panel
The actual next-wave Scout now opens within the same dark/gold native game overlay as character inspection, with real dual-gate pressure, scrollable detailed foe intelligence and a visible Ready/Close control rather than default platform window chrome. Long assault titles wrap inside the logical portrait viewport; no double dialog opens, and scouting does not change the battle, gold or wave. Source verifies the actual regional Siege forecast and real dismissal within screen bounds.

### V955 — native Android Back preserves game context
Disable automatic system Back quit and route the genuine native notification to the current game context. Back releases search or backup text focus without losing entered text, dismisses the actual open game preview or confirmation, returns from backup subpages, or uses the existing paused battle-leave confirmation rather than abruptly exiting. An intentional Back from the simple title screen still exits. Source verifies the actual notification, preserved mastery paste, overlay dismissal, battle confirmation and safe cancellation.

### V956 — original premium Mirror Empress artwork
Replace the previous abstract 64px atlas silhouette with an original newly generated fully painted regal Mirror Empress: indigo/cyan crystalline armor, mirror crown, detailed layered cloak and transparent silhouette. The genuine original is 1254×1254 RGBA with preserved raw-source SHA; the 4096×4096 master is explicitly an enlarged derivative, not native 4K, and the 896×896 transparent runtime sprite is prepared for mobile. The source manifest records exact dimensions and hashes. The actual Codex portrait, boss entrance, field sprite and ward visualization share the new art without changing the real 60%-HP reflection spawn, damage reduction, timings or campaign. This is genuine original artwork, not an enlarged legacy atlas icon.

### V957 — original Crown Reflection guards
Each real summoned mirror sentinel now has its own detailed transparent painted artwork: an angular crystalline helm, blade, indigo armor and reflective cloak, visually distinct from its queen. The original is 1254×1254 RGBA, separately preserved; the 4096px master is an enlarged derivative and the mobile texture is 768px. Both genuine summoned owner-linked guardians share the new sprite without changing the actual ward mechanics or health. The source smoke test checks both guardians and the real ward decreasing and breaking.

### V958 — original Mirror Empress conjuration animation
Four separately drawn, consistent full-body frames show her ready, gather crystal shards, cast with open arms, and maintain her ward. The original 1254×1254 transparent sheet is preserved; each 627×627 source cell is resized into a 768px mobile canvas with safety margins. A 4096px enlarged sheet master is explicitly derivative. In battle the actual 60%-HP reflection event starts the established 0.65-second manifestation FX timer, advances the real art poses, retains the final stance while any linked guard survives, and returns to original idle when both guards are defeated. No extra damage, reflection or changed gameplay timing. The actual Codex preview reuses these same four poses.

### V959 — original Mirror Court battlefield
Mirror Trial now has its own separately illustrated crystal cathedral arena: obsidian floor and subtle inlaid pattern, elegant Gothic mirrored arches and violet/cyan light around the play area. Its original 1402×1122 painting is preserved; the 1920×1536 runtime texture and 4096×3277 enlarged master are explicitly derived. A small dedicated preview loads in Home, Training Hall, daily trial and result; the normal Crystal Abyss campaign remains unchanged. The real route geometry, build cells, pre-placed guardians, trial wave, health and scoring remain unchanged, and the original boss spawn is tested.

### V960 — native signed Mirror Court milestone
Isolated Android touch validation inspects the original Empress and plays her exact four-pose Codex animation; uses actual Back, enters the original Mirror Court battlefield, selects and places seven lawful Spirit Archers, and verifies genuine Empress and Crown Reflection render markers, four actual manifestation frames, the two-to-one prism, final ward shatter and actual 15/15 perfect trial completion. The source contract exercises the same genuine 1/30-second gameplay build with no injected damage. Historical regression, native UI/mastery/Scout, density and Rift coverage continue on the exact new APK; the pacing comparison uses the immutable signed V950 artifact. Original art dimensions are listed in each source manifest, and all 4K masters are enlarged derivatives, not native 4K generations.

### V961 — original Mirror Husk construct
The ordinary Mirror Husk now has a new original sculpted, hand-painted dark reflective obsidian construct: asymmetric crystal plate armor, fractured purple core and a clear non-human silhouette, distinct from knight and queen. The actual original 1536×1024 RGBA is preserved separately; the 4096×4096 square master is enlarged from its crop, and 768×768 transparent mobile artwork drives the real field sprite and Codex portrait. The original unburned defeat still generates two real Mirror Splinters, verified in the Mirror Trial; fire counter and combat balance remain unchanged.

The V950 actual Android evidence exposed a real edge case: when the final early foe died between selecting a skill and tapping its target, aiming remained active into the next build phase with the cancel button disabled. V960 now clears unspent aim when the real wave-clear event occurs, restores build controls and clears the field preview. The actual coached Android test legally builds the upgraded guardian farther along the route and relocates the hero so the touch cast has a legitimate live target instead of racing immediate early deaths. A genuine source wave-clear regression test verifies the interaction reset.

### V962 — original moving Mirror Splinters
Two real fragments released by an unburned Mirror Husk now use a unique original painted crystalline flying shard silhouette, with a purple-black core, cyan reflections and angular fins. Its source is 1536×1024 RGBA; preserve a 4096px enlarged master and compact 640px transparent runtime. Actual creature path movement drives a small hover and route-facing direction, never a separate fake combat movement. The genuine two-fragment spawn, progress, zero bounty and fire counter remain unchanged.

### V963 — real original Mirror Husk gait
Four original separately painted heavy walk poses show its enormous crystal limbs and weight shifts during true route progression. The 1536×1024 original transparent sheet is preserved; each equal 768×512 source cell is prepared on a 768px mobile canvas and the 4096×2731 sheet master is explicitly enlarged. The actual four-frame heavy gait derives from traveled distance and existing route facing, with preparation-only texture prewarming and the same genuine motion family in Codex. All four are observed from the real Mirror Trial spawn, not a fake motion timer.

### V964 — original painted Mirror Husk shatter effect
The actual unburned Husk defeat and two Splinter spawn now trigger a 0.45-second radial painted crystalline fracture, with expanding shards and refracted violet/cyan glass. The 1536×1024 original transparent effect is preserved, the 4096px master is enlarged, and the mobile texture is 768px and lazy-loaded only when needed. Existing original shield-shatter sound is reused, no music or external audio. The effect exists only when the real split occurs; burning still prevents both fragments and this burst. Both visual quality modes show the key actual event.

### V965 — original Mirror Court entrance and crystal shrine
Two distinct premium painted Gothic landmarks complete the actual Mirror Court map: a violet mirror vortex for the enemy entrance and a faceted crystal obelisk for the defended shrine. The true original 1774×887 RGBA sheet has two 887px cells, preserved independently; the 4096×2048 master is enlarged and each mobile landmark is 768px. Both props use the existing cached static terrain layer at the exact real route endpoints and retain the actual live spawn pulse and shrine health arc. Normal Crystal Abyss campaign landmarks remain unchanged.

### V966 — premium mirror art without global startup texture cost
Remove the four premium mirror monster textures from the global preload list. The real field loads only those needed by the actual next wave, including both summoned guard and split fragments/FX; incremental preparation loads at most one texture per interval and immediate Start completes the exact same cache. The Codex uses the exact same runtime artwork, requested when its rows are built. Fresh Home and Sakura are verified not to retain any of the five premium mirror textures. Real image sizes and visual quality are unchanged; actual Android pacing still requires the next paired verification.

### V967 — readable real Mirror Husk fire counter
A live burning Husk now has a small amber indicator showing that its two-fragment split can be prevented while fire remains active. The Mirror Trial hint explains the real counter before the boss arrives. An actual successful fire counter has a separate collapsing amber fracture instead of the violet expanding two-fragment burst, and increments only the new in-battle diagnostic counter, without changing trial scoring, drops, damage, difficulty or saved progression. The source test uses actual Dragon Slash on a real unburned Husk and proves no fragments spawn.

### V968 — harder Crystal Abyss Nightmare has its own mirror finale
The existing optional Nightmare campaign's final three waves now replace two ordinary scouts per wave with real Mirror Husks and one healer with a Lantern Warden, preserving total scheduled enemy count and route geometry. The last generic boss becomes the actual Mirror Empress with her original painted art, genuine summoned guards and ward mechanics. Story, Elite, Siege, the first thirteen Nightmare waves and dedicated Mirror Trial remain unchanged. An earned-gold 16-wave source playthrough with Yuki, mixed Nova/Thunder/Spirit/Frost/Flame guardians, real upgrades and real skill casts wins 3/10 shrine lives and defeats the final Empress plus four total linked guards; difficult but proven beatable.

### V969 — compact actual reflection ward HUD
The Mirror Empress's two live linked Crown Reflections now appear as two cyan segments in the existing boss charge slot. One segment empties when a genuine owned reflection dies; the entire ward meter disappears when the last guard is defeated. The existing boss health bar, regular charge bar, touch field height and actual ward/damage rules remain unchanged. The source test triggers a real ward in Mirror Trial and checks the complete two-to-one-to-zero transition.

### V970 — native Mirror Court premium-art verification milestone
Keep the original HD maps and real mobile-sized art from V956–969. The isolated Android focus harness now navigates to the genuine Flame Guardian via the scrollable roster and verifies three real paid placements, all four moving Husk poses and a genuine prevented split. A separate fresh seven-Spirit formation verifies genuine unburned split, real Splinter sprites, original Court gate and shrine, the Empress and two actual linked reflection guards, all four ward poses, real 2-to-1-to-0 HUD segments and an actual perfect Trial win. The first fire formation is source-proven but is not falsely labeled as perfect mastery. Retain all earlier APK identities; new Android package version 970 compares measured pacing against the immutable signed V950 baseline, with actual Android results required before delivery.

### V971 — original premium Jade Sovereign
The Jade boss now has a detailed original emerald, black and gold emperor painting, jeweled dragon armor, flowing ritual robes and matching ornate staff. The true alpha original is 1199×1312 and separately preserved; the 4096px square master is an enlarged derivative and the mobile art is 896px. The actual in-game Sovereign and Codex/boss portrait use this art, with lazy loading from the real wave queue instead of Home/Sakura. Source verifies real Jade Trial spawn and the original 8%-damage ritual interruption.

### V972 — original four-pose Jade ritual animation
Four separately painted poses of the same jade emperor show the genuine 2.6-second ritual: poised staff, raised gathering gesture, open-palm channel and final jade energy preparation. The transparent original sheet is 1312×1199; each real source cell is about 656×600, resized into a padded 768px mobile canvas; the separate 4096px-long master is an enlarged derivative. The actual remaining ritual timer drives the four rendered poses, the same family can be inspected in the Codex, and both genuine interruption and successful heal return the boss to idle. Source verifies both real ritual outcomes and distinct art.

### V973 — original painted jade ritual and true healing effect
A detailed emerald-and-gold energy ring now grows and rotates under the actual Sovereign during its real 2.6-second ritual, driven by remaining charge and centered on the living boss. The original 1254px transparent image is separately preserved, with a 4096px enlarged master and 768px mobile runtime art. Only the actual completed ritual and real +12% healing trigger the expanding green resolution burst; interruption keeps its own distinct effect. The transparent center preserves combat visibility and queue prewarm loads the texture only when the real Sovereign is upcoming.

### V974 — original painted jade ritual fracture
An actual successful 8%-damage interruption now breaks the visual ritual into a distinct original jade-and-gold outward fracture, rather than sharing the generic skill effect. The original 1254×1254 transparent painting is preserved; a 4096px enlarged master and 768px runtime art use the same queue-local preparation, existing original shield-shatter sound and true half-second impact timing. The charge and heal effects remain distinct. Source verifies one real interrupt fracture and no heal, followed by one actual successful heal and no extra interruption.

### V975 — original Jade Throne dedicated arena
Jade Trial now displays a distinct premium original imperial throne hall, with carved jade and gold edge architecture, warm dragon lanterns and a restrained dark green playable floor. The original 1402×1122 painting is separately preserved, the 4096×3277 master enlarged honestly, the 1920×1536 runtime and 480px gallery thumbnail mobile-appropriate. The real Trial route, fixed two-tower preparation, enemies and rules are unchanged; normal Jade Labyrinth campaign keeps its earlier art. Actual training gallery and genuine Sovereign spawn are source-tested.

### V976 — original Jade Throne portal and defended lotus shrine
The actual Jade Trial entrance now uses an ornate emerald-gold imperial vortex gate and the defended route endpoint uses a visually distinct luminous jade crystal lotus shrine. The 1774×887 transparent original sheet is preserved, each 887px source cell is prepared as a 768px mobile landmark, and the 4096×2048 sheet master is an enlarged derivative. Both images are baked into the existing cached static terrain; actual entrance pulse, health ring, route and gameplay remain unchanged. Other Jade campaign landmarks remain unchanged.

### V977 — original jade paving on true playable routes
The Jade Labyrinth and Jade Throne Trial now use an original subtle celadon stone paving texture with natural jade veining and bronze seams, sampled on real route polygons and cached at terrain resolution. Jade Siege's two genuine lanes retain distinct pale jade and blue-emerald edge/surface treatments so the player can distinguish entry pressure. The original 1254px painting is preserved and the 4096px master enlarged, with a 1024px runtime matching the other road themes. Route geometry, blocked pads, placement, wave and save compatibility remain unchanged.

### V978 — readable genuine Jade ritual race
During the actual Sovereign's ritual, two bars replace the existing compact charge slot without enlarging the HUD: green remaining time and gold real progress toward the 8%-max-HP interrupt condition. The normal charge bar returns immediately when the actual ritual resolves. Mirror Empress guard segments and other bosses keep their previous behaviors. Source checks both half-time and half-interrupt progress before a real successful break, unchanged field height and no new screenshots or artificial damage during normal gameplay.

### V979 — distinct Jade Labyrinth Nightmare finale
The last three optional Nightmare Jade Labyrinth waves replace two ordinary shield escorts with real regenerating Jade Scarabs without adding scheduled enemy count. The final generic boss becomes the actual original Jade Sovereign, with its two genuine damage-interruptible healing rituals, painted four-frame animation, distinct ritual effects and tactical HUD. The first thirteen Nightmare waves, Story, Elite, Siege and dedicated Jade Trial remain unchanged. An actual earned-gold 16-wave source playthrough with Yuki, mixed Nova/Thunder/Spirit/Frost/Flame guardians, real upgrades and real skill casts clears 10/10 and interrupts four actual rituals (the mid-campaign encounter and final Sovereign).

### V980 — native Jade Throne premium-art verification milestone
Separate exact Android package 980 includes the original Jade Sovereign painting, genuine four-frame ritual, distinct successful healing and interruption effects, original throne floor, actual portal and shrine landmarks, road geometry/material and compact tactical ritual HUD. A dedicated Android focus job performs actual portrait inspection and scrolls to the real trial; one legal Spirit Archer formation permits the real four-frame ritual and successful heal (not mastery), followed by a fresh six-Spirit plus Frost legal defense that actually interrupts both rituals and wins a perfect 15/15. Source reproduces both exact fixed-step UI-selected formations. Preserve all earlier APKs and source test/legacy regression jobs; exact Android verification still required before release.

### V981 — legible Mirror Empress manifestation on slower devices
The installed V980 Mirror trial won 15/15, but the software Android emulator skipped pose 2 during the brief 0.65-second animation. Give the four true distinct conjuration poses 0.40 seconds apiece (1.60 seconds total) while the real guard spawn, ward reduction and break timing remain unchanged. The Codex uses the matching animation timing. The actual installed test still requires all four visible combat poses.
The additional source regression samples all four poses at a four-FPS presentation cadence and explicitly checks immediate ward spawn/break. The Android UI focus harness also sends actual system Back on a filled mastery form, checks exact restored bytes, then opens and cancels the real battle leave confirmation without forfeiting the live fight.

### V982 — game-native confirmation panels
The verified V981 screenshot exposed a default gray platform confirmation window on top of the premium battlefield. Replace all three consequential confirmations (leave battle, sell guardian, replace saved formation) with one bounded, dimmed dark-gold game panel and clear contextual actions. The safe action receives initial focus, focus cycles inside the panel, Android Back cancels, and the existing pause/refund/checkpoint callbacks are unchanged. Source tests exercise actual cancel buttons and logical viewport bounds in all three flows.

### V983 — steady tactical HUD during boss encounters
Keep the tactical header in a fixed two-line slot: identity, HP and shield on the first line, genuine charge/ward/counter cue on the second. The original unabridged status remains in the tooltip. Long Mirror ward text no longer changes the battlefield and touch bounds as a boss appears or its guard falls, including zoom. Source measures actual text fit and unchanged viewport rectangles during the real ward lifecycle.

### V984 — authoritative ranked duel foundation
Two independent real Crossroads battles share a fixed hero, 720 gold, ten shrine lives, three matching waves and eight accessible guardian types. The duel owns the two actual simulations and advances them at a fixed 30 Hz; each build window has a fixed maximum, with lawful ready, place, upgrade, sell, priority, move and skill actions. Score comes exclusively from server-owned completed waves, shrine health and kills, with genuine ties; no paid unlocks, client score, client clock or campaign state. Command envelopes are bounded and validated, stale/replayed sequence and injected fields are rejected. This is the testable server-side rules core, not yet an online matchmaking deployment or user-facing PvP menu.

### V985 — persistent server-only seasonal ladder
A separate private dev-server store issues random test player identities, keeps only bearer-token hashes, exposes sanitized public ladder rows, and applies a symmetric Elo outcome (K=32) exactly once per server-owned completed duel. Bronze through Master tiers, wins/losses/draws and leaderboard survive a restart. No player-supplied score or rating endpoint, no campaign/purchase linkage, and corrupt/unsavable state fails closed. This is local development infrastructure; public accounts, secure hosting and real matchmaking transport are not yet activated.

### V986 — genuine two-client network duel and matchmaking
A dedicated headless Godot development service binds loopback only and pairs authenticated players by rating (widening the search window over time). WebSocket clients transmit legal sequenced actions; the authoritative server owns both live battles, broadcasts snapshots and persists the actual Elo result. A disconnected player can reauthenticate and recover the same seat and command sequence within 15 seconds; an expired single disconnect is adjudicated server-side, never from a client score. Test two real loopback WebSocket peers, including rejection of false scores, replay, and reconnect. No external hosting, production auth or public network endpoint is enabled. Development launch: `godot --headless --path shadow-siege-native --script res://pvp/dev_server.gd -- 9080`.

### V987 — playable in-game local multiplayer beta
Adventure exposes a clearly labeled Ranked PvP development mode. A native lobby connects only when requested to the explicit loopback dev server, creates/authenticates a test identity, queries real standings, queues a real opponent, and displays both scores. The dedicated illustrated Crossroads arena renders server snapshots, authentic guardian/hero poses, projectile positions and impact effects, supports touchscreen placement and upgrade/sell/target/move/skill/ready actions, and presents the server-settled Elo result. Back opens a safe native confirmation during a duel. Android's Internet permission is enabled solely for the opt-in local development client. No public endpoint, simulated opponent, fabricated score or legacy campaign modification. Development transport uses the same-device loopback server (or an emulator's explicit adb reverse during testing); production WSS hosting/auth remains separate.

### V988 — exact Android local PvP validation milestone
The signed V988 package adds a ninth independent Android job: a real installed Android client joins a separately running local authoritative Godot server and independent test opponent over an explicit adb reverse loopback. The harness uses actual touchscreen registration, matchmaking, five lawful archer placements, system Back/cancel, genuine server projectile/effect snapshots, real duel outcome and persisted Elo ladder. All eight existing native/installed jobs remain. The test server is never publicly exposed and no user credentials or production account are involved.

### V989 — explicit secure private-beta connection, without deploying a public server
Ranked PvP can optionally accept a user-entered certificate-verified WSS address (wss://domain/pvp). Plain remote WebSockets, embedded credentials and IP-literal TLS addresses are rejected; stored client identities are isolated per endpoint. The dedicated private-beta backend still listens on loopback only, requires a long non-logged invite for new test players, limits request/authentication attempts, and stores its ladder separately from local dev mode. A TLS reverse-proxy handoff is documented, not deployed; live WSS and phones on distinct networks require a chosen host and actual acceptance tests.

### V990 — fairer and more strategic ranked competition
Preseason 2 rules keep the same eight-slot roster size but include Tide Keeper and Glacier Ronin for proven dual-lane tactical defenses. Two distinct genuinely legal formations both complete all three waves with 10/10 shrine and 30 kills; only then does the faster server-measured active combat duration decide the tie. Identical strategies remain a genuine draw. Build, menu, connection and queue time are excluded. Both players see their true combat timers. The changed ruleset and separate versioned test/private-beta stores prevent incompatible clients or old local beta ratings from silently mixing; earlier test files are not deleted.

### V991 — original tournament court and cached tactical terrain
Ranked PvP has its own original gilded obsidian tournament court, with quiet playable floor, lanterns, lotus architecture and a distinct gallery thumbnail. The original art is 1402×1122; the 4096×3277 master is honestly enlarged, and the 1920×1536 mobile image keeps the original source detail. Real two-lane routes use the existing painted stone material with distinct lane tones and genuine gate/shrine locations. The noninteractive static CanvasItem retains its draw commands across high-frequency real network snapshots; only live actors/projectiles/effects and selection repaint. Source checks the actual route geometry, blocked cells, original texture dimensions, input-safe static layer and cache reuse. No change to the server rules or paid balance.

### V992 — real ranked monster animation and ward clarity
Six original illustrated enemy families now use their four genuine movement poses, directly indexed by the authoritative server's movement progress. The visual direction follows the real server lane and route, with stable turns. Shielded enemies display a real ward ring and Sentinel art switches to the broken-ward animation only when the server reports zero shield. No combat, score, rating or ruleset change.

### V993 — authentic ranked projectiles
The original painted arrow, ice bolt and ember bolt now follow the actual server's projectile snapshots and measured motion, with a real origin-to-target fallback when a freshly spawned shot has not moved yet. No decorative projectile timer or local damage simulation. This presentation change preserves ranked rules and scores.

### V994 — original Eclipse Hound
A newly illustrated obsidian Eclipse Hound has four genuine running poses, used by both campaign and ranked combat directly from real movement progress. Codex portrait/movement preview and lazy wave prewarming reuse the same art. The original transparent sheet is 1536×1024; the 4096×2731 sheet is an enlarged archival master, and 768×768 mobile textures preserve the original cell detail. Existing hound stats and tactics are unchanged.

### V995 — invitation-only unranked friend duels
Authenticated players may open a server-generated, single-use 12-hex-character room code valid for five minutes, or join a friend's room. Room membership and rated queue are mutually exclusive. Rooms expire, cancel and clear on disconnection; no lobby or code is publicly listed. Friend battles use the same authoritative gameplay, reconnect and outcome logic but never record an Elo result or change wins/losses/rating. Ranked matchmaking is unchanged. Client protocol supports the room lifecycle; in-game room controls follow separately.

### V996 — native friend-duel search and code screen
Authenticated players can choose a private friend room from a compact secondary section in the PvP arena, create/copy a one-use code, join with a code, or cancel. Ranked and friend controls are mutually exclusive; Back closes the code keyboard or cancels the room before leaving. The real battle header and result clearly say unranked and no RP change, never imply a rated result. Existing ranked ladder stays separate.

### V997 — exact personal ladder standing
The authoritative ladder returns each authenticated player's exact personal position and population, even below the displayed top 100, using the same rating/name tie ordering. Current tier, next threshold, RP remaining, and true games/wins/losses/draws are derived from persisted server records, without exposing identities or token hashes. No change to rating calculation.

### V998 — ranked identity and meaningful progression
The PvP lobby now presents a tier-colored personal global standing, actual RP remaining to the next tier, a compact promotion progress bar and highlighted own leaderboard row. The server response, not client estimates, supplies rank and progress. Authenticated players no longer see disabled connection/setup buttons; private room and ladder remain visually separate. The established real-network UI test confirms 1000 → 1016 RP and 150 → 134 RP to Silver after genuine victory.

### V999 — actual Android friend-duel evidence contract
Added debug-only touch/standing markers and an independent CI friend opponent that creates a true server room. The installed Android scenario joins using a real one-use code, dismisses the keyboard with Android Back, places actual guardians, wins via server-authoritative combat, and verifies 1000 RP and personal rank progress remain unchanged. It is prepared for the next signed APK's isolated emulator job; source room and ranked UI checks remain in place. No public hosting.

### V1000 — signed native competitive milestone candidate
Distinct side-by-side package com.shadow.siege.nativev1000test, version code 1000. Includes authoritative Preseason 2 ranked duels, original tournament court, actual painted flight and enemy gait art, Eclipse Hound in campaign and ranked combat, secure opt-in private beta endpoint, one-use unranked friend rooms, personal ladder standing and promotion progress. Existing campaign and historical saves remain untouched. Native CI verifies source, exact signed package, broad installed offline regression, original boss/arena/HD/pacing evidence, actual ranked Android 1016 RP and personal promotion, and independent real friend Android match with unchanged 1000 RP. No public server, physical phone or production monetization claimed.

### V1001 — bounded real multiplayer concurrency check
A source-level test exercises the existing 16-client beta cap with 16 separate real loopback WebSocket peers, 8 simultaneous isolated matches, genuine guardian placement/combat, exactly 8 persistent outcomes and no rating inflation. One local run measured p95 6.26 ms for poll plus tick while all eight matches were active. The measured local accelerated poll/tick duration is a development signal, not internet latency or production capacity. The current cap is intentionally unchanged until real hosting and load verification.

### V1002 — private operational health for hosting
The loopback backend tracks aggregate live peers, matches, queue/room counts, real successful snapshot byte counts/peak, and active simulation ticks over budget. The opt-in beta wrapper logs only these counters once per minute, with no personal names, bearer tokens, invitation codes or public metrics endpoint. Real sixteen-client source test checks their consistency; this prepares host sizing without deploying or increasing capacity.

### V1003 — Lantern Warden and genuine ranked support links
Original four-pose Lantern Warden art replaces the static glyph in campaign and ranked combat, with the same art in Codex and lazy wave prewarm. The original transparent sheet is 1312×1199; its 4096-pixel-long master is enlarged, and runtime canvases preserve original cell detail. Ranked server snapshots now provide only actual live Lantern Warden links from the existing ward-source rule; the link visibly disappears when frozen, muted, defeated or out of range. No change to unit stats or damage.

### V1004 — original Obsidian Titan heavy gait
Four distinct original heavy-stomp frames give the existing armored Titan a larger, readable silhouette in campaign and ranked combat; the same art appears in Codex and lazy wave prewarm. The real shield state still drives the visible ward ring. The 1312×1199 transparent source is preserved, the 4096-pixel-long archival master is enlarged, and 768px runtime canvases keep original cell detail. Stats, targeting, movement/collision and balance are unchanged.

### V1005 — authentic Dragon Slash and melee effect artwork in PvP
The ranked arena reuses the original painted Dragon Spirit, rune ring and sword crescent artwork, tied solely to server-reported real hero/guardian attacks. A true Akira cast now carries a bounded list of actual hit contacts and the real effect lifetime, with a synchronized ring, eruption and contact sparks; empty or unrelated skill effects never trigger the original dragon visual. Art prewarms only once a real arena is entered. No local damage or altered combat rules.

### V1006 — real server-synchronized ranked combat sound
The authoritative battle's existing combat sound signal now produces bounded, seat-specific event IDs in ranked snapshots. Clients consume each event only once, ignore stale events and discard reconnect history. The native ranked lobby reuses the same original non-melodic combat SFX and saved mute/volume settings as campaign, with the existing per-family audio rate limits. Genuine placements, attacks, skill impacts and shield breaks now sound in ranked combat without local simulated damage or replaying every snapshot.

### V1007 — persistent competitive result presentation
The PvP screen now keeps a native framed victory/defeat/draw result card separate from the asynchronously refreshed ladder. The card shows the actual signed RP change and total or unranked result, correctly distinguishes faster-clear tiebreak/forfeit reasons, and remains readable within the Android-style portrait viewport. The own-row standings still update independently; no fabricated rank or victory.

### V1008 — private real ranked match history
Authenticated players can retrieve up to twelve of their own most recent persisted ranked results, with genuine outcome, opponent name, signed RP, rating after the match, score and finish reason. New results store a private ordinal for reliable chronological ordering; older schema-1 results retain their Elo and are counted separately without invented chronology. No match/account ID, token, or other player's history is exposed; private friend duels remain excluded.

### V1009 — native competitive history tab
The authenticated ranked lobby now shares the existing scroll region between the season leaderboard and a private My Matches tab. Framed outcome cards display the actual opponent, RP change, post-match rating, wave/shrine/kill score and finish reason; unknown-order legacy matches are explicitly counted, not presented as recent. Android-style Back returns to the ladder before leaving the mode. Asynchronous ranked refreshes cannot replace the open history view; the separate friend workflow and portrait touch targets are preserved.

### V1010 — competitive history Android milestone candidate
The side-by-side native test package com.shadow.siege.nativev1010test adds the persistent victory card, original Lantern Warden and Titan art, server-synchronized combat audio, real Dragon Slash contacts, private ranked history, and operational concurrency checks. Installed Android ranked validation now requires a genuine visible match-history card showing +16 RP and 1016 total after the actual duel, then hardware Back restores the ladder; the independent friend-room test requires an empty ranked history after an actual unranked win. Debug evidence markers never log private beta identities. Signed emulator verification is required before delivery; public hosting and production monetization remain separate.

### V1011 — live competitive opponent and score lead
The actual server-issued opponent profile is now visible during a duel, showing the selected player's displayed identity rather than an anonymous label; only name, rank tier and starting RP are retained on the client. The HUD indicates the current lead using the exact authoritative wave/shrine/kill score ordering and keeps active combat times visible. It never predicts the winner or treats time as a tiebreak until the server finishes. Opponent identity is replaced on reconnect and cleared on match completion or origin change.

### V1012 — signature PvP rival key art
The arena lobby now opens with original illustrated red-and-lunar samurai rivals in a moonlit tournament hall rather than a cropped empty floor texture. The original source is 2172×724, the archival 4096×1365 derivative is explicitly enlarged, and the detailed 1536×512 runtime header is formatted for the actual portrait lobby. A gold nine-slice primary duel button makes the gameplay entry unmistakable. The same real connections, friend flow, ranked history, and viewport bounds remain in place.

### V1013 — coherent painted dual-lane road layers
The static competitive terrain now computes the exact union of both real lane paths, paints all connected road foundations before placing unique stone textures, and renders shared tiles in warm gold. The former second-lane solid strip could obscure the first lane's already-painted stone at the convergence; the new ordered passes preserve the complete textured route and cover every actual road cell once. Path geometry, blocked cells, targeting, and static cache reuse remain unchanged.

### V1014 — readable competitive guardian portraits and forged action frames
All eight fair-kit roster buttons show a tight original-art portrait cropped from the actual sprite's alpha bounds, without changing combat sprites or poses. Larger icons, shorter names, full-name/role tooltips, role-colored frames and a clear selected gold border make mobile deployment easier to read. Hero and battle actions use the existing original nine-slice ornate frames. The true cost, eligibility, placement/targeting, two rows of controls, and portrait viewport are preserved.

### V1015 — live tactical range and honest upgrade/sale economy
Ranked snapshots now carry each deployed guardian's actual server-calculated range, legal next upgrade price and real sell refund. Selecting a guardian displays a subtle range overlay accurately transformed for rectangular mobile tiles, its level and range, the exact affordable upgrade cost (or MAX), and expected refund. The test performs a real legal upgrade and sale, confirms actual gold and reach changes, and ensures the ring disappears when sold. Older peers lacking additive fields retain generic controls and no invented range; no client-side scoring or damage.

### V1016 — authoritative competitive wave scouting
Both players now see the actual upcoming monster counts per entrance, with the most important real queued threats prioritized during build. While a wave is active, the same server-owned route planner reports genuinely unspawned and active enemies per gate. The complete queued type breakdown is available as a detail tooltip. Forecasts are cached per build wave, no opponent formation is exposed, and older clients/servers can ignore the additive fields.

### V1017 — practice the real competitive arena without internet
The PvP lobby now offers an explicitly offline, unranked practice entry even with no configured server. It uses the actual Crossroads routes, three wave queues, 720 starting gold, ten shrine lives, twelve-tower capacity and exact eight-guardian competitive kit. No simulated opponent or ladder claim; practice has no ranked, campaign or Crossroads mastery rewards and does not overwrite campaign preparations. The original broader Crossroads training remains unchanged.

### V1018 — genuine competitive hero movement and route echo
The ranked client now receives a bounded authoritative movement event from the actual accepted hero relocation, showing the four existing original Akira move poses at the real destination and a short echo only along connected road edges. Existing genuine swing animation takes priority. The server ages visual cues during preparation instead of freezing them until Ready, without advancing combat time, damage, skill cooldown or score. Both players retain isolated positions and identical gameplay rules.

### V1019 — honest live reconnect countdown
The server now includes the actual remaining opponent disconnect grace in its own snapshots and emits a match-scoped reconnected event when that exact seat returns. The duel HUD visibly reflects the real countdown and immediately restores competitive scoring on reconnection; the local player's reconnect notice correctly distinguishes private beta from loopback testing. The ranked network test actually drops, reconnects and later forfeits a peer, checking the authoritative countdown and clearing behavior. No connection-latency guess or fake status.

### V1020 — premium competitive mobile milestone candidate
Distinct native Android package com.shadow.siege.nativev1020test includes the original rival header, readable portraits and action frames, seamless dual-lane stone, server-owned tactical forecasts and range/upgrade/refund previews, genuine competitive hero relocation, true reconnect countdown, and exact-kit offline practice without RP or saved-progress changes. The next Android network scenario first opens real offline practice, restarts without data clearing, joins the independent test opponent, performs a real hero relocation and requires actual rendered movement and range markers before verifying the real win, history and ladder. The unchanged eight-tower fair kit and all earlier regression checks remain mandatory. No public server or physical-phone test is claimed.

V1021: a distinct Moonbridge competitive simulation, with long Moon District market road and shorter north bridge merging by the shrine, five blocked cells, identical fixed resources/kit/waves for both seats, and its own explicit ruleset identifier. Two actual legal perfect victories score 3 waves, 10 lives and 30 enemies; identical formations draw, swapping frost and archer changes active combat time (1795 vs 1885 ticks). Default Crossroads protocol, existing matchmaking, ladder, campaign and saves remain unchanged. Moonbridge is not yet selectable or deployed online; the source foundation is tested before the new practice and client capability surface.

V1022: the native PvP lobby offers Sakura and Moonbridge offline practice side by side, no RP, no connection required. Moonbridge uses the actual tested competitive terrain, 720 gold, ten shrine lives, fixed eight-guardian kit and three full waves with live enemies. Real native practice cleared 10/10 and 30/30 kills with lawful placements and earned resources, returned directly to the PvP lobby, and preserved campaign, formation and independent mastery backups. The original Crossroads practice and actual ranked/friend network UI regressions pass. Moonbridge is not yet an online choice.

V1023: Moonbridge has its own original painted moonlit canal courtyard, shown by the actual offline practice and the separate network-ready terrain renderer. Exact routes and shared stone mask come from the same authoritative map definition; cached background, ice-blue stone/landmark art and warm shared path retain readability. Original 1402×1122 PNG is preserved separately; runtime WebP uses the original dimensions with high-quality texture import, and the 4096×3278 archival derivative is explicitly enlarged, not native 4K. The master is excluded from Android exports. The original Crossroads/campaign terrain and combat rendering regressions pass. Online Moonbridge selection is not yet enabled.

V1024: additive authenticated arena capability handshake over real WebSockets. The server advertises supported rulesets, new clients acknowledge only advertised Moonbridge support, and legacy-shaped authentication responses trigger no new commands. A pre-auth or unknown-ruleset request is rejected; capability is connection-local, resets at disconnect, and is renegotiated after real reconnect. Legacy Crossroads clients, production-like invite gate, private rooms, ranked results and 16-client/eight-match concurrency still pass. This prepares compatibility checks for Moonbridge friend-room selection; it does not yet activate a different online map.

V1025: actual Moonbridge friend-room network support, unranked only, guarded by both clients' negotiated arena capability. The room remains available if an older client attempts to join; an older authenticated client cannot receive the different map, submit actions or extend the reconnect deadline. A supporting client can reconnect with the same seat and authoritative state after the capability acknowledgement. Real two-client Moonbridge gameplay produced projectile flight and a genuine victory, with unchanged persistent Elo, history and ladder; all seven focused network/render tests passed, including legacy Crossroads and eight simultaneous ranked matches. The native renderer selects the snapshot's exact ruleset; the existing friend-room UI still creates Sakura until the next explicit map-choice step.

V1026: two native friend-room creation choices on one row, Sakura and Moonbridge, with the second shown only after actual server capability acknowledgement. The room card names the selected map, keeps the real copyable code, and hides creation controls while hosting. Older servers retain the original room button. Real native two-client friend UI test selected Moonbridge, verified its painted renderer and exact routes, used screen-touch placement, saw live projectile combat and won without ranked/campaign changes. Fixed a real room-label assertion before publication; the focused legacy friend, ranked, offline and network tests remain green.

V1027: actual V1020 Android captures showed the units were visually too small. Painted guardians now render with a 1.25-tile canvas rather than 0.99 (+26% linear size), Akira 1.48 rather than 1.24 (+19%), with larger distinct mobile enemy silhouettes. All original pose canvases retain a common ground anchor; health bars move above the enlarged foe and clamp at the top edge. Actual art alpha-height regression confirms a visible sword pose and archer silhouette, unchanged authoritative guardian range and resources. Six focused tests pass; this is a source-verified rendering improvement awaiting exact Android visual comparison, not a claim of new 4K source or faster FPS.

V1028: replace the single text-heavy PvP resource line visible in V1020 evidence with four compact native illustrated HUD cards (wave, gold, shrine and defeats). Existing original HUD icon assets, restrained distinct colors and low-shrine warning are driven solely by the actual authoritative snapshot. The cards are measured inside the native viewport in a true two-client UI test; all five focused ranked/friend UI, scout and tower snapshot tests passed. The opponent score, forecast, touch controls and battlefield remain intact; exact Android presentation awaits the next APK.

V1029: prepare the exact installed Android Moonbridge validation. Debug-only actual terrain draw reports the selected ruleset, texture dimensions and unique road coverage; actual visible HUD card and legal map-specific touch markers do not publish secrets. The independent headless CI opponent now supports Moonbridge after authenticated capability acknowledgement and creates a genuine private room, verified on a separate loopback server process. Five focused native ranked/friend/map tests pass; existing Crossroads markers remain. The next APK must validate the new controls and paint in the installed Android emulator.

V1030: independently signed Android milestone with Moonbridge as a genuine new optional friend arena and offline practice, larger grounded original actors, and compact illustrated authoritative HUD. A new eleventh installed-emulator job must test actual Moonbridge offline art/kit, actual private room creation and cancel, a true independent network friend code, exact painted arena draw and four visible resource cards, five legal touches, live arrows and impacts, actual victory at unchanged 1000 rating and empty ranked history. Existing ten jobs remain active, including Crossroads ranked/friend, saves, boss/terrain cases and pacing. Source verification, APK identity, ARM64/x86_64, actual imported Moonbridge payload and exclusion of its upscaled archival master are gated; no public server or physical-phone test is claimed.

V1031: private match history now displays the arena recorded in the trusted server result, with an explicit “Not recorded” label for an unknown or missing historical map. The current ranked Sakura card and a separately simulated future Moonbridge ranked result retain their actual arena identity after reload; old rows without a ruleset are not invented. The history projection still exposes no account IDs, match IDs, tokens or global ordinals; actual ranked and unranked network/UI regressions pass. No ranked map rotation yet.

V1032: server-controlled optional mixed ranked pool, with its own explicit version capability beyond Moonbridge friend support. Only two players who both request the mixed pool may receive Moonbridge, alternating with Sakura for eligible matches; if either uses the standard queue, the match remains Sakura. No client chooses an arena or submits a score. Actual two-client Moonbridge ranked victory awards +16, next eligible match is Sakura, mixed/standard fallback is Sakura, and the actual persisted history names both maps. A V1030-style client with valid credentials and unranked Moonbridge capability cannot receive or act on the new ranked map or extend its offline deadline; a capable reconnect succeeds. Six focused networking, history and concurrency validations pass. UI remains standard queue until explicit mixed selection is added.

V1033: the native ranked lobby exposes Sakura and Mixed on a single row only when the server has acknowledged the separate ranked-mixed capability. Standard queue stays the default and old servers show the original button. Both players must opt in to permit alternating Moonbridge/Sakura; the tooltip explains Sakura fallback and the same seasonal ladder. Native UI test used real mixed control, cancel, new search, actual touch placement in the original painted Moonbridge, genuine ranked victory +16 RP, and private history showing Moonbridge while campaign data remained unchanged. Five focused tests pass.

V1034: a native “Copy match result” action lets players manually share genuine PvP scores. Match arena, actual outcome, three authoritative score components and ranked RP change come from the terminal server event; private friend results explicitly say no RP change. No opponent identity, account/match IDs, invite codes or connection details are included, and nothing is posted automatically. Unknown arena rows cannot produce a fabricated share result. Actual ranked Moonbridge and friend Sakura UI tests verified visible controls, true result text and native copy action; four real-network UI tests pass.

V1035: original six-tier heraldic crest atlas (Bronze through Master) with distinct metallic color, silhouette and rank ornaments. The actual SVG is imported by Godot and inspected as a rendered PNG; the profile card selects only the authenticated server tier, uses cached atlas regions, and binds real rank progress. It hides while disconnected and never invents a badge for an unknown tier. Actual native ranked, mixed, friend and offline UI tests pass (five), including rank crest atlas bounds and actual Bronze standing.

V1036 corrective Android milestone: V1030 installed and drew real Moonbridge art, but all three PvP emulator validations stopped because a conditional literal produced an untyped Array assigned to Array[Vector2i] inside Android-only diagnostic reporting. Failure logs show the precise report_pads exception; no V1030 APK was delivered. The correction builds the typed pad list explicitly and invokes the *same* legal mobile target/HUD helpers from real Crossroads ranked, Moonbridge friend and Moonbridge mixed-ranked native tests, rather than skipping the Android-only path. All six focused real-network tests passed; the independent mixed opponent actually negotiated and queued in an isolated loopback process. New signed milestone preserves all eleven previous validation jobs and adds a twelfth, actual mixed-ranked Moonbridge touch deployment, real projectile combat and +16 Elo/history on installed Android. Original ranks, copyable result and new crests from V1031–V1035 are included. No public server or physical-phone result is claimed until separately verified.

V1037: actual rank promotion presentation. The authoritative ladder now returns the pre-match tier alongside the true post-match profile and rating change; no extra database schema or invented rank. Native result card shows the new tier crest and “PROMOTION” only when the server confirms a real upward transition (or a discreet new rank on demotion), never for private practice, unranked duels or legacy results without the field. Isolated test ladder earned near-Silver ratings through completed authoritative duel objects, then actual two-client Moonbridge screen-touch victory crossed the real 1150 threshold and displayed Silver. Five focused native tests passed.

V1038: the competitive Obsidian Titan's real shield has a separate visible meter and shield arc based on the authoritative actual maximum. The client renders a short shatter burst only when an observed living Titan's real shield transitions to zero, capped at four effects and timed by server ticks, never calculating its own damage. Real legal 3-wave ranked board test observed the shield and its actual break, repeated snapshots did not duplicate it, and the board won. Five focused renderer/network tests passed, including 16 real clients; no gameplay stat changed.

V1039: competitive Lantern Warden now visibly distinguishes genuine allied protection (gold double aura, actual linked count) from actual Prism suppression or freeze (broken muted/frost aura). The server exposes only its own living board's real ward state; clients never infer protection from a decorative radius. Real three-wave duel used an optimized legal Prism support-priority placement, observed valid linked allies, then actual suppression without links, and won with 10/10 shrine. Six focused tests passed, including 16 real clients. An initial typed-boolean parser issue and a placement that never reached the Warden were corrected locally before publication.

V1040: exact signed milestone including authentic promotion, real Titan shield break and visible Lantern Warden linked/suppressed states. Actual legal tactical source strategy now asserts every placement and upgrade used by the installed test: six initial guardians, Prism support targeting, earned Ember reinforcement, Glacier and archer upgrade; the real duel observed both Warden protection and suppression, authentic Titan shatter and won 10/10. Debug-only actual drawing markers and legal tactical coordinates originate from the same renderer/helpers tested in native UI. A thirteenth independent installed Android job is prepared to verify the tactical duel, real reactive effects, real unranked victory and unchanged ranking; all twelve existing V1036 jobs remain. Six focused source checks and stricter actual tactical plan passed. The full source suite and installed emulator are still required for delivery.

V1041: genuine competitive Titan arrival spectacle, triggered by two actual distinct authoritative heavy-enemy spawns. The client displays a short gold arrival burst and gate-specific warning, and plays the existing original non-musical boss-arrival SFX from its own server sound event; no damage, movement or score timing changes. Arrival records are bounded and sent only while active; maximum shield is transmitted only for Titans, not every basic enemy. Actual legal 10/10 duel verified both arrival IDs and sounds, no duplicate replay, and six focused tests passed. Same local accelerated 16-client benchmark delivered ~13.20 MB aggregate snapshots vs ~13.61 MB in V1039, without claiming Internet performance.

V1042: Thunderforge, independent third experimental competitive arena using the Crimson Shrine market route plus a new northern bridge and five blocked pads. Both players receive exactly 820 gold, ten shrine lives, three waves and the same fixed kit. A real Tempest King replaces the final second Titan; its two actual charge/dash phases must be grounded with slow/freeze. Two lawful strategies both won 3 waves/10 lives/30 kills and grounded Tempest twice on each seat; identical formations drew (1849 active ticks), differing frost/archer placement genuinely won on combat time (1756 versus 1849). Existing online advertised rulesets and campaign data remain unchanged. Five focused native checks passed. Thunderforge is a tested simulation foundation, not yet selectable offline or deployed online.

V1043: Thunderforge now selectable as a third compact native offline practice choice, clearly boss/no-RP. Original storm-forge courtyard art (1402×1122 source PNG saved separately, runtime WebP at native dimensions, enlarged 4096×3278 archival master excluded from export) drives actual solo field and network-ready renderer. Played the full native three-wave boss trial, actual Tempest King grounded twice, perfect 10/10 and 30/30, returned to PvP lobby and preserved campaign/formation/mastery. Existing Sakura and Moonbridge practices and real ranked UI pass; six focused checks and the exact high-quality texture reimport check succeeded. Still offline only; third network capability not yet advertised.

V1044: replace the Tempest King's old tiny atlas illustration with original transparent painted boss art, visible in actual Thunderforge combat, the Codex/scout portrait and the separate network-ready battle renderer. Source 1219×1290 original alpha PNG preserved separately; proportional 896px mobile canvas with safe edge margin and an explicitly enlarged 4096px archive, not native 4K. Lazy prep loads the texture only when needed, ground shadow/large boss presentation match actual position. The full native boss-fight test observed the actual present painted Tempest, both real groundings and a perfect win. Existing art/cache/boss and practice regressions passed; the new boss currently uses the painted idle pose, not fabricated attack animation.

V1045: four genuinely different original Tempest King action poses (anticipation, raised charge, forward dash and grounded recovery), generated with the original boss as reference. The 1254² transparent source sheet is separated by its actual four disconnected alpha components, preserving the crossing weapon, with common proportional scale and foot baseline on 896px mobile canvases; the 4096² archival sheet is enlarged, not native 4K. Authoritative battle state selects the actual pose (charge time >0.60, later charge, dash, recovery), the campaign/Thunderforge field and network-ready renderer use the same textures, and Codex explicitly previews the real family. Legal all-damage Thunderforge scenario observed all four actual states with 62 active dash ticks (no slow/freeze), while previous control strategy truly grounded both charges; six focused tests plus exact reimport check passed. No combat timing or statistics changed.

V1046: genuine Tempest charge ring and electrical arcs, directional dash wake following the actual connected road edge (including vertical bends), and a distinct grounding shatter cue only during a short server/solo visual timer set by the real interruption. Existing original non-musical boss charge and shield-break SFX trigger from the same actual gameplay transitions. Shared native effect drawing is used by campaign and the network-ready renderer; authoritative snapshot carries only real tempest effect timers. Six focused tests passed: all four actual poses, real charge/dash state from legal all-damage strategy, genuine grounded state from control strategy, both interruptions and perfect boss practice, no combat timing or save changes.

V1047: Thunderforge friend-duel server support is now real but unranked only. The server and client negotiate a separate authenticated per-connection capability; older Moonbridge-only clients cannot join or resume Thunderforge, submit actions or consume its room. Ranked routing remains only Sakura/Moonbridge. A real independent two-client loopback duel used the actual 820-gold map and Tempest King, deployed legal formations, observed actual boss state/groundings twice and achieved genuine victory with unchanged Elo and history. Six focused tests passed, including legacy and 16-client concurrency. Native friend UI still defaults to its existing two choices until the separate Thunderforge create control is added.

V1048: Thunderforge native friend-room choice joins Sakura and Moonbridge in one compact row only after the separate authenticated server capability is acknowledged. Real room card identifies Thunderforge, native battlefield uses the genuine original painted forge and animated Tempest King, all seven initial legal pads and two tactical reinforcement pads are available. Real two-client UI test created the room, deployed by actual screen-touch, moved Akira, grounded Tempest twice, won and could copy the actual unranked result identifying Thunderforge. No Elo/history/campaign mutation. Five focused native UI and practice regressions passed; public hosting remains separate.

V1049: optional expanded ranked mixed pool adds Thunderforge only when both users explicitly opt into the third arena and negotiate its separate ranked capability. The server rotates Thunderforge → Moonbridge → Sakura for mutually expanded searches; two-map mixed and standard Sakura fallbacks are preserved with independent counters. Older Thunderforge friend-only clients cannot resume ranked Thunderforge, inject commands or extend grace. Actual two-client competitive boss victory grounded Tempest twice, awarded +16 Elo and recorded the true arena; subsequent real matches followed the three-map rotation and two-map fallback, zero-sum rating retained. Six focused validations passed. The expanded option is server/client-ready; native UI still sends the existing two-map request until V1050.

V1050: native mixed ranked now offers three compatible arenas when the server acknowledges the expanded pool; old and standard clients retain fair two-map or Sakura fallback, with no paid advantage. The real native expanded ranked UI test won Thunderforge against an independent rival, grounded actual Tempest twice, +16 RP/1016 and recorded real map history; six focused checks passed after waiting for both independent clients' final responses. All legal initial placements, earned reinforcements and upgrade in the exact Thunderforge plan succeeded in both actual 10/10 strategies. The next signed Android milestone preserves all thirteen preceding checks and adds a fourteenth actual installed expanded-ranked Thunderforge trial: offline boss practice, original painted arena, actual 820-gold identical ruleset, genuine hero relocation and legal touch commands, real Tempest grounding draws, genuine win/rank history. The independent CI process actually queued expanded ranked mode. APK payload verification includes original-sized Thunderforge backdrop and all five authentic Tempest art textures; enlarged masters remain excluded. No public hosting or physical-device claim.

V1051: connected painted PvP roads replace heavy individual tile outlines, with boundaries derived from actual consecutive route edges rather than nearby cells. All three arenas keep their exact path union and legal placement rules; shared approaches are visually joined while unrelated adjacent lanes retain clear borders. Painted stump, cargo and rock obstacles replace oversized X-only blocks, with small readable blocked badges. Static terrain caching remains independent of combat snapshots; all three topology contracts and native terrain, Moonbridge, Thunderforge practice and expanded ranked UI checks passed. Android visual comparison remains pending.

V1052: subtle gold deployment sockets guide actual ranked and friend-duel placement without turning the illustrated arena into a grid. Hints follow the current authenticated snapshot, available gold, fixed shared twelve-guardian capacity, exact legal road/blocked/occupied cells, and selected guardian. They disappear during hero movement, skill targeting, pending network commands, tower inspection, disconnected or finished boards. Real every-cell placement comparison passed on all three arenas. Actual native expanded ranked UI verifies hint visibility and disappearance through legal touch hero movement and deployment, then genuine twice-grounded Tempest boss victory and rating result. Five focused source checks pass; installed visual and mobile performance validation pending.

V1053: in live ranked duels the rival's actual authenticated rank crest and RP now remain visible on the compact combat HUD rather than hiding in a hover tooltip inaccessible on mobile. The real score remains readable alongside the badge, including a maximum-length player-name fixture; full rival name and actual score remain in its detail tooltip. Friend duels and legacy/missing rank profiles do not invent or reveal a competitive badge. Real native two-client ranked and friend UI matches, expanded Forge match and Silver promotion regressions pass, including maximum-name text-width and combat-button bounds checks. Android visual verification pending.

V1054: the Obsidian Titan now keeps an actually fractured armour silhouette after its real shield is depleted, rather than returning to an identical intact walking image after the transient shatter effect. Four distinct original painted walking frames share the existing 768px gameplay canvas; original transparent 1263×1246 sheet is preserved separately and the 4096×4041 archival sheet is enlarged, not native 4K. Original shielded art and exact combat state are retained, with the new fractured family selected by actual current shield in campaign/practice and network renderer. Campaign prewarm follows the real Titan wave queue; PvP prewarms only on its real Titan forecast. Six focused source checks pass, including genuine three-wave PvP shield break and victory, identical campaign/network art, actual Warden suppression, boss arrival and independent Forge UI. Exact high-quality texture reimport and two focused shield regressions passed; mobile art and pacing validation pending.

V1055: the legal gold deployment sockets now have their own non-interactive static canvas behind the authentic combat actors and above painted terrain. Repeated authoritative snapshots no longer rebuild the same hint draw commands; only actual changed socket cells or a resize invalidate the overlay. Exact all-cell placement contracts on all three arenas and 30 unchanged snapshots per board, static terrain and road coverage, real two-client ranked and expanded Forge touchscreen duels passed. Same appearance, timing and server rules; actual Android visual/performance comparison remains pending.

V1056: Thunderforge's authentic final-wave forecast now prominently names the actual Tempest King and the slow/freeze counter, instead of omitting that boss from the priority list. During a live authoritative charge, dash or grounding the compact combat HUD changes to the actual snapshot warning or success; no simulated client timer, fake boss or extra gameplay effect. Incoming lanes remain visible, active counts available in the detail, and other waves keep real regular threats. The genuine two-client expanded ranked match verified the final-wave warning and actual grounded HUD before its real +16 RP result. Five focused native source checks pass, including forecast, ranked and friend matches, Silver promotion.

V1057: authentic competitive tower hits now have the same distinct visual identities as the native campaign. Glacier’s real strike uses the painted ice crescent; Tide uses the painted water pulse constrained to the real radius; Prism’s real target receives a layered emerald beam; Thunder cast and each actual chained jump render distinct lightning bolts along their true endpoints. The renderer uses only authoritative attack effects and their lifetimes; no new damage, fake hit or timing. Legendary art textures warm only after actual relevant guardian placement. Five focused checks pass, including legal competitive gameplay that naturally produced all five effect types, true arrow/Dragon Slash, Titan shield loss and actual expanded ranked Forge victory. Android effect-draw verification pending.

V1058: season ladder rows are now illustrated competitive cards with the actual rank crest, position, player name, RP and win/loss/draw record. The player's own row is visually highlighted; long names stay inside their allocated column rather than pushing the rating off-screen. The public table remains authoritative server ordering, not a simulated leaderboard, and private match history stays distinct. Five focused real native matches pass, including actual #1 Bronze / 1016 RP / 1W result, proper own-row highlighting, actual Silver promotion, expanded and mixed ranked history and unranked friend isolation. Android visual verification remains pending.

V1059: exact Android evidence hooks are tied to the actual painted connected-road draw, visible illustrated obstacles, actual gold-socket overlay draw and hide, genuine fractured Titan texture render, actual rival rank and visible authoritative leaderboard card, and real Tempest forecast/grounded HUD. They do not simulate gameplay or produce logs on Home, and remain debug-only. Existing true guardian-effect draw markers are retained. Six source regressions passed, including exact roads, socket cache, actual Titan and guardian impacts, real ranked game and real expanded Forge touches. These checks prepare a strict installed visual contract for V1060.

V1060: next signed standalone Android milestone consolidates connected illustrated roads, legal cached deployment sockets, actual rival and illustrated ladder ranks, persistent original fractured Titan poses, authentic Tempest forecast/grounded HUD and painted competitive guardian spell effects. Fourteen Android jobs are retained; exact tactical and Forge installed interactions now additionally require the real connected-road and socket draws, actual rival rank, authentic fractured Titan and Prism/Tide/Glacier draws, live Tempest forecast/grounding, and visible authoritative #1 1016 RP illustrated ladder card. Source exact tactical plan wins with 10/10, naturally observed 240 Prism, 78 Tide and 17 Glacier active effect ticks plus actual fractured Titan. Android packaging verifies all four new mobile imported textures, exact native ABI/signature/version and excludes archival masters. Python/YAML/shell checks are green; the complete 522-test source run and installed Android verification are required for APK delivery.

V1061: the ranked search screen now displays the actual server-confirmed elapsed search time and personal rating window as it expands from ±100 to ±600 RP. Matchmaking still uses the exact existing shared eligibility function and closest eligible rival, including wider windows from longer-waiting rivals. This is not a fabricated wait estimate. Authenticated clients explicitly negotiate optional telemetry; legacy clients receive no unsolicited telemetry and still compete on the original rules. Cancellation, restart, actual match and reconnection clear the transient search information. Six focused regressions pass, including actual native UI countdown/status, real 150-RP match after 10 seconds, raw legacy isolation, true network/auth/reconnect, mixed/Forge rotations, and native Forge victory.

V1062: actual PvP Akira sword swings and guardian attack poses face their real chosen target, rather than always facing right while the effects fly left. The authoritative battle supplies sparse left-facing orientation for its real active swing, archer draw, blade strike, Prism, Tide, Thunder and Glacier poses using the same direction data as campaign. Legacy clients omit the field and keep the previous right-facing default; idle and relocation behavior stay unchanged. Seven focused tests pass, including real two-seat sword and archer swings in both directions, actual four tactical guardian pose directions, projectile/skill effects, expanded Forge network game and 16 real-client concurrency (13.23 MB aggregate local accelerated snapshots, eight isolated persisted results, no rating inflation). Android draw confirmation remains pending.

V1063: actual PvP result cards now show three illustrated score comparisons (waves cleared, shrine health, KOs) immediately after either rated or friend match rather than only in history. Values are validated integer results from the trusted server, oriented from the player's actual seat; missing or invalid legacy scores are not invented. The actual share text and private history preserve the same score. A real Silver promotion layout check exposed a wrapping label collapsing to 1px and inflating the result panel to 1013px; the compact non-wrapping promotion/score labels now fit after native layout settles (actual promotion label 237×32, panel 692×229 on 720×1280). Five actual native result tests including Forge 3/10/30, friend no-RP, ranked history, mixed and Silver promotion pass plus exact settled viewport bounds.

V1064: genuine ranked and friend victories now reveal an original detailed Akira victory banner, distinct from the neutral rivals artwork in the matchmaking lobby. No fabricated rank or outcome appears in the art; defeat, draw, empty and missing legacy score retain neutral art. The source 2172×724 image is kept separately, the runtime keeps its original dimensions at high-quality mobile compression, and the enlarged 4096×1365 archival derivative is explicitly not native 4K. Five focused checks pass, including actual Forge and friend victories, actual ranked and Silver promotion bounds, and the legacy/empty/defeat/draw fallback. No combat or save change.

V1065: real PvP guardian deployments and upgrades now visibly animate using the same authoritative half-second cue recorded by the existing battle engine. A lawful summoned guardian gently settles into its actual socket as its color-matched ring expands; a paid actual upgrade has gold rings and rising chevrons. No cue is predicted by the client or shown for a rejected placement; the sparse cue expires on real build/combat ticks and disappears with sold guardians. Attack orientation, range and score are unchanged. Six focused tests passed, including legal deploy/upgrade/sale timing, true tower effects, native Forge duel, authenticated reconnect and 16 actual simultaneous test clients (13.237 MB aggregate accelerated local snapshots, eight persisted matches, no rating inflation).

V1066: actual defeated PvP enemies now dissolve at their true authoritative final location, with a brief shrinking painted silhouette and colored motes; actual bosses receive a larger luminous burst. Compact snapshots carry only a bounded recent list of up to eight true defeat events, boss-first, and no still-live enemy or shrine leak is represented as a kill. Visual-only timers expire on a terminal board while its rival continues, without changing either score, combat time or winner. Seven real focused tests pass, including actual legal Forge 30-KO win and Tempest death, precise seat-local ghost data, differing lawful perfect defenses with terminal expiry, Titan, network and 16 simultaneous clients (13.34 MB aggregate accelerated local snapshots). Final-frame victory presentation is handled separately.

V1067: the server still persists the actual result immediately, but a winning player's real final active defeat snapshot can accompany that result. Native PvP briefly presents the true final dissolving foes before its victory card (0.72-second presentation-only copy of actual ghost timers, never a client score or simulated fight). Controls are disabled, Back skips directly to the already-confirmed result without a forfeit dialog, and disconnect safely completes the card. Missing/legacy/forfeit snapshots do not create a fake celebration. Seven real network/UI checks and additional two exact Forge/friend checks pass, including actual last-frame presentation after the server removes its match, genuine rank result, and real hardware-Back-style skip on friend victory.

V1068: the native persisted Cinematic/Balanced visual preference now actually applies to network PvP as well as campaign/practice. Balanced reduces secondary decorative motes, duplicate relocation afterimages, glow layers, and extra contact accents, retaining full original map and character textures, real projectiles/sword poses, legal sockets and ranges, boss warnings, actual defeat cues and primary skills. No score, timing, network snapshot or combat rule changes. Seven focused checks pass, including same art/authoritative state in both quality modes, actual saved preference through native ranked lobby into a real matched arena, legal deploy and defeat cues, Dragon Slash, actual Forge victory and normal ranked gameplay. Physical-device performance not yet measured.

V1069: actual competitive shrine breaches now show a red impact ring and an in-bounds numerical “−X SHRINE” readout at the true sanctuary endpoint, using the combined exact server-recorded life loss. No damage number appears for a regular kill, a missing legacy loss field, or a fabricated event. Balanced preserves the real warning and reduces secondary glow. Six focused checks pass, including natural enemy leaks with exact life delta and readable clamped geometry, actual visual quality, genuine guardian/defeat effects, real Forge victory and 16-client concurrency (13.35 MB aggregate accelerated local snapshots; eight isolated results). Android draw proof pending.

V1070: signed native milestone consolidates authentic matchmaking status, target-facing hero/tower poses, real score recap and corrected settled Silver promotion bounds, victory-only original Akira artwork, legal deploy/upgrade animations, real defeat dissolves and final-frame presentation, saved visual quality, and true sanctuary loss. The exact installed five-Archer plan revealed the genuine final three-life breach exists only on the last combat tick; the already-persisted outcome now carries that own final shrine snapshot as well as actual defeat ghosts, so the real red hit and score can be presented before the card. Native real WebSocket UI verified that exact 3 waves/7 lives/29 KOs +16 result and safe Back skip; actual authoritative simulation observed 1295 left-facing attack ticks, one genuine final breach tick and 464 active death-visual ticks. Fourteen Android jobs retained, strengthened installed ranked and Forge proofs for actual attack facing, deployment/upgrade, final shrine/Tempest defeat presentation, visible real score cards and original 2172×724 victory banner. Package validates new runtime art, version/ABI/signature and excludes archival masters. Five focused native tests and Python/YAML/shell checks passed. Complete 531-source-test run and all installed Android verification required before delivery.

V1071: measured V1060 Android emulator terrain submission was a consistent CPU contributor; this source optimization eliminates redundant screen-transform queries when Balanced already uses exact 1× or when Android Cinematic already has its existing cached physical density ratio. The 500ms physical measurement, density pixel budget, geometry and full textures remain unchanged. Ambient instances also reuse their exact mesh transforms/colors when simulation time, size, realm and budget have not changed. Seven focused checks pass: 20 Balanced cache reads cause zero transform probes, Cinematic still measures, ten identical ambient updates reuse the same state, 25 themes and quality changes invalidate correctly, real 1080p calculation, retained cache/prewarm and exact save/gesture geometry regression. Actual Android pacing improvement remains to be measured.

V1072: Clockwork Gauntlet is a fourth isolated experimental competitive arena (27-cell main path, 20-cell clockwork alternate sharing the final sanctuary, five blocked cells, 900 gold, ten lives, three actual waves). Hourglass and Cog enemies introduce real timing/support threats, and the Chronarch boss can lock nearby guardians unless three distinct real guardians deal damage inside its charge window. Two lawful formations achieved 3 waves/10 lives/30 KOs; matching formations genuinely drew at 1689 combat ticks, the varied Frost/Archer formation interrupted both boss locks versus one and finished at 1740 ticks, an actual strategic tradeoff with the faster perfect win. Existing campaign Clockwork Trial/Siege, Thunderforge and advertised three-map competitive rotation remain unchanged. Five focused checks pass; not yet selectable offline or network-advertised.

V1073: Clockwork Gauntlet now has its own original ornate astronomical-clock courtyard illustration, native 1402×1122 mobile texture with high-quality import and separately retained enlarged 4096×3278 archive (not native 4K). The isolated native renderer uses the exact 44-cell connected road union and five legal-blocking painted objects, no invented map geometry, same static terrain cache and no changes to existing campaign art. Five focused native tests pass, including original arena art, exact four-model road topology, retained static cache, prior Moonbridge artwork and actual expanded Forge victory. Fourth arena remains unadvertised and not yet user-selectable.

V1074: the Chronarch now has his own original highly detailed transparent clockwork sovereign portrait, visible in actual campaign/trial battle and scouting/Codex as well as the isolated fourth PvP renderer. Original 1131×1391 image retained separately, aspect-preserving mobile canvas 896px and enlarged 3330×4096 archival derivative (not native 4K). Lazy preparation occurs on the genuine Chronarch-bearing wave rather than Home; its silhouette is intentionally boss-sized and the actual hit/charge timing remains unchanged. Six focused tests pass, including actual existing Clockwork Trial and 24-wave Siege, genuine fourth arena Chronarch counters, exact portrait/runtime identity and incremental enemy texture prewarm. Dedicated animated ritual poses come next.

V1075: four distinct original Chronarch ritual action poses now follow the genuine 2.8-second time-lock charge and actual 1.2-second recovery, not an animation loop that runs independently of the boss. Early legal three-guardian interruption can naturally skip late charge poses; actual unbroken charges show wind-up, raised staff and forward ritual, then lowered recovery. Native field and fourth competitive renderer use the same actual pose and original art, and Codex previews that exact family. Original 1214×1295 transparent sheet retained, four 896px foot-aligned mobile frames, enlarged 3840×4096 archive not native 4K. Six real source checks pass, including both lawful Clockwork formations observing all four actual poses with identical assets, actual existing Trial and Siege, lazy enemy preparation and unchanged prior Forge ranked victory.

### V1076 — Chronarch's real ritual response
Shared arena/campaign clock face with the actual 2.4-tile lock radius, three sockets reflecting distinct damaging guardian sources, and contrasting burst effects emitted only when the real ritual interrupts or expires. The existing timings and rules are unchanged. Five focused source scenarios passed, including two actual independent perfect Clockwork fights, previous native Chronarch/Clockwork Trial and ranked Forge.

### V1077 — Fourth offline training arena
Native two-row practice selector with standalone Clockwork Gauntlet; identical painted arena, 900 gold, 10 shrine lives and fixed eight-guardian competitive kit. No server/rating requirement. Actual perfect 30-enemy victory interrupts both Chronarch time locks, previous Clockwork Trial remains separate, campaign/formation/mastery unchanged. Six distinct focused source scenarios passed, with all four practice buttons checked for nonoverlapping in-viewport bounds; installed Android check remains pending.

### V1078 — Private Clockwork WebSocket negotiation
Fourth arena explicitly acknowledged by each independent client for unranked friend codes only; previous three-arena opt-in remains unchanged. Legacy Forge-capable client rejected without consuming the code. Actual independent friend duel ended in victory with two Chronarch interrupts, no ladder/history mutation. Seven focused source tests passed, including previous Forge rotation, friend-room negotiation and base reconnect/forfeit. Next: native room selection/presentation, then separately negotiated ranked pool.

### V1079 — Native Clockwork friend duel
A capability-gated native 2×2 room selector opens real Clockwork friend codes; actual painted arena, fixed kit, touch positions and upgrades, three-guardian forecast and live countdown/interruption HUD. Verified real independent network victory through native controls, two interrupts, final battle frame and Back, share text with real map, no ranking or campaign changes. Seven distinct focused source tests passed; all four friend choices fit without overlap and previous maps remain usable.

### V1080 — Clockwork ranked pool and actual Android checkpoint
Four-arena matchmaking is a separate explicit opt-in; two independent peers must acknowledge and select the expanded queue. The previous three-map, two-map and Sakura-only rotations remain independent, including fallback. Legacy friend-only Clockwork capability cannot resume or send commands to a rated match. Exact native ranked UI and actual loopback victory with two Chronarch interrupts, 1016/984 RP, genuine history name, real victory share and no campaign mutation. New Android debug-only evidence markers report actual clockwork art, touch coordinates, live forecast and actual interruption render, and a separate installed test with an independent local opponent is added. Versioned Android package remains side-by-side; all old installed scenarios retained. Full source suite running before publication.

### V1081 — Original Clockwork landmarks
Two matching original hand-painted transparent landmarks: cyan-hourglass enemy gate and amber-crystal sundial shrine. Both the actual offline practice and ranked arena load the identical mobile textures, while other realms retain their own art. Original 1312×1199 and 1287×1222 source images retained; 768×768 alpha-preserving mobile derivatives and explicitly enlarged 4096-pixel-long archival artwork, not native 4K source. Six focused source checks passed: offline perfect run, actual ranked Clockwork win with two Chronarch interrupts, real map/terrain, prior Clockwork Trial, 25 pre-existing landmark endpoints, and previous rated Forge. No save, route, balance or ranking changes.

### V1082 — Genuine PvP gate arrivals
The ranked snapshot now optionally carries the own-board native lane spawn pulse timers, only after genuine queued-wave enemy arrivals, never boss summons. Each live arena paints the existing pulse motif over the actual connected entrance with distinct lane color and real remaining duration. Balanced mode softens the same effect; absent/expired/invalid rows draw nothing. No client combat timer or new rule. Five focused tests pass, including both real lanes in Sakura and Clockwork, no rival-board leakage, same actual native pulse and forecast, real Clockwork ranked victory and existing Titan arrival victory.

### V1083 — Forecast-driven ritual artwork preparation
Only a real upcoming Chronarch or Tempest wave queues that boss's five original portrait/ritual textures, at most one decode per idle frame. No unrelated boss or Home/lobby preload. Actual native test observes the cache before the third-wave boss spawns and validates all four exact combat pose textures; both legal formations finish with ten shrine lives. Four focused source scenarios passed including independent actual rated Clockwork and Forge victories and real authoritative gate spawn effects. No claim of a measured Android frame-rate improvement until the next installed pacing comparison.

### V1084 — Authentic ranked ritual boss entrance
Chronarch and Tempest now use their actual native arrival event, position, lane, remaining time and already-emitted sound; the authoritative own-board snapshot exposes only active events. A colored expanding gate burst and compact boss/gate badge announce the real enemy; Balanced retains essential ring, and Titan's existing arrival cue remains independent. Five focused tests passed including unique arrival, exactly one existing sound, expiry, both perfect runs, original Titan, real gate spawns, actual independent rated Clockwork and Forge victories.

### V1085 — Live ranked shrine integrity
The actual shared shrine life pool now appears on its connected sanctuary as a ten-segment health ring. Real 10–7, 6–4 and 3–0 life states have distinct teal, amber and red bands; Cinematic adds a subdued low-health arc, Balanced retains the exact readout. No cached terrain redraw or client-side damage. Five focused source scenarios passed, including genuine leaks from full health to zero on two arenas, exact final three-life breach presentation, rated Clockwork win and previous 25 campaign landmarks.

### V1086 — Real tactical upgrade preview
During preparation, the server supplies the next range and interval computed with the same battle formulas and a read-only next-level copy. Selecting an affordable guardian upgrade previews the genuine expanded ellipse in thin teal dashes and range change in the existing summary, with attack interval in the tooltip. No combat snapshot bloat, no extra charge or hidden changes. Actual authorized upgrade matches the preview exactly; five focused tests passed, including true touch UI, old snapshot/range/refund, rated Clockwork victory, and all four arena build-pad hints checked against each legal placement.

### V1087 — Clockwork Bastion campaign landmark unification
The original cyan-hourglass gate and amber sundial shrine now also appear in the actual Clockwork Bastion realm and its separate Sora Trial, not just the competitive arena. Their palette follows genuine queued wave spawn pulses. Six focused tests passed: campaign gallery/normal route and genuine spawn, earned-gold 24-wave Siege 6/10 victory, perfect two-interrupt Trial and separate mastery, offline competitive arena/saves and the existing 25 landmark routes. Previous route geometry, checkpoint and difficulty rules untouched.

### V1088 — Original clockwork locked mechanism obstacles
An original squat brass gear barricade with a locked timing mechanism replaces generic cargo only in Clockwork Gauntlet and Bastion. Transparent 512px mobile asset, original 1312×1199 stored separately, enlarged 4096-pixel long-edge archive explicitly not native 4K. The old cargo remains in other realms; lazy native load and static competitive cache preserved. Exact five Clockwork blocked cells remain illegal placements, all four arena hints match legal cells, actual 24-wave Siege 6/10 win, separate practice and ranked two-interrupt win, and all 25 route masks passed. Next installed checkpoint must validate this new obstacle texture path rather than the V1080 cargo path.

### V1089 — Explicit ranked replay loop
A compact PLAY AGAIN button sits beside COPY MATCH RESULT only after a genuine completed ranked match. It repeats the player's confirmed search pool on the same server using explicit touch; no automatic requeue, no rank change, and no such button on private unranked results. The status now shows UP TO 4 for the real four-arena queue, with full cancellation and existing fallbacks. Five source UI scenarios passed (actual Clockwork victory and 4-pool requeue/cancel, unranked Clockwork, mixed victory/history and share, authentic Silver promotion and base Sakura ladder).

### V1090 — Actual competitive combat-time result and visual checkpoint
The result card and voluntary share now show the server's two actual active combat times, excluding queue and preparation; older/invalid scores and forfeit records without time show no invented value. Exact persisted Clockwork result verified against the native UI and replay/cancel workflow; five focused UI tests passed. Android milestone retains all 15 installed validation jobs and checks original Clockwork gates/shrine/mechanical obstacles, exact own gate/ritual arrival effects, active shrine integrity, next-level range preview, genuine two Chronarch interruptions, verified time result and explicit replay/cancel. APK package version remains side-by-side; full local source validation running, exact CI and installed verification required before delivery.

### V1091 — Real private arena records
The player's history now includes a compact arena-record section derived from all their persisted ranked results, not just the last twelve visible matches. Per-map W/L/D and net RP, genuine completed perfect wins and best measured active combat time; unrecorded legacy arena identities stay unknown and unranked friend games never contribute. No opponent private data, IDs, score submission, ratings mutation or new public service. Five focused tests pass: real Clockwork 10/10 +16 victory and exact own/vs rival records, legacy/history beyond the visible window, prior base UI, and unchanged private friend match.

### V1092 — Original Cog Revenant and actual adaptive guard
The Clockwork enemy gets an original detailed brass/gunmetal painted construct shared by campaign, Codex and competitive renderer. Original transparent 1229×1280 source, 896px mobile texture, enlarged 3933×4096 archive explicitly not native 4K. Lazy preparation on real wave forecast only. Ranked now observes the actual repeat-source guard flag, showing a warm segmented ring while 35% mitigation is active and dropping the ring when a different guardian hits. Two real fair Clockwork formations observed active guard; the varied perfect duel also observed an actual alternating-source break. Five focused tests passed, including native adaptation, shared portrait, genuine rated perfect win and old 24-wave Siege.

### V1093 — Genuine Cog Revenant walking cycle
Four distinct original painted movement poses from the retained 1261×1247 source sheet. Common scale and foot anchor, separate 896px mobile textures derived from the sheet, enlarged 4096-pixel archive (not native 4K source). The real connected-route progress selects the same four frames in campaign and competitive rendering; directional mirroring, atlas-free portrait, slow heavy cadence, guard cue and forecast-driven lazy preparation retained. Codex previews the walk family. Five focused checks passed, including four unique actual frames observed across both valid perfect Clockwork formations, actual guard/break and prior 24-wave Siege.

### V1094 — Original Hourglass Sprite and truthful dash status
Original transparent foxlike time spirit with brass hourglass core, gold/cyan flowing body, distinct from Cog and Chronarch. Original 1312×1199, 896px mobile, 4096-pixel long-edge enlarged archive, not native 4K. Same portrait in Codex, campaign and PvP, lazy real wave preparation. Shared effect reads the exact charge, actual surge and slow/freeze timers; charge circumference, connected-direction trail and slow segments do not invent attacks. Five focused tests pass, including actual native dash speed/interruption, perfect four-stop Trial, exact sprite parity, actual two ranked perfect formations and independent rated Clockwork win. Those strong ranked formations showed real idle/slowed states; a later pose test will exercise the actual surge too.

### V1095 — Four original Hourglass action poses
The actual native timer now selects a distinct painted idle float, curled charge, extended dash or slowed/frozen pose in both campaign and ranked; no invented recovery or clock, and the existing connected-direction trail remains tied to actual surge. Original 1312×1199 four-pose sheet, distinct isolated alpha components, approximate common hourglass core anchor, enlarged 4096-pixel long-edge archive and 896px mobile frames derived from it. Codex previews the same family; real forecast prewarms it. Five focused tests pass, including a legal backline Clockwork formation observing all four actual phases, genuine interrupted surge, 30 enemies and perfect 10/10 win, old Hourglass Trial, two prior perfect formations and rated win.

### V1096 — Tactical Clockwork telegraphs
The actual next-wave forecast now lists both Clockwork specialists and their lane counts, concise slow/freeze and alternate-guardian counters, and authentic live Sprite charge/dash or Cog guard status. Chronarch and Tempest boss warnings retain precedence; no fabricated countdowns. The actual fourth-arena UI checked the wave-two line fully fits the viewport. Six focused tests passed: real backline perfect victory with live charge/dash warnings, actual guarded Cog in perfect formations, actual rated Clockwork and Forge, original forecast and base touch UI.

V1097: cache exact legal build-pad candidates across unchanged combat snapshots, invalidating on actual placement, selection, affordability or phase changes; five focused source tests passed.

V1098: avoid redundant combat HUD theme invalidations and intermediate resets of actual upgrade, sale, selection and reconnect messages. Five focused tests pass; 30 unchanged real snapshots produce zero HUD theme-change signals.

V1099: private ranked-history header offers a compact Arena Stats jump only when real records exist. The first recent-match card stays in its original location, and a real Clockwork winner can jump directly to the recorded perfect-win statistics. Five focused tests pass.

### V1100 — Clockwork specialists and private competitive records

Original four-pose Cog Revenant walking and Hourglass Sprite action sets, actual dash/slow and alternating-guardian counter cues, exact cached build pads, reduced HUD invalidations, and a direct private arena-statistics jump. The 1080×1920 verification target is restored; distinct signed APK identity and 15 Android jobs are required. Local source suite ran 547 checks: the sole stale Cog-vs-Hourglass canvas-size expectation was corrected to match the newer elongated sprite, then that exact test passed. All other 546 checks passed unchanged. This is source verification, not a physical-phone or public-server result.

V1101: show the rival’s actual coarse build, wave or terminal phase alongside live score and combat time. Only public phase and wave are shared, never rival placement or resources; old servers remain supported without invented status. Three focused tests pass, including actual independent rivals, all observed phases and HUD width.

V1102: private ranked history now displays current and best recorded win streak, derived from the entire dated authoritative archive before the 12-result display cap. Draws and losses break the streak, unordered legacy history is excluded, no rating or reward changes. Four focused tests passed, including 16 consecutive wins beyond the cap and an actual draw reset.

V1103: precomputed exact imported eight-guardian alpha crops avoid repeated image readback/decompression, with unchanged visible portraits and fallback to actual alpha bounds for unknown art. Exact crop test and two real ranked UI tests pass. Headless cached-texture microbenchmark (11 samples) median 38.932 ms before, 0.046 ms after, only for the crop operation; not a phone FPS or whole launch claim.

V1104: celebrate a genuinely completed ranked 3-wave, 10/10 shrine, 30-KO victory with PERFECT DEFENSE in the result title and anonymous share text. The trusted ranked result, exact known arena, winner and actual completion reason must agree; no badge for forfeit, draw or unranked matches. Five focused tests pass including real fourth-arena perfect victory.

V1105: server-only team match foundation for 2v2 and 4v4, reusing exact isolated authoritative defenses. Team scores aggregate actual wave clears, shrine lives and KOs; equal fully cleared teams use summed active combat ticks. One abandon zeroes only that shrine, leaving other players active. Three focused tests passed including actual four/eight-board matches, true draw and unchanged 1v1. No network team queue or UI yet.

V1106: fix the exact V1100 Android friend/Moonbridge/tactical empty-history regression: absent optional arena records no longer dereference a missing rows key. The visible empty-history report now verifies the real label is in the scroll viewport. Actual friend duel and empty history, Moonbridge friend, ranked Sakura and Clockwork source checks pass. The V1100 APK remains withheld; next Android milestone must revalidate all three affected jobs.

V1107: independent persistent seasonal 2v2 and 4v4 ladders using the existing authenticated identities without modifying the 1v1 store. Team mean-Elo produces equal per-member zero-sum changes, duplicate matches and untrusted core types are rejected. Actual four/eight-board result tests verify both mode rankings, exact reopen, private identity exclusion and unchanged solo ratings.

V1108: additive opt-in team WebSocket protocol, distinct 2v2 and 4v4 queues, deterministic minimum team rating-gap partition, authenticated per-seat commands, reconnect grace and isolated team ranking persistence. Real network tests connect four and eight independent clients, place actual towers, complete both team matches, verify +16/-16 and unchanged 1v1 ratings; old 1v1 network test and team ladder test pass. No public server deployment.

V1109: actual native Team Arena menu, separate 2v2/4v4 search and ladder, shared real battle controls, true aggregate live team score, member status tooltip, team result and RP, safe return to 1v1. Actual UI test completed both four- and eight-client matches using screen-touch deployment and real server projectiles, +16 team RP and unchanged solo campaign/rating. Three existing duel/friend UI tests also passed. Android installation validation still pending.

### V1110 — Native team-ranked Android milestone

Actual 2v2 and 4v4 matchmaking, independent authenticated defenses and aggregate team outcomes, separate persistent seasonal standings, actual team reconnect and native field controls. The local source evidence covers 552/552 checks (350 completed before workspace interruption, 202 isolated resumed checks, zero failures); the Android fixture's real 2v2 loopback run also completed with correct team RP. V1100's empty private history defect is corrected and the exact affected Android scenarios must pass again. Distinct V1110 debug APK, 1080×1920 density, ARM64/x86_64 and 16 Android CI jobs including actual installed 2v2 plus 4v4 are required before delivery. No public server or physical phone verification claimed.

V1111: earned post-wave ally aid, fixed 75G donor / 60G recipient, one send and one receive per player per preparation. Both players must be actual same-team live boards on the same cleared-wave build phase. Shared command sequence/rate limit, replay and injected amount rejected; no cross-team aid or starting-gold transfer. Actual first-wave clearance and exact resource deltas tested.

V1112: team-only Aid Ally button, one-tap sole ally or named choice among multiple eligible teammates, authentic live donor and recipient gold feedback. Actual four/eight-client native touch UI tests prove 75G paid and 60G received after real wave clearance; solo UI unchanged.

V1113: real aid transfer triggers directional gold shrine glow and exact +60/-75 badge for 36 server ticks, only the donor and receiver see it. Cinematic and Balanced effect budgets; never a fabricated heal, opponent effect or replay. Real team transfer tests, original roster and team core pass.

V1114: mobile-accessible live Teams scoreboard displays every teammate and opponent, actual wave/health/KO/phase and reconnect countdown. No hover required, no pause or hidden combat, Android Back returns safely to the field. Actual 2v2 and 4v4 UI checks prove eight visible member rows and advancing server ticks while scoreboard is open.

V1115: original Team Arena squad key art (red samurai, frost mage, spirit archer, jade guardian) replaces the solo-duel banner on team menu/results only. Original generated 2172×724 retained; mobile texture 1536×512, enlarged 4096×1365 archive is an upscaled derivative, not native 4K. Actual four/eight-client UI checks verify exact visible art and genuine two-team victories; solo banner and saves untouched.

V1116: team aid now has a truthful compact visible cost/grant caption (75→60G) and server-derived availability status: clear first wave, next preparation, used, waiting for a teammate, or insufficient gold. Exact actual 2v2/4v4 touch transfers and status transitions plus aid/FX tests pass.

V1117: additive negotiated mixed team pool, rotating Clockwork, Thunderforge, Moonbridge and Sakura independently for 2v2/4v4. Every participant must explicitly opt in, otherwise identical Sakura fallback; unsupported old clients cannot resume non-Sakura. Actual mixed network test first proved fallback and no rating from all-disconnected match, then legitimate Clockwork team win with real boss interruption. Base 4/8 client and old solo network tests pass.

V1118: native Team Arena now offers explicit Sakura-only or unanimous 4-map Mixed, visibly locks the choice while queued, names the actual arena during combat and on actual result. Real mixed UI test plays Clockwork with legal touches, two perfect allied defenses (6 waves, 20 shrine, 60 kills), genuine Chronarch interruption and +16 team RP. Base 2v2/4v4 and solo UI pass.

V1119: separate private 2v2/4v4 match history with actual arena, aggregated scores, winner, team RP and rating after each recorded match. Persisted sequence preserves order, older records without ordering retained honestly, no account or match IDs exposed. Real team UI shows genuine history for each mode and safe Back, separate standings and solo history unchanged. Four focused tests pass.

### V1120 — Cooperative team play, original squad art and mixed boss arenas

Real post-wave ally aid, visible cost/status and donor/recipient gold effects; live touch scoreboard; original team squad art (2172×724 source, 1536×512 mobile, enlarged 4096×1365 archive); explicit unanimous four-arena team pool with truthful map labels; private per-mode match history. Exact local source suite 556 tests, zero failures. Real local fixture tests proved post-wave 75/60 aid with the Android-name client and a mixed Clockwork team perfect defense (6 waves, 20 shrine, 60 KOs), independent test clients only. V1120 has 17 exact Android CI jobs including install, 2v2/4v4 with aid, art, scoreboard/history and a separate actual mixed Clockwork team boss encounter. Signed Android delivery only after all pass. No public deployment or physical device evidence claimed.

V1121: trusted server private squad registry, opaque invite codes, exact 2/4 membership and leader ownership, any-member queue cancellation, leadership transfer, expiry for idle squads, retained party during and after actual match. No user identity or rating changes in the registry. Focused core test passes.

V1122: additive negotiated private squad matchmaking over actual authenticated WebSockets. Full 2/4-person parties face equal-size complete parties, never split; leader starts, any member cancels, independent queues unaffected, and party membership is retained after real match. Minimum team rating gap with same mode rank; actual independent four/eight-client games and unchanged solo/network regressions verified.

V1123: standalone native Squad With Friends screen with real 2/4-person code create, join, copy, member/leader status, full-squad search and any-member cancel. Real actual touchscreen party battle returns to the same squad with victory and RP, then safe voluntary leave. No external contact or public service.

V1124: explicit squad search cancellation notice on real teammate disconnection or departure, no silent waiting. Actual four/eight-client party regression proves queue cancellation while a member reconnects to the same code, then active-match reconnect restores the exact seat/authoritative tick and finishes normally. Core and native squad UI tests pass.

V1125: squad lobby automatically reconnects the same authenticated seat after a real socket drop, with bounded retries, explicit status/retry and disabled queue, invite and leave controls while the server state is stale. Real native squad leader UI disconnect, same-code recovery and eventual victory verified; solo duel UI also passes.

V1126: the private squad result banner is tied to the actual server-confirmed squad match and current invite code. An ordinary team queue result or a result from another squad never appears as this squad’s win. Actual retained squad victory, new blank squad, standalone mixed arena, base 2v2/4v4 and private 2/4-person network tests passed.

V1127: the full four-member private squad roster and all active actions fit the native mobile viewport. Added genuine debug-only, viewport-checked touch/visible result evidence (never log invite codes or credentials), and a separate isolated independent-client squad fixture plus actual Android touch verification scenario for the next milestone. Android validation remains pending.

V1128: native private squad roster now has numbered ornate seat cards, distinct captain/online/offline/reconnecting status, explicit open invitation slots, compact action frames and a real result card with aggregated arena score. Full four-member viewport and actual 2v2 score 4–2 waves, 48–8 KOs verified. Solo and existing team match UI remain unchanged.

V1129: each invited member explicitly chooses whether to allow the four-map Mixed pool. All players in both complete squads must opt in before a mixed match; the authoritative server rejects even a raw unilateral queue request, any member can cancel, and verified previous Sakura paths remain unchanged. Core, native UI, 2/4-person network regressions and a true unanimously opted-in Clockwork squad match pass, including real Chronarch interrupt and aggregate perfect defense (6 waves, 20 shrine, 60 KOs).

### V1130 — Invited squad Android milestone

Private 2/4-member squads, secure invite codes, game-styled numbered roster and actual team scores, bounded reconnection, and explicit unanimous four-map consent with core server rejection of unilateral mixed requests. The source suite contains 560 independent checks. Real local fixture runs at 2v2 and 4v4 finished against independent scripted clients; the installed Android acceptance scenario exercises invite-code entry, team-match start, real touch placements/projectiles, victory, retained squad and safe leave. The distinct V1130 Android package requires all 18 CI jobs green before delivery; this source milestone does not claim public service or physical-device verification.

V1131: a raw leave request from a modified client can no longer detach an active invited squad member. The trusted registry and server both reject it; the original 2/4-person party and active authoritative seat remain intact until match ends. Four focused core, actual 4/8-client, mixed-boss and native UI tests pass.

V1132: separate authoritative 2v2/4v4 personal rank cards show the actual tier crest, current rank/population (unplayed is not ranked), progress and RP to the next tier. The existing game-styled card is based only on the mode-specific server standings. True 2v2/4v4 wins verify 1016 RP and 134 RP to Silver; solo and invited squad UI stay compatible. Four focused tests passed.

V1133: manual COPY TEAM RESULT action for ranked random and invited squad results. It shares only actual mode, arena, outcome, RP and aggregate score; names, credentials, invitation codes and match IDs are excluded. True all-wave perfect defense earns the team-perfect caption only with no forfeited players. Three final exact native team, private squad and mixed Clockwork tests passed; no automatic posting.

V1134: original illustrated team triumph banner with four recognizable Shadow Siege heroes celebrating at the sunrise citadel (2172×724 generated source, 1536×512 runtime, 4096×1365 enlarged archival derivative, not native 4K). The wider victory presentation appears only for the actual completed nonforfeited winning team, correct mode and retained squad code; the normal illustration stays for a loss, draw, different mode or new squad. Four focused actual 2v2/4v4, invited squad, mixed boss and solo native UI tests passed. The original source is retained separately, only the mobile texture is packaged.

V1135: cache exact static terrain signature strings separately for preparation and combat, invalidating on typed field geometry, density, shrine band or map changes. Seven focused terrain/transfer tests passed. Headless same-process seven-sample microbenchmark of 10,000 signature calls: median 44.134 ms old vs 22.458 ms retained (49% reduction for this specific key operation only, not a whole-frame or phone FPS result).

V1136: the installed V1130 random-team acceptance failed to place the first archer after briefly opening its live scoreboard; the real private 2v2/4v4 Android squad acceptance passed. Both team sizes now have equal 30-second initial planning instead of 18 seconds, still start immediately on Ready, and retain the existing 18-second later preparations and unchanged 1v1 rules. Eight focused source regressions cover the exact countdown/expiry, legal placement after 18 seconds, team and party network matches, mixed bosses, support and native UI. Android revalidation is required before the next APK.

V1137: the live team scoreboard now shows the actual preparation countdown (urgent tint at five seconds or less) or current wave instead of a generic notice. Closing the scoreboard immediately hides its overlay and releases input before deferred cleanup; Back and the explicit touch-close button both return to the active field. Four native UI regressions passed, including real 2v2/4v4 with immediate successful legal placement after closure, party, mixed and independent 1v1.

V1138: ranked team and retained-squad results explain the actual server decision in score-priority order (waves, shrine, monsters), including equal-score draw or genuine summed active-combat tiebreak, with reversed perspective for rivals. The same anonymous explanation is included in manual copy; no names, codes or credentials. Debug evidence verifies the actual visible rank card and manual copy without logging clipboard data. Four focused tests pass, including real team/party/mixed battles and correct/rejected result formatting. A transient Godot cleanup warning did not recur on exact mixed UI rerun.

V1139: team scoreboard exposes each allied defender's true remaining preparation time; rivals see only the existing public phase, not the countdown, gold or formations. The extra field is additive and old snapshots remain readable. Six exact tests passed across equal opening, actual four/eight independent network clients, party recovery, real UI scoreboard and core scoring.

### V1140 — Competitive squad presentation and verified touch acceptance

Equal 30-second opening for teams, explicit allied preparation clocks, immediately dismissible live scoreboard, server-derived rank progress, original actual-victory art and anonymous manual sharing with the true score decision. Android acceptance now places five lawful archers before opening the live scoreboard, verifies Back and explicit tap dismissal, actual attacks, ally aid, genuine 2v2/4v4 ranked and private-squad outcomes, actual victory artwork, rank progress and copy controls. All previous source and installed regressions remain. The V1130 private squad Android scenario passed, but the random-team touch acceptance failed; V1130 was withheld. V1140 is a distinct test package, and is not a public service or physical-phone verification.

V1141: precompute deterministic atmospheric seed parameters at full scalar precision and parse the realm tint once per update instead of creating one dictionary and reparsing color per particle per frame. The same 12 cinematic/4 balanced particles, texture, position, spin, alpha and size are retained. Exact all-25-realm sampling at five times, ambience mesh, painted Sakura, terrain density/cache and real campaign battle passed (six checks). Same-process seven alternating headless 2,500-update samples: median 99.783ms previous vs 39.246ms retained (~61% less CPU for this specific update operation; not a whole-frame or physical-device FPS claim).

V1142: private beta operational metrics now distinguish 2v2/4v4 queued players and active matches, squad counts, and team-only snapshot traffic without any player identifiers, credentials or invite codes. Actual local invite-gated 16-client test ran two concurrent independent 4v4 matches, genuine placement/projectiles, two persisted results and conserved separate rating; accelerated local p95 poll+tick 29.583ms, 22,208 snapshots / 54,657,712 bytes, peak 4,164 bytes. Solo 16-client capacity, private invite and actual party network regressions also passed. Deployment notes preserve paired ladder backups and explain the existing cap/shared-IP limits. No public deployment or internet latency claim.

V1143: fail closed on malformed persisted team rankings/results, invalid account references or duplicate seats/ordinals, inconsistent winner/score/tiebreak, malformed counts or ratings. Valid pre-history V1107-era records lacking ordinals remain intact without inventing match order. Six corrupted independent fixture copies were refused and preserved byte-identically; actual legacy/reopened 2v2/4v4, solo records untouched, real network/party/mixed and 16-client capacity tests passed (five source checks). A damaged team store is not silently reset.

V1144: the team server now builds the current shared public scoreboard once per requested team per snapshot batch, reuses it only inside that synchronous batch, and creates independently mutable per-seat snapshots. It avoids generating state for absent connections and preserves private ally-only countdowns, own towers/resources, all actual effects, same-tick actions and forfeit state. Five final exact regressions pass, including equivalent independent snapshots and genuine 16-client concurrent 4v4 with identical snapshot counts/bytes. Seven alternating same-process 1,000 eight-seat generation samples: median 1622.585ms individual calls vs 1143.001ms batch (~30% less CPU for this specific generation operation, not an internet or whole-server speed guarantee).

V1145: offline team rehearsal core for 2v2 and 4v4, separate from real matchmaking and rating. Clearly identified bot allies/rivals use only actual legal tower placement, earned-gold upgrades and Ready under the same resources and timers. Deterministic practice matches with a weak strategy genuinely lost, while lawful upgrades and skill casts won both sizes (2v2 6–6 waves, shrine 18–11; 4v4 9–9 waves, shrine 18–15). No ladder, network, payment or campaign mutations. Four focused core, offline solo, team and snapshot tests passed; native team-practice UI is still to be connected.

V1146: added actual native offline AI 2v2 and 4v4 rehearsal entry, labeled NO RP, with legal touchscreen tower placement, real attacks, team scoreboard, ally aid and actual aggregate victory/defeat result. Bots are visibly identified and no network, identity, ranked history or campaign is altered. The entry is disabled while connected/connecting to avoid a queue-confirmation race with genuine multiplayer; user can return to the PvP menu offline. Safe Back/cancel/leave and returning to practice tested. Five exact offline/team/party/solo UI tests pass; Android proof reserved for the next signed milestone.

V1147: offline team rehearsal retains fixed 30 Hz battle simulation with 15 Hz snapshot presentation like ranked matches, instantly refreshes on legal player actions, and freezes both time and inputs when backgrounded or when its leave dialog is open. Resuming clears accumulated time so no wave advances in the background. Five exact native tests pass, including one-tick/two-tick presentation cadence, paused application notification, immediate resumed tick, real offline/online matches and unchanged campaign.

V1148: offline team practice core supports all four real competitive arenas, not just Sakura. Moonbridge uses its true dual-gate 720G layout; Thunderforge 820G with Tempest; Clockwork 900G with Chronarch and real mixed-damage bot formations/later legal deployments. All boards use the same map-specific resources; bots have no privileged actions. Real Moonbridge, Thunderforge and Clockwork boss encounters reached perfect aggregate clear on both teams with legal tactical play (2v2 6/20/60 each in the first two, 4v4 12/40/120 each in Clockwork). Four exact core/UI/network regressions pass. The map picker is the next UI step.

V1149: native offline team map picker presents four distinct original ranked arena artworks, true starting gold and enemy identities on a clean 2×2 layout. The three new 480×384 preview textures are resized from the original shipped painted arenas (not new 4K source or substituted battle textures), reducing menu texture memory. Both offline team sizes can select any arena; actual 4v4 Clockwork starts with 900G and its real terrain, replay uses the same chosen map, Back is safe. Five exact native UI/core/network tests passed, including all four visible card controls and competitive boss engagements.

### V1150 — Offline team challenge and competitive polish

Four original illustrated practice-map cards show the exact route geometry: two real colored gate paths and actual blocked cells, drawn from the real battle configuration on lightweight preview textures. Offline 2v2/4v4 practice can be played on any of the four competitive arenas, with labeled bot allies/rivals, actual legal actions, difficult boss encounters, fair resources and no rank or campaign mutation. Background freezes the local simulation without catch-up; online play remains separate and authoritative. Four focused exact route/arena/UI and live network tests pass. V1150 adds a 19th installed Android acceptance job for real offline touch placements, visible four-map routes, Android background/resume, actual 2v2/4v4 bot team score and Clockwork Chronarch interruption; the existing 18 checks remain. Full source verification (568 tests) and exact signed installed validation are required before delivery. No public deployment or physical-phone claim.

V1151: optional Veteran AI practice core adds real legal Akira spell casts for every bot ally and rival. Bots evaluate their own current enemy clusters, active boss charges and progress toward the shrine, respecting the actual 2.1-tile skill radius, cooldown and sequencing. Standard practice remains unchanged; the next step exposes the level selector. Actual 2v2 with the same weak human formation produced rival scores 6/11/55 (Standard) vs 6/14/57 (Veteran), and all seven bots in the 4v4 Clockwork rehearsal cast three real spells with no player automation. Four exact source checks passed including standard training, all practice arenas, and authoritative 2v2/4v4 regression. No online rules, RP, resources or saves changed.

V1152: Standard and Veteran AI levels are now selectable directly on the native two-by-two illustrated offline map picker, with equal resources and explicit NO RP notice. All map cards and route diagrams remain within the mobile viewport. Veteran battle header and genuine result identify the selected difficulty; Play Again retains both difficulty and arena without retaining the completed board. Two native UI tests verify both level choices, real touchscreen placements, genuine bot-cast result, clean replay and protected campaign/identity. Android proof remains for the next signed milestone.

V1153: Veteran ally and rival bots now use authentic earned-gold aid. A donor retains enough for a legal own upgrade and sends 75G only when 60G would unlock a teammate's currently unaffordable upgrade; lowest shrine health and smallest gap are prioritized, with all original same-wave and once-per-wave limits owned by the existing team engine. Standard AI remains unchanged. Two complete 2v2 and 4v4 Veteran rehearsals recorded two and four actual transfers respectively, from both teams, including aid that enabled the human's lawful upgrade. Three exact regressions passed (Veteran casting, real team aid and ranked anti-injection rules).

V1154: Veteran selection explicitly describes spells and team aid. Both local and online team HUD now name the actual sending/receiving teammate beside the signed gold amount, with bounded single-line names. In genuine 2v2 and 4v4 Veteran practices, actual touchscreen placement and lawful upgrades led to a real +60G ally transfer, correctly named HUD and actual directional gold effect; player identity and campaign stayed unchanged. Native aid-effect expiry/opponent privacy, Veteran result/replay and live ranked team UI remain under regression. An initial test cleanup warning did not recur on an exact verbose rerun.

V1155: separate local AI-team practice record core stores completed attempts, actual wins/draws and best lexicographic team score by all 16 size/arena/difficulty combinations. It accepts only finished offline practice instances and records each once, never online rank or campaign. Validated integral JSON is normalized after reload; atomic file replacement leaves current memory untouched on write failure, and malformed existing files are preserved without reset. Three exact tests passed, including complete real Standard/Veteran 2v2/4v4 battles, record separation, duplicate rejection, reload, invalid-file preservation and failed write. UI and explicit record transfer are upcoming.

V1156: native AI arena cards now show unplayed or personal wins/attempts and exact best wave/shrine/KO score for the selected team size, arena and difficulty. Results automatically commit the actual completed offline match once; first or improved best is highlighted, failed writes show a clear warning without altering existing records, and replay or abandonment cannot duplicate a result. Three exact source checks passed including real native 2v2/4v4 matches, Veteran selection and replay, visible all-four-card mastery labels, saved campaign untouched and reload/corruption safeguards. No ranked history or RP is changed.

V1157: offline team-training records have a separate bounded, checksummed text backup. Exact prior and later actual-match records can transfer into another installed package, unchanged import is idempotent, nonempty replacement needs explicit approval, empty/wrong-kind/checksum failure is refused, corrupt local records and failed writes remain preserved. Export is disabled for empty/corrupt data. Three exact source checks passed, including real match record transfer, no change before approval, exact persisted reload, and native practice menus/results. UI controls for user-managed transfer are next.

V1158: native practice map picker has a separate record backup screen with copy, paste and checked restore. Android Back releases the text field without erasing input, cancels the native replacement dialog, then returns to the same team size/difficulty. A real Standard and Veteran completion supplied distinct local records; explicit cancel preserved both, confirm restored the exact older record, and invalid input was refused silently without writing. Four final exact source checks passed, including actual gameplay and record persistence. Campaign, preparation, mastery and online RP remain separate.

V1159: new original premium regroup/defeat illustration of the four defenders returning to a damaged shrine in violet twilight, distinct from the triumph artwork. Original 2172×724 generated PNG is retained separately, 1536×512 mobile WebP, 4096×1365 Lanczos archival derivative (not native 4K). The illustration appears only for a genuine completed offline defeat or a score-consistent received online defeat; victory retains its own art, draws/forfeits/mismatched squads or invalid results use neutral art. Four exact tests passed, including real offline Veteran defeat, actual independent losing network-client results for 2v2/4v4 and retained squad/victory/backup checks. No combat balance changed.

### V1160 — Veteran AI, independent mastery, cooperative feedback and original regroup art

The native offline 2v2/4v4 arena now supports Standard and Veteran allies/rivals. Veteran bots use genuine legal spell targeting and earned-gold aid; difficulty, personal records and checked record transfers are distinct from real ranked play, campaign, mastery and preparation. Map cards and results show actual local mastery; victory/defeat art is selected from genuine outcomes, including the new original regroup illustration. The new installed Android acceptance job plays Standard and Veteran matches, verifies real spell/aid and actual defeat art, earns two isolated records, uses actual clipboard copy/paste, cancels replacement with Android Back and confirms an exact earlier record restore. The existing 19 Android jobs remain. This test package requires complete source and all 20 installed/packaging checks green before delivery; no public server or physical-phone claim.

V1161: end-of-practice results now show both teams' actual per-defender contributions in a compact illustrated-result scoreboard. All four/eight players are named as the human or identified bot, with real cleared waves, shrine health and monster KOs; the human row is highlighted, and summed cards equal the authoritative aggregate. Three exact native tests passed with actual 2v2/4v4 matches, all result cards inside the mobile viewport, Veteran replay and record backup unchanged. An initial wrapped-label height issue was corrected before the exact rerun.

V1162: read-only in-battle coaching telemetry counts actual shrine HP lost to each escaped enemy type and gate, clamped to remaining health. It never changes the attack, score, progression, network payload or saves. Genuine undefended 2v2 Sakura reached 0 HP with gate losses 2/8, and 4v4 Clockwork reached 0 with 0/10; every real participant's total matched its actual shrine health loss, and returned copies were isolated. Four exact native core/arena/UI tests passed; the next step shows a concise personal training tip.

V1163: offline team results include a personal field debrief based on genuine shrine damage, strongest leaking enemy type and gate pressure, with an appropriate tactic from the actual competitive guardian kit. Perfect personal defenses are distinguished from team outcomes, and no recommendation is generated before the match is complete. Exact real weak Sakura/Clockwork losses identified gate B and strongest real enemy damage; perfect Moonbridge/Thunderforge/Clockwork defenses had zero recorded loss. Four focused native tests passed including actual result layout, all contribution cards and buttons inside the mobile viewport, and Veteran replay.

V1164: team matchmaking no longer stalls an entire 2v2 or 4v4 queue when its oldest player has no compatible group. It checks the oldest compatible anchor first, caches the correct mode ratings within that pass, and retains any skipped player's exact original queue timestamp and expanding search radius. Existing rating balancing, one match per mode per tick and unanimous mixed-map consent remain. Four final exact tests passed: nine independent local clients played real 2v2 and 4v4 while a seeded outlier stayed queued unchanged; ordinary reconnect/real ranked teams, two simultaneous invite-gated 4v4s and actual mixed routing passed. No account or public service modified.

V1165: the team queue sends capability-gated personal wait seconds and own widening RP window immediately and once per second. Separate client state validates correct team size, integral monotonic age and allowed radius, rejects stale/malformed/wrong-mode updates, and clears on cancel, match, reconnect or party transitions. No other player identity, rating or resources are disclosed. Four final exact network tests passed: real nine-client mismatched-rating queue, both ordinary team sizes, private invited squads and mixed arenas. The next native UI update shows this actual telemetry without rebuilding the ladder every second.

V1166: the native random-team lobby displays authoritative elapsed search seconds and the player's own expanding rating window beside team size and map preference. A lightweight caption update leaves ranked list nodes and scrolling intact; cancellation or match start clears stale queue information, and invited squad UI is unchanged. Three exact tests passed with actual 2v2/4v4 clients, a real 10-second/150 RP expansion, visible caption and unchanged ladder nodes, private squad matches and the nine-client fairness scenario.

V1167: after the human's own offline defense ends, the actual still-active ally bot boards can be watched with the existing action row. Cycle through allies or return to the own board; observed resource HUD, forecast, towers and live projectiles reflect that board, explicitly read-only. No tap, placement or command can alter either board while watching. Switching clears per-board effect identifiers, preventing a different board's enemy ID from creating phantom shield breaks. Real 2v2/4v4 elimination, ally projectiles, safe return and genuine result were verified; prior actual aid, practice and effect privacy passed. Online team board privacy remains unchanged; no public spectator protocol.

V1168: live ally observation now plays only the actual watched board's short combat SFX through the existing local audio bus, while respecting normal mute/volume limits. Per-board sound IDs are reset on switching, existing impact history is discarded instead of replayed, repeated snapshots cannot replay sound, and returning to the own board remains silent until a genuine new event. Four exact native tests passed, including real 2v2/4v4 watched ally attacks and event delivery, no duplicate/switch replay, real ranked audio and volume controls; no new music or audio asset was added.

V1169: practice replay now advances one of four real deterministic formation scenarios, while keeping the chosen difficulty, arena, equal starting resources and no online RP. Moonbridge, Thunderforge and Clockwork have three additional legal role swaps on their real pads at identical total kit cost; Sakura uses its four established formations. Results identify the actual formation number. Four exact tests passed: all 16 legal layouts, genuine Veteran variant matches on three arenas with real projectiles and actual outcomes, standard arena regression, native replay and spectator behavior.

### V1170 — Complete team-practice debrief, real ally observation and fairer matchmaking

The competitive team flow now avoids blocking compatible players behind an unmatched rating outlier; actual personal wait/rating window remains visible without redrawing the ladder. Offline 2v2/4v4 results show individual genuine contributions, a field debrief from actual shrine leaks and four replay formation scenarios. After the player's defense finishes, they may watch a still-active ally bot's actual board, attacks and original synchronized SFX in read-only mode, then return to their own field. A 21st Android job exercises actual elimination, teammate projectile/audio event, read-only touch, visible 4/8 contribution cards and exact field debrief, and a real formation-two rematch without duplicate records. All 20 V1160 jobs retained. Exact full source and all installed jobs must pass before a signed APK is delivered. No public server, no production payments or ads, and no physical-phone claim.

V1171: conservative default remains 16 connections. An isolated invite-gated private lab operator may explicitly configure 16–32 peers before listening, never through a player command, never without an invite, not while running. The backend remains loopback-only; invalid environment values fail before listening, and operational metrics expose only aggregate peer limit. Real independent 16/32 authenticated connections and rejection of the 17th/33rd were verified, alongside the prior 16-client solo and concurrent 4v4 regressions. Connection count is not certification of 30 Hz simulation or internet latency; no public deployment or cost.

V1172: actual 32 invite-gated independent local clients completed four simultaneous isolated 4v4 matches with real projectiles per match, four persisted outcomes, correct separate Elo and conserved 32,000 RP. Smaller but genuine three-tower tactics kept the regression bounded (55.145s accelerated local wall time with other source tests running). Aggregate 40,112 team snapshots / 93,766,192 bytes; peak 3,892 bytes. Server advance p95 50.247ms and poll+tick p95 60.283ms with 249/2509 slow ticks: the 32-peer lab is functional but **not** a validated stable 30 Hz capacity, so the 16-peer default remains. Next priority is reducing authoritative server work before claiming a larger deployment.

V1173: authoritative account-to-peer index removes linear scans from live snapshot routing while retaining a closing connection's reservation until disconnect cleanup, eliminating a duplicate-auth race that could otherwise mark a new session offline. Actual open/closing duplicate authentication was rejected, then the same 2v2 seat resumed with unchanged grace and a real placement. Five focused source checks passed (including 32-peer real load and existing team/mixed/capacity). Same-process 16,000 real-account lookups per sample: median 133.662ms old versus 35.656ms indexed (~73% less for this operation). Four genuine concurrent 4v4 lab results, exact same 40,112 snapshots / 93,766,192 bytes; local server advance p95 41.545ms vs prior 50.247ms, 169/2509 slow ticks vs 249/2509. Still not a stable 30 Hz claim; default remains 16.

V1174: raised-capacity invite-only lab experiments with two fixed team snapshot phases, allocating new matches to the lighter phase (including solo load). Every board still advances at the same 30 Hz target; each team receives the same 15 Hz snapshot cadence and all members share one match frame. Real 32-client/four-4v4 test confirmed evenly balanced phases, peak 16 periodic snapshots per tick instead of 32, exact per-match interval multiples and conserved results. Four final exact network/batch checks passed. Observed local p95 advance 51.079ms and 295/2509 slow ticks under concurrent source tests, worse than V1173's separate sample; no speed claim. This experimental scheduling is confined to raised private lab caps; 16-peer default retains exactly the prior snapshot count and bytes.

V1175: authoritative PvP snapshots now use the already-found guardian's exact upgrade/refund formulas instead of rescanning the tower list twice, and compute actual active Warden positions once per snapshot while preserving original first-source order, eligibility, freeze/mute and true shield links. Normal mutation still goes through the same legal actions/economy. Five exact source checks passed, including historical real sell and tactical snapshot, actor readability and independent team frames. In a bounded isolated 12-guardian/28-enemy fixture, 350 alternating exact quote/link projections measured median 151.174ms prior vs 74.255ms retained (~51% less for this specific projection work, not whole-frame or public-server FPS). No visual/packet field or combat balance intentionally changed.

V1176: the Adventure screen now features the complete illustrated PvP arena card near the campaign, accurately labeled 1v1/2v2/4v4 and offline team practice rather than obsolete 1v1-only wording. The disconnected arena opens with the team illustration and prominent actual 2v2/4v4 play buttons above account/server setup; once connected, the native solo/online workflow restores its proper controls and rival artwork. Five final exact source tests passed: visible game-first entry, actual 4v4 offline launch, real ranked duel and friend match, mode cards and offline team regression. Existing functions and the explicit not-public notice remain intact.

V1177: reusable native competitive battlefield camera renders the real board at 1.35× geometry inside a clipped view, clamps drag and resize, and keeps the exact same 10×8 authoritative cells. Zoom-only touch uses release-to-act; actual drag, cancelled touch or multitouch cannot deploy or spend gold. Default full-board press behavior is unchanged. Four final exact native checks passed including genuine authorized two-tap placements and exact 720→595→470G, no drag/cancel/multitouch spending, camera boundaries, painted actor readability and ordinary team/price snapshots. The next step connects this camera to the available in-battle UI.

V1178: the real native solo and team combat HUD now has ZOOM +/−, enlarging the original arena drawing geometry by 35% while retaining clipped panning, true server cells, all guardian controls and actual projectile effects. Drag cannot deploy; release-to-place is legal; background pause cancels an in-progress gesture; Android-style Back returns to whole-field view before battle-leave. Four final exact native tests passed, including genuine 4v4 zoom, no drag/pause spending, real 125G guardian and live projectile, actual solo and ranked 2v2/4v4 networks, and ordinary offline practice. No asset upscaling or FPS claim; the mobile graphic remains native.

V1179: the zoomed competitive arena shows a native overview of the actual map painting, both routes, blocked tiles and the exact visible camera rectangle. Tapping it only navigates the enlarged field; covered pad coordinates are excluded from Android touch reports. The real 4v4 headless regression confirms map navigation and dragging do not spend gold or place a guardian, a legal tap still spends exactly 125G, Back returns to the whole field, and genuine projectiles and campaign preservation remain intact. Four native focused checks passed (zoom, gestures, team practice, online duel); installed Android touch validation is the next milestone.

V1180 Android milestone: distinct arm64/x86_64 test package and 22 verification jobs, keeping all previous installed scenarios. The new installed test uses real reported touch coordinates for 4v4 map zoom, minimap navigation, a real drag with no placement, legal 125G Spirit Archer placement, Back to 100%, and a genuine projectile. Source and Android gates must pass before delivery; no device or online-production claim.

V1181: the close-view arena minimap now displays actual current-board guardians, moving enemies, larger boss markers and the hero, with distinct shapes/colors. Marker updates are driven by existing snapshots only while visible; there is no new network subscription or opponent-position disclosure. Genuine 4v4 placement, movement and allowed ally observation replace the marker set when switching boards; map taps remain read-only. Four exact native checks passed (live minimap, actual zoom, 2v2/4v4 spectator, real two-client ranked duel), including preserved campaign. Installed Android visual proof remains for the next APK.

V1182: offline 2v2/4v4 now have a compact ornate current-formation badge directly in the combat header, so a replay visibly indicates the actual next formation rather than only showing it on the result page. The badge reads the real practice variant and occupies the existing header, never appears in ranked or friend matches, and uses delayed visible-layout reporting for installed evidence. Four exact tests passed: Veteran formation 1 -> 2 replay, 4v4 zoom and badge bounds, normal 2v2/4v4 practice, and genuine ranked 1v1; no campaign or RP changes.

V1183: competitive team snapshot batches now project public members, both team scores and both combat times once per actual frame, then add only the relevant allied build timers. Every per-seat state remains independently mutable; exact original public projections, same-tick actions, forfeit, private fields and support rules are covered. Four checks passed, including 32 authenticated private peers running four real 4v4 matches, four persisted results and 32,000 RP conserved. In the fixture, median 1,500 two-team public projections fell from 239.620 to 110.292 ms; the concurrent private lab observed server-advance p95 31.629 ms and 119/2,509 slow ticks. This is not a stable-30-Hz certification or public deployment; actual network timing/bytes vary with the test run.

V1184: V1180 Android evidence showed one physical finger generated both ScreenTouch and emulated mouse events, causing two minimap navigation reports, two drag completion reports and a lost legal release-to-place gesture. Ranked arena and minimap now consume only the synthetic emulated mouse events while preserving genuine touch and desktop mouse. Four exact focused tests passed, including both Android-event orderings, real desktop mouse placement, exact gold, genuine multi-touch cancellation, one navigation report and existing 4v4/1v1 native games. This fixes a concrete installed failure, but still requires a rebuilt Android test. V1180 is withheld.

V1185 corrective Android milestone: V1180's main installed script plus ten network wrappers accidentally retained V1170's test identity; these reusable entry points now derive the exact version/package from the export preset. A mandatory preflight checks the workflow identity, all 19 versioned scripts, all ten shell wrappers, evidence output and five regression cases (including deliberate stale package/wrapper failures) before emulator jobs run. The previous pacing failure was SDK image archive corruption before launch. All 22 Android checks are retained; the new build also verifies single real minimap/drag events, genuine 125G placement and the visible formation-two rematch before capturing proof. No APK delivery until the rebuilt package is completely validated.

V1186: live competitive minimap marks the actual shrine endpoints, increases contrast on enemies in the final two real route steps, and displays an orange threat ring only when a genuine hostile is approaching that shrine. Merged routes share one endpoint indicator; no guessed nearest-screen-distance warnings, hidden opponent data or combat actions. Four exact native tests passed including a genuine 4v4 enemy approach and eventual defense loss, allowed ally observation, zoom touch/desktop safety and real 1v1 network match. The next Android milestone will verify actual visible threat transitions.

V1187: the real competitive Akira now has a restrained on-field readiness ring, gold only when the authoritative Dragon Slash cooldown is ready and blue proportional to genuine recovery. It is absent outside the active wave and never predicts, casts or alters gameplay. Four exact tests pass including an actual rejected empty cast, actual damage contacts, exact zero-to-recovering cooldown fraction and genuine team/solo camera combat and audio; Android visual proof remains for the next verified package.

V1188: real 2v2/4v4 authoritative quick callout core. Four predefined tactical signals (Gate A, Gate B, Need Aid, Nice Defense) use the authenticated team action sequence, four-second sender rate limit and three-second lifetime. Only own-team snapshots include active signals; no arbitrary text, opponent disclosure, gold, score, or rank changes, and forfeited seats cannot emit. Four tests pass, including actual independent 4/8 WebSocket players, ally-only receipt during real matches, isolated team victories and ladder preservation, expiry/replay/rate tests and existing team aid. UI capability and presentation are next; no production server.

V1189: online 2v2/4v4 team scoreboard offers four quick tactical callouts only when the actual server snapshot advertises support. The native banner shows the real confirmed own/ally signal, expires with authoritative ticks, never captures touch or covers the minimap, and disables the sender controls for the server-enforced cooldown. Offline AI and older servers do not advertise the controls. Four exact focused checks passed: real mixed Clockwork team UI sent Gate B, an independent ally received it and sent Need Aid back, the native banner displayed both with unchanged 900G and the real match ended in perfect team defense; fixed-signal privacy, ordinary offline 2/4 and real solo duel also passed. Installed Android callout proof is the next milestone.

V1533: Vanguard mobile ranger and arcanist fire genuine tracked projectiles, not immediate line effects. Server damage occurs once when the shot reaches a living original foe; melee, worker economy, and role stats remain unchanged. Seven focused native source tests passed; installed validation remains separate.

V1534: the Vanguard map now shows real paid raid counts at the correct gate, then live raid, boss and near-shrine warnings in a dedicated compact HUD line. The accepted own-team frame is the sole source; no prediction or spending. Four focused native tests passed.

V1535: actual accepted Vanguard frames drive original local combat SFX, confirmed paid recruit/forge, arrow/arcane impact and melee contact, respecting mute and volume. Old/repeated snapshots do not replay sound; offline/private native gameplay remains genuine. Four focused tests pass.

V1536: dedicated original Bulwark shield-warrior atlas, nine transparent idle/walk/bash poses selected by actual fighter projection. Original 1263×1246 source, optimized 1536×1536 atlas with 512px cells and enlarged 4096px master, explicitly not native 4K. Three focused source tests passed; installed proof remains separate.

V1537: dedicated original Ranger nine-frame transparent sprite atlas, real walk and bow draw/release poses. Original 1281×1228 source, 1536px mobile atlas/512px cells and enlarged 4096px master, not native 4K. Four focused tests pass, full native offline duel/grand combat unchanged.

V1538: ranged fighters now hold the genuine draw/channel and launch on attack pose two (third frame), then apply damage only on the original living target's true impact. Fallen-before-release cancels. Nine focused native tests pass, including full independent 2v2 and 4v4 and native private UI.

V1539: new original Arcanist nine-frame transparent battlemage atlas with actual staff cast/release state. Original 1312×1199, 1536px atlas/512px cells and enlarged 4096px master, not native 4K. Four focused source tests pass.

V1540: four original Vanguard role identities, 36 distinct transparent idle/walk/attack frames and actual synchronized third-pose sword/shield contact, with genuine directional impact effects and prior ranged shot timing. The fourth source is 1263×1246; its runtime atlas is 1536px with 512px cells, enlarged master 4096px (not native 4K). Nine focused tests pass. Full regression + Android gate pending.

V1541: both actual V1530 private Android attempts navigated back out of the connected registration screen when the fixture sent Android Back. Focused text Back now closes the entry first; Enter preserves text, releases focus, and the fixture verifies the actual current full-name registration target before tapping. Native focused test and six Python evidence tests pass. V1530 withheld despite actual offline duel success; rebuilt V1540 identity requires Android validation.

V1542: optional original Emerald Stair 13×17 portrait duel model, genuine 33-cell route and separate offline record; actual six waves and paid sends pass. Classic and team layouts retain original geometry. Five focused source tests pass; art and native selection next.

V1543: genuine native map preview and selectable Emerald Stair portrait offline duel; actual 33-cell route, over 90% field height and complete paid-combat run. Classic and teams retained. Four focused source tests pass. Private portrait and dedicated artwork next.

V1544: original dedicated Emerald Stair painting, 1086×1448 source, exact 1170×1530 mobile texture, enlarged 3120×4080 master (not native 4K). Three focused source tests pass including actual painted portrait duel and preserved classic/grand art.

V1545: optional portrait local-host capability and exact room arena negotiation, two independent authenticated clients completed six actual waves with same-map reconnect and same result. Classic queue packets unchanged; four focused native tests pass.

V1546: private native Emerald Stair room selector and actual matching arena/size, authentic six-wave 1v1 between two authenticated local clients, offline portrait and classic/grand modes retained. Five focused source tests pass; not a public service or installed APK claim.

V1547: larger foot-aligned original warriors, visible accurate roster traits and actual occupied HP/tier; rune ring on paid recruit and crest on true forge. No economy/stat changes or stale reconnect/duplicate effects. Four focused source tests pass.

V1548: Vanguard real interactive minimap, own-team living moving fighters and actual gate/raid/boss/shrine data, camera-only gestures and overview Back. Four focused source tests pass; no gameplay/economy changes.

V1549: actual initial path-distance reach highlight on selected formation slot using role or occupied fighter range, not a fixed circle or invented prediction. No spend until recruit, disappears in combat. Four focused source tests pass.

V1550: signed test milestone for original Emerald Stair portrait offline and private 1v1, existing classic/2v2/4v4 preserved, actual minimap, initial reach and paid fighter cues. Three new installed Android scenarios retained alongside 49 prior scripts (55 jobs total). Source and installed validation pending.

V1551: actual per-seat cleared-wave receipt for earned gold, investment subset, Ember and real own-team/living formation outcome; no new credit, no rival wallet. Four focused native tests pass.

V1552: genuine compact cleared-wave reward recap on the native HUD, actual own earned gold/Ember/income, shared KOs and living fighters. Hides during combat to retain field space. Four focused tests pass.

V1553: all seven real legal Vanguard rival monster sends now reachable in two native pages with current wave unlock/Ember/target and accurate stat/income hints. Actual paid shield, warden and scarab spawns on opponent board proven. Four focused source tests pass.

V1554: actual cause of result shown in native HUD, including exact authoritative active combat seconds for tied objectives. Both full offline and real private native 1v1/4v4 source tests pass.

V1560: Vanguard ranked-capable **loopback-only** local test server can be launched with `godot --headless --path shadow-siege-native --script res://pvp/vanguard_dev_server.gd -- 9084 --ranked-lab`. Without that host option all existing private matches stay unranked. Separate 1v1/2v2/4v4 seasons, durable real results and private personal recent records; no public production endpoint. Exact Android milestone adds ranked portrait duel and ranked grand 4v4 while preserving previous installed scenarios (57 jobs total). Native and installed validation pending.

V1570: the unreleased V1560 candidate was withheld after a genuine ranked KO-count/tiebreak mismatch was discovered during source review. This release corrects actual objective/time ranking, retains the independent local seasonal ladder, includes the original casual Dawnkeeper with bounded actual healing and nine poses, and preserves the older scenarios. New exact Android identity plus 57 installed validations; full native and Android tests must pass before delivery.

V1580 candidate: personal Vanguard ladder standing and promotion/streak, actual same-team gate signals, shareable accepted match summary and real raid economy guide; Veteran AI with true legal strategy and independent personal records. 56 exact Android scenarios, 26 wrappers, 59 workflow jobs. Unreleased until the exact native and Android verification is green (V1570 still precedes this candidate).

V1590 candidate: themed native scrollable Vanguard guide/ladder/summary, live own-team squad gate status and direct allied gate camera focus in 2v2/4v4, exact immutable warrior-stat reuse. 56 exact Android scenarios, 26 dynamic wrappers, 59 workflow jobs; new real installed scroll and squad gate proof extend existing tests. 783 native source scenarios. Only deliver after exact signed APK + source + installed Android verification.
