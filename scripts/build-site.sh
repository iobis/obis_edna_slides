#!/usr/bin/env bash
# Builds the whole website into _site/:
#   - the current checkout (main) renders to the site root
#   - each workshop branch below renders into its own subfolder, so its decks
#     stay exactly as they were on that branch while main keeps changing.
# Used by .github/workflows/deploy.yml, and can be run locally to test:
#   bash scripts/build-site.sh
set -euo pipefail

# workshop branch            folder on the website
WORKSHOPS="
invemar-training           invemar-2026
doos_accelerator_sep2026   doos-2026
"

cd "$(git rev-parse --show-toplevel)"

quarto render

echo "$WORKSHOPS" | while read -r branch folder; do
  [ -z "$branch" ] && continue
  echo "--- Rendering branch $branch into _site/$folder"
  git fetch --quiet origin "$branch"
  worktree="$(mktemp -d)"
  git worktree add --quiet --detach "$worktree" "origin/$branch"
  (cd "$worktree" && quarto render)
  rm -rf "_site/$folder"
  cp -r "$worktree/_site" "_site/$folder"
  git worktree remove --force "$worktree"
  # Point the navbar (logo, Slide Home, DwC/DNA Training) at the live main site
  # rather than the archived copies of those pages.
  sed -i -E 's#<a class="(navbar-brand|nav-link[^"]*)" href="(\./)?([^":/]+\.html)"#<a class="\1" href="../\3"#g' \
    "_site/$folder"/*.html
  # Same for the "Return to Home" link in each deck's footer: go to the main
  # slides home, not this workshop's archived copy of it.
  sed -i -E 's#<a href="(\./)?index\.html">([^<]*Return to Home)#<a href="../index.html">\2#g' \
    "_site/$folder"/*.html
done
