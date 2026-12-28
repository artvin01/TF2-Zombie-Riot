#!/bin/bash
cp -r docs/* gh-pages/
for i in gh-pages/static/js/*.js; do
    [ -f "$i" ] || break
    echo "Minifying $i"
    .venv/bin/python -m rjsmin <$i >$i.min
    mv $i.min $i
done
.venv/bin/python main.py