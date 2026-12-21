@[has_globals]
module core

import os

__global vanilla_savegame_limit = 0
__global vanilla_demo_limit = 0
__global oldgamestate = GameState.level
__global timingdemo = false
// The map just finished and the one the intermission leads to.
// The weapon slot a key or button asked for, or -1.
__global weapon_request = -1
__global finished_map = 0
__global next_map = 0
__global secretexit = false

// Doom's par times in seconds for a map; 0 where the game has none.
const doom2_pars = [30, 90, 120, 120, 90, 150, 120, 120, 270, 90,
	210, 150, 150, 150, 210, 150, 420, 150, 210, 150,
	240, 150, 180, 150, 150, 300, 330, 420, 300, 180,
	120, 30]

const doom1_pars = [[0, 30, 75, 120, 90, 165, 180, 180, 30, 165],
	[0, 90, 90, 90, 120, 90, 360, 240, 30, 170],
	[0, 90, 45, 90, 150, 90, 90, 165, 30, 135]]

fn g_par_time(episode int, mapnum int) int {
	if gamemode == .commercial {
		if gamemission == .doom2 && mapnum >= 1 && mapnum <= doom2_pars.len {
			return doom2_pars[mapnum - 1]
		}
		return 0
	}
	if episode >= 1 && episode <= 3 && mapnum >= 1 && mapnum <= 9 {
		return doom1_pars[episode - 1][mapnum]
	}
	return 0
}

fn g_do_reborn(playernum int) {
	if playernum < 0 || playernum >= players.len {
		return
	}
	// In single player a death restarts the level with a fresh kit.
	set_game_action(.loadlevel)
}

// Can when a player completes a level: powers and keys do not carry over.
fn g_player_finish_level(mut p Player) {
	for i in 0 .. p.powers.len {
		p.powers[i] = 0
	}
	for i in 0 .. p.cards.len {
		p.cards[i] = false
	}
	if p.mo != unsafe { nil } {
		p.mo.flags &= ~mf_shadow // cancel invisibility
	}
	p.extralight = 0 // cancel gun flashes
	p.fixedcolormap = 0 // cancel ir gogles
	p.damagecount = 0 // no palette changes
	p.bonuscount = 0
}

fn g_do_completed() {
	set_game_action(.nothing)
	for i in 0 .. maxplayers {
		if playeringame[i] {
			g_player_finish_level(mut players[i]) // take away cards and stuff
		}
	}
	if automapactive {
		am_stop()
	}
	secret := intermission_secret()
	set_intermission_secret(false)
	secretexit = secret
	wminfo.partime = g_par_time(gameepisode, gamemap) * ticrate
	if gamemode != .commercial {
		if gamemap == 8 {
			// The episode's last map ends in the finale.
			set_game_action(.victory)
			return
		}
		if gamemap == 9 {
			for i in 0 .. maxplayers {
				players[i].didsecret = true
			}
		}
	}
	finished_map = gamemap
	if gamemode == .commercial {
		next_map = if secret {
			if gamemap == 15 { 31 } else { 32 }
		} else if gamemap == 31 || gamemap == 32 {
			16
		} else {
			gamemap + 1
		}
	} else if secret {
		next_map = 9 // go to secret level
	} else if gamemap == 9 {
		// returning from secret level
		next_map = match gameepisode {
			1 { 4 }
			2 { 6 }
			3 { 7 }
			else { 3 }
		}
	} else {
		next_map = gamemap + 1 // go to next level
	}
	set_game_state(.intermission)
	wi_start()
}

fn g_do_world_done() {
	gamemap = next_map
	set_game_state(.level)
	set_game_action(.loadlevel)
}

pub fn g_handle_game_action() {
	// Mirror the vanilla "while gameaction" loop in a minimal way.
	for game_action() != .nothing {
		match game_action() {
			.loadlevel {
				set_game_action(.nothing)
				// A dead player starts the level over with a new kit.
				for i in 0 .. maxplayers {
					if playeringame[i] && players[i].playerstate == .dead {
						players[i].playerstate = .reborn
					}
				}
				p_setup_level(gameepisode, gamemap, 1, gameskill)
			}
			.newgame {
				g_init_new(startskill, startepisode, startmap)
				// g_init_new already calls p_setup_level, so go to nothing
				// (not .loadlevel which would double-load the level)
				set_game_action(.nothing)
			}
			.completed {
				g_do_completed()
			}
			.victory {
				f_start_finale()
			}
			.worlddone {
				g_do_world_done()
			}
			.playdemo {
				g_do_play_demo()
			}
			else {
				set_game_action(.nothing)
			}
		}
	}
}

pub fn g_deathmatch_spawn_player(playernum int) {
	_ = playernum
}

pub fn g_init_new(skill int, episode int, mapnum int) {
	gameskill = skill
	gameepisode = episode
	gamemap = mapnum
	paused = false
	render_show_menu = false
	menu_over_game = false
	rt_menu_over_game = false
	usergame = true
	demoplayback = false
	// The player's own game ends the title loop.
	advancedemo = false
	p_init()
	respawnmonsters = skill == sk_nightmare || respawnparm
	m_clear_random()
	if players.len > 0 && playeringame.len > 0 {
		playeringame[0] = true
	}
	// force players to be initialized upon first level load
	for i in 0 .. maxplayers {
		players[i].playerstate = .reborn
	}
	p_setup_level(episode, mapnum, 1, skill)
}

pub fn g_defered_init_new(skill int, episode int, mapnum int) {
	ep, mp := d_clamp_episode_map(game_mission(), game_mode(), episode, mapnum)
	set_start_params(skill, ep, mp)
	set_game_action(.newgame)
}

// Loads a saved game and closes the menu. A file that is missing or not a
// save leaves the game as it was.
pub fn g_load_game(name string) {
	data := os.read_bytes(name) or {
		println('failed to read save: ${err}')
		return
	}
	p_load_game(data) or {
		println('cannot load ${name}: ${err}')
		players[consoleplayer].message = 'Cannot load that save: ${err.msg()}'
		return
	}
	m_close_control_panel()
}

pub fn g_do_load_game() {
}

// Where saves go; tests point it elsewhere so they leave real saves alone.
__global save_dir = ''

fn g_save_dir() string {
	return if save_dir != '' { save_dir } else { os.join_path(os.home_dir(), '.vdoom') }
}

// The file a save slot lives in.
pub fn g_save_slot_path(slot int) string {
	return os.join_path(g_save_dir(), 'save${slot}.dsg')
}

pub fn g_save_game(slot int, description string) {
	os.mkdir_all(g_save_dir()) or {}
	g_save_game_to(g_save_slot_path(slot), description)
}

// Saves the level being played. Only a game in progress can be saved.
pub fn g_save_game_to(save_path string, description string) {
	if gamestate != .level || players[consoleplayer].mo == unsafe { nil }
		|| !usergame || demoplayback {
		return
	}
	// Written beside the slot and moved over it, so a write that fails
	// halfway leaves the old save whole.
	tmp := save_path + '.tmp'
	os.write_file_array(tmp, p_save_game(description)) or {
		println('failed to save game: ${err}')
		os.rm(tmp) or {}
		return
	}
	os.rename(tmp, save_path) or {
		println('failed to save game: ${err}')
		os.rm(tmp) or {}
		return
	}
	println('game saved to ${save_path}')
}

pub fn g_exit_level() {
	set_game_action(.completed)
}

pub fn g_secret_exit_level() {
	set_intermission_secret(true)
	set_game_action(.completed)
}

pub fn g_world_done() {
	// Doom II shows story screens after these maps on the way to the next.
	if gamemode == .commercial {
		if gamemap in [6, 11, 20, 30] || (secretexit && gamemap in [15, 31]) {
			f_start_finale()
			return
		}
	}
	set_game_action(.worlddone)
}

// Doom's movement tables: forward and strafe speeds by run state, and
// turn speeds where index 2 is the slow turn used while a turn is
// first held (see slow_turn_tics).
const forwardmove_speeds = [i8(25), i8(50)]
const sidemove_speeds = [i8(24), i8(40)]
const angleturn_speeds = [i16(640), i16(1280), i16(320)]
const slow_turn_tics = 6

__global turnheld = 0

// The forward and strafe speeds for one tic.
fn g_move_speeds(run bool) (i8, i8) {
	idx := if run { 1 } else { 0 }
	return forwardmove_speeds[idx], sidemove_speeds[idx]
}

// The turn speed for one tic. While a turn key is held, turnheld counts
// up and the first tics turn slowly, as in Doom; releasing the key
// resets the count.
fn g_turn_speed(run bool, turning bool) i16 {
	if !turning {
		turnheld = 0
		return angleturn_speeds[if run { 1 } else { 0 }]
	}
	turnheld++
	if turnheld < slow_turn_tics {
		return angleturn_speeds[2]
	}
	return angleturn_speeds[if run { 1 } else { 0 }]
}

pub fn g_build_ticcmd(mut cmd &TicCmd, tic int) {
	if unsafe { cmd == 0 } {
		return
	}
	unsafe {
		cmd.forwardmove = 0
		cmd.sidemove = 0
		cmd.angleturn = 0
		cmd.chatchar = 0
		cmd.buttons = 0
		cmd.consistancy = u8(tic & 0xff)
		cmd.buttons2 = 0
		cmd.inventory = 0
		cmd.lookfly = 0
		cmd.arti = 0
	}

	if weapon_request >= 0 {
		cmd.buttons |= u8(bt_change | (weapon_request * (1 << bt_weaponshift)))
		weapon_request = -1
	}

	// If game_ctx is nil, we are in headless mode or window not yet created
	if game_ctx == unsafe { nil } {
		return
	}

	// Standard Doom key layout:
	// Left/Right = turn, Up/Down = forward/back
	// Alt+Left/Right = strafe, Space = use, Ctrl = shoot
	run := game_ctx.is_key_down(.left_shift) || game_ctx.is_key_down(.right_shift)
	forward_speed, side_speed := g_move_speeds(run)

	// Forward/backward
	if game_ctx.is_key_down(.up) || game_ctx.is_key_down(.w) {
		cmd.forwardmove = forward_speed
	} else if game_ctx.is_key_down(.down) || game_ctx.is_key_down(.s) {
		cmd.forwardmove = -forward_speed
	}

	// Turn or strafe
	strafe := game_ctx.is_key_down(.left_alt) || game_ctx.is_key_down(.right_alt)
	turning := (game_ctx.is_key_down(.left) || game_ctx.is_key_down(.right)) && !strafe
	turn_speed := g_turn_speed(run, turning)
	if game_ctx.is_key_down(.left) {
		if strafe {
			cmd.sidemove = -side_speed
		} else {
			cmd.angleturn = turn_speed
		}
	} else if game_ctx.is_key_down(.right) {
		if strafe {
			cmd.sidemove = side_speed
		} else {
			cmd.angleturn = -turn_speed
		}
	}

	g_add_mouse(mut cmd)

	// WASD strafe
	if game_ctx.is_key_down(.a) {
		cmd.sidemove = -side_speed
	} else if game_ctx.is_key_down(.d) {
		cmd.sidemove = side_speed
	}

	// Use (space) and attack (ctrl)
	if game_ctx.is_key_down(.space) {
		cmd.buttons |= 2 // BT_USE
	}
	if game_ctx.is_key_down(.left_control) || game_ctx.is_key_down(.right_control) {
		cmd.buttons |= 1 // BT_ATTACK
	}

	joy_tic(tic)
	g_add_joystick(mut cmd)
}

// Adds the mouse to a command: the sideways motion gathered since the last
// tic becomes a turn (right is negative), and the left button fires.
fn g_add_mouse(mut cmd TicCmd) {
	if mouse_turn != 0 {
		mut turn := int(cmd.angleturn) - int(mouse_turn * mouse_turn_scale)
		if turn > 32767 {
			turn = 32767
		}
		if turn < -32768 {
			turn = -32768
		}
		cmd.angleturn = i16(turn)
		mouse_turn = 0
	}
	if mouse_fire {
		cmd.buttons |= 1 // BT_ATTACK
	}
}

pub fn g_ticker() {
	oldgamestate = gamestate
	// Process deferred actions and player reborns before ticking the world.
	// Only a player who died has a body: one the level never spawned (a map
	// without a start) must not reload the level every tic.
	for i in 0 .. maxplayers {
		if i < playeringame.len && playeringame[i] && i < players.len {
			if players[i].playerstate == .reborn && gamestate == .level
				&& players[i].mo != unsafe { nil } {
				g_do_reborn(i)
			}
		}
	}
	g_handle_game_action()
	// A paused game, the menu open over it included, stands still: a demo
	// neither reads nor records the tic, and the title loop waits.
	if paused {
		return
	}
	// Hand each player the command built for this tic.
	for i in 0 .. maxplayers {
		if i < playeringame.len && playeringame[i] && i < netcmds.len && i < players.len {
			players[i].cmd = netcmds[i]
			if demoplayback {
				g_read_demo_ticcmd(mut players[i].cmd)
			}
			if demorecording {
				g_write_demo_ticcmd(mut players[i].cmd)
			}
		}
	}
	if demoplayback {
		demo_tics++
	}
	if gamestate == .demoscreen {
		d_page_ticker()
	} else {
		p_ticker()
	}
	if gamestate == .level {
		st_ticker()
		hu_ticker()
	}

	// gametic advances once per tic in try_run_tics, not here.
	// Update positional audio using the console player's mobj when present.
	if consoleplayer >= 0 && consoleplayer < players.len {
		if voidptr(players[consoleplayer].mo) != unsafe { nil } {
			s_update_sounds(players[consoleplayer].mo)
		}
	}
}

pub fn g_responder(ev &Event) bool {
	// Any key during the attract loop brings up the menu.
	if gameaction == .nothing && !singledemo && (demoplayback || gamestate == .demoscreen) {
		// With the menu already open, what it leaves is not for the game.
		if menuactive {
			return false
		}
		if ev.typ == .keydown || ev.typ == .mouse || ev.typ == .joystick {
			if ev.typ != .keydown && ev.data1 == 0 {
				return false
			}
			m_start_control_panel()
			return true
		}
		return false
	}
	if gamestate == .finale {
		return f_responder(ev)
	}
	if gamestate != .level {
		return false
	}
	if ev.typ == .keydown {
		// Weapon switching via number keys
		weapon := match ev.data1 {
			int(`1`) { int(WeaponType.fist) }
			int(`2`) { int(WeaponType.pistol) }
			int(`3`) { int(WeaponType.shotgun) }
			int(`4`) { int(WeaponType.chaingun) }
			int(`5`) { int(WeaponType.missile) }
			int(`6`) { int(WeaponType.plasma) }
			int(`7`) { int(WeaponType.bfg) }
			int(`8`) { int(WeaponType.chainsaw) }
			else { -1 }
		}
		if weapon >= 0 {
			// Sent with the next tic command, as a weapon change request.
			weapon_request = weapon
			return true
		}
		// Pause
		if ev.data1 == key_pause {
			paused = !paused
			return true
		}
		// Escape opens menu
		if ev.data1 == key_escape {
			if menuactive {
				m_close_control_panel()
			} else {
				m_start_control_panel()
			}
			return true
		}
	}
	return false
}

pub fn g_screen_shot() {
}

pub fn g_draw_mouse_speed_box() {
}

pub fn g_vanilla_version_code() int {
	return doom_version
}

// What a save is called: the map and the time spent on it.
pub fn g_save_description() string {
	name := if gamemode == .commercial { 'MAP${gamemap:02}' } else { 'E${gameepisode}M${gamemap}' }
	secs := leveltime / ticrate
	return '${name} ${secs / 60}:${secs % 60:02}'
}

// What the load and save menus show for a slot.
pub fn g_save_slot_label(slot int) string {
	path := g_save_slot_path(slot)
	if !os.exists(path) {
		return 'EMPTY SLOT'
	}
	desc := p_save_description(path)
	// An old save from this port, or a file that is not a save at all.
	return if desc == '' { 'UNREADABLE SAVE' } else { desc.to_upper() }
}
