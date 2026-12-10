# Catalog site

Renders the applications in [`../applications`](../applications) into a static HTML catalog in
`../public/` (ignored by git), ready to publish with GitHub Pages.

## Building

Ruby is set in the repository's `mise.toml` so you can run the following anywhere in the repository:

```bash
mise run site:build   # render to public/
mise run site:serve   # render, then preview at http://127.0.0.1:8000/
```

Or from this directory (with flags etc.):

```bash
bundle install
bundle exec bin/build [--output DIR]
bundle exec bin/serve [--port PORT]
```
