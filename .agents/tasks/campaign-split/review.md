# Review: campaign split

Commit b242fd3 changes `campaigns/campaigns.json` and adds `CampaignsManifestTests.swift`.

- `noel-2026`: start 2026-12-13 (system clock is 13 Dec 2026), end 2026-12-27, cover noel.png.
- `nouvel-an-2027`: start 2027-01-01, end 2027-01-15 (about 15 days), cover bonne-annee-2027.png.
- The `anniversaire` entry is unchanged. The existing images are reused, and no new wording was invented.
- The new test checks both date windows, that the covers are separate, and that the windows don't overlap.
- Recorded evidence: validate.py OK (3 campaigns), swift build complete, 154 tests passed.
- `MetadataParserTests.swift` has uncommitted edits in the working tree. They are not part of the coder's commit, so I did not review them.

No blockers.
