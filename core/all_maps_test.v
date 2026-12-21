module core

import os

// Every map of every bundled IWAD loads and survives 30 seconds of walking,
// shooting and pressing use, with frames drawn along the way.

fn all_maps_wander(secs int) {
	for i in 0 .. secs * ticrate {
		netcmds[0] = TicCmd{}
		netcmds[0].forwardmove = if (i / 90) % 3 == 2 { i8(-25) } else { i8(50) }
		netcmds[0].angleturn = if (i / 60) % 4 == 1 { i16(640) } else { i16(0) }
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
		if gamestate != .level {
			break
		}
	}
}

fn all_maps_play(wad_name string, want_maps int) {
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
	mut maps := 0
	for l in wad.lumps {
		n := l.name.trim_right('\0').to_upper()
		mut ep := 1
		mut mp := 0
		if n.len == 5 && n.starts_with('MAP') {
			mp = n[3..].int()
		} else if n.len == 4 && n[0] == `E` && n[2] == `M` {
			ep = int(n[1] - `0`)
			mp = int(n[3] - `0`)
		} else {
			continue
		}
		g_init_new(2, ep, mp)
		assert gamestate == .level, '${wad_name} ${n}'
		assert gameepisode == ep && gamemap == mp, '${wad_name} ${n}'
		assert players[0].mo != unsafe { nil }, '${wad_name} ${n}'
		assert mobjs.len > 1, '${wad_name} ${n}'
		all_maps_wander(30)
		maps++
	}
	assert maps == want_maps
}

fn test_all_shareware_maps() {
	all_maps_play('doom1.wad', 9)
}

fn test_all_freedoom1_maps() {
	all_maps_play('freedoom1.wad', 36)
}

fn test_all_freedoom2_maps() {
	all_maps_play('freedoom2.wad', 32)
}

// Doom II is not redistributable, so only check it when it is in wads/.
fn test_all_doom2_maps() {
	if !os.is_file(os.join_path(os.dir(@FILE), '..', 'wads', 'doom2.wad')) {
		return
	}
	all_maps_play('doom2.wad', 32)
}
