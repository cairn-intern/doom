@[has_globals]
module core

// Movement, collision handling, shooting and "use" tracing.

// The move being checked, shared with the blockmap callbacks.
__global tmthing = &Mobj(unsafe { nil })
__global tmflags = 0
__global tmx = Fixed(0)
__global tmy = Fixed(0)
__global tmbbox = [4]Fixed{}
// If floatok is true, the move would be ok at either tmfloorz or tmceilingz.
__global floatok = false
__global tmfloorz = Fixed(0)
__global tmceilingz = Fixed(0)
__global tmdropoffz = Fixed(0)
// Keeps track of the line that lowers the ceiling, so missiles don't explode
// against sky hack walls.
__global ceilingline = &Line(unsafe { nil })
// Special lines hit while moving, so they can be crossed once the move is
// proven valid.
__global spechit = []&Line{}

__global linetarget = &Mobj(unsafe { nil }) // who got hit (or nil)
__global shootthing = &Mobj(unsafe { nil })
__global shootz = Fixed(0) // height the shot leaves from
__global la_damage = 0
__global aimslope = Fixed(0)
__global topslope = Fixed(0) // slopes to top and bottom of target
__global bottomslope = Fixed(0)

__global slidemo = &Mobj(unsafe { nil })
__global bestslidefrac = Fixed(0)
__global bestslideline = &Line(unsafe { nil })
__global tmxmove = Fixed(0)
__global tmymove = Fixed(0)

__global usething = &Mobj(unsafe { nil })
__global bombsource = &Mobj(unsafe { nil })
__global bombspot = &Mobj(unsafe { nil })
__global bombdamage = 0
__global crushchange = false
__global nofit = false

const max_step = 24 * frac_unit

fn fixed_abs(v Fixed) Fixed {
	return if v < 0 { -v } else { v }
}

fn p_set_tm(thing &Mobj, x Fixed, y Fixed) {
	tmthing = unsafe { thing }
	tmflags = thing.flags
	tmx = x
	tmy = y
	tmbbox[box_top] = y + thing.radius
	tmbbox[box_bottom] = y - thing.radius
	tmbbox[box_right] = x + thing.radius
	tmbbox[box_left] = x - thing.radius
	newsubsec := r_point_in_subsector(x, y)
	ceilingline = unsafe { nil }
	// The base floor / ceiling is from the subsector that contains the
	// point. Any contacted lines the step closer together will adjust them.
	tmfloorz = newsubsec.sector.floorheight
	tmdropoffz = tmfloorz
	tmceilingz = newsubsec.sector.ceilingheight
	validcount++
	spechit.clear()
}

fn block_of(v Fixed, org Fixed) int {
	return int(v - org) >> mapblockshift
}

fn pit_stomp_thing(thing &Mobj) bool {
	if thing.flags & mf_shootable == 0 {
		return true
	}
	blockdist := thing.radius + tmthing.radius
	if fixed_abs(thing.x - tmx) >= blockdist || fixed_abs(thing.y - tmy) >= blockdist {
		return true // didn't hit it
	}
	// don't clip against self
	if thing == tmthing {
		return true
	}
	// monsters don't stomp things except on boss level
	if tmthing.player == unsafe { nil } && gamemap != 30 {
		return false
	}
	p_damage_mobj(thing, tmthing, tmthing, 10000)
	return true
}

// Moves a thing to a spot, killing whatever is already standing there.
pub fn p_teleport_move(thing &Mobj, x Fixed, y Fixed) bool {
	p_set_tm(thing, x, y)
	// stomp on any things contacted
	xl := block_of(tmbbox[box_left] - maxradius, bmaporgx)
	xh := block_of(tmbbox[box_right] + maxradius, bmaporgx)
	yl := block_of(tmbbox[box_bottom] - maxradius, bmaporgy)
	yh := block_of(tmbbox[box_top] + maxradius, bmaporgy)
	for bx := xl; bx <= xh; bx++ {
		for by := yl; by <= yh; by++ {
			if !p_block_things_iterator(bx, by, pit_stomp_thing) {
				return false
			}
		}
	}
	// the move is ok, so link the thing into its new position
	p_unset_thing_position(thing)
	unsafe {
		thing.floorz = tmfloorz
		thing.ceilingz = tmceilingz
		thing.x = x
		thing.y = y
	}
	p_set_thing_position(thing)
	return true
}

// Adjusts tmfloorz and tmceilingz as lines are contacted.
fn pit_check_line(ld &Line) bool {
	if tmbbox[box_right] <= ld.bbox[box_left] || tmbbox[box_left] >= ld.bbox[box_right]
		|| tmbbox[box_top] <= ld.bbox[box_bottom] || tmbbox[box_bottom] >= ld.bbox[box_top] {
		return true
	}
	if p_box_on_line_side(tmbbox, ld) != -1 {
		return true
	}
	// A line has been hit. The moving thing's destination position will
	// cross the given line. If this should not be allowed, return false.
	if ld.backsector == unsafe { nil } {
		return false // one sided line
	}
	if tmthing.flags & mf_missile == 0 {
		if int(ld.flags) & ml_blocking != 0 {
			return false // explicitly blocking everything
		}
		if tmthing.player == unsafe { nil } && int(ld.flags) & ml_blockmonsters != 0 {
			return false // block monsters only
		}
	}
	// set openrange, opentop, openbottom
	p_line_opening(ld)
	// adjust floor / ceiling heights
	if opentop < tmceilingz {
		tmceilingz = opentop
		ceilingline = unsafe { ld }
	}
	if openbottom > tmfloorz {
		tmfloorz = openbottom
	}
	if lowfloor < tmdropoffz {
		tmdropoffz = lowfloor
	}
	// if contacted a special line, add it to the list
	if ld.special != 0 {
		spechit << unsafe { ld }
	}
	return true
}

fn pit_check_thing(thing &Mobj) bool {
	if thing.flags & (mf_solid | mf_special | mf_shootable) == 0 {
		return true
	}
	blockdist := thing.radius + tmthing.radius
	if fixed_abs(thing.x - tmx) >= blockdist || fixed_abs(thing.y - tmy) >= blockdist {
		return true // didn't hit it
	}
	// don't clip against self
	if thing == tmthing {
		return true
	}
	// check for skulls slamming into things
	if tmthing.flags & mf_skullfly != 0 {
		damage := ((p_random() % 8) + 1) * tmthing.info.damage
		p_damage_mobj(thing, tmthing, tmthing, damage)
		unsafe {
			tmthing.flags &= ~mf_skullfly
			tmthing.momx = 0
			tmthing.momy = 0
			tmthing.momz = 0
		}
		p_set_mobj_state(tmthing, tmthing.info.spawnstate)
		return false // stop moving
	}
	// missiles can hit other things
	if tmthing.flags & mf_missile != 0 {
		// see if it went over / under
		if tmthing.z > thing.z + thing.height {
			return true // overhead
		}
		if tmthing.z + tmthing.height < thing.z {
			return true // underneath
		}
		if tmthing.target != unsafe { nil } {
			shooter := tmthing.target.typ
			if shooter == thing.typ || (shooter == .mt_knight && thing.typ == .mt_bruiser)
				|| (shooter == .mt_bruiser && thing.typ == .mt_knight) {
				// Don't hit same species as originator.
				if thing == tmthing.target {
					return true
				}
				if thing.typ != .mt_player {
					// Explode, but do no damage. Let players missile other players.
					return false
				}
			}
		}
		if thing.flags & mf_shootable == 0 {
			// didn't do any damage
			return thing.flags & mf_solid == 0
		}
		// damage / explode
		damage := ((p_random() % 8) + 1) * tmthing.info.damage
		p_damage_mobj(thing, tmthing, tmthing.target, damage)
		// don't traverse any more
		return false
	}
	// check for special pickup
	if thing.flags & mf_special != 0 {
		solid := thing.flags & mf_solid != 0
		if tmflags & mf_pickup != 0 {
			// can remove thing
			p_touch_special_thing(thing, tmthing)
		}
		return !solid
	}
	return thing.flags & mf_solid == 0
}

// This is purely informative, nothing is modified (except things picked up).
// Sets tmfloorz, tmceilingz, tmdropoffz (the lowest point contacted; monsters
// won't move to a dropoff), and the special lines contacted.
pub fn p_check_position(thing &Mobj, x Fixed, y Fixed) bool {
	p_set_tm(thing, x, y)
	if tmflags & mf_noclip != 0 {
		return true
	}
	// Check things first, possibly picking things up. The bounding box is
	// extended by maxradius because things are grouped into mapblocks based
	// on their origin point, and can overlap into adjacent blocks by up to
	// maxradius units.
	mut xl := block_of(tmbbox[box_left] - maxradius, bmaporgx)
	mut xh := block_of(tmbbox[box_right] + maxradius, bmaporgx)
	mut yl := block_of(tmbbox[box_bottom] - maxradius, bmaporgy)
	mut yh := block_of(tmbbox[box_top] + maxradius, bmaporgy)
	for bx := xl; bx <= xh; bx++ {
		for by := yl; by <= yh; by++ {
			if !p_block_things_iterator(bx, by, pit_check_thing) {
				return false
			}
		}
	}
	// check lines
	xl = block_of(tmbbox[box_left], bmaporgx)
	xh = block_of(tmbbox[box_right], bmaporgx)
	yl = block_of(tmbbox[box_bottom], bmaporgy)
	yh = block_of(tmbbox[box_top], bmaporgy)
	for bx := xl; bx <= xh; bx++ {
		for by := yl; by <= yh; by++ {
			if !p_block_lines_iterator(bx, by, pit_check_line) {
				return false
			}
		}
	}
	return true
}

// Attempts to move to a new position, crossing special lines unless
// mf_teleport is set.
pub fn p_try_move(thing &Mobj, x Fixed, y Fixed) bool {
	floatok = false
	if !p_check_position(thing, x, y) {
		return false // solid wall or thing
	}
	if thing.flags & mf_noclip == 0 {
		if tmceilingz - tmfloorz < thing.height {
			return false // doesn't fit
		}
		floatok = true
		if thing.flags & mf_teleport == 0 && tmceilingz - thing.z < thing.height {
			return false // mobj must lower itself to fit
		}
		if thing.flags & mf_teleport == 0 && tmfloorz - thing.z > max_step {
			return false // too big a step up
		}
		if thing.flags & (mf_dropoff | mf_float) == 0 && tmfloorz - tmdropoffz > max_step {
			return false // don't stand over a dropoff
		}
	}
	// the move is ok, so link the thing into its new position
	p_unset_thing_position(thing)
	oldx := thing.x
	oldy := thing.y
	unsafe {
		thing.floorz = tmfloorz
		thing.ceilingz = tmceilingz
		thing.x = x
		thing.y = y
	}
	p_set_thing_position(thing)
	// if any special lines were hit, do the effect
	if thing.flags & (mf_teleport | mf_noclip) == 0 {
		// A crossing can run another move, so work from a copy.
		crossed := spechit.clone()
		for i := crossed.len - 1; i >= 0; i-- {
			ld := crossed[i]
			side := p_point_on_line_side(thing.x, thing.y, ld)
			oldside := p_point_on_line_side(oldx, oldy, ld)
			if side != oldside && ld.special != 0 {
				p_cross_special_line(ld, oldside, thing)
			}
		}
	}
	return true
}

// Takes a valid thing and adjusts the thing's floorz, ceilingz, and possibly
// z. This is called for all nearby monsters whenever a sector changes
// height. If the thing doesn't fit, the z will be set to the lowest value
// and false will be returned.
fn p_thing_height_clip(thing &Mobj) bool {
	onfloor := thing.z == thing.floorz
	p_check_position(thing, thing.x, thing.y)
	// what about stranding a monster partially off an edge?
	unsafe {
		thing.floorz = tmfloorz
		thing.ceilingz = tmceilingz
		if onfloor {
			// walking monsters rise and fall with the floor
			thing.z = thing.floorz
		} else if thing.z + thing.height > thing.ceilingz {
			// don't adjust a floating monster unless forced to
			thing.z = thing.ceilingz - thing.height
		}
	}
	return thing.ceilingz - thing.floorz >= thing.height
}

// Adjusts the xmove / ymove so that the next move will slide along the wall.
fn p_hit_slide_line(ld &Line) {
	if ld.slopetype == .horizontal {
		tmymove = 0
		return
	}
	if ld.slopetype == .vertical {
		tmxmove = 0
		return
	}
	side := p_point_on_line_side(slidemo.x, slidemo.y, ld)
	mut lineangle := r_point_to_angle2(0, 0, ld.dx, ld.dy)
	if side == 1 {
		lineangle += ang180
	}
	moveangle := r_point_to_angle2(0, 0, tmxmove, tmymove)
	mut deltaangle := moveangle - lineangle
	if deltaangle > ang180 {
		deltaangle += ang180
	}
	lineangle >>= angletofineshift
	deltaangle >>= angletofineshift
	movelen := p_approx_distance(tmxmove, tmymove)
	newlen := fixed_mul(movelen, finecosine[deltaangle])
	tmxmove = fixed_mul(newlen, finecosine[lineangle])
	tmymove = fixed_mul(newlen, finesine[lineangle])
}

fn ptr_slide_traverse(inter &Intercept) bool {
	li := inter.line
	mut blocking := false
	if int(li.flags) & ml_twosided == 0 {
		if p_point_on_line_side(slidemo.x, slidemo.y, li) != 0 {
			// don't hit the back side
			return true
		}
		blocking = true
	} else {
		// set openrange, opentop, openbottom
		p_line_opening(li)
		if openrange < slidemo.height || opentop - slidemo.z < slidemo.height
			|| openbottom - slidemo.z > max_step {
			blocking = true // doesn't fit, would hit the head, or too big a step
		}
	}
	if !blocking {
		// this line doesn't block movement
		return true
	}
	// the line does block movement, see if it is closer than best so far
	if inter.frac < bestslidefrac {
		bestslidefrac = inter.frac
		bestslideline = unsafe { li }
	}
	return false // stop
}

// The momx / momy move is bad, so try to slide along a wall. Find the first
// line hit, move flush to it, and slide along it.
pub fn p_slide_move(mo &Mobj) {
	slidemo = unsafe { mo }
	// Doom tries twice, then falls back to the stairstep.
	for hitcount := 1; hitcount < 3; hitcount++ {
		// trace along the three leading corners
		mut leadx := mo.x - mo.radius
		mut trailx := mo.x + mo.radius
		if mo.momx > 0 {
			leadx = mo.x + mo.radius
			trailx = mo.x - mo.radius
		}
		mut leady := mo.y - mo.radius
		mut traily := mo.y + mo.radius
		if mo.momy > 0 {
			leady = mo.y + mo.radius
			traily = mo.y - mo.radius
		}
		bestslidefrac = frac_unit + 1
		p_path_traverse(leadx, leady, leadx + mo.momx, leady + mo.momy, pt_addlines, ptr_slide_traverse)
		p_path_traverse(trailx, leady, trailx + mo.momx, leady + mo.momy, pt_addlines,
			ptr_slide_traverse)
		p_path_traverse(leadx, traily, leadx + mo.momx, traily + mo.momy, pt_addlines,
			ptr_slide_traverse)
		// move up to the wall
		if bestslidefrac == frac_unit + 1 {
			// the move must have hit the middle, so stairstep
			break
		}
		// fudge a bit to make sure it doesn't hit
		bestslidefrac -= 0x800
		if bestslidefrac > 0 {
			newx := fixed_mul(mo.momx, bestslidefrac)
			newy := fixed_mul(mo.momy, bestslidefrac)
			if !p_try_move(mo, mo.x + newx, mo.y + newy) {
				break
			}
		}
		// Now continue along the wall. First calculate the remainder.
		bestslidefrac = frac_unit - (bestslidefrac + 0x800)
		if bestslidefrac > frac_unit {
			bestslidefrac = frac_unit
		}
		if bestslidefrac <= 0 {
			return
		}
		tmxmove = fixed_mul(mo.momx, bestslidefrac)
		tmymove = fixed_mul(mo.momy, bestslidefrac)
		p_hit_slide_line(bestslideline) // clip the moves
		unsafe {
			mo.momx = tmxmove
			mo.momy = tmymove
		}
		if p_try_move(mo, mo.x + tmxmove, mo.y + tmymove) {
			return
		}
	}
	// stairstep: don't loop forever
	if !p_try_move(mo, mo.x, mo.y + mo.momy) {
		p_try_move(mo, mo.x + mo.momx, mo.y)
	}
}

// Sets linetarget and aimslope when a target is aimed at.
fn ptr_aim_traverse(inter &Intercept) bool {
	if inter.isaline {
		li := inter.line
		if int(li.flags) & ml_twosided == 0 {
			return false // stop
		}
		// Crosses a two sided line. A two sided line will restrict the
		// possible target ranges.
		p_line_opening(li)
		if openbottom >= opentop {
			return false // stop
		}
		// A line flagged two sided without a back sector leaves the
		// opening globals stale; guard the back sector reads and still
		// apply that opening, as Crispy Doom does.
		dist := fixed_mul(attackrange, inter.frac)
		if li.backsector == unsafe { nil }
			|| li.frontsector.floorheight != li.backsector.floorheight {
			slope := fixed_div(openbottom - shootz, dist)
			if slope > bottomslope {
				bottomslope = slope
			}
		}
		if li.backsector == unsafe { nil }
			|| li.frontsector.ceilingheight != li.backsector.ceilingheight {
			slope := fixed_div(opentop - shootz, dist)
			if slope < topslope {
				topslope = slope
			}
		}
		return topslope > bottomslope
	}
	// shoot a thing
	th := inter.thing
	if voidptr(th) == voidptr(shootthing) {
		return true // can't shoot self
	}
	if th.flags & mf_shootable == 0 {
		return true // corpse or something
	}
	// check angles to see if the thing can be aimed at
	dist := fixed_mul(attackrange, inter.frac)
	mut thingtopslope := fixed_div(th.z + th.height - shootz, dist)
	if thingtopslope < bottomslope {
		return true // shot over the thing
	}
	mut thingbottomslope := fixed_div(th.z - shootz, dist)
	if thingbottomslope > topslope {
		return true // shot under the thing
	}
	// this thing can be hit!
	if thingtopslope > topslope {
		thingtopslope = topslope
	}
	if thingbottomslope < bottomslope {
		thingbottomslope = bottomslope
	}
	aimslope = (thingtopslope + thingbottomslope) / 2
	linetarget = unsafe { th }
	return false // don't go any farther
}

fn ptr_shoot_traverse(inter &Intercept) bool {
	if inter.isaline {
		li := inter.line
		if li.special != 0 {
			p_shoot_special_line(shootthing, li)
		}
		mut hit := int(li.flags) & ml_twosided == 0
		if !hit {
			// crosses a two sided line
			p_line_opening(li)
			dist := fixed_mul(attackrange, inter.frac)
			if li.backsector == unsafe { nil } {
				hit = true
			} else {
				if li.frontsector.floorheight != li.backsector.floorheight {
					slope := fixed_div(openbottom - shootz, dist)
					if slope > aimslope {
						hit = true
					}
				}
				if li.frontsector.ceilingheight != li.backsector.ceilingheight {
					slope := fixed_div(opentop - shootz, dist)
					if slope < aimslope {
						hit = true
					}
				}
			}
			if !hit {
				return true // shot continues
			}
		}
		// hit line: position a bit closer
		frac := inter.frac - fixed_div(4 * frac_unit, attackrange)
		x := trace.x + fixed_mul(trace.dx, frac)
		y := trace.y + fixed_mul(trace.dy, frac)
		z := shootz + fixed_mul(aimslope, fixed_mul(frac, attackrange))
		if li.frontsector.ceilingpic == skyflatnum {
			// don't shoot the sky!
			if z > li.frontsector.ceilingheight {
				return false
			}
			// it's a sky hack wall
			if li.backsector != unsafe { nil } && li.backsector.ceilingpic == skyflatnum {
				return false
			}
		}
		// Spawn bullet puffs.
		p_spawn_puff(x, y, z)
		return false // don't go any farther
	}
	// shoot a thing
	th := inter.thing
	if voidptr(th) == voidptr(shootthing) {
		return true // can't shoot self
	}
	if th.flags & mf_shootable == 0 {
		return true // corpse or something
	}
	// check angles to see if the thing can be aimed at
	dist := fixed_mul(attackrange, inter.frac)
	thingtopslope := fixed_div(th.z + th.height - shootz, dist)
	if thingtopslope < aimslope {
		return true // shot over the thing
	}
	thingbottomslope := fixed_div(th.z - shootz, dist)
	if thingbottomslope > aimslope {
		return true // shot under the thing
	}
	// hit thing: position a bit closer
	frac := inter.frac - fixed_div(10 * frac_unit, attackrange)
	x := trace.x + fixed_mul(trace.dx, frac)
	y := trace.y + fixed_mul(trace.dy, frac)
	z := shootz + fixed_mul(aimslope, fixed_mul(frac, attackrange))
	// Spawn bullet puffs or blood spots, depending on target type.
	if th.flags & mf_noblood != 0 {
		p_spawn_puff(x, y, z)
	} else {
		p_spawn_blood(x, y, z, la_damage)
	}
	if la_damage != 0 {
		p_damage_mobj(th, shootthing, shootthing, la_damage)
	}
	return false // don't go any farther
}

fn p_attack_end(t1 &Mobj, angle u32, distance Fixed) (Fixed, Fixed) {
	fine := angle >> angletofineshift
	x2 := t1.x + Fixed((int(distance) >> frac_bits) * int(finecosine[fine]))
	y2 := t1.y + Fixed((int(distance) >> frac_bits) * int(finesine[fine]))
	return x2, y2
}

// Finds what a shot along the angle would hit, and returns the slope to it.
pub fn p_aim_line_attack(t1 &Mobj, angle u32, distance Fixed) Fixed {
	shootthing = unsafe { t1 }
	x2, y2 := p_attack_end(t1, angle, distance)
	shootz = t1.z + (t1.height >> 1) + 8 * frac_unit
	// can't shoot outside view angles
	topslope = Fixed(100 * frac_unit / 160)
	bottomslope = Fixed(-100 * frac_unit / 160)
	attackrange = distance
	linetarget = unsafe { nil }
	p_path_traverse(t1.x, t1.y, x2, y2, pt_addlines | pt_addthings, ptr_aim_traverse)
	if linetarget != unsafe { nil } {
		return aimslope
	}
	return 0
}

// If damage == 0, it is just a test trace that will leave linetarget set.
pub fn p_line_attack(t1 &Mobj, angle u32, distance Fixed, slope Fixed, damage int) {
	shootthing = unsafe { t1 }
	la_damage = damage
	x2, y2 := p_attack_end(t1, angle, distance)
	shootz = t1.z + (t1.height >> 1) + 8 * frac_unit
	attackrange = distance
	aimslope = slope
	p_path_traverse(t1.x, t1.y, x2, y2, pt_addlines | pt_addthings, ptr_shoot_traverse)
}

fn ptr_use_traverse(inter &Intercept) bool {
	if inter.line.special == 0 {
		p_line_opening(inter.line)
		if openrange <= 0 {
			p_sound(usething, .sfx_noway)
			// can't use through a wall
			return false
		}
		// not a special line, but keep checking
		return true
	}
	side := if p_point_on_line_side(usething.x, usething.y, inter.line) == 1 { 1 } else { 0 }
	p_use_special_line(usething, inter.line, side)
	// can't use more than one special line in a row
	return false
}

// Looks for special lines in front of the player to activate.
pub fn p_use_lines(player &Player) {
	usething = player.mo
	fine := player.mo.angle >> angletofineshift
	x1 := player.mo.x
	y1 := player.mo.y
	x2 := x1 + Fixed((userange >> frac_bits) * int(finecosine[fine]))
	y2 := y1 + Fixed((userange >> frac_bits) * int(finesine[fine]))
	p_path_traverse(x1, y1, x2, y2, pt_addlines, ptr_use_traverse)
}

// "bombsource" is the creature that caused the explosion at "bombspot".
fn pit_radius_attack(thing &Mobj) bool {
	if thing.flags & mf_shootable == 0 {
		return true
	}
	// Boss spider and cyborg take no damage from concussion.
	if thing.typ == .mt_cyborg || thing.typ == .mt_spider {
		return true
	}
	dx := fixed_abs(thing.x - bombspot.x)
	dy := fixed_abs(thing.y - bombspot.y)
	mut dist := int(if dx > dy { dx } else { dy } - thing.radius) >> frac_bits
	if dist < 0 {
		dist = 0
	}
	if dist >= bombdamage {
		return true // out of range
	}
	if p_check_sight(thing, bombspot) {
		// must be in direct path
		p_damage_mobj(thing, bombspot, bombsource, bombdamage - dist)
	}
	return true
}

// Source is the creature that caused the explosion at spot.
pub fn p_radius_attack(spot &Mobj, source &Mobj, damage int) {
	dist := Fixed((damage + (maxradius >> frac_bits)) << frac_bits)
	yh := block_of(spot.y + dist, bmaporgy)
	yl := block_of(spot.y - dist, bmaporgy)
	xh := block_of(spot.x + dist, bmaporgx)
	xl := block_of(spot.x - dist, bmaporgx)
	bombspot = unsafe { spot }
	bombsource = unsafe { source }
	bombdamage = damage
	for y := yl; y <= yh; y++ {
		for x := xl; x <= xh; x++ {
			p_block_things_iterator(x, y, pit_radius_attack)
		}
	}
}

fn pit_change_sector(thing &Mobj) bool {
	if p_thing_height_clip(thing) {
		// keep checking
		return true
	}
	// crunch bodies to giblets
	if thing.health <= 0 {
		p_set_mobj_state(thing, .s_gibs)
		unsafe {
			thing.flags &= ~mf_solid
			thing.height = 0
			thing.radius = 0
		}
		return true
	}
	// crunch dropped items
	if thing.flags & mf_dropped != 0 {
		p_remove_mobj(thing)
		return true
	}
	if thing.flags & mf_shootable == 0 {
		// assume it is bloody gibs or something
		return true
	}
	nofit = true
	if crushchange && leveltime & 3 == 0 {
		p_damage_mobj(thing, unsafe { nil }, unsafe { nil }, 10)
		// spray blood in a random direction
		mut mo := p_spawn_mobj(thing.x, thing.y, thing.z + thing.height / 2, .mt_blood)
		mo.momx = Fixed(p_sub_random() << 12)
		mo.momy = Fixed(p_sub_random() << 12)
	}
	// keep checking (crush other things)
	return true
}

// After modifying a sector's floor or ceiling height, call this routine to
// adjust the positions of all things that touch the sector. If anything
// doesn't fit anymore, true will be returned. If crunch is true, they will
// take damage as they are being crushed.
pub fn p_change_sector(sector &Sector, crunch bool) bool {
	nofit = false
	crushchange = crunch
	// re-check heights for all things near the moving sector
	for x := sector.blockbox[box_left]; x <= sector.blockbox[box_right]; x++ {
		for y := sector.blockbox[box_bottom]; y <= sector.blockbox[box_top]; y++ {
			p_block_things_iterator(x, y, pit_change_sector)
		}
	}
	return nofit
}
