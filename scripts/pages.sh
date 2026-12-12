#!/bin/bash
cd "$HOME/kurs-web" || exit 1
cp /var/www/html/{index.html,style.css,app.js,data.json} . || exit 1
git add index.html style.css app.js data.json
git diff --cached --quiet || git commit -qm "update data"
git push -q origin main
