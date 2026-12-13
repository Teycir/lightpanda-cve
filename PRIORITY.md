# Priority record — Lightpanda AudioData integer overflow

Citation-ready statement of authorship and first disclosure.

| Field | Value |
|---|---|
| Finding | WebCodecs AudioData integer overflow → out-of-bounds read → remote process/server crash |
| Finding ID | LP-AUDIO-01 |
| Affected | af083c8f0e17c7bb5ce65f5a93c4b2dafbbf0242 (2026-12-13, v1.1.0-dev.13208), release builds |
| Reporter | Teycir (<https://github.com/Teycir>) |
| Public report | https://github.com/Teycir/lightpanda-cve (private until vendor contact) |
| Vendor notified | not yet — channel `security@lightpanda.io` (upstream `SECURITY.md`) |
| This repository public | not yet |
| CVE | none assigned |
| CNA | none contacted |
| Advisory source | `cve-submission/advisory.md` |

## Basis for priority

- Reproduction artifacts are timestamped 2026-12-13T17:02:33Z–17:03:42Z and hashed in `evidence/SHA256SUMS.txt`.
- The advisory and reproduction package exist before any CVE record for this finding.

## Not claimed

- No CVE ID, no GHSA, no vendor acknowledgement.
- Severity ratings are the reporter's own and are not vendor-confirmed.
