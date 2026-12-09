module core

import os

fn wad_switch_path(name string) string {
	return os.join_path(os.dir(@FILE), '..', 'wads', name)
}

fn wad_switch_patch_names(name string) int {
	wad := load_wad_with_options(wad_switch_path(name), true, false) or { panic(err) }
	data := wad.read_lump('PNAMES') or { panic(err) }
	return int(data[0]) | int(data[1]) << 8 | int(data[2]) << 16 | int(data[3]) << 24
}

// Loading a second IWAD reads its own textures, not the first one's.
fn test_switching_wads_reloads_textures() {
	doom1 := wad_switch_patch_names('doom1.wad')
	freedoom := wad_switch_patch_names('freedoom1.wad')
	assert doom1 != freedoom
	d_iwad_init(wad_switch_path('doom1.wad'))
	load_tex_defs()
	assert pnames_list.len == doom1
	d_iwad_init(wad_switch_path('freedoom1.wad'))
	load_tex_defs()
	assert pnames_list.len == freedoom
	wad := get_iwad() or { panic('no iwad') }
	assert wad.path == wad_switch_path('freedoom1.wad')
	// Leave the shareware IWAD loaded for the tests that follow.
	d_iwad_init(wad_switch_path('doom1.wad'))
}

// A WAD the engine does not recognize also drops the previous IWAD's data.
fn test_unknown_wad_drops_the_old_data() {
	d_iwad_init(wad_switch_path('doom1.wad'))
	load_tex_defs()
	assert pnames_list.len > 0
	d_iwad_init('/nonexistent/unknown.wad')
	assert iwad_path == ''
	assert pnames_list.len == 0
	assert !tex_wad_loaded
	d_iwad_init(wad_switch_path('doom1.wad'))
}
