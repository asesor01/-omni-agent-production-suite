# Image Grammar — Reference & Character Composition (Autopilot Mode)

This is a **grammar**, not an agent. P3 (ASSETS) applies these rules mechanically to turn a character's `story/characters/<name>.md` or a location's `story/world.md` entry into the reference images the shot plan needs, calling Higgsfield's `create_character` and `generate_image` MCP tools directly.

Adapted from the sibling repo's `banana-pro-director/SKILL.md` — cited inline as **[BPD]**. Cited: Mode 0 (face lock), Mode 2A (3-panel identity logic), the 18% gray seamless + flat grade lock, the universal render rules, and Mode 3 (scene plates).

---

## 0. What autopilot mode strips out

`banana-pro-director` is written for a human iterating in a chat session with a live choice of render host. None of that applies here:

- **No "try ChatGPT first."** MCP is the only backend — live (`Higgsfield MCP`) or mock (`mock-higgsfield.ps1`), per ARCHITECTURE.md's Generation backends section. Autopilot never has a human to hand a prompt to.
- **No tool fork.** `banana-pro-director` asks the user to pick Banana Pro / GPT-2 / Soul Cinema for Mode 0, and Banana Pro / Soul Cinema for Mode 1 **[BPD, Tool fork sections]**. Autopilot always uses the single-pass path (Mode 0.A / Mode 1A structure) — no two-step Soul Cinema iteration, no GPT-2 credit-cost confirmation, because there is no one to confirm with. If a face-lock reference fails QC repeatedly (`qc-protocol.md` §Image QC), that is a regen-budget event, not a tool switch.
- **No pre-prompt confirmation bullets, no "sound good?"** The composed prompt is the output; P3 calls `generate_image` directly and hands the result to QC.
- **No Step 0 "is this real or fictional" question.** Every character in a prompt-to-film run is generated fresh from the story package unless the user's original prompt explicitly supplied reference photos (rare — out of scope for v1 per ARCHITECTURE.md).

Everything else — the 18% gray seamless lock, the flat shadowless grade, the universal render rules, the naming/brand/age-blind rules — carries over unchanged **[BPD]**.

---

## 0a. Image-prompt storage convention (canon)

Every P3 image prompt is written to disk **before** the `generate_image` call that renders it, mirroring the reference-image layout it will produce one level down under a `prompts/` subfolder:

| Prompt for | Written to |
|---|---|
| Character face/front/rear (§1) | `references/characters/<slug>/prompts/face.md`, `references/characters/<slug>/prompts/front.md`, `references/characters/<slug>/prompts/rear.md` |
| Environment wide/detail plates (§5) | `references/environments/<loc-slug>/prompts/wide.md`, `references/environments/<loc-slug>/prompts/detail.md` |

This gives every rendered reference image a paired, on-disk prompt record — useful for QC/debugging and for regeneration, since §7's pre-generation assertion gate is checked against this same file before the `generate_image`/`create_character` tool call fires, not reconstructed from memory each time.

---

## 1. Character identity: three deterministic calls, not a composite sheet

`banana-pro-director`'s Mode 2A packs three panels (headless front, full rear, tight chest-up face lock) into **one** generated image, because a human is going to reference that single file across a chat session **[BPD, MODE 2A]**. Autopilot instead needs three **separate** files, because Seedance prompts bind individual `@tag` references per subject (`prompt-grammar.md` §5) and a composite grid can't be split back into per-purpose crops after the fact. This grammar keeps the 3-panel-logic *content* — identity anchor, wardrobe/silhouette, hair/back — but realizes it as three independent `generate_image` calls:

| Call | Purpose | Framing | Saved to |
|---|---|---|---|
| **1. Face anchor** | The identity anchor referenced by `create_character` and every downstream Subject Lock | Tight chest-up face lock — forehead to upper chest, face filling most of the frame, per **[BPD, Mode 0.A framing]** | `references/characters/<slug>/face.png` |
| **2. Front (wardrobe/silhouette)** | Full-body silhouette + wardrobe reference for shots needing body language beyond the face | Full body front, squared to camera, per **[BPD, Mode 2A LEFT PANEL logic]** but *not* headless — autopilot needs the whole figure in one crop, not a ghost-mannequin cut, since there's no separate face panel to reunite it with visually for the video model | `references/characters/<slug>/front.png` |
| **3. Rear (hair/back)** | Hair fall, garment back construction — the detail Seedance can't infer from a front-only reference | Full body rear, head attached, straight from behind, per **[BPD, Mode 2A CENTER PANEL]** | `references/characters/<slug>/rear.png` |

**Sequencing (locked order, mirrors [BPD]'s Mode 0 → Mode 1 → Mode 2 progression):**
1. Generate **face.png** first (Mode 0.A structure, §2).
2. Call `create_character` with `face.png` as the reference image → returns a `higgsfield_id`, written to `film.json.characters[].higgsfield_id`.
3. Generate **front.png** and **rear.png** (Mode 1A structure, §3), each call passing the `higgsfield_id` (or `face.png` directly if the MCP tool signature doesn't accept a character-ID parameter for `generate_image`) so identity carries forward per the platform-identity-system stack **[research/case-studies-ai-constraints.md §C4.4]**.

All three share the same wardrobe (front and rear must match — the wardrobe paragraph is written once and passed into both calls verbatim, per **[BPD, MODE 2A "Identity and wardrobe live in the opening paragraphs"]**).

---

## 2. The visual-identity paragraph as prompt seed

`story-package.md` §5 requires, per character: "want / need / lie / arc type / attitude shorthand / **visual identity paragraph for reference generation**" — that paragraph is this grammar's only identity input. P3 never invents identity detail; it reads the paragraph and slots it into the templates below.

**Face-anchor prompt (Mode 0.A structure) [BPD, Step 0.A]:**
```
A clean cinema-character-reference 3:4 headshot, framed from forehead to upper chest with the face filling most of the frame. [visual identity paragraph verbatim — heritage/build, skin tone and finish, hair color+length+texture, eye shape and color, every identity marker: piercings/scars/beauty marks with exact placement]. [Wears a plain black thin-strap camisole / a plain black ribbed tank — gender-matched to the character], no jewelry, no logos, no graphics. Body squared to camera, head level, neutral relaxed expression, eyes to camera, lips closed and relaxed, subtle controlled energy.

[18% gray seamless + flat shadowless close — §4, verbatim, unmodified]
```
No wardrobe beyond the locked neutral baseline top belongs in this prompt — wardrobe is Mode 1's job, once identity is locked **[BPD, MODE 0 "What Mode 0 is NOT for"]**.

**Front / rear prompts (Mode 1A structure) [BPD, MODE 1A]:** identical opening structure, swapping in the character's actual wardrobe (from `story-package.md`'s visual identity paragraph, or the shot plan's wardrobe note if the film has a costume change mid-story) instead of the Mode-0 baseline top:
```
[visual identity paragraph — hair, wardrobe head-to-toe, jewelry, body markers]. [Front: body squared to camera, weight even, arms relaxed at sides, full body head-to-shoes / Rear: photographed from directly behind, standing straight, arms relaxed, weight even, hair fall and garment back construction readable].

[18% gray seamless + flat shadowless close — §4, verbatim, unmodified]
```

Costume changes mid-film (a second "look") repeat this same three-call sequence under a new slug (`references/characters/<slug>/<look>/face.png` etc.) — `create_character` is not re-called; the same `higgsfield_id` carries across looks, only the wardrobe paragraph changes.

---

## 3. 18% gray seamless + flat shadowless grade (locked, verbatim)

Every character-work image — face anchor, front, rear — closes with this exact grade, never the full cinema stack **[BPD, 18% GRAY SEAMLESS + FLAT GRADE]**. The reason carries over unchanged: a reference image with any shadow baked in gets inherited and amplified by every downstream video generation that reads it; flat plates carry zero lighting information so the scene prompt (`prompt-grammar.md`) does all the lighting later.

```
Background is an even 18% neutral gray seamless, completely flat — one single uniform value corner to corner, no seam line, no gradient, no hotspot, no vignette, no falloff to lighter or darker anywhere in the frame. Relight from scratch overriding any reference lighting: completely flat shadowless illumination — one enormous soft frontal source at camera position wrapping the subject evenly, matched equal fill from camera-left and camera-right at identical intensity, matched fill from above and below, so both sides of the face read at exactly the same brightness. No key-and-fill ratio, no modelling, no shadow side, no cheek triangle, no nose shadow, no under-chin shadow, no rim light, no hair light, no kicker, no specular hotspot. Zero shadow cast onto the background. No contact shadow, no drop shadow, no ambient occlusion anywhere in the frame. Extremely low contrast, even, milky, catalogue-flat. Skin renders at its true natural skin tone and wardrobe at its true natural color, warmth preserved and natural, never pale or washed-out or cool-shifted by the background. Real peach fuzz at the jaw and hairline, real soft fine even pore texture, subsurface scattering reading as semi-translucent biology, never plastic, never waxy AI render, never glass-skin, never harsh — fine flattering texture that keeps the face looking good, no acne, no blemishes, no rough pores. Photographed on a 50mm prime, even sharpness, soft natural film grain. Photographed not generated.
```

Autopilot never swaps to the white-card exception — that exception exists only for a human explicitly requesting a polished standalone still **[BPD]**; every P3 reference is a working asset, so gray is the only setting used.

**Three things every character prompt must carry (the flat-grade lock, restated as a checklist P3 verifies before calling `generate_image`):**
1. Flat backdrop — one uniform gray value, no gradient/hotspot/vignette.
2. Shadowless illumination — matched fill on all sides, no key/shadow side, no rim/hair light.
3. Zero cast shadow — nothing thrown onto the background or floor.

---

## 4. Universal render rules (carried over unchanged)

Every image this grammar produces bakes in **[BPD, UNIVERSAL RENDER RULES]**:
- Real skin: visible pore texture, peach fuzz, subsurface scattering, no retouching, no porcelain/plastic look — held inside the flattering ceiling (fine/soft/even, never harsh, no blemishes/acne/scarring).
- Real hair: strand-by-strand rendering, flyaways, baby hairs, matte by default.
- Real lens character: clean fast normal prime near 50mm FOV for character canonicals/studio stills (natural round bokeh, even sharpness); anamorphic reserved for scene plates (§5).
- Real light physics: atmospheric depth default-on for scene plates (dropped for the flat character grade per §3); filmic highlight roll-off; lifted blacks.
- Real grain: fine theatrical 35mm color-negative grain on every image, character or environment.

**Naming/brand/age-blind rules, unchanged:** no proper names in prompt output (visual descriptors only), no real brand names (generic descriptors — "black three-stripe athletic sneakers"), no age words (boy/girl/young/teen/elderly — describe by role, build, wardrobe) **[BPD, READING REFERENCE IMAGES]**. These are the same rules `prompt-grammar.md` §4 carries for video prompts — one naming discipline across the whole pipeline.

---

## 5. Environment plates: wide establishing + one detail

For each location in `world.md`, P3 generates two images, both feeding the `@<loc-slug>_plate` tag family used in `prompt-grammar.md`:

**Wide establishing plate** — Mode 3B structure (pure environment, no characters) **[BPD, MODE 3 / 3B]**: the location's architecture, lighting register, and atmospheric character from `world.md`'s sensory-anchor + genre-lock detail, written in cinema-prose (not labeled blocks — Mode 3's prose register folds the cinema stack into a continuous closing paragraph rather than the block-labeled Mode 0–2 structure **[BPD, "the cinema-prose register"]**). Cinema mode picked the same way `prompt-grammar.md` §6 picks it for video shots (M5 for atmospheric/empty locations, M1 for lived-in dramatic locations — kept identical between the still plate and the video shots that will reference it, so grade doesn't jump between plate and clip).

```
[World.md's sensory-anchor + genre-lock detail, converted to a wide-shot description of the space itself — architecture, materials, set dressing, no characters present]. Captured with a wide-latitude cinema look and [mode-appropriate lens character — vintage 2x anamorphic for M1/M3/M4/M5, clean spherical for M2], [FOV picked from the ladder in prompt-grammar.md §3 — EWS default: 107° or 84° depending on scale], atmospheric perspective with visible haze and air density between planes, [contrast/grade language from the mode's Camera Capture template], color-negative film rendition with fine 35mm grain, photographed not generated.
```
Human-skin lines, hair lines, and the shadow-falloff-on-anatomy sentence are dropped entirely for plates with no characters **[BPD, "For pure environment plates with no humans"]**.

**Detail plate** — one close insert on the location's single most story-relevant physical detail (the motif object per `research/case-studies-ai-constraints.md` Card 8 — "the same staircase environment plate reused across acts is cheaper AND more meaningful"): a tighter FOV (18°–29°) on the one texture, object, or architectural feature the shot plan is most likely to insert-cut to. Same prose register, same mode, same dropped-human-lines rule.

Both plates saved to `references/environments/<loc-slug>/wide.png` and `references/environments/<loc-slug>/detail.png`.

---

## 6. Scope caps and multi-character consistency

`film.json.scope` fixes `max_characters` and `max_locations` at P0 intake (per ARCHITECTURE.md's budget-is-a-first-class-constraint principle). P3 never generates a reference set beyond those caps — if `story-package.md` names more characters than the scope allows, that's a P1 gate failure caught before P3 ever runs, not an image-grammar concern.

When two or more characters share scenes (the shot plan's Cross-Frame Rules in `prompt-grammar.md` §2 will need both tags), each character still gets its own independent three-call sequence (§1) — there is no combined "two-character reference" call. Consistency across characters in a shared frame is `prompt-grammar.md`'s job (Cross-Frame Rules, screen-side discipline); this grammar's only job is making sure each character's own three references are internally consistent and correctly tagged. The one shared discipline: every character's flat-grade close (§3) uses the identical gray value and identical shadowless setup, so no character reads "more lit" than another when both tags land in the same downstream scene plate or clip.

---

## 7. Automated pre-generation check (runs before every `generate_image` / `create_character` call)

`banana-pro-director` closes a human session with a PRE-DELIVERY PASS before showing the prompt to the user **[BPD, PRE-DELIVERY PASS]**. Autopilot has no user to show it to, so this becomes a hard assertion gate P3 runs against its own composed prompt before the tool call fires:

- [ ] Face-anchor call happens before `create_character`, which happens before front/rear calls (§1 sequencing) — never generate front/rear before `higgsfield_id` exists.
- [ ] Wardrobe paragraph is identical, word for word, between the front and rear calls for the same look.
- [ ] The visual-identity paragraph came from `story/characters/<name>.md` §5 verbatim — no invented identity detail not present in that paragraph (**[BPD, "No-invention rule"]**).
- [ ] Mode 0 (face anchor) wardrobe is the locked neutral baseline top only — no styling, no jewelry, no logos (§2).
- [ ] The 18% gray flat-grade close (§3) is present, unedited, on every character-work prompt — never the full cinema stack.
- [ ] No character names, no real brand names, no age words anywhere in the prompt body (§4).
- [ ] Environment plates (§5) drop every human-skin/hair line — verify no character-specific language leaked into a `_plate` prompt.
- [ ] Every reference file path follows the locked convention (`references/characters/<slug>/face.png` etc.) so `prompt-grammar.md`'s `@tag` binding resolves without lookup ambiguity.

A failed assertion sends the prompt back through composition, not through QC — `qc-protocol.md` §9's Image QC is for judging what the model rendered, not for catching a malformed prompt.

---

## 8. Worked example — character doc → the three image prompts

**Input, `story/characters/keeper.md` (§5 visual identity paragraph, verbatim as authored by story-director):**
> "A weathered figure in a heavy oiled-wool coat, close-cropped grey beard, hands rope-scarred from a lifetime of line work, deep-set eyes the color of storm water, skin weathered from decades of coastal wind and salt. Build: broad-shouldered, slightly stooped from years climbing the tower stair."

**Call 1 — face.png (Mode 0.A):**
```
A clean cinema-character-reference 3:4 headshot, framed from forehead to upper chest with the face filling most of the frame. Deep-set eyes the color of storm water, weathered skin from decades of coastal wind and salt, close-cropped grey beard, broad-shouldered build with a slight stoop. He wears a plain black ribbed tank, no jewelry, no logos, no graphics. Body squared to camera, head level, neutral relaxed expression, eyes to camera, lips closed and relaxed, subtle controlled energy.

[18% gray seamless + flat shadowless close, §4, verbatim]
```
→ saved to `references/characters/keeper/face.png` → `create_character(reference_image=face.png)` → `higgsfield_id: "hc_keeper_01"` written to `film.json`.

**Call 2 — front.png (Mode 1A):**
```
A weathered figure with deep-set storm-water eyes, close-cropped grey beard, broad-shouldered build with a slight stoop, wearing a heavy oiled-wool coat over practical dark trousers, worn leather boots, hands rope-scarred from a lifetime of line work. Body squared to camera, weight even across both feet, arms relaxed at the sides, full body framed head to shoes.

[18% gray seamless + flat shadowless close, §4, verbatim]
```
→ `references/characters/keeper/front.png`.

**Call 3 — rear.png (Mode 1A, rear framing):**
```
The same figure — heavy oiled-wool coat, worn leather boots, broad-shouldered build with a slight stoop — photographed from directly behind, standing straight, arms relaxed at the sides, weight even, coat's back seam and hem construction clearly readable, from the top of the head down to the boots.

[18% gray seamless + flat shadowless close, §4, verbatim]
```
→ `references/characters/keeper/rear.png`.

All three pass to `qc-protocol.md`'s Image QC section before `film.json` marks the character's reference set complete and the shot plan's `@keeper_ref` tag becomes usable in `prompt-grammar.md` prompts.
