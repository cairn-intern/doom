module core

import os

// Demos: what is recorded plays back to the same game, the IWAD demos play
// through, and the title screen cycles through pages and demos.

fn demo_start(wad_name string) {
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
	// A demo that ended in an earlier test queued the next title page.
	advancedemo = false
	demosequence = -1
}

// One tic as the game loop runs it.
fn demo_tic() {
	d_handle_game_action()
	loop_interface.run_tic(netcmds, playeringame)
	gametic++
}

// Walks, turns by amounts that are not whole bytes, fires and uses.
fn demo_input(i int) {
	netcmds[0] = TicCmd{}
	netcmds[0].forwardmove = if (i / 70) % 3 == 2 { i8(-25) } else { i8(50) }
	netcmds[0].sidemove = if (i / 90) % 2 == 1 { i8(24) } else { i8(0) }
	netcmds[0].angleturn = if (i / 50) % 4 == 1 { i16(700) } else { i16(-300) }
	if (i / 30) % 2 == 0 {
		netcmds[0].buttons |= u8(bt_attack)
	}
	if i % 20 == 0 {
		netcmds[0].buttons |= u8(bt_use)
	}
}

fn demo_world() string {
	mut s := []string{}
	p := players[0]
	s << 'tic ${leveltime} rnd ${prndindex} map ${gameepisode} ${gamemap} hp ${p.health} ${p.armorpoints} ${p.ammo} ${p.killcount}'
	for m in mobjs {
		if !m.removed {
			s << '${m.typ} ${m.x} ${m.y} ${m.z} ${m.angle} ${m.health} ${m.tics} ${m.flags}'
		}
	}
	for sec in sectors {
		s << '${sec.floorheight} ${sec.ceilingheight} ${sec.lightlevel}'
	}
	return s.join('\n')
}

fn demo_path() string {
	return os.join_path(os.temp_dir(), 'vdoom_demo_test_${os.getpid()}.lmp')
}

fn test_recorded_demo_plays_back_the_same_game() {
	demo_start('doom1.wad')
	path := demo_path()
	defer {
		os.rm(path) or {}
	}
	g_record_demo(path, 3, 1, 1)
	n := 35 * 30
	for i in 0 .. n {
		demo_input(i)
		demo_tic()
	}
	want := demo_world()
	assert g_check_demo_status()
	assert !demorecording
	data := os.read_bytes(path) or { panic(err) }
	assert data.len == 13 + 4 * n + 1
	assert data[..4] == [u8(109), 3, 1, 1]
	assert data[9] == 1 && data[data.len - 1] == 0x80
	// Played back with no input of its own.
	g_defered_play_demo(path)
	d_handle_game_action()
	assert demoplayback
	for _ in 0 .. n {
		netcmds[0] = TicCmd{}
		demo_tic()
	}
	assert demo_world() == want
	// The end marker ends it.
	demo_tic()
	assert !demoplayback
}

// The IWAD demos play to their end, and each ends in the same world the
// original game reaches. The end states come from a headless build of id's
// released linuxdoom-1.10 source playing the same demos: the random number
// position, the player's position and facing, kills, and a checksum over
// every thing.
fn test_iwad_demos_play_to_the_end() {
	demo_play_all('doom1.wad', {
		'DEMO1': 5026
		'DEMO2': 3836
		'DEMO3': 2134
	}, {
		'DEMO1': 'tic 5026 prnd 181 px 87385351 py 84364146 pa 2514731840 k 61 mobjs 198 sum 3021630698'
		'DEMO2': 'tic 3836 prnd 75 px -9362093 py -84944896 pa 2688383391 k 41 mobjs 280 sum 1245099963'
		'DEMO3': 'tic 2134 prnd 207 px -91417116 py -164628508 pa 2593932736 k 20 mobjs 254 sum 1077134182'
	})
	demo_play_all('freedoom1.wad', {
		'DEMO1': 1531
		'DEMO2': 2763
		'DEMO3': 1241
		'DEMO4': 6467
	}, {
		'DEMO1': 'tic 1531 prnd 10 px -61866257 py -22018507 pa 1025757611 k 19 mobjs 321 sum 1958573046'
		'DEMO2': 'tic 2763 prnd 78 px -39592266 py 62376105 pa 2448482240 k 41 mobjs 363 sum 248152051'
		'DEMO3': 'tic 1241 prnd 169 px 25937627 py 8199311 pa 3950063488 k 6 mobjs 163 sum 4053102574'
		'DEMO4': 'tic 6467 prnd 7 px -49280171 py 13661724 pa 308876032 k 105 mobjs 576 sum 3462854156'
	})
	demo_play_all('freedoom2.wad', {
		'DEMO1': 1415
		'DEMO2': 4785
		'DEMO3': 2593
		'DEMO4': 1842
	}, {
		'DEMO1': 'tic 1415 prnd 87 px 55573493 py -5765089 pa 843840511 k 11 mobjs 383 sum 1047566535'
		'DEMO2': 'tic 4785 prnd 146 px -101020819 py 50591883 pa 1876860095 k 45 mobjs 435 sum 3502790952'
		'DEMO3': 'tic 2593 prnd 182 px -7479478 py -66040575 pa 2339217520 k 17 mobjs 132 sum 2887246136'
		'DEMO4': 'tic 1842 prnd 25 px 11680854 py -53474173 pa 1296179552 k 15 mobjs 325 sum 2522601115'
	})
	demo_start('doom1.wad')
}

// The state a demo is compared on, written as the reference tracer writes it.
fn demo_fingerprint() string {
	p := players[consoleplayer]
	mut count := 0
	mut sum := u32(0)
	for m in mobjs {
		if m.removed {
			continue
		}
		count++
		st := save_state_index(m.state)
		sum += u32(m.x) + 3 * u32(m.y) + 7 * u32(m.z) + 11 * u32(m.health) + 13 * u32(int(m.typ)) +
			17 * u32(st)
	}
	return 'tic ${leveltime} prnd ${prndindex} px ${p.mo.x} py ${p.mo.y} pa ${p.mo.angle} k ${p.killcount} mobjs ${count} sum ${sum}'
}

fn demo_play_all(wad_name string, demos map[string]int, ends map[string]string) {
	demo_start(wad_name)
	for name, tics in demos {
		advancedemo = false
		g_defered_play_demo(name)
		d_handle_game_action()
		assert demoplayback, name
		mut n := 0
		mut last := ''
		for demoplayback && n < tics + 10 {
			demo_tic()
			n++
			if demoplayback {
				last = demo_fingerprint()
			}
		}
		assert !demoplayback, name
		assert demo_tics == tics, name
		assert last == ends[name], name
	}
}

fn test_unknown_demo_version_is_refused() {
	demo_start('doom1.wad')
	path := demo_path()
	defer {
		os.rm(path) or {}
	}
	os.write_file_array(path, [u8(110), 2, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0x80]) or {
		panic(err)
	}
	g_defered_play_demo(path)
	d_handle_game_action()
	assert !demoplayback
}

fn test_title_screen_cycles_pages_and_demos() {
	demo_start('doom1.wad')
	d_start_title()
	demo_tic()
	assert gamestate == .demoscreen && pagename == 'TITLEPIC'
	for _ in 0 .. 171 {
		demo_tic()
	}
	assert demoplayback && gameepisode == 1 && gamemap == 5
	for demoplayback {
		demo_tic()
	}
	demo_tic()
	assert gamestate == .demoscreen && pagename == 'CREDIT'
	for _ in 0 .. 201 {
		demo_tic()
	}
	assert demoplayback && gamemap == 3
}

// A key during a demo brings up the menu, and a new game from it ends the
// demo.
fn test_key_in_attract_loop_opens_the_menu() {
	demo_start('doom1.wad')
	d_start_title()
	for _ in 0 .. 175 {
		demo_tic()
	}
	assert demoplayback
	assert g_responder(&Event{ typ: .keydown, data1: int(`a`) })
	assert menuactive
	g_defered_init_new(2, 1, 1)
	d_handle_game_action()
	assert !demoplayback && gamestate == .level && gamemap == 1
	m_close_control_panel()
}

// A demo's game is not the player's: it cannot be saved, and a damaged save
// loaded over it goes back to the title screen.
fn test_demo_game_is_not_saved_or_kept() {
	demo_start('doom1.wad')
	path := demo_path()
	defer {
		os.rm(path) or {}
	}
	g_save_game_to(path, 'mine')
	data := os.read_bytes(path) or { panic(err) }
	d_start_title()
	for _ in 0 .. 175 {
		demo_tic()
	}
	assert demoplayback
	os.rm(path) or {}
	g_save_game_to(path, 'demo')
	assert !os.exists(path)
	p_load_game(data[..data.len / 2]) or {
		assert !demoplayback
		demo_tic()
		assert gamestate == .demoscreen && pagename == 'TITLEPIC'
		return
	}
	assert false, 'a cut save loaded'
}

// The menu freezes the attract loop behind it, so the demo cannot run out
// and move the loop on under a new game the player starts from the menu.
fn test_menu_over_a_demo_freezes_it() {
	demo_start('doom1.wad')
	d_start_title()
	for _ in 0 .. 175 {
		demo_tic()
	}
	assert demoplayback
	pos := demo_pos
	m_start_control_panel()
	// Longer than DEMO1 lasts.
	for _ in 0 .. 5100 {
		demo_tic()
	}
	assert demoplayback && demo_pos == pos && !advancedemo
	g_defered_init_new(2, 1, 1)
	m_close_control_panel()
	for _ in 0 .. 35 * 10 {
		demo_input(0)
		demo_tic()
	}
	assert !demoplayback && gamestate == .level && gamemap == 1 && leveltime > 300
	assert !menuactive
}

// Tics spent in the menu are not recorded, so the demo plays back the game
// as it went.
fn test_menu_pause_is_not_recorded() {
	demo_start('doom1.wad')
	path := demo_path()
	defer {
		os.rm(path) or {}
	}
	g_record_demo(path, 2, 1, 1)
	for i in 0 .. 100 {
		demo_input(i)
		demo_tic()
	}
	m_start_control_panel()
	for _ in 0 .. 50 {
		demo_tic()
	}
	m_close_control_panel()
	for i in 100 .. 200 {
		demo_input(i)
		demo_tic()
	}
	want := demo_world()
	g_check_demo_status()
	data := os.read_bytes(path) or { panic(err) }
	assert data.len == 13 + 4 * 200 + 1
	g_defered_play_demo(path)
	d_handle_game_action()
	for _ in 0 .. 200 {
		netcmds[0] = TicCmd{}
		demo_tic()
	}
	assert demo_world() == want
}

// A key the menu does not use, pressed over a demo, leaves the menu where it
// is instead of opening it again at the top.
fn test_unused_key_keeps_the_menu_page() {
	demo_start('doom1.wad')
	d_start_title()
	for _ in 0 .. 175 {
		demo_tic()
	}
	m_start_control_panel()
	mut wad := get_iwad() or { panic('no IWAD') }
	render_menu_set(mut wad, .options)
	assert !g_responder(&Event{ typ: .keydown, data1: int(`x`) })
	assert render_menu_screen == .options
	m_close_control_panel()
}

// The title loop plays the IWAD's own demos, whatever files lie about.
fn test_title_loop_ignores_demo_files_in_the_folder() {
	demo_start('doom1.wad')
	stray := os.join_path(os.getwd(), 'DEMO1.lmp')
	assert !os.exists(stray)
	os.write_file_array(stray, [u8(109), 2, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0x80]) or {
		panic(err)
	}
	defer {
		os.rm(stray) or {}
	}
	d_start_title()
	for _ in 0 .. 175 {
		demo_tic()
	}
	assert demoplayback && gamemap == 5 && demobuffer.len == 20118
}

// A save loaded just as a demo ends is kept: the title loop's next step,
// already queued, does not replace it.
fn test_save_loaded_as_a_demo_ends_is_kept() {
	demo_start('doom1.wad')
	path := demo_path()
	defer {
		os.rm(path) or {}
	}
	g_save_game_to(path, 'mine')
	g_defered_play_demo('DEMO3')
	d_handle_game_action()
	for demoplayback {
		demo_tic()
	}
	assert advancedemo
	g_load_game(path)
	assert gamestate == .level && gamemap == 1
	demo_tic()
	assert gamestate == .level && gamemap == 1 && !demoplayback
}

// A forward move that would read as the end marker does not end the
// recording.
fn test_extreme_forward_move_does_not_end_a_recording() {
	demo_start('doom1.wad')
	path := demo_path()
	defer {
		os.rm(path) or {}
	}
	g_record_demo(path, 2, 1, 1)
	for i in 0 .. 20 {
		netcmds[0] = TicCmd{}
		if i == 5 {
			netcmds[0].forwardmove = -128
		}
		demo_tic()
	}
	assert demorecording
	g_check_demo_status()
	data := os.read_bytes(path) or { panic(err) }
	assert data.len == 13 + 4 * 20 + 1
}
