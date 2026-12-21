module core

// OPL note choice, following Doom's GENMIDI handling: a non-fixed
// percussion instrument sounds at note 60 whatever key triggered it, and
// a fixed-pitch instrument sounds at its fixed note with no note_offset
// applied. Looping waits for the song's length, not its last event.

fn music_test_voice_note(channel int) f64 {
	for v in mus_voices {
		if v.active && v.channel == channel {
			return v.note
		}
	}
	return -1
}

fn test_percussion_and_fixed_pitch_notes() {
	mus_instruments = []GmInstrument{len: 175}
	// Percussion key 38 uses instrument 128 + 38 - 35 = 131: not fixed,
	// so Doom forces note 60; the voice's note_offset still applies.
	mut perc := GmInstrument{}
	perc.voices[0].note_offset = 5
	mus_instruments[131] = perc
	mus_note_on(mus_percussion, 38, 100)
	assert music_test_voice_note(mus_percussion) == 65, 'non-fixed percussion must sound at 60 + offset, got ${music_test_voice_note(mus_percussion)}'

	// A fixed-pitch melodic instrument sounds at its fixed note, and its
	// note_offset is skipped.
	mut fixed_ins := GmInstrument{
		fixed:      true
		fixed_note: 70
	}
	fixed_ins.voices[0].note_offset = 7
	mus_instruments[0] = fixed_ins
	mus_channels[0].program = 0
	mus_note_on(0, 50, 100)
	assert music_test_voice_note(0) == 70, 'fixed instrument must sound at its fixed note with no offset, got ${music_test_voice_note(0)}'

	// An ordinary melodic instrument keeps the key plus offset.
	mut plain := GmInstrument{}
	plain.voices[0].note_offset = 3
	mus_instruments[1] = plain
	mus_channels[1].program = 1
	mus_note_on(1, 50, 100)
	assert music_test_voice_note(1) == 53, 'melodic note must be key + offset, got ${music_test_voice_note(1)}'
}

fn test_looping_waits_for_song_length() {
	mut song := Song{
		length: 2.0
	}
	song.events << MusEvent{0, .note_on, 0, 60, 100}
	song.events << MusEvent{0, .note_off, 0, 60, 0}
	mus_play(song, true, 'test')
	mut buf := []f32{len: 1024 * 2}
	// About one second in: both events are long consumed, but the song
	// is only half over, so playback must not have looped back to 0.
	for _ in 0 .. 44 {
		mus_render(mut buf, 1024, 44100)
	}
	assert mus_playing
	assert mus_pos > 0.5, 'loop restarted before the song ended: pos ${mus_pos}'
	mus_stop()
}
