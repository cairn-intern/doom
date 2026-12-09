@[has_globals]
module core

// Line of sight checks, using the REJECT table and the BSP tree.

__global sightzstart = Fixed(0) // eye z of looker
__global sight_topslope = Fixed(0)
__global sight_bottomslope = Fixed(0) // slopes to top and bottom of target
__global strace = DivLine{} // from t1 to t2
__global sight_t2x = Fixed(0)
__global sight_t2y = Fixed(0)

// Returns side 0 (front), 1 (back), or 2 (on).
fn p_divline_side(x Fixed, y Fixed, node &DivLine) int {
	if node.dx == 0 {
		if x == node.x {
			return 2
		}
		if x <= node.x {
			return if node.dy > 0 { 1 } else { 0 }
		}
		return if node.dy < 0 { 1 } else { 0 }
	}
	if node.dy == 0 {
		// The original compares x here, a quirk kept for the same results.
		if x == node.y {
			return 2
		}
		if y <= node.y {
			return if node.dx < 0 { 1 } else { 0 }
		}
		return if node.dx > 0 { 1 } else { 0 }
	}
	dx := int(x - node.x)
	dy := int(y - node.y)
	left := (int(node.dy) >> frac_bits) * (dx >> frac_bits)
	right := (dy >> frac_bits) * (int(node.dx) >> frac_bits)
	if right < left {
		return 0 // front side
	}
	if left == right {
		return 2
	}
	return 1 // back side
}

pub fn sector_index(sec &Sector) int {
	return int((u64(voidptr(sec)) - u64(voidptr(unsafe { &sectors[0] }))) / u64(sizeof(Sector)))
}

pub fn line_index(line &Line) int {
	return int((u64(voidptr(line)) - u64(voidptr(unsafe { &lines[0] }))) / u64(sizeof(Line)))
}

// Returns true if strace crosses the given subsector successfully.
fn p_cross_subsector(num int) bool {
	sub := subsectors[num]
	for i in 0 .. int(sub.numlines) {
		seg := segs[int(sub.firstline) + i]
		mut line := seg.linedef
		// allready checked other side?
		if line.validcount == validcount {
			continue
		}
		line.validcount = validcount
		v1 := line.v1
		v2 := line.v2
		mut s1 := p_divline_side(v1.x, v1.y, &strace)
		mut s2 := p_divline_side(v2.x, v2.y, &strace)
		// line isn't crossed?
		if s1 == s2 {
			continue
		}
		divl := DivLine{
			x:  v1.x
			y:  v1.y
			dx: v2.x - v1.x
			dy: v2.y - v1.y
		}
		s1 = p_divline_side(strace.x, strace.y, &divl)
		s2 = p_divline_side(sight_t2x, sight_t2y, &divl)
		// line isn't crossed?
		if s1 == s2 {
			continue
		}
		// stop because it is not two sided anyway
		if line.backsector == unsafe { nil } || seg.backsector == unsafe { nil } {
			return false
		}
		// crosses a two sided line
		front := seg.frontsector
		back := seg.backsector
		// no wall to block sight with?
		if front.floorheight == back.floorheight && front.ceilingheight == back.ceilingheight {
			continue
		}
		// possible occluder because of ceiling height differences
		top := if front.ceilingheight < back.ceilingheight {
			front.ceilingheight
		} else {
			back.ceilingheight
		}
		// because of floor height differences
		bottom := if front.floorheight > back.floorheight {
			front.floorheight
		} else {
			back.floorheight
		}
		// quick test for totally closed doors
		if bottom >= top {
			return false // stop
		}
		frac := p_intercept_vector(&strace, &divl)
		if front.floorheight != back.floorheight {
			slope := fixed_div(bottom - sightzstart, frac)
			if slope > sight_bottomslope {
				sight_bottomslope = slope
			}
		}
		if front.ceilingheight != back.ceilingheight {
			slope := fixed_div(top - sightzstart, frac)
			if slope < sight_topslope {
				sight_topslope = slope
			}
		}
		if sight_topslope <= sight_bottomslope {
			return false // stop
		}
	}
	// passed the subsector ok
	return true
}

// Returns true if strace crosses the given node successfully.
fn p_cross_bsp_node(bspnum int) bool {
	if bspnum & nf_subsector != 0 {
		if numnodes == 0 {
			return p_cross_subsector(0)
		}
		return p_cross_subsector(bspnum & ~nf_subsector)
	}
	bsp := nodes[bspnum]
	div := DivLine{
		x:  bsp.x
		y:  bsp.y
		dx: bsp.dx
		dy: bsp.dy
	}
	// decide which side the start point is on
	mut side := p_divline_side(strace.x, strace.y, &div)
	if side == 2 {
		side = 0 // an "on" should cross both sides
	}
	// cross the starting side
	if !p_cross_bsp_node(int(bsp.children[side])) {
		return false
	}
	// the partition plane is crossed here
	if side == p_divline_side(sight_t2x, sight_t2y, &div) {
		// the line doesn't touch the other side
		return true
	}
	// cross the ending side
	return p_cross_bsp_node(int(bsp.children[side ^ 1]))
}

// Returns true if a straight line between t1 and t2 is unobstructed.
pub fn p_check_sight(t1 &Mobj, t2 &Mobj) bool {
	// First check for trivial rejection: determine the subsector entries in
	// the REJECT table.
	s1 := sector_index(t1.subsector.sector)
	s2 := sector_index(t2.subsector.sector)
	pnum := s1 * numsectors + s2
	bytenum := pnum >> 3
	bitnum := u8(1 << (pnum & 7))
	// check in REJECT table
	if bytenum < rejectmatrix.len && rejectmatrix[bytenum] & bitnum != 0 {
		// can't possibly be connected
		return false
	}
	// An unobstructed LOS is possible. Now look from eyes of t1 to any part of t2.
	validcount++
	sightzstart = t1.z + t1.height - (t1.height >> 2)
	sight_topslope = (t2.z + t2.height) - sightzstart
	sight_bottomslope = t2.z - sightzstart
	strace = DivLine{
		x:  t1.x
		y:  t1.y
		dx: t2.x - t1.x
		dy: t2.y - t1.y
	}
	sight_t2x = t2.x
	sight_t2y = t2.y
	// the head node is the last node output
	return p_cross_bsp_node(numnodes - 1)
}
