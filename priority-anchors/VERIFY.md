# Anchor verification — lightpanda-cve

Independently checkable evidence that the package existed at the claimed time.
Filled 2026-12-13T18:31Z (bucket timestamps are UTC).

## 1. Public repository timeline (GitHub-controlled)

| Field | Value |
|---|---|
| Repo | https://github.com/Teycir/lightpanda-cve |
| Default branch | `main` |
| First published commit | `e477fd7453069a0d36961235b343e7f5f302cab4` |
| Commit timestamp (GitHub API) | 2026-12-13T18:14:32Z |
| Annotated tag | `v1` → tag object `706009cb0a6145141373a116ee906a0f2d92fcf7` → commit `e477fd7` |
| Raw API records | `github_commit.json`, `github_tag_ref.json` (same directory) |

Verify:

```
gh api repos/Teycir/lightpanda-cve/commits/e477fd7453069a0d36961235b343e7f5f302cab4 \
  --jq '.commit.committer.date'
gh api repos/Teycir/lightpanda-cve/git/refs/tags/v1 --jq '.object'
```

The commit/tag timestamps are set by GitHub on push and cannot be backdated
through the API.

## 2. Anchor document

| Field | Value |
|---|---|
| Document | `anchor.txt` |
| sha256 | `a8bf7e522f657c269852b9d99e4b6851cc9038b6ce40af4fe50bb6c5ce651b4e` |
| Contents | repo URL, tag, commit, zip sha256, report/advisory sha256, statement |
| Timestamp proof | `anchor.txt.ots` (OpenTimestamps, 4 calendars) |

Verify the digest and the timestamp proof:

```
sha256sum priority-anchors/anchor.txt
ots verify priority-anchors/anchor.txt.ots
```

Status at fill time: all four calendars returned
`Pending confirmation in Bitcoin blockchain` (normal within the first hours;
`ots upgrade` later embeds the Bitcoin block header and makes the proof
self-contained).

## 3. Package digests

| Artifact | sha256 |
|---|---|
| `lightpanda-cve-v2.zip` | `d2ac81d919657c324a57bb92924d054553e6e1fbfb834f5413ac718be1ee3931` |
| `evidence/SHA256SUMS.txt` | see `SHA256SUMS.txt.asc` (GPG, key `C7982CF897C50ABC`) |
| `anchor.txt` | `a8bf7e52...ce651b4e` |

GPG proves integrity relative to the signing key; GitHub + OpenTimestamps
provide the independent time anchor.

## 4. Not used

- Wayback Machine snapshot: not required — GitHub retains the commit and tag;
  no archive.org capture is claimed.

## 5. Correction log

- 2026-12-13T18:31Z: filled; public-release status reconciled across README,
  advisory.json, PRIORITY.md and `disclosure/contact-log.md` (repo public
  18:13:16Z, vendor advisory still unsent).
