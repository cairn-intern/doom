module core

import os

// Doom II --warp and --record must reach maps above MAP01: the clamp has
// to use the real mission (doom2, commercial, up to MAP32), not the
// logical mission (doom), which has no commercial limit entry.

fn test_defered_init_new_keeps_doom2_map() {
	doomstat_init()
	set_game_identity(.doom2, .commercial, 'DOOM2')
	g_defered_init_new(2, 1, 6)
	assert startepisode == 1 && startmap == 6, 'warp to MAP06 clamped to ${startmap}'
	g_defered_init_new(2, 1, 32)
	assert startmap == 32, 'warp to MAP32 clamped to ${startmap}'
	// Out of range still clamps to the real limit.
	g_defered_init_new(2, 1, 99)
	assert startmap == 32, 'warp past MAP32 gave ${startmap}'
	set_game_action(.nothing)
}

fn warp_test_start() bool {
	wad_path := os.join_path(os.dir(@FILE), '..', 'wads', 'freedoom2.wad')
	if !os.is_file(wad_path) {
		return false
	}
	boot()
	r_init()
	d_iwad_init(wad_path)
	i_set_window_enabled(false)
	i_set_dump_frames(false)
	mut wad := load_wad_with_options(wad_path, true, true) or { panic(err) }
	render_demo_frame(mut wad)
	d_handle_game_action()
	advancedemo = false
	demosequence = -1
	return true
}

fn test_record_demo_keeps_doom2_map() {
	if !warp_test_start() {
		return
	}
	path := os.join_path(os.temp_dir(), 'vdoom_warp_test_${os.getpid()}.lmp')
	defer {
		os.rm(path) or {}
	}
	g_record_demo(path, 2, 1, 6)
	assert gamemap == 6, 'record on MAP06 clamped to MAP${gamemap}'
	assert gameepisode == 1
	assert demorecording
	g_check_demo_status()
	assert !demorecording
}
