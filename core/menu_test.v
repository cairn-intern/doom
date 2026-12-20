module core

import os

// The new game menus: episode (when the WAD has more than one) and skill.

fn menu_game_start(wad_name string) {
	wad_path := os.join_path(os.dir(@FILE), '..', 'wads', wad_name)
	assert os.is_file(wad_path), 'missing ${wad_path}'
	boot()
	r_init()
	d_iwad_init(wad_path)
	i_set_window_enabled(false)
	i_set_dump_frames(false)
	mut wad := load_wad_with_options(wad_path, true, true) or { panic(err) }
	render_demo_frame(mut wad)
	d_handle_game_action()
}

fn menu_key(key int) {
	ev := Event{
		typ:   .keydown
		data1: key
	}
	if !m_responder(&ev) {
		_ = g_responder(&ev)
	}
}

fn test_one_episode_goes_straight_to_skill() {
	menu_game_start('doom1.wad')
	menu_key(key_escape)
	assert render_menu_screen == .main
	menu_key(key_enter) // New Game
	assert render_menu_screen == .skill
	assert render_menu_item == 2 // Hurt Me Plenty
	menu_key(key_downarrow)
	menu_key(key_downarrow)
	menu_key(key_enter) // Nightmare
	assert !menuactive
	d_handle_game_action()
	assert gameskill == sk_nightmare
	assert respawnmonsters
	assert gameepisode == 1 && gamemap == 1
}

fn test_episode_menu_picks_the_episode() {
	menu_game_start('freedoom1.wad')
	menu_key(key_escape)
	menu_key(key_enter) // New Game
	assert render_menu_screen == .episode
	assert render_menu_items.len == 4
	menu_key(key_downarrow)
	menu_key(key_downarrow)
	menu_key(key_enter) // Episode 3
	assert render_menu_screen == .skill
	// Back returns to the episode menu, then forward again.
	menu_key(key_backspace)
	assert render_menu_screen == .episode
	menu_key(key_downarrow)
	menu_key(key_downarrow)
	menu_key(key_enter)
	menu_key(key_uparrow)
	menu_key(key_uparrow)
	menu_key(key_enter) // I'm Too Young To Die
	d_handle_game_action()
	assert gameskill == 0
	assert gameepisode == 3 && gamemap == 1
	assert players[0].mo != unsafe { nil }
}

// The key codes the PlayStation driver gives a DualSense's buttons, in
// button order, as read from one.
const dualsense_codes = [u16(0x130), 0x131, 0x133, 0x134, 0x136, 0x137, 0x138, 0x139, 0x13a,
	0x13b, 0x13c, 0x13d, 0x13e]

// Takes a controller whose buttons have these codes, all let go.
fn joy_use_layout(codes []u16) {
	joy_clear()
	joy_held.clear()
	for i in 0 .. joy_max_buttons {
		joy_codes[i] = if i < codes.len { codes[i] } else { u16(0) }
	}
}

// Holds or lets go of the button with this key code.
fn joy_hold(code int, down bool) {
	slot := joy_codes.index(u16(code))
	assert slot >= 0, 'the layout has no button with code 0x${code:x}'
	joy_buttons[slot] = down
}

fn joy_set_button(code int, down bool) {
	joy_hold(code, down)
	joy_post_events()
	d_process_events()
}

// The controller runs the menus and the automap and steps back a weapon.
fn test_controller_menus_and_buttons() {
	menu_game_start('doom1.wad')
	joy_use_layout(joy_default_codes)
	// Start opens the menu; the d-pad moves, holding it repeats.
	joy_set_button(joy_button_start, true)
	joy_set_button(joy_button_start, false)
	assert menuactive && render_menu_screen == .main
	assert render_menu_item == 0
	joy_axes[joy_axis_pad_y] = 32767
	joy_post_events()
	d_process_events()
	assert render_menu_item == 1
	for _ in 0 .. joy_repeat_delay - 1 {
		joy_post_events()
		d_process_events()
	}
	assert render_menu_item == 1
	joy_post_events()
	d_process_events()
	assert render_menu_item == 2
	joy_axes[joy_axis_pad_y] = 0
	joy_post_events()
	// The bottom button selects (Load Game), the right one backs out.
	joy_set_button(joy_button_use, true)
	joy_set_button(joy_button_use, false)
	assert render_menu_screen == .load
	joy_set_button(joy_button_back, true)
	joy_set_button(joy_button_back, false)
	assert render_menu_screen == .main
	// Start closes it again.
	joy_set_button(joy_button_start, true)
	joy_set_button(joy_button_start, false)
	assert !menuactive
	// Back or Select toggles the automap.
	joy_set_button(joy_button_map, true)
	assert automapactive
	joy_set_button(joy_button_map, false)
	joy_set_button(joy_button_map, true)
	joy_set_button(joy_button_map, false)
	assert !automapactive
	// The left bumper asks for the previous weapon owned.
	players[0].weaponowned[int(WeaponType.shotgun)] = 1
	players[0].readyweapon = .pistol
	joy_set_button(joy_button_prev_weapon, true)
	assert weapon_request == int(WeaponType.fist)
	weapon_request = -1
	joy_set_button(joy_button_prev_weapon, false)
	players[0].readyweapon = .fist
	joy_set_button(joy_button_prev_weapon, true)
	assert weapon_request == int(WeaponType.shotgun)
	weapon_request = -1
	joy_clear()
}

// A DualSense also reports its triggers as buttons, which moves Options and
// the buttons after it. Pressed by the numbers it reports, R2 fires and does
// not open the menu, R1 steps to the next weapon and does not fire, L2 runs,
// Triangle shows the automap and Options opens the menu.
fn test_dualsense_buttons() {
	menu_game_start('doom1.wad')
	joy_use_layout(dualsense_codes)
	joy_weapon_down = false
	weapon_request = -1
	players[0].weaponowned[int(WeaponType.shotgun)] = 1
	players[0].readyweapon = .pistol
	joy_buttons[7] = true // R2
	joy_post_events()
	d_process_events()
	assert !menuactive
	mut fire := TicCmd{}
	g_add_joystick(mut fire)
	assert fire.buttons & 1 != 0
	joy_buttons[7] = false
	joy_buttons[5] = true // R1
	mut next := TicCmd{}
	g_add_joystick(mut next)
	assert next.buttons & 1 == 0
	assert weapon_request == int(WeaponType.shotgun)
	weapon_request = -1
	joy_buttons[5] = false
	joy_buttons[6] = true // L2, with the left stick fully up
	joy_axes[joy_axis_move_y] = -joy_axis_max
	mut run := TicCmd{}
	g_add_joystick(mut run)
	assert run.forwardmove == joy_run_move_max
	joy_buttons[6] = false
	joy_axes[joy_axis_move_y] = 0
	joy_buttons[2] = true // Triangle
	joy_post_events()
	d_process_events()
	assert automapactive
	joy_buttons[2] = false
	joy_post_events()
	joy_buttons[2] = true
	joy_post_events()
	d_process_events()
	assert !automapactive
	joy_buttons[2] = false
	joy_buttons[9] = true // Options
	joy_post_events()
	d_process_events()
	assert menuactive
	joy_buttons[9] = false
	joy_post_events()
	menu_key(key_escape)
	joy_clear()
}

// Commands are built once per player each tic; a held direction must still
// move the menu once per tic.
fn test_controller_counts_once_per_tic() {
	menu_game_start('doom1.wad')
	joy_clear()
	joy_held.clear()
	joy_polls = 2 // keep away from looking for a real controller
	menu_key(key_escape)
	assert menuactive && render_menu_item == 0
	joy_axes[joy_axis_pad_y] = 32767
	joy_tic(100)
	joy_tic(100) // the second player's command in the same tic
	d_process_events()
	assert render_menu_item == 1
	for t in 101 .. 100 + joy_repeat_delay {
		joy_tic(t)
		joy_tic(t)
	}
	d_process_events()
	assert render_menu_item == 1
	joy_clear()
	joy_tic(200)
	menu_key(key_escape)
}

// The bumpers reach the super shotgun, asked for through the shotgun slot.
fn test_controller_reaches_the_super_shotgun() {
	menu_game_start('doom1.wad')
	old_mode := gamemode
	gamemode = .commercial
	mut p := unsafe { &players[0] }
	old_owned := p.weaponowned.clone()
	old_ready := p.readyweapon
	old_pending := p.pendingweapon
	p.weaponowned[int(WeaponType.shotgun)] = 1
	p.weaponowned[int(WeaponType.supershotgun)] = 1
	p.readyweapon = .shotgun
	weapon_request = -1
	joy_cycle_weapon(1)
	assert weapon_request == int(WeaponType.shotgun)
	p.cmd.buttons = u8(bt_change | (weapon_request * (1 << bt_weaponshift)))
	p_change_weapon(mut p)
	assert p.pendingweapon == .supershotgun
	// And back down to the shotgun.
	p.readyweapon = .supershotgun
	p.pendingweapon = .nochange
	joy_cycle_weapon(-1)
	assert weapon_request == int(WeaponType.shotgun)
	p.cmd.buttons = u8(bt_change | (weapon_request * (1 << bt_weaponshift)))
	p_change_weapon(mut p)
	assert p.pendingweapon == .shotgun
	weapon_request = -1
	gamemode = old_mode
	p.weaponowned = old_owned
	p.readyweapon = old_ready
	p.pendingweapon = old_pending
}

// A WAD with a gap in its episodes lists only those before the gap.
fn test_episode_menu_stops_at_a_gap() {
	assert menu_episodes(fn (name string) bool {
		return name in ['E1M1', 'E3M1']
	}) == 1
	assert menu_episodes(fn (name string) bool {
		return name in ['E1M1', 'E2M1', 'E3M1', 'E4M1']
	}) == 4
	assert menu_episodes(fn (name string) bool {
		return false
	}) == 1
}

// The press that picks the skill does not also press use in the new game.
fn test_menu_select_is_not_a_use() {
	menu_game_start('doom1.wad')
	joy_use_layout(joy_default_codes)
	menu_key(key_escape)
	menu_key(key_enter) // New Game, then the skill menu
	assert render_menu_screen == .skill
	joy_hold(joy_button_use, true)
	mut in_menu := TicCmd{}
	g_add_joystick(mut in_menu)
	assert in_menu.buttons & 2 == 0
	joy_post_events()
	d_process_events()
	assert !menuactive
	// Still held as the new game runs: no use until it is let go.
	mut held := TicCmd{}
	g_add_joystick(mut held)
	assert held.buttons & 2 == 0
	joy_hold(joy_button_use, false)
	mut up := TicCmd{}
	g_add_joystick(mut up)
	joy_hold(joy_button_use, true)
	mut again := TicCmd{}
	g_add_joystick(mut again)
	assert again.buttons & 2 != 0
	joy_clear()
}

// Stepping back from the chainsaw does not stick on it: the fist slot
// gives the chainsaw back, so the step goes on to the next weapon down.
fn test_controller_steps_back_from_the_chainsaw() {
	menu_game_start('doom1.wad')
	mut p := unsafe { &players[0] }
	p.weaponowned[int(WeaponType.chainsaw)] = 1
	p.readyweapon = .chainsaw
	weapon_request = -1
	joy_cycle_weapon(-1)
	assert weapon_request != int(WeaponType.fist)
	p.cmd.buttons = u8(bt_change | (weapon_request * (1 << bt_weaponshift)))
	p.pendingweapon = .nochange
	p_change_weapon(mut p)
	assert p.pendingweapon != .nochange && p.pendingweapon != .chainsaw
	weapon_request = -1
}

// The next weapon button does nothing while a menu is open.
fn test_next_weapon_waits_for_the_menu_to_close() {
	menu_game_start('doom1.wad')
	joy_use_layout(joy_default_codes)
	joy_weapon_down = false
	weapon_request = -1
	menu_key(key_escape)
	assert menuactive
	joy_hold(joy_button_weapon, true)
	mut cmd := TicCmd{}
	g_add_joystick(mut cmd)
	assert weapon_request == -1
	joy_clear()
	mut up := TicCmd{}
	g_add_joystick(mut up)
	menu_key(key_escape)
}
