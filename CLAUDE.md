# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

A personal website and academic portfolio (research publications, news, blog, photography, contact), hosted on GitHub Pages. It started from the HTML5 UP "Astral" template; the markup, styles and script were rewritten in the Nov. 2026 redesign, keeping the original palette and background artwork.

## Architecture

- **Single HTML file** for everything except the blog: `index.html` holds the content as `<article class="panel">` blocks (`#home`, `#work`, `#photography`, `#contact`).
- **Blog**: separate pages under `/blog/`, built by GitHub Pages (Jekyll) from Markdown files in `_posts/`. See "Blog" below.
- **Navigation**: hash-based tabs handled by `assets/js/main.js` (vanilla JS, no dependencies). A hash pointing inside a panel (e.g. `#data-mixture`, `#pub-doge`) opens that panel and scrolls to the element. Without JavaScript the panels simply stack.
- **Styles**: `assets/css/main.css` is hand-written plain CSS with custom properties at the top, shared by `index.html` and the blog pages. There is no SCSS and nothing to build locally.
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
- **Photography** (`#photography`): one folded album per place. `<nav class="albums">` holds a cover (`<a class="album" href="#photos-...">`) per place; each place's photos sit in a `<section class="place" id="photos-...">` that is hidden until it is the URL target (CSS `:target`, so it also works without JavaScript). `main.js` only marks the open album's cover and folds it on a second click. Galleries use CSS columns so photos keep their own aspect ratio, and thumbnails link to the full-size file
- **Contact** (`#contact`): open brainstorm hours with the Calendly inline widget (script injected the first time the panel opens)

### Blog
- A post is a Markdown file in `_posts/` named `YYYY-MM-DD-short-name.md`. GitHub Pages publishes it at `/blog/short-name/`, lists it at `/blog/` (newest first) and adds it to the feed `/blog/feed.xml`. Settings are in `_config.yml`.
- `_layouts/blog.html` is the page frame (head, nav, card, footer) and `_layouts/post.html` the post page; `blog/index.html` is the list. Their styles are in `main.css` under "Blog pages" (`.prose` is the post text). The nav in `_layouts/blog.html` repeats the one in `index.html`: change both together.
- In `index.html` the Blog tab and the "Blogs" button simply link to `blog/`; `main.js` sends old `#blog` links there.
- Jekyll only transforms files that start with a `---` block (posts, `blog/index.html`, layouts). `index.html` and all assets are published untouched. `CLAUDE.md` is excluded from the site in `_config.yml` because Jekyll would otherwise try to render it.
- **The local preview cannot show blog pages** (no Jekyll on this Mac): `blog/` shows the raw template there. Check them on the live site after pushing, and check the build with `gh api repos/Olivia-fsm/olivia-fsm.github.io/pages/builds/latest`. If a build fails, the live site keeps its previous version.
- The Decision Transformer post was moved from Medium on 27 Nov 2026; its four figures still load from Medium's image server (`cdn-images-1.medium.com`).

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

### News
Edit the `<ul class="timeline">` list on the home panel, newest first. Items from this year and last year stay visible; older ones go into the second list inside `<details class="news-more">` ("Earlier news"), whose count in the `<summary>` must be updated by hand.

### Write a blog post
Add `_posts/YYYY-MM-DD-short-name.md` and push. The file starts with:

```
---
title: "Post title (keep the quotes if it contains a colon)"
summary: "One line shown in the list, under the title and in link previews"
---
```

- Text is Markdown (kramdown, GitHub flavour): `##` and `###` headings, lists, `> quotes`, tables, footnotes, fenced code blocks with a language name for highlighting.
- Math is written `$$ ... $$`, both inside a sentence and on its own line; a single `$...$` is not math. MathJax loads only on posts that contain math.
- Images: put the files in `images/blog/<short-name>/` and write `![description](/images/blog/<short-name>/file.png)`. An italic line directly under an image becomes its caption.
- A `{{` or `{%` anywhere in a post (LaTeX such as `{{a}}` is the usual culprit) must be wrapped in `{% raw %}` ... `{% endraw %}`, or the whole site build fails.
- A post dated in the future is not published until that day. Optional front matter: `image:` (picture for link previews), `date:` (to set a time or override the file name).

### Add a photo
- Full-size file goes in `images/photos/<place>/` (strip location metadata first), and an 800px-wide copy with the same name in `images/photos/<place>/thumbs/`:
  `sips --resampleWidth 800 -s format jpeg -s formatOptions 68 FILE.jpg --out thumbs/FILE.jpg`
- Paste an `<li class="shot">` block into that place's `<ul class="gallery">` (template in the comment at the top of the panel); `width`/`height` on the `<img>` are the thumbnail's pixel size. Update the photo count on the album cover and in the `.place-head`.
- Order matters for balance: items fill the columns top to bottom, so alternate landscape and portrait shots.
- New place: add a cover to `<nav class="albums">` (cover image = one of the album's thumbnails) and copy a whole `<section class="place">`; the cover's `href` must match the section `id`. Covers are cropped to their frame; `style="object-position: 50% 66%"` on the cover `<img>` shifts the crop for a portrait photo.

### Styling
Edit `assets/css/main.css` directly. Breakpoints: 900px (hero stacks, tighter padding, two photo columns, album covers two across instead of four), 760px (icon-only nav) and 600px (single-column publications and photos, square album covers). The number of album covers per row on desktop is the `--per-row` variable on `.albums`; a row that is not full is centred, so pick the value that leaves the fullest last row (7 albums: 4, giving 4 + 3; 9 albums: 3).

## Static Hosting

- GitHub Pages builds the site with Jekyll on every push to `main` (the "pages-build-deployment" action). Everything except the blog files is copied as it is, so those parts can be previewed with any static file server.
- Optimize images before adding them (the full-resolution `images/me.jpg` is about 10 MB and is not referenced by the page).
- All paths are relative for portability.

## File Structure Notes

- `LICENSE.txt` and `README.txt` contain the original template information.
- No package.json or local build tools; FontAwesome is included locally, fonts, Calendly and MathJax (blog posts with math) load from their CDNs.
