# MITRE CNA-LR form answers — draft

Status: not submitted. Fallback if the vendor/CNA path stalls.

- Product: Lightpanda (lightpanda-io/browser)
- Version: 1.1.0-dev.13208 (af083c8f0e17c7bb5ce65f5a93c4b2dafbbf0242)
- Vulnerability type: Integer overflow (CWE-190) leading to out-of-bounds read (CWE-125), denial of service
- Attack vector: Network (untrusted HTML rendered by the browser)
- Impact: process crash; shared `serve` mode drops all sessions
- References: `README.md`, `cve-submission/advisory.md`, this repository
