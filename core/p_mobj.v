@[has_globals]
module core

// Map objects: everything in the level that is not a wall. Spawning, state
// changes, movement with gravity and friction, and missiles.

@[heap]
pub struct Mobj {
pub mut:
	x Fixed
	y Fixed
	z Fixed
	// Links in the sector's thing list.
	snext &Mobj = unsafe { nil }
	sprev &Mobj = unsafe { nil }
	angle  u32
	sprite SpriteNum
	frame  int
	// Links in the blockmap cell.
	bnext     &Mobj      = unsafe { nil }
	bprev     &Mobj      = unsafe { nil }
	subsector &Subsector = unsafe { nil }
	// The closest interval over all contacted sectors.
	floorz   Fixed
	ceilingz Fixed
	radius   Fixed
	height   Fixed
	momx     Fixed
	momy     Fixed
	momz     Fixed
	// If equal to validcount, already checked.
	validcount int
	typ        MobjType
	info       &MobjInfo = unsafe { nil }
	tics       int // state tic counter
	state      &State = unsafe { nil }
	flags      int
	health     int
	// Movement direction, movement generation (zig-zagging).
	movedir   int
	movecount int
	// Thing being chased or attacked (or nil); also the originator for missiles.
	target &Mobj = unsafe { nil }
	// Reaction time: if non 0, don't attack yet. Used by player to freeze a
	// bit after teleporting.
	reactiontime int
	// If >0, the target will be chased no matter what (even if shot).
	threshold int
	// Only valid if this is a player's body.
	player &Player = unsafe { nil }
	// Player number last looked for.
	lastlook int
	// For nightmare respawn.
	spawnpoint MapThing
	// Thing being chased or attacked for tracers.
	tracer  &Mobj = unsafe { nil }
	removed bool
	// Creation order, shared with the specials: Doom runs both in one list.
	seq u64
}

// Map object flags, as in Doom.
pub const mf_special = 1 // call p_touch_special_thing when touched
pub const mf_solid = 2 // blocks
pub const mf_shootable = 4 // can be hit
pub const mf_nosector = 8 // don't link into sectors (invisible but touchable)
pub const mf_noblockmap = 16 // don't link into the blockmap (inert but displayable)
pub const mf_ambush = 32 // not activated by sound; deaf monster
pub const mf_justhit = 64 // will try to attack right back
pub const mf_justattacked = 128 // will take at least one step before attacking
pub const mf_spawnceiling = 256 // hangs from the ceiling
pub const mf_nogravity = 512 // floats; z is not pulled down
pub const mf_dropoff = 0x400 // allowed to jump from high places
pub const mf_pickup = 0x800 // picks up items
pub const mf_noclip = 0x1000 // player cheat
pub const mf_slide = 0x2000 // keeps info about sliding along walls
pub const mf_float = 0x4000 // active floater, can move vertically
pub const mf_teleport = 0x8000 // don't cross lines or look at heights on teleport
pub const mf_missile = 0x10000 // don't hit same species, explode on block
pub const mf_dropped = 0x20000 // dropped by a monster, not placed by the map
pub const mf_shadow = 0x40000 // fuzzy draw; shots at it are less accurate
pub const mf_noblood = 0x80000 // puffs instead of blood when shot
pub const mf_corpse = 0x100000 // slides off ledges
pub const mf_infloat = 0x200000 // floating to a height for a move
pub const mf_countkill = 0x400000 // counts toward the kill tally
pub const mf_countitem = 0x800000 // counts toward the item tally
pub const mf_skullfly = 0x1000000 // lost soul in mid charge
pub const mf_notdmatch = 0x2000000 // not spawned in deathmatch (keys)
pub const mf_translation = 0xc000000 // player colour
pub const mf_transshift = 26

pub const sk_baby = 0
pub const sk_nightmare = 4

const friction = Fixed(0xe800)
const stopspeed = Fixed(0x1000)

// Every live thing, in spawn order.
__global mobjs = []&Mobj{}
// The reach of the attack in progress; a puff from a punch looks different.
__global attackrange = Fixed(0)

pub fn p_sound(origin &Mobj, sound Sfx) {
	if sound != .sfx_none {
		s_start_sound(voidptr(origin), int(sound))
	}
}

// Moves a thing to a state and runs the state's action. A thing that reaches
// the null state is removed, and false is returned.
pub fn p_set_mobj_state(mobj &Mobj, first StateNum) bool {
	mut state := first
	for {
		if state == .s_null {
			unsafe {
				mobj.state = &states[0]
			}
			p_remove_mobj(mobj)
			return false
		}
		st := unsafe { &states[int(state)] }
		unsafe {
			mobj.state = st
			mobj.tics = st.tics
			mobj.sprite = st.sprite
			mobj.frame = st.frame
		}
		// Call the action even if the state lasts zero tics.
		p_mobj_action(st.action, mobj)
		if mobj.removed {
			return false
		}
		state = st.nextstate
		if mobj.tics != 0 {
			break
		}
	}
	return true
}

pub fn p_mobj_in_state(mobj &Mobj, state StateNum) bool {
	return voidptr(mobj.state) == unsafe { voidptr(&states[int(state)]) }
}

pub fn p_spawn_mobj(x Fixed, y Fixed, z Fixed, typ MobjType) &Mobj {
	info := unsafe { &mobjinfo[int(typ)] }
	st := unsafe { &states[int(info.spawnstate)] }
	mut mobj := &Mobj{
		typ:    typ
		info:   info
		x:      x
		y:      y
		radius: info.radius
		height: info.height
		flags:  info.flags
		health: info.spawnhealth
		// Do not set the state with p_set_mobj_state, because action
		// routines can not be called yet.
		state:    st
		tics:     st.tics
		sprite:   st.sprite
		frame:    st.frame
		lastlook: p_random() % maxplayers
	}
	if gameskill != sk_nightmare {
		mobj.reactiontime = info.reactiontime
	}
	// set subsector and/or block links
	p_set_thing_position(mobj)
	mobj.floorz = mobj.subsector.sector.floorheight
	mobj.ceilingz = mobj.subsector.sector.ceilingheight
	if z == onfloorz {
		mobj.z = mobj.floorz
	} else if z == onceilingz {
		mobj.z = mobj.ceilingz - mobj.info.height
	} else {
		mobj.z = z
	}
	p_add_mobj(mobj)
	return mobj
}

pub fn p_remove_mobj(mobj &Mobj) {
	if mobj.removed {
		return
	}
	// unlink from sector and block lists
	p_unset_thing_position(mobj)
	s_stop_sound(mobj)
	unsafe {
		mobj.removed = true
	}
}

// Runs every thing for one tic, then forgets the ones that were removed.
// Doom keeps things and specials in one list of thinkers and runs them in
// the order they were made. The order decides which of them draws each
// random number, so demos depend on it.
__global thinker_seq = u64(0)

pub fn p_add_mobj(mobj &Mobj) {
	thinker_seq++
	unsafe {
		mobj.seq = thinker_seq
	}
	mobjs << mobj
}

pub fn p_add_special(s Special) {
	mut sp := s
	thinker_seq++
	sp.seq = thinker_seq
	specials << sp
}

// Runs every thinker once, oldest first. Thinkers made during the loop are
// newer than all others, so they run this tic too, as in Doom.
pub fn p_run_thinkers() {
	mut i := 0
	mut j := 0
	for i < mobjs.len || j < specials.len {
		if j >= specials.len || (i < mobjs.len && mobjs[i].seq < specials[j].seq) {
			if !mobjs[i].removed {
				p_mobj_thinker(mobjs[i])
			}
			i++
		} else {
			if !specials[j].removed {
				specials[j].think()
			}
			j++
		}
	}
	mut kept := 0
	for k in 0 .. mobjs.len {
		if !mobjs[k].removed {
			mobjs[kept] = mobjs[k]
			kept++
		}
	}
	mobjs.trim(kept)
	kept = 0
	for k in 0 .. specials.len {
		if !specials[k].removed {
			specials[kept] = specials[k]
			kept++
		}
	}
	specials.trim(kept)
}

fn p_explode_missile(mo &Mobj) {
	unsafe {
		mo.momx = 0
		mo.momy = 0
		mo.momz = 0
	}
	if !p_set_mobj_state(mo, mo.info.deathstate) {
		return
	}
	unsafe {
		mo.tics -= p_random() & 3
		if mo.tics < 1 {
			mo.tics = 1
		}
		mo.flags &= ~mf_missile
	}
	p_sound(mo, mo.info.deathsound)
}

fn p_xy_movement(mo &Mobj) {
	unsafe {
		if mo.momx == 0 && mo.momy == 0 {
			if mo.flags & mf_skullfly != 0 {
				// the skull slammed into something
				mo.flags &= ~mf_skullfly
				mo.momx = 0
				mo.momy = 0
				mo.momz = 0
				p_set_mobj_state(mo, mo.info.spawnstate)
			}
			return
		}
		player := mo.player
		if mo.momx > maxmove {
			mo.momx = maxmove
		} else if mo.momx < -maxmove {
			mo.momx = -maxmove
		}
		if mo.momy > maxmove {
			mo.momy = maxmove
		} else if mo.momy < -maxmove {
			mo.momy = -maxmove
		}
		mut xmove := mo.momx
		mut ymove := mo.momy
		for {
			mut ptryx := Fixed(0)
			mut ptryy := Fixed(0)
			if xmove > maxmove / 2 || ymove > maxmove / 2 {
				ptryx = mo.x + xmove / 2
				ptryy = mo.y + ymove / 2
				xmove >>= 1
				ymove >>= 1
			} else {
				ptryx = mo.x + xmove
				ptryy = mo.y + ymove
				xmove = 0
				ymove = 0
			}
			if !p_try_move(mo, ptryx, ptryy) {
				// blocked move
				if player != nil {
					p_slide_move(mo) // try to slide along it
				} else if mo.flags & mf_missile != 0 {
					// explode a missile
					if ceilingline != nil && ceilingline.backsector != nil
						&& ceilingline.backsector.ceilingpic == skyflatnum {
						// Hack to prevent missiles exploding against the sky.
						p_remove_mobj(mo)
						return
					}
					p_explode_missile(mo)
				} else {
					mo.momx = 0
					mo.momy = 0
				}
			}
			if mo.removed || (xmove == 0 && ymove == 0) {
				break
			}
		}
		if mo.removed {
			return
		}
		// slow down
		if player != nil && player.cheats & int(Cheat.nomomentum) != 0 {
			// debug option for no sliding at all
			mo.momx = 0
			mo.momy = 0
			return
		}
		if mo.flags & (mf_missile | mf_skullfly) != 0 {
			return // no friction for missiles ever
		}
		if mo.z > mo.floorz {
			return // no friction when airborne
		}
		if mo.flags & mf_corpse != 0 {
			// do not stop sliding if halfway off a step with some momentum
			if mo.momx > frac_unit / 4 || mo.momx < -frac_unit / 4 || mo.momy > frac_unit / 4
				|| mo.momy < -frac_unit / 4 {
				if mo.floorz != mo.subsector.sector.floorheight {
					return
				}
			}
		}
		idle := player == nil || (player.cmd.forwardmove == 0 && player.cmd.sidemove == 0)
		if mo.momx > -stopspeed && mo.momx < stopspeed && mo.momy > -stopspeed
			&& mo.momy < stopspeed && idle {
			// if in a walking frame, stop moving
			if player != nil {
				run := p_state_index(player.mo.state) - int(StateNum.s_play_run1)
				if run >= 0 && run < 4 {
					p_set_mobj_state(player.mo, .s_play)
				}
			}
			mo.momx = 0
			mo.momy = 0
		} else {
			mo.momx = fixed_mul(mo.momx, friction)
			mo.momy = fixed_mul(mo.momy, friction)
		}
	}
}

// The index of a state in the state table.
pub fn p_state_index(st &State) int {
	if st == unsafe { nil } {
		return 0
	}
	return int((u64(voidptr(st)) - u64(voidptr(unsafe { &states[0] }))) / u64(sizeof(State)))
}

fn p_z_movement(mo &Mobj) {
	unsafe {
		// check for smooth step up
		if mo.player != nil && mo.z < mo.floorz {
			mo.player.viewheight -= mo.floorz - mo.z
			mo.player.deltaviewheight = (viewheight_fixed - mo.player.viewheight) >> 3
		}
		// adjust height
		mo.z += mo.momz
		if mo.flags & mf_float != 0 && mo.target != nil {
			// float down towards target if too close
			if mo.flags & mf_skullfly == 0 && mo.flags & mf_infloat == 0 {
				dist := p_approx_distance(mo.x - mo.target.x, mo.y - mo.target.y)
				delta := (mo.target.z + (mo.height >> 1)) - mo.z
				if delta < 0 && dist < -(delta * 3) {
					mo.z -= float_speed
				} else if delta > 0 && dist < delta * 3 {
					mo.z += float_speed
				}
			}
		}
		// clip movement
		if mo.z <= mo.floorz {
			// hit the floor
			if mo.flags & mf_skullfly != 0 {
				// the skull slammed into something
				mo.momz = -mo.momz
			}
			if mo.momz < 0 {
				if mo.player != nil && mo.momz < -gravity * 8 {
					// Squat down. Decrease viewheight for a moment after
					// hitting the ground (hard), and utter appropriate sound.
					mo.player.deltaviewheight = mo.momz >> 3
					p_sound(mo, .sfx_oof)
				}
				mo.momz = 0
			}
			mo.z = mo.floorz
			if mo.flags & mf_missile != 0 && mo.flags & mf_noclip == 0 {
				p_explode_missile(mo)
				return
			}
		} else if mo.flags & mf_nogravity == 0 {
			if mo.momz == 0 {
				mo.momz = -gravity * 2
			} else {
				mo.momz -= gravity
			}
		}
		if mo.z + mo.height > mo.ceilingz {
			// hit the ceiling
			if mo.momz > 0 {
				mo.momz = 0
			}
			mo.z = mo.ceilingz - mo.height
			if mo.flags & mf_skullfly != 0 {
				// the skull slammed into something
				mo.momz = -mo.momz
			}
			if mo.flags & mf_missile != 0 && mo.flags & mf_noclip == 0 {
				p_explode_missile(mo)
				return
			}
		}
	}
}

// Brings a dead monster back at its spawn point, as in nightmare skill.
fn p_nightmare_respawn(mobj &Mobj) {
	x := Fixed(int(mobj.spawnpoint.x) << frac_bits)
	y := Fixed(int(mobj.spawnpoint.y) << frac_bits)
	// something is occupying its position?
	if !p_check_position(mobj, x, y) {
		return // no respawn
	}
	// spawn a teleport fog at old spot because of removal of the body?
	mut fog := p_spawn_mobj(mobj.x, mobj.y, mobj.subsector.sector.floorheight, .mt_tfog)
	p_sound(fog, .sfx_telept)
	// spawn a teleport fog at the new spot
	ss := r_point_in_subsector(x, y)
	fog = p_spawn_mobj(x, y, ss.sector.floorheight, .mt_tfog)
	p_sound(fog, .sfx_telept)
	// spawn the new monster, inheriting attributes from the deceased one
	z := if mobj.info.flags & mf_spawnceiling != 0 { Fixed(onceilingz) } else { Fixed(onfloorz) }
	mut mo := p_spawn_mobj(x, y, z, mobj.typ)
	mo.spawnpoint = mobj.spawnpoint
	mo.angle = ang45 * u32(int(mobj.spawnpoint.angle) / 45)
	if int(mobj.spawnpoint.options) & mtf_ambush != 0 {
		mo.flags |= mf_ambush
	}
	mo.reactiontime = 18
	// remove the old monster
	p_remove_mobj(mobj)
}

pub fn p_mobj_thinker(mobj &Mobj) {
	// momentum movement
	if mobj.momx != 0 || mobj.momy != 0 || mobj.flags & mf_skullfly != 0 {
		p_xy_movement(mobj)
		if mobj.removed {
			return
		}
	}
	if mobj.z != mobj.floorz || mobj.momz != 0 {
		p_z_movement(mobj)
		if mobj.removed {
			return
		}
	}
	// cycle through states, calling action functions at transitions
	if mobj.tics != -1 {
		unsafe {
			mobj.tics--
		}
		// you can cycle through multiple states in a tic
		if mobj.tics == 0 {
			p_set_mobj_state(mobj, mobj.state.nextstate)
		}
		return
	}
	// check for nightmare respawn
	if mobj.flags & mf_countkill == 0 || !respawnmonsters {
		return
	}
	unsafe {
		mobj.movecount++
	}
	if mobj.movecount < 12 * ticrate || leveltime & 31 != 0 || p_random() > 4 {
		return
	}
	p_nightmare_respawn(mobj)
}

// Gives a player the kit a new life starts with, keeping the tallies.
pub fn p_player_reborn(mut p Player) {
	frags := p.frags.clone()
	killcount := p.killcount
	itemcount := p.itemcount
	secretcount := p.secretcount
	p = Player{}
	p.frags = frags
	p.killcount = killcount
	p.itemcount = itemcount
	p.secretcount = secretcount
	p.usedown = 1 // don't do anything immediately
	p.attackdown = 1
	p.playerstate = .live
	p.health = deh_initial_health
	p.readyweapon = .pistol
	p.pendingweapon = .pistol
	p.weaponowned[int(WeaponType.fist)] = 1
	p.weaponowned[int(WeaponType.pistol)] = 1
	p.ammo[int(AmmoType.clip)] = deh_initial_bullets
	for i in 0 .. int(AmmoType.numammo) {
		p.maxammo[i] = maxammo[i]
	}
}

// Called when a player is spawned on the level. Most of the player structure
// stays unchanged between levels.
pub fn p_spawn_player(mthing &MapThing) {
	num := int(mthing.typ) - 1
	if num < 0 || num >= maxplayers || !playeringame[num] {
		return // not playing
	}
	mut p := unsafe { &players[num] }
	if p.playerstate == .reborn {
		p_player_reborn(mut p)
	}
	x := Fixed(int(mthing.x) << frac_bits)
	y := Fixed(int(mthing.y) << frac_bits)
	mut mobj := p_spawn_mobj(x, y, onfloorz, .mt_player)
	// set color translations for player sprites
	if num > 0 {
		mobj.flags |= num << mf_transshift
	}
	mobj.angle = ang45 * u32(int(mthing.angle) / 45)
	mobj.player = p
	mobj.health = p.health
	p.mo = mobj
	p.playerstate = .live
	p.refire = 0
	p.message = ''
	p.damagecount = 0
	p.bonuscount = 0
	p.extralight = 0
	p.fixedcolormap = 0
	p.viewheight = viewheight_fixed
	p.viewz = mobj.z + p.viewheight
	// setup gun psprite
	p_setup_psprites(mut p)
	// give all cards in death match mode
	if deathmatch != 0 {
		for i in 0 .. p.cards.len {
			p.cards[i] = true
		}
	}
}

// The fields of a map thing are already in host byte order here.
pub fn p_spawn_map_thing(mthing &MapThing) {
	typ := int(mthing.typ)
	// count deathmatch start positions
	if typ == 11 {
		return
	}
	if typ <= 0 {
		return
	}
	// check for players specially
	if typ <= 4 {
		// save spots for respawning in network games
		for playerstarts.len < maxplayers {
			playerstarts << MapThing{}
		}
		playerstarts[typ - 1] = *mthing
		if deathmatch == 0 {
			p_spawn_player(mthing)
		}
		return
	}
	// check for apropriate skill level
	if !netgame && int(mthing.options) & 16 != 0 {
		return
	}
	bit := if gameskill == sk_baby {
		1
	} else if gameskill == sk_nightmare {
		4
	} else {
		1 << (gameskill - 1)
	}
	if int(mthing.options) & bit == 0 {
		return
	}
	// find which type to spawn
	mut found := -1
	for i in 0 .. mobjinfo.len {
		if mobjinfo[i].doomednum == typ {
			found = i
			break
		}
	}
	if found < 0 {
		return // unknown thing; the shareware map never has one
	}
	info := mobjinfo[found]
	// don't spawn keycards and players in deathmatch
	if deathmatch != 0 && info.flags & mf_notdmatch != 0 {
		return
	}
	// don't spawn any monsters if -nomonsters
	if nomonsters && (found == int(MobjType.mt_skull) || info.flags & mf_countkill != 0) {
		return
	}
	// spawn it
	x := Fixed(int(mthing.x) << frac_bits)
	y := Fixed(int(mthing.y) << frac_bits)
	z := if info.flags & mf_spawnceiling != 0 { Fixed(onceilingz) } else { Fixed(onfloorz) }
	mut mobj := p_spawn_mobj(x, y, z, unsafe { MobjType(found) })
	mobj.spawnpoint = *mthing
	if mobj.tics > 0 {
		mobj.tics = 1 + (p_random() % mobj.tics)
	}
	if mobj.flags & mf_countkill != 0 {
		totalkills++
	}
	if mobj.flags & mf_countitem != 0 {
		totalitems++
	}
	mobj.angle = ang45 * u32(int(mthing.angle) / 45)
	if int(mthing.options) & mtf_ambush != 0 {
		mobj.flags |= mf_ambush
	}
}

// A bullet puff where a shot hit a wall.
pub fn p_spawn_puff(x Fixed, y Fixed, az Fixed) {
	z := az + Fixed(p_sub_random() << 10)
	mut th := p_spawn_mobj(x, y, z, .mt_puff)
	th.momz = frac_unit
	th.tics -= p_random() & 3
	if th.tics < 1 {
		th.tics = 1
	}
	// don't make punches spark on the wall
	if attackrange == meleerange {
		p_set_mobj_state(th, .s_puff3)
	}
}

pub fn p_spawn_blood(x Fixed, y Fixed, az Fixed, damage int) {
	z := az + Fixed(p_sub_random() << 10)
	mut th := p_spawn_mobj(x, y, z, .mt_blood)
	th.momz = frac_unit * 2
	th.tics -= p_random() & 3
	if th.tics < 1 {
		th.tics = 1
	}
	if damage <= 12 && damage >= 9 {
		p_set_mobj_state(th, .s_blood2)
	} else if damage < 9 {
		p_set_mobj_state(th, .s_blood3)
	}
}

// Moves the missile forward a bit and possibly explodes it right there.
fn p_check_missile_spawn(th &Mobj) {
	unsafe {
		th.tics -= p_random() & 3
		if th.tics < 1 {
			th.tics = 1
		}
		// move a little forward so an angle can be computed if it
		// immediately explodes
		th.x += th.momx >> 1
		th.y += th.momy >> 1
		th.z += th.momz >> 1
	}
	if !p_try_move(th, th.x, th.y) {
		p_explode_missile(th)
	}
}

pub fn p_spawn_missile(source &Mobj, dest &Mobj, typ MobjType) &Mobj {
	mut th := p_spawn_mobj(source.x, source.y, source.z + 4 * 8 * frac_unit, typ)
	p_sound(th, th.info.seesound)
	th.target = unsafe { source } // where it came from
	mut an := r_point_to_angle2(source.x, source.y, dest.x, dest.y)
	// fuzzy player
	if dest.flags & mf_shadow != 0 {
		an += u32(p_sub_random() << 20)
	}
	th.angle = an
	fine := an >> angletofineshift
	th.momx = fixed_mul(Fixed(th.info.speed), finecosine[fine])
	th.momy = fixed_mul(Fixed(th.info.speed), finesine[fine])
	mut dist := int(p_approx_distance(dest.x - source.x, dest.y - source.y)) / th.info.speed
	if dist < 1 {
		dist = 1
	}
	th.momz = (dest.z - source.z) / dist
	p_check_missile_spawn(th)
	return th
}

// Tries to aim at a nearby monster.
pub fn p_spawn_player_missile(source &Mobj, typ MobjType) {
	// see which target is to be aimed at
	mut an := source.angle
	mut slope := p_aim_line_attack(source, an, 16 * 64 * frac_unit)
	if linetarget == unsafe { nil } {
		an += u32(1 << 26)
		slope = p_aim_line_attack(source, an, 16 * 64 * frac_unit)
		if linetarget == unsafe { nil } {
			an -= u32(2 << 26)
			slope = p_aim_line_attack(source, an, 16 * 64 * frac_unit)
		}
		if linetarget == unsafe { nil } {
			an = source.angle
			slope = 0
		}
	}
	mut th := p_spawn_mobj(source.x, source.y, source.z + 4 * 8 * frac_unit, typ)
	p_sound(th, th.info.seesound)
	th.target = unsafe { source }
	th.angle = an
	th.momx = fixed_mul(Fixed(th.info.speed), finecosine[an >> angletofineshift])
	th.momy = fixed_mul(Fixed(th.info.speed), finesine[an >> angletofineshift])
	th.momz = fixed_mul(Fixed(th.info.speed), slope)
	p_check_missile_spawn(th)
}
