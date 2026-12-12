# Constellation Center website

Source for the Constellation Center website: a Jekyll site with three pages (Home, Papers, People),
built and deployed to GitHub Pages by `.github/workflows/pages.yml`.

## Working locally

    bundle install
    bundle exec jekyll serve      # http://127.0.0.1:4000
    bundle exec rake test         # build, then run the checks in test/

## Updating content

- **Papers:** edit `_bibliography/papers.bib`. A PDF at `papers/<bibkey>.pdf` gets a "pdf" link automatically.
- **People:** edit `_data/people.yml`. Photos go in `assets/img/people/`. Anyone without a `photo` shows initials.
- **Home page copy:** edit `index.html`.

Never commit PDFs at the repo root. `.gitignore` blocks `/*.pdf`.
