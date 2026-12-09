@[has_globals]
module core

// BSP traversal: walks the node tree front to back, clips each seg against
// the screen columns already covered by solid walls, and hands the visible
// ranges to r_store_wall_range().

struct ClipRange {
mut:
	first int
	last  int
}

const no_plane = -1

// All renderer state for one frame lives here instead of in separate globals.
struct RenderView {
mut:
	// Projection tables, built once.
	angletox   []int
	xtoangle   []u32
	clipangle  u32
	yslope     []Fixed
	distscale  []Fixed
	colormap   []u8
	sky_tex    int = -1
	flat_cache map[int][]u8
	ready      bool
	// Occlusion.
	solidsegs   []ClipRange
	floorclip   []int
	ceilingclip []int
	// Current subsector and seg.
	frontsector &Sector = unsafe { nil }
	backsector  &Sector = unsafe { nil }
	curline     &Seg    = unsafe { nil }
	floorplane   int = no_plane
	ceilingplane int = no_plane
	// Current wall range.
	angle1       u32
	normalangle  u32
	centerangle  u32
	distance     Fixed
	offset       Fixed
	x            int
	startx       int
	stopx        int
	masked       bool
	maskedcol    []int
	scale        Fixed
	scalestep    Fixed
	midtexture    int = -1
	toptexture    int = -1
	bottomtexture int = -1
	midtexturemid    Fixed
	toptexturemid    Fixed
	bottomtexturemid Fixed
	markfloor    bool
	markceiling  bool
	segtextured  bool
	lightnum     int
	topfrac      i64
	topstep      i64
	bottomfrac   i64
	bottomstep   i64
	pixhigh      i64
	pixhighstep  i64
	pixlow       i64
	pixlowstep   i64
	// Visplanes.
	planes      []Visplane
	spanstart   []int
	basexscale  Fixed
	baseyscale  Fixed
	planeheight Fixed
	planelight  int
	planeflat   []u8
}

__global rv = RenderView{}

// For each of the 9 positions of the view point relative to a bounding box
// (plus padding), the two box corners that span it as seen from the view.
const checkcoord = [
	[3, 0, 2, 1],
	[3, 0, 2, 0],
	[3, 1, 2, 0],
	[0, 0, 0, 0],
	[2, 0, 2, 1],
	[0, 0, 0, 0],
	[3, 1, 3, 0],
	[0, 0, 0, 0],
	[2, 0, 3, 1],
	[2, 1, 3, 1],
	[2, 1, 3, 0],
]

pub fn r_init_bsp() {
	r_clear_clip_segs()
}

pub fn r_clear_clip_segs() {
	rv.solidsegs = [ClipRange{-0x7fffffff, -1}, ClipRange{screenwidth, 0x7fffffff}]
}

pub fn r_clear_draw_segs() {
	rv.floorclip = []int{len: screenwidth, init: r_viewheight}
	rv.ceilingclip = []int{len: screenwidth, init: -1}
}

// A solid wall covers its columns completely: draw the parts not yet
// covered and merge the range into the covered list.
fn r_clip_solid_wall_segment(first int, last int) {
	mut start := 0
	for rv.solidsegs[start].last < first - 1 {
		start++
	}
	if first < rv.solidsegs[start].first {
		if last < rv.solidsegs[start].first - 1 {
			// Entirely visible, and it does not touch a neighbour.
			r_store_wall_range(first, last)
			rv.solidsegs.insert(start, ClipRange{first, last})
			return
		}
		r_store_wall_range(first, rv.solidsegs[start].first - 1)
		rv.solidsegs[start].first = first
	}
	if last <= rv.solidsegs[start].last {
		return
	}
	mut next := start
	mut merged := false
	for last >= rv.solidsegs[next + 1].first - 1 {
		r_store_wall_range(rv.solidsegs[next].last + 1, rv.solidsegs[next + 1].first - 1)
		next++
		if last <= rv.solidsegs[next].last {
			rv.solidsegs[start].last = rv.solidsegs[next].last
			merged = true
			break
		}
	}
	if !merged {
		r_store_wall_range(rv.solidsegs[next].last + 1, last)
		rv.solidsegs[start].last = last
	}
	if next > start {
		rv.solidsegs.delete_many(start + 1, next - start)
	}
}

// A two-sided line with an opening: draw the visible parts but leave the
// columns open for whatever lies behind.
fn r_clip_pass_wall_segment(first int, last int) {
	mut start := 0
	for rv.solidsegs[start].last < first - 1 {
		start++
	}
	if first < rv.solidsegs[start].first {
		if last < rv.solidsegs[start].first - 1 {
			r_store_wall_range(first, last)
			return
		}
		r_store_wall_range(first, rv.solidsegs[start].first - 1)
	}
	if last <= rv.solidsegs[start].last {
		return
	}
	for last >= rv.solidsegs[start + 1].first - 1 {
		r_store_wall_range(rv.solidsegs[start].last + 1, rv.solidsegs[start + 1].first - 1)
		start++
		if last <= rv.solidsegs[start].last {
			return
		}
	}
	r_store_wall_range(rv.solidsegs[start].last + 1, last)
}

// Clips a view-relative angle pair to the field of view. Returns false when
// the span is entirely off screen.
fn r_clip_angles(mut a1 &u32, mut a2 &u32, span u32) bool {
	unsafe {
		mut tspan := *a1 + rv.clipangle
		if tspan > 2 * rv.clipangle {
			tspan -= 2 * rv.clipangle
			if tspan >= span {
				return false
			}
			*a1 = rv.clipangle
		}
		tspan = rv.clipangle - *a2
		if tspan > 2 * rv.clipangle {
			tspan -= 2 * rv.clipangle
			if tspan >= span {
				return false
			}
			*a2 = u32(0) - rv.clipangle
		}
	}
	return true
}

fn r_add_line(line &Seg) {
	rv.curline = unsafe { line }
	mut angle1 := r_point_to_angle(line.v1.x, line.v1.y)
	mut angle2 := r_point_to_angle(line.v2.x, line.v2.y)
	span := angle1 - angle2
	if span >= ang180 {
		// Facing away from the view.
		return
	}
	rv.angle1 = angle1
	angle1 -= viewangle
	angle2 -= viewangle
	if !r_clip_angles(mut &angle1, mut &angle2, span) {
		return
	}
	x1 := rv.angletox[(angle1 + ang90) >> angletofineshift]
	x2 := rv.angletox[(angle2 + ang90) >> angletofineshift]
	if x1 >= x2 {
		return
	}
	rv.backsector = line.backsector
	front := rv.frontsector
	back := rv.backsector
	if back == unsafe { nil } {
		r_clip_solid_wall_segment(x1, x2 - 1)
		return
	}
	// A closed door.
	if back.ceilingheight <= front.floorheight || back.floorheight >= front.ceilingheight {
		r_clip_solid_wall_segment(x1, x2 - 1)
		return
	}
	// A window.
	if back.ceilingheight != front.ceilingheight || back.floorheight != front.floorheight {
		r_clip_pass_wall_segment(x1, x2 - 1)
		return
	}
	// Identical sectors on both sides and nothing to draw between them.
	if back.ceilingpic == front.ceilingpic && back.floorpic == front.floorpic
		&& back.lightlevel == front.lightlevel && line.sidedef.midtexture < 0 {
		return
	}
	r_clip_pass_wall_segment(x1, x2 - 1)
}

// True when some part of the box could still be visible.
fn r_check_bbox(bbox [4]Fixed) bool {
	boxx := if viewx <= bbox[box_left] {
		0
	} else if viewx < bbox[box_right] {
		1
	} else {
		2
	}
	boxy := if viewy >= bbox[box_top] {
		0
	} else if viewy > bbox[box_bottom] {
		1
	} else {
		2
	}
	boxpos := (boxy << 2) + boxx
	if boxpos == 5 {
		return true
	}
	cc := checkcoord[boxpos]
	mut angle1 := r_point_to_angle(bbox[cc[0]], bbox[cc[1]]) - viewangle
	mut angle2 := r_point_to_angle(bbox[cc[2]], bbox[cc[3]]) - viewangle
	span := angle1 - angle2
	if span >= ang180 {
		return true
	}
	if !r_clip_angles(mut &angle1, mut &angle2, span) {
		return false
	}
	sx1 := rv.angletox[(angle1 + ang90) >> angletofineshift]
	mut sx2 := rv.angletox[(angle2 + ang90) >> angletofineshift]
	if sx1 >= sx2 {
		return false
	}
	sx2--
	mut start := 0
	for rv.solidsegs[start].last < sx2 {
		start++
	}
	if sx1 >= rv.solidsegs[start].first && sx2 <= rv.solidsegs[start].last {
		return false
	}
	return true
}

fn r_subsector(num int) {
	if num < 0 || num >= subsectors.len {
		return
	}
	sub := unsafe { &subsectors[num] }
	if sub.sector == unsafe { nil } {
		return
	}
	rv.frontsector = sub.sector
	front := rv.frontsector
	rv.floorplane = if front.floorheight < viewz {
		r_find_plane(front.floorheight, flat_translate(int(front.floorpic)), int(front.lightlevel))
	} else {
		no_plane
	}
	rv.ceilingplane = if front.ceilingheight > viewz || int(front.ceilingpic) == skyflatnum {
		r_find_plane(front.ceilingheight, flat_translate(int(front.ceilingpic)), int(front.lightlevel))
	} else {
		no_plane
	}
	r_add_sprites(front)
	for i in 0 .. int(sub.numlines) {
		idx := int(sub.firstline) + i
		if idx < 0 || idx >= segs.len {
			break
		}
		seg := unsafe { &segs[idx] }
		if seg.v1 == unsafe { nil } || seg.v2 == unsafe { nil } || seg.sidedef == unsafe { nil }
			|| seg.linedef == unsafe { nil } {
			continue
		}
		r_add_line(seg)
	}
}

pub fn r_render_bsp_node(bspnum int) {
	if bspnum & nf_subsector != 0 {
		r_subsector(bspnum & ~nf_subsector)
		return
	}
	if bspnum < 0 || bspnum >= nodes.len {
		return
	}
	bsp := unsafe { &nodes[bspnum] }
	side := r_point_on_side(viewx, viewy, bsp)
	r_render_bsp_node(int(bsp.children[side]))
	if r_check_bbox(bsp.bbox[side ^ 1]) {
		r_render_bsp_node(int(bsp.children[side ^ 1]))
	}
}
