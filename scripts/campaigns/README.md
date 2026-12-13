# Seasonal covers (campaigns)

The app shows generic covers for songs that have no artwork. A *campaign* adds seasonal covers to
that pool, between two dates, without an app update.

- `campaigns/campaigns.json`: the manifest. Each campaign has an `id`, `enabled`, optional `start` /
  `end` (`YYYY-MM-DD`, Paris time, both inclusive) and `covers`, paths relative to the manifest.
- `campaigns/images/`: the covers, 1440x1440 PNG.
- `make-cover.py`: turns a transparent logo into a cover (dark background, reduced palette).
- `validate.py`: checks the manifest and that every cover file exists.
- `publish.sh`: validates, then uploads to `s3://artwork.maxi80.com/campaigns/`.

The app learns the manifest URL from `campaignsUrl` in `/station` (`CAMPAIGNS_URL` in `template.yaml`).

Start a campaign: add a block, add its images, run `scripts/campaigns/publish.sh`. Stop one: set
`enabled` to `false` or let `end` pass. Use a new file name for a changed image: images are cached
for a year.
