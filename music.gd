extends Node
var enabled=true
var started=false
var web=OS.has_feature("web")
var volume=-6.0
var city_sound=AudioStreamPlayer.new()
func js(code):
    JavaScriptBridge.eval(code,true)
func _ready():
    if web:
        js("window.citySound=new Audio('city.mp3');window.citySound.loop=true;window.citySound.volume=0.5;")
        return
    add_child(city_sound)
    var stream=load("res://city.mp3")
    stream.loop=true
    city_sound.stream=stream
    city_sound.volume_db=volume
func start():
    started=true
    if not enabled: return
    if web: js("window.citySound.play()")
    else: city_sound.play()
func toggle():
    enabled=not enabled
    if enabled: start()
    elif web: js("window.citySound.pause()")
    else: city_sound.stop()
func test():
    enabled=true
    start()
func mix(_dt,_walking,inside):
    var target=-14.0 if inside else -6.0
    if target==volume: return
    volume=target
    if web: js("window.citySound.volume=%f"%db_to_linear(volume))
    else: city_sound.volume_db=volume
