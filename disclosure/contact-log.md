# Disclosure contact log — Lightpanda LP-AUDIO-01

Target: `lightpanda-io/browser` @ `af083c8f0e17c7bb5ce65f5a93c4b2dafbbf0242`.
Channel: `security@lightpanda.io` per upstream `SECURITY.md` ("DO NOT file a public issue").

| # | Contact | Address | Purpose | Status | Date (UTC) | Reference |
|---|---------|---------|---------|--------|------------|-----------|
| 1 | Lightpanda security | `security@lightpanda.io` | Vendor notice + advisory + evidence package | **sent** | 2026-12-13T18:35:49Z | [sent email](sent/2026-12-13_183549Z_lightpanda-security.eml) · [advisory](../cve-submission/advisory.md) |
| 2 | Public | https://github.com/Teycir/lightpanda-cve | Proof pack + tag `v1` | published before vendor notice | 2026-12-13T18:13:16Z | [tag](https://github.com/Teycir/lightpanda-cve/releases/tag/v1) |
| 3 | VulnCheck (CNA) | VulnCheck submission | CVE assignment + disclosure coordination | submitted | 2026-12-13T18:43:00Z | request `236dff0e-2aaa-4cf3-bf4d-996f16cbbff2` · [submission](../submission/vulncheck/timeline.md) |
| 4 | Lightpanda security | `security@lightpanda.io` | Vendor fix merged ([PR #5149](https://github.com/lightpanda-io/browser/pull/5149)); verified on `1.0.10-rc1`; `1.0.10` + advisory pending | **fixed / verified** | 2026-12-16T14:22:00Z | [PR #5149](https://github.com/lightpanda-io/browser/pull/5149) · [1.0.10-rc1](https://github.com/lightpanda-io/browser/releases/tag/1.0.10-rc1) |
| 5 | VulnCheck (CNA) | CVE assignment | CVE-2026-155919 assigned; record published at cve.org | **assigned** | 2026-12-18 | [CVE-2026-155919](https://www.cve.org/CVERecord?id=CVE-2026-155919) · request `236dff0e-2aaa-4cf3-bf4d-996f16cbbff2` |

## Sent package

- Sent 2026-12-13T18:35:49Z to `security@lightpanda.io` from `teycir@protonmail.com`.
  Archived: `sent/2026-12-13_183549Z_lightpanda-security.eml`
  (sha256 `3edee631fdbf368baa4a356e9344113142f4e62d0519f2cd3cbc79cda24224e2`,
  message-id `<9ltf5sgHgQCjXMaH_4g7BHfmyUcFT_2BS1aOSW_bA4ud88c4BKA-zJ_V201epcXY-6u9A5g37eCpRvet-v_ecQyycp4_kYiPQqBeYly9vlk=@protonmail.com>`).
- Public repo published 2026-12-13T18:13:16Z, acknowledged in README/advisory.
- Note: public release preceded vendor notification by 22 minutes; disclosed as such.
- 2026-12-13T18:43:00Z: submitted to VulnCheck, request `236dff0e-2aaa-4cf3-bf4d-996f16cbbff2`; VulnCheck will handle disclosure.
- 2026-12-14T22:28:14Z: upstream merged PR `#5149` (`15635f455a`). Vendor notified reporter that the fix is in nightly and will release in `1.0.10` followed by a security advisory.
- 2026-12-16T14:22:00Z: verified fix on `1.0.10-rc1.13365+eced51f07` (`4786e80e…`) using `regression/audio_overflow_test.sh` (`PASS`, `rc=0`) and edge-case sweep.
- 2026-12-18: CVE-2026-155919 assigned by VulnCheck (CNA), request `236dff0e-2aaa-4cf3-bf4d-996f16cbbff2`; record at https://www.cve.org/CVERecord?id=CVE-2026-155919.
