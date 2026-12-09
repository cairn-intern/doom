@[has_globals]
module core

// Enemy thinking, AI. Action routines are called from the state table when a
// thing enters a state.

const di_east = 0
const di_northeast = 1
const di_north = 2
const di_northwest = 3
const di_west = 4
const di_southwest = 5
const di_south = 6
const di_southeast = 7
const di_nodir = 8

const opposite = [di_west, di_southwest, di_south, di_southeast, di_east, di_northeast, di_north,
	di_northwest, di_nodir]
const diags = [di_northwest, di_northeast, di_southwest, di_southeast]
const xspeed = [frac_unit, 47000, 0, -47000, -frac_unit, -47000, 0, 47000]
const yspeed = [0, 47000, frac_unit, 47000, 0, -47000, -frac_unit, -47000]

const traceangle = u32(0xc000000)
const fatspread = ang90 / 8
const skullspeed = 20 * frac_unit
const sk_easy = 1

__global soundtarget = &Mobj(unsafe { nil })
__global corpsehit = &Mobj(unsafe { nil })
__global viletryx = Fixed(0)
__global viletryy = Fixed(0)
__global braintargets = []&Mobj{}
__global braintargeton = 0
__global brain_easy = 0

fn sfx_offset(base Sfx, offset int) Sfx {
	return unsafe { Sfx(int(base) + offset) }
}

// Called by p_noise_alert. Recursively traverse adjacent sectors; sound
// blocking lines cut off traversal.
fn p_recursive_sound(sec &Sector, soundblocks int) {
	// wake up all monsters in this sector
	if sec.validcount == validcount && sec.soundtraversed <= soundblocks + 1 {
		return // already flooded
	}
	unsafe {
		sec.validcount = validcount
		sec.soundtraversed = soundblocks + 1
		sec.soundtarget = soundtarget
	}
	for i in 0 .. sec.linecount {
		check := sec.lines[i]
		if int(check.flags) & ml_twosided == 0 || check.backsector == unsafe { nil } {
			continue
		}
		p_line_opening(check)
		if openrange <= 0 {
			continue // closed door
		}
		other := if voidptr(check.frontsector) == voidptr(sec) { check.backsector } else { check.frontsector }
		if int(check.flags) & ml_soundblock != 0 {
			if soundblocks == 0 {
				p_recursive_sound(other, 1)
			}
		} else {
			p_recursive_sound(other, soundblocks)
		}
	}
}

// If a monster yells at a player, it will alert other monsters to the player.
pub fn p_noise_alert(target &Mobj, emmiter &Mobj) {
	soundtarget = unsafe { target }
	validcount++
	p_recursive_sound(emmiter.subsector.sector, 0)
}

fn p_check_melee_range(actor &Mobj) bool {
	if actor.target == unsafe { nil } {
		return false
	}
	pl := actor.target
	dist := p_approx_distance(pl.x - actor.x, pl.y - actor.y)
	if dist >= meleerange - 20 * frac_unit + pl.info.radius {
		return false
	}
	return p_check_sight(actor, actor.target)
}

fn p_check_missile_range(actor &Mobj) bool {
	if !p_check_sight(actor, actor.target) {
		return false
	}
	if actor.flags & mf_justhit != 0 {
		// the target just hit the enemy, so fight back!
		unsafe {
			actor.flags &= ~mf_justhit
		}
		return true
	}
	if actor.reactiontime != 0 {
		return false // do not attack yet
	}
	mut dist := int(p_approx_distance(actor.x - actor.target.x, actor.y - actor.target.y)) - 64 * frac_unit
	if actor.info.meleestate == .s_null {
		dist -= 128 * frac_unit // no melee attack, so fire more
	}
	dist >>= frac_bits
	if actor.typ == .mt_vile && dist > 14 * 64 {
		return false // too far away
	}
	if actor.typ == .mt_undead {
		if dist < 196 {
			return false // close for fist attack
		}
		dist >>= 1
	}
	if actor.typ in [.mt_cyborg, .mt_spider, .mt_skull] {
		dist >>= 1
	}
	if dist > 200 {
		dist = 200
	}
	if actor.typ == .mt_cyborg && dist > 160 {
		dist = 160
	}
	return p_random() >= dist
}

// Moves the actor in its current (ob->moveangle) direction. Returns false if
// the move is blocked.
fn p_move(actor &Mobj) bool {
	if actor.movedir == di_nodir {
		return false
	}
	tryx := actor.x + Fixed(actor.info.speed * xspeed[actor.movedir])
	tryy := actor.y + Fixed(actor.info.speed * yspeed[actor.movedir])
	if !p_try_move(actor, tryx, tryy) {
		// open any specials
		if actor.flags & mf_float != 0 && floatok {
			// must adjust height
			unsafe {
				if actor.z < tmfloorz {
					actor.z += float_speed
				} else {
					actor.z -= float_speed
				}
				actor.flags |= mf_infloat
			}
			return true
		}
		if spechit.len == 0 {
			return false
		}
		unsafe {
			actor.movedir = di_nodir
		}
		mut good := false
		blocked := spechit.clone()
		for i := blocked.len - 1; i >= 0; i-- {
			// if the special is not a door that can be opened, return false
			if p_use_special_line(actor, blocked[i], 0) {
				good = true
			}
		}
		return good
	}
	unsafe {
		actor.flags &= ~mf_infloat
		if actor.flags & mf_float == 0 {
			actor.z = actor.floorz
		}
	}
	return true
}

// Attempts to move actor in its current direction. If blocked by either a
// wall or an actor returns false. If the move is either clear or blocked
// only by a door, returns true and sets movecount.
fn p_try_walk(actor &Mobj) bool {
	if !p_move(actor) {
		return false
	}
	unsafe {
		actor.movecount = p_random() & 15
	}
	return true
}

fn p_try_dir(actor &Mobj, dir int) bool {
	unsafe {
		actor.movedir = dir
	}
	return p_try_walk(actor)
}

fn p_new_chase_dir(actor &Mobj) {
	olddir := actor.movedir
	turnaround := opposite[olddir]
	deltax := actor.target.x - actor.x
	deltay := actor.target.y - actor.y
	mut d1 := di_nodir
	mut d2 := di_nodir
	if deltax > 10 * frac_unit {
		d1 = di_east
	} else if deltax < -10 * frac_unit {
		d1 = di_west
	}
	if deltay < -10 * frac_unit {
		d2 = di_south
	} else if deltay > 10 * frac_unit {
		d2 = di_north
	}
	// try direct route
	if d1 != di_nodir && d2 != di_nodir {
		diag := diags[(if deltay < 0 { 2 } else { 0 }) + (if deltax > 0 { 1 } else { 0 })]
		if diag != turnaround && p_try_dir(actor, diag) {
			return
		}
	}
	// try other directions
	if p_random() > 200 || fixed_abs(deltay) > fixed_abs(deltax) {
		d1, d2 = d2, d1
	}
	if d1 == turnaround {
		d1 = di_nodir
	}
	if d2 == turnaround {
		d2 = di_nodir
	}
	if d1 != di_nodir && p_try_dir(actor, d1) {
		// either moved forward or attacked
		return
	}
	if d2 != di_nodir && p_try_dir(actor, d2) {
		return
	}
	// there is no direct path to the player, so pick another direction
	if olddir != di_nodir && p_try_dir(actor, olddir) {
		return
	}
	// randomly determine direction of search
	if p_random() & 1 != 0 {
		for tdir := di_east; tdir <= di_southeast; tdir++ {
			if tdir != turnaround && p_try_dir(actor, tdir) {
				return
			}
		}
	} else {
		for tdir := di_southeast; tdir >= di_east; tdir-- {
			if tdir != turnaround && p_try_dir(actor, tdir) {
				return
			}
		}
	}
	if turnaround != di_nodir && p_try_dir(actor, turnaround) {
		return
	}
	unsafe {
		actor.movedir = di_nodir // can not move
	}
}

// If allaround is false, only look 180 degrees in front. Returns true if a
// player is targeted.
fn p_look_for_players(actor &Mobj, allaround bool) bool {
	mut c := 0
	stop := (actor.lastlook - 1) & 3
	if true !in playeringame {
		return false
	}
	for {
		look := actor.lastlook
		if look < playeringame.len && playeringame[look] {
			if c == 2 || look == stop {
				// done looking
				return false
			}
			c++
			player := unsafe { &players[look] }
			mut visible := player.health > 0 && player.mo != unsafe { nil }
				&& p_check_sight(actor, player.mo)
			if visible && !allaround {
				an := r_point_to_angle2(actor.x, actor.y, player.mo.x, player.mo.y) - actor.angle
				if an > ang90 && an < ang270 {
					dist := p_approx_distance(player.mo.x - actor.x, player.mo.y - actor.y)
					// if real close, react anyway
					if dist > meleerange {
						visible = false // behind back
					}
				}
			}
			if visible {
				unsafe {
					actor.target = player.mo
				}
				return true
			}
		}
		unsafe {
			actor.lastlook = (actor.lastlook + 1) & 3
		}
	}
	return false
}

// True when another living thing of the same kind remains.
fn p_others_alive(mo &Mobj) bool {
	for other in mobjs {
		if other != mo && !other.removed && other.typ == mo.typ && other.health > 0 {
			return true
		}
	}
	return false
}

// DOOM II special, map 32. Uses special tag 666.
fn a_keen_die(mo &Mobj) {
	a_fall(mo)
	// scan the remaining thinkers to see if all Keens are dead
	if p_others_alive(mo) {
		return
	}
	junk := Line{
		tag: 666
	}
	ev_do_door(&junk, .vld_open)
}

// Stay in state until a player is sighted.
fn a_look(actor &Mobj) {
	unsafe {
		actor.threshold = 0 // any shot will wake up
	}
	targ := actor.subsector.sector.soundtarget
	mut seen := false
	if targ != unsafe { nil } && targ.flags & mf_shootable != 0 {
		unsafe {
			actor.target = targ
		}
		seen = actor.flags & mf_ambush == 0 || p_check_sight(actor, actor.target)
	}
	if !seen && !p_look_for_players(actor, false) {
		return
	}
	// go into chase state
	if actor.info.seesound != .sfx_none {
		sound := match actor.info.seesound {
			.sfx_posit1, .sfx_posit2, .sfx_posit3 { sfx_offset(.sfx_posit1, p_random() % 3) }
			.sfx_bgsit1, .sfx_bgsit2 { sfx_offset(.sfx_bgsit1, p_random() % 2) }
			else { actor.info.seesound }
		}
		if actor.typ == .mt_spider || actor.typ == .mt_cyborg {
			// full volume
			s_start_sound(unsafe { nil }, int(sound))
		} else {
			p_sound(actor, sound)
		}
	}
	p_set_mobj_state(actor, actor.info.seestate)
}

// Actor has a melee attack, so it tries to close as fast as possible.
fn a_chase(actor &Mobj) {
	unsafe {
		if actor.reactiontime != 0 {
			actor.reactiontime--
		}
		// modify target threshold
		if actor.threshold != 0 {
			if actor.target == nil || actor.target.health <= 0 {
				actor.threshold = 0
			} else {
				actor.threshold--
			}
		}
		// turn towards movement direction if not there yet
		if actor.movedir < 8 {
			actor.angle &= u32(7) << 29
			// Signed 32-bit, as in Doom: int is wider here and would never be
			// negative.
			delta := i32(actor.angle - (u32(actor.movedir) << 29))
			if delta > 0 {
				actor.angle -= ang90 / 2
			} else if delta < 0 {
				actor.angle += ang90 / 2
			}
		}
		if actor.target == nil || actor.target.flags & mf_shootable == 0 {
			// look for a new target
			if p_look_for_players(actor, true) {
				return // got a new target
			}
			p_set_mobj_state(actor, actor.info.spawnstate)
			return
		}
		// do not attack twice in a row
		if actor.flags & mf_justattacked != 0 {
			actor.flags &= ~mf_justattacked
			if gameskill != sk_nightmare && !fastparm {
				p_new_chase_dir(actor)
			}
			return
		}
		// check for melee attack
		if actor.info.meleestate != .s_null && p_check_melee_range(actor) {
			p_sound(actor, actor.info.attacksound)
			p_set_mobj_state(actor, actor.info.meleestate)
			return
		}
		// check for missile attack
		if actor.info.missilestate != .s_null {
			waiting := gameskill < sk_nightmare && !fastparm && actor.movecount != 0
			if !waiting && p_check_missile_range(actor) {
				p_set_mobj_state(actor, actor.info.missilestate)
				actor.flags |= mf_justattacked
				return
			}
		}
		// possibly choose another target
		if netgame && actor.threshold == 0 && !p_check_sight(actor, actor.target) {
			if p_look_for_players(actor, true) {
				return // got a new target
			}
		}
		// chase towards player
		actor.movecount--
		if actor.movecount < 0 || !p_move(actor) {
			p_new_chase_dir(actor)
		}
		// make active sound
		if actor.info.activesound != .sfx_none && p_random() < 3 {
			p_sound(actor, actor.info.activesound)
		}
	}
}

fn a_face_target(actor &Mobj) {
	if actor.target == unsafe { nil } {
		return
	}
	unsafe {
		actor.flags &= ~mf_ambush
		actor.angle = r_point_to_angle2(actor.x, actor.y, actor.target.x, actor.target.y)
		if actor.target.flags & mf_shadow != 0 {
			actor.angle += u32(p_sub_random() << 21)
		}
	}
}

fn p_hitscan_attack(actor &Mobj, shots int) {
	bangle := actor.angle
	slope := p_aim_line_attack(actor, bangle, missilerange)
	for _ in 0 .. shots {
		angle := bangle + u32(p_sub_random() << 20)
		damage := ((p_random() % 5) + 1) * 3
		p_line_attack(actor, angle, missilerange, slope, damage)
	}
}

fn a_pos_attack(actor &Mobj) {
	if actor.target == unsafe { nil } {
		return
	}
	a_face_target(actor)
	angle := actor.angle
	slope := p_aim_line_attack(actor, angle, missilerange)
	p_sound(actor, .sfx_pistol)
	damage_angle := angle + u32(p_sub_random() << 20)
	damage := ((p_random() % 5) + 1) * 3
	p_line_attack(actor, damage_angle, missilerange, slope, damage)
}

fn a_spos_attack(actor &Mobj) {
	if actor.target == unsafe { nil } {
		return
	}
	p_sound(actor, .sfx_shotgn)
	a_face_target(actor)
	p_hitscan_attack(actor, 3)
}

fn a_cpos_attack(actor &Mobj) {
	if actor.target == unsafe { nil } {
		return
	}
	p_sound(actor, .sfx_shotgn)
	a_face_target(actor)
	p_hitscan_attack(actor, 1)
}

// Keeps firing unless the target got out of sight.
fn p_refire(actor &Mobj, chance int) {
	a_face_target(actor)
	if p_random() < chance {
		return
	}
	if actor.target == unsafe { nil } || actor.target.health <= 0
		|| !p_check_sight(actor, actor.target) {
		p_set_mobj_state(actor, actor.info.seestate)
	}
}

fn p_melee_hit(actor &Mobj, faces int, scale int) {
	damage := ((p_random() % faces) + 1) * scale
	p_damage_mobj(actor.target, actor, actor, damage)
}

fn a_troop_attack(actor &Mobj) {
	if actor.target == unsafe { nil } {
		return
	}
	a_face_target(actor)
	if p_check_melee_range(actor) {
		p_sound(actor, .sfx_claw)
		p_melee_hit(actor, 8, 3)
		return
	}
	// launch a missile
	p_spawn_missile(actor, actor.target, .mt_troopshot)
}

fn a_sarg_attack(actor &Mobj) {
	if actor.target == unsafe { nil } {
		return
	}
	a_face_target(actor)
	if p_check_melee_range(actor) {
		p_melee_hit(actor, 10, 4)
	}
}

fn a_head_attack(actor &Mobj) {
	if actor.target == unsafe { nil } {
		return
	}
	a_face_target(actor)
	if p_check_melee_range(actor) {
		p_melee_hit(actor, 6, 10)
		return
	}
	// launch a missile
	p_spawn_missile(actor, actor.target, .mt_headshot)
}

fn a_bruis_attack(actor &Mobj) {
	if actor.target == unsafe { nil } {
		return
	}
	if p_check_melee_range(actor) {
		p_sound(actor, .sfx_claw)
		p_melee_hit(actor, 8, 10)
		return
	}
	// launch a missile
	p_spawn_missile(actor, actor.target, .mt_bruisershot)
}

fn p_missile_attack(actor &Mobj, typ MobjType) {
	if actor.target == unsafe { nil } {
		return
	}
	a_face_target(actor)
	p_spawn_missile(actor, actor.target, typ)
}

fn a_skel_missile(actor &Mobj) {
	if actor.target == unsafe { nil } {
		return
	}
	a_face_target(actor)
	unsafe {
		actor.z += 16 * frac_unit // so the missile spawns higher
	}
	mut mo := p_spawn_missile(actor, actor.target, .mt_tracer)
	unsafe {
		actor.z -= 16 * frac_unit // back to normal
	}
	mo.x += mo.momx
	mo.y += mo.momy
	mo.tracer = actor.target
}

fn a_tracer(actor &Mobj) {
	if gametic & 3 != 0 {
		return
	}
	// spawn a puff of smoke behind the rocket
	p_spawn_puff(actor.x, actor.y, actor.z)
	mut th := p_spawn_mobj(actor.x - actor.momx, actor.y - actor.momy, actor.z, .mt_smoke)
	th.momz = frac_unit
	th.tics -= p_random() & 3
	if th.tics < 1 {
		th.tics = 1
	}
	// adjust direction
	dest := actor.tracer
	if dest == unsafe { nil } || dest.health <= 0 {
		return
	}
	unsafe {
		// change angle
		exact := r_point_to_angle2(actor.x, actor.y, dest.x, dest.y)
		if exact != actor.angle {
			if exact - actor.angle > 0x80000000 {
				actor.angle -= traceangle
				if exact - actor.angle < 0x80000000 {
					actor.angle = exact
				}
			} else {
				actor.angle += traceangle
				if exact - actor.angle > 0x80000000 {
					actor.angle = exact
				}
			}
		}
		fine := actor.angle >> angletofineshift
		actor.momx = fixed_mul(Fixed(actor.info.speed), finecosine[fine])
		actor.momy = fixed_mul(Fixed(actor.info.speed), finesine[fine])
		// change slope
		mut dist := int(p_approx_distance(dest.x - actor.x, dest.y - actor.y)) / actor.info.speed
		if dist < 1 {
			dist = 1
		}
		slope := if dest.height >= 56 * frac_unit {
			(dest.z + 40 * frac_unit - actor.z) / dist
		} else {
			(dest.z + dest.height * 2 / 3 - actor.z) / dist
		}
		if slope < actor.momz {
			actor.momz -= frac_unit / 8
		} else {
			actor.momz += frac_unit / 8
		}
	}
}

fn a_skel_fist(actor &Mobj) {
	if actor.target == unsafe { nil } {
		return
	}
	a_face_target(actor)
	if p_check_melee_range(actor) {
		damage := ((p_random() % 10) + 1) * 6
		p_sound(actor, .sfx_skepch)
		p_damage_mobj(actor.target, actor, actor, damage)
	}
}

// Detect a corpse that could be raised.
fn pit_vile_check(thing &Mobj) bool {
	if thing.flags & mf_corpse == 0 {
		return true // not a monster
	}
	if thing.tics != -1 {
		return true // not lying still yet
	}
	if thing.info.raisestate == .s_null {
		return true // monster doesn't have a raise state
	}
	maxdist := thing.info.radius + mobjinfo[int(MobjType.mt_vile)].radius
	if fixed_abs(thing.x - viletryx) > maxdist || fixed_abs(thing.y - viletryy) > maxdist {
		return true // not actually touching
	}
	corpsehit = unsafe { thing }
	unsafe {
		corpsehit.momx = 0
		corpsehit.momy = 0
		corpsehit.height <<= 2
	}
	check := p_check_position(corpsehit, corpsehit.x, corpsehit.y)
	unsafe {
		corpsehit.height >>= 2
	}
	return !check // false: got one, so stop checking
}

// Check for resurrecting a body.
fn a_vile_chase(actor &Mobj) {
	if actor.movedir != di_nodir {
		// check for corpses to raise
		viletryx = actor.x + Fixed(actor.info.speed * xspeed[actor.movedir])
		viletryy = actor.y + Fixed(actor.info.speed * yspeed[actor.movedir])
		xl := block_of(viletryx - maxradius * 2, bmaporgx)
		xh := block_of(viletryx + maxradius * 2, bmaporgx)
		yl := block_of(viletryy - maxradius * 2, bmaporgy)
		yh := block_of(viletryy + maxradius * 2, bmaporgy)
		for bx := xl; bx <= xh; bx++ {
			for by := yl; by <= yh; by++ {
				// Call pit_vile_check to check whether object is a corpse
				// that can be raised.
				if !p_block_things_iterator(bx, by, pit_vile_check) {
					// got one!
					unsafe {
						temp := actor.target
						actor.target = corpsehit
						a_face_target(actor)
						actor.target = temp
						p_set_mobj_state(actor, .s_vile_heal1)
						p_sound(corpsehit, .sfx_slop)
						info := corpsehit.info
						p_set_mobj_state(corpsehit, info.raisestate)
						corpsehit.height <<= 2
						corpsehit.flags = info.flags
						corpsehit.health = info.spawnhealth
						corpsehit.target = nil
					}
					return
				}
			}
		}
	}
	// Return to normal attack.
	a_chase(actor)
}

// Keep fire in front of player unless out of sight.
fn a_fire(actor &Mobj) {
	dest := actor.tracer
	if dest == unsafe { nil } || actor.target == unsafe { nil } {
		return
	}
	// don't move it if the vile lost sight
	if !p_check_sight(actor.target, dest) {
		return
	}
	fine := dest.angle >> angletofineshift
	p_unset_thing_position(actor)
	unsafe {
		actor.x = dest.x + fixed_mul(24 * frac_unit, finecosine[fine])
		actor.y = dest.y + fixed_mul(24 * frac_unit, finesine[fine])
		actor.z = dest.z
	}
	p_set_thing_position(actor)
}

// Spawn the hellfire.
fn a_vile_target(actor &Mobj) {
	if actor.target == unsafe { nil } {
		return
	}
	a_face_target(actor)
	// The original passes target.x for both coordinates.
	mut fog := p_spawn_mobj(actor.target.x, actor.target.x, actor.target.z, .mt_fire)
	unsafe {
		actor.tracer = fog
	}
	fog.target = unsafe { actor }
	fog.tracer = actor.target
	a_fire(fog)
}

fn a_vile_attack(actor &Mobj) {
	if actor.target == unsafe { nil } {
		return
	}
	a_face_target(actor)
	if !p_check_sight(actor, actor.target) {
		return
	}
	p_sound(actor, .sfx_barexp)
	p_damage_mobj(actor.target, actor, actor, 20)
	unsafe {
		actor.target.momz = Fixed(1000 * frac_unit / actor.target.info.mass)
	}
	fine := actor.angle >> angletofineshift
	fire := actor.tracer
	if fire == unsafe { nil } {
		return
	}
	// move the fire between the vile and the player
	unsafe {
		fire.x = actor.target.x - fixed_mul(24 * frac_unit, finecosine[fine])
		fire.y = actor.target.y - fixed_mul(24 * frac_unit, finesine[fine])
	}
	p_radius_attack(fire, actor, 70)
}

// Fires a mancubus fireball turned by the given amount from the monster's aim.
fn p_fat_shot(actor &Mobj, turn u32) {
	mut mo := p_spawn_missile(actor, actor.target, .mt_fatshot)
	mo.angle += turn
	fine := mo.angle >> angletofineshift
	mo.momx = fixed_mul(Fixed(mo.info.speed), finecosine[fine])
	mo.momy = fixed_mul(Fixed(mo.info.speed), finesine[fine])
}

fn a_fat_attack1(actor &Mobj) {
	if actor.target == unsafe { nil } {
		return
	}
	a_face_target(actor)
	// Change direction to ...
	unsafe {
		actor.angle += fatspread
	}
	p_spawn_missile(actor, actor.target, .mt_fatshot)
	p_fat_shot(actor, fatspread)
}

fn a_fat_attack2(actor &Mobj) {
	if actor.target == unsafe { nil } {
		return
	}
	a_face_target(actor)
	// Now here choose opposite deviation.
	unsafe {
		actor.angle -= fatspread
	}
	p_spawn_missile(actor, actor.target, .mt_fatshot)
	p_fat_shot(actor, u32(0) - fatspread * 2)
}

fn a_fat_attack3(actor &Mobj) {
	if actor.target == unsafe { nil } {
		return
	}
	a_face_target(actor)
	p_fat_shot(actor, u32(0) - fatspread / 2)
	p_fat_shot(actor, fatspread / 2)
}

// Fly at the player like a missile.
fn a_skull_attack(actor &Mobj) {
	if actor.target == unsafe { nil } {
		return
	}
	dest := actor.target
	unsafe {
		actor.flags |= mf_skullfly
	}
	p_sound(actor, actor.info.attacksound)
	a_face_target(actor)
	fine := actor.angle >> angletofineshift
	unsafe {
		actor.momx = fixed_mul(skullspeed, finecosine[fine])
		actor.momy = fixed_mul(skullspeed, finesine[fine])
		mut dist := int(p_approx_distance(dest.x - actor.x, dest.y - actor.y)) / skullspeed
		if dist < 1 {
			dist = 1
		}
		actor.momz = (dest.z + (dest.height >> 1) - actor.z) / dist
	}
}

// Spawn a lost soul and launch it at the target.
fn a_pain_shoot_skull(actor &Mobj, angle u32) {
	// count total number of skulls currently on the level
	mut count := 0
	for mo in mobjs {
		if !mo.removed && mo.typ == .mt_skull {
			count++
		}
	}
	// if there are already 20 skulls on the level, don't spit another one
	if count > 20 {
		return
	}
	fine := angle >> angletofineshift
	prestep := 4 * frac_unit + 3 * (actor.info.radius + mobjinfo[int(MobjType.mt_skull)].radius) / 2
	x := actor.x + fixed_mul(prestep, finecosine[fine])
	y := actor.y + fixed_mul(prestep, finesine[fine])
	z := actor.z + 8 * frac_unit
	mut newmobj := p_spawn_mobj(x, y, z, .mt_skull)
	// Check for movements.
	if !p_try_move(newmobj, newmobj.x, newmobj.y) {
		// kill it immediately
		p_damage_mobj(newmobj, actor, actor, 10000)
		return
	}
	newmobj.target = actor.target
	a_skull_attack(newmobj)
}

fn a_pain_die(actor &Mobj) {
	a_fall(actor)
	a_pain_shoot_skull(actor, actor.angle + ang90)
	a_pain_shoot_skull(actor, actor.angle + ang180)
	a_pain_shoot_skull(actor, actor.angle + ang270)
}

fn a_scream(actor &Mobj) {
	sound := match actor.info.deathsound {
		.sfx_none { return }
		.sfx_podth1, .sfx_podth2, .sfx_podth3 { sfx_offset(.sfx_podth1, p_random() % 3) }
		.sfx_bgdth1, .sfx_bgdth2 { sfx_offset(.sfx_bgdth1, p_random() % 2) }
		else { actor.info.deathsound }
	}
	// Check for bosses.
	if actor.typ == .mt_spider || actor.typ == .mt_cyborg {
		// full volume
		s_start_sound(unsafe { nil }, int(sound))
	} else {
		p_sound(actor, sound)
	}
}

fn a_fall(actor &Mobj) {
	// actor is on ground, it can be walked over
	unsafe {
		actor.flags &= ~mf_solid
	}
}

// Possibly trigger special effects if on first boss level.
fn a_boss_death(mo &Mobj) {
	if gamemode == .commercial {
		if gamemap != 7 || (mo.typ != .mt_fatso && mo.typ != .mt_baby) {
			return
		}
	} else {
		ok := match gameepisode {
			1 { gamemap == 8 && mo.typ == .mt_bruiser }
			2 { gamemap == 8 && mo.typ == .mt_cyborg }
			3 { gamemap == 8 && mo.typ == .mt_spider }
			4 { (gamemap == 6 && mo.typ == .mt_cyborg) || (gamemap == 8 && mo.typ == .mt_spider) }
			else { gamemap == 8 }
		}
		if !ok {
			return
		}
	}
	// make sure there is a player alive for victory
	mut alive := false
	for i in 0 .. maxplayers {
		if playeringame[i] && players[i].health > 0 {
			alive = true
		}
	}
	if !alive {
		return // no one left alive, so do not end game
	}
	// scan the remaining thinkers to see if all bosses are dead
	if p_others_alive(mo) {
		return // other boss not dead
	}
	// victory!
	junk := Line{
		tag: 666
	}
	if gamemode == .commercial {
		if mo.typ == .mt_fatso {
			ev_do_floor(&junk, .lower_floor_to_lowest)
		} else {
			junk667 := Line{
				tag: 667
			}
			ev_do_floor(&junk667, .raise_to_texture)
		}
		return
	}
	if gameepisode == 1 {
		ev_do_floor(&junk, .lower_floor_to_lowest)
		return
	}
	if gameepisode == 4 {
		if gamemap == 6 {
			ev_do_door(&junk, .vld_blaze_open)
		} else {
			ev_do_floor(&junk, .lower_floor_to_lowest)
		}
		return
	}
	g_exit_level()
}

fn a_brain_awake(mo &Mobj) {
	_ = mo
	// find all the target spots
	braintargets.clear()
	braintargeton = 0
	for m in mobjs {
		if !m.removed && m.typ == .mt_bosstarget {
			braintargets << m
		}
	}
	s_start_sound(unsafe { nil }, int(Sfx.sfx_bossit))
}

fn p_brain_explosion(x Fixed, y Fixed) {
	z := Fixed(128 + p_random() * 2 * frac_unit)
	mut th := p_spawn_mobj(x, y, z, .mt_rocket)
	th.momz = Fixed(p_random() * 512)
	p_set_mobj_state(th, .s_brainexplode1)
	th.tics -= p_random() & 7
	if th.tics < 1 {
		th.tics = 1
	}
}

fn a_brain_scream(mo &Mobj) {
	for x := mo.x - 196 * frac_unit; x < mo.x + 320 * frac_unit; x += frac_unit * 8 {
		p_brain_explosion(x, mo.y - 320 * frac_unit)
	}
	s_start_sound(unsafe { nil }, int(Sfx.sfx_bosdth))
}

fn a_brain_spit(mo &Mobj) {
	brain_easy ^= 1
	if gameskill <= sk_easy && brain_easy == 0 {
		return
	}
	if braintargets.len == 0 {
		return
	}
	// shoot a cube at current target
	targ := braintargets[braintargeton % braintargets.len]
	braintargeton = (braintargeton + 1) % braintargets.len
	// spawn brain missile
	mut newmobj := p_spawn_missile(mo, targ, .mt_spawnshot)
	newmobj.target = targ
	if newmobj.momy != 0 && newmobj.state.tics != 0 {
		newmobj.reactiontime = ((targ.y - mo.y) / newmobj.momy) / newmobj.state.tics
	}
	s_start_sound(unsafe { nil }, int(Sfx.sfx_bospit))
}

fn a_spawn_fly(mo &Mobj) {
	unsafe {
		mo.reactiontime--
	}
	if mo.reactiontime != 0 {
		return // still flying
	}
	targ := mo.target
	if targ == unsafe { nil } {
		p_remove_mobj(mo)
		return
	}
	// First spawn teleport fog.
	fog := p_spawn_mobj(targ.x, targ.y, targ.z, .mt_spawnfire)
	p_sound(fog, .sfx_telept)
	// Randomly select monster to spawn. Probability distribution (kind of :),
	// decreasing likelihood.
	r := p_random()
	typ := if r < 50 {
		MobjType.mt_troop
	} else if r < 90 {
		MobjType.mt_sergeant
	} else if r < 120 {
		MobjType.mt_shadows
	} else if r < 130 {
		MobjType.mt_pain
	} else if r < 160 {
		MobjType.mt_head
	} else if r < 162 {
		MobjType.mt_vile
	} else if r < 172 {
		MobjType.mt_undead
	} else if r < 192 {
		MobjType.mt_baby
	} else if r < 222 {
		MobjType.mt_fatso
	} else if r < 246 {
		MobjType.mt_knight
	} else {
		MobjType.mt_bruiser
	}
	newmobj := p_spawn_mobj(targ.x, targ.y, targ.z, typ)
	if p_look_for_players(newmobj, true) {
		p_set_mobj_state(newmobj, newmobj.info.seestate)
	}
	// telefrag anything in this spot
	p_teleport_move(newmobj, newmobj.x, newmobj.y)
	// remove self (i.e., cube).
	p_remove_mobj(mo)
}

fn a_player_scream(mo &Mobj) {
	// Default death sound.
	mut sound := Sfx.sfx_pldeth
	if gamemode == .commercial && mo.health < -50 {
		// If the player dies less than -50% without gibbing
		sound = .sfx_pdiehi
	}
	p_sound(mo, sound)
}

// Runs the action of a state a thing has just entered. Weapon actions are
// run by the weapon sprite code instead.
pub fn p_mobj_action(action Action, mo &Mobj) {
	match action {
		.a_explode { p_radius_attack(mo, mo.target, 128) }
		.a_pain { p_sound(mo, mo.info.painsound) }
		.a_playerscream { a_player_scream(mo) }
		.a_fall { a_fall(mo) }
		.a_xscream { p_sound(mo, .sfx_slop) }
		.a_look { a_look(mo) }
		.a_chase { a_chase(mo) }
		.a_facetarget { a_face_target(mo) }
		.a_posattack { a_pos_attack(mo) }
		.a_scream { a_scream(mo) }
		.a_sposattack { a_spos_attack(mo) }
		.a_vilechase { a_vile_chase(mo) }
		.a_vilestart { p_sound(mo, .sfx_vilatk) }
		.a_viletarget { a_vile_target(mo) }
		.a_vileattack { a_vile_attack(mo) }
		.a_startfire {
			p_sound(mo, .sfx_flamst)
			a_fire(mo)
		}
		.a_fire { a_fire(mo) }
		.a_firecrackle {
			p_sound(mo, .sfx_flame)
			a_fire(mo)
		}
		.a_tracer { a_tracer(mo) }
		.a_skelwhoosh {
			if mo.target != unsafe { nil } {
				a_face_target(mo)
				p_sound(mo, .sfx_skeswg)
			}
		}
		.a_skelfist { a_skel_fist(mo) }
		.a_skelmissile { a_skel_missile(mo) }
		.a_fatraise {
			a_face_target(mo)
			p_sound(mo, .sfx_manatk)
		}
		.a_fatattack1 { a_fat_attack1(mo) }
		.a_fatattack2 { a_fat_attack2(mo) }
		.a_fatattack3 { a_fat_attack3(mo) }
		.a_bossdeath { a_boss_death(mo) }
		.a_cposattack { a_cpos_attack(mo) }
		.a_cposrefire { p_refire(mo, 40) }
		.a_troopattack { a_troop_attack(mo) }
		.a_sargattack { a_sarg_attack(mo) }
		.a_headattack { a_head_attack(mo) }
		.a_bruisattack { a_bruis_attack(mo) }
		.a_skullattack { a_skull_attack(mo) }
		.a_metal {
			p_sound(mo, .sfx_metal)
			a_chase(mo)
		}
		.a_spidrefire { p_refire(mo, 10) }
		.a_babymetal {
			p_sound(mo, .sfx_bspwlk)
			a_chase(mo)
		}
		.a_bspiattack { p_missile_attack(mo, .mt_arachplaz) }
		.a_hoof {
			p_sound(mo, .sfx_hoof)
			a_chase(mo)
		}
		.a_cyberattack { p_missile_attack(mo, .mt_rocket) }
		.a_painattack {
			if mo.target != unsafe { nil } {
				a_face_target(mo)
				a_pain_shoot_skull(mo, mo.angle)
			}
		}
		.a_paindie { a_pain_die(mo) }
		.a_keendie { a_keen_die(mo) }
		.a_brainpain { s_start_sound(unsafe { nil }, int(Sfx.sfx_bospn)) }
		.a_brainscream { a_brain_scream(mo) }
		.a_braindie { g_exit_level() }
		.a_brainawake { a_brain_awake(mo) }
		.a_brainspit { a_brain_spit(mo) }
		.a_spawnsound {
			p_sound(mo, .sfx_boscub)
			a_spawn_fly(mo)
		}
		.a_spawnfly { a_spawn_fly(mo) }
		.a_brainexplode { p_brain_explosion(mo.x + Fixed(p_sub_random() * 2048), mo.y) }
		.a_bfgspray { a_bfg_spray(mo) }
		else {}
	}
}
