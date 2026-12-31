class_name SiegeLegionDraft
extends RefCounted
## Authored and isolated twelve-role pool. Random means five distinct
## eligible choices EACH wave, never a pay-to-reroll or persistent advantage.
const RANDOM:String="random"
const FREE:String="free"
const FULL_WAVES:int=30
const POOL:Array[String]=["vanguard","ranger","bulwark","arcanist","dawnkeeper","ironclad","windrunner","stormshot","frostbow","emberseer","spearwarden","runelord"]
const FRONTLINE:Array[String]=["vanguard","bulwark","ironclad","windrunner","spearwarden"]
const RANGED:Array[String]=["ranger","arcanist","stormshot","frostbow","emberseer","runelord"]
static func valid_policy(policy:String)->bool:return policy in [RANDOM,FREE]
static func role_names()->Array[String]:return POOL.duplicate()
static func roster()->Dictionary:
	var result:Dictionary={}
	for kind in POOL:result[kind]=SiegeVanguardBoard.role_spec(kind).duplicate(true)
	return result
static func shuffle(items:Array[String],rng:RandomNumberGenerator)->void:
	for i in range(items.size()-1,0,-1):
		var j:=rng.randi_range(0,i);var value:=items[i];items[i]=items[j];items[j]=value
static func roll(seed_value:int,wave:int,lane:int,salt:int=0)->Array[String]:
	# Opposite camps use the same corresponding-lane seed. No private
	# opponent stats, premium content, real-money action, or client input.
	var rng:=RandomNumberGenerator.new()
	rng.seed=(seed_value&0x7fffffff)+wave*104729+lane*13007+salt*7919
	var result:Array[String]=[FRONTLINE[rng.randi_range(0,FRONTLINE.size()-1)],RANGED[rng.randi_range(0,RANGED.size()-1)]]
	var others:=POOL.duplicate()
	for kind in result:others.erase(kind)
	shuffle(others,rng)
	for i in range(3):result.append(others[i])
	shuffle(result,rng);return result
static func choices(policy:String,seed_value:int,wave:int,lane:int)->Array[String]:
	if not valid_policy(policy) or wave not in range(1,FULL_WAVES+1) or lane not in range(4):return []
	if policy==FREE:return role_names()
	# Guarantee a meaningfully different set each subsequent round.
	var chosen:=roll(seed_value,1,lane)
	for number in range(2,wave+1):
		var previous:=chosen.duplicate();previous.sort()
		for salt in range(32):
			chosen=roll(seed_value,number,lane,salt)
			var sorted:=chosen.duplicate();sorted.sort()
			if sorted!=previous:break
		if chosen.all(func(k):return k in previous):
			# Deterministic last-resort replacement preserves front/ranged
			# by replacing a role with one of the same functional group.
			for i in range(chosen.size()):
				var group:=FRONTLINE if chosen[i] in FRONTLINE else RANGED
				for other in group:
					if other not in chosen:chosen[i]=other;break
				if not chosen.all(func(k):return k in previous):break
	return chosen
