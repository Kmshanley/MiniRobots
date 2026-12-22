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

# Stand-ins for models the boards reference but nobody else has: paths on the
# designer's PC, and a stock model KiCad has since renamed.
stock='${KISYS3DMOD}'
models=(
  -e "s#\(model .*DRV8837CDSGR\.stp\"?#(model \"$stock/Package_SON.3dshapes/WSON-8-1EP_2x2mm_P0.5mm_EP0.9x1.6mm.wrl\"#"
  -e "s#\(model .*LQH3NPN2R2MMEL\.stp\"?#(model \"$stock/Inductor_SMD.3dshapes/L_1210_3225Metric.wrl\"#"
  -e "s#\(model .*ISL9110IRT7Z-T7A\.stp\"?#(model \"$PWD/Motor Driver PCB/MotorDriverRev3/Parts/ISL9110IRTNZ/ISL9110IRTNZ.stp\"#"
  -e "s#QFN-24-1EP_4x4mm_P0\.5mm_EP2\.7x2\.6mm\.wrl#QFN-24-1EP_4x4mm_P0.5mm_EP2.6x2.6mm.wrl#"
)

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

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
    # Render a copy of the whole directory, as models can be project-relative.
    rm -rf "$tmp/board"
    cp -r "$dir" "$tmp/board"
    copy=$tmp/board/${pcb##*/}
    sed -i -E "${models[@]}" "$copy"
    for side in top bottom; do
      png=$out/$side.png
      echo "== $png"
      # Zoomed out so overhanging connectors fit, then trimmed to the board.
      # `high` quality takes ten times as long and adds a grey floor.
      if ! { render --side "$side" --quality basic --zoom 0.75 -w 2000 --height 2000 -o "$png" "$copy" &&
        magick "$png" -trim +repage "$png"; }; then
        echo "::error::render failed: $png"
        failed=1
      fi
    done
  done
done
exit "$failed"
