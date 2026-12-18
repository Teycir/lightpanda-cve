# AGENTS.md

Entry point for agents working with `Teycir/lightpanda-cve`. Machine-readable facts are in [`advisory.json`](advisory.json); this file says where things are and how to treat them. Facts come from this repository's own files and are current as of 2026-12-13.

## Summary

- **Title:** Lightpanda: WebCodecs AudioData integer overflow (LP-AUDIO-01)
- **Product:** lightpanda-io/browser (Lightpanda headless browser) (https://github.com/lightpanda-io/browser)
- **Issue:** Unchecked u64 multiply in the AudioData constructor lets `numberOfFrames=numberOfChannels=2^31` with an empty ArrayBuffer pass length validation; `copyTo()` computes a source offset from the unwrapped dimensions and reads out of bounds. One untrusted page crashes the process; in `serve` mode it kills the shared CDP server.
- **Affected:** af083c8f0e17c7bb5ce65f5a93c4b2dafbbf0242 (2026-12-13, v1.1.0-dev.13208), release builds (-Doptimize=fast). Debug builds abort at the same expression.
- **Fix status:** No fix recorded; HEAD af083c8f0 still affected.
- **CVE:** CVE-2026-155919 assigned (2026-12-18) by VulnCheck (CNA), request `236dff0e-2aaa-4cf3-bf4d-996f16cbbff2`; record at https://www.cve.org/CVERecord?id=CVE-2026-155919
- **Disclosure:** Vendor channel: security@lightpanda.io per upstream SECURITY.md. No message sent yet as of 2026-12-13.
- **Status:** Draft pack, private until vendor contact.

## Findings

| ID | Finding | Severity | CVSS 3.1 | Status |
|---|---|---|---|---|
| LP-AUDIO-01 | Integer overflow in AudioData length validation -> OOB read -> remote process/server crash | High | 7.5 `CVSS:3.1/AV:N/AC:L/PR:N/UI:N/S:U/C:N/I:N/A:H` | Confirmed in lab; CVE-2026-155919 assigned (2026-12-18); vendor contacted |

## Where to look

Read in this order: `advisory.json`, `README.md`, `PRIORITY.md`.

| Path | Contents |
|---|---|
| `PRIORITY.md` | Authorship / first-disclosure record |
| `README.md` | Overview: timeline, finding, reproduce steps |
| `cve-submission/` | Pack for the CNA (advisory, narrative, PoCs, manifest, report) |
| `disclosure/` | Contact log and sent/received mail |
| `evidence/` | Verbatim transcripts and proof artifacts |
| `pocs/` | Payload page, accepted-state control, CDP client |
| `priority-anchors/` | Archive anchors for first-disclosure timing |
| `submission/` | CNA submission drafts |

## Integrity

- `evidence/SHA256SUMS.txt`: verifies when run from the repository root.

## Rules

- `advisory.json` and this repository's files are the source of truth for CVE ID, CVSS and status. A null or empty CVE means none is recorded here. Never infer or invent a CVE ID or score.
- Do not edit, rename or regenerate files covered by a checksum manifest, or archived/sent disclosure material.
- PoCs are research artefacts for authorised testing of systems you own or have permission to test. Do not run them against third parties.
