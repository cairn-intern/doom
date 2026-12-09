module core

import math
import os

// Music: MUS and MIDI lumps parse into notes, and the synth turns them into
// sound that is neither silent nor clipped.

fn music_lump(wad_name string, lump string) ([]u8, []u8) {
	path := os.join_path(os.dir(@FILE), '..', 'wads', wad_name)
	wad := load_wad_with_options(path, true, false) or { panic(err) }
	data := wad.read_lump(lump) or { panic(err) }
	genmidi := wad.read_lump('GENMIDI') or { panic(err) }
	return data, genmidi
}

fn music_check_song(song Song) {
	mut notes := 0
	mut channels := map[int]bool{}
	for e in song.events {
		if e.kind == .note_on {
			notes++
			channels[e.channel] = true
		}
	}
	assert notes > 100
	assert channels.len >= 2
	assert song.length > 30 && song.length < 600
	for i in 1 .. song.events.len {
		assert song.events[i].time >= song.events[i - 1].time
	}
}

// Renders seconds of the song and returns the RMS and the peak.
fn music_render_seconds(secs int) (f64, f64) {
	rate := 44100
	mut buf := []f32{len: 1024 * 2}
	mut sum := f64(0)
	mut peak := f64(0)
	mut count := 0
	for _ in 0 .. secs * rate / 1024 {
		for i in 0 .. buf.len {
			buf[i] = 0
		}
		mus_render(mut buf, 1024, rate)
		for s in buf {
			assert !math.is_nan(f64(s))
			sum += f64(s) * f64(s)
			if math.abs(f64(s)) > peak {
				peak = math.abs(f64(s))
			}
			count++
		}
	}
	return math.sqrt(sum / f64(count)), peak
}

fn test_mus_lump_plays() {
	data, genmidi := music_lump('doom1.wad', 'D_E1M1')
	assert mus_load_instruments(genmidi)
	song := mus_parse(data) or { panic('D_E1M1 did not parse') }
	music_check_song(song)
	mus_volume = 8
	mus_play(song, true, 'D_E1M1')
	rms, peak := music_render_seconds(4)
	assert rms > 0.01
	assert peak < 1.0
	mus_stop()
}

fn test_midi_lump_plays() {
	data, genmidi := music_lump('freedoom1.wad', 'D_E1M1')
	assert mus_load_instruments(genmidi)
	song := mus_parse(data) or { panic('Freedoom D_E1M1 did not parse') }
	music_check_song(song)
	mus_play(song, true, 'D_E1M1')
	rms, peak := music_render_seconds(4)
	assert rms > 0.01
	assert peak < 1.0
	mus_stop()
}

fn test_volume_zero_is_silent() {
	data, genmidi := music_lump('doom1.wad', 'D_E1M1')
	assert mus_load_instruments(genmidi)
	song := mus_parse(data) or { panic('D_E1M1 did not parse') }
	mus_volume = 0
	mus_play(song, true, 'D_E1M1')
	rms, _ := music_render_seconds(1)
	assert rms == 0
	mus_volume = 8
	mus_stop()
}

fn test_a_song_loops() {
	mut song := Song{
		length: 0.5
	}
	song.events << MusEvent{0, .note_on, 0, 60, 100}
	song.events << MusEvent{0.4, .note_off, 0, 60, 0}
	data, genmidi := music_lump('doom1.wad', 'D_E1M1')
	_ = data
	assert mus_load_instruments(genmidi)
	mus_play(song, true, 'test')
	music_render_seconds(2)
	assert mus_playing
	mus_stop()
	mus_play(song, false, 'test')
	music_render_seconds(5)
	assert !mus_playing
}

// Each music id names its own lump.
fn test_music_ids_match_their_names() {
	assert music_names[int(MusicEnum.mus_e1m1)] == 'e1m1'
	assert music_names[int(MusicEnum.mus_e4m9)] == 'e4m9'
	assert music_names[int(MusicEnum.mus_inter)] == 'inter'
	assert music_names[int(MusicEnum.mus_victor)] == 'victor'
	assert music_names[int(MusicEnum.mus_runnin)] == 'runnin'
	assert music_names[int(MusicEnum.mus_read_m)] == 'read_m'
	assert music_names[int(MusicEnum.mus_dm2int)] == 'dm2int'
}
