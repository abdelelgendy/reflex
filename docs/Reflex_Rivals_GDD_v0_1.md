# Reflex Rivals

## Game Design Document

Version 0.1 - December 7, 2026

Working title. Production baseline for a prototype; gameplay values are untested starting targets.

Build a mobile-first Roblox dueling game where aiming, timing, reactions, and short tapping clashes directly control a continuous sword fight. The art direction is cartoony anime with chunky low-poly characters, warm daylight, readable silhouettes, and exceptionally clean feedback.

The first milestone is a satisfying 1v1 fight. Every additional feature must preserve the feeling of reading an attack, responding correctly, and seeing an immediate, believable result.

![Gameplay visual direction](art/courtyard-concept.jpg)

Concept image, not implemented gameplay. The large parry callout is illustrative; the production HUD uses a smaller callout that preserves the opponent silhouette.

---

## 1. How to use this document

This GDD is the current development reference. It supersedes the earlier guessing-game and party-game shortlist. It specifies the intended product, an implementable prototype, release gates, and later expansion. It is not evidence that the game or repository has been built.

| Status | Meaning | Examples |
|---|---|---|
| Confirmed direction | Explicitly established in the conversation | Roblox; mobile skill combat; cartoony anime; low-poly style; no neon; attack, defend, counter, clash; exceptional UI/VFX polish |
| Proposed baseline | A concrete choice made here so development can proceed | One sword kit; 1v1 first; 100 HP; controls; arena dimensions; match format |
| Tune in playtests | A measurable value that must be validated | Damage, timing windows, camera strength, aim difficulty, rewards, queue thresholds |
| Later feature | Designed at a high level, outside the first playable build | 2v2, ranked seasons, additional weapon kits, tournaments |

The project owner owns scope and release decisions. Design owns rules and tuning. Engineering owns reliable implementation. Art, animation, audio, and UI own presentation within the combat-readability rules. These are role responsibilities; no staffing assignments or delivery dates have been committed.

Change process: record the problem, propose a change, identify affected systems, test it, then update this document and the configuration version. Keep one version of combat rules per match. Do not silently change live match timing.

Reading order: sections 2-4 for the product; 5-10 for combat; 11-15 for experience and polish; 16-22 for production and operations; 23-25 for implementation sequence and verification.

## 2. Product vision and player promise

**Pitch:** Beat your friends in short anime sword duels where your aim, reactions, and timing control every exchange.

**Player promise:** I can understand the controls quickly, improve with practice, recognize why an exchange went wrong, and immediately try again.

The reference to For Honor concerns close-range duel framing, readable attack anticipation, reactive defense, and counter opportunities. Characters, animations, rules, interface, sounds, and assets will be original. This GDD does not reproduce that game's full combat system.

| Pillar | Required player experience | Design consequence |
|---|---|---|
| Simple actions, growing mastery | First match is understandable; later matches reward skill | Three primary buttons and two attack gestures; shallow menus |
| Direct competition | The opponent's choices and responses matter | Both players act during the same continuous fight |
| Satisfying contact | A good input has a crisp, convincing consequence | Shared animation, VFX, audio, UI, and haptic timing specification |
| Readable spectacle | Players can follow the next attack after an exciting hit | Short effects, preserved silhouettes, restrained camera motion |
| Fair progression | Purchases and time played do not improve combat stats | Cosmetic rewards and equal rules for the starting kit |
| Easy social replay | Friends can challenge and rematch with little friction | Quick friend duels, optional spectators, immediate rematch flow |

Audience hypothesis: Roblox players who enjoy anime presentation, short competitive games, and playing with friends. Test with both inexperienced touch users and confident competitive players. Voice chat and knowledge of anime are unnecessary.

Success means voluntary replay, understandable losses, consistent touch control, and stable performance. Popularity, retention, revenue, and a feeling of mastery must be demonstrated through testing; they are not guaranteed by the concept.

## 3. Scope and release boundaries

| System | First playable | Closed alpha | Later |
|---|---|---|---|
| Combat | Timing strike, parry, counter, dodge | Precision strike and clash; full kit balanced | New weapon kits after parity testing |
| Opponents | Clearly labeled training bot and direct 1v1 | Casual public 1v1 and friend invitations | 2v2 and ranked matchmaking |
| World | One simple training ring | One finished courtyard and compact lobby | Additional visually distinct, fair arenas |
| Presentation | One complete attack/parry/counter feedback sequence | Complete animation, UI, VFX, audio and accessibility settings | More cosmetic presentations |
| Progression | Session-only results | Persistent cosmetic XP, coins and a small wardrobe | Seasons and wider collection |
| Monetization | None | Cosmetic previews and entitlement testing | Small cosmetic shop after core quality gates |
| Operations | Debug tools and local event log | Staging telemetry, reconnect handling, moderation and support flow | Live events and experiments |

Do not add trading, pets, stat rolls, gear rarity, an open world, story quests, daily-loss penalties, paid revives, or a large minigame collection to the initial production scope. There is one shared combat system; skill interactions occur inside the fight.

Public launch includes casual 1v1, friend challenges, practice, one finished kit, one arena, essential settings, reliable saving, and a modest cosmetic catalog. Ranked and 2v2 require separate gates rather than becoming blockers for proving the duel.

## 4. Session, match and round flow

**Core loop:** enter a duel, read the opponent, prepare an attack, react to contact, exploit an opening, resolve the match, review one useful result, rematch or change opponent.

The initial casual format is a single round with 100 HP per player and a 75-second active timer. Typical complete matches should feel approximately 60-100 seconds, including short transitions; actual duration must be measured. A best-of-three set is a later friend/ranked option, not the default casual format.

| Stage | Proposed behavior |
|---|---|
| Join | Load settings and appearance; expose Play, Challenge Friend, and Practice |
| Match ready | Confirm both players and loaded critical assets; cancel cleanly if either fails to load |
| Intro | Place fighters 10 studs apart; show a 3-second countdown; no damage before GO |
| Fight | Run the 75-second timer with normal movement and all available actions |
| Knockout | First player at 0 HP loses; freeze further score-changing combat |
| Timeout | Higher remaining HP wins; equal HP enters 15-second overtime |
| Overtime | No HP reset. The first adjudication tick with unequal HP decides the winner. Equal simultaneous damage continues; both at 0 or a tied overtime expiry is a draw |
| Result | Show winner/draw, one useful skill stat and earned rewards; cosmetic finisher lasts at most 2.5 seconds |
| Replay | Both choose Rematch or either leaves; an unanswered rematch offer expires after 10 seconds |

The timer continues during clashes. If time expires during an already-started clash, resolve that clash, then evaluate HP; the overrun is limited to the remaining clash duration. Simultaneous ordinary hits are resolved in one batch before testing for a knockout.

Disconnect rules: an established disconnected player forfeits an active casual match. An interruption before GO cancels with no win or loss. A returning player returns to the lobby, not into an already-resolved fight. Persistent network faults must never repeatedly grant rewards.

## 5. Arena, movement and camera

The duel takes place on a flat circular ring approximately 32 studs across, with a soft collision boundary. Decorative fences can break during a finisher but cannot change competitive collision. Ring-outs do not decide normal matches in this version.

| Parameter | Prototype baseline |
|---|---|
| Standard movement speed | 10 studs/second |
| Speed while preparing an attack | 5 studs/second |
| Melee validation reach | 7 studs at contact |
| Counter validation reach | 8.5 studs, including short authored step |
| Dodge travel | Up to 3 studs, constrained by the arena |
| Starting separation | 10 studs |
| Combat jumping | Disabled; player learns dodge instead |

Use a predictable locked-on camera behind the player, keeping both fighters and their weapons visible. The left thumb controls approach, retreat and orbit. The camera handles opponent framing automatically; manual camera skill is not a requirement. Avoid rotation snaps when fighters cross or reach the boundary.

During a committed attack, movement follows a small authored step and reduced steering. No instant gap closing or unlimited tracking is allowed. A visible swing can miss because of distance, dodge, or aim. The range cue should communicate this before commitment.

Camera targets: approximately 65-degree base field of view; minimal shake; a small, brief impact impulse; no full rotation or forced viewpoint change during active defense. These numbers are presentation hypotheses. Provide reduced-motion and camera-shake controls. A clash can tighten framing but must restore the previous camera smoothly.

## 6. Mobile controls and input behavior

Design for landscape phones first, then tablets and desktop. Roblox's [mobile input documentation](https://create.roblox.com/docs/input/mobile) describes landscape orientation, preferred input detection, and action-based bindings. Use those platform facilities while implementing the game's gesture rules below.

| Control | Touch behavior | Desktop equivalent |
|---|---|---|
| Move | Left thumbstick; combat camera stays locked | WASD |
| Attack: timing | Press and hold ATTACK; release near the meter's marked zone | Hold/release left mouse button |
| Attack: precision | Drag outward from ATTACK into the aim pad; steer the reticle and release | Hold left mouse and drag beyond the same normalized threshold |
| Parry/block | Tap PARRY shortly before contact | F |
| Dodge | Tap DODGE; use current movement direction, otherwise backstep | Space with WASD direction, or backstep |
| Counter | ATTACK changes to COUNTER during the earned window; tap once | Left mouse click during the same window |
| Clash | ATTACK becomes a large rhythm-tap target | Left mouse click to the same beats |

One ATTACK button supports two gestures. Holding mostly still is a timing strike; dragging past a proposed 12% button-diameter dead zone latches precision mode for that action. Precision mode stays latched until release or cancel. Its score uses aim only; the player is not asked to solve aim and timing simultaneously.

Preparing an attack is limited to 0.9 seconds. A marked cancel strip allows cancellation before commitment, followed by 0.15 seconds of neutral recovery. Committed attacks cannot be cancelled in the first version. Feints are a later balance decision.

Buttons must be comfortable for two thumbs, with generous separation and a target of at least 56 logical design pixels on the reference layout. Validate physical touch size on real phones rather than trusting a pixel number. Respect safe areas, offer left-handed mirroring, adjustable scale, and optional haptics. The aim reticle appears above the thumb's occlusion region.

Track touch identities. A second finger cannot create an extra attack; releasing the movement finger cannot release an attack. App focus loss cancels uncommitted preparation. UI panels cannot leave held inputs active. Changing input device during a match retains the same rules and restores clear prompts.

## 7. Attack rules and scoring

The starting weapon is one original training sword with equal reach, damage rules, wind-ups, and hitboxes for everyone. Weapon appearance is cosmetic. Strong visual variety comes later, after the base animations and effects are proven.

**Timing strike:** a clear marker travels toward a fixed target zone while ATTACK is held. Release time is measured from the accepted preparation start. A quick press is a weak but valid strike. The meter's movement must be smooth and deterministic, not dependent on frame count.

| Timing release | Damage before defense | Meaning |
|---|---|---|
| 0.48-0.62 seconds, inclusive | 22 | Perfect |
| 0.35-0.75 seconds, excluding perfect | 18 | Good |
| Any other valid release before 0.90 seconds | 12 | Weak |
| No release by 0.90 seconds | 0 | Preparation expires; no automatic attack |

**Precision strike:** dragging steers a reticle over a small moving target badge near the opponent. Grade the distance between reticle and target in a fixed normalized aim space at release. The target movement is seeded and time-based. Camera position, display resolution and cosmetic appearance cannot enlarge the logical scoring zones.

| Aim error, in normalized aim-pad units | Damage before defense |
|---|---|
| At most 0.12 | 24, perfect precision |
| More than 0.12 and at most 0.35 | 20, good precision |
| More than 0.35 or preparation expired | 0, miss |

Release commits the action. The opponent then receives a clear wind-up: 0.55 seconds for timing strikes and 0.65 seconds for precision strikes. Contact resolves once, followed by 0.45 seconds of recovery. A zero-score precision release still plays a readable miss and recovery, preventing free probing.

Aim/timing determines potential damage; it does not bypass distance, defense or legal state. An attack must still be in range and have a valid target at contact. Precision strikes are physical close-range sword actions; they are not projectiles fired across the arena.

Early tuning question: does precision's modest reward justify its difficulty? Change one variable at a time. Do not compensate with obscure multipliers, random critical hits, or hidden advantages.

## 8. Defense, dodge and counter rules

PARRY is a timed defensive attempt, not a permanently held shield. Its outcome depends on when the incoming contact reaches the defender after the tap. Let d equal contact time minus accepted parry-tap time.

| Timing | Outcome |
|---|---|
| 0 <= d <= 0.14 seconds | Perfect parry: no damage; attacker staggers; counter becomes available |
| 0.14 < d <= 0.28 seconds | Ordinary block: take half incoming damage, rounded up; no counter |
| d < 0, or d > 0.28 seconds | Attempt does not defend that contact |

A missed defensive attempt ends after 0.28 seconds; its recovery prevents another action until 0.55 seconds after the tap. The next parry tap is allowed at 0.70 seconds. A successful parry overrides that recovery with CounterReady. A block uses the ordinary recovery. Holding or repeatedly tapping cannot maintain continuous protection.

**Dodge:** travel lasts 0.35 seconds, with an initial evade interval from 0.06 to 0.23 seconds after the accepted input. A further 0.15-second recovery ends at 0.50 seconds; no attack or defense can begin before that point. Dodge cooldown is 1.10 seconds from the original input. The character must move clearly with the evade interval. Movement is clamped at walls; dodging cannot teleport through the opponent or outside the ring. A well-timed dodge prevents contact damage but creates no guaranteed counter.

**Counter:** perfect parry staggers the attacker for 0.75 seconds and grants the defender a 0.45-second input window. ATTACK becomes COUNTER. Tapping starts a 0.25-second follow-up with 18 damage, followed by 0.45 seconds of recovery. At the latest legal input, contact occurs at 0.70 seconds, inside the stagger window. The counter must pass range validation. It cannot be parried or produce another counter; it is the earned payoff for the original defense.

CounterReady expires if unused. Moving is allowed; starting another defense or cancelling voluntarily ends the opportunity. One parry grants one counter token. Consuming the token, death, round end or state reset clears it.

No stamina meter is included initially. Recovery and cooldowns control repetition. If playtests show defensive stalling, tune punishable recovery and the block outcome before adding another resource system.

## 9. Clashes and resolution priority

A clash occurs when two valid, damaging, committed normal attacks have scheduled contacts within 0.08 seconds of each other, both fighters are in range, neither is evading, and the pair's 12-second clash cooldown has expired. Counters and precision misses cannot start clashes. Clash eligibility is deterministic, not a random roll.

Pause those two attacks, constrain fighter movement, bring the crossed weapons into view, and replace ATTACK with the clash pad. The original attacks are consumed; their normal damage never resolves afterward.

| Clash phase | Duration / rule |
|---|---|
| Readiness cue | 0.30 seconds; both players see the same upcoming pattern |
| Active tapping | 1.20 seconds; four beats centered at 0.15, 0.45, 0.75 and 1.05 seconds within this phase |
| Tap score | Within 0.05 seconds of a beat: 2 points. Within 0.12 seconds: 1 point. Otherwise: subtract 1, score floored at 0 |
| Input limits | First valid tap consumes that beat; extra taps are invalid taps. Holding does not repeat. Maximum positive score is 8 |
| Resolution | Higher score deals 12 damage and a short push; tie deals none. Both return to neutral after a 0.35-second release |

Total presentation is approximately 1.85 seconds. Score accuracy, not unrestricted taps per second. Practice should offer a repeatable clash drill. A tap received after the phase ends is handled only under the bounded network policy, never as an extra beat.

At each contact batch, apply this order: reject illegal/dead/out-of-round actions; validate geometry and aim grade; resolve successful evade; resolve parry/block if active; resolve an eligible attack pair as a clash; otherwise apply contact damage. An ordinary hit staggers for 0.20 seconds and cancels a pending normal attack whose contact lies outside the 0.08-second simultaneous-contact bucket. Within that bucket, valid attacks trade damage if clash is unavailable. Evaluate knockout only after the batch.

This order is gameplay-critical. Write automated tests for it, especially counters, simultaneous knockouts, a timer expiring during clash, and stale inputs arriving after a state change.

## 10. Combat state and baseline configuration

| State | Allowed actions / exit |
|---|---|
| Neutral | Move, prepare attack, parry, dodge |
| Preparing | Move slowly; change attack gesture; release to commit; cancel or time out |
| Committed | Authored wind-up and contact; no new action or cancellation |
| Recovering | Limited locomotion; no attack or defense until recovery ends |
| Defending | Wait for contact or defensive timeout; perfect result enters CounterReady |
| Dodging | Apply bounded movement and evade interval; return through recovery |
| Staggered | No combat input; expire to Neutral unless KO |
| CounterReady | Move and consume one counter token; expire or forfeit it |
| Clash | Only validated clash taps; resolve both fighters together |
| KO / MatchEnd | No damage, rewards, or state changes from late combat inputs |

When states overlap, the server owns the final legal state. A cosmetic animation can blend out without extending or shortening a legal action window. Each action has a unique identifier, accepted start, scheduled contact and terminal result.

| Config group | Initial values to expose |
|---|---|
| Match | 100 HP; 75-second round; 15-second overtime |
| Timing attack | 12 / 18 / 22 damage; 0.55-second wind-up |
| Precision attack | 0 / 20 / 24 damage; 0.65-second wind-up |
| Attack recovery | 0.45 seconds; preparation cap 0.90 seconds |
| Parry | 0.14-second perfect interval; 0.28-second total defense interval; 0.70-second cooldown |
| Counter | 18 damage; 0.45-second input window; 0.25-second wind-up |
| Dodge | 0.35-second travel; evade from 0.06 to 0.23; neutral at 0.50; 1.10-second cooldown |
| Clash | 0.08-second pairing threshold; 12-second cooldown; 12 winner damage |

Keep all values in one versioned combat configuration. Snapshot the configuration when the match begins. Include that version in logs and results. Balance changes must update the reference tables and relevant tests together.

## 11. First-time experience, lobby and social play

The first session should reach a useful interaction quickly. Target less than 30 seconds from completed loading to the first successful hit. This is an internal goal, not a verified benchmark.

Tutorial sequence: move toward a clearly labeled training opponent; release one timing strike; respond to three slow telegraphs; earn one perfect parry and counter; choose Play or continue Practice. Teach precision aim and clashes after the basics, with optional drills. A failed lesson slows down and repeats without mocking the player.

The training bot must use legal actions with configurable reaction delay and imperfect decisions. It cannot read future player inputs or automatically counter every action. Label practice and any bot opponent plainly. Do not place undisclosed bots into ranked play.

The lobby has Play, Challenge Friend, Practice, Wardrobe and Settings. Avoid a long walk to begin a duel. The courtyard can contain a few visible rings for social atmosphere, but matchmaking works from the main UI.

Friend challenges show the requested mode and require the receiving player's acceptance. A rematch keeps both players in the same ring. No automatic messaging outside Roblox is part of development. Use platform-supported invitation and privacy behavior when implementing this flow.

Spectators receive a clean camera and health information, with no input authority or collision. Spectator effects and emotes cannot obscure fighters. Initially support a small number of spectators per ring; measure render load before raising caps.

Results show: winner or draw, perfect parries, landed attacks versus attempts, and one tip tied to the player's largest observable mistake. Do not label a player as slow or bad. Both players get the same clear options to rematch or leave.

## 12. Modes, matchmaking and competitive integrity

| Mode | Release stage | Rules |
|---|---|---|
| Practice | First playable | Bot and focused drills; no ranked rating or farmable economy rewards |
| Friend duel | First playable / alpha | Casual rules; invitations and mutual rematches |
| Casual 1v1 | Closed alpha | Single-round 75-second format; short wait and fair connection priority |
| Ranked 1v1 | Later | Best-of-three proposal; rating and stronger validation after network testing |
| Friend 2v2 | Later | Separate design validation for targeting, team defense and downtime |

Casual matchmaking should prioritize connection quality, then avoid extreme skill mismatches. Proposed queue policy: begin near estimated skill; expand gradually after 15 and 30 seconds; expose Practice while waiting. Never promise a fixed queue time before sufficient concurrent players exist.

Measure outcomes by preferred input, device performance, latency, and experience level. Desktop support is useful for testing, but mouse precision may create an advantage. If an advantage persists after normalized aim tuning, evaluate input-aware matchmaking. Do not fragment a small queue before collecting evidence.

Ranked proposal: hidden rating starts at 1,000; ten placement matches; win/draw/loss outcomes drive an Elo-style update with K=32 after placement. Prototype tier labels and thresholds belong in configuration. Damage, purchases and number of hours played cannot directly add rating. No rating from private friend matches. Confirm concurrency and abuse resistance before opening ranked.

2v2 proposal: two fighters per team, shared round victory, one life per fighter, no friendly fire, a teammate indicator and an explicit target-switch control. Eliminated teammates spectate until round end. Multiple simultaneous attacks could make parrying unreadable; introduce team play only after testing threat indicators, target switching and outnumbered defense. It is not a simple switch on the 1v1 rules.

## 13. Art direction and environment specification

**Visual direction:** cartoony anime, chunky low-poly forms, expressive original fighters, warm sunlight, simple material surfaces and readable impacts. No neon, cyberpunk lighting, dark glowing arenas or realistic gore.

| Element | Direction |
|---|---|
| Characters | Original Roblox-compatible stylized fighters; angular hair; broad expressions; clear hands and weapons |
| Proportions | Consistent combat rig and silhouette envelope; cosmetics respect hitbox and telegraph visibility |
| Starting weapon | Chunky training sword, readable blade direction, modest decorative variation |
| Arena | Cream stone ring, wood rails, tiled dojo roofs, grass, simple trees and distant cliffs |
| Materials | Matte colors, limited texture noise, broad value separation |
| Palette | Sandstone #E7D2AA; clay #BC6246; grass #7B9B55; sky #93CDE2; indigo #4C5277; ink #332A27 |
| Effects | Graphic wedges, paper-like speed accents, short dust puffs and solid stylized sparks |
| UI | Warm cream panels, dark readable outlines, large icons, restrained gold accents |

The concept image supplies mood, composition and proportions. It does not establish final button placement, exact animation, effects timing, or model complexity. The final camera must show both weapons before impact; the opponent cannot disappear behind a large foreground avatar.

Use one standardized animated combat rig. R15 is the initial production proposal; validate deformation and blocky proportions before committing the full asset set. If custom clothing or accessories hide attack cues, simplify them during combat. Player identity can be expressed through approved outfits and face/hair options without changing reach.

Arena expansion should initially change scenery rather than collision, lighting readability or competitive dimensions. Desert temple, bamboo courtyard and cliffside dojo are later art variants of the same tested layout.

## 14. UI specification and motion system

The UI must feel immediate, composed and consistent. Its motion reinforces state; it never invents a hit before confirmation or hides the next decision.

| Region | Required content |
|---|---|
| Top left / right | Fighter identity, health, minimal round/set information |
| Top center | Timer; overtime clearly labeled |
| Center combat zone | Opponent and weapon silhouette; brief telegraph and contact feedback only |
| Lower left | Movement control, with adjustable scale and handedness |
| Lower right | ATTACK, PARRY and DODGE; clear availability and cooldown states |
| Contextual | Timing meter, precision reticle, counter window, or clash pad; only relevant elements appear |

Button states: ready, pressed, held/preparing, committed, cooldown, disabled and context-changed. Use shape, icon and fill changes as well as color. A cooldown shows time remaining through a simple radial fill. Touch release always removes the pressed visual, even if the action is rejected.

| UI motion | Starting target |
|---|---|
| Touch-down feedback | Begin on the next rendered frame; local response target <=50 ms on test phones |
| Button press | Scale from 1.00 to 0.94 over 60 ms, settle on release over 90 ms |
| Small panel enter | 140 ms ease-out; exit 100 ms; no overshoot across active controls |
| Perfect callout | Appear at confirmed outcome, hold about 180 ms, fade by 450 ms |
| Counter prompt | Appear when CounterReady begins; countdown ends exactly with the legal input window |
| HP response | Foreground updates at confirmed damage; trailing loss bar catches up within 250 ms |
| Rematch feedback | Immediate selected state; explicit waiting-for-opponent state |

Timing markers are gameplay representations. Drive them from synchronized time, not eased UI tweens or frame increments. Cosmetic easing can affect the surrounding frame but not the actual scoring marker. At window expiry, both the prompt and acceptance state must agree.

Callouts should occupy no more than approximately 10% of screen width for routine hits and 25% for a brief perfect event on the reference phone. Never cover the opponent's blade, the aim target or another active input. The image's large headline is not the implementation target.

## 15. VFX, animation, audio and haptic timing

Exceptional feedback is a core acceptance gate. A match with placeholder art must already have a satisfying contact rhythm. The target is consistent alignment and clarity, not merely more particles.

Define T0 as the authoritative contact or outcome event represented on that client. Animation contact, effect spawn and sound must share that event identifier and presentation timestamp. Local touch feedback is immediate; confirmed hit damage and result feedback wait for valid outcome data. Do not play a triumphant perfect-parry result for an unconfirmed input.

| Moment | Animation and VFX | Audio / haptic | Starting timing target |
|---|---|---|---|
| Attack preparation | Body anticipates; small meter appears; blade remains readable | Quiet cloth/weapon preparation cue | Begins with accepted local action feedback |
| Committed wind-up | Distinct pose and concise direction accent | Recognizable rising cue, independent of cosmetic pack | Visible for the entire legal wind-up |
| Ordinary hit | One compact contact wedge, opponent recoil, short dust at feet | One sharp transient plus short body layer; optional light pulse | Contact VFX within one rendered frame of visible contact |
| Heavy / perfect attack | Slightly stronger shape and recoil; no screen-filling flash | Stronger low layer, still short | Local presentation freeze target 45 ms, capped at 60 ms |
| Ordinary block | Small directional spark; minimal recoil | Muted clack; light pulse | Same contact event; no perfect callout |
| Perfect parry | Clean circular accent plus crossed-blade spark; attacker recoils | Distinct two-layer metallic snap; one short pulse | Impact alignment target <=33 ms at 30 FPS; counter cue starts with CounterReady |
| Counter hit | Short forward step and crisp impact; dust stays below faces | Clear counter accent without a long voice line | Same confirmation rules as ordinary damage |
| Dodge | Silhouette lean, foot dust and at most a short graphic speed accent | Brief whoosh; no compulsory haptic | Evade interval remains readable through the full motion |
| Clash | Crossed blades, small sparks and a restrained shared meter | Steady beat cues matching tap windows | Beats driven by shared timestamps; active phase 1.20 seconds |
| Knockout | Clear recoil or tumble; brief cosmetic finisher after result lock | Outcome sting, reduced background music | Non-interactive celebration <=2.5 seconds |

Hit-stop is presentation-only: brief pose hold, camera impulse and particle emphasis. It cannot stop the server clock, delay a defender's scoring window, extend an attack, or create a different simulation for each device. Cancel or reduce hit-stop when it would obscure an immediately relevant cue. A motion-reduction setting removes it.

Impact envelope: begin with a tight silhouette at T0; show the strongest shape for roughly 40-80 ms; clear central sparks by 180 ms; fade secondary dust by 350 ms. A perfect effect can be distinct without lasting longer than the next threat's readability budget. These are starting values to validate in slow motion.

**Priority order:** gameplay telegraph and reticle; contact and defense outcome; HP and counter prompt; decorative trails and dust; spectator and cosmetic flourishes. Reduce lower-priority layers first under load. No cosmetic can alter the timing, size or recognizability of a competitive cue.

Use object pools and per-ring effect budgets. Avoid stacking identical hit sounds or letting lingering particles accumulate through rematches. Voice reactions have cooldowns and separate volume control. Music ducks briefly around important contact cues; subtitles/icons carry necessary information for muted play. Haptics are optional and never the only signal.

Author each feedback package as one versioned event asset: event ID, contact anchor, animation marker, effect offsets, audio onset, UI response, camera envelope, cleanup time and reduced-effects variant. Deduplicate repeated network events. Cancel obsolete prompts on state change, discard a late flourish after match end, and restore the camera and buttons after every interruption. Budget sound concurrency per ring so a clash never buries the next defense cue; test for clipping on phone speakers and headphones.

Polish review must capture touch input, visible contact, sound onset, UI change and state transition on a shared timeline. Review normal speed, frame-by-frame, muted, reduced-motion, and lowest-graphics versions. Fix timing mismatches before adding decorative layers.

## 16. Asset and content inventory

| Asset group | Minimum alpha deliverable | Verification |
|---|---|---|
| Fighters | One shared rig; two visually distinct original outfit sets | Same reach and readable silhouette |
| Weapon | One sword model, two cosmetic colorways | Same collision and telegraph presentation |
| Environment | One ring, compact dojo courtyard, spawn and spectator positions | No collision holes or camera traps |
| Locomotion | Idle, forward/back/orbit movement, turn, dodge in required directions | Blend correctly while locked on |
| Combat animation | Prepare timing, prepare aim, normal strike variants, miss, block, parry, stagger, counter, clash enter/loop/resolve, KO | Contact frames match scheduled outcomes |
| Effects | Hit, perfect hit, block, parry, counter, dodge, clash, KO and dust | Pool cleanup; reduced-effects alternatives |
| Audio | UI press, attack preparation, swing, hit, block, parry, counter, dodge, clash beats, KO, results and one music bed | Original/licensed assets; normalized loudness |
| UI | Main menu, HUD, drills, results, challenge invite, wardrobe, settings, loading/error states | Touch, safe areas and localization tested |
| Shop preview | At least one complete preview per planned cosmetic type | Shows the exact item and its combat-safe presentation |

Every asset entry records creator, source/license, working file, export, Roblox asset identifier when uploaded, version, reviewer and status. Names and IDs must be real before production integration. No placeholder asset identifier should reach a release build.

Initial geometry budgets are planning targets: roughly 3,000-6,000 triangles per visible fighter including weapon, a modest environment set, restrained texture sizes and a small active effect count. The measured phone frame budget takes precedence over these estimates. Do not treat a triangle count as proof of performance.

## 17. Progression, rewards and monetization

Progression expresses experience and style. It does not improve damage, reach, parry windows, dodge immunity, aim tolerance or tapping scores.

| Reward | Initial proposal | Purpose |
|---|---|---|
| Cosmetic XP | 80 for a completed eligible match, plus 20 for a win | Unlock visual milestones |
| Soft currency | 30 coins for completion, plus 20 for a win | Buy earnable cosmetics |
| Starter cosmetic | About 150 coins | Provide an early understandable goal |
| Larger earnable item | About 600 coins | Provide a longer cosmetic goal |
| Practice / cancelled matches | No farmable currency | Keep drills useful without economy exploits |

Eligibility requires genuine participation, a valid completed match and no duplicate reward grant. Repeated friend matches can earn modest rewards, but abnormal repetition triggers a configurable earnings cap; tell players when a cap applies. Private rules that change outcomes do not award ranked progress.

Start with a small catalog: two free outfits, two earnable sword appearances, two paid cosmetic bundles, two victory poses and two finisher presentations. Reuse rig and animation constraints. All paid items have an accurate preview and clear permanence/contents.

Proposed price-test bands, not approved prices or revenue assumptions: 49-99 Robux for a small cosmetic, 149-249 for a substantial effect/appearance pack, and 299-399 for a multi-item bundle. Retrieve the actual platform price at purchase time. Evaluate demand before expanding the store.

Sell outfits, weapon appearance, victory poses, short finishers and private-party presentation controls. Public gameplay modes remain accessible. Do not sell combat strength, easier skill checks, extra lives in competitive matches, streak repair, outcome changes, or paid random rewards in the initial design.

Use the appropriate platform entitlement flow. [Roblox's developer-product documentation](https://create.roblox.com/docs/production/monetization/developer-products) distinguishes repeat purchases from one-time passes and describes receipt processing. Permanent owned items need durable ownership checks; repeatable product receipts require idempotent grants. Closing a purchase prompt is not proof that payment succeeded. A failed save must not silently lose a paid entitlement.

Show offers from Wardrobe and results navigation, with an easy exit. Never interrupt a wind-up, counter window, match loss, or rematch countdown with a purchase prompt. Revenue is a result to measure after players value the experience.

## 18. Technical architecture and persistence

Use a server-authoritative combat model. The client provides intent and renders responsive feedback. The server owns health, legal state, range validation, cooldowns, scores, match results and rewards. Roblox's [client-server security guidance](https://create.roblox.com/docs/scripting/security/client-server-boundary) requires validation of client-sent data; the following module layout is our implementation proposal.

| Module | Responsibility |
|---|---|
| MatchService | Pair fighters, initialize rules, enforce timer, resolve results exactly once |
| CombatService | State transitions, attacks, defense, counters, clash pairing and damage |
| InputValidator | Payload limits, timestamps, action sequence, rate limits and ownership |
| ArenaService | Spawn positions, valid bounds, authoritative proximity and movement checks |
| BotService | Legal practice decisions and configurable drills |
| ProfileService | Load/save progression, settings, ownership and schema migration |
| CommerceService | Entitlement validation and idempotent purchase grants |
| TelemetryService | Bounded analytics, diagnostics and match summaries |
| Client controllers | Input, locked camera, animation, HUD, audio and pooled VFX |

Suggested project layout: shared type/config modules in ReplicatedStorage; authoritative services in ServerScriptService; client controllers in StarterPlayerScripts; reusable visual assets in replicated storage only where clients need them. Keep server-only secrets and reward logic out of replicated containers. Use a source-controlled project and a separate staging experience.

Logical action payload: matchId, actionId, monotonic sequence, actionType, bounded client timestamp, optional normalized aim coordinates and movement direction. No client-supplied damage, score, purchased price, opponent health, or winner field is authoritative. Reject malformed types, non-finite numbers, out-of-bounds vectors, unknown actions, duplicate IDs and actions not legal in the current state.

Persistent profile fields: schemaVersion, cosmeticXP, coin balance, owned cosmetic IDs, equipped IDs, settings, tutorial flags, optional future rating, and bounded reward-grant records. Store only what the game needs. Do not persist raw touch streams or every frame of combat.

[Roblox data stores](https://create.roblox.com/docs/cloud-services/data-stores) support cross-session state and require handling network failures. Implement bounded retry/backoff, tested migrations and concurrency-safe updates. Use distinct staging data. If a profile cannot load safely, offer clearly labeled practice instead of overwriting it with an empty profile. Save and reward operations must survive retries without duplication.

## 19. Network fairness, performance and exploit resistance

Competitive feel depends on both response time and trusted adjudication. No claim of perfect fairness across arbitrary latency is made. Establish a supported network envelope through testing before ranked release.

The client shows button feedback and preparation immediately. When the server accepts release, it schedules a shared wind-up start with a bounded delivery lead, then contact at that start plus the configured wind-up. The lead must be tested against measured latency and jitter so both clients can display the full cue within the supported network envelope. Backdating the preparation timestamp may grade the input, but cannot shorten the opponent's telegraph. Clients render scheduled events against synchronized server time. Do not silently compress a late cue; log it and apply the tested degraded-network policy. Delivery-lead size and that policy must be resolved before competitive release.

Prototype timestamp policy: use measured clock offset and latency estimates; bound compensation to at most 100 ms; reject future, stale, reordered or implausible input. Maintain a short authoritative action history. Defense claims can adjust only an unresolved/recent contact within that limit; they cannot reopen a finished clash, round or reward transaction. Test both asymmetric latency and jitter. The final compensation algorithm is an engineering gate, not an already-validated solution.

Resolve the tradeoff between fast local feedback and late corrections deliberately. A local guard pose can start immediately, while success audio and a counter opportunity await a valid result. Track corrected outcomes. If corrections are frequent, revise scheduling and matchmaking rather than hiding contradictions with effects.

| Quality dimension | Proposed gate |
|---|---|
| Responsive touch feedback | Measured local response <=50 ms on reference phones |
| Frame rate | Stable 30 FPS floor on the agreed low-end phone; 60 FPS goal on the reference midrange phone |
| Network test grid | 40, 100, 160 and 250 ms RTT; include jitter and 1-3% simulated loss |
| Initial competitive target | Evaluate ordinary play through 160 ms RTT; high-latency behavior must remain understandable |
| Effect cleanup | No accumulating particles, connections or sounds after 50 rematches |
| Session stability | 30-minute device soak without severe thermal decline or persistent input failure |

Choose named physical devices and supported OS versions before the alpha gate; those are currently open. Measure frame times and memory under the worst supported number of fighters and spectators. Lower-quality settings may remove decoration but preserve scoring targets, wind-ups and audio/visual defense cues.

Rate limits and state validation stop impossible requests, not all automation. A malicious client can synthesize accurate-looking inputs. Use bounded input rates, repeated-pattern analysis and server-side review signals; do not ban a player solely for being consistently good. Detect impossible movement, cooldown violations, invalid target ownership, replayed actions and reward farming separately.

## 20. Accessibility, community and operational behavior

Provide independent music, effects and voice levels; optional haptics; camera shake and hit-stop reduction; simplified effects; left-handed HUD; adjustable control scale; and a practice mode with slower cues. Color is never the only indicator of direction, readiness, timing success or health loss.

Default combat has no blood, dismemberment or realistic injury. Knockouts use stylized tumbles and comic impacts. Complete the platform's actual content-maturity process when publishing; this document does not assign an official rating.

Use built-in platform communication and reporting behavior. Avoid custom free-text labels in the first release. Any later player-authored display content needs the current Roblox filtering workflow. Do not send opponent inputs or private data into chat or show spectators information that should be hidden.

Operational states need explicit UI: loading critical assets, opponent failed to connect, profile unavailable, queue unavailable, purchase pending, reward save pending, maintenance, and outdated client. Messages should say what the player can do next and preserve a safe route back to Practice or the lobby.

Publish initially to staging/private test access. Use feature switches for precision strikes, clashes, cosmetic effects and commerce. A rollback must disable a faulty feature without changing the rules in an already-started match. Paid-product incidents take priority over cosmetic rollout. Keep a short support checklist for missing purchases, corrupted progress and incorrect match outcomes.

## 21. Analytics, research and success criteria

Collect enough information to improve the game without logging unnecessary personal data. [Roblox funnel analytics](https://create.roblox.com/docs/production/analytics/funnel-events) can record progression through onboarding and shop steps; platform analytics must be tested in a published staging environment rather than assumed from Studio logs.

| Event family | Useful fields / question |
|---|---|
| First-session funnel | Loaded, first movement, first attack, first block/parry, first counter, first PvP match, rematch |
| Match summary | Rules version, duration, result, disconnect reason, input type, latency bucket, frame-rate bucket |
| Combat aggregates | Attempts, aim grades, timing grades, blocks, parries, counters converted, dodges and clash outcomes |
| Experience quality | Corrected outcomes, dropped inputs, invalid actions, effect pool pressure and missing cues |
| Social loop | Friend challenge accepted, rematch offered/accepted, spectator participation |
| Economy / shop | Earn/spend source, item preview, purchase prompt, verified grant, grant retry/failure |

Send aggregate combat data at match end rather than a platform analytics event for every tap. Detailed development traces are short-lived and sampled. Use opaque match IDs and bounded field cardinality.

Initial internal playtest gates: at least 8 of 10 new testers understand attack/defense after the guided introduction; at least 7 of 10 can explain one loss accurately; at least 6 of 10 voluntarily request another match; no recurring unresponsive-control complaint in the final tested build. These are directional small-sample gates, not population estimates or industry benchmarks.

For an external test, report sample size, exposure and uncertainty. Define D1 retention as eligible new players returning on the next calendar day; define rematch rate as accepted mutual rematches divided by completed matches where both players reached the offer. Track match completion, time to first duel and input-specific win rates. Do not set commercial spend or revenue forecasts until real results exist.

## 22. Quality assurance and acceptance matrix

| Area | Required checks | Pass condition |
|---|---|---|
| Attack grading | Exact boundaries of timing and aim bands; missing release; cancel; aim gesture latch | Deterministic grades match the configuration |
| Defense | Early/late tap; perfect window edges; repeated tap; held input; cooldown | No permanent protection; no contradictory prompt |
| Counter | Token earned, used, expired, duplicated, interrupted; latest legal input | Exactly one legal follow-up; no infinite parry chain |
| Clash | Eligible pair; cooldown; miss; counter exclusion; spam; equal score; timeout | One shared result; no double damage |
| Match outcomes | Simultaneous KO; equal HP; overtime; leave before/after GO; server shutdown | Winner/rewards resolve once |
| Mobile | Two fingers; thumb occlusion; safe areas; app interruption; rotated device; mirrored controls | Inputs retain identity and controls remain usable |
| Network | Delay, jitter, packet loss, clock anomalies, duplicated/reordered messages | Legal windows remain consistent within tested envelope |
| Security | Spoofed damage, NaN vectors, teleport, remote spam, fake purchases, replayed result | Server rejects invalid state changes |
| Persistence | Failed load/save; concurrent session; retry; migration; duplicate receipt | No profile reset, duplicate grant or lost acknowledged purchase |
| Presentation | Frame-aligned cues, readable silhouettes, low graphics, muted play, reduced motion | Outcome and next threat stay legible |
| Performance | Full lobby, spectators, repeated effects, 50 rematches, 30-minute soak | Meets agreed device budgets without accumulation |

Specific polish gate: review at least 20 examples each of hit, miss, block, perfect parry, counter and clash on the target phone. Animation contact, visual impact, HP response and sound must visibly agree. Investigate any repeatable offset beyond one rendered frame for visual contact or roughly 40 ms for audio onset in the capture. Measurement setup and device audio latency must be documented.

UI gate: no button remains visually pressed after release; no cooldown displays ready while the server rejects the action as cooling down; counter prompts end with the true window; no callout hides the next telegraph. Required cues remain visible and distinct on the smallest supported display.

Release blockers include wrong damage, inconsistent legal timing, missing reward/purchase grants, crashes, repeatable touch failures, unreadable attack cues, exploitable outcomes and major performance collapse. Minor decorative differences can ship only if they do not affect the competition.

## 23. Development roadmap and prioritized backlog

Milestones are dependency-based rather than calendar promises. Estimate staffing and dates after the first implementation spike.

| Milestone | Deliverable | Exit gate |
|---|---|---|
| M0: foundation | New isolated Roblox place, source project, versioned config, standard rig, flat ring, locked camera | Two clients can enter and leave safely; project opens from a clean checkout |
| M1: combat feel | Timing strike, block/parry, counter, dodge, training bot, one complete polished feedback sequence | Two real users can fight; inputs and outcomes are understandable |
| M2: complete kit | Precision attack, clash, resolution rules, casual timer/results, rematch | All combat and edge-case tests pass |
| M3: mobile polish | Finished courtyard, core animations, full feedback catalog, HUD options, phone/network testing | Presentation and performance gates pass on named phones |
| M4: closed alpha | Friend/public queue, basic profiles, telemetry, small cosmetics, staging commerce tests | Multiple test groups replay; no critical data or fairness defect |
| M5: public launch | Reliable operations, reviewed content, small verified shop, support and rollback plan | Launch checklist signed off by project owner |
| M6: expansion | Ranked, 2v2, more arenas or kits, one at a time | Evidence supports the feature and it passes its own quality gate |

Priority P0: legal combat state, continuous fight feel, mobile input reliability, perfect-parry/counter satisfaction, server validation, round result and rematch. Priority P1: precision aim, clash, accessibility, performance, visual consistency, basic profiles and measurement. Priority P2: broader wardrobe, ranked, team modes and ongoing content.

First implementation tasks: create the isolated place and project structure; establish one fighter rig and range validation; bind three mobile actions; build timing release; schedule readable wind-up; resolve hit/block/parry; grant one counter token; synchronize the first impact package; test with two players; record frame and input traces. Add precision and clash only after this exchange is satisfying.

## 24. Risks, decisions and change log

| Risk / open decision | Consequence | Next evidence or action |
|---|---|---|
| Touch gestures feel fiddly | Players watch controls instead of the opponent | Compare the combined attack gesture against a separate aim button with new testers |
| Defense dominates | Both players wait and matches stall | Measure action rates, blocks and timeout frequency; tune recovery before adding resources |
| Precision is too difficult/easy | One attack mode disappears from play | Compare usage and outcomes across devices; tune normalized target movement |
| Latency changes parry fairness | Correct-looking inputs lose | Complete asymmetric network test and correction review before ranked |
| Effects obscure attacks | Spectacle harms competition | Enforce hierarchy and low-effects review; reduce decorative layers |
| Clash tapping rewards macros | Competitive trust declines | Keep beat-based accuracy and input caps; assess suspicious patterns cautiously |
| More modes divide the audience | Longer waits and poorer matches | Expand only after queue and concurrency data justify it |
| Cosmetic catalog grows too quickly | Production time leaves combat unfinished | Ship a small coherent set after core acceptance gates |
| Name / identity unresolved | Assets may need rebranding | Reflex Rivals remains a working title; perform naming checks before public branding |
| Device list / staffing unresolved | Performance and schedule cannot be committed | Choose reference phones and assign owners before M3 planning |

Confirmed creative constraints: cartoony anime; low-poly look; no neon; mobile-first competitive battles; aiming/timing attacks, reactive defense, counter opportunities and occasional tapping clashes; exceptionally clean and satisfying UI/VFX.

Proposed decisions needing playtest evidence: combined attack gesture, single-round casual format, exact timing and damage values, no stamina meter, shared sword kit, source project tooling, ranked formula, cosmetics and prices. These are concrete prototype defaults rather than additional user commitments.

Version 0.1 establishes the first GDD. Future entries should record version, date, changed sections, reason, test evidence, owner and whether saved data or client compatibility is affected. Keep the DOCX as an editable review copy and publish a matching PDF snapshot after substantial revisions.

## 25. Definition of done and immediate next step

The prototype is ready for a decision when two players can repeatedly complete a mobile duel, understand the outcome of each exchange, enjoy parrying and countering, and rematch without friction. It must remain readable with muted audio and reduced effects. A good-looking still image does not satisfy this gate.

The launch version is ready when the complete combat kit, results, mobile controls, critical presentation, saving, entitlements, abuse defenses, telemetry and support states pass the acceptance matrix. All advertised items must exist. There must be a known rollback path and a tested staging build.

**Immediate next step:** implement M0 and M1 in a new isolated project: one arena, one sword kit, timing strike, parry/block, counter and dodge, with one fully coordinated UI/VFX/audio sequence. Run the first two-player phone test before building the wider economy or more modes.

This document is a design deliverable. It does not create a GitHub repository, publish a Roblox experience, upload assets, assign staff or commit a budget. Those implementation actions should follow the accepted project setup and milestone scope.
