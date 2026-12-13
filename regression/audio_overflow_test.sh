#!/usr/bin/env bash
# Regression test: WebCodecs AudioData must reject u64 overflow in total_size
# and must not read outside its backing buffer in copyTo(); also covers
# destination-capacity and plane-index bounds.
# Usage: ./audio_overflow_test.sh <lightpanda-binary>
# Vulnerable builds crash (SIGSEGV); fixed builds print the expected result line.
set -u
BIN="${1:?usage: audio_overflow_test.sh <lightpanda-binary>}"
PAGE='data:text/html,<body><script>const o=[];function t(n,f){try{f();o.push(n+":OK")}catch(e){o.push(n+":"+e.name)}}
function mk(fr,ch,bytes){return new AudioData({format:"f32-planar",sampleRate:8000,numberOfFrames:fr,numberOfChannels:ch,timestamp:0,data:new ArrayBuffer(bytes)})}
t("overflow",()=>new AudioData({format:"f32-planar",sampleRate:8000,numberOfFrames:2147483648,numberOfChannels:2147483648,timestamp:0,data:new ArrayBuffer(0)}).copyTo(new ArrayBuffer(4),{planeIndex:2147483647,frameCount:1}));
t("bigprod",()=>new AudioData({format:"f32-planar",sampleRate:8000,numberOfFrames:2147483648,numberOfChannels:1073741824,timestamp:0,data:new ArrayBuffer(0)}));
t("zero",()=>new AudioData({format:"f32-planar",sampleRate:8000,numberOfFrames:0,numberOfChannels:1,timestamp:0,data:new ArrayBuffer(0)}));
t("small",()=>mk(2,1,8).copyTo(new ArrayBuffer(4),{planeIndex:0,frameCount:2}));
t("plane",()=>mk(1,1,4).copyTo(new ArrayBuffer(4),{planeIndex:4294967295,frameCount:1}));
t("sane",()=>mk(1,1,4).copyTo(new ArrayBuffer(4),{planeIndex:0,frameCount:1}));
document.body.textContent="RESULT:"+o.join("|")</script>'
EXPECT='RESULT:overflow:TypeError|bigprod:TypeError|zero:TypeError|small:RangeError|plane:RangeError|sane:OK'
OUT=$( { timeout 20 "$BIN" fetch --dump html --terminate-ms 8000 "$PAGE" 2>&1; echo "RC=$?"; } 2>/dev/null )
GOT=$(printf '%s\n' "$OUT" | grep -o 'RESULT:[a-z][^<]*' | head -1)
echo "binary: $BIN"
echo "output: ${GOT:-<none>}"
echo "rc:     $(printf '%s\n' "$OUT" | grep -o 'RC=[0-9]*' | tail -1)"
if [ "$GOT" = "$EXPECT" ]; then echo "VERDICT: PASS (overflow, capacity and offset bounds enforced)"; exit 0; fi
[ -z "$GOT" ] && echo "VERDICT: FAIL (process died before reporting - vulnerable build)"
[ -n "$GOT" ] && echo "VERDICT: FAIL (got: $GOT)"
exit 1
