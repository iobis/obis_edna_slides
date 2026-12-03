#!/usr/bin/env bash
# The slides are now published via the OBIS manual site, at manual.obis.org/slides/
# (built there by iobis/manual's scripts/add-slides.sh). This repo's own GitHub
# Pages site, iobis.github.io/obis_edna_slides/, now only redirects there.
#
# Run by hand, once, after scripts/build-site.sh. The set of old URLs is fixed
# (nothing new is published at the old address), so the output is committed and
# .github/workflows/deploy.yml only publishes it. There is no need to re-run this.
#
# For every page in _site/ it writes a page at the same path in
# _old-site-redirects/ that sends the visitor to the same page on the manual
# site, keeping any #/slide-number. A 404.html catches every other old link
# (PDFs, images, pages since removed). The leading _ stops Quarto from
# rendering or copying the folder.
set -euo pipefail

NEW_BASE="${NEW_BASE:-https://manual.obis.org/slides}"
OLD_PREFIX="${OLD_PREFIX:-/obis_edna_slides}"   # path of the old site on iobis.github.io

cd "$(git rev-parse --show-toplevel)"
[ -d _site ] || { echo "_site/ not found: run scripts/build-site.sh first." >&2; exit 1; }
OUT=_old-site-redirects
rm -rf "$OUT"
mkdir -p "$OUT"

write_redirect() {  # $1 = output file, $2 = target URL
  cat > "$1" <<EOF
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>These slides have moved</title>
<link rel="canonical" href="$2">
<meta name="robots" content="noindex">
<meta http-equiv="refresh" content="0; url=$2">
<script>location.replace("$2" + location.search + location.hash);</script>
</head>
<body>
<p>These slides have moved to <a href="$2">$2</a>.</p>
</body>
</html>
EOF
}

count=0
while IFS= read -r -d '' f; do
  rel="${f#_site/}"
  target="$NEW_BASE/$rel"
  # .../index.html -> .../ so the address bar shows the folder
  case "$rel" in index.html|*/index.html) target="${target%index.html}" ;; esac
  mkdir -p "$OUT/$(dirname "$rel")"
  write_redirect "$OUT/$rel" "$target"
  count=$((count + 1))
done < <(find _site -name '*.html' -print0)

# Any other old URL: same path on the new site.
cat > "$OUT/404.html" <<EOF
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>These slides have moved</title>
<meta name="robots" content="noindex">
<script>
  var path = location.pathname.replace(/^${OLD_PREFIX//\//\\/}\/?/, "");
  location.replace("$NEW_BASE/" + path + location.search + location.hash);
</script>
</head>
<body>
<p>These slides have moved to <a href="$NEW_BASE/">$NEW_BASE/</a>.</p>
</body>
</html>
EOF

echo "--- Wrote $count redirect pages and a 404.html to $OUT/ (-> $NEW_BASE/)"
