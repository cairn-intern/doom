@[has_globals]
module core

import math

__global viewcos = Fixed(0)
__global viewsin = Fixed(0)
__global viewwindowx = 0
__global viewwindowy = 0
__global v_centerx = 0
__global v_centery = 0
__global centerxfrac = Fixed(0)
__global centeryfrac = Fixed(0)
__global projection = Fixed(0)
__global projectiony = Fixed(0)
__global validcount = 0
__global linecount = 0
__global loopcount = 0

pub const lightlevels = 16
pub const lightsegshift = 4
pub const maxlightscale = 48
pub const lightscaleshift = 12
pub const maxlightz = 128
pub const lightzshift = 20
pub const numcolormaps = 32
pub const nf_subsector = 32768

// The 3D view is the screen above the status bar.
pub const r_viewheight = screenheight - st_height

__global extralight = 0
__global fixedcolormap = unsafe { nil }
__global detailshift = 0

pub type ColFunc = fn ()

__global colfunc = ColFunc(unsafe { nil })
__global transcolfunc = ColFunc(unsafe { nil })
__global basecolfunc = ColFunc(unsafe { nil })
__global fuzzcolfunc = ColFunc(unsafe { nil })
__global spanfunc = ColFunc(unsafe { nil })

// Which side of a partition line a point is on: 0 is front, 1 is back.
pub fn r_point_on_side(x Fixed, y Fixed, node &Node) int {
	dx := i64(x) - node.x
	dy := i64(y) - node.y
	left := i64(node.dy >> frac_bits) * dx
	right := dy * i64(node.dx >> frac_bits)
	return if right < left { 0 } else { 1 }
}

fn r_angle_from_delta(dx f64, dy f64) u32 {
	if dx == 0 && dy == 0 {
		return 0
	}
	mut turns := math.atan2(dy, dx) / (2.0 * math.pi)
	if turns < 0 {
		turns += 1.0
	}
	return u32(u64(turns * 4294967296.0) & 0xffffffff)
}

// Absolute angle from the view point to a map point.
pub fn r_point_to_angle(x Fixed, y Fixed) u32 {
	return r_angle_from_delta(f64(x) - f64(viewx), f64(y) - f64(viewy))
}

pub fn r_point_to_angle2(x1 Fixed, y1 Fixed, x2 Fixed, y2 Fixed) u32 {
	return r_angle_from_delta(f64(x2) - f64(x1), f64(y2) - f64(y1))
}

pub fn r_point_to_dist(x Fixed, y Fixed) Fixed {
	dx := f64(x) - f64(viewx)
	dy := f64(y) - f64(viewy)
	return Fixed(i32(math.sqrt(dx * dx + dy * dy)))
}

pub fn r_point_in_subsector(x Fixed, y Fixed) &Subsector {
	if numnodes <= 0 || nodes.len == 0 {
		if subsectors.len > 0 {
			return unsafe { &subsectors[0] }
		}
		return unsafe { nil }
	}
	mut nodenum := numnodes - 1
	for (nodenum & nf_subsector) == 0 {
		if nodenum < 0 || nodenum >= nodes.len {
			break
		}
		node := unsafe { &nodes[nodenum] }
		side := r_point_on_side(x, y, node)
		nodenum = int(node.children[side])
	}
	ssidx := nodenum & ~nf_subsector
	if ssidx < 0 || ssidx >= numsubsectors || ssidx >= subsectors.len {
		if subsectors.len > 0 {
			return unsafe { &subsectors[0] }
		}
		return unsafe { nil }
	}
	return unsafe { &subsectors[ssidx] }
}

pub fn r_add_point_to_box(x int, y int, mut box []Fixed) {
	_ = x
	_ = y
	_ = box
}

// Builds the trigonometry and projection tables. The view is the whole
// 320x200 screen with a 90 degree horizontal field of view.
fn r_init_tables() {
	if rv.ready {
		return
	}
	finesine = []Fixed{len: 5 * fine_angles / 4}
	for i in 0 .. finesine.len {
		finesine[i] = Fixed(i32(f64(frac_unit) * math.sin((f64(i) + 0.5) * math.pi * 2.0 / f64(fine_angles))))
	}
	finecosine = finesine[fine_angles / 4..].clone()
	finetangent = []Fixed{len: fine_angles_half}
	for i in 0 .. fine_angles_half {
		a := (f64(i) - f64(fine_angles / 4) + 0.5) * math.pi * 2.0 / f64(fine_angles)
		mut t := f64(frac_unit) * math.tan(a)
		if t > 2147483647.0 {
			t = 2147483647.0
		}
		if t < -2147483647.0 {
			t = -2147483647.0
		}
		finetangent[i] = Fixed(i32(t))
	}

	// For each view angle, the first screen column at or right of it.
	focallength := fixed_div(centerxfrac, finetangent[fine_angles / 4 + fine_angles / 8])
	rv.angletox = []int{len: fine_angles_half}
	for i in 0 .. fine_angles_half {
		mut t := 0
		if finetangent[i] > frac_unit * 2 {
			t = -1
		} else if finetangent[i] < -frac_unit * 2 {
			t = screenwidth + 1
		} else {
			t = int((i64(centerxfrac) - i64(fixed_mul(finetangent[i], focallength)) + frac_unit - 1) >> frac_bits)
			if t < -1 {
				t = -1
			} else if t > screenwidth + 1 {
				t = screenwidth + 1
			}
		}
		rv.angletox[i] = t
	}
	// For each screen column, the smallest view angle that maps to it.
	rv.xtoangle = []u32{len: screenwidth + 1}
	for x in 0 .. screenwidth + 1 {
		mut i := 0
		for i < fine_angles_half - 1 && rv.angletox[i] > x {
			i++
		}
		rv.xtoangle[x] = (u32(i) << angletofineshift) - ang90
	}
	// Take out the fencepost values now that both tables agree.
	for i in 0 .. fine_angles_half {
		if rv.angletox[i] == -1 {
			rv.angletox[i] = 0
		} else if rv.angletox[i] == screenwidth + 1 {
			rv.angletox[i] = screenwidth
		}
	}
	rv.clipangle = rv.xtoangle[0]

	// Floor and ceiling projection.
	rv.yslope = []Fixed{len: screenheight}
	for y in 0 .. r_viewheight {
		mut dy := ((y - r_viewheight / 2) << frac_bits) + frac_unit / 2
		if dy < 0 {
			dy = -dy
		}
		rv.yslope[y] = fixed_div(Fixed((screenwidth / 2) << frac_bits), Fixed(dy))
	}
	rv.distscale = []Fixed{len: screenwidth}
	for x in 0 .. screenwidth {
		mut c := finecosine[rv.xtoangle[x] >> angletofineshift]
		if c < 0 {
			c = -c
		}
		rv.distscale[x] = fixed_div(Fixed(frac_unit), c)
	}
	rv.spanstart = []int{len: screenheight}
	rv.ready = true
}

// Loads the light tables and the sky. Needs the IWAD, so it runs on the
// first frame rather than at startup.
fn r_load_view_data() {
	if rv.colormap.len > 0 {
		return
	}
	wad := get_iwad() or { return }
	rv.colormap = wad.read_lump('COLORMAP') or { []u8{} }
	skyflatnum = get_flat_num_for_name(skyflatname)
	for name in ['SKY1', 'SKY2', 'SKY3', 'SKY4'] {
		rv.sky_tex = get_wall_texture_num_for_name(name)
		if rv.sky_tex >= 0 {
			break
		}
	}
}

fn r_setup_frame(player &Player) {
	viewx = player.mo.x
	viewy = player.mo.y
	viewz = player.viewz
	viewangle = player.mo.angle
	viewsin = finesine[viewangle >> angletofineshift]
	viewcos = finecosine[viewangle >> angletofineshift]
	extralight = player.extralight
	view_fixedcolormap = player.fixedcolormap
	validcount++
}

pub fn r_render_player_view(player voidptr) {
	if player == unsafe { nil } {
		return
	}
	p := unsafe { &Player(player) }
	if p.mo == unsafe { nil } {
		return
	}
	r_init_tables()
	r_load_view_data()
	r_setup_frame(p)
	v_clear_screen(0)
	r_clear_clip_segs()
	r_clear_draw_segs()
	r_clear_planes()
	r_clear_sprites()
	if sprite_frames.len == 0 {
		r_init_sprites()
	}
	if numnodes > 0 && nodes.len > 0 {
		r_render_bsp_node(numnodes - 1)
	} else {
		r_render_bsp_node(nf_subsector)
	}
	r_draw_planes()
	r_draw_masked()
}

pub fn r_init() {
	v_centerx = screenwidth / 2
	v_centery = r_viewheight / 2
	centerxfrac = Fixed(v_centerx * frac_unit)
	centeryfrac = Fixed(v_centery * frac_unit)
	projection = centerxfrac
	projectiony = centeryfrac
	r_init_bsp()
	r_init_segs()
	r_init_planes()
	r_init_tables()
}

pub fn r_set_view_size(blocks int, detail int) {
	_ = blocks
	_ = detail
}
