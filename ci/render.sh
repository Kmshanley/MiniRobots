#!/usr/bin/env bash
# Render the top and bottom of every board to out/<board dir>/{top,bottom}.png,
# for the board READMEs. Run as `nix develop -c ci/render.sh`, or name board
# directories ("Motor Driver PCB/MotorDriverRev2") to render only those.
#
# A board is Motor Driver PCB/<dir>/<name>.kicad_pcb with a matching project
# file, .kicad_pro or KiCad 5's .pro, so backups and part libraries are
# skipped. Keep to one board per directory.
set -euo pipefail
shopt -s nullglob

cd "$(dirname "$0")/.."
[ $# -gt 0 ] || set -- "Motor Driver PCB"/*/

render() {
  if [ -n "${DISPLAY:-}" ]; then
    kicad-cli pcb render "$@"
  else
    xvfb-run -a -s "-screen 0 1920x1080x24" kicad-cli pcb render "$@"
  fi
}

failed=0
for dir in "$@"; do
  dir=${dir%/}
  pros=("$dir"/*.kicad_pro "$dir"/*.pro)
  # No project file: check the unmatched name, so a missing board, or one
  # with a README, still errors below.
  [ ${#pros[@]} -gt 0 ] || pros=("$dir/*.kicad_pro")
  for pro in "${pros[@]}"; do
    # Upgraded boards keep the KiCad 5 project next to the new one.
    [ "$pro" = "${pro%.pro}" ] || [ ! -e "${pro%.pro}.kicad_pro" ] || continue
    pcb=${pro%.*}.kicad_pcb
    if ! grep -qsE '\((footprint|module) ' "$pcb"; then
      # Fine for a board not laid out yet, but a README means there are
      # images to keep up.
      if [ -e "$dir/README.md" ] || [ ! -d "$dir" ]; then
        echo "::error::no board layout to render: $pcb"
        failed=1
      else
        echo "skip: $dir (no layout)"
      fi
      continue
    fi
    out=out/${dir#Motor Driver PCB/}
    mkdir -p "$out"
    for side in top bottom; do
      png=$out/$side.png
      echo "== $png"
      # Zoomed out so overhanging connectors fit, then trimmed to the board.
      # `high` quality takes ten times as long and adds a grey floor.
      if ! { render --side "$side" --quality basic --zoom 0.75 -w 2000 --height 2000 -o "$png" "$pcb" &&
        magick "$png" -trim +repage "$png"; }; then
        echo "::error::render failed: $png"
        failed=1
      fi
    done
  done
done
exit "$failed"
