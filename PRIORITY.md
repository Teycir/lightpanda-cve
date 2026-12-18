# Priority record — Lightpanda AudioData integer overflow

Citation-ready statement of authorship and first disclosure.

| Field | Value |
|---|---|
| Finding | WebCodecs AudioData integer overflow → out-of-bounds read → remote process/server crash |
| Finding ID | LP-AUDIO-01 |
| Affected | `1.0.2` – `1.0.9-rc1`, `af083c8f0e17c7bb5ce65f5a93c4b2dafbbf0242` (2026-12-13, v1.1.0-dev.13208), nightly `1.1.0-nightly.13191+7fb792dac` |
| Reporter | Teycir (<https://github.com/Teycir>) |
| Public report | https://github.com/Teycir/lightpanda-cve (public since 2026-12-13T18:13:16Z, tag `v1`) |
| Vendor notified | yes — `security@lightpanda.io`, 2026-12-13T18:35:49Z (email archived in `disclosure/sent/`) |
| This repository public | yes — 2026-12-13T18:13:16Z (precedes vendor contact) |
| CVE | CVE-2026-155919 (assigned 2026-12-18 by VulnCheck CNA, request `236dff0e-2aaa-4cf3-bf4d-996f16cbbff2`) |
| CNA | VulnCheck — request `236dff0e-2aaa-4cf3-bf4d-996f16cbbff2` submitted 2026-12-13T18:43:00Z; VulnCheck coordinates disclosure |
| Advisory source | `cve-submission/advisory.md` |

## Basis for priority

- Reproduction artifacts are timestamped 2026-12-13T17:02:33Z–17:03:42Z and hashed in `evidence/SHA256SUMS.txt`.
- The advisory and reproduction package exist before any CVE record for this finding.

## Not claimed

- No GHSA, no vendor acknowledgement.
- Severity ratings are the reporter's own and are not vendor-confirmed.
