#!/usr/bin/env bash
# Probe (slice 5): where is the large_arena pillar sheet, and what is below it?
# Predicted r1 transform from its vaults (template (2,5,33)/(2,5,36) -> world
# (755,40,-13)/(758,40,-13)): world = (722 + tz, 35 + ty, -11 - tx), so the
# template y=0 orange sheet lands at world y=35 over x 722..769, z -41..-11.
set -uo pipefail
CLONE=${CLONE:-/home/adlf/Desktop/all_the_mods_10_rust_rewrite}
EVIDENCE=${EVIDENCE:-$CLONE/ports/_shared/evidence/mns/repin-11cd443}
CTL=${CTL:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-ctl}
GAME=${GAME:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-client}
RES=${RES:-/home/adlf/.cache/horizon-e2e/root/data/horizon-launcher/versions/nightly-2026-12-06-11cd443/.local/horizon-client/26.3}
LEG=probe-pillar
SOCK=${SOCK:-${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}/mns-$LEG.sock}
mkdir -p "$EVIDENCE" "$(dirname "$SOCK")"
LOG=$EVIDENCE/probe-pillar-slice5.log
exec > >(tee "$LOG") 2>&1
SCRATCH=$(mktemp -d "${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}"/mns-$LEG.XXXXXX)
export HORIZON_HOME=$SCRATCH/home HORIZON_LAUNCHER_HOME=$SCRATCH/launcher
export XDG_DATA_HOME=$SCRATCH/data XDG_CONFIG_HOME=$SCRATCH/config HORIZON_NO_AUDIO=1
mkdir -p "$HORIZON_HOME" "$XDG_DATA_HOME" "$XDG_CONFIG_HOME"
cd "$SCRATCH"
rm -f "$SOCK"
ctl() { "$CTL" --socket "$SOCK" "$@"; }
bid() { ctl block "$1" "$2" "$3" 2>/dev/null | grep -oE 'minecraft:[a-z_0-9]+' | head -1 || true; }
finish() { local s=$?; ctl quit >/dev/null 2>&1 || true; sleep 1; rm -rf "$SCRATCH" || true; echo "E2E EXIT:$s"; }
trap finish EXIT
ctl launch --game "$GAME" --headless --resources "$RES" --no-pause >/dev/null
[ -S "$SOCK" ] || { echo "FAIL: no socket"; exit 1; }
echo "release: $(ctl hello | jq -r '.release')"
ctl open ProbePillar 20261105 creative >/dev/null
ctl wait-ready 400 >/dev/null
ctl command "gamerule spawn_mobs false" >/dev/null
ctl tp 768 64 0 >/dev/null
ctl wait 40 >/dev/null
ctl command "forceload add 736 -96 1088 0" >/dev/null
ctl command "forceload add 736 0 1088 96" >/dev/null
ctl command "forceload add 672 -96 736 96" >/dev/null
ctl wait 40 >/dev/null
echo "terrain column at 768,0 before placement (y=70..20 step 5):"
for y in 70 65 60 55 50 45 40 35 34 30 25 20; do echo "  768 $y 0 $(bid 768 $y 0)"; done
echo "place reply: $(ctl command 'place structure mns:large_arena 768 64 0' | jq -r '.chat | join("\n")')"
ctl wait 60 >/dev/null
echo "vault checks (predicted r1 vaults):"
for p in "755 40 -13" "758 40 -13" "755 40 44" "758 40 44"; do read -r x y z <<< "$p"; echo "  $p $(bid $x $y $z)"; done
echo "predicted r1 sheet grid y=35 (x 725..765 step 5, z -40..-15 step 5):"
for x in 725 730 735 740 745 750 755 760 765; do
  row=""
  for z in -40 -35 -30 -25 -20 -15; do row="$row $z:$(bid $x 35 $z)"; done
  echo "  y35 x=$x:$row"
done
echo "sheet columns sample (base y35, above y36, below y34..y28):"
for p in "730 -20" "740 -25" "750 -20" "760 -30" "735 -35" "745 -15" "755 -25" "765 -35"; do
  read -r x z <<< "$p"
  echo "  col $x $z: y37=$(bid $x 37 $z) y36=$(bid $x 36 $z) y35=$(bid $x 35 $z) y34=$(bid $x 34 $z) y33=$(bid $x 33 $z) y32=$(bid $x 32 $z) y31=$(bid $x 31 $z) y30=$(bid $x 30 $z) y29=$(bid $x 29 $z) y28=$(bid $x 28 $z)"
done
echo "find-block chiseled from tp 750 36 -25:"
ctl tp 750 36 -25 >/dev/null; ctl wait 10 >/dev/null
ctl find-block minecraft:chiseled_deepslate 48 | jq -c '{count, nearest: [.nearest[]? | .pos]}' || true
echo "player position after tp underground: $(ctl state 2>/dev/null | head -c 400)"
echo "find-block chiseled from tp 750 60 -25:"
ctl tp 750 60 -25 >/dev/null; ctl wait 10 >/dev/null
ctl find-block minecraft:chiseled_deepslate 48 | jq -c '{count, nearest: [.nearest[]? | .pos]}' || true
echo "PROBE DONE"
exit 0
