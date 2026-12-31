class_name SiegeVanguardLadder
extends RefCounted
## Independent server-only seasonal Vanguard ranking. Identity is borrowed
## from the authenticated account store, never its ordinary TD rating.
## The durable ledger is replayed on load; derived profiles are not trusted.
const SEASON: String = "vanguard-season-1"
const K: int = 32
const MAX_ENTRIES: int = 12000
const MAX_BYTES: int = 8 * 1024 * 1024
const MODES: Array[int] = [1, 2, 4]
var identity: SiegeRankedLadder
var path: String
var healthy: bool = true
var modes: Dictionary = {"1": {}, "2": {}, "4": {}}
var ledger: Array = []
var match_ids: Dictionary = {}
var recent: Dictionary = {"1": {}, "2": {}, "4": {}}

func _init(accounts: SiegeRankedLadder, store_path: String) -> void:
	identity = accounts
	path = store_path
	if not identity.healthy:
		healthy = false
		return
	if not FileAccess.file_exists(path): return
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() > MAX_BYTES:
		healthy = false
		return
	var raw = JSON.parse_string(file.get_as_text())
	if not raw is Dictionary or raw.get("season") != SEASON or raw.get("schema") != 1 or not raw.get("ledger") is Array or raw.ledger.size() > MAX_ENTRIES:
		healthy = false
		return
	for row in raw.ledger:
		if not valid_entry(row) or match_ids.has(row.id):
			healthy = false
			modes = {"1": {}, "2": {}, "4": {}}
			ledger.clear()
			match_ids.clear()
			recent = {"1": {}, "2": {}, "4": {}}
			return
		var changes := apply_entry(modes, row)
		append_history(row, changes)
		ledger.append(row)
		match_ids[row.id] = true

static func integer(value: Variant, lo: int, hi: int) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and floorf(float(value)) == float(value) and value >= lo and value <= hi

func valid_entry(row: Variant) -> bool:
	if not row is Dictionary or row.size() != 10 or not row.get("id") is String or row.id.length() != 32: return false
	for letter in row.id:
		if letter not in "0123456789abcdef": return false
	if not integer(row.get("size"), 1, 4) or int(row.size) not in MODES: return false
	var size := int(row.size)
	if not row.get("accounts") is Array or row.accounts.size() != size * 2: return false
	var seen := {}
	for account in row.accounts:
		if not account is String or not identity.players.has(account) or seen.has(account): return false
		seen[account] = true
	if row.get("variant") != "classic" and (row.get("variant") != SiegeVanguardBoard.PORTRAIT_DUEL or size != 1): return false
	if not integer(row.get("ticks"), 1, SiegeVanguardMatch.VANGUARD_TICKS) or not integer(row.get("winner"), -1, 1): return false
	if not row.get("scores") is Array or row.scores.size() != 2 or not row.get("times") is Array or row.times.size() != 2: return false
	for side in range(2):
		var score = row.scores[side]
		if not score is Array or score.size() != 3 or not integer(score[0], 0, SiegeVanguardBoard.WAVES) or not integer(score[1], 0, 10 * size) or not integer(score[2], 0, 1000000) or not integer(row.times[side], 0, int(row.ticks)): return false
	if not row.get("forfeited") is Array or row.forfeited.size() > size * 2: return false
	seen.clear()
	var remaining := [size, size]
	for seat in row.forfeited:
		if not integer(seat, 0, size * 2 - 1) or seen.has(int(seat)): return false
		seen[int(seat)] = true
		remaining[0 if int(seat) < size else 1] -= 1
	# Terminal outcomes must follow the simulation's actual decision order.
	# A complete team abandonment precedes timeout and board scoring.
	# No invalid-state/internal-error result earns rank.
	var reason = row.get("reason")
	if reason == "team_forfeit":
		return (remaining[0] == 0 or remaining[1] == 0) and int(row.winner) == (-1 if remaining[0] == remaining[1] else (1 if remaining[0] == 0 else 0))
	if remaining[0] == 0 or remaining[1] == 0: return false
	if reason not in ["battle_complete", "combat_time", "timeout"]: return false
	if reason == "timeout" and int(row.ticks) != SiegeVanguardMatch.VANGUARD_TICKS: return false
	# Match the actual Tower Wars/Vanguard authority: raw KOs are
	# informational only; a rival who was sent extra enemies must NOT
	# gain rank because that adds targets. The real result compares only
	# cleared waves, shrine life, then combat time if both finish.
	for index in range(2):
		if int(row.scores[0][index]) != int(row.scores[1][index]):
			return reason != "combat_time" and int(row.winner) == (0 if int(row.scores[0][index]) > int(row.scores[1][index]) else 1)
	if int(row.scores[0][0]) == SiegeVanguardBoard.WAVES and int(row.times[0]) != int(row.times[1]):
		return reason == "combat_time" and int(row.winner) == (0 if int(row.times[0]) < int(row.times[1]) else 1)
	return reason != "combat_time" and int(row.winner) == -1

func defaults() -> Dictionary:
	return {"rating": 1000, "wins": 0, "losses": 0, "draws": 0, "streak": 0, "best_streak": 0}

func apply_entry(groups: Dictionary, row: Dictionary) -> Array[int]:
	var size := int(row.size)
	var group: Dictionary = groups[str(size)]
	var totals: Array[int] = [0, 0]
	var floor_rating: Array[int] = [1000000, 1000000]
	var ceiling_rating: Array[int] = [0, 0]
	for seat in range(size * 2):
		var account: String = row.accounts[seat]
		if not group.has(account): group[account] = defaults()
		var side := 0 if seat < size else 1
		var rating := int(group[account].rating)
		totals[side] += rating
		floor_rating[side] = mini(floor_rating[side], rating)
		ceiling_rating[side] = maxi(ceiling_rating[side], rating)
	var expected := 1.0 / (1.0 + pow(10.0, float(totals[1] - totals[0]) / float(size) / 400.0))
	var actual := 0.5 if int(row.winner) == -1 else (1.0 if int(row.winner) == 0 else 0.0)
	var delta := clampi(roundi(K * (actual - expected)), -mini(floor_rating[0], 1000000 - ceiling_rating[1]), mini(floor_rating[1], 1000000 - ceiling_rating[0]))
	var changes: Array[int] = []
	for seat in range(size * 2):
		var stats: Dictionary = group[row.accounts[seat]]
		var side := 0 if seat < size else 1
		var change := delta if side == 0 else -delta
		stats.rating += change
		changes.append(change)
		var key := "draws" if int(row.winner) == -1 else ("wins" if int(row.winner) == side else "losses")
		stats[key] += 1
		# Streaks are reconstructed in chronological ledger order, not
		# guessed from the separate six-row display window.
		if key=="wins":
			stats.streak=maxi(0,int(stats.streak))+1
			stats.best_streak=maxi(int(stats.best_streak),int(stats.streak))
		elif key=="losses":stats.streak=mini(0,int(stats.streak))-1
		else:stats.streak=0
	return changes

# Short derived per-account history reconstructed only from committed
# entries, including results after a player was disconnected.
func append_history(row: Dictionary, changes: Array[int]) -> void:
	var size := int(row.size)
	var group: Dictionary = recent[str(size)]
	for seat in range(size * 2):
		var account: String = row.accounts[seat]
		var side := 0 if seat < size else 1
		if not group.has(account): group[account] = []
		var rows: Array = group[account]
		rows.push_front({"outcome": "draw" if int(row.winner) == -1 else ("win" if int(row.winner) == side else "loss"), "variant": row.variant, "own_score": row.scores[side].map(func(value):return int(value)), "rival_score": row.scores[1-side].map(func(value):return int(value)), "reason": row.reason, "delta": changes[seat], "rating_after": int(modes[str(size)][account].rating)})
		if rows.size() > 6: rows.resize(6)
func personal_history(size: int, id: String) -> Array:
	if not healthy or not identity.healthy or size not in MODES or not identity.players.has(id): return []
	return recent[str(size)].get(id, []).duplicate(true)

func profile(size: int, id: String) -> Dictionary:
	if not healthy or not identity.healthy or size not in MODES or not identity.players.has(id): return {}
	var stats: Dictionary = modes[str(size)].get(id, defaults()).duplicate()
	stats.erase("streak");stats.erase("best_streak")
	stats["name"] = identity.public_profile(id).name
	stats["tier"] = identity.tier(int(stats.rating))
	stats["size"] = size
	return stats

func leaderboard(size: int, limit: int = 100) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	if not healthy or not identity.healthy or size not in MODES: return rows
	for id in modes[str(size)]:
		var row := profile(size, str(id))
		if not row.is_empty(): rows.append(row)
	rows.sort_custom(func(a: Dictionary, b: Dictionary): return a.rating > b.rating if a.rating != b.rating else a.name.to_lower() < b.name.to_lower())
	rows.resize(mini(rows.size(), clampi(limit, 0, 100)))
	for index in range(rows.size()): rows[index]["position"] = index + 1
	return rows

static func promotion_target(rating:int)->Dictionary:
	for threshold in [[1150,"SILVER"],[1300,"GOLD"],[1500,"PLATINUM"],[1700,"DIAMOND"],[1900,"MASTER"]]:
		if rating<int(threshold[0]):return {"threshold":int(threshold[0]),"next_tier":str(threshold[1]),"remaining":int(threshold[0])-rating}
	return {"threshold":1900,"next_tier":"MASTER","remaining":0}

# Exactly the same ordering as the public table, including players outside
# the returned 30 rows. Unplayed accounts do not occupy a ranked place.
func personal_standing(size:int,id:String)->Dictionary:
	if not healthy or not identity.healthy or size not in MODES or not identity.players.has(id):return {}
	var group:Dictionary=modes[str(size)]
	var stats:Dictionary=group.get(id,defaults())
	var position:=0
	if group.has(id):
		position=1
		var my_name:=str(identity.public_profile(id).name).to_lower()
		for other in group:
			var rating:=int(group[other].rating)
			if rating>int(stats.rating) or (rating==int(stats.rating) and str(identity.public_profile(other).name).to_lower()<my_name):position+=1
	var target:=promotion_target(int(stats.rating))
	return {"position":position,"population":group.size(),"played":int(stats.wins)+int(stats.losses)+int(stats.draws),"streak":int(stats.streak),"best_streak":int(stats.best_streak),"threshold":target.threshold,"next_tier":target.next_tier,"remaining":target.remaining}

func record_match(match_id: String, accounts: Array, game: SiegeVanguardMatch) -> Array[int]:
	# Trusted ranked host only. A private room or offline practice must never
	# call this; no public or client supplied score/result operation exists.
	if not healthy or not identity.healthy or ledger.size() >= MAX_ENTRIES or match_ids.has(match_id) or game == null or not game.finished or game.support_roster or game.get_script() != preload("res://pvp/vanguard_match.gd"): return []
	var row := {"id": match_id, "size": game.team_size, "accounts": accounts.duplicate(), "variant": game.arena_variant, "ticks": game.tick, "winner": game.winner, "scores": [game.score(game.boards[0]), game.score(game.boards[1])], "times": game.combat_ticks.duplicate(), "forfeited": game.forfeited.keys(), "reason": game.result.get("reason")}
	# Exact ten fields, validated below; no client result dictionary is used.
	if not valid_entry(row): return []
	var next := modes.duplicate(true)
	var changes := apply_entry(next, row)
	var next_ledger := ledger.duplicate()
	next_ledger.append(row)
	var payload := JSON.stringify({"schema": 1, "season": SEASON, "ledger": next_ledger})
	if payload.to_utf8_buffer().size() > MAX_BYTES: return []
	var temporary := path + ".tmp"
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null: return []
	file.store_string(payload)
	file.flush()
	var error := file.get_error()
	file.close()
	if error != OK or DirAccess.rename_absolute(ProjectSettings.globalize_path(temporary), ProjectSettings.globalize_path(path)) != OK: return []
	modes = next
	ledger = next_ledger
	match_ids[match_id] = true
	append_history(row, changes)
	return changes
