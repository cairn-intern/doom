module core

// Movement must match Doom's tables: forward 25 walk / 50 run, strafe
// 24 / 40, turn 640 / 1280 with a 320 slow-turn ramp. The joystick path
// is driven here through the real g_add_joystick.

fn move_test_joy(forward_axis int, side_axis int, turn_axis int, run bool) TicCmd {
	joy_clear()
	for i in 0 .. joy_max_buttons {
		joy_buttons[i] = false
	}
	joy_axes[joy_axis_move_y] = forward_axis
	joy_axes[joy_axis_move_x] = side_axis
	joy_axes[joy_axis_turn] = turn_axis
	joy_axes[joy_axis_run] = if run { 1000 } else { -32767 }
	joy_axes[joy_axis_fire] = -32767
	joy_axes[joy_axis_pad_x] = 0
	joy_axes[joy_axis_pad_y] = 0
	mut cmd := TicCmd{}
	g_add_joystick(mut cmd)
	return cmd
}

fn test_joystick_walk_speeds_match_doom() {
	cmd := move_test_joy(-32767, 32767, -32767, false)
	assert cmd.forwardmove == 25, 'walk forward ${cmd.forwardmove}, want 25'
	assert cmd.sidemove == 24, 'walk strafe ${cmd.sidemove}, want 24'
	assert cmd.angleturn == 640, 'walk turn ${cmd.angleturn}, want 640'
}

fn test_keyboard_move_speeds_match_doom() {
	fwd, side := g_move_speeds(false)
	assert fwd == 25 && side == 24, 'walk ${fwd}/${side}, want 25/24'
	rfwd, rside := g_move_speeds(true)
	assert rfwd == 50 && rside == 40, 'run ${rfwd}/${rside}, want 50/40'
}

fn test_turn_speed_has_slow_ramp() {
	turnheld = 0
	// The first held tics turn at the slow speed.
	for _ in 0 .. 5 {
		assert g_turn_speed(false, true) == 320
	}
	// Then the full walk or run speed.
	assert g_turn_speed(false, true) == 640
	assert g_turn_speed(true, true) == 1280
	// Releasing the key restarts the ramp.
	_ = g_turn_speed(false, false)
	assert turnheld == 0
	assert g_turn_speed(false, true) == 320
	turnheld = 0
}

fn test_joystick_run_speeds_match_doom() {
	cmd := move_test_joy(-32767, 32767, -32767, true)
	assert cmd.forwardmove == 50, 'run forward ${cmd.forwardmove}, want 50'
	assert cmd.sidemove == 40, 'run strafe ${cmd.sidemove}, want 40'
	assert cmd.angleturn == 1280, 'run turn ${cmd.angleturn}, want 1280'
}
