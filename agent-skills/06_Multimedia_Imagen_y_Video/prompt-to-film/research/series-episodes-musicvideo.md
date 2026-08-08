# Serialized & Music-Video Storytelling — Prescriptive Digest

Purpose: a planning reference for an AI prompt-to-film system generating **episodes, seasons, series, and music videos**. Every section ends in rules an automated planner can apply directly. For single-story fundamentals (MICE threads, try-fail cycles, promise/progress/payoff), see the companion file `short-story-craft-mice.md` — this digest does not re-derive those.

---

## 1. Episode Anatomy

### 1.1 Cold open / teaser
Three flavors, pick by function ([MasterClass](https://www.masterclass.com/articles/what-is-a-cold-open), [No Film School](https://nofilmschool.com/writing-cold-opens), [Backstage](https://www.backstage.com/magazine/article/how-to-write-cold-open-75481/)):
- **Stand-alone** — unrelated mini-scene that sets tone/world/character before the plot starts (used for pilots or anthology-style episodes).
- **Gist-setup** — compresses the episode's premise/inciting incident into a fast opening beat.
- **Flash-forward tease** — lifts a high-tension moment from later in the episode and drops it up front, then rewinds ("hours earlier…").

Length: 2–5 script pages (roughly 60–150 seconds of screen time). Rule: **give a crumb, not the meal** — end on a question, not an answer.

### 1.2 Act structure — network vs. streaming
| | Network (broadcast) | Streaming / premium |
|---|---|---|
| Acts | 4–7, separated by commercial act breaks ([Fiveable](https://fiveable.me/writing-the-episodic-drama/unit-3/three-act-structure-television/study-guide/7njBGaCHEqKnCEz6), [Trivia Oasis](https://www.triviaoasis.com/how-streaming-changed-the-way-tv-shows-are-structured/)) | No mandated act breaks; continuous flow, feature-script aesthetic ([GLCoverage](https://glcoverage.com/2025/09/18/writing-act-breaks-for-tv/)) |
| Act-break rhythm | Every 8–12 minutes, each ending on a mini-cliffhanger built to survive a commercial pod | Internal tension peaks still needed but placed for story logic, not clock logic |
| Runtime | Fixed (22 or 42–45 min net) | Elastic — 30 to 80+ min within the same season |
| Example rule sets | NBC Writers Program: comedy = 4-act or cold-open+3; drama = 6-act or cold-open+5 | *Ted Lasso*, *Hacks* pilots ship with zero act breaks |

**Planner rule:** if target platform = broadcast/network-style, insert 4–6 act breaks, each ending on a reversal, revelation, or a decision under pressure. If target platform = streaming-style, keep 3–5 *internal* tension peaks at roughly even intervals but do not force a hard scene-break structure.

### 1.3 Act-break cliffhanger craft
Every act (network) should end on one of: **reversal** (plan fails), **revelation** (new information recontextualizes the story), **decision-under-pressure** (character must choose, now), or **threat introduced** ([GLCoverage](https://glcoverage.com/2025/09/18/writing-act-breaks-for-tv/), [Fiveable](https://fiveable.me/tv-writing/unit-5/cliffhangers-hooks/study-guide/eDEGKp0N9glftkLe)). Escalate the *type* of cliffhanger across the acts of one episode — don't repeat the same trick twice (e.g., Act 1 out = revelation, Act 2 out = decision, Act 3 out = reversal, Act 4/penultimate out = the biggest threat of the hour).

### 1.4 Tags / stingers
Placed after the climax, before or during/after credits. 1–5 minutes ([TV Tropes: The Tag](https://tvtropes.org/pmwiki/pmwiki.php/Main/TheTag), [TV Tropes: The Stinger](https://tvtropes.org/pmwiki/pmwiki.php/Main/TheStinger)). Four jobs, pick one (or layer two):
1. **Button** — a last joke/emotional grace note that closes the episode's tone (comedy button).
2. **Aftermath** — shows the human cost/fallout of the A-story resolution.
3. **Runner payoff** — lands the C-story/running-gag punchline.
4. **Sequel hook** — plants next episode's or the season's mytharc seed (a stinger proper).

**Planner rule:** default every generated episode to end with a tag; use type 4 (sequel hook) at season-midpoint and season-finale-adjacent episodes, type 1 or 2 elsewhere.

### 1.5 Episode titles
A title is a promise, not a label. Genre encodes differently: procedurals/crime lean on places/institutions/coded phrases (promising "a system"); character pieces lean on emotional or ironic phrases (promising "a feeling"); comedies lean on relationships/habits/repeatable situations ([Den of Geek](https://www.denofgeek.com/tv/give-tv-episodes-titles-again-you-cowards/)). **Planner rule:** generate the episode title *after* the logline is locked, and require it to encode either the A-story's central image/irony or the theme-of-the-week — never a generic placeholder ("Episode 4").

---

## 2. Plot Braiding: A/B/C Stories

### 2.1 Definitions and proportions
Storylines descend in importance alphabetically ([TV Calling](https://www.tv-calling.com/what-are-a-b-and-c-stories-in-screenwriting-tv-writing-101/), [Industrial Scripts](https://industrialscripts.com/a-b-and-c-plots/), [Creative Screenwriting](https://www.creativescreenwriting.com/creating-a-b-and-c-storylines-for-tv-series/)):
- **A story** — protagonist/lead ensemble, drives the episode's primary conflict, carries the biggest emotional beats (revelation, confrontation, decision that changes everything). Target **~50–60% of screen time**.
- **B story** — secondary characters, parallel plot. Purpose is *not* just "more plot" — it mirrors the A story's theme from a different angle, develops an under-served character, or provides tonal contrast (comic relief in a heavy episode, or vice versa). Target **~25–35%**.
- **C story / runner** — a gag or a small ongoing thread that doesn't rise to full storyline status; pays off in a scene or two, often in the tag. Target **~10–15%** ([Fiveable](https://fiveable.me/tv-writing/unit-2/a-b-storylines/study-guide/waDPbIa19i9duUlP), sitcom "runner" definition per [comedy writers' glossary](https://othernetwork.com/free-comedy-writers-glossary/)).

### 2.2 Braiding mechanics
Weaving ("blending") means cutting between A→C→A→B rather than resolving one thread before starting the next — this is what makes an hour feel dense instead of episodic-within-the-episode. Transition tools: dialogue hooks (a line in scene N rhymes with the topic of scene N+1), match cuts, visual/auditory cues, and act breaks as natural braid seams ([TV Calling transcript](https://www.tv-calling.com/weaving-storylines-abc-stories-pt53-transcript/)).

**Planner template — per-episode beat table:**

| Scene # | Story | Beat | Screen-time weight |
|---|---|---|---|
| 1 (cold open) | A | Inciting hook | — |
| 2 | B | Establish parallel conflict | light |
| 3 | A | Complication | heavy |
| 4 | C | Runner setup (one line/beat) | minimal |
| 5 | A | Act-break cliffhanger | heavy |
| 6 | B | Mirror-theme beat (echoes A's dilemma) | medium |
| 7 | A | Midpoint turn | heavy |
| 8 | C | Runner escalation | minimal |
| 9 | B | B-story resolves, informs A | medium |
| 10 | A | Climax/decision | heaviest |
| Tag | C or A | Runner payoff or aftermath | light |

**Planner rule:** never let B or C stories resolve *after* the A story's climax scene (they should land just before, so the A climax is the episode's peak); never give C story a scene longer than ~1 page/30 seconds.

---

## 3. Season & Series Architecture

### 3.1 Serialized vs. episodic vs. hybrid
- **Episodic (procedural)** — each episode self-contained; low barrier to entry; "story engine" regenerates premise weekly (e.g., case-of-the-week).
- **Serialized** — episodes are chapters of one continuous story; high engagement, harder for new viewers to jump in; the streaming/binge model rewards this ([Trivia Oasis](https://www.triviaoasis.com/how-streaming-changed-the-way-tv-shows-are-structured/)).
- **Hybrid: mytharc + monster-of-the-week (MOTW)** — alternates standalone "breather" episodes with mythology episodes that advance a series-spanning arc. Origin: *The X-Files* (agents solve one-off cases most weeks, government-conspiracy mytharc threads through select episodes); *Fringe* is cited as weaving MOTW cases directly into the mythology rather than alternating ([TV Tropes: Myth Arc](https://tvtropes.org/pmwiki/pmwiki.php/Main/MythArc), [CBR](https://www.cbr.com/best-monster-of-the-week-series/)).

**Planner rule (hybrid cadence):** in a season of N episodes, mark roughly every 3rd–4th episode as a mytharc/mythology episode; the rest are self-contained but should still nudge one running B/C thread forward by one beat, so no episode is fully static.

### 3.2 "The season is a movie" — season = 3-act mapping
Apply the three-act shape at the season level, using episode ranges as act boundaries ([Fiveable](https://fiveable.me/tv-writing/unit-5/season-long-arcs/study-guide/LhyukgUn3lxMA6Dl)):

| Season act | Episode range (10-ep season) | Episode range (22-ep season) | Function |
|---|---|---|---|
| Act I | Ep 1–2 (up to 3) | Ep 1–5 | Establish season engine + season's central question |
| Act II-A | Ep 3–5 | Ep 6–12 | Complications compound; midpoint escalation/twist |
| Act II-B | Ep 6–8 | Ep 13–18 | Point of no return; losses mount; "darkest before the end" |
| Act III | Ep 9–10 | Ep 19–22 | Convergence, climax, resolution, seed for next season |

**Planner rule:** always write the season finale's core image/question *before* breaking episode 1 — plan backward from the ending, then decide what to reveal vs. conceal episode-by-episode so no single episode front-loads all the mystery ([Final Draft](https://www.finaldraft.com/blog/your-quick-reference-guide-to-crafting-a-compelling-season-arc)).

### 3.3 Engine of the show
The "story engine" is the mechanism that regenerates infinite episode premises without exhausting the concept. Three engine types ([Final Draft](https://www.finaldraft.com/blog/your-quick-reference-guide-to-crafting-a-compelling-season-arc)):
1. **Procedural engine** — a recurring job/role that supplies a new case/problem every episode (medical, legal, crime).
2. **Task-based engine** — a mission or countdown that structures each episode as a step toward/away from a goal (heist arcs, survival, "one job per episode").
3. **Character-driven engine** — the show runs on a character's psychology/relationships rather than an external premise; episodes are generated by "what does this person want *this week*."

**Planner rule:** before generating episode 1, force a one-sentence engine statement ("this show generates episodes because ___"). Every subsequent episode logline must trace back to that sentence.

### 3.4 Pilot structure: premise pilot vs. episode pilot
- **Premise pilot** — dramatizes the founding event; chronologically first; establishes why the ongoing situation exists (most dramas).
- **Non-premise / episode pilot** — drops viewers into "a normal week"; doesn't explain origins; feels like it could air anywhere in the run (more common in sitcoms) ([Michael Jamin](https://michaeljamin.com/writing-tv-pilot-episode-what-is-a-premise-pilot/), [StudioBinder](https://www.studiobinder.com/blog/what-is-a-pilot-episode-meaning/)).

A pilot must do triple duty simultaneously: tell a complete story, introduce characters, and world-build — while also proving the engine can generate future, *different* episodes ([Script Anatomy](https://scriptanatomy.com/pilot-structure-yes-it-matters/)).

**Planner rule:** default to a premise pilot for serialized/drama outputs (it doubles as the season's Act-I setup); default to a non-premise pilot only when genre = sitcom/procedural and the engine is evident from a single scene.

### 3.5 Escalation logic between episodes
Escalate on two axes independently — **external stakes** (what's at risk in the world) and **emotional stakes** (what it costs the character) — because raw external escalation without emotional cost flattens quickly ([Screenwriter Ink](https://screenwriterink.com/the-craft-of-writing-raising-stakes-without-adding-explosions/), [GLCoverage](https://glcoverage.com/2024/08/01/escalating-stakes-in-screenwriting/)). Canonical model: *Breaking Bad*'s season-by-season ladder runs "provide for family" → "protect the business" → "protect identity" → "control the empire" → "survive the empire's collapse," escalating externally while the emotional cost (who Walt is willing to become) escalates in lockstep.

**Planner escalation-ladder template (apply per season, then subdivide per episode):**
1. Episode's problem is *solvable* but the win costs something.
2. Next episode's problem is *harder* because of what the win cost.
3. Introduce one new complication type not seen before (don't just raise the same dial).
4. Mid-season: character or plan that seemed reliable fails or betrays.
5. Late season: the character's own prior choices become the obstacle (self-inflicted stakes).
6. Finale: convergence — external climax and emotional climax land in the same scene.

### 3.6 Character arc across a season
Arcs run on multiple simultaneous timescales — a per-episode micro-goal, a per-arc-block (3–6 episode) mid-goal, and a season-long macro change ([Fiveable](https://fiveable.me/writing-the-episodic-drama/unit-2/character-arcs-episodes-seasons/study-guide/RK9xYo6p4PXu3yUJ)). Distinguish **static** characters (consistent traits/beliefs, function as the stable ground other arcs move against — often procedural leads) from **dynamic** characters (significant change is the point — serialized leads).

**Planner rule:** for a dynamic lead, assign the character one *belief* at season start and its *inversion* at season end; each episode should nudge belief-strength up or down by a small increment, and the season's Act II-B (§3.2) must contain the belief's lowest point.

### 3.7 Finales & premieres
Finales should be built around one compelling unresolved question, paying off the cliffhanger's stakes rather than introducing brand-new ones at the last second ([Grokipedia: Season finale](https://grokipedia.com/page/Season_finale)). Premieres exist to re-establish the engine (§3.3) fast and plant the season's central question within the first act.

**Planner rule:** the finale's final image should visually/thematically rhyme with the premiere's opening image (bookend), with the delta between the two images *being* the season's character arc made visible.

---

## 4. Writers-Room Tools (apply as internal planning heuristics)

### 4.1 Story Circle (Dan Harmon), applied per-episode
Eight-step simplification of the hero's journey, easier to apply weekly than the 17-step monomyth ([Final Draft](https://www.finaldraft.com/blog/how-to-harness-dan-harmons-story-circle-to-tell-better-stories), [StudioBinder](https://www.studiobinder.com/blog/dan-harmon-story-circle/), [Boords](https://boords.com/blog/storytelling-101-the-dan-harmon-story-circle)):

1. **You** — character in a zone of comfort
2. **Need** — but they want something
3. **Go** — they enter an unfamiliar situation
4. **Search** — adapt to it
5. **Find** — get what they wanted
6. **Take** — pay a heavy price for it
7. **Return** — return to their familiar situation
8. **Change** — having changed

**Planner rule:** run this 8-step circle once for the *A story* of every episode, and once (compressed to 4 steps: Need→Go→Take→Change) for the *season* as a whole. It's descriptive of *order*, not prescriptive of content — use it to sequence beats already chosen by the engine (§3.3), not to invent them from scratch.

### 4.2 Beat boards & breaking process
Physical/virtual index cards, one beat (a small story event) per card, arranged and reordered on a board until the episode is "broken" (organized into acts/scenes) ([Final Draft](https://www.finaldraft.com/blog/what-is-a-beat-board-anyway), [TV Calling on Buffy](https://www.tv-calling.com/how-joss-whedon-and-the-buffy-writers-room-broke-episodes/)). Real-world pace: a full writers' room can take 2+ weeks to break one hour-long episode; a locked outline runs 9–14 pages.

**Planner rule (compressed for automation):** generate one card per beat → assign each card to A/B/C (§2) → sequence per the braiding template → validate every act ends on a cliffhanger type (§1.3) before expanding cards into scenes.

### 4.3 Theme-of-the-week vs. theme-of-the-season
Each episode should have one theme, distinct but resonant with the season's meta-theme; the B story is the primary tool for stating theme-of-the-week from a different angle than the A story (§2.1). Theme-of-the-season is the emotional axis the character arc (§3.6) moves along.

**Planner rule:** never let two adjacent episodes carry the same theme-of-the-week; require the digest of themes across a season to visibly build toward or interrogate the theme-of-the-season, especially at the Act II-B low point.

---

## 5. Music-Video Storytelling

### 5.1 Three modes + hybrid default
- **Performance** — artist(s) performing/lip-syncing/dancing; close-ups + wide stage shots emphasize identity and stage presence.
- **Narrative** — a mini-film with beginning/middle/end inspired by (not necessarily literal to) the lyrics; uses POV shots and flashbacks.
- **Concept** — a single unusual visual idea/metaphor, often surreal/abstract, illustrating mood rather than narrating plot.
- **Hybrid (default for most professional MVs)** — performance sections during choruses, narrative during verses, conceptual/surreal moments in the bridge ([kabitanepalimusicvideo](https://kabitanepalimusicvideo.wordpress.com/2015/07/08/performance-concept-narrative-music-videos/), [Wedio](https://academy.wedio.com/types-of-music-videos/)).

**Planner rule:** default new MV generations to the hybrid model unless the brief explicitly requests pure performance or pure concept.

### 5.2 Verse/chorus/bridge → visual-beat mapping
| Song section | Narrative function | Visual function |
|---|---|---|
| Intro | Establish world/tone | Cold-open equivalent; withhold the "wow" shot |
| Verse 1 | Set up story, introduce character/situation | Grounded, narrative-forward; camera breathes |
| Pre-chorus | Build | Tension rises — faster cutting, tighter framing |
| Chorus 1 | State the theme/hook | **Biggest visual "wow" moment lands on the first downbeat of the first chorus**; often the performance-mode anchor shot repeated each chorus |
| Verse 2 | Advance/complicate the story | Narrative resumes, new information |
| Chorus 2 | Restate hook | Repeat chorus 1's anchor imagery *with one variable changed* (§5.3) |
| Bridge | Turn | Visual surprise: location change, color shift, reveal, or narrative twist — the one place the video is "allowed" to break its own rules |
| Final chorus / outro | Resolution | Payoff of the narrative thread; biggest cumulative version of the chorus anchor image |

Cutting should land on beat/lyric/accent throughout — "every cut should land on a beat, a lyric, or a musical accent" ([Elizabeth Records](https://www.elizabethrecords.net/blog/exploring-song-structures-verse-chorus-and-bridge), [WriteSeen](https://writeseen.com/blog/master-song-structure:-verses-choruses-and-bridges)).

**Decision rule for a 3-minute song (typical pop structure Intro–V1–Chorus–V2–Chorus–Bridge–Final Chorus–Outro):**
1. Reserve the narrative's inciting image for Verse 1.
2. Reserve the single most expensive/iconic shot for the first Chorus downbeat.
3. Reserve a visual rule-break (location/color/costume/reality shift) for the Bridge.
4. Repeat the Chorus-1 anchor shot at every chorus recurrence, varying exactly one element per repeat (§5.3).
5. Resolve the narrative thread's final beat inside the Final Chorus or Outro, not before.

### 5.3 Visual hooks & repetition
A visual hook = a specific recurring image/dance-move/costume/prop tied to the song's musical hook, engineered to be "easy to remember, quote, remix, and share." Best practice: keep the **anchor frame identical across repeats, varying only one element per loop** (color, timing, motion, or prop state) — repetition-with-variation, not literal repetition ([Videomaker](https://www.videomaker.com/how-to/planning/writing/what-is-a-motif-and-how-is-it-used-in-cinema/), [Grokipedia: repetition variation](https://grokipedia.com/page/repetition_variation)).

**Planner rule:** every generated MV must define one anchor frame/motif before shot-listing; every chorus recurrence in the shot list must reference that anchor with exactly one stated variation.

### 5.4 Case studies — celebrated narrative MVs
- **"Thriller" (Michael Jackson, dir. John Landis, 1983)** — opens cold in a cemetery, uses Vincent Price voiceover narration as a framing device, structured on a classic disequilibrium→resolution arc (Todorov's five stages: equilibrium, disruption, recognition, attempt to solve, resolution); choreography *is* the narrative climax, not a break from it — the zombie dance sequence is staged as the horror-movie payoff the cold open promised ([Story & Drama](https://www.storyanddrama.com/michael-jackson-thriller-music-video-analysis/)). Technique to extract: **let the chorus/hook section carry the plot's climax instead of pausing the plot for it.**
- **"Take On Me" (a-ha, dir. Steve Barron, 1985)** — blends rotoscope-animation and live action to literalize a verse lyric ("pulled into" a comic-book world) as the story engine; compresses romance/action/suspense into ~4 minutes by using the animation-to-live-action transition itself as the recurring visual hook ([Story & Drama](https://www.storyanddrama.com/music-video-analysis/)). Technique to extract: **a single formal trick (a medium/world-shift) can function as both the narrative engine and the visual hook simultaneously.**
- **General technique from the literature:** best-practice production uses a **two-column storyboard** — lyric/musical cue in the left column, visual action in the right — to keep narrative and music-driven impulses synchronized scene-by-scene ([UpUply](https://www.upuply.com/blog/music-videos-that-tell-a-story)).

**Planner rule:** when generating an MV shot list, always produce it as a two-column table (musical cue ↔ visual action) rather than a prose treatment — this is the format practitioners use to keep sync.

### 5.5 K-pop MV conventions
K-pop MVs prioritize visuals and choreography over strict narrative; when a story is present it is often intentionally loose/ambiguous, inviting fan theorizing rather than closing meaning ([Medium: charloucreates](https://charloucreates.medium.com/the-narrative-k-pop-music-video-ambiguous-storytelling-and-the-viewing-experience-3a1cf2ffc753)). Structural conventions:
- **Member-spotlight sections** — with multi-member groups, allocate distinct short story-fragments or beauty-shot sequences per member/sub-unit, interlaced with an overarching narrative thread that involves the full group at the chorus/hook moments.
- **Choreography interleaving** — narrative verse footage alternates with a formation/dance-set chorus footage; a separate **"Performance Version"** cutdown (dance-focused camera, faster/more kinetic edit) is produced as a companion asset, not a replacement ([cookiekpopmerch](https://cookiekpopmerch.com/blogs/news/how-k-pop-music-videos-are-made-concepts-sets-and-choreography)).
- **"Point dances"** — simple, catchy, camera-friendly choreo hooks designed for fan replication; functionally the K-pop equivalent of the visual hook (§5.3) but embodied in movement rather than imagery.

**Production framework (aespa "Next Level" 9-stage pipeline)** — usable as a generalized MV production template ([source](https://kc.imporinfo.com/2025/10/the-9-stage-k-pop-mv-storyboard-to.html)):

| Stage | Function | Time/budget weight |
|---|---|---|
| 1. Concept & brief | Lock lore requirements + mood board ("Look Bible") | — |
| 2. Pre-production | Full storyboard, shot list, previz | ~40% of total effort |
| 3. Production (shoot) | Dual-unit shoot: Unit A = performance/hero shots, Unit B = inserts/connective tissue | ~10% |
| 4. Offline/online edit | Assemble to storyboard, then conform | (part of the 50% post) |
| 5. VFX pipeline | Matchmove, roto, 3D, comp | ↓ |
| 6. Color grading | Separate visual "worlds" tonally (e.g., muted reality vs. saturated fantasy realm) | ↓ |
| 7. Choreography edit | Parallel Performance Version cut | ↓ |
| 8. Sound design | Non-musical FX layer (whooshes, glitches) for immersion | ↓ |
| 9. Distribution package | Master + broadcast + clean + vertical/social cutdowns, planned from the start | — |

**Planner rule:** for any MV job, plan the deliverable as a *package* (main cut + vertical/social cutdown + performance-only cutdown) from the brief stage, not as an afterthought — and decide up front which world/color-language separates "real" vs. "story/fantasy" footage if the concept has two layers.

### 5.6 Multi-video lore universes
Groups build continuity **across** MVs/comebacks rather than within one video — a music-video-as-episode model:
- **BTS "Bangtan Universe" (originally the HYYH — "the most beautiful moment in life" — series)**: started with "I Need U" (2015), where members first played recurring characters; follow-on videos ("HYYH On Stage: Prologue," "Run," etc.) continue the same character throughlines, later retroactively unified under the BU brand and expanded into webtoons, novels, and a mobile game — turning lore into a cross-media franchise, not just a video gimmick ([BTS Wiki](https://bts.fandom.com/wiki/BTS_Universe), [Elite Daily](https://www.elitedaily.com/entertainment/bts-bangtan-universe-every-video)).
- **aespa "SMCU" (SM Culture Universe)**: debuted with an explicit sci-fi premise (members + digital "ae" avatar counterparts, antagonist "Black Mamba" disrupting the real/digital connection); every subsequent MV is treated as an episode that must integrate the established mythology elements (Kwangya, Naevis, the avatars) per the production brief (§5.5 stage 1) ([CNN Philippines](https://www.cnnphilippines.com/life/entertainment/Music/2021/10/12/aespa-k-pop-metaverse-explained.html)).

**Planner rule (MV-as-episode mode):** when a brief specifies a "cinematic universe" or multi-MV campaign, treat each MV like a TV episode: give it its own A-story (this video's narrative) that also nudges a season-level mytharc (§3.1) forward by one beat, and require a running "lore bible" of fixed elements (world name, key symbols, antagonist, avatar/alter-ego rules) that every video in the campaign must reference at least once.

---

## 6. Web-Series / Short-Episode / Micro-Drama Pacing

### 6.1 The compression floor
At 1–5 minute episode lengths, only a small subset of structure survives: **one conflict, one location, two characters in the same frame under pressure, one unresolved beat at the end.** Everything else (subplots, ensemble scenes, scene-setting) gets cut ([Real Reel](https://medium.com/real-reel/hooked-by-ten-the-writers-playbook-for-high-retention-vertical-dramas-7835e12f063d), [Filmustage](https://filmustage.com/blog/how-to-write-a-vertical-drama-script/)).

### 6.2 The Beat Engine (micro-drama industry standard)
Four-part structure, applied to a 60–180 second episode:

| Beat | Timing | Function |
|---|---|---|
| **Hook** | 0–15 sec | Detonate immediately — no easing in. Conflict, tension, or inciting incident visible in the first 3–5 seconds or the viewer scrolls away. |
| **Friction** | 15–60 sec | The engine room: real physical or verbal conflict, two characters, same space, under pressure — must be filmable, not just implied. |
| **Escalation / Spike** | 60 sec–end minus 15 | Stakes concretized; one new piece of information or one new complication, not more. |
| **Button / Cliffhanger** | Final 10–15 sec | Mandatory, every episode, no exceptions — action, revelation, or emotional peak that makes the next episode involuntary. |

**Planner rule:** draft the timestamp skeleton (Hook/Friction/Spike/Button) *before* writing any dialogue; each scene gets exactly one job, one escalation, one unanswered question. Never end an episode without a cliffhanger of some kind — treat it as a hard constraint, not a stylistic choice.

### 6.3 Retention-driven macro structure
Platforms gate monetization at episode 10/20/30 thresholds; the opening 10 episodes function like a season's Act I (§3.2) compressed to micro scale and are treated as commercially "life or death" — character setups introduced here must be capable of paying off dozens of episodes later ([Real Reel](https://medium.com/real-reel/hooked-by-ten-the-writers-playbook-for-high-retention-vertical-dramas-7835e12f063d)).

**Planner rule:** for any micro-drama/vertical series generation, treat episodes 1–10 as a distinct planning block requiring their own mini season-arc (engine reveal, central relationship/conflict established, first major cliffhanger escalation) independent of the full-series arc — do not let early episodes be filler.

---

## 7. Cross-Format Decision Rules (quick reference for the planner)

- **Long-form drama episode (40–60 min target):** cold open (2–5 pg) → 4–6 acts each ending on an escalating cliffhanger type → A/B/C braid at ~55/30/15 split → tag (button, aftermath, runner-payoff, or sequel-hook per §1.4).
- **Streaming drama episode (any length):** same braid ratios, drop hard act breaks, keep 3–5 internal tension peaks placed at story logic points.
- **Sitcom/half-hour:** cold open optional → 3–4 acts → A/B/C braid, C-story = runner/joke only, tag = comedic button.
- **Season (any length):** engine statement locked first → season mapped to 3 acts via episode ranges (§3.2) → escalation ladder (§3.5) applied per block → finale image bookends premiere image (§3.7).
- **Hybrid mytharc show:** every 3rd–4th episode = mythology episode; all others nudge one running thread by exactly one beat.
- **Music video, narrative or hybrid, ~3 min song:** two-column (lyric/cue ↔ visual) shot list → anchor visual hook defined before shot-listing → verse=story, chorus=biggest visual statement (repeat w/ one variation each time), bridge=visual rule-break → resolve narrative thread by final chorus.
- **Music video, K-pop/group, multi-MV campaign:** lore bible locked first (world, symbols, antagonist, avatar rules) → each MV = one episode of the campaign with its own A-story + one mytharc beat → deliverable package = main cut + performance cut + vertical cutdown.
- **Web-series / micro-drama (60–180 sec episodes):** Beat Engine only (Hook 0–15s / Friction 15–60s / Spike / Button) → mandatory cliffhanger every episode, no exceptions → treat episodes 1–10 as their own retention-critical arc.

---

## 8. Worked Examples (fill-in-the-blank patterns)

### 8.1 Worked example — 45-minute streaming drama episode
Premise: engine = "a fixer who solves rich people's problems, at rising personal cost" (character-driven engine, §3.3).

| Beat slot | Story | Content | Function |
|---|---|---|---|
| Cold open (flash-forward tease) | A | Fixer mid-crisis, in over her head | Hook; rewind to "36 hours earlier" |
| Tension peak 1 | A | New client, impossible ask | Inciting incident |
| Tension peak 1.5 | B | Fixer's estranged sister needs money | Mirrors A's theme: what she'll do for people who need her |
| Tension peak 2 | A | First attempt at the fix fails | Reversal |
| Tension peak 2.5 | C | Office-runner: assistant keeps mis-filing a report | Light/minimal, sets up tag |
| Tension peak 3 | A | She discovers the client lied to her | Revelation |
| Tension peak 3.5 | B | Sister storyline forces a decision that costs the fixer something personal | B resolves just before A's climax |
| Tension peak 4 (near-climax) | A | Decision under pressure — break a rule to finish the fix | Escalating cliffhanger type per §1.3 |
| Climax | A | Fix lands, but at a visible cost | Heaviest weight |
| Tag | C | Runner payoff (the report finally gets filed correctly — ironic echo of "fixing things") | Comedic/thematic button |

Braid ratio achieved: A ≈ 55%, B ≈ 30%, C ≈ 15% — matches §2.1 targets.

### 8.2 Worked example — 3-minute pop song → narrative/hybrid MV
Song structure: Intro (0:00) – Verse 1 (0:12) – Chorus 1 (0:42) – Verse 2 (1:05) – Chorus 2 (1:35) – Bridge (2:05) – Final Chorus (2:25) – Outro (2:50).

| Timestamp | Song section | Visual action | Mode |
|---|---|---|---|
| 0:00–0:12 | Intro | Static wide shot, protagonist alone in a room, muted color grade | Narrative (withhold the "wow" shot) |
| 0:12–0:42 | Verse 1 | Protagonist finds an object/message that starts the story; handheld, grounded | Narrative |
| 0:42–1:05 | Chorus 1 | Anchor shot #1 fires: protagonist steps into a saturated, transformed version of the same room (world-shift, per "Take On Me" technique §5.4) | Performance/concept hybrid — this is the anchor frame |
| 1:05–1:35 | Verse 2 | Story complicates: a second character enters, echoing the transformed world from Ch.1 | Narrative |
| 1:35–2:05 | Chorus 2 | Anchor shot #1 repeats, one variable changed (protagonist is no longer alone in the transformed room) | Performance, repetition-with-variation per §5.3 |
| 2:05–2:25 | Bridge | Visual rule-break: location changes entirely, color palette inverts | Concept |
| 2:25–2:50 | Final Chorus | Anchor shot #1 repeats a third time, biggest/most resolved variation (full ensemble now in the transformed room) | Performance, narrative payoff lands here per §5.2 |
| 2:50–end | Outro | Return to Intro's original framing but color-graded like the transformed world — bookend | Narrative resolution |

### 8.3 Worked example — 90-second vertical micro-drama episode
| Timestamp | Beat | Content |
|---|---|---|
| 0:00–0:12 | Hook | Two characters already mid-argument in a kitchen; no preamble |
| 0:12–1:00 | Friction | Verbal conflict escalates over one concrete object (a phone with a message on it) |
| 1:00–1:15 | Spike | One new piece of information: the phone isn't hers |
| 1:15–1:30 | Button | She throws the phone in water and walks out — cliffhanger: whose phone was it, and what did the message say |

This episode would sit inside an episodes-1–10 retention block (§6.3) whose own mini-arc resolves the phone's owner by episode 8, planting the next block's engine question in episode 10's final button.

---

*Companion reference for single-thread narrative fundamentals (MICE quotient, try-fail cycles, promise/progress/payoff): `short-story-craft-mice.md`.*
