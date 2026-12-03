#!/usr/bin/env bash
# Deploy the two packages and the realm, in dependency order.
set -euo pipefail
. "$(dirname "$0")/lib.sh"
PKGS=("goban gno.land/p/$NS/goban/v0 40000000" "gobansvg gno.land/p/$NS/gobansvg/v0 40000000" "sente $REALM 200000000")
# Deployed code is immutable: stop before the first transaction if any path is taken.
for p in "${PKGS[@]}"; do
  set -- $p
  if gnokey query vm/qfile -data "$2" -remote "$REMOTE" 2>/dev/null | grep -q 'gnomod.toml'; then
    echo "ERROR: $2 already exists on $REMOTE; deployed code cannot change. Bump the version in the path." >&2
    exit 1
  fi
done
for p in "${PKGS[@]}"; do
  set -- $p # <dir> <pkgpath> <gas-wanted>
  tx tavern "addpkg $2" addpkg -pkgpath "$2" -pkgdir "$ROOT/$1" \
    -gas-fee "$(( $3 / 500 ))ugnot" -gas-wanted "$3" -max-deposit 20000000ugnot
done
echo "Realm: $REALM"
