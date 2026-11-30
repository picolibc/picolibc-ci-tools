#!/bin/bash
#
# Check source tarballs against the SHA-512 digests crosstool-ng
# carries in packages/<package>/<version>/chksum.
#
# usage: verify_sources.sh <crosstool-ng packages dir> <file>...
#
# Prints "ok", "bad" or "unknown" and the file name for each file.
# Exits non-zero unless every file is ok.

packages="$1"
shift

status=0
for file in "$@"; do
	name=$(basename "$file")
	want=$(cat "$packages"/*/*/chksum | awk -v name="$name" '$1 == "sha512" && $2 == name { print $3; exit }')
	if [ -z "$want" ]; then
		echo "unknown $name"
		status=1
	elif [ "$(sha512sum < "$file" | awk '{ print $1 }')" = "$want" ]; then
		echo "ok $name"
	else
		echo "bad $name"
		status=1
	fi
done
exit $status
