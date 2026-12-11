#!/usr/bin/env bash
# Publish the seasonal-covers campaigns to the artwork bucket. Run by a person, with their own AWS
# credentials for the maxi80 profile.
#
#   scripts/campaigns/publish.sh            # upload
#   scripts/campaigns/publish.sh --dryrun   # show what would be uploaded
#
# Uploads campaigns/images/** (cached for a year: a changed image gets a new file name) and then
# campaigns/campaigns.json (cached 5 minutes, so edits reach the apps quickly). Images go first, so
# the manifest never points at a file that is not there yet. Edit campaigns/campaigns.json to start,
# stop or change a campaign; no app update and no backend deploy are needed.
set -euo pipefail

cd "$(dirname "$0")/../.."

BUCKET="${CAMPAIGNS_BUCKET:-artwork.maxi80.com}"
PREFIX="campaigns"
PROFILE="${AWS_PROFILE:-maxi80}"
DRYRUN=()
[[ "${1:-}" == "--dryrun" ]] && DRYRUN=(--dryrun)

python3 scripts/campaigns/validate.py campaigns/campaigns.json

aws s3 sync campaigns/images "s3://$BUCKET/$PREFIX/images" \
  --region eu-west-1 --profile "$PROFILE" ${DRYRUN[@]+"${DRYRUN[@]}"} \
  --exclude ".DS_Store" \
  --cache-control "public, max-age=31536000, immutable" --content-type image/png

aws s3 cp campaigns/campaigns.json "s3://$BUCKET/$PREFIX/campaigns.json" \
  --region eu-west-1 --profile "$PROFILE" ${DRYRUN[@]+"${DRYRUN[@]}"} \
  --cache-control "public, max-age=300" --content-type application/json
