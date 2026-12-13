#!/bin/bash
# LP-AUDIO-01 hardening matrix. Usage: ./run_matrix.sh <lightpanda> [runs]
BIN=${1:?usage: run_matrix.sh <lightpanda> [runs]}
RUNS=${2:-10}
DIR=$(cd "$(dirname "$0")" && pwd)
cd "$DIR"
pgrep -f "http.server 8099" >/dev/null || { setsid nohup python3 -m http.server 8099 >/tmp/lp-hard-http.log 2>&1 </dev/null & sleep 1; }
row() { # name, query, expected
  name=$1; qs=$2; exp=$3
  for i in $(seq "$RUNS"); do
    rc=$({ timeout 20 "$BIN" fetch --dump html --terminate-ms 6000 "http://127.0.0.1:8099/matrix.html?$qs" >/tmp/hm.out 2>&1; echo $?; } 2>/dev/null)
    addr=$(grep -o 'address: 0x[0-9a-f]*' /tmp/hm.out | head -1 | cut -d' ' -f2)
    title=$(grep -o '<title>[^<]*' /tmp/hm.out | head -1 | sed 's/<title>//')
    echo "$name run$i rc=$rc addr=${addr:--} title=${title:--} expect=$exp"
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
