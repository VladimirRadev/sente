# Sente

**The board game Go (baduk, weiqi), played on gno.land.** Sente is a Go club that lives in one Gno realm. Players
open challenges, play correspondence games in which the realm enforces every rule, agree on the score, and climb an
Elo ladder. Capture puzzles let one person play alone: the realm answers each move in the same transaction. There is
no separate web app. Every page, including the SVG board, is drawn by the realm and shown by gnoweb.

Demo video (2:27): <https://youtu.be/dDqjWF_n8Wc>

**Live on the gno.land Onyx testnet** (chain id `onyx-1`):

- Club home: <https://onyx.testnets.gno.land/r/g1uz2yjct5mm4p2tjq2pckn48h59lr5m28anmfer/sente/v1>
- A finished game, scored on chain: [game 1](https://onyx.testnets.gno.land/r/g1uz2yjct5mm4p2tjq2pckn48h59lr5m28anmfer/sente/v1:game/1)
  and its [SGF record](https://onyx.testnets.gno.land/r/g1uz2yjct5mm4p2tjq2pckn48h59lr5m28anmfer/sente/v1:game/1/sgf)
- [Puzzles](https://onyx.testnets.gno.land/r/g1uz2yjct5mm4p2tjq2pckn48h59lr5m28anmfer/sente/v1:puzzles) ·
  [Ladder](https://onyx.testnets.gno.land/r/g1uz2yjct5mm4p2tjq2pckn48h59lr5m28anmfer/sente/v1:ladder) ·
  [Rules](https://onyx.testnets.gno.land/r/g1uz2yjct5mm4p2tjq2pckn48h59lr5m28anmfer/sente/v1:about)
- Packages: [goban/v0](https://onyx.testnets.gno.land/p/g1uz2yjct5mm4p2tjq2pckn48h59lr5m28anmfer/goban/v0) ·
  [gobansvg/v0](https://onyx.testnets.gno.land/p/g1uz2yjct5mm4p2tjq2pckn48h59lr5m28anmfer/gobansvg/v0)

## Realm and package paths

| Path | Kind | What it is |
|---|---|---|
| `gno.land/p/g1uz2yjct5mm4p2tjq2pckn48h59lr5m28anmfer/goban/v0` | package | The rules engine: board, captures, suicide ban, simple ko, passes, area scoring, vertex notation, SGF. No state of its own, so any realm can import it. |
| `gno.land/p/g1uz2yjct5mm4p2tjq2pckn48h59lr5m28anmfer/gobansvg/v0` | package | Draws any board as an SVG image (grid, star points, coordinates, last move, dead stones, territory). |
| `gno.land/r/g1uz2yjct5mm4p2tjq2pckn48h59lr5m28anmfer/sente/v1` | realm | The club: challenges, games, the scoring phase, move clocks, the ladder, puzzles and every page. |

## How to play on gnoweb

Reading needs nothing: open the realm page in a browser. Every action is a transaction. The pages carry forms and
links for each one; gnoweb turns them into a signing request for a GnoConnect wallet (such as Adena) or into a ready
`gnokey maketx call` command.

1. **Open a challenge** on the Challenges page: board size 9, 13 or 19, komi in half points (13 = 6.5), your colour,
   and hours per move (1 to 720).
2. **Accept a challenge** from the home page or the game page. Accepting your own challenge starts a practice game in
   which you play both colours (no clock, unrated).
3. **Play** with the move form (`D4`, or `pass`). On 9x9 boards every empty point is also a one-click link.
4. **Two passes in a row start scoring.** Mark dead groups (one stone marks its whole group, a second call unmarks
   it), then both players accept. Each acceptance names the marks revision shown on the page, so a mark placed after
   you looked makes your acceptance fail instead of counting.
5. **Read the result** on the game page, and copy the game record from its SGF page into any Go program (Sabaki,
   KaTrain, OGS).
6. **Puzzles:** open a puzzle and send a move. The realm replies at once and tells you whether the attempt is solved,
   still open, or refuted. Your board is at `puzzle/<id>/<your address>`.

The same move with `gnokey` (about 8 million gas per move):

```sh
gnokey maketx call -pkgpath gno.land/r/g1uz2yjct5mm4p2tjq2pckn48h59lr5m28anmfer/sente/v1 \
  -func Play -args 1 -args D4 -gas-fee 60000ugnot -gas-wanted 30000000 \
  -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443 <your key>
```

## Rules

- **Captures:** a group with no liberties is removed.
- **Suicide** is not allowed: a move that leaves its own group without liberties and captures nothing is refused.
- **Ko:** simple ko. A single stone may not be retaken at once. Positional superko would mean storing every past
  position on chain.
- **Scoring:** area scoring: stones on the board plus empty points surrounded by one colour, with komi for White.
  The SGF records this as `RU[Chinese]`.
- **End of the game:** two passes start the scoring phase. Any new mark clears both acceptances. Either player may
  resume play instead while the scoring window is open; the resumer's opponent then moves first (a resume on your own
  turn is recorded as your pass), and two new passes are needed to stop again. So a player can always capture dead
  stones that the other side refuses to accept.
- **Clock:** every move must come within the game's hours per move, measured in block time; after that the opponent
  may claim the game. Scoring gets one window of the same length from the second pass, and marking does not extend
  it. When the window closes, only the dead marks both players accepted count (if there are none, the board counts as
  it stands), and either player may finalise.
- **Length:** a game stops at 1,000 moves (passes included). It goes to scoring and play cannot resume.
- **Ladder:** Elo with K = 32 in integer arithmetic, everyone starts at 1500. Practice games and games lost on time
  before both sides moved are unrated.

## For other realms

- `PlayerCount()`, `PlayerAt(i)` and `PlayerStats(address)` read the ladder, so a later realm can import ratings.
- The curator (the deploying address) can call `SetNotice` to show a notice on every page, and `SetRetired(true)` to
  refuse new games while running games finish. This is how players would be pointed to a later version.

## Development

The code targets gno v1.8.1-rc.1, the version Onyx runs.

```sh
# tests (GNOROOT points at the gno source of the same tag)
GNOROOT=~/.gno/src/gno-v1.8.1-rc.1 gno test ./...

# local chain with gnoweb on http://127.0.0.1:8888 (start it outside this folder so it does not preload the code)
gnodev local -root ~/.gno/src/gno-v1.8.1-rc.1 -no-watch -add-account <address>=100000000000ugnot

# deploy the two packages and the realm, then play the scripted demo game
REMOTE=127.0.0.1:26657 CHAINID=dev ./scripts/deploy.sh
REMOTE=127.0.0.1:26657 CHAINID=dev ./scripts/demo.sh
```

Without `REMOTE` and `CHAINID` the scripts target Onyx. They sign with the keys in `~/.config/hackathons/gno/`
(`tavern`, and `tavern-b` for the second demo player). Deployed code cannot change, so `deploy.sh` stops before its
first transaction when any of the three paths already exists; a fix then needs a new version in the path.

## License

MIT, see [LICENSE](LICENSE). Code deployed on gno.land is also published under the network's own licence terms, as
stated in the gnoweb page footer.
