module core

import os

// A demo whose header names a console player outside 0..3 (or not in the
// game) must be rejected without touching the live globals: the title loop
// goes on to index players[consoleplayer] on the next tic.

fn test_malformed_demo_header_leaves_globals_untouched() {
	mut data := []u8{len: 13 + 4}
	data[0] = 109 // demo_version
	data[1] = 3 // skill
	data[2] = 1 // episode
	data[3] = 1 // map
	data[8] = 200 // consoleplayer: out of range
	data[9] = 0
	data[10] = 1
	data[11] = 0
	data[12] = 0
	path := os.join_path(os.temp_dir(), 'vdoom_bad_demo_${os.getpid()}.lmp')
	os.write_file_array(path, data) or { panic(err) }
	defer {
		os.rm(path) or {}
	}

	// State as the attract loop has it before playing a demo.
	consoleplayer = 0
	playeringame = []bool{len: 4, init: false}
	playeringame[0] = true
	deathmatch = 0
	singledemo = false
	advancedemo = false
	defdemo_lump_only = false
	defdemoname = path

	g_do_play_demo()

	assert consoleplayer == 0, 'consoleplayer took the untrusted header value: ${consoleplayer}'
	assert playeringame[0] && !playeringame[1] && !playeringame[2] && !playeringame[3], 'playeringame was mutated by a rejected demo header'
	assert advancedemo, 'the failed demo should queue the next title page'
}
