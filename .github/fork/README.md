# How this fork stays up to date

`.github/workflows/nightly.yml` runs every night, and on every push to `main`:

1. Merges `netbymatt/ws4kp` into `main`. Edits made in this fork are kept. If both sides changed the same
   lines, upstream's version of that file wins and the merge commit lists it.
2. Builds the static site with the tracks from `netbymatt/ws4kp-music`.
3. Publishes the site, with its `CNAME`, to `gh-pages`.
4. Rebuilds the `nova` branch as `main` plus the files in `nova/`.

Nothing is pushed if the build fails. The next night tries again.

| To change | Edit |
|---|---|
| The domain | `SITE_DOMAIN` in `nightly.yml` |
| Which albums are left out | `seasonal` in `add-music.sh` |
| What differs on `nova` | The files in `nova/`, at the path they replace. Commits made directly on `nova` are overwritten. |

`.github/workflows` never takes upstream's changes. GitHub doesn't let a workflow push changes to workflow files.
