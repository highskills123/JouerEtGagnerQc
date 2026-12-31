"""Verify server-side durable ranked evidence without exporting account IDs."""
import argparse
import json
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument("server_data", type=Path)
parser.add_argument("evidence", type=Path)
parser.add_argument("size", type=int, choices=(1, 2, 4))
args = parser.parse_args()
files = list(args.server_data.rglob("vanguard-lab-accounts-v1.json.vanguard-elo"))
assert len(files) == 1
raw = json.loads(files[0].read_text())
assert raw["schema"] == 1 and raw["season"] == "vanguard-season-1"
assert len(raw["ledger"]) == 1, "Expected exactly one committed ranked match"
entry = raw["ledger"][0]
result = json.loads((args.evidence / "result.json").read_text())
ladder = json.loads((args.evidence / "ladder.json").read_text())
assert entry["size"] == args.size == result["team_size"]
assert entry["winner"] == result["winner"] and entry["scores"] == result["team_scores"]
assert entry["times"] == result["team_combat_ticks"] and entry["ticks"] == result["ticks"]
assert entry["variant"] == result.get("arena_variant", "classic")
assert len(entry["accounts"]) == len(set(entry["accounts"])) == 2 * args.size
assert len(ladder["rows"]) == args.size * 2 and sum(row["rating"] for row in ladder["rows"]) == 2000 * args.size
assert (args.evidence / "rating-receipt.json").is_file()
ordinary = json.loads((files[0].parent / "vanguard-lab-accounts-v1.json").read_text())
assert not ordinary["matches"]
assert all(row["rating"] == 1000 for row in ordinary["players"].values())
proof = {"season": raw["season"], "committed_matches": 1, "team_size": args.size,
         "authenticated_seats": 2 * args.size, "winner": entry["winner"],
         "scores": entry["scores"], "combat_ticks": entry["times"],
         "ordinary_td_unchanged": True}
(args.evidence / "durable-ranked-proof.json").write_text(json.dumps(proof, indent=2))
print("VANGUARD_RANKED_LEDGER PASS: exactly one persisted real result, independent Elo, ordinary TD unchanged (no account IDs exported)")
