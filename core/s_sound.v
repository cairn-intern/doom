@[has_globals]
module core

import sokol.audio

// Sound effects: a small software mixer. Each playing sound is a channel
// reading a decoded lump, made quieter with distance from the listener and
// panned by its direction. Music is mixed in by the synth in i_music.v.

const snd_rate = 44100
const snd_max_channels = 8
// Sounds further than this are not heard; nearer than close_dist are full.
const s_clipping_dist = 1200 * frac_unit
const s_close_dist = 200 * frac_unit
const s_stereo_swing = 96

struct SndSample {
	rate int
	data []f32
}

struct SndChannel {
mut:
	active bool
	sound  int
	origin voidptr = unsafe { nil }
	pos    f64
	step   f64
	left   f32
	right  f32
}

__global snd_channels = 8
__global snd_ready = false
__global snd_samples = map[int]SndSample{}
__global snd_chan = []SndChannel{len: snd_max_channels}
__global snd_listener_x = Fixed(0)
__global snd_listener_y = Fixed(0)
__global snd_listener_angle = u32(0)
__global snd_have_listener = false
__global snd_sfx_volume = 8
__global snd_mixbuf = []f32{}
// The sounds started since the level began, for tests and debugging.
__global snd_started = []int{}

pub fn s_init(sfx_vol int, music_vol int) {
	snd_sfx_volume = sfx_vol
	_ = music_vol
}

// Opens the audio device. Only the windowed game makes sound.
pub fn s_audio_start() {
	if snd_ready {
		return
	}
	audio.setup(
		sample_rate:  snd_rate
		num_channels: 2
	)
	snd_ready = audio.is_valid()
}

pub fn s_shutdown() {
	if snd_ready {
		audio.shutdown()
		snd_ready = false
	}
}

// Per level setup: kill playing sounds.
pub fn s_start() {
	for mut c in snd_chan {
		c.active = false
	}
	snd_started.clear()
}

// Decodes a DMX sound lump: a header with the sample rate and count, then
// unsigned 8 bit samples.
fn s_load_sample(sound_id int) ?SndSample {
	if sound_id in snd_samples {
		return snd_samples[sound_id]
	}
	if sound_id <= 0 || sound_id >= sfx_names.len {
		return none
	}
	wad := get_iwad()?
	raw := wad.read_lump('DS' + sfx_names[sound_id].to_upper()) or { return none }
	if raw.len < 8 {
		return none
	}
	rate := int(raw[2]) | (int(raw[3]) << 8)
	mut count := int(raw[4]) | (int(raw[5]) << 8) | (int(raw[6]) << 16) | (int(raw[7]) << 24)
	if count > raw.len - 8 {
		count = raw.len - 8
	}
	if rate <= 0 || count <= 0 {
		return none
	}
	mut data := []f32{len: count}
	for i in 0 .. count {
		data[i] = (f32(raw[8 + i]) - 128) / 128
	}
	sample := SndSample{
		rate: rate
		data: data
	}
	snd_samples[sound_id] = sample
	return sample
}

// Volume (0 to 1) and left/right balance for a sound at a map position.
fn s_adjust(x Fixed, y Fixed) (f32, f32, bool) {
	base := f32(snd_sfx_volume) / 15
	if !snd_have_listener {
		return base, base, true
	}
	// calculate the distance to sound origin and clip it if necessary
	adx := fixed_abs(snd_listener_x - x)
	ady := fixed_abs(snd_listener_y - y)
	// From _GG1_ p.428. Appox. eucledian distance fast.
	dist := adx + ady - ((if adx < ady { adx } else { ady }) >> 1)
	if dist > s_clipping_dist {
		return 0, 0, false
	}
	// angle of source to listener
	mut angle := r_point_to_angle2(snd_listener_x, snd_listener_y, x, y)
	angle -= snd_listener_angle
	// stereo separation
	sep := 128 - (int(fixed_mul(s_stereo_swing * frac_unit, finesine[angle >> angletofineshift])) >> frac_bits)
	// volume calculation
	mut vol := base
	if dist >= s_close_dist {
		vol = base * f32(s_clipping_dist - dist) / f32(s_clipping_dist - s_close_dist)
	}
	left := vol * f32(254 - sep) / 127
	right := vol * f32(sep) / 127
	return if left > 1 { f32(1) } else { left }, if right > 1 { f32(1) } else { right }, true
}

fn s_play(origin voidptr, sound_id int, left f32, right f32) {
	snd_started << sound_id
	if !snd_ready {
		return
	}
	sample := s_load_sample(sound_id) or { return }
	// kill old sound from the same origin, else find a free channel
	mut slot := -1
	if origin != unsafe { nil } {
		for i, c in snd_chan {
			if c.active && c.origin == origin {
				slot = i
				break
			}
		}
	}
	if slot < 0 {
		for i, c in snd_chan {
			if !c.active {
				slot = i
				break
			}
		}
	}
	if slot < 0 {
		// None free: replace the sound nearest its end.
		mut best := f64(-1)
		for i, c in snd_chan {
			done := c.pos / f64(snd_samples[c.sound].data.len + 1)
			if done > best {
				best = done
				slot = i
			}
		}
	}
	snd_chan[slot] = SndChannel{
		active: true
		sound:  sound_id
		origin: origin
		step:   f64(sample.rate) / f64(snd_rate)
		left:   left
		right:  right
	}
}

// Starts a sound made by a thing, or by nothing in particular when nil.
pub fn s_start_sound(origin voidptr, sound_id int) {
	if origin == unsafe { nil } {
		vol := f32(snd_sfx_volume) / 15
		s_play(origin, sound_id, vol, vol)
		return
	}
	mo := unsafe { &Mobj(origin) }
	// The player's own sounds are never faded or panned.
	if consoleplayer >= 0 && consoleplayer < players.len && voidptr(players[consoleplayer].mo) == voidptr(mo) {
		vol := f32(snd_sfx_volume) / 15
		s_play(origin, sound_id, vol, vol)
		return
	}
	left, right, audible := s_adjust(mo.x, mo.y)
	if audible {
		s_play(origin, sound_id, left, right)
	}
}

// Starts a sound at a map position, such as the middle of a moving sector.
pub fn s_start_sound_at(key voidptr, x Fixed, y Fixed, sound_id int) {
	left, right, audible := s_adjust(x, y)
	if audible {
		s_play(key, sound_id, left, right)
	}
}

pub fn s_stop_sound(origin &Mobj) {
	for mut c in snd_chan {
		if c.active && c.origin == voidptr(origin) {
			c.active = false
		}
	}
}

pub fn s_start_music(music_id int) {
	s_change_music(music_id, 0)
}

// Plays the music with this id, unless it is already playing.
pub fn s_change_music(music_id int, looping int) {
	if music_id <= 0 || music_id >= music_names.len {
		return
	}
	name := 'D_' + music_names[music_id].to_upper()
	s_change_music_lump(name, looping != 0)
}

// Plays a music lump by name. Returns false if the WAD has no such song.
pub fn s_change_music_lump(name string, looping bool) bool {
	if mus_playing && mus_current == name {
		return true
	}
	wad := get_iwad() or { return false }
	if mus_instruments.len == 0 || mus_instruments_wad != wad.path {
		genmidi := wad.read_lump('GENMIDI') or { return false }
		if !mus_load_instruments(genmidi) {
			return false
		}
		mus_instruments_wad = wad.path
	}
	data := wad.read_lump(name) or { return false }
	song := mus_parse(data) or { return false }
	mus_play(song, looping, name)
	return true
}

pub fn s_music_playing() bool {
	return mus_playing
}

pub fn s_stop_music() {
	mus_stop()
}

pub fn s_pause_sound() {
	mus_paused = true
}

pub fn s_resume_sound() {
	mus_paused = false
}

// Remembers where the listener is for sounds started this tic.
pub fn s_update_sounds(listener &Mobj) {
	snd_listener_x = listener.x
	snd_listener_y = listener.y
	snd_listener_angle = listener.angle
	snd_have_listener = true
}

// Feeds the audio device as many frames as it asks for. Called every
// display frame.
pub fn s_mix() {
	if !snd_ready {
		return
	}
	frames := audio.expect()
	if frames <= 0 {
		return
	}
	if snd_mixbuf.len < frames * 2 {
		snd_mixbuf = []f32{len: frames * 2}
	}
	for i in 0 .. frames * 2 {
		snd_mixbuf[i] = 0
	}
	for mut c in snd_chan {
		if !c.active {
			continue
		}
		data := snd_samples[c.sound].data
		for f in 0 .. frames {
			idx := int(c.pos)
			if idx >= data.len {
				c.active = false
				break
			}
			s := data[idx]
			snd_mixbuf[f * 2] += s * c.left
			snd_mixbuf[f * 2 + 1] += s * c.right
			c.pos += c.step
		}
	}
	mus_render(mut snd_mixbuf, frames, snd_rate)
	for i in 0 .. frames * 2 {
		snd_mixbuf[i] = audio.fclamp(snd_mixbuf[i], -1, 1)
	}
	audio.push(unsafe { &snd_mixbuf[0] }, frames)
}

pub fn s_set_music_volume(volume int) {
	mus_volume = volume
}

pub fn s_set_sfx_volume(volume int) {
	snd_sfx_volume = volume
}

// Level music, as Doom picks it. Episode 4 borrows songs from the first
// three unless the WAD has its own.
pub fn s_level_music(episode int, mapnum int) {
	if gamemode == .commercial {
		s_change_music(int(MusicEnum.mus_runnin) + mapnum - 1, 1)
		return
	}
	if episode >= 1 && mapnum >= 1 && mapnum <= 9 {
		if s_change_music_lump('D_E${episode}M${mapnum}', true) {
			return
		}
		if episode == 4 {
			spmus := [MusicEnum.mus_e3m4, .mus_e3m2, .mus_e3m3, .mus_e1m5, .mus_e2m7, .mus_e2m4,
				.mus_e2m6, .mus_e2m5, .mus_e1m9]
			s_change_music(int(spmus[mapnum - 1]), 1)
		}
	}
}
