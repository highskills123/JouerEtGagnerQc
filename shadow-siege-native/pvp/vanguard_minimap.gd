class_name SiegeVanguardMinimap
extends SiegeSharedMinimap
## Reuses read-only actual camera/raid/boss/shrine overview; the moving
## roster is shown from genuine accepted own-team fighter positions.
func setup(board:SiegeSharedArena)->void:
	super(board);tooltip_text="Tap map to move camera. Colored squares are your team's living fighters."
func marker_rows()->Array[Dictionary]:
	var rows:=super()
	if not is_instance_valid(arena):return rows
	for f in arena.state.get("fighters",[]):
		if float(f.hp)<=0:continue
		rows.append({"kind":"guardian","fighter_id":int(f.id),"role":str(f.kind),"owner":int(f.owner),"point":map_point(Vector2(float(f.at[0]),float(f.at[1])))})
	return rows
