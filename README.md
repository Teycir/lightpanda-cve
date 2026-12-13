# lightpanda-cve — LP-AUDIO-01 proof pack

CVE submission pack for a confirmed remote denial-of-service (out-of-bounds
read) in [lightpanda-io/browser](https://github.com/lightpanda-io/browser),
the Lightpanda headless browser. Reproduced on a release build
(`-Doptimize=fast`) of commit `af083c8f0e17c7bb5ce65f5a93c4b2dafbbf0242`
(v1.1.0-dev.13208, 2026-12-13).

## Contents

- [Timeline](#timeline)
- [Vulnerability](#vulnerability)
- [The bug, simply](#the-bug-simply)
- [Attack path](#attack-path)
- [Affected](#affected)
- [Severity](#severity)
- [What is proven](#what-is-proven)
- [Repo layout](#repo-layout)
- [Reproduce](#reproduce)
- [Report metadata](#report-metadata)
- [Disclosure status](#disclosure-status)
- [Evidence](#evidence)
- [License](#license)

## Timeline

| UTC | Event | Proof |
|---|---|---|
| 2026-12-13T17:02:33Z | Release build (`mode: fast`): payload page kills the process, `rc=139`, `address: 0xfffffffdffffffff` (3/3 runs) | [release_segv](evidence/release_segv.txt) · [repeat](evidence/crash_repeat.txt) |
| 2026-12-13T17:02:38Z | Debug build aborts inside the same expression: `reason: integer overflow`, `AudioData.zig:92` | [panic](evidence/debug_overflow_panic.txt) |
| 2026-12-13T17:02:58Z | `lightpanda serve` + CDP: one `Page.navigate` kills the shared server; `/json/version` refused afterwards | [transcript](evidence/cdp_dos_transcript.txt) · [server log](evidence/serve_crash.log) · [probe](evidence/after_crash_probe.txt) |

## Vulnerability

| ID | Vulnerability | Severity | CVSS 3.1 | Status |
|---|---|---|---|---|
| LP-AUDIO-01 | Integer overflow in `AudioData` length validation → out-of-bounds read → remote process/server crash | High | 7.5 `CVSS:3.1/AV:N/AC:L/PR:N/UI:N/S:U/C:N/I:N/A:H` | Confirmed in lab; vendor not yet contacted |

## The bug, simply

`new AudioData({...})` takes a frame count and a channel count from the page
and multiplies them to size the input buffer. The multiply wraps: two huge
counts with a 4-byte sample format produce a required length of zero, so an
empty buffer is accepted. The object then claims billions of samples but has
none, and `copyTo()` computes a source offset from the huge counts and reads
outside the buffer — a crash. A page that does this kills the browser, and on
a shared `serve` instance it kills every other session too.

## Attack path

```text
attacker-controlled HTML
  -> new AudioData({format:'f32-planar', numberOfFrames:2^31, numberOfChannels:2^31,
                    data:new ArrayBuffer(0)})        # total_size wraps to 0, accepted
  -> copyTo(new ArrayBuffer(4), {planeIndex:2^31-1, frameCount:1})
       start = (2^31-1)*2^31*4 = 2^64-2^33            # pointer wraps to data_ptr - 8 GiB
  -> SIGSEGV                                            # fetch: rc 139; serve: all sessions drop
```

## Affected

- Commit `af083c8f0e17c7bb5ce65f5a93c4b2dafbbf0242` (`v1.1.0-dev.13208`).
- Default release builds: `make build` (`-Doptimize=fast`). Debug builds abort
  with an integer-overflow panic (also a crash).
- Tested on Linux x86_64 only.

## Severity

CVSS 3.1 7.5 — `CVSS:3.1/AV:N/AC:L/PR:N/UI:N/S:U/C:N/I:N/A:H`.
Availability only: the fault address is `data_ptr - 2^33` (unmapped); no
confidentiality or integrity impact was demonstrated. In `serve` mode the whole
shared CDP server dies, so the availability impact covers all tenants.

## What is proven

- Wrapped length accepted: `ACCEPTED frames=2147483648 ch=2147483648 ... allocPlaneMax=4`
  ([accept_state](evidence/accept_state.txt)).
- Release-build crash, deterministic: `rc=139` 3/3, same fault address
  ([release_segv](evidence/release_segv.txt), [repeat](evidence/crash_repeat.txt)).
- Debug-build root cause: `reason: integer overflow` at `AudioData.zig:92`
  ([panic](evidence/debug_overflow_panic.txt)).
- Shared-server DoS over CDP ([transcript](evidence/cdp_dos_transcript.txt),
  [server log](evidence/serve_crash.log), [post-crash probe](evidence/after_crash_probe.txt)).
- Not proven: memory disclosure or code execution. The wrapped read address is
  unmapped; see §5.3 of the report.

## Repo layout

| Path | Contents |
|---|---|
| `advisory.json` | Machine-readable advisory |
| `AGENTS.md` | Agent entry point |
| `PRIORITY.md` | Authorship / disclosure record |
| `cve-submission/` | Paste-ready advisory, narrative, cost analysis, range verification, manifest, full report, PoCs |
| `evidence/` | Verbatim crash/DoS transcripts, source excerpt, binary info |
| `pocs/` | Payload page, accepted-state control, CDP client |
| `disclosure/` | Contact log and sent/received mail |
| `priority-anchors/` | Archive anchors for first-disclosure timing |
| `submission/` | CNA submission drafts |

## Reproduce

```sh
# build (release-fast, safety checks off — the shipped configuration)
export PATH=~/.local/zig/zig-x86_64-linux-0.17.0:$PATH
cd audit/browser && zig build -Doptimize=fast -p /tmp/lp-fast

# serve the payload
cd ~/Repos/lightpanda-cve/pocs && python3 -m http.server 8099

/tmp/lp-fast/bin/lightpanda fetch --dump html --terminate-ms 8000 \
  http://127.0.0.1:8099/audiocrash.html
# -> Lightpanda fatal signal: SEGV (11), address: 0xfffffffdffffffff, rc 139
```

## Report metadata

Full report: [`cve-submission/report_20261213_170229.md`](cve-submission/report_20261213_170229.md)
(timestamped 2026-12-13T17:02:29Z, status FINAL).

## Disclosure status

Vendor channel is `security@lightpanda.io` per the upstream `SECURITY.md`
(private report; no public issue). No message sent yet as of 2026-12-13.

## Evidence

`evidence/SHA256SUMS.txt` pins every artifact; verify from the repository root
with `sha256sum -c evidence/SHA256SUMS.txt`.

## License

MIT — see [LICENSE](LICENSE).
