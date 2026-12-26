extends SceneTree

# Sheets of the looks: godot --script res://tests/capture_garb.gd -- <mode> <picture.png>
# front, back: the clothes of every class. gear: with things found on the road.
# faces: the origins, man and woman. hair: the styles, front and back.
const Heroes = preload("res://heroes.gd")
const Visage = preload("res://visage.gd")
var CS
func _initialize(): run.call_deferred()
func run():
	CS = load("res://character_sheet.gd")
	var ids: Array = load("res://vocations.gd").ALL.keys()
	var a := OS.get_cmdline_user_args()
	var mode: String = a[0]
	var size := Vector2(230,340)
	var rows := []
	if mode in ["front","back"]:
		for i in ids.size(): rows.append([i%5,(i/3)%2,ids[i]])
	elif mode=="faces":
		size = Vector2(320,360)
		for s in 2:
			for o in 5: rows.append([o,s,"guerriero"])
	elif mode=="gear":
		for i in 14: rows.append([i%5,(i/3)%2,ids[[0,1,2,5,6,8,10,12,14,15,17,18,20,9][i]]])
	elif mode=="hair":
		size = Vector2(310,330)
		for turn in 2:
			for i in 10: rows.append([0,0 if i<4 or i==9 else 1,"monaco",i+1,turn])
	var columns := 7 if mode in ["front","back","gear"] else (10 if mode=="hair" else 5)
	var grid := GridContainer.new(); grid.columns = columns; root.add_child(grid)
	for row in rows:
		var p := Heroes.Portrait.new()
		p.path.origin = row[0]; p.path.choose(row[2])
		var l = Visage.plain(); l[0] = row[1]
		if mode=="hair":
			l[8] = row[3]; l[9] = [0,3,5,1,2,4,0,6,3,1][row[3]-1]
		p.path.visage = l
		if mode=="faces": p.path.choose("monaco")
		if mode=="gear":
			var n := rows.find(row)
			p.satchel.boots = 1 if n%2==0 else 0
			p.loot.worn[2] = [10,11,12,13,14][n%5] if n%3!=1 else -1
			p.loot.worn[3] = 15+n%4 if n%2==1 else -1
			p.loot.worn[4] = 19+n%4 if n%3==0 else -1
			p.loot.worn[1] = 7 if n%4==3 else -1
			p.path.ring = 1 if n%3==1 else -1
			p.path.worn = [0 if n%4==0 else -1,3 if n%5==2 else -1]
		CS.portrait(p,grid,size)
		if mode=="back": grid.get_child(-1).find_child("Preview",true,false).rotation.y = PI+.4
		if mode=="hair" and row[4]==1: grid.get_child(-1).find_child("Preview",true,false).rotation.y = PI+.6
		if mode in ["faces","hair"]: CS.approach(grid.get_child(-1))
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(Vector2(columns,ceili(rows.size()/float(columns)))*(size+Vector2(4,4)))
	for i in 12: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(a[1])
	quit()
