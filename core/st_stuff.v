@[has_globals]
module core

pub const st_height = 32
pub const st_width = screenwidth
pub const st_y = screenheight - st_height

pub enum StStateEnum {
	automap_state
	first_person_state
}

pub enum StChatStateEnum {
	start_chat_state
	wait_dest_state
	get_chat_state
}

__global st_backing_screen = []u8{}
__global st_state = StStateEnum.first_person_state
__global st_chatstate = StChatStateEnum.start_chat_state
__global st_clock = 0
__global cheat_mus = CheatSeq{}
__global cheat_god = CheatSeq{}
__global cheat_ammo = CheatSeq{}
__global cheat_ammonokey = CheatSeq{}
__global cheat_noclip = CheatSeq{}
__global cheat_commercial_noclip = CheatSeq{}
__global cheat_powerup = []CheatSeq{len: 7}
__global cheat_choppers = CheatSeq{}
__global cheat_clev = CheatSeq{}
__global cheat_mypos = CheatSeq{}

pub fn st_responder(ev &Event) bool {
	_ = ev
	return false
}

pub fn st_ticker() {
	st_clock++
	st_state = if automapactive { .automap_state } else { .first_person_state }
}

__global st_patches = map[string]PatchImage{}
// All 14 palettes from the IWAD, and the one in use.
__global st_playpal = []u8{}
__global st_palette = 0

// Loads a graphic from the IWAD once and keeps it.
fn st_patch(name string) ?PatchImage {
	if name in st_patches {
		return st_patches[name]
	}
	mut wad := get_iwad() or { return none }
	img := load_patch_image(mut wad, name) or { return none }
	st_patches[name] = img
	return img
}

fn st_draw(name string, x int, y int) {
	img := st_patch(name) or { return }
	draw_patch_image(x, y, img)
}

// Draws a number in the large red digits, right-aligned at x.
fn st_draw_number(value int, right int, y int) {
	mut v := if value < 0 { 0 } else { value }
	if v > 999 {
		v = 999
	}
	mut x := right
	for {
		x -= 14
		st_draw('STTNUM${v % 10}', x, y)
		v /= 10
		if v == 0 {
			break
		}
	}
}

// Ammo type each weapon uses, or -1 for none.
fn st_weapon_ammo(w WeaponType) int {
	return match w {
		.pistol, .chaingun { int(AmmoType.clip) }
		.shotgun, .supershotgun { int(AmmoType.shell) }
		.missile { int(AmmoType.misl) }
		.plasma, .bfg { int(AmmoType.cell) }
		else { -1 }
	}
}

// Draws the status bar across the bottom of the screen.
pub fn st_drawer(full bool, refresh bool) {
	_ = refresh
	if full || consoleplayer < 0 || consoleplayer >= players.len {
		return
	}
	p := players[consoleplayer]
	st_draw('STBAR', 0, st_y)
	st_draw('STARMS', 104, st_y)

	ammo := st_weapon_ammo(p.readyweapon)
	if ammo >= 0 && ammo < p.ammo.len {
		st_draw_number(p.ammo[ammo], 44, st_y + 3)
	}
	st_draw_number(p.health, 90, st_y + 3)
	st_draw('STTPRCNT', 90, st_y + 3)
	st_draw_number(p.armorpoints, 221, st_y + 3)
	st_draw('STTPRCNT', 221, st_y + 3)

	// Weapon slots 2 to 7: yellow when owned, grey otherwise.
	for i in 0 .. 6 {
		owned := i + 1 < p.weaponowned.len && p.weaponowned[i + 1] != 0
		prefix := if owned { 'STYSNUM' } else { 'STGNUM' }
		st_draw('${prefix}${i + 2}', 111 + (i % 3) * 12, st_y + 4 + (i / 3) * 10)
	}

	// Ammo counts and limits on the right, in the small yellow digits.
	for i in 0 .. 4 {
		// Rows on the bar are bullets, shells, rockets, cells.
		kind := [int(AmmoType.clip), int(AmmoType.shell), int(AmmoType.misl), int(AmmoType.cell)][i]
		if kind < p.ammo.len {
			st_draw_small_number(p.ammo[kind], 288, st_y + 5 + i * 6)
		}
		if kind < p.maxammo.len {
			st_draw_small_number(p.maxammo[kind], 314, st_y + 5 + i * 6)
		}
	}

	// Key cards and skull keys: blue, yellow, red from the top.
	for i in 0 .. 3 {
		if i + 3 < p.cards.len && p.cards[i + 3] {
			st_draw('STKEYS${i + 3}', 239, st_y + 3 + i * 10)
		} else if p.cards[i] {
			st_draw('STKEYS${i}', 239, st_y + 3 + i * 10)
		}
	}

	st_draw(st_face_name(p), 143, st_y)
	st_do_palette(p)
}

// The face: bloodier as health drops, gritting its teeth when hurt, and
// glancing around otherwise.
fn st_face_name(p &Player) string {
	if p.health <= 0 {
		return 'STFDEAD0'
	}
	if p.cheats & int(Cheat.godmode) != 0 || p.powers[int(PowerType.invulnerability)] != 0 {
		return 'STFGOD0'
	}
	mut pain := (100 - p.health) * 5 / 101
	if pain < 0 {
		pain = 0
	}
	if pain > 4 {
		pain = 4
	}
	if p.damagecount > 0 {
		return if p.damagecount > 20 { 'STFOUCH${pain}' } else { 'STFKILL${pain}' }
	}
	look := [1, 0, 1, 2][(st_clock / 17) & 3]
	return 'STFST${pain}${look}'
}

// Tints the whole screen: red when hurt or berserk, gold on a pickup, green
// in a radiation suit.
fn st_do_palette(p &Player) {
	mut cnt := p.damagecount
	strength := p.powers[int(PowerType.strength)]
	if strength != 0 {
		// slowly fade the berzerk out
		bzc := 12 - (strength >> 6)
		if bzc > cnt {
			cnt = bzc
		}
	}
	mut palette := 0
	ironfeet := p.powers[int(PowerType.ironfeet)]
	if cnt > 0 {
		palette = (cnt + 7) >> 3
		if palette > 7 {
			palette = 7
		}
		palette += 1
	} else if p.bonuscount > 0 {
		palette = (p.bonuscount + 7) >> 3
		if palette > 3 {
			palette = 3
		}
		palette += 9
	} else if ironfeet > 4 * 32 || ironfeet & 8 != 0 {
		palette = 13
	}
	if palette == st_palette {
		return
	}
	if st_playpal.len == 0 {
		wad := get_iwad() or { return }
		st_playpal = wad.read_lump('PLAYPAL') or { return }
	}
	if st_playpal.len < (palette + 1) * 768 {
		return
	}
	st_palette = palette
	i_set_palette(st_playpal[palette * 768..(palette + 1) * 768])
}

fn st_draw_small_number(value int, right int, y int) {
	mut v := if value < 0 { 0 } else { value }
	if v > 999 {
		v = 999
	}
	mut x := right
	for {
		x -= 4
		st_draw('STYSNUM${v % 10}', x, y)
		v /= 10
		if v == 0 {
			break
		}
	}
}

// The lump holding a weapon sprite frame, such as PISGA0.
pub fn psprite_lump_name(state &State) string {
	letter := u8(`A`) + u8(state.frame & ff_framemask)
	return sprnames[int(state.sprite)] + letter.ascii_str() + '0'
}

// Draws the held weapon and its muzzle flash over the 3D view.
pub fn r_draw_player_weapon(player &Player) {
	mut dest := v_buffer()
	for psp in player.psprites {
		if psp.state == unsafe { nil } {
			continue
		}
		img := st_patch(psprite_lump_name(psp.state)) or { continue }
		// Weapon sprites carry offsets that place them on a 320x200 canvas
		// whose vertical centre is row 100; shift that to the view centre.
		x := int(psp.sx >> frac_bits)
		y := int(psp.sy >> frac_bits) + v_centery - 100
		for col in 0 .. img.width {
			draw_weapon_column(mut dest, x, y, img, col)
		}
	}
}

// Draws a patch centred across the screen.
fn st_draw_centered(name string, y int) {
	img := st_patch(name) or { return }
	draw_patch_image((screenwidth - img.width) / 2, y, img)
}

// Like draw_patch_column, but stops at the top of the status bar.
fn draw_weapon_column(mut dest []u8, x int, y int, img PatchImage, col int) {
	mut p := img.columnofs[col]
	dx := x + col - img.leftoffset
	if p <= 0 || p >= img.data.len || dx < 0 || dx >= screenwidth {
		return
	}
	for p + 3 < img.data.len {
		topdelta := int(img.data[p])
		if topdelta == 0xff {
			break
		}
		length := int(img.data[p + 1])
		p += 3
		for row in 0 .. length {
			if p >= img.data.len {
				return
			}
			dy := y + topdelta + row - img.topoffset
			if dy >= 0 && dy < r_viewheight {
				dest[dy * screenwidth + dx] = img.data[p]
				if rt_ui_mask_on && rt_ui_mask.len == screenwidth * screenheight {
					unsafe {
						rt_ui_mask[dy * screenwidth + dx] = 1
					}
				}
			}
			p++
		}
		p++
	}
}

pub fn st_start() {
	st_state = .first_person_state
}

pub fn st_init() {
	if st_backing_screen.len == 0 {
		st_backing_screen = []u8{len: st_width * st_height}
	}
}
