module core

// Handling interactions (i.e., collisions): picking things up, taking damage
// and dying.

const bonusadd = 6

// A weapon is found with two clip loads, a big item has five clip loads.
pub const maxammo = [200, 50, 300, 50]
pub const clipammo = [10, 4, 20, 1]

// num is the number of clip loads, not the individual count (0 = 1/2 clip).
// Returns false if the ammo can't be picked up at all.
fn p_give_ammo(mut player Player, ammo AmmoType, clips int) bool {
	if ammo == .noammo {
		return false
	}
	kind := int(ammo)
	if kind < 0 || kind >= numammo || player.ammo[kind] == player.maxammo[kind] {
		return false
	}
	mut num := if clips != 0 { clips * clipammo[kind] } else { clipammo[kind] / 2 }
	if gameskill == sk_baby || gameskill == sk_nightmare {
		// give double ammo in trainer mode, you'll need in nightmare
		num <<= 1
	}
	oldammo := player.ammo[kind]
	player.ammo[kind] += num
	if player.ammo[kind] > player.maxammo[kind] {
		player.ammo[kind] = player.maxammo[kind]
	}
	// If non zero ammo, don't change up weapons, player was lower on purpose.
	if oldammo != 0 {
		return true
	}
	// We were down to zero, so select a new weapon. Preferences are not user
	// selectable.
	match ammo {
		.clip {
			if player.readyweapon == .fist {
				player.pendingweapon = if player.weaponowned[int(WeaponType.chaingun)] != 0 {
					WeaponType.chaingun
				} else {
					WeaponType.pistol
				}
			}
		}
		.shell {
			if player.readyweapon in [.fist, .pistol] && player.weaponowned[int(WeaponType.shotgun)] != 0 {
				player.pendingweapon = .shotgun
			}
		}
		.cell {
			if player.readyweapon in [.fist, .pistol] && player.weaponowned[int(WeaponType.plasma)] != 0 {
				player.pendingweapon = .plasma
			}
		}
		.misl {
			if player.readyweapon == .fist && player.weaponowned[int(WeaponType.missile)] != 0 {
				player.pendingweapon = .missile
			}
		}
		else {}
	}
	return true
}

// The weapon name may have a mf_dropped flag ored in.
fn p_give_weapon(mut player Player, weapon WeaponType, dropped bool) bool {
	w := int(weapon)
	if netgame && deathmatch != 2 && !dropped {
		// leave placed weapons forever on net games
		if player.weaponowned[w] != 0 {
			return false
		}
		player.bonuscount += bonusadd
		player.weaponowned[w] = 1
		p_give_ammo(mut player, weaponinfo[w].ammo, if deathmatch != 0 { 5 } else { 2 })
		player.pendingweapon = weapon
		p_sound(player.mo, .sfx_wpnup)
		return false
	}
	mut gaveammo := false
	if weaponinfo[w].ammo != .noammo {
		// give one clip with a dropped weapon, two clips with a found weapon
		gaveammo = p_give_ammo(mut player, weaponinfo[w].ammo, if dropped { 1 } else { 2 })
	}
	mut gaveweapon := false
	if player.weaponowned[w] == 0 {
		gaveweapon = true
		player.weaponowned[w] = 1
		player.pendingweapon = weapon
	}
	return gaveweapon || gaveammo
}

// Returns false if the body isn't needed at all.
fn p_give_body(mut player Player, num int) bool {
	if player.health >= maxhealth {
		return false
	}
	player.health += num
	if player.health > maxhealth {
		player.health = maxhealth
	}
	player.mo.health = player.health
	return true
}

// Returns false if the armor is worse than the current armor.
fn p_give_armor(mut player Player, armortype int) bool {
	hits := armortype * 100
	if player.armorpoints >= hits {
		return false // don't pick up
	}
	player.armortype = armortype
	player.armorpoints = hits
	return true
}

fn p_give_card(mut player Player, card Card) {
	if player.cards[int(card)] {
		return
	}
	player.bonuscount = bonusadd
	player.cards[int(card)] = true
}

pub fn p_give_power(mut player Player, power PowerType) bool {
	p := int(power)
	match power {
		.invulnerability {
			player.powers[p] = invulntics
			return true
		}
		.invisibility {
			player.powers[p] = invistics
			player.mo.flags |= mf_shadow
			return true
		}
		.infrared {
			player.powers[p] = infratics
			return true
		}
		.ironfeet {
			player.powers[p] = irontics
			return true
		}
		.strength {
			p_give_body(mut player, 100)
			player.powers[p] = 1
			return true
		}
		else {}
	}
	if player.powers[p] != 0 {
		return false // already got it
	}
	player.powers[p] = 1
	return true
}

fn p_pick_up_key(mut player Player, card Card, message string) {
	if !player.cards[int(card)] {
		player.message = message
	}
	p_give_card(mut player, card)
}

pub fn p_touch_special_thing(special &Mobj, toucher &Mobj) {
	delta := special.z - toucher.z
	if delta > toucher.height || delta < -8 * frac_unit {
		// out of reach
		return
	}
	// Dead thing touching. Can happen with a sliding player corpse.
	if toucher.health <= 0 || toucher.player == unsafe { nil } {
		return
	}
	mut player := toucher.player
	mut sound := Sfx.sfx_itemup
	dropped := special.flags & mf_dropped != 0

	// Identify by sprite.
	match special.sprite {
		// armor
		.spr_arm1 {
			if !p_give_armor(mut player, 1) {
				return
			}
			player.message = 'Picked up the armor.'
		}
		.spr_arm2 {
			if !p_give_armor(mut player, 2) {
				return
			}
			player.message = 'Picked up the MegaArmor!'
		}
		// bonus items
		.spr_bon1 {
			player.health++ // can go over 100%
			if player.health > 200 {
				player.health = 200
			}
			player.mo.health = player.health
			player.message = 'Picked up a health bonus.'
		}
		.spr_bon2 {
			player.armorpoints++ // can go over 100%
			if player.armorpoints > 200 {
				player.armorpoints = 200
			}
			if player.armortype == 0 {
				player.armortype = 1
			}
			player.message = 'Picked up an armor bonus.'
		}
		.spr_soul {
			player.health += 100
			if player.health > 200 {
				player.health = 200
			}
			player.mo.health = player.health
			player.message = 'Supercharge!'
			sound = .sfx_getpow
		}
		.spr_mega {
			if gamemode != .commercial {
				return
			}
			player.health = 200
			player.mo.health = player.health
			p_give_armor(mut player, 2)
			player.message = 'MegaSphere!'
			sound = .sfx_getpow
		}
		// cards: leave cards for everyone
		.spr_bkey {
			p_pick_up_key(mut player, .bluecard, 'Picked up a blue keycard.')
			if netgame {
				return
			}
		}
		.spr_ykey {
			p_pick_up_key(mut player, .yellowcard, 'Picked up a yellow keycard.')
			if netgame {
				return
			}
		}
		.spr_rkey {
			p_pick_up_key(mut player, .redcard, 'Picked up a red keycard.')
			if netgame {
				return
			}
		}
		.spr_bsku {
			p_pick_up_key(mut player, .blueskull, 'Picked up a blue skull key.')
			if netgame {
				return
			}
		}
		.spr_ysku {
			p_pick_up_key(mut player, .yellowskull, 'Picked up a yellow skull key.')
			if netgame {
				return
			}
		}
		.spr_rsku {
			p_pick_up_key(mut player, .redskull, 'Picked up a red skull key.')
			if netgame {
				return
			}
		}
		// medikits, heals
		.spr_stim {
			if !p_give_body(mut player, 10) {
				return
			}
			player.message = 'Picked up a stimpack.'
		}
		.spr_medi {
			needed := player.health < 25
			if !p_give_body(mut player, 25) {
				return
			}
			player.message = if needed {
				'Picked up a medikit that you REALLY need!'
			} else {
				'Picked up a medikit.'
			}
		}
		// power ups
		.spr_pinv {
			if !p_give_power(mut player, .invulnerability) {
				return
			}
			player.message = 'Invulnerability!'
			sound = .sfx_getpow
		}
		.spr_pstr {
			if !p_give_power(mut player, .strength) {
				return
			}
			player.message = 'Berserk!'
			if player.readyweapon != .fist {
				player.pendingweapon = .fist
			}
			sound = .sfx_getpow
		}
		.spr_pins {
			if !p_give_power(mut player, .invisibility) {
				return
			}
			player.message = 'Partial Invisibility'
			sound = .sfx_getpow
		}
		.spr_suit {
			if !p_give_power(mut player, .ironfeet) {
				return
			}
			player.message = 'Radiation Shielding Suit'
			sound = .sfx_getpow
		}
		.spr_pmap {
			if !p_give_power(mut player, .allmap) {
				return
			}
			player.message = 'Computer Area Map'
			sound = .sfx_getpow
		}
		.spr_pvis {
			if !p_give_power(mut player, .infrared) {
				return
			}
			player.message = 'Light Amplification Visor'
			sound = .sfx_getpow
		}
		// ammo
		.spr_clip {
			if !p_give_ammo(mut player, .clip, if dropped { 0 } else { 1 }) {
				return
			}
			player.message = 'Picked up a clip.'
		}
		.spr_ammo {
			if !p_give_ammo(mut player, .clip, 5) {
				return
			}
			player.message = 'Picked up a box of bullets.'
		}
		.spr_rock {
			if !p_give_ammo(mut player, .misl, 1) {
				return
			}
			player.message = 'Picked up a rocket.'
		}
		.spr_brok {
			if !p_give_ammo(mut player, .misl, 5) {
				return
			}
			player.message = 'Picked up a box of rockets.'
		}
		.spr_cell {
			if !p_give_ammo(mut player, .cell, 1) {
				return
			}
			player.message = 'Picked up an energy cell.'
		}
		.spr_celp {
			if !p_give_ammo(mut player, .cell, 5) {
				return
			}
			player.message = 'Picked up an energy cell pack.'
		}
		.spr_shel {
			if !p_give_ammo(mut player, .shell, 1) {
				return
			}
			player.message = 'Picked up 4 shotgun shells.'
		}
		.spr_sbox {
			if !p_give_ammo(mut player, .shell, 5) {
				return
			}
			player.message = 'Picked up a box of shotgun shells.'
		}
		.spr_bpak {
			if !player.backpack {
				for i in 0 .. numammo {
					player.maxammo[i] *= 2
				}
				player.backpack = true
			}
			for i in 0 .. numammo {
				p_give_ammo(mut player, unsafe { AmmoType(i) }, 1)
			}
			player.message = 'Picked up a backpack full of ammo!'
		}
		// weapons
		.spr_bfug {
			if !p_give_weapon(mut player, .bfg, false) {
				return
			}
			player.message = 'You got the BFG9000!  Oh, yes.'
			sound = .sfx_wpnup
		}
		.spr_mgun {
			if !p_give_weapon(mut player, .chaingun, dropped) {
				return
			}
			player.message = 'You got the chaingun!'
			sound = .sfx_wpnup
		}
		.spr_csaw {
			if !p_give_weapon(mut player, .chainsaw, false) {
				return
			}
			player.message = 'A chainsaw!  Find some meat!'
			sound = .sfx_wpnup
		}
		.spr_laun {
			if !p_give_weapon(mut player, .missile, false) {
				return
			}
			player.message = 'You got the rocket launcher!'
			sound = .sfx_wpnup
		}
		.spr_plas {
			if !p_give_weapon(mut player, .plasma, false) {
				return
			}
			player.message = 'You got the plasma gun!'
			sound = .sfx_wpnup
		}
		.spr_shot {
			if !p_give_weapon(mut player, .shotgun, dropped) {
				return
			}
			player.message = 'You got the shotgun!'
			sound = .sfx_wpnup
		}
		.spr_sgn2 {
			if !p_give_weapon(mut player, .supershotgun, dropped) {
				return
			}
			player.message = 'You got the super shotgun!'
			sound = .sfx_wpnup
		}
		else {
			return // not something that can be picked up
		}
	}
	if special.flags & mf_countitem != 0 {
		player.itemcount++
	}
	p_remove_mobj(special)
	player.bonuscount += bonusadd
	if voidptr(player) == unsafe { voidptr(&players[consoleplayer]) } {
		s_start_sound(unsafe { nil }, int(sound))
	}
}

fn p_kill_mobj(source &Mobj, target &Mobj) {
	unsafe {
		target.flags &= ~(mf_shootable | mf_float | mf_skullfly)
		if target.typ != .mt_skull {
			target.flags &= ~mf_nogravity
		}
		target.flags |= mf_corpse | mf_dropoff
		target.height >>= 2

		if source != nil && source.player != nil {
			// count for intermission
			if target.flags & mf_countkill != 0 {
				source.player.killcount++
			}
		} else if !netgame && target.flags & mf_countkill != 0 {
			// count all monster deaths, even those caused by other monsters
			players[0].killcount++
		}
		if target.player != nil {
			target.flags &= ~mf_solid
			target.player.playerstate = .dead
			p_drop_weapon(target.player)
			if voidptr(target.player) == voidptr(&players[consoleplayer]) && automapactive {
				// don't die in auto map, switch view prior to dying
				am_stop()
			}
		}
	}
	if target.health < -target.info.spawnhealth && target.info.xdeathstate != .s_null {
		p_set_mobj_state(target, target.info.xdeathstate)
	} else {
		p_set_mobj_state(target, target.info.deathstate)
	}
	if target.removed {
		return
	}
	unsafe {
		target.tics -= p_random() & 3
		if target.tics < 1 {
			target.tics = 1
		}
	}
	// Drop stuff. This determines the kind of object spawned during the
	// death frame of a thing.
	item := match target.typ {
		.mt_wolfss, .mt_possessed { MobjType.mt_clip }
		.mt_shotguy { MobjType.mt_shotgun }
		.mt_chainguy { MobjType.mt_chaingun }
		else { return }
	}
	mut mo := p_spawn_mobj(target.x, target.y, onfloorz, item)
	mo.flags |= mf_dropped // special versions of items
}

// Damages both enemies and players. "inflictor" is the thing that caused the
// damage: a creature or missile, can be nil (slime, etc). "source" is the
// thing to target after taking damage: a creature or nil. Source and
// inflictor are the same for melee attacks. Source can be nil for slime,
// barrel explosions and other environmental stuff.
pub fn p_damage_mobj(target &Mobj, inflictor &Mobj, source &Mobj, hurt int) {
	mut damage := hurt
	if target.flags & mf_shootable == 0 {
		return // shouldn't happen...
	}
	if target.health <= 0 {
		return
	}
	unsafe {
		if target.flags & mf_skullfly != 0 {
			target.momx = 0
			target.momy = 0
			target.momz = 0
		}
		mut player := target.player
		if player != nil && gameskill == sk_baby {
			damage >>= 1 // take half damage in trainer mode
		}
		// Some close combat weapons should not inflict thrust and push the
		// victim out of reach, thus kick away unless using the chainsaw.
		sawing := source != nil && source.player != nil && source.player.readyweapon == .chainsaw
		if inflictor != nil && target.flags & mf_noclip == 0 && !sawing {
			mut ang := r_point_to_angle2(inflictor.x, inflictor.y, target.x, target.y)
			mut thrust := Fixed(i32(damage) * i32(frac_unit >> 3) * i32(100) / i32(target.info.mass))
			// make fall forwards sometimes
			if damage < 40 && damage > target.health && target.z - inflictor.z > 64 * frac_unit
				&& p_random() & 1 != 0 {
				ang += ang180
				thrust *= 4
			}
			ang >>= angletofineshift
			target.momx += fixed_mul(thrust, finecosine[ang])
			target.momy += fixed_mul(thrust, finesine[ang])
		}
		// player specific
		if player != nil {
			// end of game hell hack
			if target.subsector.sector.special == 11 && damage >= target.health {
				damage = target.health - 1
			}
			// Below certain threshold, ignore damage in GOD mode, or with
			// INVUL power.
			if damage < 1000 && (player.cheats & int(Cheat.godmode) != 0
				|| player.powers[int(PowerType.invulnerability)] != 0) {
				return
			}
			if player.armortype != 0 {
				mut saved := if player.armortype == 1 { damage / 3 } else { damage / 2 }
				if player.armorpoints <= saved {
					// armor is used up
					saved = player.armorpoints
					player.armortype = 0
				}
				player.armorpoints -= saved
				damage -= saved
			}
			player.health -= damage // mirror mobj health here for Dave
			if player.health < 0 {
				player.health = 0
			}
			player.attacker = source
			player.damagecount += damage // add damage after armor / invuln
			if player.damagecount > 100 {
				player.damagecount = 100 // teleport stomp does 10k points...
			}
		}
		// do the damage
		target.health -= damage
		if target.health <= 0 {
			p_kill_mobj(source, target)
			return
		}
		if p_random() < target.info.painchance && target.flags & mf_skullfly == 0 {
			target.flags |= mf_justhit // fight back!
			p_set_mobj_state(target, target.info.painstate)
		}
		target.reactiontime = 0 // we're awake now...
		if (target.threshold == 0 || target.typ == .mt_vile) && source != nil && source != target
			&& source.typ != .mt_vile {
			// if not intent on another player, chase after this one
			target.target = source
			target.threshold = basethreshold
			if p_mobj_in_state(target, target.info.spawnstate) && target.info.seestate != .s_null {
				p_set_mobj_state(target, target.info.seestate)
			}
		}
	}
}
