# Shared settings for deploy.sh and demo.sh. Default target: the Onyx testnet.
# Local chain: REMOTE=127.0.0.1:26657 CHAINID=dev
K="$HOME/.config/hackathons/gno"
NS=$(cat "$K/address.txt")
REMOTE="${REMOTE:-https://rpc.onyx.testnets.gno.land:443}"
CHAINID="${CHAINID:-onyx-1}"
REALM="gno.land/r/$NS/sente/v1"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LOG="${LOG:-/dev/null}" # tab-separated record of every transaction

# tx <key> <label> <gnokey maketx args...>: signs with key "tavern" or "tavern-b".
tx() {
  local key=$1 label=$2; shift 2
  local pw="$K/password.txt"; [ "$key" = tavern-b ] && pw="$K/password-b.txt"
  local out try
  for try in 1 2 3 4 5; do # a sequence read before the last block settled fails signature checks: retry
    out=$(gnokey maketx "$@" -chainid "$CHAINID" -remote "$REMOTE" -home "$K/keybase" \
          -insecure-password-stdin "$key" < "$pw" 2>&1) && break
    grep -q 'signature verification failed' <<<"$out" || { echo "FAILED $label: $out" >&2; return 1; }
    [ "$try" = 5 ] && { echo "FAILED $label after retries: $out" >&2; return 1; }
    sleep 3
  done
  local gas delta ret hash # a field missing from the output must not end the run (set -e)
  printf '%s\n' "$out" >> "${RAWLOG:-/dev/null}"
  gas=$(grep -o 'GAS USED: *[0-9]*' <<<"$out" | grep -o '[0-9]*$' || true)
  delta=$(grep -o 'STORAGE DELTA: *-\?[0-9]*' <<<"$out" | grep -o '\-\?[0-9]*$' || true)
  hash=$(grep -o 'TX HASH: *[^ ]*' <<<"$out" | awk '{print $3}' || true)
  ret=$(grep -m1 '^(' <<<"$out" || true)
  printf '%s\t%s\t%s\t%s\t%s\n' "$label" "$key" "$gas" "$delta" "$hash" >> "$LOG"
  printf '%-34s gas %10s  storage %6s B  %s\n' "$label" "$gas" "$delta" "$ret"
  RET="$ret"
}

# call <key> <func> [args...]
call() {
  local key=$1 fn=$2; shift 2
  local a=() label="$fn"
  for x in "$@"; do a+=(-args "$x"); label="$label $x"; done
  tx "$key" "$label" call -pkgpath "$REALM" -func "$fn" "${a[@]}" -gas-fee 60000ugnot -gas-wanted 30000000
}
