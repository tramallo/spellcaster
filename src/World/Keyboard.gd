extends Node

var actions := {
	"move_forward": false,
	"move_backward": false,
	"move_left": false,
	"move_right": false,
	"run": false,
	"jump": false,
	"crouch": false,
	"action_0": false,
	"action_1": false,
	"action_2": false,
	"action_3": false,
	"action_4": false,
	"action_5": false,
}

func _input(event: InputEvent):
	if event is InputEventKey:
		# modifier keys
		if event.physical_keycode == KEY_SHIFT and not event.echo:
			actions["run"] = event.pressed
		elif not event.shift_pressed and not event.echo:
			actions["run"] = false
		if event.physical_keycode == KEY_CTRL and not event.echo:
			actions["crouch"] = event.pressed
		elif not event.ctrl_pressed and not event.echo:
			actions["crouch"] = false
		
		# standard keys
		if event.physical_keycode == KEY_W and not event.echo:
			actions["move_forward"] = event.pressed
		if event.physical_keycode == KEY_A and not event.echo:
			actions["move_left"] = event.pressed
		if event.physical_keycode == KEY_S and not event.echo:
			actions["move_backward"] = event.pressed
		if event.physical_keycode == KEY_D and not event.echo:
			actions["move_right"] = event.pressed
		if event.physical_keycode == KEY_SPACE and not event.echo:
			actions["jump"] = event.pressed
		if event.physical_keycode == KEY_1 and not event.echo:
			actions["action_0"] = event.pressed
		if event.physical_keycode == KEY_2 and not event.echo:
			actions["action_1"] = event.pressed
		if event.physical_keycode == KEY_3 and not event.echo:
			actions["action_2"] = event.pressed
		if event.physical_keycode == KEY_4 and not event.echo:
			actions["action_3"] = event.pressed
		if event.physical_keycode == KEY_5 and not event.echo:
			actions["action_4"] = event.pressed
		if event.physical_keycode == KEY_6 and not event.echo:
			actions["action_5"] = event.pressed

func _notification(event):
	if event == NOTIFICATION_APPLICATION_FOCUS_OUT:
		for action in actions.keys():
			actions[action] = false
