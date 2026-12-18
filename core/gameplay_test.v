module core

import os

// Gameplay on the shareware E1M1: things, monsters, combat, doors, pickups,
// level exit, death, sound and saving.

fn game_start() {
	wad_path := os.join_path(os.dir(@FILE), '..', 'wads', 'doom1.wad')
	assert os.is_file(wad_path), 'missing ${wad_path}'
	boot()
	r_init()
	d_iwad_init(wad_path)
	i_set_window_enabled(false)
	i_set_dump_frames(false)
	mut wad := load_wad_with_options(wad_path, true, true) or { panic(err) }
	render_demo_frame(mut wad)
	// Starts the new game that booting asked for.
	d_handle_game_action()
	assert game_action() == .nothing
	assert gamestate == .level
	assert players[0].mo != unsafe { nil }
}

fn game_tics(n int, buttons u8) {
	for _ in 0 .. n {
		netcmds[0] = TicCmd{}
		netcmds[0].buttons = buttons
		loop_interface.run_tic(netcmds, playeringame)
		gametic++
	}
}

fn count_type(typ MobjType) int {
	mut n := 0
	for m in mobjs {
		if !m.removed && m.typ == typ {
			n++
		}
	}
	return n
}

// Stands the player 96 units from a monster with a clear line to it, facing
// it, and returns the monster.
fn face_a_monster() &Mobj {
	mut player := players[0].mo
	for m in mobjs {
		if m.removed || m.flags & mf_countkill == 0 || m.health <= 0 {
			continue
		}
		for dir in 0 .. 8 {
			fine := (u32(dir) * ang45) >> angletofineshift
			x := m.x + 96 * finecosine[fine]
			y := m.y + 96 * finesine[fine]
			if !p_check_position(player, x, y) {
				continue
			}
			p_unset_thing_position(player)
			player.x = x
			player.y = y
			p_set_thing_position(player)
			player.floorz = tmfloorz
			player.ceilingz = tmceilingz
			player.z = player.floorz
			player.momx = 0
			player.momy = 0
			if player.subsector.sector != m.subsector.sector || !p_check_sight(player, m) {
				continue
			}
			player.angle = r_point_to_angle2(player.x, player.y, m.x, m.y)
			players[0].viewz = player.z + players[0].viewheight
			return m
		}
	}
	panic('no monster can be faced')
}

fn test_things_are_spawned() {
	game_start()
	assert mobjs.len > 50
	assert totalkills > 0
	assert totalitems > 0
	assert count_type(.mt_barrel) > 0
	assert count_type(.mt_possessed) + count_type(.mt_shotguy) + count_type(.mt_troop) == totalkills
	// Every thing is linked into a sector and stands on its floor.
	for m in mobjs {
		assert m.subsector != unsafe { nil }
		if m.flags & (mf_spawnceiling | mf_nogravity) == 0 {
			assert m.z == m.floorz
		}
	}
	// The player starts with the vanilla kit.
	p := players[0]
	assert p.health == 100 && p.mo.health == 100
	assert p.readyweapon == .pistol
	assert p.ammo[int(AmmoType.clip)] == 50
	assert p.weaponowned[int(WeaponType.fist)] != 0
}

fn test_monster_wakes_and_attacks() {
	game_start()
	mut monster := face_a_monster()
	assert monster.target == unsafe { nil }
	// A monster only notices what is in front of it.
	monster.angle = r_point_to_angle2(monster.x, monster.y, players[0].mo.x, players[0].mo.y)
	game_tics(40, 0)
	assert monster.target == players[0].mo
	// Left alone, it hurts the player sooner or later.
	players[0].mo.momx = 0
	game_tics(35 * 20, 0)
	assert players[0].health < 100 || monster.health <= 0
}

fn test_shooting_kills_a_monster() {
	game_start()
	mut monster := face_a_monster()
	kills := players[0].killcount
	start := monster.health
	assert start > 0
	// Hold fire. The pistol needs a few shots.
	for _ in 0 .. 40 {
		players[0].health = 100
		players[0].mo.health = 100
		players[0].mo.angle = r_point_to_angle2(players[0].mo.x, players[0].mo.y, monster.x,
			monster.y)
		game_tics(10, u8(bt_attack))
		if monster.health <= 0 {
			break
		}
	}
	assert monster.health <= 0, 'monster still has ${monster.health} of ${start}'
	assert players[0].killcount == kills + 1
	assert int(Sfx.sfx_pistol) in snd_started
	// It falls down and stays as a corpse that no longer blocks.
	game_tics(70, 0)
	assert monster.flags & mf_corpse != 0
	assert monster.flags & mf_solid == 0
	assert !monster.removed
}

fn test_barrel_explodes() {
	game_start()
	mut barrel := &Mobj(unsafe { nil })
	for m in mobjs {
		if m.typ == .mt_barrel {
			barrel = m
			break
		}
	}
	assert barrel != unsafe { nil }
	nobody := &Mobj(unsafe { nil })
	p_damage_mobj(barrel, nobody, players[0].mo, 100)
	assert barrel.health <= 0
	game_tics(60, 0)
	assert barrel.removed
	assert int(Sfx.sfx_barexp) in snd_started
}

fn test_picking_up_an_item() {
	game_start()
	mut item := &Mobj(unsafe { nil })
	for m in mobjs {
		if !m.removed && m.typ == .mt_misc2 {
			item = m // a health bonus
			break
		}
	}
	assert item != unsafe { nil }
	before := players[0].health
	p_touch_special_thing(item, players[0].mo)
	assert players[0].health == before + 1
	assert players[0].mo.health == before + 1
	assert players[0].bonuscount > 0
	assert players[0].message != ''
	assert item.removed
	// The message reaches the screen for a while.
	game_tics(1, 0)
	assert hu_message != '' && hu_message_tics > 0
	game_tics(hu_msgtimeout + 1, 0)
	assert hu_message_tics == 0
}

fn test_door_opens_and_closes() {
	game_start()
	mut door := &Line(unsafe { nil })
	for i in 0 .. numlines {
		if lines[i].special == 1 && lines[i].backsector != unsafe { nil } {
			door = unsafe { &lines[i] }
			break
		}
	}
	assert door != unsafe { nil }
	sec := door.backsector
	assert sec.ceilingheight == sec.floorheight
	assert p_use_special_line(players[0].mo, door, 0)
	game_tics(20, 0)
	assert sec.ceilingheight > sec.floorheight
	game_tics(100, 0)
	top := sec.ceilingheight
	assert top > sec.floorheight + 32 * frac_unit
	// It waits, then comes back down on its own.
	game_tics(35 * 12, 0)
	assert sec.ceilingheight == sec.floorheight
}

fn test_exit_leads_to_the_next_map() {
	game_start()
	assert gamemap == 1
	g_exit_level()
	game_tics(2, 0)
	assert gamestate == .intermission
	// The tally draws without a level view.
	render_tick_frame()
	game_tics(21 * ticrate, 0)
	assert gamestate == .level
	assert gamemap == 2
	assert players[0].mo != unsafe { nil }
	// The kit carries over, the keys do not.
	assert players[0].readyweapon == .pistol
	for card in players[0].cards {
		assert !card
	}
}

fn test_dying_restarts_the_level() {
	game_start()
	players[0].ammo[int(AmmoType.clip)] = 7
	nobody := &Mobj(unsafe { nil })
	p_damage_mobj(players[0].mo, nobody, nobody, 1000)
	assert players[0].playerstate == .dead
	assert players[0].health <= 0
	// The view sinks to the floor.
	game_tics(60, 0)
	assert players[0].viewheight < viewheight_fixed
	assert gamestate == .level
	// Use brings the player back at the start with a fresh kit.
	game_tics(2, u8(bt_use))
	game_tics(2, 0)
	assert players[0].playerstate == .live
	assert players[0].health == 100
	assert players[0].ammo[int(AmmoType.clip)] == 50
}

fn test_monsters_are_drawn() {
	game_start()
	mut monster := face_a_monster()
	game_tics(20, 0)
	r_render_player_view(voidptr(unsafe { &players[0] }))
	with := v_buffer().clone()
	assert visthings.len > 0
	p_remove_mobj(monster)
	r_render_player_view(voidptr(unsafe { &players[0] }))
	without := v_buffer()
	mut changed := 0
	for i in 0 .. screenwidth * r_viewheight {
		if with[i] != without[i] {
			changed++
		}
	}
	assert changed > 200, 'the monster drew ${changed} pixels'
}

fn test_weapon_keys_and_automap() {
	game_start()
	game_tics(20, 0)
	players[0].weaponowned[int(WeaponType.shotgun)] = 1
	players[0].ammo[int(AmmoType.shell)] = 8
	// Key 3 asks for the shotgun through the tic command.
	netcmds[0] = TicCmd{}
	netcmds[0].buttons = u8(bt_change | (int(WeaponType.shotgun) << bt_weaponshift))
	loop_interface.run_tic(netcmds, playeringame)
	gametic++
	game_tics(60, 0)
	assert players[0].readyweapon == .shotgun

	// Walls the renderer has drawn show up on the map.
	r_render_player_view(voidptr(unsafe { &players[0] }))
	mut mapped := 0
	for i in 0 .. numlines {
		if int(lines[i].flags) & ml_mapped != 0 {
			mapped++
		}
	}
	assert mapped > 5
	tab := Event{
		typ:   .keydown
		data1: key_tab
	}
	assert am_responder(&tab)
	assert automapactive
	render_tick_frame()
	buf := v_buffer()
	mut drawn := 0
	for i in 0 .. screenwidth * r_viewheight {
		if buf[i] != 0 {
			drawn++
		}
	}
	assert drawn > 100
	assert am_responder(&tab)
	assert !automapactive
}

// Two minutes of wandering, shooting and pressing use: nothing may crash,
// and each frame must still draw.
fn test_wandering_for_two_minutes() {
	game_start()
	for i in 0 .. 2 * 60 * ticrate {
		netcmds[0] = TicCmd{}
		netcmds[0].forwardmove = if (i / 90) % 3 == 2 { i8(-25) } else { i8(50) }
		netcmds[0].sidemove = if (i / 130) % 2 == 0 { i8(0) } else { i8(20) }
		netcmds[0].angleturn = if (i / 60) % 4 == 1 {
			i16(640)
		} else if (i / 60) % 4 == 3 {
			i16(-900)
		} else {
			i16(0)
		}
		if (i / 40) % 2 == 0 {
			netcmds[0].buttons |= u8(bt_attack)
		}
		if i % 30 == 0 {
			netcmds[0].buttons |= u8(bt_use)
		}
		loop_interface.run_tic(netcmds, playeringame)
		gametic++
		if i % 35 == 0 {
			render_tick_frame()
		}
	}
	assert gamestate in [.level, .intermission]
	assert leveltime > 0
}

fn test_menu_pauses_and_resumes() {
	game_start()
	game_tics(5, 0)
	before := leveltime
	escape := Event{
		typ:   .keydown
		data1: key_escape
	}
	assert !m_responder(&escape)
	assert g_responder(&escape)
	assert menuactive && paused && render_show_menu
	render_tick_frame()
	game_tics(10, 0)
	assert leveltime == before
	// Escape on the main menu goes back to the game.
	assert m_responder(&escape)
	assert !menuactive && !paused && !render_show_menu
	game_tics(10, 0)
	assert leveltime == before + 10
	render_tick_frame()
	assert players[0].mo != unsafe { nil }
}

// The in-game menu keeps the frozen game view behind it, as Doom does,
// instead of switching to the title screen.
fn test_pause_menu_uses_the_frozen_game_view() {
	game_start()
	game_tics(5, 0)
	render_tick_frame()
	game_frame := i_video_buffer.clone()
	escape := Event{
		typ:   .keydown
		data1: key_escape
	}
	assert g_responder(&escape)
	assert menuactive && paused && render_show_menu && menu_over_game
	assert menu_backdrop2d.len == screenwidth * screenheight
	render_tick_frame()
	assert render_menu_base.len == screenwidth * screenheight
	assert render_menu_base[0] == game_frame[0]
	mut changed := false
	for i in 0 .. screenwidth * screenheight {
		if render_menu_base[i] != game_frame[i] {
			changed = true
			break
		}
	}
	assert changed
	assert m_responder(&escape)
	assert !menuactive && !paused && !render_show_menu && !menu_over_game
}

// A map without a player start leaves the player unspawned in the reborn
// state; that must not reload the level every tic.
fn test_missing_player_start_does_not_reload_forever() {
	game_start()
	p_remove_mobj(players[0].mo)
	players[0].mo = unsafe { nil }
	players[0].playerstate = .reborn
	setups := level_setup_count
	game_tics(3, 0)
	assert level_setup_count == setups
}

fn test_level_music_follows_the_map() {
	game_start()
	assert mus_current == 'D_E1M1'
	g_exit_level()
	game_tics(2, 0)
	assert mus_current == 'D_INTER'
	game_tics(21 * ticrate, 0)
	assert gamemap == 2
	assert mus_current == 'D_E1M2'
}
