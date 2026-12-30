class_name SiegeRuneChallengeCode
extends RefCounted
## A deterministic, versioned local challenge descriptor. No account,
## score, inventory, network or paid randomness is encoded.
const PREFIX:="SS1"
const MIN_SEED:=1
const MAX_SEED:=2147483646
static func encode(mode:String,heroic:bool,seed:int)->String:
	if mode not in ["draft","fusion","spire"] or seed<MIN_SEED or seed>MAX_SEED:return ""
	var symbol:="D" if mode=="draft" else ("F" if mode=="fusion" else "A")
	return "%s-%s-%s-%d"%[PREFIX,symbol,"H" if heroic else "S",seed]
static func decode(raw:String)->Dictionary:
	var parts:=raw.strip_edges().to_upper().split("-")
	if parts.size()!=4 or parts[0]!=PREFIX or parts[1] not in ["D","F","A"] or parts[2] not in ["S","H"]:return {}
	var n:String=parts[3]
	if n.is_empty() or n.length()>10 or not n.is_valid_int():return {}
	var seed:=int(n)
	# Canonical unsigned seed prevents partial/signed/overflow decoding.
	if n!=str(seed) or seed<MIN_SEED or seed>MAX_SEED:return {}
	var mode:="draft" if parts[1]=="D" else ("fusion" if parts[1]=="F" else "spire")
	return {"mode":mode,"heroic":parts[2]=="H","seed":seed}
