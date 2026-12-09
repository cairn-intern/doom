@[has_globals]
module core

// Map geometry helpers for movement and line-of-fire: which side of a line a
// point is on, the gap a two-sided line leaves open, linking things into
// sectors and the blockmap, and walking a path through both.

pub const pt_addlines = 1
pub const pt_addthings = 2
pub const pt_earlyout = 4

// One thing or line crossed by a traced path, with how far along it was hit.
pub struct Intercept {
pub mut:
	frac    Fixed
	isaline bool
	thing   &Mobj = unsafe { nil }
	line    &Line = unsafe { nil }
}

__global intercepts = []Intercept{}
__global trace = DivLine{}
__global trace_earlyout = false

// The opening left by the last line given to p_line_opening.
__global opentop = Fixed(0)
__global openbottom = Fixed(0)
__global openrange = Fixed(0)
__global lowfloor = Fixed(0)

// Gives an estimation of distance (not exact).
pub fn p_approx_distance(dx Fixed, dy Fixed) Fixed {
	ax := if dx < 0 { -dx } else { dx }
	ay := if dy < 0 { -dy } else { dy }
	if ax < ay {
		return ax + ay - (ax >> 1)
	}
	return ax + ay - (ay >> 1)
}

// Returns 0 for the front side of the line, 1 for the back.
pub fn p_point_on_line_side(x Fixed, y Fixed, line &Line) int {
	if line.dx == 0 {
		if x <= line.v1.x {
			return if line.dy > 0 { 1 } else { 0 }
		}
		return if line.dy < 0 { 1 } else { 0 }
	}
	if line.dy == 0 {
		if y <= line.v1.y {
			return if line.dx < 0 { 1 } else { 0 }
		}
		return if line.dx > 0 { 1 } else { 0 }
	}
	dx := x - line.v1.x
	dy := y - line.v1.y
	left := fixed_mul(line.dy >> frac_bits, dx)
	right := fixed_mul(dy, line.dx >> frac_bits)
	return if right < left { 0 } else { 1 }
}

// Considers the line to be infinite. Returns side 0 or 1, or -1 if the box
// crosses the line.
pub fn p_box_on_line_side(box [4]Fixed, ld &Line) int {
	mut p1 := 0
	mut p2 := 0
	match ld.slopetype {
		.horizontal {
			p1 = if box[box_top] > ld.v1.y { 1 } else { 0 }
			p2 = if box[box_bottom] > ld.v1.y { 1 } else { 0 }
			if ld.dx < 0 {
				p1 ^= 1
				p2 ^= 1
			}
		}
		.vertical {
			p1 = if box[box_right] < ld.v1.x { 1 } else { 0 }
			p2 = if box[box_left] < ld.v1.x { 1 } else { 0 }
			if ld.dy < 0 {
				p1 ^= 1
				p2 ^= 1
			}
		}
		.positive {
			p1 = p_point_on_line_side(box[box_left], box[box_top], ld)
			p2 = p_point_on_line_side(box[box_right], box[box_bottom], ld)
		}
		.negative {
			p1 = p_point_on_line_side(box[box_right], box[box_top], ld)
			p2 = p_point_on_line_side(box[box_left], box[box_bottom], ld)
		}
	}
	if p1 == p2 {
		return p1
	}
	return -1
}

pub fn p_point_on_divline_side(x Fixed, y Fixed, line &DivLine) int {
	if line.dx == 0 {
		if x <= line.x {
			return if line.dy > 0 { 1 } else { 0 }
		}
		return if line.dy < 0 { 1 } else { 0 }
	}
	if line.dy == 0 {
		if y <= line.y {
			return if line.dx < 0 { 1 } else { 0 }
		}
		return if line.dx > 0 { 1 } else { 0 }
	}
	dx := x - line.x
	dy := y - line.y
	// Try to quickly decide by looking at sign bits.
	if (int(line.dy) ^ int(line.dx) ^ int(dx) ^ int(dy)) < 0 {
		if (int(line.dy) ^ int(dx)) < 0 {
			return 1
		}
		return 0
	}
	left := fixed_mul(line.dy >> 8, dx >> 8)
	right := fixed_mul(dy >> 8, line.dx >> 8)
	return if right < left { 0 } else { 1 }
}

pub fn p_make_divline(li &Line) DivLine {
	return DivLine{
		x:  li.v1.x
		y:  li.v1.y
		dx: li.dx
		dy: li.dy
	}
}

// Returns the fractional intercept point along the first divline.
pub fn p_intercept_vector(v2 &DivLine, v1 &DivLine) Fixed {
	den := fixed_mul(v1.dy >> 8, v2.dx) - fixed_mul(v1.dx >> 8, v2.dy)
	if den == 0 {
		return 0
	}
	num := fixed_mul((v1.x - v2.x) >> 8, v1.dy) + fixed_mul((v2.y - v1.y) >> 8, v1.dx)
	return fixed_div(num, den)
}

// Sets opentop and openbottom to the window through a two sided line.
pub fn p_line_opening(linedef &Line) {
	if linedef.sidenum[1] == -1 || linedef.backsector == unsafe { nil } {
		// single sided line
		openrange = 0
		return
	}
	front := linedef.frontsector
	back := linedef.backsector
	opentop = if front.ceilingheight < back.ceilingheight {
		front.ceilingheight
	} else {
		back.ceilingheight
	}
	if front.floorheight > back.floorheight {
		openbottom = front.floorheight
		lowfloor = back.floorheight
	} else {
		openbottom = back.floorheight
		lowfloor = front.floorheight
	}
	openrange = opentop - openbottom
}

fn p_block_index(x Fixed, y Fixed) int {
	blockx := int(x - bmaporgx) >> mapblockshift
	blocky := int(y - bmaporgy) >> mapblockshift
	if blockx < 0 || blocky < 0 || blockx >= bmapwidth || blocky >= bmapheight {
		return -1
	}
	return blocky * bmapwidth + blockx
}

// Unlinks a thing from block map and sectors. On each position change,
// blockmap and sector links can change.
pub fn p_unset_thing_position(thing &Mobj) {
	unsafe {
		if thing.flags & mf_nosector == 0 {
			if thing.snext != nil {
				thing.snext.sprev = thing.sprev
			}
			if thing.sprev != nil {
				thing.sprev.snext = thing.snext
			} else if thing.subsector != nil {
				thing.subsector.sector.thinglist = thing.snext
			}
			thing.snext = nil
			thing.sprev = nil
		}
		if thing.flags & mf_noblockmap == 0 {
			if thing.bnext != nil {
				thing.bnext.bprev = thing.bprev
			}
			if thing.bprev != nil {
				thing.bprev.bnext = thing.bnext
			} else {
				idx := p_block_index(thing.x, thing.y)
				if idx >= 0 {
					blocklinks[idx] = thing.bnext
				}
			}
			// Doom leaves the thing's own links set, so a block walk that is on
			// it when it is unlinked still goes on to the next thing.
		}
	}
}

// Links a thing into both a block and a subsector based on its x y.
pub fn p_set_thing_position(thing &Mobj) {
	unsafe {
		ss := r_point_in_subsector(thing.x, thing.y)
		thing.subsector = ss
		if thing.flags & mf_nosector == 0 {
			sec := ss.sector
			thing.sprev = nil
			thing.snext = sec.thinglist
			if sec.thinglist != nil {
				sec.thinglist.sprev = thing
			}
			sec.thinglist = thing
		}
		if thing.flags & mf_noblockmap == 0 {
			idx := p_block_index(thing.x, thing.y)
			if idx >= 0 {
				thing.bprev = nil
				thing.bnext = blocklinks[idx]
				if blocklinks[idx] != nil {
					blocklinks[idx].bprev = thing
				}
				blocklinks[idx] = thing
			} else {
				// thing is off the map
				thing.bnext = nil
				thing.bprev = nil
			}
		}
	}
}

// Calls func for every line in a block until it returns false. A line that
// spans several blocks is only given once per validcount.
pub fn p_block_lines_iterator(x int, y int, func fn (&Line) bool) bool {
	if x < 0 || y < 0 || x >= bmapwidth || y >= bmapheight {
		return true
	}
	// Each cell holds an offset, counted in 16-bit words from the start of
	// the lump, to a list of line numbers ending with -1. The list opens with
	// a 0 meant as a marker, but Doom reads it as line 0 like the rest, so
	// line 0 is checked from every block; the order matters to demos.
	mut i := int(u16(blockmap[y * bmapwidth + x]))
	for i < blockmaplump.len {
		num := int(blockmaplump[i])
		if num == -1 {
			break
		}
		i++
		if num < 0 || num >= numlines {
			continue
		}
		mut ld := unsafe { &lines[num] }
		if ld.validcount == validcount {
			continue
		}
		ld.validcount = validcount
		if !func(ld) {
			return false
		}
	}
	return true
}

pub fn p_block_things_iterator(x int, y int, func fn (&Mobj) bool) bool {
	if x < 0 || y < 0 || x >= bmapwidth || y >= bmapheight {
		return true
	}
	mut mobj := blocklinks[y * bmapwidth + x]
	for mobj != unsafe { nil } {
		// Step after the call, as Doom does: a thing the call unlinks keeps
		// its links, and a thing it removes can still be visited next.
		if !func(mobj) {
			return false
		}
		mobj = mobj.bnext
	}
	return true
}

fn pit_add_line_intercepts(ld &Line) bool {
	mut s1 := 0
	mut s2 := 0
	// avoid precision problems with two routines
	if trace.dx > frac_unit * 16 || trace.dy > frac_unit * 16 || trace.dx < -frac_unit * 16
		|| trace.dy < -frac_unit * 16 {
		s1 = p_point_on_divline_side(ld.v1.x, ld.v1.y, &trace)
		s2 = p_point_on_divline_side(ld.v2.x, ld.v2.y, &trace)
	} else {
		s1 = p_point_on_line_side(trace.x, trace.y, ld)
		s2 = p_point_on_line_side(trace.x + trace.dx, trace.y + trace.dy, ld)
	}
	if s1 == s2 {
		return true // line isn't crossed
	}
	dl := p_make_divline(ld)
	frac := p_intercept_vector(&trace, &dl)
	if frac < 0 {
		return true // behind source
	}
	// try to early out the check
	if trace_earlyout && frac < frac_unit && ld.backsector == unsafe { nil } {
		return false // stop checking
	}
	intercepts << Intercept{
		frac:    frac
		isaline: true
		line:    unsafe { ld }
	}
	return true
}

fn pit_add_thing_intercepts(thing &Mobj) bool {
	tracepositive := (int(trace.dx) ^ int(trace.dy)) > 0
	mut x1 := thing.x - thing.radius
	mut y1 := thing.y - thing.radius
	mut x2 := thing.x + thing.radius
	mut y2 := thing.y + thing.radius
	// check a corner to corner crossection for hit
	if tracepositive {
		y1 = thing.y + thing.radius
		y2 = thing.y - thing.radius
	}
	s1 := p_point_on_divline_side(x1, y1, &trace)
	s2 := p_point_on_divline_side(x2, y2, &trace)
	if s1 == s2 {
		return true // line isn't crossed
	}
	dl := DivLine{
		x:  x1
		y:  y1
		dx: x2 - x1
		dy: y2 - y1
	}
	frac := p_intercept_vector(&trace, &dl)
	if frac < 0 {
		return true // behind source
	}
	intercepts << Intercept{
		frac:  frac
		thing: thing
	}
	return true
}

// Gives the intercepts to func nearest first. Returns true if the traverser
// function returns true for all of them.
fn p_traverse_intercepts(func fn (&Intercept) bool, maxfrac Fixed) bool {
	for _ in 0 .. intercepts.len {
		mut dist := Fixed(int_max)
		mut best := -1
		for i, scan in intercepts {
			if scan.frac < dist {
				dist = scan.frac
				best = i
			}
		}
		if best < 0 || dist > maxfrac {
			return true // checked everything in range
		}
		if !func(unsafe { &intercepts[best] }) {
			return false // don't bother going farther
		}
		intercepts[best].frac = Fixed(int_max)
	}
	return true
}

// Traces a line from x1,y1 to x2,y2, calling the traverser function for each
// thing or line crossed, nearest first. Returns true if the traverser
// function returns true for all lines.
pub fn p_path_traverse(ax1 Fixed, ay1 Fixed, ax2 Fixed, ay2 Fixed, flags int, trav fn (&Intercept) bool) bool {
	mut x1 := ax1
	mut y1 := ay1
	mut x2 := ax2
	mut y2 := ay2
	trace_earlyout = flags & pt_earlyout != 0
	validcount++
	intercepts.clear()

	if (int(x1 - bmaporgx) & (mapblocksize - 1)) == 0 {
		x1 += frac_unit // don't side exactly on a line
	}
	if (int(y1 - bmaporgy) & (mapblocksize - 1)) == 0 {
		y1 += frac_unit // don't side exactly on a line
	}
	trace = DivLine{
		x:  x1
		y:  y1
		dx: x2 - x1
		dy: y2 - y1
	}
	x1 -= bmaporgx
	y1 -= bmaporgy
	xt1 := int(x1) >> mapblockshift
	yt1 := int(y1) >> mapblockshift
	x2 -= bmaporgx
	y2 -= bmaporgy
	xt2 := int(x2) >> mapblockshift
	yt2 := int(y2) >> mapblockshift

	mut mapxstep := 0
	mut mapystep := 0
	mut partial := Fixed(frac_unit)
	mut xstep := Fixed(256 * frac_unit)
	mut ystep := Fixed(256 * frac_unit)
	absx := if x2 - x1 < 0 { x1 - x2 } else { x2 - x1 }
	absy := if y2 - y1 < 0 { y1 - y2 } else { y2 - y1 }

	if xt2 > xt1 {
		mapxstep = 1
		partial = frac_unit - ((x1 >> mapbtofrac) & (frac_unit - 1))
		ystep = fixed_div(y2 - y1, absx)
	} else if xt2 < xt1 {
		mapxstep = -1
		partial = (x1 >> mapbtofrac) & (frac_unit - 1)
		ystep = fixed_div(y2 - y1, absx)
	}
	mut yintercept := (y1 >> mapbtofrac) + fixed_mul(partial, ystep)

	partial = frac_unit
	if yt2 > yt1 {
		mapystep = 1
		partial = frac_unit - ((y1 >> mapbtofrac) & (frac_unit - 1))
		xstep = fixed_div(x2 - x1, absy)
	} else if yt2 < yt1 {
		mapystep = -1
		partial = (y1 >> mapbtofrac) & (frac_unit - 1)
		xstep = fixed_div(x2 - x1, absy)
	}
	mut xintercept := (x1 >> mapbtofrac) + fixed_mul(partial, xstep)

	// Step through map blocks. Count is present to prevent a round off error
	// from skipping the break.
	mut mapx := xt1
	mut mapy := yt1
	for _ in 0 .. 64 {
		if flags & pt_addlines != 0 {
			if !p_block_lines_iterator(mapx, mapy, pit_add_line_intercepts) {
				return false // early out
			}
		}
		if flags & pt_addthings != 0 {
			if !p_block_things_iterator(mapx, mapy, pit_add_thing_intercepts) {
				return false // early out
			}
		}
		if mapx == xt2 && mapy == yt2 {
			break
		}
		if (int(yintercept) >> frac_bits) == mapy {
			yintercept += ystep
			mapx += mapxstep
		} else if (int(xintercept) >> frac_bits) == mapx {
			xintercept += xstep
			mapy += mapystep
		}
	}
	// go through the sorted list
	return p_traverse_intercepts(trav, frac_unit)
}
