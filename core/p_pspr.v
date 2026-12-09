@[has_globals]
module core

// Weapon sprite animation, weapon objects. Action functions for weapons.

pub const lowerspeed = frac_unit * 6
pub const raisespeed = frac_unit * 6
pub const weaponbottom = 128 * frac_unit
pub const weapontop = 32 * frac_unit
const bfgcells = 40
pub const bt_attack = 1
pub const bt_use = 2
pub const bt_change = 4
pub const bt_weaponmask = 8 + 16 + 32
pub const bt_weaponshift = 3

// Overlay psprites are scaled shapes drawn directly on the view screen;
// coordinates are given for a 320x200 view screen.
pub enum PsprNum {
	weapon
	flash
}

pub struct PspDef {
pub mut:
	state &State = unsafe { nil } // a nil state means not active
	tics  int
	sx    Fixed
	sy    Fixed
}

__global bulletslope = Fixed(0)

pub fn p_set_psprite(mut player Player, position PsprNum, first StateNum) {
	mut stnum := first
	pos := int(position)
	for {
		if stnum == .s_null {
			// object removed itself
			player.psprites[pos].state = unsafe { nil }
			break
		}
		st := unsafe { &states[int(stnum)] }
		player.psprites[pos].state = st
		player.psprites[pos].tics = st.tics // could be 0
		if st.misc1 != 0 {
			// coordinate set
			player.psprites[pos].sx = Fixed(st.misc1 << frac_bits)
			player.psprites[pos].sy = Fixed(st.misc2 << frac_bits)
		}
		// Call action routine. Modified handling.
		if st.action != .no_action {
			p_weapon_action(st.action, mut player, pos)
			if player.psprites[pos].state == unsafe { nil } {
				break
			}
		}
		stnum = player.psprites[pos].state.nextstate
		if player.psprites[pos].tics != 0 {
			break
		}
	}
	// an initial state of 0 could cycle through
}

// Starts bringing the pending weapon up from the bottom of the screen.
fn p_bring_up_weapon(mut player Player) {
	if player.pendingweapon == .nochange {
		player.pendingweapon = player.readyweapon
	}
	if player.pendingweapon == .chainsaw {
		p_sound(player.mo, .sfx_sawup)
	}
	newstate := weaponinfo[int(player.pendingweapon)].upstate
	player.pendingweapon = .nochange
	player.psprites[int(PsprNum.weapon)].sy = weaponbottom
	p_set_psprite(mut player, .weapon, newstate)
}

// Returns true if there is enough ammo to shoot. If not, selects the next
// weapon to use.
fn p_check_ammo(mut player Player) bool {
	ammo := weaponinfo[int(player.readyweapon)].ammo
	// Minimal amount for one shot varies.
	count := if player.readyweapon == .bfg {
		bfgcells
	} else if player.readyweapon == .supershotgun {
		2 // Double barrel.
	} else {
		1 // Regular.
	}
	// Some do not need ammunition anyway.
	// Return if current ammunition sufficient.
	if ammo == .noammo || player.ammo[int(ammo)] >= count {
		return true
	}
	// Out of ammo, pick a weapon to change to. Preferences are set here.
	owned := fn [player] (w WeaponType) bool {
		return player.weaponowned[int(w)] != 0
	}
	has := fn [player] (a AmmoType) int {
		return player.ammo[int(a)]
	}
	if owned(.plasma) && has(.cell) != 0 && gamemode != .shareware {
		player.pendingweapon = .plasma
	} else if owned(.supershotgun) && has(.shell) > 2 && gamemode == .commercial {
		player.pendingweapon = .supershotgun
	} else if owned(.chaingun) && has(.clip) != 0 {
		player.pendingweapon = .chaingun
	} else if owned(.shotgun) && has(.shell) != 0 {
		player.pendingweapon = .shotgun
	} else if has(.clip) != 0 {
		player.pendingweapon = .pistol
	} else if owned(.chainsaw) {
		player.pendingweapon = .chainsaw
	} else if owned(.missile) && has(.misl) != 0 {
		player.pendingweapon = .missile
	} else if owned(.bfg) && has(.cell) > 40 && gamemode != .shareware {
		player.pendingweapon = .bfg
	} else {
		// If everything fails.
		player.pendingweapon = .fist
	}
	// Now set appropriate weapon overlay.
	p_set_psprite(mut player, .weapon, weaponinfo[int(player.readyweapon)].downstate)
	return false
}

fn p_fire_weapon(mut player Player) {
	if !p_check_ammo(mut player) {
		return
	}
	p_set_mobj_state(player.mo, .s_play_atk1)
	p_set_psprite(mut player, .weapon, weaponinfo[int(player.readyweapon)].atkstate)
	p_noise_alert(player.mo, player.mo)
}

// Player died, so put the weapon away.
pub fn p_drop_weapon(player &Player) {
	mut p := unsafe { player }
	p_set_psprite(mut p, .weapon, weaponinfo[int(p.readyweapon)].downstate)
}

// The player can fire the weapon or change to another weapon at this time.
// Follows after getting weapon up, or after previous attack/fire sequence.
fn a_weapon_ready(mut player Player, pos int) {
	// get out of attack state
	if p_mobj_in_state(player.mo, .s_play_atk1) || p_mobj_in_state(player.mo, .s_play_atk2) {
		p_set_mobj_state(player.mo, .s_play)
	}
	if player.readyweapon == .chainsaw
		&& voidptr(player.psprites[pos].state) == unsafe { voidptr(&states[int(StateNum.s_saw)]) } {
		p_sound(player.mo, .sfx_sawidl)
	}
	// check for change: if player is dead, put the weapon away
	if player.pendingweapon != .nochange || player.health == 0 {
		// change weapon (pending weapon should already be validated)
		p_set_psprite(mut player, .weapon, weaponinfo[int(player.readyweapon)].downstate)
		return
	}
	// check for fire: the missile launcher and bfg do not auto fire
	if int(player.cmd.buttons) & bt_attack != 0 {
		if player.attackdown == 0 || (player.readyweapon != .missile && player.readyweapon != .bfg) {
			player.attackdown = 1
			p_fire_weapon(mut player)
			return
		}
	} else {
		player.attackdown = 0
	}
	// bob the weapon based on movement speed
	mut angle := (128 * leveltime) & fine_mask
	player.psprites[pos].sx = frac_unit + fixed_mul(player.bob, finecosine[angle])
	angle &= fine_angles / 2 - 1
	player.psprites[pos].sy = weapontop + fixed_mul(player.bob, finesine[angle])
}

// The player can re-fire the weapon without lowering it entirely.
fn a_refire(mut player Player) {
	// check for fire (if a weaponchange is pending, let it go through instead)
	if int(player.cmd.buttons) & bt_attack != 0 && player.pendingweapon == .nochange
		&& player.health != 0 {
		player.refire++
		p_fire_weapon(mut player)
	} else {
		player.refire = 0
		p_check_ammo(mut player)
	}
}

// Lowers current weapon, and changes weapon at bottom.
fn a_lower(mut player Player, pos int) {
	player.psprites[pos].sy += lowerspeed
	// Is already down.
	if player.psprites[pos].sy < weaponbottom {
		return
	}
	// Player is dead.
	if player.playerstate == .dead {
		player.psprites[pos].sy = weaponbottom
		// don't bring weapon back up
		return
	}
	// The old weapon has been lowered off the screen, so change the weapon
	// and start raising it
	if player.health == 0 {
		// Player is dead, so keep the weapon off screen.
		p_set_psprite(mut player, .weapon, .s_null)
		return
	}
	player.readyweapon = player.pendingweapon
	p_bring_up_weapon(mut player)
}

fn a_raise(mut player Player, pos int) {
	player.psprites[pos].sy -= raisespeed
	if player.psprites[pos].sy > weapontop {
		return
	}
	player.psprites[pos].sy = weapontop
	// The weapon has been raised all the way, so change to the ready state.
	p_set_psprite(mut player, .weapon, weaponinfo[int(player.readyweapon)].readystate)
}

fn a_gun_flash(mut player Player) {
	p_set_mobj_state(player.mo, .s_play_atk2)
	p_set_psprite(mut player, .flash, weaponinfo[int(player.readyweapon)].flashstate)
}

fn a_punch(mut player Player) {
	mut damage := (p_random() % 10 + 1) << 1
	if player.powers[int(PowerType.strength)] != 0 {
		damage *= 10
	}
	mut mo := player.mo
	angle := mo.angle + u32(p_sub_random() << 18)
	slope := p_aim_line_attack(mo, angle, meleerange)
	p_line_attack(mo, angle, meleerange, slope, damage)
	// turn to face target
	if linetarget != unsafe { nil } {
		p_sound(mo, .sfx_punch)
		mo.angle = r_point_to_angle2(mo.x, mo.y, linetarget.x, linetarget.y)
	}
}

fn a_saw(mut player Player) {
	damage := 2 * (p_random() % 10 + 1)
	mut mo := player.mo
	mut angle := mo.angle + u32(p_sub_random() << 18)
	// use meleerange + 1 so the puff doesn't skip the flash
	slope := p_aim_line_attack(mo, angle, meleerange + 1)
	p_line_attack(mo, angle, meleerange + 1, slope, damage)
	if linetarget == unsafe { nil } {
		p_sound(mo, .sfx_sawful)
		return
	}
	p_sound(mo, .sfx_sawhit)
	// turn to face target
	angle = r_point_to_angle2(mo.x, mo.y, linetarget.x, linetarget.y)
	if angle - mo.angle > ang180 {
		// Unsigned, as in Doom, where -ANG90/20 wraps to just under 2^32.
		if angle - mo.angle < u32(0) - ang90 / 20 {
			mo.angle = angle + ang90 / 21
		} else {
			mo.angle -= ang90 / 20
		}
	} else {
		if angle - mo.angle > ang90 / 20 {
			mo.angle = angle - ang90 / 21
		} else {
			mo.angle += ang90 / 20
		}
	}
	mo.flags |= mf_justattacked
}

fn p_use_ammo(mut player Player, amount int) {
	kind := int(weaponinfo[int(player.readyweapon)].ammo)
	if kind >= 0 && kind < numammo {
		player.ammo[kind] -= amount
		if player.ammo[kind] < 0 {
			player.ammo[kind] = 0
		}
	}
}

// Sets a slope so a near miss is at aproximately the height of the intended
// target.
fn p_bullet_slope(mo &Mobj) {
	// see which target is to be aimed at
	mut an := mo.angle
	bulletslope = p_aim_line_attack(mo, an, 16 * 64 * frac_unit)
	if linetarget == unsafe { nil } {
		an += u32(1 << 26)
		bulletslope = p_aim_line_attack(mo, an, 16 * 64 * frac_unit)
		if linetarget == unsafe { nil } {
			an -= u32(2 << 26)
			bulletslope = p_aim_line_attack(mo, an, 16 * 64 * frac_unit)
		}
	}
}

fn p_gun_shot(mo &Mobj, accurate bool) {
	damage := 5 * (p_random() % 3 + 1)
	mut angle := mo.angle
	if !accurate {
		angle += u32(p_sub_random() << 18)
	}
	p_line_attack(mo, angle, missilerange, bulletslope, damage)
}

fn a_fire_pistol(mut player Player) {
	p_sound(player.mo, .sfx_pistol)
	p_set_mobj_state(player.mo, .s_play_atk2)
	p_use_ammo(mut player, 1)
	p_set_psprite(mut player, .flash, weaponinfo[int(player.readyweapon)].flashstate)
	p_bullet_slope(player.mo)
	p_gun_shot(player.mo, player.refire == 0)
}

fn a_fire_shotgun(mut player Player) {
	p_sound(player.mo, .sfx_shotgn)
	p_set_mobj_state(player.mo, .s_play_atk2)
	p_use_ammo(mut player, 1)
	p_set_psprite(mut player, .flash, weaponinfo[int(player.readyweapon)].flashstate)
	p_bullet_slope(player.mo)
	for _ in 0 .. 7 {
		p_gun_shot(player.mo, false)
	}
}

fn a_fire_shotgun2(mut player Player) {
	p_sound(player.mo, .sfx_dshtgn)
	p_set_mobj_state(player.mo, .s_play_atk2)
	p_use_ammo(mut player, 2)
	p_set_psprite(mut player, .flash, weaponinfo[int(player.readyweapon)].flashstate)
	p_bullet_slope(player.mo)
	for _ in 0 .. 20 {
		damage := 5 * (p_random() % 3 + 1)
		angle := player.mo.angle + u32(p_sub_random() << angletofineshift)
		p_line_attack(player.mo, angle, missilerange, bulletslope + Fixed(p_sub_random() << 5),
			damage)
	}
}

fn a_fire_cgun(mut player Player, pos int) {
	p_sound(player.mo, .sfx_pistol)
	kind := int(weaponinfo[int(player.readyweapon)].ammo)
	if player.ammo[kind] == 0 {
		return
	}
	p_set_mobj_state(player.mo, .s_play_atk2)
	p_use_ammo(mut player, 1)
	// the flash follows which of the two firing frames is showing
	offset := p_state_index(player.psprites[pos].state) - int(StateNum.s_chain1)
	flash := int(weaponinfo[int(player.readyweapon)].flashstate) + offset
	p_set_psprite(mut player, .flash, unsafe { StateNum(flash) })
	p_bullet_slope(player.mo)
	p_gun_shot(player.mo, player.refire == 0)
}

fn a_fire_plasma(mut player Player) {
	p_use_ammo(mut player, 1)
	flash := int(weaponinfo[int(player.readyweapon)].flashstate) + (p_random() & 1)
	p_set_psprite(mut player, .flash, unsafe { StateNum(flash) })
	p_spawn_player_missile(player.mo, .mt_plasma)
}

// Spawn a BFG explosion on every monster in view.
pub fn a_bfg_spray(mo &Mobj) {
	if mo.target == unsafe { nil } {
		return
	}
	// offset angles from its attack angle
	for i in 0 .. 40 {
		an := mo.angle - ang90 / 2 + ang90 / 40 * u32(i)
		// mo.target is the originator (player) of the missile
		p_aim_line_attack(mo.target, an, 16 * 64 * frac_unit)
		if linetarget == unsafe { nil } {
			continue
		}
		p_spawn_mobj(linetarget.x, linetarget.y, linetarget.z + (linetarget.height >> 2),
			.mt_extrabfg)
		mut damage := 0
		for _ in 0 .. 15 {
			damage += (p_random() & 7) + 1
		}
		p_damage_mobj(linetarget, mo.target, mo.target, damage)
	}
}

// Runs the action of a state a weapon sprite has just entered.
fn p_weapon_action(action Action, mut player Player, pos int) {
	match action {
		.a_light0 { player.extralight = 0 }
		.a_light1 { player.extralight = 1 }
		.a_light2 { player.extralight = 2 }
		.a_weaponready { a_weapon_ready(mut player, pos) }
		.a_lower { a_lower(mut player, pos) }
		.a_raise { a_raise(mut player, pos) }
		.a_punch { a_punch(mut player) }
		.a_refire { a_refire(mut player) }
		.a_firepistol { a_fire_pistol(mut player) }
		.a_fireshotgun { a_fire_shotgun(mut player) }
		.a_fireshotgun2 { a_fire_shotgun2(mut player) }
		.a_checkreload { p_check_ammo(mut player) }
		.a_openshotgun2 { p_sound(player.mo, .sfx_dbopn) }
		.a_loadshotgun2 { p_sound(player.mo, .sfx_dbload) }
		.a_closeshotgun2 {
			p_sound(player.mo, .sfx_dbcls)
			a_refire(mut player)
		}
		.a_firecgun { a_fire_cgun(mut player, pos) }
		.a_gunflash { a_gun_flash(mut player) }
		.a_firemissile {
			p_use_ammo(mut player, 1)
			p_spawn_player_missile(player.mo, .mt_rocket)
		}
		.a_saw { a_saw(mut player) }
		.a_fireplasma { a_fire_plasma(mut player) }
		.a_bfgsound { p_sound(player.mo, .sfx_bfg) }
		.a_firebfg {
			p_use_ammo(mut player, bfgcells)
			p_spawn_player_missile(player.mo, .mt_bfg)
		}
		else {}
	}
}

// Called at start of level for each player.
pub fn p_setup_psprites(mut player Player) {
	// remove all psprites
	for i in 0 .. numpsprites {
		player.psprites[i].state = unsafe { nil }
	}
	// spawn the gun
	player.pendingweapon = player.readyweapon
	p_bring_up_weapon(mut player)
}

// Called every tic by player thinking routine.
pub fn p_move_psprites(mut player Player) {
	for i in 0 .. numpsprites {
		// a nil state means not active
		if player.psprites[i].state == unsafe { nil } {
			continue
		}
		// drop tic count and possibly change state; a -1 tic count never
		// changes
		if player.psprites[i].tics != -1 {
			player.psprites[i].tics--
			if player.psprites[i].tics == 0 {
				next := player.psprites[i].state.nextstate
				p_set_psprite(mut player, unsafe { PsprNum(i) }, next)
			}
		}
	}
	player.psprites[int(PsprNum.flash)].sx = player.psprites[int(PsprNum.weapon)].sx
	player.psprites[int(PsprNum.flash)].sy = player.psprites[int(PsprNum.weapon)].sy
}
