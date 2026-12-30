class_name SiegeGuardianRosterPaging
extends RefCounted
## Snap arrow paging to real laid-out card boundaries. Arbitrary pixel jumps
## can repeatedly skip a partly clipped guardian (particularly the fourth).
static func page(roster:ScrollContainer,direction:int)->void:
	if not is_instance_valid(roster) or direction==0:return
	var group:HBoxContainer
	for node in roster.get_children():
		if node is HBoxContainer:group=node;break
	if group==null:return
	var cards:Array[Control]=[]
	for node in group.get_children():
		if node is Control and node.visible:cards.append(node)
	if cards.is_empty():return
	var bar:=roster.get_h_scroll_bar()
	var offset:=float(roster.scroll_horizontal);var span:=float(bar.page)
	if span<=0:return
	var last:=maxf(0.0,bar.max_value-span)
	if direction>0:
		for c in cards:
			var at:=c.position.x
			if at>offset+.5 and c.position.x+c.size.x>offset+span+.5:
				roster.scroll_horizontal=roundi(minf(at,last));return
		roster.scroll_horizontal=roundi(last)
	else:
		var prior:Control
		for c in cards:
			if c.position.x<offset-.5:prior=c
		if prior==null:roster.scroll_horizontal=0;return
		var edge:=prior.position.x+prior.size.x
		var target:=prior.position.x
		for c in cards:
			if c.position.x<offset-.5 and edge-c.position.x<=span+.5:
				target=c.position.x;break
		roster.scroll_horizontal=roundi(target)
