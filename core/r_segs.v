module core

// Wall rendering: sets up one visible seg range and draws it column by
// column, recording where floors and ceilings show above and below it.

const heightbits = 12
const heightunit = 1 << heightbits
const line_dontpegtop = 8
const line_dontpegbottom = 16
const max_wall_scale = Fixed(64 * frac_unit)
const min_wall_scale = Fixed(256)

pub fn r_init_segs() {}

// Scale (in 16.16) of the wall at a given absolute view angle.
fn r_wall_scale(visangle u32) Fixed {
	anglea := ang90 + (visangle - viewangle)
	angleb := ang90 + (visangle - rv.normalangle)
	sinea := finesine[anglea >> angletofineshift]
	sineb := finesine[angleb >> angletofineshift]
	num := fixed_mul(projection, sineb)
	den := fixed_mul(rv.distance, sinea)
	if den > (num >> frac_bits) {
		scale := fixed_div(num, den)
		if scale > max_wall_scale {
			return max_wall_scale
		}
		if scale < min_wall_scale {
			return min_wall_scale
		}
		return scale
	}
	return max_wall_scale
}

fn r_texture_height(tex int) Fixed {
	return Fixed(get_wall_texture(tex).height << frac_bits)
}

// Offset into the colormap for a wall of the current light at this scale.
fn r_wall_colormap(scale Fixed) int {
	return r_light_colormap(rv.lightnum, scale)
}

// Draws one textured wall column from yl to yh inclusive.
fn r_draw_wall_column(x int, yl int, yh int, tex int, texcol int, texturemid Fixed, iscale Fixed, cmap int) {
	if yl > yh || x < 0 || x >= screenwidth {
		return
	}
	src := get_wall_column(tex, texcol)
	if src.len == 0 {
		return
	}
	mut buf := v_buffer()
	height := i64(src.len)
	mut frac := i64(texturemid) + i64(yl - v_centery) * i64(iscale)
	lit := rv.colormap.len >= cmap + 256
	for y in yl .. yh + 1 {
		mut ty := (frac >> frac_bits) % height
		if ty < 0 {
			ty += height
		}
		c := src[ty]
		buf[y * screenwidth + x] = if lit { rv.colormap[cmap + int(c)] } else { c }
		frac += i64(iscale)
	}
}

fn r_render_seg_loop() {
	for rv.x < rv.stopx {
		x := rv.x
		// Ceiling above the wall.
		mut yl := int((rv.topfrac + heightunit - 1) >> heightbits)
		if yl < rv.ceilingclip[x] + 1 {
			yl = rv.ceilingclip[x] + 1
		}
		if rv.markceiling && rv.ceilingplane != no_plane {
			top := rv.ceilingclip[x] + 1
			mut bottom := yl - 1
			if bottom >= rv.floorclip[x] {
				bottom = rv.floorclip[x] - 1
			}
			if top <= bottom {
				rv.planes[rv.ceilingplane].top[x + 1] = top
				rv.planes[rv.ceilingplane].bottom[x + 1] = bottom
			}
		}
		// Floor below the wall.
		mut yh := int(rv.bottomfrac >> heightbits)
		if yh >= rv.floorclip[x] {
			yh = rv.floorclip[x] - 1
		}
		if rv.markfloor && rv.floorplane != no_plane {
			mut top := yh + 1
			bottom := rv.floorclip[x] - 1
			if top <= rv.ceilingclip[x] {
				top = rv.ceilingclip[x] + 1
			}
			if top <= bottom {
				rv.planes[rv.floorplane].top[x + 1] = top
				rv.planes[rv.floorplane].bottom[x + 1] = bottom
			}
		}
		mut texcol := 0
		mut iscale := Fixed(0)
		mut cmap := 0
		if rv.segtextured {
			angle := ((rv.centerangle + rv.xtoangle[x]) >> angletofineshift) & (fine_angles_half - 1)
			texcol = int((rv.offset - fixed_mul(finetangent[angle], rv.distance)) >> frac_bits)
			iscale = Fixed(i32(u32(0xffffffff) / u32(rv.scale)))
			cmap = r_wall_colormap(rv.scale)
			if rv.masked {
				// save texturecol for backdrawing of masked mid texture
				rv.maskedcol[x - rv.startx] = texcol
			}
		}
		if rv.midtexture >= 0 {
			// One-sided wall: fills the column and closes it.
			r_draw_wall_column(x, yl, yh, rv.midtexture, texcol, rv.midtexturemid, iscale, cmap)
			rv.ceilingclip[x] = r_viewheight
			rv.floorclip[x] = -1
		} else {
			if rv.toptexture >= 0 {
				mut mid := int(rv.pixhigh >> heightbits)
				rv.pixhigh += rv.pixhighstep
				if mid >= rv.floorclip[x] {
					mid = rv.floorclip[x] - 1
				}
				if mid >= yl {
					r_draw_wall_column(x, yl, mid, rv.toptexture, texcol, rv.toptexturemid, iscale,
						cmap)
					rv.ceilingclip[x] = mid
				} else {
					rv.ceilingclip[x] = yl - 1
				}
			} else if rv.markceiling {
				rv.ceilingclip[x] = yl - 1
			}
			if rv.bottomtexture >= 0 {
				mut mid := int((rv.pixlow + heightunit - 1) >> heightbits)
				rv.pixlow += rv.pixlowstep
				if mid <= rv.ceilingclip[x] {
					mid = rv.ceilingclip[x] + 1
				}
				if mid <= yh {
					r_draw_wall_column(x, mid, yh, rv.bottomtexture, texcol, rv.bottomtexturemid,
						iscale, cmap)
					rv.floorclip[x] = mid
				} else {
					rv.floorclip[x] = yh + 1
				}
			} else if rv.markfloor {
				rv.floorclip[x] = yh + 1
			}
		}
		rv.scale += rv.scalestep
		rv.topfrac += rv.topstep
		rv.bottomfrac += rv.bottomstep
		rv.x++
	}
}

fn r_abs_angle(a u32) u32 {
	return if a > ang180 { u32(0) - a } else { a }
}

// Draws the wall of the current seg between screen columns start and stop.
fn r_store_wall_range(start int, stop int) {
	if start > stop || start < 0 || stop >= screenwidth {
		return
	}
	line := rv.curline
	side := line.sidedef
	ld := line.linedef
	front := rv.frontsector
	back := rv.backsector

	// Distance from the view to the line along its normal.
	rv.normalangle = (u32(line.angle) << 16) + ang90
	mut offsetangle := r_abs_angle(rv.normalangle - rv.angle1)
	if offsetangle > ang90 {
		offsetangle = ang90
	}
	distangle := ang90 - offsetangle
	hyp := r_point_to_dist(line.v1.x, line.v1.y)
	rv.distance = fixed_mul(hyp, finesine[distangle >> angletofineshift])

	rv.x = start
	rv.startx = start
	rv.stopx = stop + 1
	rv.scale = r_wall_scale(viewangle + rv.xtoangle[start])
	mut scale2 := rv.scale
	if stop > start {
		scale2 = r_wall_scale(viewangle + rv.xtoangle[stop])
		rv.scalestep = Fixed((scale2 - rv.scale) / (stop - start))
	} else {
		rv.scalestep = 0
	}
	// mark the segment as visible for auto map
	unsafe {
		ld.flags |= i16(ml_mapped)
	}
	// Remembered so things behind this wall can be clipped against it.
	mut ws := WallSeg{
		curline:   line
		x1:        start
		x2:        stop
		scale1:    rv.scale
		scale2:    scale2
		scalestep: rv.scalestep
	}
	mut solid_top := false
	mut solid_bottom := false
	rv.masked = false

	// Heights relative to the eye.
	mut worldtop := front.ceilingheight - viewz
	mut worldbottom := front.floorheight - viewz
	mut worldhigh := Fixed(0)
	mut worldlow := Fixed(0)
	rv.midtexture = -1
	rv.toptexture = -1
	rv.bottomtexture = -1

	if back == unsafe { nil } {
		rv.midtexture = texture_translate(int(side.midtexture))
		rv.markfloor = true
		rv.markceiling = true
		ws.silhouette = sil_bottom | sil_top
		ws.bsilheight = int_max
		ws.tsilheight = int_min
		solid_top = true
		solid_bottom = true
		if rv.midtexture >= 0 {
			if int(ld.flags) & line_dontpegbottom != 0 {
				rv.midtexturemid = front.floorheight + r_texture_height(rv.midtexture) - viewz
			} else {
				rv.midtexturemid = worldtop
			}
			rv.midtexturemid += side.rowoffset
		}
	} else {
		// two sided line
		if front.floorheight > back.floorheight {
			ws.silhouette = sil_bottom
			ws.bsilheight = front.floorheight
		} else if back.floorheight > viewz {
			ws.silhouette = sil_bottom
			ws.bsilheight = int_max
		}
		if front.ceilingheight < back.ceilingheight {
			ws.silhouette |= sil_top
			ws.tsilheight = front.ceilingheight
		} else if back.ceilingheight < viewz {
			ws.silhouette |= sil_top
			ws.tsilheight = int_min
		}
		if back.ceilingheight <= front.floorheight {
			solid_bottom = true
			ws.bsilheight = int_max
			ws.silhouette |= sil_bottom
		}
		if back.floorheight >= front.ceilingheight {
			solid_top = true
			ws.tsilheight = int_min
			ws.silhouette |= sil_top
		}
		// allocate space for masked texture tables
		if int(side.midtexture) >= 0 {
			rv.masked = true
			rv.maskedcol = []int{len: stop - start + 1, init: no_masked_col}
		}
		worldhigh = back.ceilingheight - viewz
		worldlow = back.floorheight - viewz
		// Sky on both sides: no upper wall between them.
		if int(front.ceilingpic) == skyflatnum && int(back.ceilingpic) == skyflatnum {
			worldtop = worldhigh
		}
		rv.markfloor = worldlow != worldbottom || back.floorpic != front.floorpic
			|| back.lightlevel != front.lightlevel
		rv.markceiling = worldhigh != worldtop || back.ceilingpic != front.ceilingpic
			|| back.lightlevel != front.lightlevel
		if back.ceilingheight <= front.floorheight || back.floorheight >= front.ceilingheight {
			// Closed door.
			rv.markceiling = true
			rv.markfloor = true
		}
		if worldhigh < worldtop {
			rv.toptexture = texture_translate(int(side.toptexture))
			if rv.toptexture >= 0 {
				if int(ld.flags) & line_dontpegtop != 0 {
					rv.toptexturemid = worldtop
				} else {
					rv.toptexturemid = back.ceilingheight + r_texture_height(rv.toptexture) - viewz
				}
				rv.toptexturemid += side.rowoffset
			}
		}
		if worldlow > worldbottom {
			rv.bottomtexture = texture_translate(int(side.bottomtexture))
			if rv.bottomtexture >= 0 {
				if int(ld.flags) & line_dontpegbottom != 0 {
					rv.bottomtexturemid = worldtop
				} else {
					rv.bottomtexturemid = worldlow
				}
				rv.bottomtexturemid += side.rowoffset
			}
		}
	}

	rv.segtextured = rv.midtexture >= 0 || rv.toptexture >= 0 || rv.bottomtexture >= 0
		|| rv.masked
	if rv.segtextured {
		mut oa := r_abs_angle(rv.normalangle - rv.angle1)
		if oa > ang90 {
			oa = ang90
		}
		rv.offset = fixed_mul(hyp, finesine[oa >> angletofineshift])
		if rv.normalangle - rv.angle1 < ang180 {
			rv.offset = -rv.offset
		}
		rv.offset += side.textureoffset + line.offset
		rv.centerangle = ang90 + viewangle - rv.normalangle
		// Walls along the axes are shaded slightly differently, as in Doom.
		mut lightnum := (int(front.lightlevel) >> lightsegshift) + extralight
		if line.v1.y == line.v2.y {
			lightnum--
		} else if line.v1.x == line.v2.x {
			lightnum++
		}
		if lightnum < 0 {
			lightnum = 0
		}
		if lightnum >= lightlevels {
			lightnum = lightlevels - 1
		}
		rv.lightnum = lightnum
	}

	// A plane the eye is level with or beyond cannot be seen.
	if front.floorheight >= viewz {
		rv.markfloor = false
	}
	if front.ceilingheight <= viewz && int(front.ceilingpic) != skyflatnum {
		rv.markceiling = false
	}

	// Screen positions of the wall edges, stepped per column.
	wt := i64(worldtop >> 4)
	wb := i64(worldbottom >> 4)
	cy := i64(centeryfrac >> 4)
	sc := i64(rv.scale)
	st := i64(rv.scalestep)
	rv.topstep = -((st * wt) >> frac_bits)
	rv.topfrac = cy - ((wt * sc) >> frac_bits)
	rv.bottomstep = -((st * wb) >> frac_bits)
	rv.bottomfrac = cy - ((wb * sc) >> frac_bits)
	if back != unsafe { nil } {
		wh := i64(worldhigh >> 4)
		wl := i64(worldlow >> 4)
		if wh < wt {
			rv.pixhigh = cy - ((wh * sc) >> frac_bits)
			rv.pixhighstep = -((st * wh) >> frac_bits)
		}
		if wl > wb {
			rv.pixlow = cy - ((wl * sc) >> frac_bits)
			rv.pixlowstep = -((st * wl) >> frac_bits)
		}
	}

	if rv.markceiling && rv.ceilingplane != no_plane {
		rv.ceilingplane = r_check_plane(rv.ceilingplane, rv.x, rv.stopx - 1)
	}
	if rv.markfloor && rv.floorplane != no_plane {
		rv.floorplane = r_check_plane(rv.floorplane, rv.x, rv.stopx - 1)
	}
	r_render_seg_loop()

	// save sprite clipping info
	if rv.masked {
		ws.masked = true
		ws.maskedcol = rv.maskedcol
		if ws.silhouette & sil_top == 0 {
			ws.silhouette |= sil_top
			ws.tsilheight = int_min
		}
		if ws.silhouette & sil_bottom == 0 {
			ws.silhouette |= sil_bottom
			ws.bsilheight = int_max
		}
	}
	count := stop - start + 1
	if ws.silhouette & sil_top != 0 {
		ws.topclip = if solid_top {
			[]int{len: count, init: r_viewheight}
		} else {
			rv.ceilingclip[start..stop + 1].clone()
		}
	}
	if ws.silhouette & sil_bottom != 0 {
		ws.bottomclip = if solid_bottom {
			[]int{len: count, init: -1}
		} else {
			rv.floorclip[start..stop + 1].clone()
		}
	}
	wallsegs << ws
}
