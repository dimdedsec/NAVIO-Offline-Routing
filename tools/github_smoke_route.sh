#!/usr/bin/env bash
# Smoke test: jalankan valhalla_service lokal dan verifikasi 1 rute di wilayah target.
set -euo pipefail

REGION="${1:?usage: github_smoke_route.sh REGION OUTPUT_DIR}"
OUT="${2:?usage: github_smoke_route.sh REGION OUTPUT_DIR}"
OUT="$(cd "$OUT" && pwd)"
IMAGE='ghcr.io/valhalla/valhalla:3.6.3'
NAME="navio-smoke-${REGION}-${GITHUB_RUN_ID:-local}-$$"

case "$REGION" in
  jambi|sumatra)
    # Kota Jambi (Tugu Keris -> Simpang Rimbo)
    LOC1='{"lat":-1.6101,"lon":103.6131}'
    LOC2='{"lat":-1.6228,"lon":103.5752}'
    ;;
  java)
    # Jakarta Pusat (Monas -> Bundaran HI)
    LOC1='{"lat":-6.1754,"lon":106.8272}'
    LOC2='{"lat":-6.1950,"lon":106.8230}'
    ;;
  kalimantan)
    # Balikpapan (Lapangan Merdeka -> Bandara SAMS)
    LOC1='{"lat":-1.2762,"lon":116.8213}'
    LOC2='{"lat":-1.2683,"lon":116.8945}'
    ;;
  sulawesi)
    # Makassar (Pantai Losari -> Mall Panakkukang)
    LOC1='{"lat":-5.1436,"lon":119.4074}'
    LOC2='{"lat":-5.1558,"lon":119.4465}'
    ;;
  nusa-tenggara)
    # Denpasar (Lapangan Puputan -> Sanur)
    LOC1='{"lat":-8.6563,"lon":115.2186}'
    LOC2='{"lat":-8.6783,"lon":115.2618}'
    ;;
  maluku)
    # Ambon (Gong Perdamaian -> Jembatan Merah Putih)
    LOC1='{"lat":-3.6954,"lon":128.1814}'
    LOC2='{"lat":-3.6584,"lon":128.1967}'
    ;;
  papua)
    # Jayapura (Pusat Kota -> Abepura)
    LOC1='{"lat":-2.5337,"lon":140.7181}'
    LOC2='{"lat":-2.6001,"lon":140.6656}'
    ;;
  *)
    echo "Koordinat smoke test tidak tersedia untuk $REGION" >&2
    exit 1
    ;;
esac

cleanup() {
  docker rm -f "$NAME" >/dev/null 2>&1 || true
}
trap cleanup EXIT

docker run -d --name "$NAME" -p 127.0.0.1:8002:8002 -v "$OUT:/work" "$IMAGE" \
  valhalla_service /work/valhalla.json 1

for i in $(seq 1 30); do
  if curl -fsS http://127.0.0.1:8002/status >/dev/null 2>&1; then
    break
  fi
  sleep 2
done

PAYLOAD="{\"locations\":[${LOC1},${LOC2}],\"costing\":\"motorcycle\",\"directions_options\":{\"units\":\"kilometers\"}}"
RESP="$(curl -fsS -X POST http://127.0.0.1:8002/route -H 'Content-Type: application/json' -d "$PAYLOAD")"
RESP_JSON="$RESP" python3 - << 'PY'
import os, json
d = json.loads(os.environ['RESP_JSON'])
s = d['trip']['summary']
assert s['length'] > 0.2 and s['time'] > 10, s
print(f"PASS smoke route: {s['length']:.2f} km, {s['time']:.0f} s")
PY
