#!/usr/bin/env bash
# Build _site/ from every course folder: slides, converted Markdown, and a shared menu.
set -euo pipefail
shopt -s nullglob

out=_site
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

rm -rf "$out"
mkdir -p "$out"
touch "$out/.nojekyll"

esc() { sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g'; }

md_title() {
	local title
	title=$(grep -m1 '^# ' "$1" | sed -e 's/^# //' -e 's/`//g') || true
	printf '%s' "${title:-$(basename "$1" .md)}" | esc
}

slides_title() {
	local title
	title=$(sed -n 's|.*<title>\(.*\)</title>.*|\1|p' "$1" | head -1) || true
	printf '%s' "${title:-$(basename "$(dirname "$1")")}" | esc
}

courses=()
for dir in */; do
	dir=${dir%/}
	[[ $dir == "$out" ]] && continue
	if [[ -f $dir/slides.html ]] || compgen -G "$dir/*.md" >/dev/null; then
		courses+=("$dir")
	fi
done

# $1 is the href prefix: "" from the index, "../" from a course page.
menu() {
	local prefix=$1 dir file
	printf '<p><a href="%sindex.html">All notes</a></p>\n' "$prefix"
	for dir in "${courses[@]}"; do
		printf '<div><strong>%s</strong><ul>\n' "$dir"
		if [[ -f $dir/slides.html ]]; then
			printf '<li><a href="%s%s/slides.html">Slides: %s</a></li>\n' \
				"$prefix" "$dir" "$(slides_title "$dir/slides.html")"
		fi
		for file in "$dir"/*.md; do
			printf '<li><a href="%s%s/%s.html">%s</a></li>\n' \
				"$prefix" "$dir" "$(basename "$file" .md)" "$(md_title "$file")"
		done
		printf '</ul></div>\n'
	done
}

{
	printf '<details class="site-menu"><summary>Menu</summary>\n'
	menu "../"
	printf '</details>\n'
} >"$tmp/menu.html"

# The decks' keydown handlers preventDefault() on Enter, so the link stops keydown from reaching them.
back='<style>@media print{.site-back{display:none}}body.black .site-back{display:none}</style><a class="site-back" href="../index.html" onkeydown="event.stopPropagation()" style="position:fixed;top:6px;left:8px;font:12px sans-serif;opacity:.4;z-index:10">Menu</a>'

for dir in "${courses[@]}"; do
	mkdir -p "$out/$dir"
	for asset in "$dir"/*.{svg,png,jpg}; do
		cp "$asset" "$out/$dir/"
	done
	if [[ -f $dir/slides.html ]]; then
		# Only HTML is published, so the slides must not point at the Markdown handout.
		sed -e 's/Take-home: handout\.md/Take-home: handout.html/' \
			-e "s|<body>|<body>$back|" \
			"$dir/slides.html" >"$out/$dir/slides.html"
	fi
	for file in "$dir"/*.md; do
		name=$(basename "$file" .md)
		pandoc "$file" --standalone --toc --embed-resources \
			--lua-filter=site/links.lua --css=site/menu.css \
			--include-before-body="$tmp/menu.html" --include-after-body=site/mermaid.html \
			--metadata pagetitle="$(md_title "$file")" -o "$out/$dir/$name.html"
	done
done

{
	printf '<!doctype html><html lang="en"><meta charset="utf-8">'
	printf '<meta name="viewport" content="width=device-width, initial-scale=1">'
	printf '<title>Notes</title><style>body{max-width:40em;margin:2em auto;padding:0 1em;font-family:system-ui,sans-serif}\n'
	cat site/menu.css
	printf '</style><h1>Notes</h1><div class="site-menu">\n'
	menu ""
	printf '</div>\n'
} >"$out/index.html"
