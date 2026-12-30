class_name SiegeGrandEconomyMatch
extends SiegeWarEconomyMatch
## Same earned-gold dispatch/income safeguards, different map and wave
## structure. Isolated mode: no ranked points or paid advantages.
const GRAND_ECONOMY_RULESET:String="grand-ember-exchange-v1"
const GRAND_ECONOMY_TICKS:int=900*TICK_RATE
func _init(catalog:Dictionary)->void:
	super(catalog,4)
	grand_shared=true
	boards.clear()
	for side in range(2):boards.append(SiegeGrandEconomyBoard.new(catalog))
func tick_limit()->int:return GRAND_ECONOMY_TICKS
func wars_view(seat:int)->Dictionary:
	var view:=super(seat)
	if view.is_empty():return view
	view.ruleset=GRAND_ECONOMY_RULESET
	view.available=not finished and phase=="build" and int(view.next_wave) in range(2,SiegeGrandEconomyBoard.GRAND_ECONOMY_WAVES+1) and int(view.used)<MAX_SENDS_PER_SEAT and not forfeited.has(seat) and not ready.has(seat)
	return view
func finish(reason:String,forced:int=-2)->void:
	if finished:return
	super(reason,forced)
	result.ruleset=GRAND_ECONOMY_RULESET
	result["arena"]="grand_economy"
