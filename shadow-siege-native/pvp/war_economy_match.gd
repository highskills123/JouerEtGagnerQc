class_name SiegeWarEconomyMatch
extends SiegeTowerWarsMatch
## Distinct custom game: legal enemy sends build a bounded personal
## in-game gold income rate, earned only on later cleared waves.
## No purchases, real currency, external rewards or ranked points.
const ECONOMY_RULESET:String="ember-exchange-economy-v1"
const INCOME_CAP:int=60
const ECONOMY_TICKS:int=720*TICK_RATE
const INCOME_STEP:Dictionary={"scout":12,"armor":16,"hound":20,"warden":22,"shield":17,"healer":24,"scarab":28}
var income_rates:Array[int]=[]
var income_paid:Array[int]=[]
var last_income_wave:int=0
func _init(catalog:Dictionary,size:int)->void:
	super(catalog,size)
	boards.clear()
	for side in range(2):boards.append(SiegeWarEconomyBoard.new(catalog,size))
	income_rates.resize(size*2);income_rates.fill(0)
	income_paid.resize(size*2);income_paid.fill(0)
func tick_limit()->int:return ECONOMY_TICKS
func submit(seat:int,command:Variant)->Dictionary:
	var response:=super(seat,command)
	# Only the genuine, already-paid, authoritative dispatch may invest.
	if response.get("ok",false) and response.has("receipt"):
		var kind:=str(response.receipt.kind)
		income_rates[seat]=mini(INCOME_CAP,income_rates[seat]+int(INCOME_STEP[kind]))
	return response
func advance_tick()->void:
	if finished:return
	var was_wave:=phase=="wave"
	super()
	# A completed wave earns once when both surviving teams enter build.
	# Terminal losses/wins, forfeiture, waiting, retries and pauses do not pay.
	if was_wave and phase=="build" and not finished:
		var completed:=mini(boards[0].wave,boards[1].wave)
		if completed<=last_income_wave:return
		last_income_wave=completed
		for seat in range(team_size*2):
			if forfeited.has(seat):continue
			var amount:=income_rates[seat]
			boards[team_of(seat)].seat_gold[seat%team_size]+=amount
			income_paid[seat]+=amount
func wars_view(seat:int)->Dictionary:
	var view:=super(seat)
	if view.is_empty():return view
	view.ruleset=ECONOMY_RULESET
	view.available=not finished and phase=="build" and int(view.next_wave) in range(2,SiegeWarEconomyBoard.ECONOMY_WAVES+1) and int(view.used)<MAX_SENDS_PER_SEAT and not forfeited.has(seat) and not ready.has(seat)
	view["income"]=income_rates[seat];view["income_paid"]=income_paid[seat];view["income_cap"]=INCOME_CAP
	view["income_steps"]=INCOME_STEP.duplicate()
	return view
func finish(reason:String,forced:int=-2)->void:
	if finished:return
	super(reason,forced);result.ruleset=ECONOMY_RULESET
