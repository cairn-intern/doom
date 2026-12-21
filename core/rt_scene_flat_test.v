module core

import math

// Issue #10: ray-traced flats were mirrored along Y. The software renderer
// maps a flat's yfrac from -viewy (core/r_plane.v), so the RT flat UVs must
// use -y, not +y.

fn rt_flat_f32(b []u8, off int) f32 {
	bits := u32(b[off]) | (u32(b[off + 1]) << 8) | (u32(b[off + 2]) << 16)
		| (u32(b[off + 3]) << 24)
	return math.f32_from_bits(bits)
}

fn test_rt_flat_uv_negates_y() {
	sec := Sector{
		floorheight:   0
		ceilingheight: Fixed(128 << 16)
		floorpic:      3
		ceilingpic:    4
		lightlevel:    160
	}
	mut sb := RtSceneBuild{
		palette: []u8{len: 768}
	}
	sb.flat_ids[3] = 33
	sb.flat_ids[4] = 44
	poly := [
		RtPt{
			x: 0
			y: 0
		},
		RtPt{
			x: 128
			y: 0
		},
		RtPt{
			x: 128
			y: 128
		},
	]
	rt_sc_emit_flat_poly(mut sb, poly, &sec)
	// Two triangles (floor, ceiling), 48 bytes of meta each. Meta layout:
	// tex, light, nx, ny, nz, then three uv pairs, then flags. In the
	// first (floor) triangle, vertex c is (128, 128): its v coordinate is
	// the 11th value, byte offset 40, and must be -128/64 = -2, not +2.
	assert sb.meta.len >= 48, 'expected at least one flat triangle'
	vc := rt_flat_f32(sb.meta, 40)
	assert vc == -2.0, 'flat v for y=128 should be -2.0, got ${vc}'
	// Same for the ceiling triangle (second 48-byte meta block).
	assert sb.meta.len >= 96, 'expected a ceiling triangle too'
	vc2 := rt_flat_f32(sb.meta, 48 + 40)
	assert vc2 == -2.0, 'ceiling flat v for y=128 should be -2.0, got ${vc2}'
}
