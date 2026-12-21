module core

// w_reset_wad_caches forgets everything read from the previous WAD, so the
// render view must forget its WAD-derived data too: r_load_view_data loads
// the colormap and sky only while the colormap is empty, and flats are
// cached in the view by numeric index.

fn test_wad_reset_clears_render_view_data() {
	rv.colormap = [u8(1), 2, 3]
	rv.sky_tex = 7
	rv.flat_cache = map[int][]u8{}
	rv.flat_cache[3] = [u8(9), 9]

	w_reset_wad_caches()

	assert rv.colormap.len == 0, 'colormap must be cleared so the new WAD reloads it'
	assert rv.sky_tex == -1, 'sky texture must be cleared, got ${rv.sky_tex}'
	assert rv.flat_cache.len == 0, 'cached flats must be cleared'
}
