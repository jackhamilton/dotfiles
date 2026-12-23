#!/usr/bin/env sh

case "${CLIPBOARD_STATE:-data}" in
	data) ;;
	*) exit 0 ;;
esac

# A marker keeps command substitution from stripping copied trailing newlines.
original="$(cat && printf '.')" || exit 1
rewritten="$(printf '%s' "$original" |
	sed -zE 's|^([[:space:]]*https?://)(www\.)?x\.com([/?#][^[:space:]]*)?([[:space:]]*\.)$|\1fxtwitter.com\3\4|I')" || exit 1
[ "$rewritten" != "$original" ] || exit 0

# A copied image or other media can also offer a text representation.
types="$(wl-paste --list-types 2>/dev/null)" || exit 0
if printf '%s\n' "$types" | grep -qE '^(image|audio|video)/'; then
	exit 0
fi

printf '%s' "${rewritten%.}" | wl-copy --type text/plain
