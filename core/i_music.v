@[has_globals]
module core

import math

// Music. MUS lumps (Doom) and MIDI lumps (Freedoom) are both read into one
// list of timed MIDI events, which a small two-operator FM synth plays with
// the instrument patches of the GENMIDI lump, the way Doom's OPL music
// sounds. The synth runs inside the sound mixer.

const mus_max_voices = 18
const mus_percussion = 9
const mus_bend_range = 2.0 // semitones either way

// One MIDI event at a time in seconds from the start of the song.
struct MusEvent {
	time    f64
	kind    MusEventKind
	channel int
	a       int
	b       int
}

enum MusEventKind {
	note_off
	note_on
	program
	controller
	bend // a: -8192 .. 8191
	all_off
}

struct Song {
mut:
	events []MusEvent
	length f64
}

// The settings of one FM operator, from a GENMIDI voice.
struct OplOperator {
mut:
	mult    f64
	wave    int
	attack  int
	decay   int
	sustain int // attenuation in 3 dB steps
	release int
	level   int // attenuation in 0.75 dB steps
	hold    bool // sustains while the key is down
}

struct OplVoice {
mut:
	mod         OplOperator
	car         OplOperator
	feedback    int
	additive    bool
	note_offset int
}

struct GmInstrument {
mut:
	fixed      bool
	double     bool
	fine_tune  int
	fixed_note int
	voices     [2]OplVoice
}

enum EnvStage {
	off
	attack
	decay
	sustain
	release
}

struct OpState {
mut:
	phase f64
	stage EnvStage
	db    f64 // envelope attenuation, 0 loudest
}

struct SynthVoice {
mut:
	active   bool
	channel  int
	key      int
	note     f64
	velocity int
	voice    OplVoice
	fine     f64 // extra pitch in semitones, for the second voice
	released bool
	age      u64
	m        OpState
	c        OpState
	fb1      f64
	fb2      f64
}

struct MusChannel {
mut:
	program    int
	volume     int = 100
	expression int = 127
	pan        int = 64
	bend       f64 // semitones
	sustain    bool
}

__global mus_instruments = []GmInstrument{}
__global mus_song = Song{}
__global mus_playing = false
__global mus_looping = false
__global mus_paused = false
__global mus_pos = f64(0)
__global mus_next_event = 0
__global mus_voices = []SynthVoice{len: mus_max_voices}
__global mus_channels = []MusChannel{len: 16}
__global mus_volume = 8 // 0 .. 15, as the menu sets it
__global mus_voice_age = u64(0)
__global mus_current = ''

const opl_mult = [0.5, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 10, 12, 12, 15, 15]!
// Milliseconds for a full attack, and for a full 96 dB decay, per OPL rate.
const opl_attack_ms = [0.0, 2826.24, 1413.12, 706.56, 353.28, 176.64, 88.32, 44.16, 22.08,
	11.04, 5.52, 2.76, 1.38, 0.69, 0.35, 0.0]!
const opl_decay_ms = [0.0, 39280.64, 19640.32, 9820.16, 4910.08, 2455.04, 1227.52, 613.76,
	306.88, 153.44, 76.72, 38.36, 19.18, 9.59, 4.79, 2.4]!

// Reads the GENMIDI lump: 175 instruments of 36 bytes after an 8 byte tag.
pub fn mus_load_instruments(data []u8) bool {
	if data.len < 8 + 175 * 36 || data[..8].bytestr() != '#OPL_II#' {
		return false
	}
	mus_instruments = []GmInstrument{len: 175}
	for i in 0 .. 175 {
		b := data[8 + i * 36..8 + (i + 1) * 36]
		flags := int(b[0]) | int(b[1]) << 8
		mut ins := GmInstrument{
			fixed:      flags & 1 != 0
			double:     flags & 4 != 0
			fine_tune:  int(b[2])
			fixed_note: int(b[3])
		}
		for v in 0 .. 2 {
			o := 4 + v * 16
			ins.voices[v] = OplVoice{
				mod:         opl_operator(b[o], b[o + 1], b[o + 2], b[o + 3], b[o + 5])
				car:         opl_operator(b[o + 7], b[o + 8], b[o + 9], b[o + 10], b[o + 12])
				feedback:    int(b[o + 6] >> 1) & 7
				additive:    b[o + 6] & 1 != 0
				note_offset: int(i16(u16(b[o + 14]) | u16(b[o + 15]) << 8))
			}
		}
		mus_instruments[i] = ins
	}
	return true
}

fn opl_operator(character u8, attack_decay u8, sustain_release u8, wave u8, level u8) OplOperator {
	return OplOperator{
		mult:    opl_mult[character & 15]
		hold:    character & 0x20 != 0
		attack:  int(attack_decay >> 4)
		decay:   int(attack_decay & 15)
		sustain: int(sustain_release >> 4)
		release: int(sustain_release & 15)
		wave:    int(wave & 3)
		level:   int(level & 63)
	}
}

// Reads a MUS or MIDI lump into a song.
pub fn mus_parse(data []u8) ?Song {
	if data.len >= 4 && data[0] == `M` && data[1] == `U` && data[2] == `S` && data[3] == 0x1a {
		return mus_parse_mus(data)
	}
	if data.len >= 4 && data[..4].bytestr() == 'MThd' {
		return mus_parse_midi(data)
	}
	return none
}

// MUS: a score of events at 140 tics a second on 16 channels, channel 15
// being percussion.
fn mus_parse_mus(data []u8) ?Song {
	if data.len < 16 {
		return none
	}
	score_len := int(data[4]) | int(data[5]) << 8
	mut p := int(data[6]) | int(data[7]) << 8
	end := math.min(data.len, p + score_len)
	mut song := Song{}
	mut tic := i64(0)
	mut last_vol := []int{len: 16, init: 127}
	for p < end {
		desc := data[p]
		p++
		mus_ch := int(desc & 15)
		ch := if mus_ch == 15 {
			mus_percussion
		} else if mus_ch >= mus_percussion {
			mus_ch + 1
		} else {
			mus_ch
		}
		t := f64(tic) / 140.0
		kind := (desc >> 4) & 7
		if kind == 6 {
			break // score end
		}
		// Bytes the event carries after its descriptor.
		need := match kind {
			0, 2, 3 { 1 }
			1 { if p < end && data[p] & 128 != 0 { 2 } else { 1 } }
			4 { 2 }
			else { 0 }
		}
		if p + need > end {
			break
		}
		if kind == 0 {
			song.events << MusEvent{t, .note_off, ch, int(data[p] & 127), 0}
		} else if kind == 1 {
			key := data[p]
			if key & 128 != 0 {
				last_vol[ch] = int(data[p + 1] & 127)
			}
			song.events << MusEvent{t, .note_on, ch, int(key & 127), last_vol[ch]}
		} else if kind == 2 {
			song.events << MusEvent{t, .bend, ch, (int(data[p]) - 128) * 64, 0}
		} else if kind == 3 {
			if data[p] == 10 || data[p] == 11 {
				song.events << MusEvent{t, .all_off, ch, 0, 0}
			}
		} else if kind == 4 {
			val := int(data[p + 1] & 127)
			// MUS controller numbers to MIDI ones; 0 is a program change.
			if data[p] == 0 {
				song.events << MusEvent{t, .program, ch, val, 0}
			} else if data[p] in [u8(3), 4, 5, 8] {
				midi := [0, 0, 0, 7, 10, 11, 0, 0, 64][data[p]]
				song.events << MusEvent{t, .controller, ch, midi, val}
			}
		}
		p += need
		if desc & 128 != 0 {
			mut delay := i64(0)
			for p < end {
				b := data[p]
				p++
				delay = delay * 128 + i64(b & 127)
				if b & 128 == 0 {
					break
				}
			}
			tic += delay
		}
	}
	song.length = f64(tic) / 140.0
	return song
}

struct MidiRaw {
	tick  i64
	order int
	kind  MusEventKind
	tempo int // microseconds per quarter note, for tempo changes
	ch    int
	a     int
	b     int
}

// Reads a variable length number at p. Returns it and the position after it.
fn midi_varlen(data []u8, start int, end int) (i64, int) {
	mut v := i64(0)
	mut p := start
	for p < end {
		b := data[p]
		p++
		v = v * 128 + i64(b & 127)
		if b & 128 == 0 {
			break
		}
	}
	return v, p
}

// Standard MIDI files, format 0 or 1. Tracks are merged by time and the
// tempo map turns ticks into seconds.
fn mus_parse_midi(data []u8) ?Song {
	if data.len < 14 {
		return none
	}
	ntracks := int(data[10]) << 8 | int(data[11])
	division := int(data[12]) << 8 | int(data[13])
	if division & 0x8000 != 0 || division == 0 {
		return none
	}
	mut raw := []MidiRaw{}
	mut p := 8 + (int(data[4]) << 24 | int(data[5]) << 16 | int(data[6]) << 8 | int(data[7]))
	for _ in 0 .. ntracks {
		if p + 8 > data.len || data[p..p + 4].bytestr() != 'MTrk' {
			break
		}
		tlen := int(data[p + 4]) << 24 | int(data[p + 5]) << 16 | int(data[p + 6]) << 8 | int(data[p + 7])
		mut q := p + 8
		end := math.min(data.len, q + tlen)
		p = q + tlen
		mut tick := i64(0)
		mut status := u8(0)
		for q < end {
			delta, nq := midi_varlen(data, q, end)
			tick += delta
			q = nq
			if q >= end {
				break
			}
			// Meta and system exclusive events leave the running status alone.
			if data[q] == 0xff {
				q++
				if q >= end {
					break
				}
				typ := data[q]
				q++
				lv, mq := midi_varlen(data, q, end)
				l := int(lv)
				q = mq
				if typ == 0x2f {
					break
				}
				if typ == 0x51 && l == 3 && q + 3 <= end {
					us := int(data[q]) << 16 | int(data[q + 1]) << 8 | int(data[q + 2])
					raw << MidiRaw{
						tick:  tick
						order: raw.len
						kind:  .controller
						tempo: us
					}
				}
				q += l
				continue
			}
			if data[q] == 0xf0 || data[q] == 0xf7 {
				lv, sq := midi_varlen(data, q + 1, end)
				q = sq + int(lv)
				continue
			}
			if data[q] & 0x80 != 0 {
				status = data[q]
				q++
			}
			if status < 0x80 {
				break
			}
			ch := int(status & 15)
			two := status & 0xf0 != 0xc0 && status & 0xf0 != 0xd0
			if q + (if two { 2 } else { 1 }) > end {
				break
			}
			a := int(data[q] & 127)
			b := if two { data[q + 1] & 127 } else { 0 }
			q += if two { 2 } else { 1 }
			ev := match status & 0xf0 {
				0x80 {
					MidiRaw{tick, raw.len, .note_off, 0, ch, a, 0}
				}
				0x90 {
					if b == 0 {
						MidiRaw{tick, raw.len, .note_off, 0, ch, a, 0}
					} else {
						MidiRaw{tick, raw.len, .note_on, 0, ch, a, int(b)}
					}
				}
				0xb0 {
					if a == 120 || a == 123 {
						MidiRaw{tick, raw.len, .all_off, 0, ch, 0, 0}
					} else {
						MidiRaw{tick, raw.len, .controller, 0, ch, a, int(b)}
					}
				}
				0xc0 {
					MidiRaw{tick, raw.len, .program, 0, ch, a, 0}
				}
				0xe0 {
					MidiRaw{tick, raw.len, .bend, 0, ch, (a | int(b) << 7) - 8192, 0}
				}
				else {
					continue
				}
			}
			raw << ev
		}
	}
	raw.sort_with_compare(fn (x &MidiRaw, y &MidiRaw) int {
		if x.tick != y.tick {
			return if x.tick < y.tick { -1 } else { 1 }
		}
		return x.order - y.order
	})
	mut song := Song{}
	mut tempo := 500000
	mut last_tick := i64(0)
	mut secs := f64(0)
	for r in raw {
		secs += f64(r.tick - last_tick) * f64(tempo) / 1000000.0 / f64(division)
		last_tick = r.tick
		if r.tempo > 0 {
			tempo = r.tempo
			continue
		}
		song.events << MusEvent{secs, r.kind, r.ch, r.a, r.b}
	}
	song.length = secs
	return song
}

// Starts a song from the beginning.
pub fn mus_play(song Song, looping bool, name string) {
	mus_stop()
	mus_song = song
	mus_looping = looping
	mus_pos = 0
	mus_next_event = 0
	mus_playing = song.events.len > 0
	mus_current = name
}

pub fn mus_stop() {
	mus_playing = false
	mus_current = ''
	for mut v in mus_voices {
		v.active = false
	}
	mus_reset_channels()
}

fn mus_reset_channels() {
	for mut c in mus_channels {
		c = MusChannel{}
	}
}

fn mus_event(e MusEvent) {
	mut ch := unsafe { &mus_channels[e.channel] }
	match e.kind {
		.note_on {
			mus_note_on(e.channel, e.a, e.b)
		}
		.note_off {
			for mut v in mus_voices {
				if v.active && !v.released && v.channel == e.channel && v.key == e.a {
					if !ch.sustain {
						mus_release(mut v)
					}
				}
			}
		}
		.program {
			ch.program = e.a
		}
		.controller {
			match e.a {
				7 {
					ch.volume = e.b
				}
				10 {
					ch.pan = e.b
				}
				11 {
					ch.expression = e.b
				}
				64 {
					ch.sustain = e.b >= 64
				}
				121 {
					ch.volume = 100
					ch.expression = 127
					ch.bend = 0
					ch.sustain = false
				}
				else {}
			}
		}
		.bend {
			ch.bend = f64(e.a) / 8192.0 * mus_bend_range
		}
		.all_off {
			for mut v in mus_voices {
				if v.active && v.channel == e.channel {
					mus_release(mut v)
				}
			}
		}
	}
}

fn mus_release(mut v SynthVoice) {
	v.released = true
	v.m.stage = .release
	v.c.stage = .release
}

fn mus_note_on(channel int, key int, velocity int) {
	if mus_instruments.len < 175 {
		return
	}
	ins := if channel == mus_percussion {
		if key < 35 || key > 81 {
			return
		}
		mus_instruments[128 + key - 35]
	} else {
		mus_instruments[mus_channels[channel].program & 127]
	}
	count := if ins.double { 2 } else { 1 }
	for n in 0 .. count {
		slot := mus_free_voice()
		// Doom's GENMIDI handling: fixed-pitch instruments sound at
		// their fixed note and skip note_offset; other percussion
		// sounds at note 60 whatever key triggered it.
		note := if ins.fixed {
			ins.fixed_note
		} else if channel == mus_percussion {
			60
		} else {
			key
		}
		offset := if ins.fixed { 0 } else { ins.voices[n].note_offset }
		fine := if n == 1 { f64(ins.fine_tune / 2 - 64) / 32.0 } else { 0.0 }
		mus_voice_age++
		mus_voices[slot] = SynthVoice{
			active:   true
			channel:  channel
			key:      key
			note:     f64(note + offset)
			velocity: velocity
			voice:    ins.voices[n]
			fine:     fine
			age:      mus_voice_age
			m:        OpState{
				stage: .attack
				db:    96
			}
			c:        OpState{
				stage: .attack
				db:    96
			}
		}
	}
}

// A silent voice if there is one, else the oldest released one, else the
// oldest.
fn mus_free_voice() int {
	mut best := 0
	mut best_score := u64(0xffffffffffffffff)
	for i, v in mus_voices {
		if !v.active {
			return i
		}
		score := if v.released { v.age } else { v.age + (u64(1) << 40) }
		if score < best_score {
			best_score = score
			best = i
		}
	}
	return best
}

@[inline]
fn opl_wave(wave int, phase f64) f64 {
	f := phase - math.floor(phase)
	s := math.sin(f * 2 * math.pi)
	return match wave {
		1 { if f < 0.5 { s } else { 0.0 } }
		2 { math.abs(s) }
		3 { if f < 0.25 || (f >= 0.5 && f < 0.75) { math.abs(s) } else { 0.0 } }
		else { s }
	}
}

// Moves an operator's envelope on by dt seconds. Returns false once it has
// died away.
fn opl_envelope(mut st OpState, op OplOperator, dt f64) bool {
	match st.stage {
		.attack {
			if op.attack == 0 {
				return true
			}
			ms := opl_attack_ms[op.attack]
			if ms <= 0 {
				st.db = 0
			} else {
				// Attack is fast and curved: close the gap by a fixed share.
				st.db -= (st.db + 4) * dt * 1000.0 / ms * 2.0
			}
			if st.db <= 0 {
				st.db = 0
				st.stage = .decay
			}
		}
		.decay {
			target := f64(op.sustain) * 3.0
			if op.decay > 0 {
				st.db += 96.0 * dt * 1000.0 / opl_decay_ms[op.decay]
			}
			if st.db >= target {
				st.db = target
				st.stage = if op.hold { EnvStage.sustain } else { EnvStage.release }
			}
		}
		.sustain {}
		.release {
			if op.release > 0 {
				st.db += 96.0 * dt * 1000.0 / opl_decay_ms[op.release]
			}
		}
		.off {
			return false
		}
	}
	if st.db >= 96 {
		st.stage = .off
		return false
	}
	return true
}

@[inline]
fn opl_gain(db f64, level int) f64 {
	return math.pow(10, -(db + f64(level) * 0.75) / 20.0)
}

// Adds frames of music into a stereo buffer.
pub fn mus_render(mut buf []f32, frames int, rate int) {
	if !mus_playing || mus_paused {
		return
	}
	dt := 1.0 / f64(rate)
	master := f64(mus_volume) / 15.0 * 0.25
	// Envelopes move once per block of 32 frames.
	block := 32
	mut f := 0
	for f < frames {
		n := math.min(block, frames - f)
		// Events up to the end of this block.
		mus_pos += f64(n) * dt
		for mus_next_event < mus_song.events.len && mus_song.events[mus_next_event].time <= mus_pos {
			mus_event(mus_song.events[mus_next_event])
			mus_next_event++
		}
		if mus_next_event >= mus_song.events.len {
			if mus_looping {
				// Loop at the song's length, not at its last event:
				// trailing time after the final event still plays.
				if mus_pos >= mus_song.length {
					mus_pos = 0
					mus_next_event = 0
					for mut v in mus_voices {
						if v.active {
							mus_release(mut v)
						}
					}
					mus_reset_channels()
				}
			} else if mus_pos > mus_song.length + 3 {
				mus_playing = false
			}
		}
		for mut v in mus_voices {
			if !v.active {
				continue
			}
			bdt := f64(n) * dt
			alive_m := opl_envelope(mut v.m, v.voice.mod, bdt)
			alive_c := opl_envelope(mut v.c, v.voice.car, bdt)
			if !alive_c && (!v.voice.additive || !alive_m) {
				v.active = false
				continue
			}
			ch := mus_channels[v.channel]
			vel := f64(v.velocity) / 127.0
			vol := f64(ch.volume) / 127.0 * f64(ch.expression) / 127.0
			loud := vel * vel * vol * vol
			freq := 440.0 * math.pow(2, (v.note + ch.bend + v.fine - 69) / 12.0)
			gm := opl_gain(v.m.db, v.voice.mod.level)
			gc := opl_gain(v.c.db, v.voice.car.level)
			dm := freq * v.voice.mod.mult * dt
			dc := freq * v.voice.car.mult * dt
			fbk := if v.voice.feedback > 0 { math.pow(2, f64(v.voice.feedback) - 9) * 4 } else { 0.0 }
			pan := f64(ch.pan) / 127.0
			left := f32(math.sqrt(1 - pan) * loud * master)
			right := f32(math.sqrt(pan) * loud * master)
			for i in 0 .. n {
				mo := gm * opl_wave(v.voice.mod.wave, v.m.phase + (v.fb1 + v.fb2) * fbk)
				v.fb2 = v.fb1
				v.fb1 = mo
				out := if v.voice.additive {
					mo + gc * opl_wave(v.voice.car.wave, v.c.phase)
				} else {
					gc * opl_wave(v.voice.car.wave, v.c.phase + mo * 4)
				}
				v.m.phase += dm
				v.c.phase += dc
				if v.m.phase > 1024 {
					v.m.phase -= 1024
				}
				if v.c.phase > 1024 {
					v.c.phase -= 1024
				}
				buf[(f + i) * 2] += f32(out) * left
				buf[(f + i) * 2 + 1] += f32(out) * right
			}
		}
		f += n
	}
}
