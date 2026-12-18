@[has_globals]
module core

import os

// Saved games. A save holds the whole level as it stands: sectors, lines
// and sides as they have been changed, every map object with its links, the
// player, the moving floors, doors, lifts, crushers and lights, the switches
// waiting to pop back, the boss brain's targets and the random number state.
// Loading sets the level up from its map without things or specials, then
// puts back what the save holds.

const save_magic = 'VDOOMSV1'
pub const savestringsize = 24

// Bytes read to find a save's description: the magic, its length and room
// to spare.
const save_header_max = 256

// Set while a save is being loaded, so level setup leaves things and
// specials to the save.
__global savegame_loading = false

struct SaveWriter {
mut:
	buf []u8
}

fn (mut w SaveWriter) int(v int) {
	u := u32(v)
	w.buf << u8(u)
	w.buf << u8(u >> 8)
	w.buf << u8(u >> 16)
	w.buf << u8(u >> 24)
}

fn (mut w SaveWriter) bool(v bool) {
	w.buf << u8(if v { 1 } else { 0 })
}

fn (mut w SaveWriter) text(s string) {
	w.int(s.len)
	w.buf << s.bytes()
}

struct SaveReader {
	buf []u8
mut:
	pos int
	bad bool
}

fn (mut r SaveReader) int() int {
	if r.pos + 4 > r.buf.len {
		r.bad = true
		return 0
	}
	v := u32(r.buf[r.pos]) | u32(r.buf[r.pos + 1]) << 8 | u32(r.buf[r.pos + 2]) << 16 | u32(r.buf[r.pos + 3]) << 24
	r.pos += 4
	return int(i32(v)) // sign extended: int is 64 bits
}

fn (mut r SaveReader) bool() bool {
	if r.pos >= r.buf.len {
		r.bad = true
		return false
	}
	r.pos++
	return r.buf[r.pos - 1] != 0
}

fn (mut r SaveReader) text() string {
	n := r.int()
	if n < 0 || r.pos + n > r.buf.len {
		r.bad = true
		return ''
	}
	s := r.buf[r.pos..r.pos + n].bytestr()
	r.pos += n
	return s
}

// An index that must fall in 0 .. n; out of range marks the save bad.
fn (mut r SaveReader) index(n int) int {
	i := r.int()
	if i < 0 || i >= n {
		r.bad = true
		return 0
	}
	return i
}

fn save_sector_index(sec &Sector) int {
	if sec == unsafe { nil } || sectors.len == 0 {
		return -1
	}
	return int((u64(voidptr(sec)) - u64(unsafe { voidptr(&sectors[0]) })) / u64(sizeof(Sector)))
}

fn save_line_index(line &Line) int {
	if line == unsafe { nil } || lines.len == 0 {
		return -1
	}
	return int((u64(voidptr(line)) - u64(unsafe { voidptr(&lines[0]) })) / u64(sizeof(Line)))
}

fn save_state_index(st &State) int {
	if st == unsafe { nil } {
		return -1
	}
	return int((u64(voidptr(st)) - u64(voidptr(&states[0]))) / u64(sizeof(State)))
}

const null_state = unsafe { &State(nil) }

fn load_state(i int) &State {
	if i < 0 || i >= states.len {
		return null_state
	}
	return unsafe { &states[i] }
}

// Writes the save for the level being played.
pub fn p_save_game(description string) []u8 {
	mut w := SaveWriter{}
	w.buf << save_magic.bytes()
	w.text(description)
	w.int(gameskill)
	w.int(gameepisode)
	w.int(gamemap)
	w.int(leveltime)
	w.int(totalkills)
	w.int(totalitems)
	w.int(totalsecret)
	w.int(prndindex)
	w.int(rndindex)
	p_archive_world(mut w)
	// Map objects are numbered by their place in the list, for the links.
	mut live := []&Mobj{}
	mut number := map[voidptr]int{}
	for m in mobjs {
		if !m.removed {
			number[voidptr(m)] = live.len
			live << m
		}
	}
	link := fn [number] (m &Mobj) int {
		if m == unsafe { nil } {
			return -1
		}
		return number[voidptr(m)] or { -1 }
	}
	p_archive_mobjs(mut w, live, link)
	p_archive_player(mut w, players[consoleplayer], link)
	p_archive_specials(mut w)
	w.int(buttonlist.len)
	for b in buttonlist {
		w.int(save_line_index(b.line))
		w.int(int(b.where))
		w.int(b.btexture)
		w.int(b.btimer)
	}
	// A target removed from the level is no longer one.
	mut brain := []int{}
	for m in braintargets {
		i := link(m)
		if i >= 0 {
			brain << i
		}
	}
	w.int(brain.len)
	for i in brain {
		w.int(i)
	}
	w.int(braintargeton)
	p_archive_run_order(mut w, live)
	return w.buf
}

// Things and specials are saved as two lists, but they run in one order,
// which decides who draws each random number. The save ends with that
// order: for each live thinker, oldest first, 0 for a thing and 1 for a
// special. Saves made before it was added load with things first.
fn p_archive_run_order(mut w SaveWriter, live []&Mobj) {
	mut order := []int{}
	mut i := 0
	mut j := 0
	for i < live.len || j < specials.len {
		if j < specials.len && specials[j].removed {
			j++
		} else if j >= specials.len || (i < live.len && live[i].seq < specials[j].seq) {
			order << 0
			i++
		} else {
			order << 1
			j++
		}
	}
	w.int(order.len)
	for k in order {
		w.int(k)
	}
}

fn p_unarchive_run_order(mut r SaveReader) ! {
	if r.pos >= r.buf.len {
		return
	}
	n := r.int()
	if r.bad || n != mobjs.len + specials.len {
		return error('damaged save')
	}
	mut i := 0
	mut j := 0
	for _ in 0 .. n {
		k := r.int()
		thinker_seq++
		if k == 0 && i < mobjs.len {
			unsafe {
				mobjs[i].seq = thinker_seq
			}
			i++
		} else if k == 1 && j < specials.len {
			mut sp := specials[j]
			sp.seq = thinker_seq
			j++
		} else {
			return error('damaged save')
		}
	}
	if r.bad {
		return error('damaged save')
	}
}

fn p_archive_world(mut w SaveWriter) {
	w.int(sectors.len)
	for s in sectors {
		w.int(s.floorheight)
		w.int(s.ceilingheight)
		w.int(s.floorpic)
		w.int(s.ceilingpic)
		w.int(s.lightlevel)
		w.int(s.special)
		w.int(s.tag)
		w.int(s.soundtraversed)
		w.bool(s.specialdata != unsafe { nil })
	}
	w.int(lines.len)
	for l in lines {
		w.int(l.flags)
		w.int(l.special)
		w.int(l.tag)
	}
	w.int(sides.len)
	for s in sides {
		w.int(s.textureoffset)
		w.int(s.rowoffset)
		w.int(s.toptexture)
		w.int(s.bottomtexture)
		w.int(s.midtexture)
	}
}

fn p_archive_mobjs(mut w SaveWriter, live []&Mobj, link fn (&Mobj) int) {
	w.int(live.len)
	for m in live {
		w.int(m.x)
		w.int(m.y)
		w.int(m.z)
		w.int(int(m.angle))
		w.int(int(m.sprite))
		w.int(m.frame)
		w.int(m.floorz)
		w.int(m.ceilingz)
		w.int(m.radius)
		w.int(m.height)
		w.int(m.momx)
		w.int(m.momy)
		w.int(m.momz)
		w.int(int(m.typ))
		w.int(m.tics)
		w.int(save_state_index(m.state))
		w.int(m.flags)
		w.int(m.health)
		w.int(m.movedir)
		w.int(m.movecount)
		w.int(link(m.target))
		w.int(m.reactiontime)
		w.int(m.threshold)
		w.bool(m.player != unsafe { nil })
		w.int(m.lastlook)
		w.int(m.spawnpoint.x)
		w.int(m.spawnpoint.y)
		w.int(m.spawnpoint.angle)
		w.int(m.spawnpoint.typ)
		w.int(m.spawnpoint.options)
		w.int(link(m.tracer))
	}
	// Sound targets point at things, so they come after them.
	for s in sectors {
		w.int(link(s.soundtarget))
	}
}

fn p_archive_player(mut w SaveWriter, p Player, link fn (&Mobj) int) {
	w.int(int(p.playerstate))
	w.int(p.viewz)
	w.int(p.viewheight)
	w.int(p.deltaviewheight)
	w.int(p.bob)
	w.int(p.health)
	w.int(p.armorpoints)
	w.int(p.armortype)
	w.int(p.powers.len)
	for v in p.powers {
		w.int(v)
	}
	w.int(p.cards.len)
	for v in p.cards {
		w.bool(v)
	}
	w.bool(p.backpack)
	w.int(int(p.readyweapon))
	w.int(int(p.pendingweapon))
	w.int(p.weaponowned.len)
	for v in p.weaponowned {
		w.int(v)
	}
	w.int(p.ammo.len)
	for i in 0 .. p.ammo.len {
		w.int(p.ammo[i])
		w.int(p.maxammo[i])
	}
	w.int(p.attackdown)
	w.int(p.usedown)
	w.int(p.cheats)
	w.int(p.refire)
	w.int(p.killcount)
	w.int(p.itemcount)
	w.int(p.secretcount)
	w.int(p.damagecount)
	w.int(p.bonuscount)
	w.int(link(p.attacker))
	w.int(p.extralight)
	w.int(p.fixedcolormap)
	w.int(p.colormap)
	w.int(p.psprites.len)
	for psp in p.psprites {
		w.int(save_state_index(psp.state))
		w.int(psp.tics)
		w.int(psp.sx)
		w.int(psp.sy)
	}
	w.bool(p.didsecret)
	w.int(link(p.mo))
}

// The kinds of special, as the save tags them.
enum SaveSpecial {
	floor
	door
	plat
	ceiling
	fireflicker
	lightflash
	strobe
	glow
}

fn p_archive_specials(mut w SaveWriter) {
	mut count := 0
	for s in specials {
		if !s.removed {
			count++
		}
	}
	w.int(count)
	for s in specials {
		if s.removed {
			continue
		}
		match s {
			FloorMove {
				w.int(int(SaveSpecial.floor))
				w.int(save_sector_index(s.sector))
				w.int(int(s.typ))
				w.int(int(s.crush))
				w.int(s.direction)
				w.int(s.newspecial)
				w.int(s.texture)
				w.int(s.floordestheight)
				w.int(s.speed)
			}
			VlDoor {
				w.int(int(SaveSpecial.door))
				w.int(save_sector_index(s.sector))
				w.int(int(s.typ))
				w.int(s.topheight)
				w.int(s.speed)
				w.int(s.direction)
				w.int(s.topwait)
				w.int(s.topcountdown)
			}
			Plat {
				w.int(int(SaveSpecial.plat))
				w.int(save_sector_index(s.sector))
				w.int(s.speed)
				w.int(s.low)
				w.int(s.high)
				w.int(s.wait)
				w.int(s.count)
				w.int(int(s.status))
				w.int(int(s.oldstatus))
				w.int(int(s.crush))
				w.int(s.tag)
				w.int(int(s.typ))
			}
			Ceiling {
				w.int(int(SaveSpecial.ceiling))
				w.int(save_sector_index(s.sector))
				w.int(int(s.typ))
				w.int(s.bottomheight)
				w.int(s.topheight)
				w.int(s.speed)
				w.int(int(s.crush))
				w.int(s.direction)
				w.int(s.tag)
				w.int(s.olddirection)
			}
			FireFlicker {
				w.int(int(SaveSpecial.fireflicker))
				w.int(save_sector_index(s.sector))
				w.int(s.count)
				w.int(s.maxlight)
				w.int(s.minlight)
			}
			LightFlash {
				w.int(int(SaveSpecial.lightflash))
				w.int(save_sector_index(s.sector))
				w.int(s.count)
				w.int(s.maxlight)
				w.int(s.minlight)
				w.int(s.maxtime)
				w.int(s.mintime)
			}
			Strobe {
				w.int(int(SaveSpecial.strobe))
				w.int(save_sector_index(s.sector))
				w.int(s.count)
				w.int(s.minlight)
				w.int(s.maxlight)
				w.int(s.darktime)
				w.int(s.brighttime)
			}
			Glow {
				w.int(int(SaveSpecial.glow))
				w.int(save_sector_index(s.sector))
				w.int(s.minlight)
				w.int(s.maxlight)
				w.int(s.direction)
			}
			else {}
		}
	}
}

// Reads a save's description without loading it, or '' if it is not one.
pub fn p_save_description(path string) string {
	// The description is at the start; the rest can be large.
	mut f := os.open(path) or { return '' }
	defer {
		f.close()
	}
	mut buf := []u8{len: save_header_max}
	n := f.read(mut buf) or { return '' }
	buf.trim(n)
	data := buf
	if data.len < save_magic.len || data[..save_magic.len].bytestr() != save_magic {
		return ''
	}
	mut r := SaveReader{
		buf: data
		pos: save_magic.len
	}
	d := r.text()
	return if r.bad { '' } else { d }
}

// Loads a save into a fresh copy of its level. A file that is not a save,
// or whose header is damaged, is refused before anything changes. A save
// that turns out damaged further in is refused too, and the game in progress
// is put back as it was, from a save of it taken first. With no game in
// progress the save's map starts over, so nothing is left half loaded.
pub fn p_load_game(data []u8) ! {
	if data.len < save_magic.len || data[..save_magic.len].bytestr() != save_magic {
		return error('not a saved game')
	}
	mut r := SaveReader{
		buf: data
		pos: save_magic.len
	}
	_ = r.text()
	skill := r.int()
	episode := r.int()
	mapnum := r.int()
	if r.bad || skill < 0 || skill > sk_nightmare || episode < 1 || mapnum < 1 {
		return error('damaged save header')
	}
	// From the title screen or a demo there is no game of the player's own
	// to keep.
	attract := demoplayback || gamestate == .demoscreen
	backup := if !attract && gamestate == .level && players[0].mo != unsafe { nil } {
		p_save_game('')
	} else {
		[]u8{}
	}
	gameskill = skill
	gameepisode = episode
	gamemap = mapnum
	respawnmonsters = skill == sk_nightmare
	playeringame[0] = true
	players[0] = Player{}
	savegame_loading = true
	p_setup_level(episode, mapnum, 1, skill)
	savegame_loading = false
	p_load_level_state(mut r) or {
		if backup.len > 0 {
			p_load_game(backup) or { p_restart_map(episode, mapnum, skill) }
		} else if attract {
			demoplayback = false
			d_start_title()
		} else {
			p_restart_map(episode, mapnum, skill)
		}
		return err
	}
	demoplayback = false
	// A title loop step queued as the demo ended would replace this game.
	advancedemo = false
	usergame = true
	set_game_state(.level)
}

fn p_load_level_state(mut r SaveReader) ! {
	leveltime = r.int()
	totalkills = r.int()
	totalitems = r.int()
	totalsecret = r.int()
	prndindex = r.int() & 0xff
	rndindex = r.int() & 0xff
	p_unarchive_world(mut r)!
	live := p_unarchive_mobjs(mut r)!
	p_unarchive_player(mut r, live)!
	p_unarchive_specials(mut r)!
	nbuttons := r.int()
	buttonlist.clear()
	for _ in 0 .. nbuttons {
		li := r.index(lines.len)
		where := r.int()
		btexture := r.int()
		btimer := r.int()
		if r.bad || where < 0 || where > int(ButtonWhere.bottom) {
			return error('damaged save')
		}
		buttonlist << Button{
			line:     unsafe { &lines[li] }
			where:    unsafe { ButtonWhere(where) }
			btexture: btexture
			btimer:   btimer
		}
	}
	nbrain := r.int()
	braintargets.clear()
	for _ in 0 .. nbrain {
		i := r.index(live.len)
		if r.bad {
			return error('damaged save')
		}
		braintargets << live[i]
	}
	braintargeton = r.int()
	if r.bad {
		return error('damaged save')
	}
	p_unarchive_run_order(mut r)!
}

fn p_unarchive_world(mut r SaveReader) ! {
	if r.int() != sectors.len {
		return error('save is for a different map')
	}
	for i in 0 .. sectors.len {
		mut s := unsafe { &sectors[i] }
		s.floorheight = r.int()
		s.ceilingheight = r.int()
		s.floorpic = i16(r.int())
		s.ceilingpic = i16(r.int())
		s.lightlevel = i16(r.int())
		s.special = i16(r.int())
		s.tag = i16(r.int())
		s.soundtraversed = r.int()
		s.specialdata = if r.bool() { sector_busy } else { unsafe { nil } }
		s.soundtarget = unsafe { nil }
		s.thinglist = unsafe { nil }
	}
	if r.int() != lines.len {
		return error('save is for a different map')
	}
	for i in 0 .. lines.len {
		mut l := unsafe { &lines[i] }
		l.flags = i16(r.int())
		l.special = i16(r.int())
		l.tag = i16(r.int())
	}
	if r.int() != sides.len {
		return error('save is for a different map')
	}
	for i in 0 .. sides.len {
		mut s := unsafe { &sides[i] }
		s.textureoffset = r.int()
		s.rowoffset = r.int()
		s.toptexture = i16(r.int())
		s.bottomtexture = i16(r.int())
		s.midtexture = i16(r.int())
	}
	if r.bad {
		return error('damaged save')
	}
}

fn p_unarchive_mobjs(mut r SaveReader) ![]&Mobj {
	n := r.int()
	if r.bad || n < 0 || n > 100000 {
		return error('damaged save')
	}
	for i in 0 .. blocklinks.len {
		blocklinks[i] = unsafe { nil }
	}
	mobjs.clear()
	mut live := []&Mobj{cap: n}
	mut targets := []int{len: n}
	mut tracers := []int{len: n}
	for i in 0 .. n {
		mut m := &Mobj{}
		m.x = r.int()
		m.y = r.int()
		m.z = r.int()
		m.angle = u32(r.int())
		m.sprite = unsafe { SpriteNum(r.index(sprnames.len)) }
		m.frame = r.int()
		m.floorz = r.int()
		m.ceilingz = r.int()
		m.radius = r.int()
		m.height = r.int()
		m.momx = r.int()
		m.momy = r.int()
		m.momz = r.int()
		typ := r.index(mobjinfo.len)
		m.typ = unsafe { MobjType(typ) }
		m.info = unsafe { &mobjinfo[typ] }
		m.tics = r.int()
		m.state = load_state(r.int())
		m.flags = r.int()
		m.health = r.int()
		m.movedir = r.int()
		m.movecount = r.int()
		targets[i] = r.int()
		m.reactiontime = r.int()
		m.threshold = r.int()
		if r.bool() {
			m.player = unsafe { &players[0] }
		}
		m.lastlook = r.int()
		m.spawnpoint.x = i16(r.int())
		m.spawnpoint.y = i16(r.int())
		m.spawnpoint.angle = i16(r.int())
		m.spawnpoint.typ = i16(r.int())
		m.spawnpoint.options = i16(r.int())
		tracers[i] = r.int()
		if r.bad || m.state == unsafe { nil } {
			return error('damaged save')
		}
		p_set_thing_position(m)
		live << m
		p_add_mobj(m)
	}
	for i, mut m in live {
		if targets[i] >= 0 && targets[i] < n {
			m.target = live[targets[i]]
		}
		if tracers[i] >= 0 && tracers[i] < n {
			m.tracer = live[tracers[i]]
		}
	}
	for i in 0 .. sectors.len {
		t := r.int()
		if t >= 0 && t < n {
			sectors[i].soundtarget = live[t]
		}
	}
	if r.bad {
		return error('damaged save')
	}
	return live
}

fn p_unarchive_player(mut r SaveReader, live []&Mobj) ! {
	mut p := unsafe { &players[0] }
	p.playerstate = unsafe { PlayerState(r.int()) }
	p.viewz = r.int()
	p.viewheight = r.int()
	p.deltaviewheight = r.int()
	p.bob = r.int()
	p.health = r.int()
	p.armorpoints = r.int()
	p.armortype = r.int()
	if r.int() != p.powers.len {
		return error('damaged save')
	}
	for i in 0 .. p.powers.len {
		p.powers[i] = r.int()
	}
	if r.int() != p.cards.len {
		return error('damaged save')
	}
	for i in 0 .. p.cards.len {
		p.cards[i] = r.bool()
	}
	p.backpack = r.bool()
	p.readyweapon = unsafe { WeaponType(r.index(int(WeaponType.numweapons))) }
	pending := r.int()
	if pending != int(WeaponType.nochange) && (pending < 0 || pending >= int(WeaponType.numweapons)) {
		return error('damaged save')
	}
	p.pendingweapon = unsafe { WeaponType(pending) }
	if r.int() != p.weaponowned.len {
		return error('damaged save')
	}
	for i in 0 .. p.weaponowned.len {
		p.weaponowned[i] = r.int()
	}
	if r.int() != p.ammo.len {
		return error('damaged save')
	}
	for i in 0 .. p.ammo.len {
		p.ammo[i] = r.int()
		p.maxammo[i] = r.int()
	}
	p.attackdown = r.int()
	p.usedown = r.int()
	p.cheats = r.int()
	p.refire = r.int()
	p.killcount = r.int()
	p.itemcount = r.int()
	p.secretcount = r.int()
	p.damagecount = r.int()
	p.bonuscount = r.int()
	attacker := r.int()
	p.attacker = if attacker >= 0 && attacker < live.len { live[attacker] } else { unsafe { nil } }
	p.extralight = r.int()
	p.fixedcolormap = r.int()
	p.colormap = r.int()
	if r.int() != p.psprites.len {
		return error('damaged save')
	}
	for i in 0 .. p.psprites.len {
		p.psprites[i].state = load_state(r.int())
		p.psprites[i].tics = r.int()
		p.psprites[i].sx = r.int()
		p.psprites[i].sy = r.int()
	}
	p.didsecret = r.bool()
	body := r.index(live.len)
	if r.bad {
		return error('damaged save')
	}
	p.mo = live[body]
}

// Fields each kind of special saves, all as ints.
fn save_special_fields(kind SaveSpecial) int {
	return match kind {
		.floor { 7 }
		.door { 6 }
		.plat { 10 }
		.ceiling { 8 }
		.fireflicker { 3 }
		.lightflash { 5 }
		.strobe { 5 }
		.glow { 3 }
	}
}

fn p_unarchive_specials(mut r SaveReader) ! {
	n := r.int()
	if r.bad || n < 0 || n > 100000 {
		return error('damaged save')
	}
	specials.clear()
	for _ in 0 .. n {
		k := r.int()
		if k < 0 || k > int(SaveSpecial.glow) {
			return error('damaged save')
		}
		kind := unsafe { SaveSpecial(k) }
		sec := unsafe { &sectors[r.index(sectors.len)] }
		// Read in order first: a struct literal's fields are not evaluated
		// in a fixed order.
		mut v := []int{len: save_special_fields(kind)}
		for i in 0 .. v.len {
			v[i] = r.int()
		}
		if r.bad {
			return error('damaged save')
		}
		match kind {
			.floor {
				p_add_special(&FloorMove{
					sector:          sec
					typ:             unsafe { FloorType(v[0]) }
					crush:           v[1] != 0
					direction:       v[2]
					newspecial:      v[3]
					texture:         i16(v[4])
					floordestheight: v[5]
					speed:           v[6]
				})
			}
			.door {
				p_add_special(&VlDoor{
					sector:       sec
					typ:          unsafe { DoorType(v[0]) }
					topheight:    v[1]
					speed:        v[2]
					direction:    v[3]
					topwait:      v[4]
					topcountdown: v[5]
				})
			}
			.plat {
				p_add_special(&Plat{
					sector:    sec
					speed:     v[0]
					low:       v[1]
					high:      v[2]
					wait:      v[3]
					count:     v[4]
					status:    unsafe { PlatStatus(v[5]) }
					oldstatus: unsafe { PlatStatus(v[6]) }
					crush:     v[7] != 0
					tag:       v[8]
					typ:       unsafe { PlatType(v[9]) }
				})
			}
			.ceiling {
				p_add_special(&Ceiling{
					sector:       sec
					typ:          unsafe { CeilingType(v[0]) }
					bottomheight: v[1]
					topheight:    v[2]
					speed:        v[3]
					crush:        v[4] != 0
					direction:    v[5]
					tag:          v[6]
					olddirection: v[7]
				})
			}
			.fireflicker {
				p_add_special(&FireFlicker{
					sector:   sec
					count:    v[0]
					maxlight: v[1]
					minlight: v[2]
				})
			}
			.lightflash {
				p_add_special(&LightFlash{
					sector:   sec
					count:    v[0]
					maxlight: v[1]
					minlight: v[2]
					maxtime:  v[3]
					mintime:  v[4]
				})
			}
			.strobe {
				p_add_special(&Strobe{
					sector:     sec
					count:      v[0]
					minlight:   v[1]
					maxlight:   v[2]
					darktime:   v[3]
					brighttime: v[4]
				})
			}
			.glow {
				p_add_special(&Glow{
					sector:    sec
					minlight:  v[0]
					maxlight:  v[1]
					direction: v[2]
				})
			}
		}
	}
}

fn p_restart_map(episode int, mapnum int, skill int) {
	players[0] = Player{}
	players[0].playerstate = .reborn
	p_setup_level(episode, mapnum, 1, skill)
}
