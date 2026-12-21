module core

// Issue #8: the ray-traced scene builder must apply texture_translate() /
// flat_translate() (animated walls and flats, switch textures) and
// rt_scene_hash() must cover the translation tables and the side
// textureoffset/rowoffset, so animation and scrolling trigger rebuilds.

fn rt_anim_tex(num int) {
	mut cols := [][]u8{len: 64}
	mut masks := [][]u8{len: 64}
	for x in 0 .. 64 {
		cols[x] = []u8{len: 64, init: u8(1)}
		masks[x] = []u8{len: 64, init: u8(1)}
	}
	wall_tex_cache[num] = WallTexture{
		width:   64
		height:  64
		columns: cols
		masks:   masks
	}
}

fn rt_anim_identity_tables() {
	texturetranslation = []int{len: 4096, init: index}
	flattranslation = []int{len: 4096, init: index}
}

fn test_rt_walls_use_texture_translation() {
	rt_anim_identity_tables()
	texturetranslation[5] = 6 // texture 5 currently animates to texture 6
	rt_anim_tex(5)
	rt_anim_tex(6)
	vertexes = [
		Vertex{
			x: 0
			y: 0
		},
		Vertex{
			x: Fixed(128 << 16)
			y: 0
		},
	]
	sectors = [
		Sector{
			floorheight:   0
			ceilingheight: Fixed(128 << 16)
			lightlevel:    160
		},
		Sector{
			floorheight:   0
			ceilingheight: Fixed(96 << 16)
			lightlevel:    160
		},
	]
	sides = [
		Side{
			toptexture:    5
			midtexture:    -1
			bottomtexture: -1
			sector:        unsafe { &sectors[0] }
		},
		Side{
			toptexture:    -1
			midtexture:    -1
			bottomtexture: -1
			sector:        unsafe { &sectors[1] }
		},
	]
	mut ln := Line{
		v1: unsafe { &vertexes[0] }
		v2: unsafe { &vertexes[1] }
	}
	ln.sidenum[0] = 0
	ln.sidenum[1] = 1
	lines = [ln]
	numlines = 1
	numsectors = 2
	mut sb := RtSceneBuild{
		palette: []u8{len: 768}
	}
	rt_sc_build_walls(mut sb)
	assert sb.verts.len > 0, 'expected the upper texture quad to be emitted'
	assert 6 in sb.wall_ids, 'translated texture 6 should be uploaded, wall_ids=${sb.wall_ids}'
	assert 5 !in sb.wall_ids, 'untranslated texture 5 should not be uploaded'
}

fn test_rt_flats_use_flat_translation() {
	rt_anim_identity_tables()
	flattranslation[3] = 9 // flat 3 currently animates to flat 9
	sec := Sector{
		floorheight:   0
		ceilingheight: Fixed(128 << 16)
		floorpic:      3
		ceilingpic:    i16(skyflatnum)
		lightlevel:    160
	}
	mut sb := RtSceneBuild{
		palette: []u8{len: 768}
	}
	sb.flat_ids[3] = 33
	sb.flat_ids[9] = 77
	poly := [
		RtPt{
			x: 0
			y: 0
		},
		RtPt{
			x: 64
			y: 0
		},
		RtPt{
			x: 64
			y: 64
		},
	]
	rt_sc_emit_flat_poly(mut sb, poly, &sec)
	assert sb.meta.len >= 4, 'expected a floor triangle'
	tex := int(u32(sb.meta[0]) | (u32(sb.meta[1]) << 8) | (u32(sb.meta[2]) << 16)
		| (u32(sb.meta[3]) << 24))
	assert tex == 77, 'floor should use translated flat 9 (id 77), got texture id ${tex}'
}

fn test_rt_scene_hash_covers_offsets_and_animation() {
	rt_anim_identity_tables()
	sectors = [
		Sector{
			floorheight:   0
			ceilingheight: Fixed(128 << 16)
			lightlevel:    160
		},
	]
	sides = [
		Side{
			toptexture:    5
			midtexture:    -1
			bottomtexture: -1
		},
	]
	gamemap = 1
	numsectors = 1
	base := rt_scene_hash()
	sides[0].textureoffset = frac_unit
	assert rt_scene_hash() != base, 'hash must change when a side textureoffset changes'
	sides[0].textureoffset = 0
	sides[0].rowoffset = frac_unit
	assert rt_scene_hash() != base, 'hash must change when a side rowoffset changes'
	sides[0].rowoffset = 0
	texturetranslation[5] = 6
	assert rt_scene_hash() != base, 'hash must change when texture animation advances'
	texturetranslation[5] = 5
	flattranslation[3] = 9
	assert rt_scene_hash() != base, 'hash must change when flat animation advances'
	flattranslation[3] = 3
	assert rt_scene_hash() == base, 'hash must be stable when nothing changed'
}
