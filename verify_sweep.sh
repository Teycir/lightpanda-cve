#!/bin/bash
# Re-verification sweep for LP-AUDIO-01. usage: ./verify_sweep.sh [lightpanda-binary]
# Every line is printed with a UTC timestamp; non-zero exit means a claim failed.
set -u
BIN=${1:-/tmp/lp-fast/bin/lightpanda}
SRC=${SRC:-$HOME/audit/browser}
COMMIT=af083c8f0e17c7bb5ce65f5a93c4b2dafbbf0242
ROOT=$(cd "$(dirname "$0")" && pwd)
bad=0
OUT=$ROOT/evidence/verify_sweep.txt
TMP=$(mktemp /tmp/lp-sweep.XXXXXX)
ts() { date -u +%Y-%m-%dT%H:%M:%SZ; }
ok() { echo "[$(ts)] OK   $*"; }
run_checks() {
no() { echo "[$(ts)] FAIL $*"; bad=1; }

echo "== environment"
echo "[$(ts)] uname: $(uname -sr)"
echo "[$(ts)] binary: $BIN"
"$BIN" version 2>&1 | head -1 | sed "s/^/$(ts) version: /"
h=$(sha256sum "$BIN" | cut -d' ' -f1); echo "[$(ts)] binary sha256: $h"

echo "== source provenance"
head=$(git -C "$SRC" rev-parse HEAD)
[ "$head" = "$COMMIT" ] && ok "source HEAD == $COMMIT" || no "source HEAD=$head"
n=$(git -C "$SRC" status --porcelain | wc -l); [ "$n" = 0 ] && ok "source tree clean" || no "source tree dirty ($n)"
git -C "$SRC" show "$COMMIT:src/browser/webapi/webcodecs/AudioData.zig" | awk 'NR==92||NR==94||NR==107||NR==197||NR==264||NR==268 {printf "[%s] line %d: %s\n", "'"$(ts)"'", NR, $0}'

echo "== PoC files"
[ -f "$ROOT/pocs/audiocrash.html" ] && ok "pocs/audiocrash.html lines=$(wc -l < "$ROOT/pocs/audiocrash.html") bytes=$(wc -c < "$ROOT/pocs/audiocrash.html")" || no "missing audiocrash.html"
[ -f "$ROOT/pocs/minimal.txt" ] && ok "pocs/minimal.txt bytes=$(wc -c < "$ROOT/pocs/minimal.txt")" || no "missing minimal.txt"

echo "== end-to-end reproduction (data: URL, no server)"
out=$("$ROOT/reproduce.sh" "$BIN" 2>&1); echo "$out"
echo "$out" | grep -q "VERDICT: PASS" && ok "reproduce.sh PASS" || no "reproduce.sh FAIL"

echo "== arithmetic matrix (2 runs per row, self-verifying)"
m=$("$ROOT/hardening/run_matrix.sh" "$BIN" 2 2>&1); rc=$?
echo "$m"
[ "$rc" = 0 ] && echo "$m" | grep -q "MATRIX: PASS" && ok "matrix: all rows match the model" || no "matrix deviated (rc=$rc)"

echo "== shared server (2 cycles)"
s=$(python3 "$ROOT/hardening/serve_multitenant.py" "$BIN" 9333 2 2>&1)
echo "$s" | grep -c "server exit=-11" | grep -q 2 && ok "serve: 2/2 SIGSEGV kills" || no "serve kill count"
echo "$s" | grep -c "victim session A" | grep -q 2 && ok "serve: idle victim attached in both cycles" || no "victim attach missing"
echo "$s" | grep -c "Connection refused" | grep -q 2 && ok "serve: /json/version refused after kill" || no "post-kill probe"

echo "== integrity"
(cd "$ROOT" && sha256sum -c evidence/SHA256SUMS.txt >/dev/null 2>&1) && ok "SHA256SUMS.txt verifies" || no "checksum mismatch"
gpg --verify "$ROOT/evidence/SHA256SUMS.txt.asc" "$ROOT/evidence/SHA256SUMS.txt" 2>&1 | grep -qiE "good signature|bonne signature" && ok "signature verifies" || no "signature invalid"

echo "== verdict"
if [ "$bad" = 0 ]; then echo "[$(ts)] ALL CHECKS PASSED"; return 0; else echo "[$(ts)] CHECKS FAILED"; return 1; fi
}
# write the transcript only after all checks ran, so hashing itself stays stable
run_checks >"$TMP" 2>&1; rc=$?
cat "$TMP"; cp "$TMP" "$OUT"; rm -f "$TMP"
exit $rc
