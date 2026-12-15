# Aidan Feldman API

This is a static site built with [Middleman](https://middlemanapp.com/).

## To run locally

1. Install Ruby.
1. Install dependencies.

   ```bash
   bundle install
   ```

1. Start the server.

   ```bash
   bundle exec middleman
   ```

1. Open http://localhost:4567.

## Checking broken links

```sh
bundle exec middleman build
htmlproofer ./build
```

## Checking tenses

1. [Install uv.](https://docs.astral.sh/uv/getting-started/installation/)
1. Install dependencies.

   ```sh
   uv sync
   ```

1. Install the [spaCy model](https://spacy.io/usage/models/).

   ```sh
   uv run python -m spacy download en_core_web_sm
   ```

1. Run

   ```sh
   uv run pytest
   ```

## Compact resume

[`/resume/compact/`](http://localhost:4567/resume/compact/) is a shorter version of the resume, built from the same data and partials. Pages with `compact_resume: true` in their front matter leave out the details.

## Customizing for specific roles

1. Add `"skip": true` to roles in [`data/resume.json`](data/resume.json) that should be hidden. This hides them from both resumes.
1. Start the server, and open the full or compact resume in Chrome.
1. Print to PDF.
1. Discard the change.

## See also

https://github.com/danfang/me-api
