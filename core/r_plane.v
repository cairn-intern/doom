module core

// Floors, ceilings and sky. Walls record, per screen column, the vertical
// gap left above and below them; those gaps are grouped into visplanes
// (one per height, flat and light level) and drawn afterwards as spans.

const plane_empty = 0x7fff

pub fn r_init_planes() {}

// Called at the start of each frame.
pub fn r_clear_planes() {
	rv.planes.clear()
	rv.floorplane = no_plane
	rv.ceilingplane = no_plane
	angle := (viewangle - ang90) >> angletofineshift
	rv.basexscale = fixed_div(finecosine[angle], centerxfrac)
	rv.baseyscale = -fixed_div(finesine[angle], centerxfrac)
}

fn r_new_plane(height Fixed, picnum int, lightlevel int, minx int, maxx int) int {
	rv.planes << Visplane{
		height:     height
		picnum:     picnum
		lightlevel: lightlevel
		minx:       minx
		maxx:       maxx
		top:        []int{len: screenwidth + 2, init: plane_empty}
		bottom:     []int{len: screenwidth + 2, init: -1}
	}
	return rv.planes.len - 1
}

// Returns the index of a plane with these properties, creating it if needed.
fn r_find_plane(height Fixed, picnum int, lightlevel int) int {
	mut h := height
	mut light := lightlevel
	if picnum == skyflatnum {
		// All sky is one plane.
		h = 0
		light = 0
	}
	for i, pl in rv.planes {
		if pl.height == h && pl.picnum == picnum && pl.lightlevel == light {
			return i
		}
	}
	return r_new_plane(h, picnum, light, screenwidth, -1)
}

// Makes sure columns start..stop of the plane are unused, splitting off a
// new plane when another wall already wrote to them.
fn r_check_plane(idx int, start int, stop int) int {
	pl := rv.planes[idx]
	mut intrl := start
	mut unionl := pl.minx
	if start < pl.minx {
		intrl = pl.minx
		unionl = start
	}
	mut intrh := stop
	mut unionh := pl.maxx
	if stop > pl.maxx {
		intrh = pl.maxx
		unionh = stop
	}
	mut x := intrl
	for x <= intrh && pl.top[x + 1] == plane_empty {
		x++
	}
	if x > intrh {
		rv.planes[idx].minx = unionl
		rv.planes[idx].maxx = unionh
		return idx
	}
	return r_new_plane(pl.height, pl.picnum, pl.lightlevel, start, stop)
}

fn r_flat(picnum int) []u8 {
	if picnum in rv.flat_cache {
		return rv.flat_cache[picnum]
	}
	flat := get_flat_by_num(picnum)
	rv.flat_cache[picnum] = flat
	return flat
}

// Draws one horizontal run of the current plane at screen row y.
fn r_map_plane(y int, x1 int, x2 int) {
	if y < 0 || y >= screenheight || x1 > x2 || x1 < 0 || x2 >= screenwidth {
		return
	}
	distance := fixed_mul(rv.planeheight, rv.yslope[y])
	xstep := fixed_mul(distance, rv.basexscale)
	ystep := fixed_mul(distance, rv.baseyscale)
	length := fixed_mul(distance, rv.distscale[x1])
	angle := (viewangle + rv.xtoangle[x1]) >> angletofineshift
	mut xfrac := u32(viewx + fixed_mul(finecosine[angle], length))
	mut yfrac := u32(-viewy - fixed_mul(finesine[angle], length))

	// Light falls off with distance.
	mut index := int(u32(distance) >> lightzshift)
	if index >= maxlightz {
		index = maxlightz - 1
	}
	brightest := (lightlevels - 1 - rv.planelight) * 2 * numcolormaps / lightlevels
	zscale := int(fixed_div(Fixed((screenwidth / 2) << frac_bits), Fixed((index + 1) << lightzshift)) >> lightscaleshift)
	mut level := brightest - zscale / 2
	if level < 0 {
		level = 0
	}
	if level >= numcolormaps {
		level = numcolormaps - 1
	}
	cmap := if view_fixedcolormap != 0 { view_fixedcolormap * 256 } else { level * 256 }
	lit := rv.colormap.len >= cmap + 256

	mut buf := v_buffer()
	row := y * screenwidth
	for x in x1 .. x2 + 1 {
		spot := int(((yfrac >> 10) & 0xfc0) | ((xfrac >> 16) & 63))
		c := rv.planeflat[spot]
		buf[row + x] = if lit { rv.colormap[cmap + int(c)] } else { c }
		xfrac += u32(xstep)
		yfrac += u32(ystep)
	}
}

// Compares the gap in column x-1 (t1..b1) with the gap in column x (t2..b2):
// rows that end are drawn, rows that begin remember their start column.
fn r_make_spans(x int, top1 int, bottom1 int, top2 int, bottom2 int) {
	mut t1 := top1
	mut b1 := bottom1
	mut t2 := top2
	mut b2 := bottom2
	for t1 < t2 && t1 <= b1 {
		r_map_plane(t1, rv.spanstart[t1], x - 1)
		t1++
	}
	for b1 > b2 && b1 >= t1 {
		r_map_plane(b1, rv.spanstart[b1], x - 1)
		b1--
	}
	for t2 < t1 && t2 <= b2 {
		rv.spanstart[t2] = x
		t2++
	}
	for b2 > b1 && b2 >= t2 {
		rv.spanstart[b2] = x
		b2--
	}
}

fn r_draw_sky(pl Visplane) {
	if rv.sky_tex < 0 {
		return
	}
	for x in pl.minx .. pl.maxx + 1 {
		yl := pl.top[x + 1]
		yh := pl.bottom[x + 1]
		if yl > yh || yl == plane_empty {
			continue
		}
		angle := int((viewangle + rv.xtoangle[x]) >> angletoskyshift)
		// Sky is drawn unlit and at a fixed scale, regardless of distance.
		r_draw_wall_column(x, yl, yh, rv.sky_tex, angle, Fixed(100 * frac_unit), Fixed(frac_unit),
			0)
	}
}

pub fn r_draw_planes() {
	for i in 0 .. rv.planes.len {
		pl := rv.planes[i]
		if pl.minx > pl.maxx {
			continue
		}
		if pl.picnum == skyflatnum {
			r_draw_sky(pl)
			continue
		}
		rv.planeflat = r_flat(pl.picnum)
		if rv.planeflat.len < 4096 {
			continue
		}
		rv.planeheight = if pl.height > viewz { pl.height - viewz } else { viewz - pl.height }
		mut light := (pl.lightlevel >> lightsegshift) + extralight
		if light < 0 {
			light = 0
		}
		if light >= lightlevels {
			light = lightlevels - 1
		}
		rv.planelight = light
		// Columns just outside the plane count as empty so every run closes.
		mut top := pl.top.clone()
		top[pl.minx] = plane_empty
		top[pl.maxx + 2] = plane_empty
		for x in pl.minx .. pl.maxx + 2 {
			r_make_spans(x, top[x], pl.bottom[x], top[x + 1], pl.bottom[x + 1])
		}
	}
}
