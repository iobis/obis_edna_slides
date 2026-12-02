# OBIS Training Slides

This repo contains reusable slide decks for OBIS training, including the following topics: Darwin Core, DNA-derived data, quality control, publishing with the IPT, and accessing OBIS data. The decks are written in Markdown, built with [Quarto](https://quarto.org/) and reveal.js, and published with GitHub Pages.

**View the slides:** <https://iobis.github.io/obis_edna_slides/>

Licensed [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/): you can reuse and adapt the slides if you credit OBIS.

---

## Using the slides

### Presenting from the website

Open the site, pick a topic (Darwin Core or DNA data) or a past training, and click a deck. It opens as a full-screen presentation in the browser.

Useful keyboard shortcuts while presenting:

| Key | What it does |
| --- | --- |
| `→` / `Space` | Next slide |
| `←` | Previous slide |
| `F` | Full screen |
| `S` | Speaker view, with the speaker notes and a timer |
| `O` or `Esc` | Overview of all slides |
| `B` | Chalkboard |
| `C` | Draw on the current slide |
| `M` | Menu |

### Saving a deck as PDF

Add `?print-pdf` to the end of a deck's URL, open it in Chrome or Edge, and print to PDF (landscape, no margins, with background graphics turned on).

---

## How the repo works

### Slides are building blocks, decks combine them

Each slide, or short group of slides, is its own file in [`slides/`](slides/). File names start with an underscore and a number (for example `_01-what-is-obis.qmd`). The underscore tells Quarto not to render the file by itself.

A **deck** is an `index-*.qmd` file in the repo root. It holds the title information and a list of the slides to show, in order, for example:

```markdown
---
title: "Types of DNA-derived data"
subtitle: "DNA Data and Darwin Core: The DNA Derived Data Extension"
author: "Elizabeth Lawrence, Emilie Boulanger, Saara Suominen"
date: 2026-07-22
---

{{< include slides/_06-five-data-categories.qmd >}}

{{< include slides/_32-edna-data-landscape.qmd >}}

{{< include slides/_04-data-standard.qmd >}}
```

Because decks only point to slides, one slide can appear in many decks. A fix to a slide file shows up in every deck that uses it on `main`.

Speaker notes go in a `::: {.notes}` block inside the slide file.

### Repo layout

| Path | What it is |
| --- | --- |
| `index.qmd` | Home page of the website: links to the topic pages and to past trainings |
| `index-dwc.qmd`, `index-dna.qmd` | Topic pages listing the Darwin Core and DNA decks |
| `index-*.qmd` (others) | The decks themselves, and landing pages for individual trainings |
| `slides/` | The slide files that decks include |
| `slides/new/` | Reworked or newer versions of some slides |
| `slides/pdf_slides/` | Decks made outside Quarto, kept as PDFs |
| `assets/` | Images, logos and other files used by the slides |
| `_quarto.yml` | Site settings: navbar, reveal.js options, footer, theme |
| `_metadata.yml` | Settings shared by all pages |
| `_variables.yml` | Cached OBIS statistics (record counts and so on) used in slides. Do not edit by hand |
| `obis_theme.scss`, `custom.css` | Colours, fonts and layout |
| `scripts/build-site.sh` | Builds `main` and every workshop branch into one site |
| `scripts/fetch-obis-stats.R` | Refreshes the OBIS statistics in `_variables.yml` |
| `.github/workflows/deploy.yml` | Builds and publishes the site to GitHub Pages |

### Previewing locally

Install [Quarto](https://quarto.org/docs/get-started/), then from the repo root:

```bash
quarto preview                            # the whole site, reloads on save
quarto preview index-dna-extension.qmd    # one deck
```

The rendered site goes in `_site/`, which is not committed.

### OBIS statistics in slides

Numbers such as the count of OBIS records come from `_variables.yml` and are written into slides like this:

```markdown
{{< var obis.records_round >}}
```

Rendering never contacts the OBIS API. To update the numbers, run the script by hand (needs R with the `httr2` and `yaml` packages) and commit the change to `_variables.yml`:

```bash
Rscript scripts/fetch-obis-stats.R --check   # show what would change
Rscript scripts/fetch-obis-stats.R           # update _variables.yml
```

### How the site is published

Pushing to `main` runs the **Deploy Quarto Reveal.js Slides** workflow. It runs [`scripts/build-site.sh`](scripts/build-site.sh), which:

1. renders `main` to the root of the website;
2. renders each workshop branch listed in the script into its own folder (for example `invemar-training` goes to `/invemar-2026/`);
3. points the navbar on the workshop pages back to the live home page.

The workflow then publishes the result to the `gh-pages` branch, which GitHub Pages serves.

Pushing to a workshop branch does **not** start the workflow. To publish a change made on a workshop branch, open the [Actions tab](https://github.com/iobis/obis_edna_slides/actions), choose **Deploy Quarto Reveal.js Slides**, and click **Run workflow** on `main`.

To check the full build on your own computer before pushing (needs Git Bash on Windows):

```bash
bash scripts/build-site.sh
```

---

## Branches: `main` and workshop branches

- **`main`** holds the current, maintained version of every slide and deck. Improvements to the shared material go here.
- **Workshop branches** (for example `invemar-training`, `doos_accelerator_sep2026`) hold the decks for one training, as they were delivered. Each is published in its own folder on the website and doesn't change when `main` changes.

Use a workshop branch when you prepare slides for a specific event: you can adapt slides freely without changing them for everyone else, and participants keep a stable link afterwards.

| Branch | Published at |
| --- | --- |
| `main` | <https://iobis.github.io/obis_edna_slides/> |
| `invemar-training` | <https://iobis.github.io/obis_edna_slides/invemar-2026/> |
| `doos_accelerator_sep2026` | <https://iobis.github.io/obis_edna_slides/doos-2026/> |

---

## Creating a slide deck for a new training

The example below sets up a training called "Example Workshop", held in March 2027. Replace the names with your own.

### 1. Create a branch from `main`

```bash
git checkout main
git pull
git checkout -b example-workshop-mar2027
```

Use a short name with the event and date, so it's clear which training the branch belongs to.

### 2. Add a landing page for the training

Create `index-example-workshop.qmd` in the repo root. This page lists the decks for the training. Copy [`index-invemar.qmd`](index-invemar.qmd) as a starting point:

```markdown
---
title: "Example Workshop"
subtitle: "1-5 March, 2027"
format:
  html:
    theme: [obis_theme.scss]
    css: [custom.css]
---

## Slide Decks

1. [FAIR Data & Biodiversity Standards](index-fair-data.qmd)
2. [Darwin Core and DNA-Derived Data](index-dna-extension.qmd)
3. [Publishing & IPT](index-publishing-example.qmd)
```

### 3. Build the decks

- **Use an existing deck as is:** link to it from the landing page.
- **Change a deck:** edit its `index-*.qmd` file to add, remove or reorder the `{{< include >}}` lines.
- **Make a new deck:** create a new `index-*.qmd` file with a title block and the slides you want to include.
- **Change a slide:** edit the file in `slides/`. Since this is your workshop branch, the change only affects this training. If the improvement is useful for everyone, also make a suggestion to include it on `main`.
- **Add a new slide:** create a new numbered file in `slides/`, for example `slides/_63-my-new-slide.qmd`, and include it in a deck. Put images in `assets/`.

Preview as you go with `quarto preview`.

### 4. Push the branch

```bash
git add .
git commit -m "Add slides for Example Workshop"
git push -u origin example-workshop-mar2027
```

### 5. Add the branch to the website (on `main`)

The build script on `main` decides which branches are published, so this step is a change to `main`:

```bash
git checkout main
git pull
```

1. In [`scripts/build-site.sh`](scripts/build-site.sh), add a line to `WORKSHOPS` with the branch name and the folder it should be published in, e.g.:

   ```bash
   WORKSHOPS="
   invemar-training           invemar-2026
   doos_accelerator_sep2026   doos-2026
   example-workshop-mar2027   example-workshop-2027
   "
   ```

2. In [`index.qmd`](index.qmd), add the training under **Trainings Delivered**, linking to the folder and the landing page:

   ```markdown
   ### 2027

   - [March Example Workshop](example-workshop-2027/index-example-workshop.html)
   ```

3. Commit and push to `main`. The workflow runs and the training goes live at
   `https://iobis.github.io/obis_edna_slides/example-workshop-2027/index-example-workshop.html`.

### 6. Updating the training later

Commit and push changes to the workshop branch, then run the workflow by hand from the Actions tab (see [How the site is published](#how-the-site-is-published)).

### Tips

- Link `.qmd` files from your landing page (`index-fair-data.qmd`). Quarto turns them into the right `.html` links when it renders.
- PDF decks in `slides/pdf_slides/` are linked through GitHub, for example `https://github.com/iobis/obis_edna_slides/blob/<branch>/slides/pdf_slides/<file>.pdf`.
- Keep the folder name in `build-site.sh` the same once the training is shared, or the links participants have will stop working.
- After the training, leave the branch in place. Deleting it, or removing it from `build-site.sh`, takes its pages off the website.
