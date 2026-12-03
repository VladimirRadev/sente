#!/usr/bin/env bash
# Scripted demo: a full 9x9 game between the two keys (tavern = Black,
# tavern-b = White) with a capture, two passes, a dead stone marked and the
# score agreed; then a game left in progress, an open challenge, and puzzles.
set -euo pipefail
. "$(dirname "$0")/lib.sh"

call tavern OpenChallenge 9 13 black 72
G=$(grep -o '[0-9]*' <<<"$RET" | head -1)
call tavern-b AcceptChallenge "$G"

moves=(E1 F1 E2 F2 E3 F3 E4 F4 E5 F5 E6 F6 E7 F7 E8 F8 E9 F9 C5 D7 D6 D8 C7 C8 D9 C9 B8 B9 A9 B3 pass pass)
i=0
for m in "${moves[@]}"; do
  key=tavern; [ $((i % 2)) = 1 ] && key=tavern-b
  call "$key" Play "$G" "$m"
  i=$((i + 1))
done
call tavern ToggleDead "$G" B3
# Marks revision: 1 on entering scoring, 2 after the one ToggleDead.
call tavern AcceptScore "$G" 2
call tavern-b AcceptScore "$G" 2

# A second game, left in progress for the live-games list.
call tavern-b OpenChallenge 9 13 white 72
G2=$(grep -o '[0-9]*' <<<"$RET" | head -1)
call tavern AcceptChallenge "$G2"
for m in D5 F4 C3; do
  key=tavern; [ "$m" = F4 ] && key=tavern-b
  call "$key" Play "$G2" "$m"
done

# An open 13x13 challenge, and two puzzles solved by tavern-b.
call tavern OpenChallenge 13 13 black 168
call tavern-b SolvePuzzle 1 E4
for m in F4 H5 G3 J4 H2 J2; do call tavern-b SolvePuzzle 3 "$m"; done
call tavern SolvePuzzle 4 B1
echo "Games: $G (finished) and $G2 (in progress). Realm: $REALM"
