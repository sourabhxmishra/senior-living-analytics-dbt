"""Generate fully synthetic senior-living data for Sunrise Valley Senior Living.

Sunrise Valley Senior Living is a fictional company. Every name, date and
amount produced here is invented with Faker and a fixed random seed, so the
output is reproducible and contains no real resident, employee or customer
data.

Usage:
    python scripts/generate_data.py                 # writes seeds/ + data/sample/
    python scripts/generate_data.py --out data/raw  # writes a larger raw copy
"""

from __future__ import annotations

import argparse
import csv
import random
from datetime import date, timedelta
from pathlib import Path

from faker import Faker

ANALYSIS_START = date(2023, 1, 1)
ANALYSIS_END = date(2024, 12, 31)

COMMUNITIES = [
    ("COM-001", "Sunrise Valley Austin", "Austin", "TX", date(2016, 4, 1)),
    ("COM-002", "Sunrise Valley Denver", "Denver", "CO", date(2017, 9, 15)),
    ("COM-003", "Sunrise Valley Phoenix", "Phoenix", "AZ", date(2015, 2, 1)),
    ("COM-004", "Sunrise Valley Portland", "Portland", "OR", date(2019, 6, 1)),
    ("COM-005", "Sunrise Valley Nashville", "Nashville", "TN", date(2018, 11, 1)),
    ("COM-006", "Sunrise Valley Charlotte", "Charlotte", "NC", date(2020, 3, 1)),
]

UNIT_TYPES = [("studio", 3200), ("one_bedroom", 4100), ("two_bedroom", 5400)]
CARE_LEVELS = ["independent_living", "assisted_living", "memory_care"]
CARE_PREMIUM = {"independent_living": 0, "assisted_living": 1400, "memory_care": 2600}
MOVE_OUT_REASONS = [
    "moved_to_family",
    "higher_level_of_care",
    "financial",
    "transferred_community",
    "deceased",
]
STAFF_ROLES = [
    ("caregiver", 19.50),
    ("nurse", 38.00),
    ("chef", 24.00),
    ("housekeeper", 17.50),
    ("maintenance_technician", 26.00),
    ("activities_coordinator", 22.00),
    ("community_manager", 45.00),
]


def daterange_stays(rng: random.Random):
    """Yield non-overlapping (move_in, move_out_or_None) stays for one unit."""
    cursor = date(2022, 6, 1) + timedelta(days=rng.randint(0, 330))
    while cursor <= ANALYSIS_END:
        length = rng.randint(200, 950)
        end = cursor + timedelta(days=length)
        if end > ANALYSIS_END:
            yield cursor, None
            return
        yield cursor, end
        cursor = end + timedelta(days=rng.randint(7, 60))


def generate(seed: int = 42) -> dict[str, list[dict]]:
    rng = random.Random(seed)
    fake = Faker("en_US")
    Faker.seed(seed)

    communities, units, residents, move_events, staff = [], [], [], [], []
    resident_seq = event_seq = staff_seq = 0

    for community_id, name, city, state, opened in COMMUNITIES:
        communities.append(
            {
                "community_id": community_id,
                "community_name": name,
                "city": city,
                "state": state,
                "opened_date": opened.isoformat(),
            }
        )
        unit_count = rng.randint(36, 48)
        for unit_no in range(1, unit_count + 1):
            unit_id = f"{community_id}-U{unit_no:03d}"
            unit_type, base_rate = rng.choice(UNIT_TYPES)
            care_level = rng.choices(CARE_LEVELS, weights=[5, 4, 2])[0]
            units.append(
                {
                    "unit_id": unit_id,
                    "community_id": community_id,
                    "unit_number": f"{100 + unit_no}",
                    "unit_type": unit_type,
                    "care_level": care_level,
                    "monthly_rate_usd": base_rate + CARE_PREMIUM[care_level] + rng.randint(-150, 150),
                }
            )
            for move_in, move_out in daterange_stays(rng):
                resident_seq += 1
                resident_id = f"RES-{resident_seq:05d}"
                birth = fake.date_of_birth(minimum_age=68, maximum_age=98)
                reason = rng.choice(MOVE_OUT_REASONS) if move_out else ""
                residents.append(
                    {
                        "resident_id": resident_id,
                        "first_name": fake.first_name(),
                        "last_name": fake.last_name(),
                        "birth_date": birth.isoformat(),
                        "gender": rng.choice(["female", "male"]),
                        "community_id": community_id,
                        "unit_id": unit_id,
                        "care_level": care_level,
                        "move_in_date": move_in.isoformat(),
                        "move_out_date": move_out.isoformat() if move_out else "",
                        "move_out_reason": reason,
                    }
                )
                event_seq += 1
                move_events.append(
                    {
                        "event_id": f"EVT-{event_seq:06d}",
                        "resident_id": resident_id,
                        "community_id": community_id,
                        "unit_id": unit_id,
                        "event_type": "move_in",
                        "event_date": move_in.isoformat(),
                        "event_reason": "new_resident",
                    }
                )
                if move_out:
                    event_seq += 1
                    move_events.append(
                        {
                            "event_id": f"EVT-{event_seq:06d}",
                            "resident_id": resident_id,
                            "community_id": community_id,
                            "unit_id": unit_id,
                            "event_type": "move_out",
                            "event_date": move_out.isoformat(),
                            "event_reason": reason,
                        }
                    )

        for _ in range(rng.randint(30, 42)):
            staff_seq += 1
            role, base_rate = rng.choice(STAFF_ROLES)
            hire = date(2021, 1, 1) + timedelta(days=rng.randint(0, 1400))
            termination = ""
            if rng.random() < 0.38:
                end = hire + timedelta(days=rng.randint(90, 1000))
                if end <= ANALYSIS_END:
                    termination = end.isoformat()
            staff.append(
                {
                    "staff_id": f"STF-{staff_seq:05d}",
                    "first_name": fake.first_name(),
                    "last_name": fake.last_name(),
                    "community_id": community_id,
                    "role": role,
                    "employment_type": rng.choices(["full_time", "part_time"], weights=[8, 2])[0],
                    "hire_date": hire.isoformat(),
                    "termination_date": termination,
                    "hourly_rate_usd": round(base_rate * rng.uniform(0.92, 1.15), 2),
                }
            )

    return {
        "communities": communities,
        "units": units,
        "residents": residents,
        "move_events": move_events,
        "staff": staff,
    }


def write_csv(rows: list[dict], path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", newline="", encoding="utf-8") as fh:
        writer = csv.DictWriter(fh, fieldnames=list(rows[0].keys()))
        writer.writeheader()
        writer.writerows(rows)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", default="seeds", help="Directory for full CSVs (default: seeds)")
    parser.add_argument("--sample-out", default="data/sample", help="Directory for 10-row samples")
    parser.add_argument("--seed", type=int, default=42)
    args = parser.parse_args()

    tables = generate(args.seed)
    for name, rows in tables.items():
        write_csv(rows, Path(args.out) / f"{name}.csv")
        write_csv(rows[:10], Path(args.sample_out) / f"{name}.csv")
        print(f"{name}: {len(rows)} rows -> {args.out}/{name}.csv")


if __name__ == "__main__":
    main()
