#!/bin/bash
# LP-AUDIO-01 hardening matrix. usage: ./run_matrix.sh <lightpanda> [runs]
# Starts its own HTTP server on a random high port; exits non-zero if any row deviates.
BIN=${1:?usage: run_matrix.sh <lightpanda> [runs]}
RUNS=${2:-10}
DIR=$(cd "$(dirname "$0")" && pwd)
cd "$DIR"
PORT=$((20000 + $$ % 20000))
python3 -m http.server "$PORT" --bind 127.0.0.1 >/tmp/lp-hard-http.log 2>&1 &
SRV=$!
trap 'kill $SRV 2>/dev/null' EXIT
for _ in $(seq 50); do (exec 3<>"/dev/tcp/127.0.0.1/$PORT") 2>/dev/null && break; sleep 0.1; done

fetch() { timeout 20 "$BIN" fetch --dump html --terminate-ms 6000 "http://127.0.0.1:$PORT/matrix.html?$1" >/tmp/hm.out 2>&1; echo $?; }
grab() { grep -o "$1" /tmp/hm.out | head -1; }

# preflight: a 404/stale-root would silently turn every "crash" row into a pass
pre=$(fetch 'frames=1&ch=1&datalen=4&copy=1&dst=4')
pre_title=$(grab '<title>[^<]*' | sed 's/<title>//')
[ "$pre_title" = "COPIED 00000000" ] || { echo "FATAL: matrix page not served correctly (title='$pre_title', rc=$pre)"; exit 2; }

fails=0; total=0
row() { # name, query, expected "rc=N addr-or-title"
  name=$1; qs=$2; exp=$3
  want_rc=${exp%% *}; want_rc=${want_rc#rc=}; want_val=${exp#* }
  for i in $(seq "$RUNS"); do
    rc=$(fetch "$qs")
    addr=$(grab 'address: 0x[0-9a-f]*' | cut -d' ' -f2)
    title=$(grab '<title>[^<]*' | sed 's/<title>//')
    total=$((total+1))
    if [ "${want_val#0x}" != "$want_val" ]; then     # expected a fault address
      [ "$rc" = "$want_rc" ] && [ "$addr" = "$want_val" ] && verdict=PASS || { verdict=FAIL; fails=$((fails+1)); }
    else                                             # expected a page title prefix
      [ "$rc" = "$want_rc" ] && case "$title" in "$want_val"*) true ;; *) false ;; esac && verdict=PASS || { verdict=FAIL; fails=$((fails+1)); }
    fi
    echo "$name run$i rc=$rc addr=${addr:--} title=${title:--} expect=$exp verdict=$verdict"
  done
}
row control_ok        'frames=1&ch=1&datalen=4&copy=1&dst=4'                                   'rc=0 COPIED'
row reject_bigprod    'frames=2147483648&ch=1073741824&datalen=0&copy=0'                      'rc=0 ERR TypeError'
row reject_frames0    'frames=0&ch=1&datalen=0&copy=0'                                         'rc=0 ERR TypeError'
row accepted_nocopy   'frames=2147483648&ch=2147483648&datalen=0&copy=0'                       'rc=0 ACCEPTED'
row crash_plane_last  'frames=2147483648&ch=2147483648&datalen=0&copy=1&dst=4&plane=2147483647&count=1' 'rc=139 0xfffffffdffffffff'
row crash_plane_zero  'frames=2147483648&ch=2147483648&datalen=0&copy=1&dst=64&plane=0&count=16'        'rc=139 0xffffffffffffffff'
row crash_plane_one   'frames=2147483648&ch=2147483648&datalen=0&copy=1&dst=4&plane=1&count=1'          'rc=139 0x1ffffffff'
row crash_offset2     'frames=2147483648&ch=2147483648&datalen=0&copy=1&dst=4&plane=0&off=2&count=1'    'rc=139 0x7'
echo 'fault address model: addr = (0xffffffffffffffff + (plane*2^31 + offset)*4) mod 2^64'
[ "$fails" = 0 ] && { echo "MATRIX: PASS $total/$total"; exit 0; } || { echo "MATRIX: FAIL $fails/$total rows deviated"; exit 1; }
