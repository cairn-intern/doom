@[has_globals]
module core

import os

__global vanilla_savegame_limit = 0
__global vanilla_demo_limit = 0
__global oldgamestate = GameState.level
__global timingdemo = false
__global starttime = 0
// The map just finished and the one the intermission leads to.
// The weapon slot a key or button asked for, or -1.
__global weapon_request = -1
__global finished_map = 0
__global next_map = 0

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
	p_init()
	respawnmonsters = skill == sk_nightmare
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
	mission := logical_game_mission()
	ep, mp := d_clamp_episode_map(mission, game_mode(), episode, mapnum)
	set_start_params(skill, ep, mp)
	set_game_action(.newgame)
}

pub fn g_defered_play_demo(demo string) {
	_ = demo
}

pub fn g_load_game(name string) {
	if !os.exists(name) {
		println('save file not found: ${name}')
		return
	}
	data := os.read_file(name) or {
		println('failed to read save: ${err}')
		return
	}
	save_lines := data.split('\n')
	mut save_episode := 1
	mut save_map := 1
	mut save_skill := 2
	mut save_health := 100
	mut save_armor := 0
	mut save_armortype := 0
	mut save_weapon := 0
	mut save_ammo_clip := 0
	mut save_ammo_shell := 0
	mut save_ammo_cell := 0
	mut save_ammo_misl := 0
	
	for line in save_lines {
		if line.starts_with('episode=') {
			save_episode = line[8..].int()
		}
		if line.starts_with('map=') {
			save_map = line[4..].int()
		}
		if line.starts_with('skill=') {
			save_skill = line[6..].int()
		}
		if line.starts_with('health=') {
			save_health = line[7..].int()
		}
		if line.starts_with('armor=') {
			save_armor = line[6..].int()
		}
		if line.starts_with('armortype=') {
			save_armortype = line[10..].int()
		}
		if line.starts_with('weapon=') {
			save_weapon = line[7..].int()
		}
		if line.starts_with('ammo_clip=') {
			save_ammo_clip = line[10..].int()
		}
		if line.starts_with('ammo_shell=') {
			save_ammo_shell = line[11..].int()
		}
		if line.starts_with('ammo_cell=') {
			save_ammo_cell = line[10..].int()
		}
		if line.starts_with('ammo_misl=') {
			save_ammo_misl = line[10..].int()
		}
	}
	// A save holds the level and what the player carried: loading starts
	// that level over with the saved kit.
	gameepisode = save_episode
	gamemap = save_map
	gameskill = save_skill
	respawnmonsters = save_skill == sk_nightmare
	playeringame[0] = true
	players[0].playerstate = .reborn
	p_setup_level(gameepisode, gamemap, 1, gameskill)
	
	// Restore player state
	if players.len > 0 {
		unsafe {
			players[0].health = save_health
			players[0].armorpoints = save_armor
			players[0].armortype = save_armortype
			players[0].readyweapon = WeaponType(save_weapon)
		}
		players[0].ammo[int(AmmoType.clip)] = save_ammo_clip
		players[0].ammo[int(AmmoType.shell)] = save_ammo_shell
		players[0].ammo[int(AmmoType.cell)] = save_ammo_cell
		players[0].ammo[int(AmmoType.misl)] = save_ammo_misl
		for line in save_lines {
			if line.starts_with('weapons=') {
				for i, v in line[8..].split(',') {
					if i < numweapons {
						players[0].weaponowned[i] = v.int()
					}
				}
			}
			if line.starts_with('maxammo=') {
				for i, v in line[8..].split(',') {
					if i < numammo {
						players[0].maxammo[i] = v.int()
					}
				}
			}
			if line.starts_with('backpack=') {
				players[0].backpack = line[9..].int() != 0
			}
		}
		if players[0].mo != unsafe { nil } {
			players[0].mo.health = save_health
			players[0].pendingweapon = players[0].readyweapon
			p_setup_psprites(mut players[0])
		}
	}
	
	m_close_control_panel()
}

pub fn g_do_load_game() {
}

pub fn g_save_game(slot int, description string) {
	save_dir := os.join_path(os.home_dir(), '.vdoom')
	os.mkdir_all(save_dir) or {}
	g_save_game_to(os.join_path(save_dir, 'save${slot}.dsg'), description)
}

pub fn g_save_game_to(save_path string, description string) {
	
	mut content := ' Doom V Save Game\n'
	content += 'description=${description}\n'
	content += 'version=2\n'
	content += 'episode=${gameepisode}\n'
	content += 'map=${gamemap}\n'
	content += 'skill=${gameskill}\n'
	
	if players.len > 0 {
		p := unsafe { &players[0] }
		content += 'player_x=${p.mo.x}\n'
		content += 'player_y=${p.mo.y}\n'
		content += 'player_z=${p.mo.z}\n'
		content += 'player_angle=${p.mo.angle}\n'
		content += 'health=${p.health}\n'
		content += 'armor=${p.armorpoints}\n'
		content += 'armortype=${p.armortype}\n'
		content += 'weapon=${int(p.readyweapon)}\n'
		content += 'ammo_clip=${p.ammo[int(AmmoType.clip)]}\n'
		content += 'ammo_shell=${p.ammo[int(AmmoType.shell)]}\n'
		content += 'ammo_cell=${p.ammo[int(AmmoType.cell)]}\n'
		content += 'ammo_misl=${p.ammo[int(AmmoType.misl)]}\n'
		content += 'weapons=${p.weaponowned.map(it.str()).join(',')}\n'
		content += 'maxammo=${p.maxammo.map(it.str()).join(',')}\n'
		content += 'backpack=${int(p.backpack)}\n'
	}
	
	os.write_file(save_path, content) or {
		println('failed to save game: ${err}')
		return
	}
	println('game saved to ${save_path}')
}

pub fn g_record_demo(name string) {
	_ = name
}

pub fn g_begin_recording() {
}

pub fn g_play_demo(name string) {
	_ = name
}

pub fn g_time_demo(name string) {
	_ = name
}

pub fn g_check_demo_status() bool {
	return false
}

pub fn g_exit_level() {
	set_game_action(.completed)
}

pub fn g_secret_exit_level() {
	set_intermission_secret(true)
	set_game_action(.completed)
}

pub fn g_world_done() {
	set_game_action(.worlddone)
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
	mut turn_speed := i16(1280)
	mut forward_speed := i8(50)
	if game_ctx.is_key_down(.left_shift) || game_ctx.is_key_down(.right_shift) {
		turn_speed = 2560
		forward_speed = 127
	}

	// Forward/backward
	if game_ctx.is_key_down(.up) || game_ctx.is_key_down(.w) {
		cmd.forwardmove = forward_speed
	} else if game_ctx.is_key_down(.down) || game_ctx.is_key_down(.s) {
		cmd.forwardmove = -forward_speed
	}

	// Turn or strafe
	strafe := game_ctx.is_key_down(.left_alt) || game_ctx.is_key_down(.right_alt)
	if game_ctx.is_key_down(.left) {
		if strafe {
			cmd.sidemove = -forward_speed
		} else {
			cmd.angleturn = turn_speed
		}
	} else if game_ctx.is_key_down(.right) {
		if strafe {
			cmd.sidemove = forward_speed
		} else {
			cmd.angleturn = -turn_speed
		}
	}

	g_add_mouse(mut cmd)

	// WASD strafe
	if game_ctx.is_key_down(.a) {
		cmd.sidemove = -forward_speed
	} else if game_ctx.is_key_down(.d) {
		cmd.sidemove = forward_speed
	}

	// Use (space) and attack (ctrl)
	if game_ctx.is_key_down(.space) {
		cmd.buttons |= 2 // BT_USE
	}
	if game_ctx.is_key_down(.left_control) || game_ctx.is_key_down(.right_control) {
		cmd.buttons |= 1 // BT_ATTACK
	}

	i_joystick_poll()
	joy_post_events()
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
	// Hand each player the command built for this tic.
	for i in 0 .. maxplayers {
		if i < playeringame.len && playeringame[i] && i < netcmds.len && i < players.len {
			players[i].cmd = netcmds[i]
		}
	}
	if paused {
		return
	}
	if timingdemo && starttime == 0 {
		starttime = i_get_time_ms()
	}
	p_ticker()
	if gamestate == .level {
		st_ticker()
		hu_ticker()
	}

	gametic++
	// Update positional audio using the console player's mobj when present.
	if consoleplayer >= 0 && consoleplayer < players.len {
		if voidptr(players[consoleplayer].mo) != unsafe { nil } {
			s_update_sounds(players[consoleplayer].mo)
		}
	}
}

pub fn g_responder(ev &Event) bool {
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
