extends SceneTree

var failed := false

func check(condition: bool, message: String):
	if not condition:
		push_error(message)
		failed = true

func _initialize():
	var game = preload("res://main.gd").new()
	game._ready()
	check(game.ready_ok and game.level.blocks.size()==489 and game.level.actors.size()==51,"Level records")
	check(game.feet==Vector2(58,536) and game.coins.size()==19,"Spawn and pickups")
	for i in range(50): game.step(1,false,false)
	check(is_equal_approx(game.speed.x,3),"Walk cap")
	game.feet = game.coins[0]+Vector2(0,15)
	game.step(0,false,false)
	check(game.collected>0,"Pickup")
	game.feet.y = 700
	game.step(0,false,false)
	check(game.feet==game.level.start and game.collected==0,"Fall reset")
	# Play the entire course without writing any game state.
	var attempts = game.attempts
	for segment in [[1,20,64],[1,12,41],[1,20,77],[1,20,73],[1,12,47],
			[1,20,65],[1,20,70],[1,20,76],[1,20,52],[1,20,68],[1,20,77],
			[1,20,52],[1,20,80],[1,20,65],[1,20,35],[1,20,67],[1,20,71],
			[1,20,62],[1,20,15]]:
		for j in range(segment[2]):
			game.step(1,j>=segment[0] and j<segment[0]+segment[1],true)
	check(game.won and game.attempts==attempts,"Full traversal")
	print("Position ",game.feet," after ",game.ticks," ticks. Passed: ",not failed)
	game.free()
	quit(1 if failed else 0)
