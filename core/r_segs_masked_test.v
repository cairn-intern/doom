module core

import os

// A two-sided seg whose middle texture is texture 0 (the first TEXTURE1
// entry; no texture is -1 in this port) is a masked wall: it must record
// masked columns so the midtexture draws and clips sprites behind it.

fn test_midtexture_zero_is_masked() {
	wad_path := os.join_path(os.dir(@FILE), '..', 'wads', 'doom1.wad')
	assert os.is_file(wad_path)
	boot()
	r_init()
	d_iwad_init(wad_path)
	i_set_window_enabled(false)
	i_set_dump_frames(false)

	mut front := &Sector{
		floorheight:   0
		ceilingheight: Fixed(128 << frac_bits)
		floorpic:      1
		ceilingpic:    1
		lightlevel:    160
	}
	mut back := &Sector{
		floorheight:   0
		ceilingheight: Fixed(128 << frac_bits)
		floorpic:      1
		ceilingpic:    1
		lightlevel:    160
	}
	mut side := &Side{
		toptexture:    -1
		bottomtexture: -1
		midtexture:    0
		sector:        front
	}
	mut v1 := &Vertex{
		x: 0
		y: 0
	}
	mut v2 := &Vertex{
		x: Fixed(128 << frac_bits)
		y: 0
	}
	mut line := &Line{
		v1:          v1
		v2:          v2
		frontsector: front
		backsector:  back
	}
	line.sidenum[0] = 0
	line.sidenum[1] = 1
	mut seg := &Seg{
		v1:          v1
		v2:          v2
		sidedef:     side
		linedef:     line
		frontsector: front
		backsector:  back
	}
	rv.curline = seg
	rv.frontsector = front
	rv.backsector = back
	rv.angle1 = 0
	rv.floorclip = []int{len: screenwidth, init: screenheight}
	rv.ceilingclip = []int{len: screenwidth, init: -1}
	viewx = Fixed(64 << frac_bits)
	viewy = Fixed(-64 << frac_bits)
	viewz = Fixed(41 << frac_bits)
	viewangle = 0
	wallsegs = []WallSeg{}

	r_store_wall_range(10, 12)

	assert wallsegs.len == 1
	assert wallsegs[0].masked, 'midtexture 0 must be treated as a masked texture'
	assert wallsegs[0].maskedcol.len == 3
}
