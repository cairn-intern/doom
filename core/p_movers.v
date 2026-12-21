@[has_globals]
module core

// Moving map geometry: floors, stairs, doors, lifts and crushing ceilings,
// plus the sector light effects. Each mover is a small object that is run
// once per tic until it is finished.

interface Special {
mut:
	removed bool
	seq     u64
	think()
}

__global specials = []Special{}

// Marks a sector as having a mover attached.
const sector_busy = voidptr(u64(1))

const floorspeed = Fixed(frac_unit)
const ceilspeed = Fixed(frac_unit)
const vdoorspeed = Fixed(frac_unit * 2)
const vdoorwait = 150
const platwait = 3
const platspeed = Fixed(frac_unit)
const glowspeed = 8
const strobebright = 5
const fastdark = 15
const slowdark = 35

pub enum MoveResult {
	ok
	crushed
	pastdest
}

pub fn p_sector_sound(sec &Sector, sound Sfx) {
	s_start_sound_at(voidptr(sec), sec.soundorg.x, sec.soundorg.y, int(sound))
}

// Move a plane (floor or ceiling) and check for crushing.
fn t_move_plane(mut sector Sector, speed Fixed, dest Fixed, crush bool, ceiling bool, direction int) MoveResult {
	if !ceiling {
		// floor
		lastpos := sector.floorheight
		if direction == -1 {
			// down
			if sector.floorheight - speed < dest {
				sector.floorheight = dest
				if p_change_sector(sector, crush) {
					sector.floorheight = lastpos
					p_change_sector(sector, crush)
				}
				return .pastdest
			}
			sector.floorheight -= speed
			if p_change_sector(sector, crush) {
				sector.floorheight = lastpos
				p_change_sector(sector, crush)
				return .crushed
			}
		} else if direction == 1 {
			// up
			if sector.floorheight + speed > dest {
				sector.floorheight = dest
				if p_change_sector(sector, crush) {
					sector.floorheight = lastpos
					p_change_sector(sector, crush)
				}
				return .pastdest
			}
			// could get crushed
			sector.floorheight += speed
			if p_change_sector(sector, crush) {
				if crush {
					return .crushed
				}
				sector.floorheight = lastpos
				p_change_sector(sector, crush)
				return .crushed
			}
		}
		return .ok
	}
	// ceiling
	lastpos := sector.ceilingheight
	if direction == -1 {
		// down
		if sector.ceilingheight - speed < dest {
			sector.ceilingheight = dest
			if p_change_sector(sector, crush) {
				sector.ceilingheight = lastpos
				p_change_sector(sector, crush)
			}
			return .pastdest
		}
		// could get crushed
		sector.ceilingheight -= speed
		if p_change_sector(sector, crush) {
			if crush {
				return .crushed
			}
			sector.ceilingheight = lastpos
			p_change_sector(sector, crush)
			return .crushed
		}
	} else if direction == 1 {
		// up
		if sector.ceilingheight + speed > dest {
			sector.ceilingheight = dest
			if p_change_sector(sector, crush) {
				sector.ceilingheight = lastpos
				p_change_sector(sector, crush)
			}
			return .pastdest
		}
		sector.ceilingheight += speed
		p_change_sector(sector, crush)
	}
	return .ok
}

// Floors

pub enum FloorType {
	lower_floor // lower floor to highest surrounding floor
	lower_floor_to_lowest // lower floor to lowest surrounding floor
	turbo_lower // lower floor to highest surrounding floor VERY FAST
	raise_floor // raise floor to lowest surrounding CEILING
	raise_floor_to_nearest // raise floor to next highest surrounding floor
	raise_to_texture // raise floor to shortest height texture around it
	lower_and_change // lower floor to lowest surrounding floor and change floorpic
	raise_floor24
	raise_floor24_and_change
	raise_floor_crush
	raise_floor_turbo // raise to next highest floor, turbo-speed
	donut_raise
	raise_floor512
}

@[heap]
struct FloorMove {
mut:
	removed         bool
	seq             u64
	typ             FloorType
	crush           bool
	sector          &Sector = unsafe { nil }
	direction       int
	newspecial      int
	texture         i16
	floordestheight Fixed
	speed           Fixed
}

fn (mut f FloorMove) think() {
	res := t_move_plane(mut f.sector, f.speed, f.floordestheight, f.crush, false, f.direction)
	if leveltime & 7 == 0 {
		p_sector_sound(f.sector, .sfx_stnmov)
	}
	if res != .pastdest {
		return
	}
	f.sector.specialdata = unsafe { nil }
	if (f.direction == 1 && f.typ == .donut_raise) || (f.direction == -1 && f.typ == .lower_and_change) {
		f.sector.special = i16(f.newspecial)
		f.sector.floorpic = f.texture
	}
	f.removed = true
	p_sector_sound(f.sector, .sfx_pstop)
}

fn p_add_floor(mut sec Sector, typ FloorType, direction int, speed Fixed, dest Fixed) &FloorMove {
	floor := &FloorMove{
		typ:             typ
		sector:          sec
		direction:       direction
		speed:           speed
		floordestheight: dest
	}
	sec.specialdata = sector_busy
	p_add_special(floor)
	return floor
}

// The sectors a line's tag refers to that have no mover yet.
fn p_free_tagged_sectors(line &Line) []int {
	mut found := []int{}
	for i in 0 .. numsectors {
		if sectors[i].tag == line.tag && sectors[i].specialdata == unsafe { nil } {
			found << i
		}
	}
	return found
}

// Handle floor types.
pub fn ev_do_floor(line &Line, floortype FloorType) bool {
	mut any := false
	for secnum in p_free_tagged_sectors(line) {
		mut sec := unsafe { &sectors[secnum] }
		// new floor thinker
		any = true
		mut floor := p_add_floor(mut sec, floortype, 1, floorspeed, sec.floorheight)
		match floortype {
			.lower_floor {
				floor.direction = -1
				floor.floordestheight = p_find_highest_floor_surrounding(sec)
			}
			.lower_floor_to_lowest {
				floor.direction = -1
				floor.floordestheight = p_find_lowest_floor_surrounding(sec)
			}
			.turbo_lower {
				floor.direction = -1
				floor.speed = floorspeed * 4
				floor.floordestheight = p_find_highest_floor_surrounding(sec)
				if floor.floordestheight != sec.floorheight {
					floor.floordestheight += 8 * frac_unit
				}
			}
			.raise_floor_crush, .raise_floor {
				floor.crush = floortype == .raise_floor_crush
				floor.floordestheight = p_find_lowest_ceiling_surrounding(sec)
				if floor.floordestheight > sec.ceilingheight {
					floor.floordestheight = sec.ceilingheight
				}
				if floortype == .raise_floor_crush {
					floor.floordestheight -= 8 * frac_unit
				}
			}
			.raise_floor_turbo {
				floor.speed = floorspeed * 4
				floor.floordestheight = p_find_next_highest_floor(sec, sec.floorheight)
			}
			.raise_floor_to_nearest {
				floor.floordestheight = p_find_next_highest_floor(sec, sec.floorheight)
			}
			.raise_floor24 {
				floor.floordestheight = sec.floorheight + 24 * frac_unit
			}
			.raise_floor512 {
				floor.floordestheight = sec.floorheight + 512 * frac_unit
			}
			.raise_floor24_and_change {
				floor.floordestheight = sec.floorheight + 24 * frac_unit
				sec.floorpic = line.frontsector.floorpic
				sec.special = line.frontsector.special
			}
			.raise_to_texture {
				mut minsize := Fixed(int_max)
				for i in 0 .. sec.linecount {
					ld := sec.lines[i]
					if int(ld.flags) & ml_twosided == 0 {
						continue
					}
					for s in 0 .. 2 {
						if ld.sidenum[s] < 0 {
							continue
						}
						bottom := int(sides[int(ld.sidenum[s])].bottomtexture)
						if bottom >= 0 {
							h := r_texture_height(bottom)
							if h < minsize {
								minsize = h
							}
						}
					}
				}
				if minsize == Fixed(int_max) {
					minsize = 0
				}
				floor.floordestheight = sec.floorheight + minsize
			}
			.lower_and_change {
				floor.direction = -1
				floor.floordestheight = p_find_lowest_floor_surrounding(sec)
				floor.texture = sec.floorpic
				for i in 0 .. sec.linecount {
					ld := sec.lines[i]
					if int(ld.flags) & ml_twosided == 0 || ld.backsector == unsafe { nil } {
						continue
					}
					other := if voidptr(ld.frontsector) == voidptr(sec) { ld.backsector } else { ld.frontsector }
					if other.floorheight == floor.floordestheight {
						floor.texture = other.floorpic
						floor.newspecial = int(other.special)
						break
					}
				}
			}
			.donut_raise {}
		}
	}
	return any
}

pub enum StairType {
	build8 // slowly build by 8
	turbo16 // quickly build by 16
}

// Build a staircase!
pub fn ev_build_stairs(line &Line, typ StairType) bool {
	mut any := false
	speed := if typ == .build8 { floorspeed / 4 } else { floorspeed * 4 }
	stairsize := Fixed(if typ == .build8 { 8 * frac_unit } else { 16 * frac_unit })
	for secnum in p_free_tagged_sectors(line) {
		mut sec := unsafe { &sectors[secnum] }
		if sec.specialdata != unsafe { nil } {
			continue // already claimed by an earlier staircase of this call
		}
		any = true
		mut height := sec.floorheight + stairsize
		p_add_floor(mut sec, .lower_floor, 1, speed, height)
		texture := sec.floorpic
		// Find next sector to raise:
		// 1. find a two sided line with the same sector on its front side
		// 2. the other side is the next sector to raise
		for {
			mut ok := false
			for i in 0 .. sec.linecount {
				ld := sec.lines[i]
				if int(ld.flags) & ml_twosided == 0 || ld.backsector == unsafe { nil } {
					continue
				}
				if voidptr(ld.frontsector) != voidptr(sec) {
					continue
				}
				mut tsec := ld.backsector
				if tsec.floorpic != texture {
					continue
				}
				height += stairsize
				if tsec.specialdata != unsafe { nil } {
					continue
				}
				sec = tsec
				p_add_floor(mut sec, .lower_floor, 1, speed, height)
				ok = true
				break
			}
			if !ok {
				break
			}
		}
	}
	return any
}

// Special stuff that can not be categorized: the "donut" that swaps a pool
// and its rim.
pub fn ev_do_donut(line &Line) bool {
	mut any := false
	for secnum in p_free_tagged_sectors(line) {
		mut s1 := unsafe { &sectors[secnum] } // pillar
		if s1.linecount == 0 {
			continue
		}
		mut s2 := get_next_sector(s1.lines[0], s1) // pool
		if s2 == unsafe { nil } {
			continue
		}
		any = true
		for i in 0 .. s2.linecount {
			s3 := s2.lines[i].backsector
			if s3 == unsafe { nil } || voidptr(s3) == voidptr(s1) {
				continue
			}
			// spawn rising slime
			mut rise := p_add_floor(mut s2, .donut_raise, 1, floorspeed / 2, s3.floorheight)
			rise.texture = s3.floorpic
			rise.newspecial = 0
			// spawn lowering donut-hole
			p_add_floor(mut s1, .lower_floor, -1, floorspeed / 2, s3.floorheight)
			break
		}
	}
	return any
}

// Doors

pub enum DoorType {
	vld_normal
	vld_close30_then_open
	vld_close
	vld_open
	vld_raise_in5_mins
	vld_blaze_raise
	vld_blaze_open
	vld_blaze_close
}

@[heap]
struct VlDoor {
mut:
	removed   bool
	seq       u64
	typ       DoorType
	sector    &Sector = unsafe { nil }
	topheight Fixed
	speed     Fixed
	// 1 = up, 0 = waiting at top, -1 = down, 2 = waiting before the first move
	direction int
	// tics to wait at the top
	topwait int
	// (keep in case a door going down is reset) when it reaches 0, start
	// going down
	topcountdown int
}

fn (mut door VlDoor) finish() {
	door.sector.specialdata = unsafe { nil }
	door.removed = true
}

fn (mut door VlDoor) think() {
	match door.direction {
		0 {
			// WAITING
			door.topcountdown--
			if door.topcountdown != 0 {
				return
			}
			match door.typ {
				.vld_blaze_raise {
					door.direction = -1 // time to go back down
					p_sector_sound(door.sector, .sfx_bdcls)
				}
				.vld_normal {
					door.direction = -1 // time to go back down
					p_sector_sound(door.sector, .sfx_dorcls)
				}
				.vld_close30_then_open {
					door.direction = 1
					p_sector_sound(door.sector, .sfx_doropn)
				}
				else {}
			}
		}
		2 {
			// INITIAL WAIT
			door.topcountdown--
			if door.topcountdown == 0 && door.typ == .vld_raise_in5_mins {
				door.direction = 1
				door.typ = .vld_normal
				p_sector_sound(door.sector, .sfx_doropn)
			}
		}
		-1 {
			// DOWN
			res := t_move_plane(mut door.sector, door.speed, door.sector.floorheight, false,
				true, door.direction)
			if res == .pastdest {
				match door.typ {
					.vld_blaze_raise, .vld_blaze_close {
						door.finish()
						p_sector_sound(door.sector, .sfx_bdcls)
					}
					.vld_normal, .vld_close {
						door.finish()
					}
					.vld_close30_then_open {
						door.direction = 0
						door.topcountdown = ticrate * 30
					}
					else {}
				}
			} else if res == .crushed {
				if door.typ != .vld_blaze_close && door.typ != .vld_close {
					// something is in the way, so go back up
					door.direction = 1
					p_sector_sound(door.sector, .sfx_doropn)
				}
			}
		}
		1 {
			// UP
			res := t_move_plane(mut door.sector, door.speed, door.topheight, false, true,
				door.direction)
			if res == .pastdest {
				match door.typ {
					.vld_blaze_raise, .vld_normal {
						door.direction = 0 // wait at top
						door.topcountdown = door.topwait
					}
					.vld_close30_then_open, .vld_blaze_open, .vld_open {
						door.finish()
					}
					else {}
				}
			}
		}
		else {}
	}
}

fn p_new_door(mut sec Sector, typ DoorType) &VlDoor {
	door := &VlDoor{
		sector:  sec
		typ:     typ
		topwait: vdoorwait
		speed:   vdoorspeed
	}
	sec.specialdata = sector_busy
	p_add_special(door)
	return door
}

// The door already working on a sector, if any.
fn p_door_of(sec &Sector) ?&VlDoor {
	for s in specials {
		if s is VlDoor {
			if !s.removed && s.sector == sec {
				return s
			}
		}
	}
	return none
}

fn p_has_key(p &Player, card Card, skull Card) bool {
	return p.cards[int(card)] || p.cards[int(skull)]
}

fn p_door_top(sec &Sector) Fixed {
	return p_find_lowest_ceiling_surrounding(sec) - 4 * frac_unit
}

pub fn ev_do_door(line &Line, typ DoorType) bool {
	mut any := false
	for secnum in p_free_tagged_sectors(line) {
		mut sec := unsafe { &sectors[secnum] }
		// new door thinker
		any = true
		mut door := p_new_door(mut sec, typ)
		match typ {
			.vld_blaze_close {
				door.topheight = p_door_top(sec)
				door.direction = -1
				door.speed = vdoorspeed * 4
				p_sector_sound(sec, .sfx_bdcls)
			}
			.vld_close {
				door.topheight = p_door_top(sec)
				door.direction = -1
				p_sector_sound(sec, .sfx_dorcls)
			}
			.vld_close30_then_open {
				door.topheight = sec.ceilingheight
				door.direction = -1
				p_sector_sound(sec, .sfx_dorcls)
			}
			.vld_blaze_raise, .vld_blaze_open {
				door.direction = 1
				door.topheight = p_door_top(sec)
				door.speed = vdoorspeed * 4
				if door.topheight != sec.ceilingheight {
					p_sector_sound(sec, .sfx_bdopn)
				}
			}
			.vld_normal, .vld_open {
				door.direction = 1
				door.topheight = p_door_top(sec)
				if door.topheight != sec.ceilingheight {
					p_sector_sound(sec, .sfx_doropn)
				}
			}
			else {}
		}
	}
	return any
}

// Move a locked door up/down.
pub fn ev_do_locked_door(line &Line, typ DoorType, thing &Mobj) bool {
	if thing.player == unsafe { nil } {
		return false
	}
	mut p := thing.player
	needed, name := match int(line.special) {
		99, 133 { [Card.bluecard, Card.blueskull], 'blue' } // Blue Lock
		134, 135 { [Card.redcard, Card.redskull], 'red' } // Red Lock
		136, 137 { [Card.yellowcard, Card.yellowskull], 'yellow' } // Yellow Lock
		else { []Card{}, '' }
	}
	if needed.len == 2 && !p_has_key(p, needed[0], needed[1]) {
		p.message = 'You need a ${name} key to activate this object'
		p_sound(thing, .sfx_oof)
		return false
	}
	return ev_do_door(line, typ)
}

// Open a door manually, no tag value.
pub fn ev_vertical_door(mut line Line, thing &Mobj) {
	// Check for locks
	needed, name := match int(line.special) {
		26, 32 { [Card.bluecard, Card.blueskull], 'blue' } // Blue Lock
		27, 34 { [Card.yellowcard, Card.yellowskull], 'yellow' } // Yellow Lock
		28, 33 { [Card.redcard, Card.redskull], 'red' } // Red Lock
		else { []Card{}, '' }
	}
	if needed.len == 2 {
		if thing.player == unsafe { nil } {
			return
		}
		mut p := thing.player
		if !p_has_key(p, needed[0], needed[1]) {
			p.message = 'You need a ${name} key to open this door'
			p_sound(thing, .sfx_oof)
			return
		}
	}
	// if the sector has an active thinker, use it
	if line.backsector == unsafe { nil } {
		return
	}
	mut sec := line.backsector
	special := int(line.special)
	if sec.specialdata != unsafe { nil } {
		if special in [1, 26, 27, 28, 117] {
			// ONLY FOR "RAISE" DOORS, NOT "OPEN"s
			mut door := p_door_of(sec) or { return }
			if door.direction == -1 {
				door.direction = 1 // go back up
			} else {
				if thing.player == unsafe { nil } {
					return // bad guys never close doors
				}
				door.direction = -1 // start going down immediately
			}
		}
		return
	}
	// for proper sound
	if special in [117, 118] {
		p_sector_sound(sec, .sfx_bdopn) // BLAZING DOOR
	} else {
		p_sector_sound(sec, .sfx_doropn) // NORMAL DOOR SOUND
	}
	// new door thinker
	mut door := p_new_door(mut sec, .vld_normal)
	door.direction = 1
	match special {
		31, 32, 33, 34 {
			door.typ = .vld_open
			line.special = 0
		}
		117 {
			// blazing door raise
			door.typ = .vld_blaze_raise
			door.speed = vdoorspeed * 4
		}
		118 {
			// blazing door open
			door.typ = .vld_blaze_open
			line.special = 0
			door.speed = vdoorspeed * 4
		}
		else {}
	}
	// find the top and bottom of the movement range
	door.topheight = p_door_top(sec)
}

// Spawn a door that closes after 30 seconds.
fn p_spawn_door_close_in30(mut sec Sector) {
	mut door := p_new_door(mut sec, .vld_normal)
	sec.special = 0
	door.direction = 0
	door.topcountdown = 30 * ticrate
}

// Spawn a door that opens after 5 minutes.
fn p_spawn_door_raise_in5_mins(mut sec Sector) {
	mut door := p_new_door(mut sec, .vld_raise_in5_mins)
	sec.special = 0
	door.direction = 2
	door.topheight = p_door_top(sec)
	door.topcountdown = 5 * 60 * ticrate
}

// Plats (i.e. elevator platforms)

pub enum PlatType {
	perpetual_raise
	down_wait_up_stay
	raise_and_change
	raise_to_nearest_and_change
	blaze_dwus
}

enum PlatStatus {
	up
	down
	waiting
	in_stasis
}

@[heap]
struct Plat {
mut:
	removed   bool
	seq       u64
	sector    &Sector = unsafe { nil }
	speed     Fixed
	low       Fixed
	high      Fixed
	wait      int
	count     int
	status    PlatStatus
	oldstatus PlatStatus
	crush     bool
	tag       int
	typ       PlatType
}

fn (mut plat Plat) finish() {
	plat.sector.specialdata = unsafe { nil }
	plat.removed = true
}

// Move a plat up and down.
fn (mut plat Plat) think() {
	match plat.status {
		.up {
			res := t_move_plane(mut plat.sector, plat.speed, plat.high, plat.crush, false,
				1)
			if plat.typ in [.raise_and_change, .raise_to_nearest_and_change] && leveltime & 7 == 0 {
				p_sector_sound(plat.sector, .sfx_stnmov)
			}
			if res == .crushed && !plat.crush {
				plat.count = plat.wait
				plat.status = .down
				p_sector_sound(plat.sector, .sfx_pstart)
			} else if res == .pastdest {
				plat.count = plat.wait
				plat.status = .waiting
				p_sector_sound(plat.sector, .sfx_pstop)
				if plat.typ != .perpetual_raise {
					plat.finish()
				}
			}
		}
		.down {
			res := t_move_plane(mut plat.sector, plat.speed, plat.low, false, false, -1)
			if res == .pastdest {
				plat.count = plat.wait
				plat.status = .waiting
				p_sector_sound(plat.sector, .sfx_pstop)
			}
		}
		.waiting {
			plat.count--
			if plat.count == 0 {
				plat.status = if plat.sector.floorheight == plat.low {
					PlatStatus.up
				} else {
					PlatStatus.down
				}
				p_sector_sound(plat.sector, .sfx_pstart)
			}
		}
		.in_stasis {}
	}
}

fn p_each_plat(tag int, func fn (mut plat Plat)) {
	for mut s in specials {
		if mut s is Plat {
			if !s.removed && s.tag == tag {
				func(mut s)
			}
		}
	}
}

// Do platforms. "amount" is only used for some plat types.
pub fn ev_do_plat(line &Line, typ PlatType, amount int) bool {
	// Activate all <type> plats that are in_stasis
	if typ == .perpetual_raise {
		p_each_plat(int(line.tag), fn (mut plat Plat) {
			if plat.status == .in_stasis {
				plat.status = plat.oldstatus
			}
		})
	}
	mut any := false
	for secnum in p_free_tagged_sectors(line) {
		mut sec := unsafe { &sectors[secnum] }
		// Find lowest & highest floors around sector
		any = true
		mut plat := &Plat{
			typ:    typ
			sector: sec
			tag:    int(line.tag)
		}
		sec.specialdata = sector_busy
		match typ {
			.raise_to_nearest_and_change {
				plat.speed = platspeed / 2
				sec.floorpic = line.frontsector.floorpic
				plat.high = p_find_next_highest_floor(sec, sec.floorheight)
				plat.wait = 0
				plat.status = .up
				// NO MORE DAMAGE, IF APPLICABLE
				sec.special = 0
				p_sector_sound(sec, .sfx_stnmov)
			}
			.raise_and_change {
				plat.speed = platspeed / 2
				sec.floorpic = line.frontsector.floorpic
				plat.high = sec.floorheight + Fixed(amount * frac_unit)
				plat.wait = 0
				plat.status = .up
				p_sector_sound(sec, .sfx_stnmov)
			}
			.down_wait_up_stay, .blaze_dwus {
				plat.speed = if typ == .blaze_dwus { platspeed * 8 } else { platspeed * 4 }
				plat.low = p_find_lowest_floor_surrounding(sec)
				if plat.low > sec.floorheight {
					plat.low = sec.floorheight
				}
				plat.high = sec.floorheight
				plat.wait = ticrate * platwait
				plat.status = .down
				p_sector_sound(sec, .sfx_pstart)
			}
			.perpetual_raise {
				plat.speed = platspeed
				plat.low = p_find_lowest_floor_surrounding(sec)
				if plat.low > sec.floorheight {
					plat.low = sec.floorheight
				}
				plat.high = p_find_highest_floor_surrounding(sec)
				if plat.high < sec.floorheight {
					plat.high = sec.floorheight
				}
				plat.wait = ticrate * platwait
				plat.status = if p_random() & 1 == 0 { PlatStatus.up } else { PlatStatus.down }
				p_sector_sound(sec, .sfx_pstart)
			}
		}
		p_add_special(plat)
	}
	return any
}

pub fn ev_stop_plat(line &Line) {
	p_each_plat(int(line.tag), fn (mut plat Plat) {
		if plat.status != .in_stasis {
			plat.oldstatus = plat.status
			plat.status = .in_stasis
		}
	})
}

// Ceilings

pub enum CeilingType {
	lower_to_floor
	raise_to_highest
	lower_and_crush
	crush_and_raise
	fast_crush_and_raise
	silent_crush_and_raise
}

@[heap]
struct Ceiling {
mut:
	removed      bool
	seq          u64
	typ          CeilingType
	sector       &Sector = unsafe { nil }
	bottomheight Fixed
	topheight    Fixed
	speed        Fixed
	crush        bool
	// 1 = up, 0 = waiting, -1 = down
	direction int
	// ID
	tag          int
	olddirection int
}

fn (mut c Ceiling) finish() {
	c.sector.specialdata = unsafe { nil }
	c.removed = true
}

fn (mut c Ceiling) think() {
	if c.direction == 0 {
		return // IN STASIS
	}
	dest := if c.direction == 1 { c.topheight } else { c.bottomheight }
	res := t_move_plane(mut c.sector, c.speed, dest, c.direction == -1 && c.crush, true,
		c.direction)
	if leveltime & 7 == 0 && c.typ != .silent_crush_and_raise {
		p_sector_sound(c.sector, .sfx_stnmov)
	}
	if c.direction == 1 {
		// UP
		if res == .pastdest {
			match c.typ {
				.raise_to_highest {
					c.finish()
				}
				.silent_crush_and_raise {
					p_sector_sound(c.sector, .sfx_pstop)
					c.direction = -1
				}
				.fast_crush_and_raise, .crush_and_raise {
					c.direction = -1
				}
				else {}
			}
		}
		return
	}
	// DOWN
	if res == .pastdest {
		match c.typ {
			.silent_crush_and_raise {
				p_sector_sound(c.sector, .sfx_pstop)
				c.speed = ceilspeed
				c.direction = 1
			}
			.crush_and_raise {
				c.speed = ceilspeed
				c.direction = 1
			}
			.fast_crush_and_raise {
				c.direction = 1
			}
			.lower_and_crush, .lower_to_floor {
				c.finish()
			}
			else {}
		}
	} else if res == .crushed {
		if c.typ in [.silent_crush_and_raise, .crush_and_raise, .lower_and_crush] {
			c.speed = ceilspeed / 8
		}
	}
}

fn p_each_ceiling(tag int, func fn (mut c Ceiling) bool) bool {
	mut any := false
	for mut s in specials {
		if mut s is Ceiling {
			if !s.removed && s.tag == tag {
				if func(mut s) {
					any = true
				}
			}
		}
	}
	return any
}

// Move a ceiling up/down and all around!
pub fn ev_do_ceiling(line &Line, typ CeilingType) bool {
	// Reactivate in-stasis ceilings...for certain types.
	if typ in [.fast_crush_and_raise, .silent_crush_and_raise, .crush_and_raise] {
		p_each_ceiling(int(line.tag), fn (mut c Ceiling) bool {
			if c.direction == 0 {
				c.direction = c.olddirection
			}
			return true
		})
	}
	mut any := false
	for secnum in p_free_tagged_sectors(line) {
		mut sec := unsafe { &sectors[secnum] }
		// new door thinker
		any = true
		mut ceiling := &Ceiling{
			sector: sec
			typ:    typ
			tag:    int(sec.tag)
			speed:  ceilspeed
		}
		sec.specialdata = sector_busy
		match typ {
			.fast_crush_and_raise {
				ceiling.crush = true
				ceiling.topheight = sec.ceilingheight
				ceiling.bottomheight = sec.floorheight + 8 * frac_unit
				ceiling.direction = -1
				ceiling.speed = ceilspeed * 2
			}
			.silent_crush_and_raise, .crush_and_raise, .lower_and_crush, .lower_to_floor {
				if typ in [.silent_crush_and_raise, .crush_and_raise] {
					ceiling.crush = true
					ceiling.topheight = sec.ceilingheight
				}
				ceiling.bottomheight = sec.floorheight
				if typ != .lower_to_floor {
					ceiling.bottomheight += 8 * frac_unit
				}
				ceiling.direction = -1
			}
			.raise_to_highest {
				ceiling.topheight = p_find_highest_ceiling_surrounding(sec)
				ceiling.direction = 1
			}
		}
		p_add_special(ceiling)
	}
	return any
}

// Stop a ceiling from crushing!
pub fn ev_ceiling_crush_stop(line &Line) bool {
	return p_each_ceiling(int(line.tag), fn (mut c Ceiling) bool {
		if c.direction == 0 {
			return false
		}
		c.olddirection = c.direction
		c.direction = 0 // in-stasis
		return true
	})
}

// Sector light effects

@[heap]
struct FireFlicker {
mut:
	removed  bool
	seq      u64
	sector   &Sector = unsafe { nil }
	count    int
	maxlight int
	minlight int
}

fn (mut f FireFlicker) think() {
	f.count--
	if f.count != 0 {
		return
	}
	amount := (p_random() & 3) * 16
	if int(f.sector.lightlevel) - amount < f.minlight {
		f.sector.lightlevel = i16(f.minlight)
	} else {
		f.sector.lightlevel = i16(f.maxlight - amount)
	}
	f.count = 4
}

fn p_spawn_fire_flicker(mut sector Sector) {
	// Note that we are resetting sector attributes. Nothing special about
	// it during gameplay.
	sector.special = 0
	p_add_special(&FireFlicker{
		sector:   sector
		maxlight: int(sector.lightlevel)
		minlight: p_find_min_surrounding_light(sector, int(sector.lightlevel)) + 16
		count:    4
	})
}

// Broken light flashing.
@[heap]
struct LightFlash {
mut:
	removed  bool
	seq      u64
	sector   &Sector = unsafe { nil }
	count    int
	maxlight int
	minlight int
	maxtime  int
	mintime  int
}

fn (mut flash LightFlash) think() {
	flash.count--
	if flash.count != 0 {
		return
	}
	if int(flash.sector.lightlevel) == flash.maxlight {
		flash.sector.lightlevel = i16(flash.minlight)
		flash.count = (p_random() & flash.mintime) + 1
	} else {
		flash.sector.lightlevel = i16(flash.maxlight)
		flash.count = (p_random() & flash.maxtime) + 1
	}
}

fn p_spawn_light_flash(mut sector Sector) {
	// nothing special about it during gameplay
	sector.special = 0
	p_add_special(&LightFlash{
		sector:   sector
		maxlight: int(sector.lightlevel)
		minlight: p_find_min_surrounding_light(sector, int(sector.lightlevel))
		maxtime:  64
		mintime:  7
		count:    (p_random() & 64) + 1
	})
}

// Strobe light flashing.
@[heap]
struct Strobe {
mut:
	removed    bool
	seq        u64
	sector     &Sector = unsafe { nil }
	count      int
	minlight   int
	maxlight   int
	darktime   int
	brighttime int
}

fn (mut flash Strobe) think() {
	flash.count--
	if flash.count != 0 {
		return
	}
	if int(flash.sector.lightlevel) == flash.minlight {
		flash.sector.lightlevel = i16(flash.maxlight)
		flash.count = flash.brighttime
	} else {
		flash.sector.lightlevel = i16(flash.minlight)
		flash.count = flash.darktime
	}
}

fn p_spawn_strobe_flash(mut sector Sector, fast_or_slow int, in_sync bool) {
	mut flash := &Strobe{
		sector:     sector
		darktime:   fast_or_slow
		brighttime: strobebright
		maxlight:   int(sector.lightlevel)
		minlight:   p_find_min_surrounding_light(sector, int(sector.lightlevel))
	}
	if flash.minlight == flash.maxlight {
		flash.minlight = 0
	}
	// nothing special about it during gameplay
	sector.special = 0
	flash.count = if in_sync { 1 } else { (p_random() & 7) + 1 }
	p_add_special(flash)
}

// Start strobing lights (usually from a trigger).
pub fn ev_start_light_strobing(line &Line) {
	for secnum in p_free_tagged_sectors(line) {
		mut sec := unsafe { &sectors[secnum] }
		p_spawn_strobe_flash(mut sec, slowdark, false)
	}
}

// Turn line's tag lights off.
pub fn ev_turn_tag_lights_off(line &Line) {
	for j in 0 .. numsectors {
		mut sector := unsafe { &sectors[j] }
		if sector.tag != line.tag {
			continue
		}
		mut darkest := int(sector.lightlevel)
		for i in 0 .. sector.linecount {
			tsec := get_next_sector(sector.lines[i], sector)
			if tsec != unsafe { nil } && int(tsec.lightlevel) < darkest {
				darkest = int(tsec.lightlevel)
			}
		}
		sector.lightlevel = i16(darkest)
	}
}

// Turn line's tag lights on.
pub fn ev_light_turn_on(line &Line, level int) {
	// Doom keeps the level mutated across all tagged sectors, so a
	// maximum found for one sector carries into the later ones.
	mut bright := level
	for i in 0 .. numsectors {
		mut sector := unsafe { &sectors[i] }
		if sector.tag != line.tag {
			continue
		}
		// bright = 0 means to search for highest light level surrounding sector
		if bright == 0 {
			for j in 0 .. sector.linecount {
				temp := get_next_sector(sector.lines[j], sector)
				if temp != unsafe { nil } && int(temp.lightlevel) > bright {
					bright = int(temp.lightlevel)
				}
			}
		}
		sector.lightlevel = i16(bright)
	}
}

// Glowing light.
@[heap]
struct Glow {
mut:
	removed   bool
	seq       u64
	sector    &Sector = unsafe { nil }
	minlight  int
	maxlight  int
	direction int
}

fn (mut g Glow) think() {
	if g.direction == -1 {
		// DOWN
		g.sector.lightlevel -= glowspeed
		if int(g.sector.lightlevel) <= g.minlight {
			g.sector.lightlevel += glowspeed
			g.direction = 1
		}
	} else {
		// UP
		g.sector.lightlevel += glowspeed
		if int(g.sector.lightlevel) >= g.maxlight {
			g.sector.lightlevel -= glowspeed
			g.direction = -1
		}
	}
}

fn p_spawn_glowing_light(mut sector Sector) {
	p_add_special(&Glow{
		sector:    sector
		minlight:  p_find_min_surrounding_light(sector, int(sector.lightlevel))
		maxlight:  int(sector.lightlevel)
		direction: -1
	})
	sector.special = 0
}
