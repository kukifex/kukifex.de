#!/bin/sh
# Setzt kukifex.de zusammen: Startseite + alle Apps mit dem Thema kukifex-app. Laeuft auf GitHub (.github/workflows/seite.yml).
set -eu
ZIEL=_site; KONTO=kukifex
rm -rf "$ZIEL"
git clone -q --depth 1 "https://github.com/$KONTO/$KONTO.github.io.git" "$ZIEL"
rm -rf "$ZIEL/.git"
gh api "users/$KONTO/repos?per_page=100" --paginate --jq '.[] | select(.fork | not) | select(.has_pages) | select(.topics | index("kukifex-app")) | .name' > apps.txt
[ -s apps.txt ] || { echo "Keine App gefunden, alte Fassung bleibt online."; exit 1; }
while read -r app; do
    git clone -q --depth 1 "https://github.com/$KONTO/$app.git" "$ZIEL/$app"
    rm -rf "$ZIEL/$app/.git" "$ZIEL/$app/.github"
    if grep -qx "$app" umleiten.txt; then
        sed "s/@APP@/$app/g" umleitung.html > "$ZIEL/$app/index.html"; rm -f "$ZIEL/$app/sw.js"; echo "$app: Umleitung auf die alte Adresse"
    else echo "$app: Kopie"; fi
done < apps.txt
du -sh "$ZIEL"
