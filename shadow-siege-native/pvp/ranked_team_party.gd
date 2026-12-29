class_name SiegeRankedTeamParty
extends RefCounted
## Server-owned invited squads. No credentials, messages, paid resources or
## rating changes live in the party itself. A queue never splits a full party.
const VALID_SIZES:Array[int]=[2,4]
const TTL_TICKS:int=30*300
const MAX_PARTIES:int=64
var parties:Dictionary={}
var members:Dictionary={}
var crypto:=Crypto.new()
func code_valid(code:String)->bool:
	if code.length()!=12:return false
	for i in range(code.length()):
		if code[i] not in "0123456789ABCDEF":return false
	return true
func account_valid(account:String)->bool:
	if account.length()!=32:return false
	for i in range(account.length()):
		if account[i] not in "0123456789abcdef":return false
	return true
func code_for(account:String)->String:return str(members.get(account,""))
func party_for(account:String)->Dictionary:
	var code:=code_for(account)
	return parties.get(code,{})
func create(account:String,size:int,tick:int)->Dictionary:
	if not account_valid(account) or size not in VALID_SIZES or members.has(account) or parties.size()>=MAX_PARTIES:return {}
	var code:=crypto.generate_random_bytes(6).hex_encode().to_upper()
	if not code_valid(code) or parties.has(code):return {}
	var row:Dictionary={"code":code,"size":size,"leader":account,"accounts":[account],"expires":tick+TTL_TICKS,"queued_since":-1,"mixed":false,"mixed_votes":[],"active":false,"notice":""}
	parties[code]=row;members[account]=code
	return row.duplicate(true)
func join(account:String,code:String,tick:int)->Dictionary:
	if not account_valid(account) or members.has(account) or not code_valid(code) or not parties.has(code):return {}
	var row:Dictionary=parties[code]
	if bool(row.active) or int(row.queued_since)>=0 or int(row.expires)<=tick or row.accounts.size()>=int(row.size):return {}
	row.accounts.append(account);members[account]=code;row.expires=tick+TTL_TICKS;row.notice=""
	return row.duplicate(true)
func leave(account:String,tick:int)->Dictionary:
	var code:=code_for(account)
	if code.is_empty():return {}
	var row:Dictionary=parties[code]
	if bool(row.active):return {}
	var affected:Array=row.accounts.duplicate()
	var canceled:bool=int(row.queued_since)>=0
	row.accounts.erase(account);row.mixed_votes.erase(account);members.erase(account);row.queued_since=-1;row.mixed=false
	if row.accounts.is_empty():parties.erase(code)
	else:
		if row.leader==account:row.leader=row.accounts[0]
		row.expires=tick+TTL_TICKS;row.notice="Squad search cancelled: a member left." if canceled else "A squad member left."
	return {"code":code,"affected":affected,"canceled":canceled}
func set_mixed(account:String,enabled:bool,tick:int)->bool:
	var row:=party_for(account)
	if row.is_empty() or bool(row.active) or int(row.queued_since)>=0 or int(row.expires)<=tick:return false
	if enabled and account not in row.mixed_votes:row.mixed_votes.append(account)
	elif not enabled:row.mixed_votes.erase(account)
	row.expires=tick+TTL_TICKS;row.notice=""
	return true
func all_mixed(row:Dictionary)->bool:
	return row.accounts.size()==int(row.size) and row.accounts.all(func(account):return account in row.mixed_votes)
func queue(account:String,mixed:bool,tick:int)->bool:
	var row:=party_for(account)
	if row.is_empty() or row.leader!=account or bool(row.active) or row.accounts.size()!=int(row.size) or int(row.expires)<=tick:return false
	# First request deliberately keeps its original choice and wait time.
	if int(row.queued_since)<0:
		if mixed and not all_mixed(row):return false
		row.queued_since=tick;row.mixed=mixed;row.expires=tick+TTL_TICKS;row.notice=""
	return true
func cancel(account:String,tick:int,notice:String="Squad search cancelled.")->bool:
	var row:=party_for(account)
	if row.is_empty() or int(row.queued_since)<0:return false
	# Any member may withdraw consent to a new match.
	row.queued_since=-1;row.mixed=false;row.expires=tick+TTL_TICKS;row.notice=notice
	return true
func start_match(code:String,tick:int)->Array:
	if not parties.has(code):return []
	var row:Dictionary=parties[code]
	if bool(row.active) or int(row.queued_since)<0 or int(row.expires)<=tick or row.accounts.size()!=int(row.size):return []
	row.active=true;row.queued_since=-1;row.mixed=false;row.notice=""
	return row.accounts.duplicate()
func finish_match(code:String,tick:int)->void:
	if not parties.has(code):return
	var row:Dictionary=parties[code];row.active=false;row.queued_since=-1;row.mixed=false;row.expires=tick+TTL_TICKS;row.notice=""
func expire(tick:int)->Array[Dictionary]:
	var expired:Array[Dictionary]=[]
	for code in parties.keys():
		var row:Dictionary=parties[code]
		if bool(row.active) or int(row.expires)>tick:continue
		expired.append({"code":code,"accounts":row.accounts.duplicate()})
		for account in row.accounts:members.erase(account)
		parties.erase(code)
	return expired
