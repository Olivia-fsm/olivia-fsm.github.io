# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

A static personal website and academic portfolio (research publications, news, blog links, contact), hosted on GitHub Pages. It started from the HTML5 UP "Astral" template; the markup, styles and script were rewritten in the Nov. 2026 redesign, keeping the original palette and background artwork.

## Architecture

- **Single HTML file**: `index.html` holds all content as `<article class="panel">` blocks (`#home`, `#work`, `#blog`, `#photography`, `#contact`).
- **Navigation**: hash-based tabs handled by `assets/js/main.js` (vanilla JS, no dependencies). A hash pointing inside a panel (e.g. `#data-mixture`, `#pub-doge`) opens that panel and scrolls to the element. Without JavaScript the panels simply stack.
- **Styles**: `assets/css/main.css` is hand-written plain CSS with custom properties at the top. There is no SCSS and no build step.
- **Assets**:
  - `assets/css/` - `main.css`, the local FontAwesome 5.9 stylesheet, and `images/` (background `bg.jpg` + `overlay.png`)
  - `assets/js/main.js` - panel routing, on-demand Calendly loading, footer year
  - `assets/webfonts/` - FontAwesome font files
  - `assets/cv/` - the CV PDF linked from the home panel
  - `assets/data/scholar.json` - snapshot of the Google Scholar numbers (see below)
  - `images/` - profile photo (`me-web.jpg` is the web-sized copy of `me.jpg`), publication figures (`images/pubs/`, plus older `p0*.png`) and the photography gallery (`images/photos/<place>/` with `thumbs/`)

## Key Components

### Panels
- **Home** (`#home`): intro, CV / blog / photography buttons, social links, portrait, and the News list
- **Research** (`#work`): research interests, then publications grouped into category sections (`<section class="cat" id="...">`). The emojis after the "Research Explorations" heading (`.paper-emojis`) each link to one paper via the `id` on its `<li class="pub" id="pub-...">`; `data-name` is the label shown on hover
- **Blog** (`#blog`): list of Medium posts
- **Photography** (`#photography`): one folded album per place. `<nav class="albums">` holds a cover (`<a class="album" href="#photos-...">`) per place; each place's photos sit in a `<section class="place" id="photos-...">` that is hidden until it is the URL target (CSS `:target`, so it also works without JavaScript). `main.js` only marks the open album's cover and folds it on a second click. Galleries use CSS columns so photos keep their own aspect ratio, and thumbnails link to the full-size file
- **Contact** (`#contact`): open brainstorm hours with the Calendly inline widget (script injected the first time the panel opens)

### Palette (CSS custom properties in `main.css`)
- `--accent` `#809db0` steel blue for frames and rules; `--accent-deep` `#557a91` for link text and filled buttons (kept dark enough for contrast on white)
- `--ink` `#363636` headings, `--text` body copy, warm `--rose-*` tints for award badges
- Typeface: Source Sans 3 (Google Fonts), light weight for large headings

## Common Edits

### Add or move a publication
Copy an `<li class="pub">` block into the right `<section class="cat">` in `index.html`, newest first, and update that category's count in the `.cat-nav` chip.
- Venue badges: `badge--venue` (accepted), `badge--pre` (preprint / in submission), `badge--award` (awards)
- With a figure: `<a class="pub-thumb" href="..."><img src="images/pubs/..." alt="" loading="lazy"></a>`
- Without one: `<a class="pub-thumb pub-thumb--ph" href="...">Short name</a>` renders a placeholder tile
- Venue buttons (`.venue-nav`, under the Publications heading) filter the list in `main.js` by matching each button's `data-venue` against the start of a paper's `badge--venue` text ("NeurIPS" matches "NeurIPS 2025"). Workshop badges, written "WORKSHOP @ VENUE YEAR", never match a venue button; a button with `data-venue="@"` would list them, but there is none (removed on request). Add a button when a paper appears at a new venue.

### Google Scholar numbers
The "Scholar" row under the Publications heading (`#scholar-stats`) and the "Cited by N" link on each paper are filled in by `main.js` from a JSON file with the profile's totals and per-paper counts.
- `scripts/update_scholar.py` (standard library only) reads the public Scholar profile and writes that JSON. Run from the repository root, `python3 scripts/update_scholar.py` refreshes the snapshot `assets/data/scholar.json` that ships with the site.
- `.github/workflows/scholar.yml` runs the script once a day and force-pushes the result as `scholar.json` to the `scholar-data` branch (one commit, no history). Nothing is committed to `main`. The page loads both copies and shows the newer one.
- Google Scholar refuses requests from GitHub's servers (HTTP 403 on the first run, 27 Nov 2026), so the workflow is only a best-effort retry. The script then exits with code 2 and writes nothing, so the last good numbers stay. Do not add captcha or proxy workarounds.
- The refresh that works comes from the Mac: `scripts/publish_scholar.sh` fetches the numbers and force-pushes them to `scholar-data` (run it by hand any time). `scripts/install_mac_updater.sh` installs a daily launchd task (`io.github.olivia-fsm.scholar-update`, 10:30 or the next wake-up) that runs copies of the two scripts kept in `~/Library/Application Support/scholar-update/`, logging to `~/Library/Logs/scholar-update.log`. Re-run the installer after editing either script; `--uninstall` removes the task.
- Papers are matched to Scholar entries by title (ignoring case and punctuation); when Scholar lists a paper twice, the entry with more citations is used. A paper with no match or no citations shows nothing.
- GitHub pauses scheduled workflows after 60 days without repository activity; re-enable it from the Actions tab if the date in the row stops moving.

### Update the CV
Put the new PDF in `assets/cv/` and update the `href` and the "CV (Mon. YYYY)" label on the home panel button.

### News / blog
Edit the `<ul class="timeline">` (home panel) and `<ul class="posts">` (blog panel) lists.

### Add a photo
- Full-size file goes in `images/photos/<place>/` (strip location metadata first), and an 800px-wide copy with the same name in `images/photos/<place>/thumbs/`:
  `sips --resampleWidth 800 -s format jpeg -s formatOptions 68 FILE.jpg --out thumbs/FILE.jpg`
- Paste an `<li class="shot">` block into that place's `<ul class="gallery">` (template in the comment at the top of the panel); `width`/`height` on the `<img>` are the thumbnail's pixel size. Update the photo count on the album cover and in the `.place-head`.
- Order matters for balance: items fill the columns top to bottom, so alternate landscape and portrait shots.
- New place: add a cover to `<nav class="albums">` (cover image = one of the album's thumbnails) and copy a whole `<section class="place">`; the cover's `href` must match the section `id`. Covers are cropped to their frame; `style="object-position: 50% 66%"` on the cover `<img>` shifts the crop for a portrait photo.

### Styling
Edit `assets/css/main.css` directly. Breakpoints: 900px (hero stacks, tighter padding, two photo columns, album covers two across instead of four), 760px (icon-only nav) and 600px (single-column publications and photos, square album covers). The number of album covers per row on desktop is the `--per-row` variable on `.albums`; a row that is not full is centred, so pick the value that leaves the fullest last row (7 albums: 4, giving 4 + 3; 9 albums: 3).

## Static Hosting

- GitHub Pages serves the files as-is: no build process.
- Optimize images before adding them (the full-resolution `images/me.jpg` is about 10 MB and is not referenced by the page).
- All paths are relative for portability.

## File Structure Notes

- `LICENSE.txt` and `README.txt` contain the original template information.
- No package.json or build tools; FontAwesome is included locally, fonts and Calendly load from their CDNs.
