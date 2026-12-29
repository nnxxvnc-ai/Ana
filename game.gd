extends Node3D
const Person=preload("res://actor.gd")
const City=preload("res://city.gd")
const Shot=preload("res://cinema.gd")
var a=preload("res://art.gd").new()
var city=City.new()
var ana=Person.new()
var env=Environment.new()
@onready var sun=$Sun
@onready var cam=$Camera
var ui=preload("res://ui.gd").new()
var band=preload("res://music.gd").new()
var day=1
var minutes=480.0
var cash=45
var energy=100.0
var clean=80.0
var mood=65.0
var xp=0
var nights=0
var home=null
var church=null
var short_stay=0.0
var paid_until=0
var washed=0
var lesson=0
var stored=false
var car=null
var tip=null
var won=false
var mode="menu"
var focus=null
var ignore_id=-1
var shot=null
var near_label=""
var message=""
var left=0.0
var owed=0.0
var worked=0.0
var session=0.0
var yaw=0.0
var pitch=0.25
var dist=4.55
var vel=Vector3.ZERO
var finish_action=Callable()
var sfx=preload("res://sfx.gd").new()
func _ready():
	randomize()
	env.background_mode=Environment.BG_COLOR
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	$Sky.environment=env
	add_child(city)
	city.build(a)
	add_child(ana)
	ana.build(a)
	ana.position=Vector3(0,0,5.7)
	add_child(sfx)
	sfx.setup(self)
	add_child(band)
	$HUD.add_child(ui)
	ui.setup(self)
	lighting()
	follow()
	menu("Ana in Brussels   /   First Snow","Find a bed before 20:00. Work online to save €250 for your own room.\n\nWASD   Walk     Shift   Run     Right drag   Look     E   Interact\nM   City map     Space   Work     N   Night     V   Music",[["Begin winter",start]])
func start():
	band.start()
	say("Try the numbered doors. Ask locals for a lead or press M for places.",6)
func level(): return mini(5,1+floori(xp/4.0))
func carry(): return home==null and church==null and not stored and not won
func bed(): return nights>0 or church!=null or won
func workplace(): return home if home!=null else church
func say(t,d=3.6):
	message=t
	left=d
func menu(t,body,options):
	mode="menu"
	ui.menu(t,body,options)
func free_walk():
	mode="walk"
	ui.popup.hide()
	ignore_id=-1
func _unhandled_input(e):
	if e is InputEventMouseMotion and mode=="walk" and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		yaw-=e.relative.x*0.005
		pitch=clampf(pitch+e.relative.y*0.004,0.07,0.91)
	if e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_WHEEL_UP: dist=maxf(2.3,dist-0.45)
		if e.button_index==MOUSE_BUTTON_WHEEL_DOWN: dist=minf(7.6,dist+0.45)
	if not e is InputEventKey or not e.pressed or e.echo: return
	var key=e.physical_keycode
	if key==KEY_V: band.toggle()
	if key==KEY_T: band.test()
	if mode=="map" and key in [KEY_M,KEY_ESCAPE]:
		mode="walk"
		return
	if mode=="work" and key==KEY_SPACE:
		finish()
		return
	if mode!="walk": return
	match key:
		KEY_M: mode="map"
		KEY_E: interact()
		KEY_N: evening()
		KEY_SPACE: work()
func follow():
	var at=ana.position+Vector3(0,1.17,0)
	var off=Vector3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch))*dist
	var ray=PhysicsRayQueryParameters3D.create(at,at+off)
	var hit=get_world_3d().direct_space_state.intersect_ray(ray)
	cam.position=at+off if hit.is_empty() else hit.position-off.normalized()*0.14
	if cam.position.distance_to(at)>0.04: cam.look_at(at)
func _physics_process(dt):
	if mode!="walk": return
	var x=int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A))
	var z=int(Input.is_physical_key_pressed(KEY_S))-int(Input.is_physical_key_pressed(KEY_W))
	var move=Vector3(x,0,z).normalized().rotated(Vector3.UP,yaw)
	var run=Input.is_physical_key_pressed(KEY_SHIFT)
	var speed=(2.24 if carry() else 3.03)*(1.43 if run else 1.0)*(0.7 if energy<20 else 1.0)
	vel=vel.move_toward(move*speed,dt*15)
	var before=ana.global_position
	for part in [Vector3(vel.x,0,0),Vector3(0,0,vel.z)]:
		if city.can_move(ana.position+part*dt,ana.position): ana.position+=part*dt
	var step=ana.position-before
	if step.length()>0.0001:
		ana.rotation.y=lerp_angle(ana.rotation.y,atan2(-step.x,-step.z),minf(1,dt*12))
		energy=maxf(0,energy-step.length()*(0.127 if carry() else 0.072)*(1.42 if run else 1))
	ana.stride(dt,step.length()/dt,carry(),clean<25)
	follow()
func lighting():
	var daylit=clampf(minf((minutes-360)/135.0,(1210-minutes)/205.0),0,1)
	env.background_color=Color("182439").lerp(Color("96b1c4"),daylit)
	env.ambient_light_color=Color("b9cbea")
	env.ambient_light_energy=0.34+0.20*daylit
	sun.light_color=Color("ffe2be")
	sun.light_energy=0.08+0.69*daylit
func tick(t):
	minutes=minf(1440,minutes+t)
	clean=maxf(0,clean-t*0.035)
	energy=maxf(0,energy-t*0.014)
	if short_stay>0:
		short_stay=maxf(0,short_stay-t)
		if short_stay<0.001:
			short_stay=0
			home=null
			say("The two-hour visit is over.")
func _process(dt):
	dt=minf(0.1,dt)
	left=maxf(0,left-dt)
	ui.refresh()
	sfx.tick(dt)
	band.mix(dt,mode=="walk" and vel.length()>0.2,mode=="work" or mode=="film")
	if mode=="film":
		if shot.k in ["bench","eat"]:
			var duration_min=35.0 if shot.k=="bench" else 10.0
			var part_time=minf(dt,maxf(0.0,shot.length_sec-shot.timer))
			tick(part_time*duration_min/shot.length_sec)
			lighting()
			city.tick(dt,ana.position,minutes)
		shot.animate(dt)
		if shot.timer>=shot.length_sec:
			var action=finish_action
			end_shot()
			action.call()
		return
	if mode=="work":
		shot.animate(dt)
		var how=minf(dt*12,minf(360-worked,1440-minutes))
		if short_stay>0: how=minf(how,short_stay)
		worked+=how
		owed+=how/4.0
		session+=how
		tick(how)
		if worked>=359.999 or home==null and shot.k!="chapel" or minutes>=1439.999 or energy<=0: finish()
		return
	if mode!="walk": return
	tick(dt*2)
	lighting()
	if energy<=0 or minutes>=1439.999:
		sleep_now()
		return
	city.tick(dt,ana.position,minutes)
	locate()
func locate():
	focus=null
	near_label=""
	var best=2.43
	for p in city.places:
		var d=ana.position.distance_to(p.pos)
		if d>best or d>(2.43 if p.kind=="car" else 1.93): continue
		if p.id==ignore_id: continue
		var act=p.title
		if p==workplace(): act="Return to work"
		else:
			match p.kind:
				"house":
					if home!=null or church!=null or won or minutes>=1200 or p.used==day: continue
					act="Knock at "+p.title
				"church":
					if home!=null or bed() or p.used==day: continue
					act="Ask for a shelter bed"
				"car":
					if minutes<1200 or bed() or car!=null or p.used==day: continue
					act="Check parked car"
				"person":
					if p.used==day or not p.actor.visible: continue
					act="Ask about a room"
				"storage":
					if not stored and not carry(): continue
					act="Collect suitcase" if stored else "Leave suitcase"
				"gym":
					if washed==day: continue
					act="Take a shower"
				"ice":
					if p.used==day: continue
					act="Order ice cream in French"
				"school":
					if lesson==day or level()>=5: continue
					act="Language school"
		focus=p
		best=d
		near_label="E    /    "+act
	if ignore_id>=0 and ana.position.distance_to(city.places[ignore_id].pos)>2.1: ignore_id=-1
func film(kind,secs,action,p=null):
	mode="film"
	finish_action=action
	left=0
	vel=Vector3.ZERO
	ui.popup.hide()
	ana.hide()
	city.visible=kind in ["bench","talk","door","street","eat"]
	if kind=="talk": p.actor.hide()
	shot=Shot.new()
	add_child(shot)
	shot.length_sec=secs
	shot.setup(self,kind,p)
	ui.refresh()
func end_shot():
	shot.close()
	shot=null
	city.show()
	ana.show()
	cam.make_current()
	lighting()
	mode="walk"
	near_label=""
	focus=null
func interact():
	locate()
	if focus==null: return
	var p=focus
	ignore_id=p.id
	if p==workplace():
		work()
		return
	match p.kind:
		"house":
			p.used=day
			if not p.home:
				tick(8)
				say("Nobody home. Even the cat is out.")
			else: film("door",3.6,deal.bind(p),p)
		"person":
			p.used=day
			film("talk",3.6,ask.bind(p),p)
		"bench": film("bench",8,recover,p)
		"car":
			p.used=day
			tick(12)
			if p.home: car=p
			say("An unlocked car. Press N to sleep." if p.home else "Locked. Try the next one.")
		"church":
			p.used=day
			tick(15)
			if randf()<(0.76 if minutes<1080 else 0.35):
				church=p
				home=null
				short_stay=0
				work()
			else: say("All shelter beds are taken today.")
		"school":
			if minutes<540 or minutes>1035: say("French school: 09:00 to 18:00. Allow 45 minutes.")
			else: menu("French school","One lesson a day. Four XP improve your social skill.",[["Basics  /  45 min  /  +1 XP  /  €5",study.bind(5,45,1)],["Conversation  /  90 min  /  +3 XP  /  €12",study.bind(12,90,3)],["Intensive  /  180 min  /  +6 XP  /  €25",study.bind(25,180,6)]])
		"gym":
			if day<=paid_until: shower(0,0)
			else: menu("Fitness club","Choose a shower pass.",[["Day  /  €7",shower.bind(7,1)],["Week  /  €25",shower.bind(25,7)],["Month  /  €55",shower.bind(55,30)]])
		"bar": menu("The Lambic Bar","Warm lights and a seat by the brass taps.",[["Local lambic  /  €6",drink.bind(6,22)],["Coffee  /  €3",drink.bind(3,14)],["Sit for free",drink.bind(0,7)]])
		"bakery": menu("Winter Bakery","Fresh bread, hot sausage, mustard.",[["Hot dog  /  +35 energy  /  €5",food.bind(p,5)]])
		"ice": menu("Ice cream cart","Practice your order: Une boule de vanille, s'il vous plaît!",[["Vanilla cone  /  +1 XP  /  €3",food.bind(p,3)]])
		"storage":
			if stored: luggage()
			else: menu("Station lockers","Collect your bag here at any time.",[["Store suitcase  /  €5",luggage]])
func pay(price):
	if price>cash:
		say("Not enough money.")
		return false
	cash-=price
	return true
func luggage():
	if not stored and not pay(5): return
	stored=not stored
	tick(6)
	say("Suitcase in storage." if stored else "Suitcase collected.")
func food(p,price):
	if not pay(price): return
	if p.kind=="ice": p.used=day
	film("eat",6,finish_food.bind(p),p)
func finish_food(p):
	if p.kind=="ice":
		xp+=1
		mood=minf(100,mood+10)
		say("One scoop, perfect pronunciation. +1 XP")
	else:
		energy=minf(100,energy+35)
		say("Hot dog! +35 energy")
func shower(price,days):
	if not pay(price): return
	if days: paid_until=day+days-1
	film("shower",9,fresh)
func fresh():
	tick(35)
	washed=day
	clean=100
	energy=minf(100,energy+9)
	say("Fresh and warm again.")
func recover():
	energy=minf(100,energy+20)
	mood=minf(100,mood+8)
	say("A little rest and a tiny cat.")
func drink(price,bonus):
	if not pay(price): return
	if price==6: film("bar",6,relax.bind(bonus))
	else: relax(bonus)
func relax(bonus):
	tick(40)
	mood=minf(100,mood+bonus)
	energy=minf(100,energy+7)
	if randf()<0.32: recommend()
	else: say("A warm corner of Brussels. Mood +"+str(bonus))
func study(price,t,n):
	if minutes+t>1080:
		say("This class would run past closing time.")
		return
	if not pay(price): return
	lesson=day
	film("school",6,learn.bind(t,n))
func learn(t,n):
	tick(t)
	xp+=n
	say("Lesson complete. +%d XP  /  Social level %d"%[n,level()])
func ask(p):
	p.actor.show()
	tick(12)
	xp+=1
	if randf()<0.23+0.065*level()+0.0013*clean: recommend()
	else: say("No spare rooms, but your French is improving. +1 XP")
func recommend():
	var list=city.places.filter(func(p): return p.kind=="house" and p.home and p.used!=day)
	if list.is_empty():
		say("No more leads today.")
		return
	tip=list.pick_random()
	say("Try "+tip.title+". Your referral is marked on M.",6)
func deal(p):
	tick(22)
	var chance=0.14+(level()-1)*0.105+clean*0.002+mood*0.0009+(0.24 if tip==p else 0)-(0.18 if clean<40 else 0)-(0.1 if energy<25 else 0)
	if tip==p: tip=null
	xp+=1
	if randf()>clampf(chance,0.06,0.9):
		mood=maxf(0,mood-5)
		say(["No spare bed. The suitcase is back on tour.","No luck. At least you made them smile."].pick_random())
		return
	home=p
	var roll=randf()
	nights=0 if roll<0.22 else (1 if roll<0.75 else 2)
	short_stay=120 if nights==0 else 0
	mood=minf(100,mood+20)
	work()
func work():
	var office=workplace()
	if office==null or ana.position.distance_to(office.pos)>2.5:
		say("Return to your accommodation first.")
		return
	if worked>=359.999 or minutes>=1439.999 or energy<=0:
		say("No more assignments today.")
		return
	film("chapel" if home==null else "office",360,Callable())
	session=0
	mode="work"
func finish():
	if mode!="work": return
	end_shot()
	var wage=floori(owed+0.00001)
	cash+=wage
	owed=maxf(0,owed-wage)
	say("Session complete. +€%d"%wage)
	if not won and cash>=250:
		won=true
		if not home: home=city.places.filter(func(p): return p.kind=="house")[0]
		short_stay=0
		church=null
		nights=30
		menu("A room of your own!","Day %d. You saved €250. Time to unpack."%day,[["Keep exploring",free_walk]])
func evening():
	if minutes<1200: menu("Skip to 20:00?","Home visits end at 20:00. A two-hour stay is not a bed.",[["Skip to evening",skip]])
	else: menu("Tonight   /   "+bed_name(),"Sleep until 08:00?",[["Sleep until morning",sleep_now]])
func bed_name():
	if won: return "My room"
	if nights: return str(nights)+" night(s)"
	if church: return "Church"
	if car: return "Car"
	return "No bed"
func skip(): tick(1200-minutes)
func sleep_now():
	if energy<=0 and not bed():
		car=null
		film("street",9,morning)
	elif bed(): morning()
	elif car: film("car",9,morning)
	else: film("street",9,morning)
func morning():
	var note=""
	if won or nights>0:
		ana.position=home.pos
		energy=100
		note="A quiet night indoors."
		if not won: nights-=1
	elif church:
		ana.position=church.pos
		energy=78
		note="A bed at St. Anne's."
	elif car:
		ana.position=car.pos+Vector3(0,0,1.62)
		var angry=randf()<0.43
		energy=34 if angry else 57
		note="The owner came back. You had to leave." if angry else "A cold night on the back seat."
	else:
		energy=26
		note="A rough night outdoors. Find warmth today."
	if not nights and not won: home=null
	clean=maxf(0,clean-(12 if washed==day else 30))
	church=null
	tip=null
	car=null
	worked=0
	short_stay=0
	day+=1
	minutes=480
	for p in city.places: p.home=randf()<(0.45 if p.kind=="car" else 0.76)
	lighting()
	menu("Day %d   /   08:00"%day,note+"    "+bed_name(),[["Start the day",free_walk]])
