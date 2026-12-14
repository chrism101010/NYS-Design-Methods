# Project Handoff: NYS Design Methods — Interactive Booster Deck

## 1. Project Overview
This project is a single-file, self-contained interactive web application (`nys-design-methods.html`, deployed as `index.html` on GitHub Pages at `https://chrism101010.github.io/NYS-Design-Methods/`) built for the **New York State Office of Information Technology Services — Chief Digital Office**.

It digitizes the **29 New York State Design Methods** cards across **5 design modes** into a tactile trading-card booster pack experience where teams can rip open foil packs, spin a 3D circular card carousel, drag cards into a custom **"My Hand"** sequence, and export/print physical **3.5" × 5"** cut-out card sheets.

---

## 2. Tech Stack & Single-File Architecture
- **Format:** Single standalone `.html` file (`nys-design-methods.html`) with no runtime build step (Tailwind CSS is precompiled and inlined; see `scripts/build-tailwind.sh`). Method icons and the ITS lockup are loaded from local `./cards/icons/` and `./nys_lockup.svg`, with inline fallbacks.
- **Styling:** Tailwind CSS v3 **precompiled and inlined** in `index.html` (`<style id="tailwind-generated">`, no CDN) + custom CSS3 3D transforms, keyframe animations, and `@media print` rules. After adding or changing Tailwind utility classes, regenerate it with `bash scripts/build-tailwind.sh`.
- **Typography:** Google Fonts (`Plus Jakarta Sans` for headings/lockups, `Inter` for body copy).
- **Graphics & Logos:** Brand lockups and fallback illustrations are inline vector SVGs; method card icons load from `./cards/icons/*.svg` (and the ITS lockup from `./nys_lockup.svg`) and fall back to the inline versions via `onerror` if the files are missing. Originally 100% inline vector SVGs (`getNYSDesignMethodsLockupSVG`, `getITSLockupSVG`, `getPhaseShapeSVG`, `getMethodIllustrationSVG`) so nothing breaks in single-file previews, offline sharing, or print sheets.
- **Audio:** Procedural Web Audio API synthesizer (`playSound()`) generating realistic 3-stage Mylar foil crinkling, serrated tear-strip ripping, cardstock deck sliding, and UI ticks.

---

## 3. Brand Identity & Color System
| Phase / Mode | Hex Color | Accent Dot | Geometric Shape | Card Count |
| :--- | :--- | :--- | :--- | :--- |
| **Strategize.** | `#2E7BBF` | `#EC6434` | `d-shield` | 8 cards |
| **Research.** | `#EC6434` | `#2E7BBF` | `quarter-round` | 7 cards |
| **Define.** | `#009A6E` | `#EC6434` | `teardrop` | 5 cards |
| **Create.** | `#A855C7` | `#3B3B82` | `circle` | 5 cards |
| **Validate.** | `#3B3B82` | `#EC6434` | `leaf` | 4 cards |

- **Official Agency Lockup Color:** `#0E324F` (NYS outline with broken eastern border for `NEW YORK STATE` | `Office of Information Technology Services` | `CHIEF DIGITAL OFFICE`).
- **Studio Background:** `#F3F4F6` with subtle dot-grid pattern.

---

## 4. Core User Flows & UX Rules (Established Iterations)
1. **Rule Card Welcome Modal (`#welcome-modal`):**
   - Opens on initial load (and via the top-right **Rule Card** button) explaining the 5 modes and how to drag cards into **My Hand**.
2. **Stage 1 — Foil Booster Pack Stage (`#stage-packs`):**
   - Horizontal 3D grab-and-swipe stage (`spreadX`: `286px` mobile / `334px` desktop) with pagination dots and a primary **Rip [Phase] Pack** button (intentionally omits card counts on the CTA button).
   - **Bidirectional Pull-Tab Tear Strip:** Users can drag the `← PULL →` handle either left-to-right **or** right-to-left (or click the pack/CTA) to slice the foil seal, launch the top cap, peel down the wrapper, and fan out the inner deck. **No confetti** is used.
3. **Stage 2 — 3D Circular Carousel (`#stage-carousel`):**
   - Uses uniform **`52°` angular spacing** (`getCarouselStepDeg() = 52`) wrapped modulo `total * step` so 4-, 5-, 7-, and 8-card packs all have identical spacing with zero gaps and 100% solid white card opacity.
   - Top phase tabs and bottom controls (`<`, `+ Add to Hand` / `Remove From Hand`, `>`) sit tightly framed around the `478px` (`425px` mobile) carousel scene.
   - **Gestures:** Horizontal drag/wheel spins the ring; tapping the front card opens the zoomed reader; pulling a card downward spawns a floating ghost card to drop into **My Hand**.
4. **Stage 3 — Zoomed Card Reader Modal (`#card-modal`):**
   - Displays the full verbatim card (*How to get started*, *Why it works*, *What to consider*), Prev/Next navigation, and **+ Add to My Hand** / **Remove From Hand** toggle. No hover gloss/tilt animation on the zoomed card.
5. **Stage 4 — Collapsible "My Hand" Dock (`#hand-drawer`):**
   - Anchored at the bottom; clicking anywhere outside the drawer automatically collapses it back down.
   - Supports **live grab-and-move drag reordering** (clones a lifted tilted ghost card under the cursor/finger while leaving a dashed placeholder slot).
   - Action buttons in the dock header: **Print Cards** and **Clear Hand** (no "Copy Plan" button).
6. **3.5" × 5" Print Sheet Preview & Export (`#print-preview-modal`):**
   - Opens a 2-up US Letter preview modal with dashed cut borders (no "3.5" × 5" Cut Guide" text label) and a single primary blue **Print** button (`openStandalonePrintTab()`) that opens a clean printable tab and triggers `window.print()`.
7. **Method Resources Index (`#reference-modal`):**
   - Lists all 29 cards grouped by phase with Workshop Activity (amber square) and Resource Available (dark circle) indicators, quick-read triggers, and `+ Hand` buttons.

---

## 5. Key Code Structure in `nys-design-methods.html`
- `DECK_DATA`: Complete data object containing all 5 phases and 29 cards with verbatim text.
- `getNYSDesignMethodsLockupSVG()` & `getITSLockupSVG()`: Brand lockups used across headers, cards, modals, and print layouts.
- `getMethodIllustrationSVG(iconName, color, compact)`: Custom vector illustrations mapped to each of the 29 card IDs.
- `playSound(type)`: Web Audio synthesizer (`"crinkle-step"`, `"rip"`, `"tick"`, `"deal"`).
- `renderPackStage()` / `triggerPackRip()`: Booster pack rendering, bidirectional tear strip, and peel animation.
- `buildCarouselCards()` / `updateCarouselVisuals()`: 3D cylindrical ring positioning and drag-to-hand gesture handling.
- `renderHandDrawer()` / `startHandCardReorder()`: Bottom dock state, outside-click auto-collapse, and live ghost reordering.
- `openPrintPreviewModal()` / `openStandalonePrintTab()`: 3.5" × 5" physical card layout generator.

---

## 6. How to Resume in Claude
Upload **`nys-design-methods.html`** alongside this **`claude-project-handoff.md`** file to your Claude Project or chat, and tell Claude what new features, content edits, or visual tweaks you want to build next while preserving the single-file structure and UX rules above.
