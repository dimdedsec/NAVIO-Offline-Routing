#!/usr/bin/env bash
# Build Valhalla 3.6.3 routable tiles & indexed .tar for an Indonesian region.
set -euo pipefail

REGION="${1:?usage: github_build_region.sh REGION OUTPUT_DIR}"
OUT="${2:?usage: github_build_region.sh REGION OUTPUT_DIR}"
mkdir -p "$OUT"
OUT="$(cd "$OUT" && pwd)"

IMAGE='ghcr.io/valhalla/valhalla:3.6.3'
BBOX=""
case "$REGION" in
  jambi)
    PBF_URL='https://download.geofabrik.de/asia/indonesia/sumatra-latest.osm.pbf'
    BBOX='100.6,-3.3,105.2,-0.1'
    ;;
  sumatra)
    PBF_URL='https://download.geofabrik.de/asia/indonesia/sumatra-latest.osm.pbf'
    ;;
  java)
    PBF_URL='https://download.geofabrik.de/asia/indonesia/java-latest.osm.pbf'
    ;;
  kalimantan)
    PBF_URL='https://download.geofabrik.de/asia/indonesia/kalimantan-latest.osm.pbf'
    ;;
  sulawesi)
    PBF_URL='https://download.geofabrik.de/asia/indonesia/sulawesi-latest.osm.pbf'
    ;;
  nusa-tenggara)
    PBF_URL='https://download.geofabrik.de/asia/indonesia/nusa-tenggara-latest.osm.pbf'
    ;;
  maluku)
    PBF_URL='https://download.geofabrik.de/asia/indonesia/maluku-latest.osm.pbf'
    ;;
  papua)
    PBF_URL='https://download.geofabrik.de/asia/indonesia/papua-latest.osm.pbf'
    ;;
  *)
    echo "Wilayah tidak dikenal: $REGION" >&2
    exit 1
    ;;
esac

echo "[NAVIO] Disk awal:"
df -h "$OUT"

echo "[NAVIO] Unduh PBF ($REGION) dengan fallback otomatis..."
URLS=(
  "$PBF_URL"
  "${PBF_URL/https:\/\//http://}"
)
if [ "$REGION" = "jambi" ]; then
  URLS+=(
    "https://download.openstreetmap.fr/extracts/asia/indonesia/jambi-latest.osm.pbf"
    "https://download.openstreetmap.fr/extracts/asia/indonesia-latest.osm.pbf"
  )
fi

DOWNLOADED=0
for U in "${URLS[@]}"; do
  echo "[NAVIO] Mencoba: $U"
  if curl -4 -fL -A "NAVIO-Offline-Builder/1.0" \
    --retry 3 --retry-delay 10 --retry-connrefused --connect-timeout 25 \
    "$U" -o "$OUT/raw.osm.pbf"; then
    DOWNLOADED=1
    break
  fi
  rm -f "$OUT/raw.osm.pbf"
done
test "$DOWNLOADED" -eq 1 && test -s "$OUT/raw.osm.pbf"


if [ -n "$BBOX" ]; then
  echo "[NAVIO] Ekstrak bbox $REGION ($BBOX)"
  osmium extract --overwrite --strategy=complete_ways \
    --bbox="$BBOX" "$OUT/raw.osm.pbf" -o "$OUT/region.osm.pbf"
  rm -f "$OUT/raw.osm.pbf"
else
  mv "$OUT/raw.osm.pbf" "$OUT/region.osm.pbf"
fi
test -s "$OUT/region.osm.pbf"

echo "[NAVIO] Tarik image Valhalla: $IMAGE"
docker pull "$IMAGE"

echo "[NAVIO] Bangun tile & arsip TAR terindeks untuk $REGION"
docker run --rm -e REGION="$REGION" -v "$OUT:/work" -w /work "$IMAGE" bash -ec '
  set -euo pipefail
  mkdir -p /work/valhalla_tiles
  valhalla_build_config \
    --mjolnir-tile-dir /work/valhalla_tiles \
    --mjolnir-tile-extract "/work/${REGION}-tiles.tar" \
    --mjolnir-timezone /work/valhalla_tiles/timezones.sqlite \
    --mjolnir-admin /work/valhalla_tiles/admins.sqlite > /work/valhalla.json
  valhalla_build_timezones > /work/valhalla_tiles/timezones.sqlite
  valhalla_build_admins -c /work/valhalla.json /work/region.osm.pbf
  valhalla_build_tiles -c /work/valhalla.json /work/region.osm.pbf
  rm -f /work/region.osm.pbf
  valhalla_build_extract -c /work/valhalla.json -v
  rm -rf /work/valhalla_tiles
'

python3 tools/check_navio_publisher.py --tar "$OUT/${REGION}-tiles.tar" --max-bytes 2100000000
ls -lh "$OUT/${REGION}-tiles.tar"
df -h "$OUT"
