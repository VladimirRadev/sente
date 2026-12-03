#!/usr/bin/env bash
# Deploy the two packages and the realm, in dependency order.
set -euo pipefail
. "$(dirname "$0")/lib.sh"
addpkg() { # <dir> <pkgpath> <gas-wanted>; skips a package already on chain (packages are immutable)
  if gnokey query vm/qfile -data "$2" -remote "$REMOTE" 2>/dev/null | grep -q 'gnomod.toml'; then
    echo "already deployed: $2"; return 0
  fi
  tx tavern "addpkg $2" addpkg -pkgpath "$2" -pkgdir "$ROOT/$1" \
    -gas-fee "$(( $3 / 500 ))ugnot" -gas-wanted "$3" -max-deposit 20000000ugnot
}
addpkg goban "gno.land/p/$NS/goban/v0" 40000000
addpkg gobansvg "gno.land/p/$NS/gobansvg/v0" 40000000
addpkg sente "$REALM" 150000000
echo "Realm: $REALM"
