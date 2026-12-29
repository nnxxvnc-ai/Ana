extends Node
var enabled=true
var started=false
var city_sound=AudioStreamPlayer.new()
func _ready():
    add_child(city_sound)
    city_sound.playback_type=AudioServer.PLAYBACK_TYPE_STREAM
    var stream=preload("res://city.mp3")
    stream.loop=true
    city_sound.stream=stream
    city_sound.volume_db=-6
func start():
    started=true
    if enabled: city_sound.play()
func toggle():
    enabled=not enabled
    if enabled: start()
    else: city_sound.stop()
func test():
    enabled=true
    start()
    city_sound.volume_db=0
    print("Driver: ",AudioServer.get_driver_name()," / Master mute: ",AudioServer.is_bus_mute(0))
func mix(dt,_walking,inside):
    if not started or not enabled: return
    city_sound.volume_db=move_toward(city_sound.volume_db,-14 if inside else -6,dt*12)
    if not city_sound.playing: start()
