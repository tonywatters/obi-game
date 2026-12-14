# Obi: hot-dog economy review

December 2026. Prices and rules below are as of the build deployed on 13 December 2026, before the price change.

**Updates, 13 December 2026:**
- **The proposed price curve (below) is live in the game.**
- **The Endless and Daily distance bonus is live:** 1 extra hot dog per 3,500 of distance (`DIST_PER_DOG` at the top of the game script), banked when the run ends and shown on the game-over card. Measured with the economy bot, banked income is now:

  | | New | Average | Skilled |
  |---|---|---|---|
  | Endless, per minute (was ~10) | ~14 | ~17 | ~18.5 |
  | Daily, per minute (was ~10) | ~18 | ~19 | ~17 |

  Faster runs cover more distance, so the bonus pays a little more to players who survive longer. For an average player, the rest of the shop after Story now takes about 2.3 hours instead of about 3.9.
- **Stomp reward is live:** every stomp (critters and birds) banks 1 extra hot dog in every mode (`STOMP_DOGS`). It's shown in the stomp pop-up and on the run-end card. Endless income with it: average ~18 a minute, skilled ~22 (from ~17 and ~18.5), so skill now earns a little more. Story totals barely move (~800 for an average playthrough).
- **×5 combo bonus is live:** 2 hot dogs banked each time the combo climbs to ×5, in every mode, again after each break (`COMBO_DOGS`). It shows in the "Combo ×5! ON FIRE!" message and on the run-end card. ×5 combos turn out to be common even for new players, so this lifts everyone rather than mainly rewarding skill. Endless income with all the bonuses:

  | Endless, per minute | New | Average | Skilled |
  |---|---|---|---|
  | Before any bonuses | ~10 | ~10 | ~10 |
  | Distance + stomps | ~14 | ~18 | ~22 |
  | Distance + stomps + ×5 combo at 5 hot dogs (briefly live) | ~18 | ~22 | ~25.5 |
  | Distance + stomps + ×5 combo at 2 hot dogs (now) | ~17 | ~19 | ~23.5 |

  At 5 it overshot the 15–18 target, so it was trimmed to 2. An average player now needs about 2 hours of Endless or Daily after Story to buy the whole shop.
- **Mission hats changed:** the Hot-dog bun now needs 12 missions (was 8), and a new **Graduation cap** unlocks at 16. The ladder is now 1, 3, 5, 12, 16 of 23 missions. Players who had already earned the bun under the old rule keep it.
- **Feed the vendor is live:** once every item with a price is bought, the shop shows a "Feed the vendor" panel. Each tap gives him 100 spare hot dogs (`FEED_STEP`). The running total unlocks a **Platinum coat** at 1,000 fed and a **Vendor's cap** at 2,500 fed. Both appear in the shop from the start as goals. The count keeps going after that. At ~19 a minute that's about 2.2 more hours of play for both rewards.
- All five suggestions below have now been made.

The measurements in the rest of this document were taken before these changes.

## How hot dogs work today

- **Earning:**
  - Every hot dog Obi eats in a run is banked when the run ends, win or lose.
  - Seagull bosses can steal up to 3 per hit before they're banked.
- **Level stars:** each level has 3 stars (finish it, eat 80% of its hot dogs, reach a ×3 combo). Each star earns **10 hot dogs the first time only**, so at most 360 across the 12 levels.
- **Hats from missions:** Party hat, Sunglasses, Crown and Hot-dog bun unlock at 1, 3, 5 and 8 finished missions. They cost no hot dogs.
- **Shop:**

| Category | Item | Price |
|---|---|---|
| Coat | Black & tan | 40 |
| Coat | Chocolate | 80 |
| Coat | Cream | 150 |
| Coat | Dapple | 250 |
| Coat | Solid gold | 500 |
| Hat | Pirate hat | 60 |
| Hat | Chef hat | 120 |
| Hat | Cowboy hat | 200 |
| Hat | Propeller cap | 350 |
| Fart | Squeaky | 50 |
| Fart | Tuba | 150 |
| Fart | Fanfare | 300 |
| **Everything** | | **2,250** |

There is nothing to spend hot dogs on once the shop is bought out. *(Now changed: see Feed the vendor in the updates at the top.)*

## How it was measured

A bot played the real game file on a simulated portrait phone (390×760), as three kinds of player:

| Profile | Jump timing error (1 sd) | Misses an obstacle entirely | Jumps for high hot dogs | Tries stomps | Barks at bosses |
|---|---|---|---|---|---|
| New | 60 ms | 1.2% of obstacles | 15% | never | 0.6 s late, misses 35% |
| Average | 45 ms | 0.8% | 50% | 20% | 0.3 s late, misses 10% |
| Skilled | 18 ms | 0.1% | 90% | 70% | 0.1 s late, misses 2% |

How the measurements were taken:
- **Story:** a full playthrough, retrying each level until it's won, 3 playthroughs per profile.
- **Endless and Daily:** 40–50 runs per profile, over 2 random seeds.

These are model players, not people. The "new" profile is tuned to die after about a minute in Endless and to need a handful of retries on some levels. Treat the numbers as estimates within roughly ±30%. Real playtest logs (Export playtest) should be used to check them.

The bot has two known quirks:
- **It struggles on Level 1.** The stomp tutorial hint there slows time, which throws off its timing. That's why the skilled bot needed 5–13 tries on Level 1.
- **Its stomp attempts cost runs.** The skilled bot goes for stomps 70% of the time, and a missed stomp is a bonk, so it sometimes dies where a cautious player wouldn't. Its Story numbers come out slightly lower than the average bot's because of this.

## Hot dogs per run

| | New | Average | Skilled |
|---|---|---|---|
| **Endless:** hot dogs per run (median) | 8.5 (3) | 18.6 (8–13) | 79 (79–99) |
| Endless: run length | 53 s | 112 s | 8 min |
| **Daily:** hot dogs per run (median) | 12.6 (5) | 23.2 (19–21) | 69 (79–82) |
| Daily: run length | 71 s | 138 s | 7.8 min |
| **Story:** whole playthrough (runs) | ~1,110 (77 runs) | ~830 (31 runs) | ~740 (30 runs) |
| Story: hot dogs per run, stars included | 14 | 27 | 25 |
| Story: time to finish all 12 levels | ~42 min | ~21 min | ~19 min |
| Story: star bonus earned | ~250 | ~270 | ~270 |

Three things stand out.

1. **Income is set by time played, not skill.** In Endless and Daily every profile earns about **10 hot dogs per minute** (measured 8.8–10.6). Skilled players earn more per run only because their runs last longer. Skill earns score, missions and stars, but not hot dogs.
2. **Story pays about 3–4 times better than Endless.** Average players earn about 40 per minute in Story: roughly 28 per minute from runs (levels have more hot dogs) plus the one-off star bonus. After Story, income drops to about 10 per minute. That's a sharp drop, right at the point where players need a reason to keep playing.
3. **Struggling players earn the most from Story.** Every failed run still banks its hot dogs, so a new player who retries a lot finishes Story with about 1,100 against an average player's 830. That's kind to beginners, which is good, but it means Story's payout doesn't reflect how well it went.

## Runs to buy each item (current prices)

Endless and Daily runs, buying one item from zero. The last column assumes about 10 hot dogs a minute, which holds for every profile.

| Item | Price | New: Endless | New: Daily | Average: Endless | Average: Daily | Skilled: Endless | Minutes of play |
|---|---|---|---|---|---|---|---|
| Coat: Black & tan | 40 | 5 | 4 | 3 | 2 | 1 | 4 |
| Fart: Squeaky | 50 | 6 | 4 | 3 | 3 | 1 | 5 |
| Hat: Pirate hat | 60 | 8 | 5 | 4 | 3 | 1 | 6 |
| Coat: Chocolate | 80 | 10 | 7 | 5 | 4 | 2 | 8 |
| Hat: Chef hat | 120 | 15 | 10 | 7 | 6 | 2 | 12 |
| Coat: Cream | 150 | 18 | 12 | 9 | 7 | 2 | 15 |
| Fart: Tuba | 150 | 18 | 12 | 9 | 7 | 2 | 15 |
| Hat: Cowboy hat | 200 | 24 | 16 | 11 | 9 | 3 | 20 |
| Coat: Dapple | 250 | 30 | 20 | 14 | 11 | 4 | 25 |
| Fart: Fanfare | 300 | 36 | 24 | 17 | 13 | 4 | 30 |
| Hat: Propeller cap | 350 | 42 | 28 | 19 | 16 | 5 | 35 |
| Coat: Solid gold | 500 | 59 | 40 | 27 | 22 | 7 | 50 |
| **Whole shop** | **2,250** | **265** | | **121** | | **29** | **~3.8 h** |

A typical path for an average player:
1. Finishing Story (about 21 minutes) banks about 830 hot dogs. In price order, that buys the first 7 items (650 in total) and leaves the player 20 short of the Cowboy hat.
2. The other 1,420 take about **2.4 hours of Endless or Daily**.
3. In total that's about **2.8 hours** to own everything.

## Flags

- **Solid gold (500) is not out of reach.** It's about 50 minutes of play from zero, or 27 Endless runs for an average player. A new player needs about 59 short Endless runs, but would have about 1,100 from Story first, so in practice it's nearer 20–30 minutes after Story. If anything it's **too easy for a "solid gold" trophy**. It's the most prestigious item and should feel like a long-term goal.
- **The shop runs out in about 3–4 hours of play,** and then hot dogs have no use. For a game meant to keep people coming back daily, that's short.
- **Too cheap:** nothing in the starter tier. Black & tan (40), Squeaky (50) and Pirate hat (60) all land in the first 5–10 minutes, which is right for a first purchase. Chocolate (80) is a little close to them.
- **The ladder gets flat in the middle.** Cream and Tuba both cost 150, and Fanfare (300) sits between Dapple (250) and Propeller (350), so several items unlock in a burst.
- **Mission hats are very cheap:** 1, 3, 5 and 8 missions, out of 23. The Hot-dog bun could reasonably need more.
- **The drop after Story is the real problem,** more than any single price. Players go from about 40 to about 10 hot dogs a minute just as the expensive items come into view.
- **Skill isn't rewarded with hot dogs.** That's fine for a casual game, but a small bonus for skill would make getting better feel worth it.

## Proposed price curve

Aim for: first purchase within 5 minutes; each item roughly 1.3–1.6× the one before; no two items at the same price; categories take turns, so the next thing to buy is always something different; Solid gold as a long-term goal.

| Order | Item | Now | Proposed | Total to here | Total play time at ~10/min |
|---|---|---|---|---|---|
| 1 | Black & tan | 40 | 40 | 40 | 4 min |
| 2 | Squeaky | 50 | 50 | 90 | 9 min |
| 3 | Pirate hat | 60 | 60 | 150 | 15 min |
| 4 | Chocolate | 80 | 100 | 250 | 25 min |
| 5 | Chef hat | 120 | 140 | 390 | 39 min |
| 6 | Tuba | 150 | 180 | 570 | 57 min |
| 7 | Cream | 150 | 200 | 770 | 77 min |
| 8 | Cowboy hat | 200 | 260 | 1,030 | 1 h 43 min |
| 9 | Fanfare | 300 | 350 | 1,380 | 2 h 18 min |
| 10 | Dapple | 250 | 420 | 1,800 | 3 h |
| 11 | Propeller cap | 350 | 550 | 2,350 | 3 h 55 min |
| 12 | Solid gold | 500 | 800 | 3,150 | 5 h 15 min |

The play-time column counts every hot dog at 10 a minute. Story actually pays faster, so for an average player who finishes Story first:
- Story buys the first 6 items, up to the Tuba, with 260 left over.
- The rest of the shop then takes about **3.9 hours** of Endless and Daily.
- Owning everything takes about **4.2 hours** in total, up from 2.8.

These changes should go together with the new prices:

1. **Narrow the gap between Story and Endless** rather than leaving Endless at 10 a minute. Options, cheapest first:
   - A small bank bonus for distance, such as +1 hot dog per 250 m, in Endless and Daily only.
   - A higher hot-dog spawn rate in Endless after the first zone.
   - A daily-streak bonus paid into the bank (for example 10 × streak days, capped at 70), which also helps bring players back.
   - Aim for about 15–18 a minute after Story. At that rate the rest of the proposed shop takes about 2.2–2.6 hours after Story, rather than 3.9.
2. **Pay a little for skill**, for example +1 banked hot dog per stomp and +5 for finishing a run at a ×5 combo. Keep it small, so income stays mostly about time played.
3. **Give hot dogs a use after the shop**, for example a "feed the vendor" counter towards a final cosmetic, or a second coat tier, so late play still feels rewarded.
4. **Mission hats:** consider moving the Hot-dog bun from 8 missions to 12, and adding a 16- or 20-mission hat.

## Before changing prices

- Players who already own items should keep them. Ownership is saved by item ID, so changing prices won't take anything away.
- Re-run the economy bot after any change, and check the minutes-per-item column against real playtest logs. The bot isn't in this repo yet; it can be added if you want to re-run it yourself.
- Playtest logs now record hot dogs banked from every finished run (deaths and wins). The export has a `hotDogs` summary overall and per level: runs, minutes played, total banked, per run, per minute, and a split by source (eaten, distance, stomps, combos, star bonus). Each death also records `hotDogsBanked`. Compare `hotDogs.perMinute` for Endless and Daily with the bot's figures above. Runs played before this change aren't counted.
