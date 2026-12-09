module core

import os

// End-to-end checks on the shareware E1M1: the keyboard command reaches the
// player, the player moves the way it faces at a sane speed, and the renderer
// covers every screen column from any direction.

fn e1m1_start() {
	wad_path := os.join_path(os.dir(@FILE), '..', 'wads', 'doom1.wad')
	assert os.is_file(wad_path), 'missing ${wad_path}'
	boot()
	r_init()
	d_iwad_init(wad_path)
	i_set_window_enabled(false)
	i_set_dump_frames(false)
	mut wad := load_wad_with_options(wad_path, true, true) or { panic(err) }
	render_demo_frame(mut wad)
	d_handle_game_action()
	assert gamestate == .level
	assert players[0].mo != unsafe { nil }
}

// Runs tics the way the game loop does, with a fixed command for player 0.
fn run_tics(n int, forward i8, side i8, turn i16) {
	for _ in 0 .. n {
		netcmds[0].forwardmove = forward
		netcmds[0].sidemove = side
		netcmds[0].angleturn = turn
		loop_interface.run_tic(netcmds, playeringame)
		gametic++
	}
}

fn test_play_e1m1() {
	e1m1_start()

	// The start faces north (a quarter turn).
	x0 := players[0].mo.x
	y0 := players[0].mo.y
	assert players[0].mo.angle == ang90

	// Standing still stays still.
	run_tics(10, 0, 0, 0)
	assert players[0].mo.x == x0
	assert players[0].mo.y == y0

	// Walking forward moves north. Doom's walk tops out near 8.3 units per
	// tic; accelerating from rest that covers about 95 units in 20 tics.
	run_tics(20, 25, 0, 0)
	dx := int(players[0].mo.x - x0) >> frac_bits
	dy := int(players[0].mo.y - y0) >> frac_bits
	assert dx >= -1 && dx <= 1, 'walked sideways: dx=${dx}'
	assert dy > 85 && dy < 105, 'forward distance off: dy=${dy}'

	// Letting go of the key coasts to a stop.
	run_tics(60, 0, 0, 0)
	assert players[0].mo.momx == 0
	assert players[0].mo.momy == 0

	// Turning left adds exactly the commanded angle each tic.
	run_tics(10, 0, 0, 1280)
	assert players[0].mo.angle == ang90 + u32(10 * 1280) << 16

	// Strafing right while facing north moves east.
	unsafe {
		players[0].mo.angle = ang90
	}
	x1 := players[0].mo.x
	run_tics(10, 0, 25, 0)
	assert players[0].mo.x > x1, 'strafe right did not move east'
}

// Every seg of a subsector faces into that subsector's sector.
fn test_subsectors_take_the_sector_their_segs_face() {
	e1m1_start()
	for i in 0 .. numsubsectors {
		ss := subsectors[i]
		for j in 0 .. int(ss.numlines) {
			seg := segs[int(ss.firstline) + j]
			assert ss.sector == seg.sidedef.sector, 'subsector ${i} seg ${j}'
		}
	}
}

fn cross(ax f64, ay f64, bx f64, by f64) f64 {
	return ax * by - ay * bx
}

// True when the open segments p1-p2 and q1-q2 properly cross.
fn segments_cross(p1x f64, p1y f64, p2x f64, p2y f64, q1x f64, q1y f64, q2x f64, q2y f64) bool {
	d1 := cross(q2x - q1x, q2y - q1y, p1x - q1x, p1y - q1y)
	d2 := cross(q2x - q1x, q2y - q1y, p2x - q1x, p2y - q1y)
	d3 := cross(p2x - p1x, p2y - p1y, q1x - p1x, q1y - p1y)
	d4 := cross(p2x - p1x, p2y - p1y, q2x - p1x, q2y - p1y)
	return ((d1 > 0 && d2 < 0) || (d1 < 0 && d2 > 0)) && ((d3 > 0 && d4 < 0) || (d3 < 0 && d4 > 0))
}

// Running in any direction from the start never carries the player's centre
// across a one-sided wall, and never leaves it off the floor.
fn test_walls_stop_the_player() {
	for eighth in 0 .. 8 {
		e1m1_start()
		unsafe {
			players[0].mo.angle = u32(eighth) * ang45
		}
		for tic in 0 .. 250 {
			ox := f64(players[0].mo.x)
			oy := f64(players[0].mo.y)
			run_tics(1, 50, 0, 0)
			nx := f64(players[0].mo.x)
			ny := f64(players[0].mo.y)
			for li in 0 .. numlines {
				ld := lines[li]
				if ld.backsector != unsafe { nil } {
					continue
				}
				assert !segments_cross(ox, oy, nx, ny, f64(ld.v1.x), f64(ld.v1.y), f64(ld.v2.x),
					f64(ld.v2.y)), 'crossed wall ${li} facing ${eighth}/8 at tic ${tic}'
			}
		}
		run_tics(40, 0, 0, 0)
		ss := r_point_in_subsector(players[0].mo.x, players[0].mo.y)
		assert players[0].mo.z == ss.sector.floorheight, 'not standing on the floor facing ${eighth}/8'
	}
}

fn test_render_covers_every_column() {
	e1m1_start()
	// Start room, a corridor, and the zigzag room.
	spots := [[1056, -3616], [1520, -2500], [2912, -2816]]
	for spot in spots {
		for eighth in 0 .. 8 {
			unsafe {
				players[0].mo.x = Fixed(spot[0] << frac_bits)
				players[0].mo.y = Fixed(spot[1] << frac_bits)
				players[0].mo.angle = u32(eighth) * ang45
				ss := r_point_in_subsector(players[0].mo.x, players[0].mo.y)
				players[0].viewz = ss.sector.floorheight + Fixed(41 << frac_bits)
			}
			r_render_player_view(voidptr(unsafe { &players[0] }))
			// Inside a closed map, solid walls end up covering the whole
			// width, which leaves one merged range.
			assert rv.solidsegs.len == 1, 'open columns at ${spot} facing ${eighth}/8: ${rv.solidsegs}'
			assert rv.planes.len > 0
		}
	}
}

fn test_mouse_turns_and_fires() {
	mut cmd := TicCmd{}
	cmd.angleturn = 100
	mouse_turn = 10
	mouse_fire = true
	g_add_mouse(mut cmd)
	// Ten pixels to the right is a right (negative) turn, on top of the keys.
	assert cmd.angleturn == 100 - 10 * mouse_turn_scale
	assert cmd.buttons & 1 == 1
	// The motion is used up; the held button is not.
	assert mouse_turn == 0
	mouse_fire = false
	mut next := TicCmd{}
	g_add_mouse(mut next)
	assert next.angleturn == 0
	assert next.buttons == 0
}

// A kernel joystick event: time, value, type, number.
fn joy_event(value i16, kind u8, number u8) []u8 {
	v := u16(value)
	return [u8(0), 0, 0, 0, u8(v & 0xff), u8(v >> 8), kind, number]
}

fn test_controller_moves_turns_and_fires() {
	joy_clear()
	assert !joy_read_codes(-1) // no device: the Xbox driver's order
	// At rest, and inside the dead zone, nothing happens.
	joy_apply_event(joy_event(-32767, joy_event_axis | 0x80, joy_axis_fire))
	joy_apply_event(joy_event(5000, joy_event_axis, joy_axis_move_y))
	mut idle := TicCmd{}
	g_add_joystick(mut idle)
	assert idle.forwardmove == 0 && idle.sidemove == 0 && idle.angleturn == 0 && idle.buttons == 0

	// Left stick fully up and right, right stick fully right, trigger pulled.
	joy_apply_event(joy_event(-32767, joy_event_axis, joy_axis_move_y))
	joy_apply_event(joy_event(32767, joy_event_axis, joy_axis_move_x))
	joy_apply_event(joy_event(32767, joy_event_axis, joy_axis_turn))
	joy_apply_event(joy_event(32767, joy_event_axis, joy_axis_fire))
	joy_apply_event(joy_event(1, joy_event_button, 0)) // A
	mut cmd := TicCmd{}
	g_add_joystick(mut cmd)
	assert cmd.forwardmove == joy_move_max
	assert cmd.sidemove == joy_move_max
	assert cmd.angleturn == -joy_turn_max
	assert cmd.buttons == 3

	// Half a push asks for less than full speed.
	joy_apply_event(joy_event(-20000, joy_event_axis, joy_axis_move_y))
	mut half := TicCmd{}
	g_add_joystick(mut half)
	assert half.forwardmove > 0 && half.forwardmove < joy_move_max

	// A held key keeps its own movement.
	mut keyed := TicCmd{}
	keyed.forwardmove = -25
	g_add_joystick(mut keyed)
	assert keyed.forwardmove == -25

	// Short or unknown events are ignored.
	joy_apply_event([u8(1), 2, 3])
	joy_apply_event(joy_event(1, joy_event_button, 200))
	joy_clear()
	mut cleared := TicCmd{}
	g_add_joystick(mut cleared)
	assert cleared.forwardmove == 0 && cleared.buttons == 0
}

// Runs tics with the fire button held or released.
fn fire_tics(n int, held bool) {
	for _ in 0 .. n {
		netcmds[0] = TicCmd{}
		netcmds[0].buttons = if held { u8(1) } else { u8(0) }
		loop_interface.run_tic(netcmds, playeringame)
		gametic++
	}
}

fn test_firing_the_pistol() {
	e1m1_start()
	clip := int(AmmoType.clip)
	assert players[0].ammo[clip] == 50
	weapon := int(PsprNum.weapon)
	flash := int(PsprNum.flash)

	// The pistol rises into view, then sits in its ready frame.
	fire_tics(20, false)
	assert psprite_lump_name(players[0].psprites[weapon].state) == 'PISGA0'
	assert players[0].psprites[weapon].sy == 32 * frac_unit
	assert players[0].psprites[flash].state == unsafe { nil }

	// One press: the shot leaves after the 4-tic first frame.
	fire_tics(1, true)
	assert players[0].ammo[clip] == 50
	fire_tics(4, false)
	assert players[0].ammo[clip] == 49
	assert psprite_lump_name(players[0].psprites[weapon].state) == 'PISGB0'
	assert psprite_lump_name(players[0].psprites[flash].state) == 'PISFA0'
	assert players[0].extralight == 1

	// The whole attack is 19 tics, then the pistol is ready again and dark.
	fire_tics(20, false)
	assert players[0].extralight == 0
	assert players[0].ammo[clip] == 49
	assert psprite_lump_name(players[0].psprites[weapon].state) == 'PISGA0'
	assert players[0].psprites[flash].state == unsafe { nil }

	// Holding the button keeps firing, one shot per attack cycle.
	fire_tics(19 * 3, true)
	assert players[0].ammo[clip] <= 46 && players[0].ammo[clip] >= 45

	// With the clip empty the pistol is lowered and the fists come up.
	fire_tics(30, false)
	players[0].ammo[clip] = 0
	fire_tics(60, true)
	assert players[0].readyweapon == .fist
	assert players[0].ammo[clip] == 0
	assert psprite_lump_name(players[0].psprites[weapon].state).starts_with('PUNG')
	netcmds[0] = TicCmd{}
}

fn test_status_bar_and_weapon_are_drawn() {
	e1m1_start()
	p := players[0]
	assert p.health == 100
	assert p.readyweapon == .pistol
	assert p.ammo[int(AmmoType.clip)] == 50

	// Let the pistol finish rising into view.
	fire_tics(20, false)
	render_tick_frame()
	buf := v_buffer()
	// The status bar graphic fills the bottom rows exactly.
	bar := st_patch('STBAR') or { panic('no STBAR') }
	assert bar.width == screenwidth && bar.height == st_height
	mut expected := []u8{len: screenwidth * screenheight}
	for col in 0 .. bar.width {
		draw_patch_column(mut expected, 0, st_y, bar, col, col, false)
	}
	// Column 0 holds nothing but the bar itself.
	for y in st_y .. screenheight {
		assert buf[y * screenwidth] == expected[y * screenwidth]
	}

	// The weapon changes pixels in the view, and only above the bar.
	r_render_player_view(voidptr(unsafe { &players[0] }))
	without := v_buffer().clone()
	r_draw_player_weapon(unsafe { &players[0] })
	with := v_buffer()
	mut changed := 0
	for i in 0 .. screenwidth * screenheight {
		if with[i] != without[i] {
			changed++
			assert i / screenwidth < r_viewheight
		}
	}
	assert changed > 500, 'weapon drew ${changed} pixels'
}

fn test_projection_tables() {
	r_init()
	// Straight ahead is the centre column, and the edges are 45 degrees out.
	assert rv.xtoangle[screenwidth / 2] == 0
	assert rv.angletox[fine_angles / 4] == screenwidth / 2
	assert rv.clipangle > ang45 - ang1 && rv.clipangle < ang45 + ang1
	assert rv.angletox[0] == screenwidth
	assert rv.angletox[fine_angles_half - 1] == 0
}
