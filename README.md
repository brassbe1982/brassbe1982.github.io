# Prof. Ibrahim Niankara — Academic Website

Source code for the personal academic website of **Prof. Ibrahim Niankara**, Professor of Applied Economics and Digital Innovation at the College of Business, Al Ain University, UAE.

Built with [Quarto](https://quarto.org/), modeled after the template of [Dr. Gang He](https://drganghe.github.io).

## Structure

| File / Folder | Purpose |
|---|---|
| `_quarto.yml` | Site configuration (navbar, theme, metadata) |
| `index.qmd` | Home page with bio and links |
| `publications.qmd` | Full publications listing |
| `publications.yml` | Publications data (auto-converted from XLSX or hand-edited) |
| `teaching.qmd` | Courses taught |
| `research.qmd` | Research interests & current projects |
| `now.qmd` | What I'm working on right now |
| `contact.qmd` | Contact information |
| `fr/` | French version of every page (separate Quarto project) |
| `tools/` | Build steps for the French site |
| `posts/` | Blog-style posts (papers, news, events) |
| `files/` | PDFs, images, fonts, scripts |
| `html/`, `styles.css` | Theme (from the frontier fork of bslib) and page design |
| `tools/build_theme.R` | Rebuilds the theme, fonts and contour drawings; needed only to change the theme |
| `docs/` | Rendered HTML output (GitHub Pages) |

## Languages (English and French)

The site is bilingual. The English pages sit at the repository root; the French pages
are a separate Quarto project in `fr/`, with the same file names, rendered into `docs/fr/`.
An FR | EN switch in the navbar (`lang-toggle.html`) opens the same page in the other
language and remembers the visitor's choice.

- When you change an English page, make the same change in its French counterpart in `fr/`
  (for example `teaching.qmd` and `fr/teaching.qmd`).
- The French project copies the shared assets (theme, styles, images, includes,
  `publications.yml`) from the root at each render (`tools/fr_prep.ts`); edit them at the root only.
- Paper titles and citations stay in their original language on the French pages.

## Build

```bash
quarto render
```

A full render builds the English site into `docs/` and then the French site into `docs/fr/`
(`tools/post_render.ts`), and adds hreflang links between the two versions of each page.
Rendering a single page (`quarto render teaching.qmd`) updates only that page; to update
one French page, run `quarto render teaching.qmd` inside `fr/`.

Output is placed in `docs/` and served by GitHub Pages.

## Deploy

Push the `docs/` folder to GitHub. Configure GitHub Pages to serve from `docs/` on the `main` branch.

## License

[MIT License](LICENSE)
