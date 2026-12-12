#!/usr/bin/env bash
# Probe 2 (slice 10 / sweep5 terrain survey): probe-sweep5-slice10.log
# surveyed centre-column tops east of x=5888 on lanes z=0/64/-64,
# x=5952..6528 step 64: every centre top was minecraft:water@62 or a
# packed_ice cap (65..70) -- ocean/frozen terrain, so the liquid-top
# start check (horizon:start_checks liquid=top, no_liquid: true on all
# three structures) refuses those sites. This probe maps a wider grid
# coarsely (blocks at y=90/80/70/64/60/50) to find LOW LAND sites
# (solid at y<=70, air above, no water/ice cap) east of x=5888 for
# mns:medium_warped_fungus_2 / mns:warped_pool / mns:soul_fire.
# Diagnosis only: exact column tops are measured at the chosen sites
# by probe-sweep5.sh before any placement there.
set -uo pipefail
CLONE=${CLONE:-/home/adlf/Desktop/all_the_mods_10_rust_rewrite}
EVIDENCE=${EVIDENCE:-$CLONE/ports/_shared/evidence/mns/repin-11cd443}
CTL=${CTL:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-ctl}
GAME=${GAME:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-client}
RES=${RES:-${HORIZON_RES:-/home/adlf/.cache/horizon-e2e/root/data/horizon-launcher/versions/nightly-2026-12-06-11cd443/.local/horizon-client/26.3}}
LEG=${LEG:-probe-sweep5b}
SOCK=${SOCK:-${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}/mns-$LEG.sock}
mkdir -p "$EVIDENCE" "$(dirname "$SOCK")"
LOG=${LOG:-$EVIDENCE/probe-sweep5b-slice10.log}
exec > >(tee "$LOG") 2>&1
SCRATCH=$(mktemp -d "${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}"/mns-$LEG.XXXXXX)
export HORIZON_HOME=$SCRATCH/home HORIZON_LAUNCHER_HOME=$SCRATCH/launcher
export XDG_DATA_HOME=$SCRATCH/data XDG_CONFIG_HOME=$SCRATCH/config HORIZON_NO_AUDIO=1
mkdir -p "$HORIZON_HOME" "$XDG_DATA_HOME" "$XDG_CONFIG_HOME"
cd "$SCRATCH"
ctl() { "$CTL" --socket "$SOCK" "$@"; }
finish() { local s=$?; ctl quit >/dev/null 2>&1 || true; sleep 1; rm -rf "$SCRATCH" || true; echo "EXIT:$s"; }
trap finish EXIT
ctl_block_id() { ctl block "$1" "$2" "$3" 2>/dev/null | grep -oE 'minecraft:[a-z_0-9]+' | head -1 || true; }

rm -f "$SOCK"
ctl launch --game "$GAME" --headless --resources "$RES" --no-pause >/dev/null
[ -S "$SOCK" ] || { echo "no socket"; exit 1; }
echo "release: $(ctl hello | jq -r '.release')"
ctl open MnsSweep5b 20261105 creative >/dev/null
ctl wait-ready 400 >/dev/null
ctl command "gamerule spawn_mobs false" >/dev/null

# forceload the survey band in <=256-chunk tiles (320x256 blocks would be
# 21x17=357 chunks; use 320x128 tiles as before, two rows per band).
for area in "5888 -256 6208 -128" "5888 -128 6208 0" "5888 0 6208 128" "5888 128 6208 256" \
            "6208 -256 6528 -128" "6208 -128 6528 0" "6208 0 6528 128" "6208 128 6528 256" \
            "6528 -256 6848 -128" "6528 -128 6848 0" "6528 0 6848 128" "6528 128 6848 256" \
            "6848 -256 7168 -128" "6848 -128 7168 0" "6848 0 7168 128" "6848 128 7168 256" \
            "7168 -256 7488 -128" "7168 -128 7488 0" "7168 0 7488 128" "7168 128 7488 256" \
            "7488 -256 7808 -128" "7488 -128 7808 0" "7488 0 7808 128" "7488 128 7808 256" \
            "7808 -256 8128 -128" "7808 -128 8128 0" "7808 0 8128 128" "7808 128 8128 256" \
            "8128 -256 8448 -128" "8128 -128 8448 0" "8128 0 8448 128" "8128 128 8448 256" \
            "8448 -256 8768 -128" "8448 -128 8768 0" "8448 0 8768 128" "8448 128 8768 256"; do
  echo "forceload $area: $(ctl command "forceload add $area" | jq -r '.chat | join("\n")')"
done
ctl wait 40 >/dev/null

echo "== COARSE SURVEY x=5952..8704 step128, z=-256..256 step64 (blocks at y 90/80/70/64/60/50)"
for sz in -256 -192 -128 -64 0 64 128 192 256; do
  for sx in $(seq 5952 128 8704); do
    ctl tp "$sx" 80 "$sz" >/dev/null; ctl wait 5 >/dev/null
    line=""
    for y in 90 80 70 64 60 50; do
      id=$(ctl_block_id "$sx" "$y" "$sz")
      line="$line $y:${id#minecraft:}"
    done
    echo "SURVEY2 $sx $sz:$line"
  done
done
echo "PROBE2 DONE"
