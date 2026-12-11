"""Check campaigns.json before it is published: well-formed, dates valid, every cover file exists.

    python3 scripts/campaigns/validate.py campaigns/campaigns.json
"""

import datetime
import json
import os
import sys


def fail(message: str) -> None:
    sys.exit(f"campaigns.json: {message}")


def main(path: str) -> None:
    base = os.path.dirname(os.path.abspath(path))
    with open(path, encoding="utf-8") as handle:
        document = json.load(handle)

    campaigns = document.get("campaigns")
    if not isinstance(campaigns, list):
        fail("'campaigns' must be a list")

    seen = set()
    for campaign in campaigns:
        campaign_id = campaign.get("id")
        if not campaign_id or campaign_id in seen:
            fail(f"missing or duplicate id: {campaign_id!r}")
        seen.add(campaign_id)

        for key in ("start", "end"):
            if key in campaign:
                try:
                    datetime.date.fromisoformat(campaign[key])
                except ValueError:
                    fail(f"{campaign_id}: '{key}' must be YYYY-MM-DD, got {campaign[key]!r}")
        if "start" in campaign and "end" in campaign and campaign["start"] > campaign["end"]:
            fail(f"{campaign_id}: start is after end")

        for cover in campaign.get("covers", []):
            if cover.startswith(("/", "http")) or ".." in cover:
                fail(f"{campaign_id}: cover must be a relative path inside campaigns/, got {cover!r}")
            if not os.path.isfile(os.path.join(base, cover)):
                fail(f"{campaign_id}: file not found: {cover}")

    print(f"campaigns.json OK ({len(campaigns)} campaigns)")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "campaigns/campaigns.json")
