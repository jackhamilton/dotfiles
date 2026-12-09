#!/usr/bin/env sh

types="$(wl-paste --list-types 2>/dev/null)" || exit 0
cat >/dev/null

plain_type=
has_image=false
while IFS= read -r mime; do
	case "$mime" in
		image/*)
			has_image=true
			;;
		text/plain|text/plain\;charset=*)
			[ -n "$plain_type" ] || plain_type="$mime"
			;;
	esac
done <<EOF
$types
EOF

[ "$has_image" = false ] || exit 0
[ -n "$plain_type" ] || exit 0

orig="$(wl-paste --no-newline --type "$plain_type" 2>/dev/null)" || exit 0
[ -n "$orig" ] || exit 0

new="$(printf '%s' "$orig" | sed 's#x\.com#fxtwitter.com#g')"

printf '%s' "$new" | cliphist store

if [ "$new" != "$orig" ]; then
	printf '%s' "$new" | wl-copy --type text/plain
fi
