extends Node
var g
var city_bus
func setup(game):
    g=game
    AudioServer.add_bus()
    city_bus=AudioServer.bus_count-1
    AudioServer.set_bus_name(city_bus,"City")
    var engine=load("res://sfx_engine.wav")
    engine.loop_mode=AudioStreamWAV.LOOP_FORWARD
    engine.loop_end=roundi(engine.get_length()*engine.mix_rate)
    for car in g.city.cars:
        player(car[0],engine,-4,24).play(randf()*2)
    var tram=load("res://tram.mp3")
    tram.loop=true
    player(g.city.tram,tram,-4,45).play()
func player(parent,stream,db,distance):
    var p=AudioStreamPlayer3D.new()
    p.stream=stream
    p.volume_db=db
    p.max_distance=distance
    p.unit_size=6
    p.bus="City"
    p.playback_type=AudioServer.PLAYBACK_TYPE_STREAM
    parent.add_child(p)
    return p
func tick(_dt):
    var inside=g.mode=="film" and not g.city.visible
    AudioServer.set_bus_volume_db(city_bus,-22.0 if inside else 0.0)
