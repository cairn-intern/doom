@[has_globals]
module core

// Sprites and see-through wall textures. Things are projected while the BSP
// is walked, then drawn back to front once walls and floors are done, each
// one clipped against the walls that stand in front of it.

const sprite_minz = Fixed(4 * frac_unit)
const no_masked_col = int_max
const fuzz_cmap = -1
const max_vissprites = 512

// One frame of a sprite: the lump to show for each of 8 viewing angles.
struct SpriteFrameDef {
mut:
	present bool
	rotate  bool
	lump    [8]string
	flip    [8]bool
}

// A wall range drawn this frame, kept for clipping sprites behind it.
struct WallSeg {
mut:
	curline    &Seg = unsafe { nil }
	x1         int
	x2         int
	scale1     Fixed
	scale2     Fixed
	scalestep  Fixed
	silhouette int
	// Sprites wholly above bsilheight or below tsilheight are not clipped.
	bsilheight Fixed
	tsilheight Fixed
	// Per column, starting at x1.
	topclip    []int
	bottomclip []int
	masked     bool
	maskedcol  []int
}

// A thing projected to the screen.
struct VisThing {
mut:
	x1         int
	x2         int
	gx         Fixed
	gy         Fixed
	gz         Fixed
	gzt        Fixed
	startfrac  Fixed
	scale      Fixed
	xiscale    Fixed
	texturemid Fixed
	lump       string
	cmap       int
}

__global sprite_frames = [][]SpriteFrameDef{}
__global wallsegs = []WallSeg{}
__global visthings = []VisThing{}
__global spr_cliptop = []int{len: screenwidth}
__global spr_clipbot = []int{len: screenwidth}
// A fixed colormap number for the whole view, or 0 for normal lighting.
__global view_fixedcolormap = 0
__global fuzzpos = 0

const fuzzoffset = [1, -1, 1, -1, 1, 1, -1, 1, 1, -1, 1, 1, 1, -1, 1, 1, 1, -1, -1, -1, -1, 1,
	-1, -1, 1, 1, 1, 1, -1, 1, -1, 1, 1, -1, -1, 1, 1, -1, -1, -1, -1, 1, 1, 1, 1, -1, 1, 1, -1,
	1]

fn sprite_install(index int, lump string, frame int, rotation int, flipped bool) {
	if frame < 0 || frame >= 29 || rotation < 0 || rotation > 8 {
		return
	}
	for sprite_frames[index].len <= frame {
		sprite_frames[index] << SpriteFrameDef{}
	}
	mut f := unsafe { &sprite_frames[index][frame] }
	f.present = true
	if rotation == 0 {
		// the lump should be used for all rotations
		f.rotate = false
		for r in 0 .. 8 {
			f.lump[r] = lump
			f.flip[r] = flipped
		}
		return
	}
	// the lump is only used for one rotation
	f.rotate = true
	f.lump[rotation - 1] = lump
	f.flip[rotation - 1] = flipped
}

// Builds the frame table from the lump names between S_START and S_END.
// A lump is named for its sprite, frame letter and rotation digit, with an
// optional second frame and rotation that shows it mirrored.
pub fn r_init_sprites() {
	sprite_frames = [][]SpriteFrameDef{len: sprnames.len}
	wad := get_iwad() or { return }
	mut index := map[string]int{}
	for i, name in sprnames {
		index[name] = i
	}
	start := wad.find_lump_index('S_START')
	end := wad.find_lump_index('S_END')
	if start < 0 || end < 0 {
		return
	}
	for l in start + 1 .. end {
		name := wad.lumps[l].name.to_upper()
		if name.len < 6 || name[..4] !in index {
			continue
		}
		num := index[name[..4]]
		sprite_install(num, name, int(name[4]) - int(`A`), int(name[5]) - int(`0`), false)
		if name.len >= 8 {
			sprite_install(num, name, int(name[6]) - int(`A`), int(name[7]) - int(`0`),
				true)
		}
	}
}

pub fn r_clear_sprites() {
	visthings.clear()
	wallsegs.clear()
}

// The colormap offset for a light level at a given scale.
fn r_light_colormap(lightnum int, scale Fixed) int {
	if view_fixedcolormap != 0 {
		return view_fixedcolormap * 256
	}
	mut index := int(scale >> lightscaleshift)
	if index >= maxlightscale {
		index = maxlightscale - 1
	}
	brightest := (lightlevels - 1 - lightnum) * 2 * numcolormaps / lightlevels
	mut level := brightest - index / 2
	if level < 0 {
		level = 0
	}
	if level >= numcolormaps {
		level = numcolormaps - 1
	}
	return level * 256
}

// During BSP traversal, this adds sprites by sector.
pub fn r_add_sprites(sec &Sector) {
	// A sector might have been split into several subsectors during BSP
	// building. Thus we check whether it was already added.
	if sec.validcount == validcount {
		return
	}
	unsafe {
		sec.validcount = validcount
	}
	mut lightnum := (int(sec.lightlevel) >> lightsegshift) + extralight
	if lightnum < 0 {
		lightnum = 0
	}
	if lightnum >= lightlevels {
		lightnum = lightlevels - 1
	}
	// Handle all things in sector.
	mut thing := sec.thinglist
	for thing != unsafe { nil } {
		r_project_sprite(thing, lightnum)
		thing = thing.snext
	}
}

// Generates a vissprite for a thing if it might be visible.
fn r_project_sprite(thing &Mobj, lightnum int) {
	if visthings.len >= max_vissprites {
		return
	}
	// transform the origin point
	tr_x := thing.x - viewx
	tr_y := thing.y - viewy
	tz := fixed_mul(tr_x, viewcos) + fixed_mul(tr_y, viewsin)
	// thing is behind view plane?
	if tz < sprite_minz {
		return
	}
	xscale := fixed_div(projection, tz)
	mut tx := fixed_mul(tr_x, viewsin) - fixed_mul(tr_y, viewcos)
	// too far off the side?
	if fixed_abs(tx) > (tz << 2) {
		return
	}
	// decide which patch to use for sprite relative to player
	num := int(thing.sprite)
	frame := thing.frame & ff_framemask
	if num < 0 || num >= sprite_frames.len || frame >= sprite_frames[num].len {
		return
	}
	def := unsafe { &sprite_frames[num][frame] }
	if !def.present {
		return
	}
	mut rot := 0
	if def.rotate {
		// choose a different rotation based on player view
		ang := r_point_to_angle(thing.x, thing.y)
		rot = int((ang - thing.angle + (ang45 / 2) * 9) >> 29)
	}
	lump := def.lump[rot]
	flipped := def.flip[rot]
	if lump == '' {
		return
	}
	img := st_patch(lump) or { return }
	// calculate edges of the shape
	tx -= Fixed(img.leftoffset << frac_bits)
	x1 := int((centerxfrac + fixed_mul(tx, xscale)) >> frac_bits)
	// off the right side?
	if x1 > screenwidth {
		return
	}
	tx += Fixed(img.width << frac_bits)
	x2 := int((centerxfrac + fixed_mul(tx, xscale)) >> frac_bits) - 1
	// off the left side
	if x2 < 0 {
		return
	}
	// store information in a vissprite
	mut vis := VisThing{
		scale: xscale
		gx:    thing.x
		gy:    thing.y
		gz:    thing.z
		gzt:   thing.z + Fixed(img.topoffset << frac_bits)
		x1:    if x1 < 0 { 0 } else { x1 }
		x2:    if x2 >= screenwidth { screenwidth - 1 } else { x2 }
		lump:  lump
	}
	vis.texturemid = vis.gzt - viewz
	iscale := fixed_div(frac_unit, xscale)
	if flipped {
		vis.startfrac = Fixed((img.width << frac_bits) - 1)
		vis.xiscale = -iscale
	} else {
		vis.startfrac = 0
		vis.xiscale = iscale
	}
	if vis.x1 > x1 {
		vis.startfrac += vis.xiscale * (vis.x1 - x1)
	}
	// get light level
	if thing.flags & mf_shadow != 0 {
		vis.cmap = fuzz_cmap // shadow draw
	} else if view_fixedcolormap != 0 {
		vis.cmap = view_fixedcolormap * 256 // fixed map
	} else if thing.frame & ff_fullbright != 0 {
		vis.cmap = 0 // full bright
	} else {
		vis.cmap = r_light_colormap(lightnum, xscale) // diminished light
	}
	visthings << vis
}

// Returns 0 for the front side of a seg and 1 for the back.
fn r_point_on_seg_side(x Fixed, y Fixed, line &Seg) int {
	lx := line.v1.x
	ly := line.v1.y
	ldx := line.v2.x - lx
	ldy := line.v2.y - ly
	if ldx == 0 {
		if x <= lx {
			return if ldy > 0 { 1 } else { 0 }
		}
		return if ldy < 0 { 1 } else { 0 }
	}
	if ldy == 0 {
		if y <= ly {
			return if ldx < 0 { 1 } else { 0 }
		}
		return if ldx > 0 { 1 } else { 0 }
	}
	dx := x - lx
	dy := y - ly
	left := fixed_mul(Fixed(ldy >> frac_bits), dx)
	right := fixed_mul(dy, Fixed(ldx >> frac_bits))
	// front side when right < left
	return if right < left { 0 } else { 1 }
}

// Draws one column of a patch scaled into the view. Only the rows strictly
// between cliptop and clipbot are touched.
fn r_draw_masked_patch_column(x int, img PatchImage, col int, scale Fixed, texturemid Fixed, iscale Fixed, cmap int, cliptop int, clipbot int) {
	if col < 0 || col >= img.columnofs.len || x < 0 || x >= screenwidth {
		return
	}
	mut p := img.columnofs[col]
	if p <= 0 {
		return
	}
	mut buf := v_buffer()
	lit := cmap >= 0 && rv.colormap.len >= cmap + 256
	sprtopscreen := i64(centeryfrac) - ((i64(texturemid) * i64(scale)) >> frac_bits)
	for p + 3 < img.data.len {
		topdelta := int(img.data[p])
		if topdelta == 0xff {
			break
		}
		length := int(img.data[p + 1])
		// calculate unclipped screen coordinates for post
		topscreen := sprtopscreen + i64(scale) * topdelta
		bottomscreen := topscreen + i64(scale) * length
		mut yl := int((topscreen + frac_unit - 1) >> frac_bits)
		mut yh := int((bottomscreen - 1) >> frac_bits)
		if yh >= clipbot {
			yh = clipbot - 1
		}
		if yl <= cliptop {
			yl = cliptop + 1
		}
		if yl <= yh && p + 3 + length <= img.data.len {
			mut frac := i64(texturemid) - (i64(topdelta) << frac_bits) +
				i64(yl - v_centery) * i64(iscale)
			for y in yl .. yh + 1 {
				mut ty := int(frac >> frac_bits)
				if ty < 0 {
					ty = 0
				}
				if ty >= length {
					ty = length - 1
				}
				at := y * screenwidth + x
				if cmap == fuzz_cmap {
					// Spectres: darken what is already there, jittered.
					mut from := at + fuzzoffset[fuzzpos] * screenwidth
					if from < 0 || from >= r_viewheight * screenwidth {
						from = at
					}
					if rv.colormap.len >= 7 * 256 {
						buf[at] = rv.colormap[6 * 256 + int(buf[from])]
					}
					fuzzpos = (fuzzpos + 1) % fuzzoffset.len
				} else {
					c := img.data[p + 3 + ty]
					buf[at] = if lit { rv.colormap[cmap + int(c)] } else { c }
				}
				frac += i64(iscale)
			}
		}
		p += length + 4
	}
}

// Draws the see-through middle texture of a two sided wall between x1 and x2.
fn r_render_masked_seg_range(mut ds WallSeg, x1 int, x2 int) {
	curline := ds.curline
	front := curline.frontsector
	back := curline.backsector
	side := curline.sidedef
	if front == unsafe { nil } || back == unsafe { nil } {
		return
	}
	texnum := texture_translate(int(side.midtexture))
	wt := get_wall_texture(texnum)
	if wt.width <= 0 || wt.masks.len == 0 {
		return
	}
	mut lightnum := (int(front.lightlevel) >> lightsegshift) + extralight
	if curline.v1.y == curline.v2.y {
		lightnum--
	} else if curline.v1.x == curline.v2.x {
		lightnum++
	}
	if lightnum < 0 {
		lightnum = 0
	}
	if lightnum >= lightlevels {
		lightnum = lightlevels - 1
	}
	// find positioning
	mut texturemid := Fixed(0)
	if int(curline.linedef.flags) & ml_dontpegbottom != 0 {
		low := if front.floorheight > back.floorheight { front.floorheight } else { back.floorheight }
		texturemid = low + Fixed(wt.height << frac_bits) - viewz
	} else {
		high := if front.ceilingheight < back.ceilingheight {
			front.ceilingheight
		} else {
			back.ceilingheight
		}
		texturemid = high - viewz
	}
	texturemid += side.rowoffset
	mut buf := v_buffer()
	mut scale := Fixed(ds.scale1 + ds.scalestep * (x1 - ds.x1))
	// draw the columns
	for x in x1 .. x2 + 1 {
		i := x - ds.x1
		texcol := ds.maskedcol[i]
		if texcol != no_masked_col && scale > 0 {
			c := ((texcol % wt.width) + wt.width) % wt.width
			column := wt.columns[c]
			mask := wt.masks[c]
			cmap := r_light_colormap(lightnum, scale)
			lit := rv.colormap.len >= cmap + 256
			iscale := Fixed(i32(u32(0xffffffff) / u32(scale)))
			top := i64(centeryfrac) - ((i64(texturemid) * i64(scale)) >> frac_bits)
			bottom := top + i64(scale) * wt.height
			mut yl := int((top + frac_unit - 1) >> frac_bits)
			mut yh := int((bottom - 1) >> frac_bits)
			if yh >= ds.bottomclip[i] {
				yh = ds.bottomclip[i] - 1
			}
			if yl <= ds.topclip[i] {
				yl = ds.topclip[i] + 1
			}
			mut frac := i64(texturemid) + i64(yl - v_centery) * i64(iscale)
			for y in yl .. yh + 1 {
				ty := int(frac >> frac_bits)
				frac += i64(iscale)
				if ty < 0 || ty >= column.len || mask[ty] == 0 {
					continue
				}
				pix := column[ty]
				buf[y * screenwidth + x] = if lit { rv.colormap[cmap + int(pix)] } else { pix }
			}
			ds.maskedcol[i] = no_masked_col
		}
		scale += ds.scalestep
	}
}

fn r_draw_vis_thing(vis &VisThing) {
	img := st_patch(vis.lump) or { return }
	iscale := if vis.xiscale < 0 { -vis.xiscale } else { vis.xiscale }
	mut frac := vis.startfrac
	for x in vis.x1 .. vis.x2 + 1 {
		col := int(frac >> frac_bits)
		frac += vis.xiscale
		if col < 0 || col >= img.width {
			continue
		}
		r_draw_masked_patch_column(x, img, col, vis.scale, vis.texturemid, iscale, vis.cmap,
			spr_cliptop[x], spr_clipbot[x])
	}
}

// Clips one thing against every wall in front of it and draws it.
fn r_draw_sprite(spr &VisThing) {
	for x in spr.x1 .. spr.x2 + 1 {
		spr_clipbot[x] = -2
		spr_cliptop[x] = -2
	}
	// Scan drawsegs from end to start for obscuring segs. The first drawseg
	// that has a greater scale is the clip seg.
	for d := wallsegs.len - 1; d >= 0; d-- {
		mut ds := unsafe { &wallsegs[d] }
		// determine if the drawseg obscures the sprite
		if ds.x1 > spr.x2 || ds.x2 < spr.x1 || (ds.silhouette == 0 && !ds.masked) {
			continue // does not cover sprite
		}
		r1 := if ds.x1 < spr.x1 { spr.x1 } else { ds.x1 }
		r2 := if ds.x2 > spr.x2 { spr.x2 } else { ds.x2 }
		mut scale := ds.scale1
		mut lowscale := ds.scale2
		if ds.scale2 > ds.scale1 {
			scale = ds.scale2
			lowscale = ds.scale1
		}
		if scale < spr.scale
			|| (lowscale < spr.scale && r_point_on_seg_side(spr.gx, spr.gy, ds.curline) == 0) {
			// masked mid texture?
			if ds.masked {
				r_render_masked_seg_range(mut ds, r1, r2)
			}
			continue // seg is behind sprite
		}
		// clip this piece of the sprite
		mut silhouette := ds.silhouette
		if spr.gz >= ds.bsilheight {
			silhouette &= ~sil_bottom
		}
		if spr.gzt <= ds.tsilheight {
			silhouette &= ~sil_top
		}
		for x in r1 .. r2 + 1 {
			if silhouette & sil_bottom != 0 && spr_clipbot[x] == -2 {
				spr_clipbot[x] = ds.bottomclip[x - ds.x1]
			}
			if silhouette & sil_top != 0 && spr_cliptop[x] == -2 {
				spr_cliptop[x] = ds.topclip[x - ds.x1]
			}
		}
	}
	// all clipping has been performed, so draw the sprite
	// check for unclipped columns
	for x in spr.x1 .. spr.x2 + 1 {
		if spr_clipbot[x] == -2 {
			spr_clipbot[x] = r_viewheight
		}
		if spr_cliptop[x] == -2 {
			spr_cliptop[x] = -1
		}
	}
	r_draw_vis_thing(spr)
}

// Draws everything see-through: things from far to near, then any masked
// wall textures that no thing has already forced out.
pub fn r_draw_masked() {
	visthings.sort(a.scale < b.scale)
	for i in 0 .. visthings.len {
		r_draw_sprite(unsafe { &visthings[i] })
	}
	// render any remaining masked mid textures
	for d := wallsegs.len - 1; d >= 0; d-- {
		mut ds := unsafe { &wallsegs[d] }
		if ds.masked {
			r_render_masked_seg_range(mut ds, ds.x1, ds.x2)
		}
	}
}
