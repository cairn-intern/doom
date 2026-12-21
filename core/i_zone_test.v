module core

import os

// Zone memory overrides: VDoomZoneMB (or -mb) below the 4 MiB minimum, or
// non-positive, must be rejected by i_zone_base instead of being allocated
// as given. i_error exits the process, so each case runs in a child copy of
// this test binary: the parent checks the child's exit code and output.

const zone_child_env = 'VDOOM_ZONE_TEST_CHILD'

fn zone_child_run(mb string) (int, string) {
	os.setenv('VDoomZoneMB', mb, true)
	os.setenv(zone_child_env, '1', true)
	defer {
		os.unsetenv('VDoomZoneMB')
		os.unsetenv(zone_child_env)
	}
	mut p := os.new_process(os.executable())
	p.set_redirect_stdio()
	p.run()
	p.wait()
	out := p.stdout_slurp()
	code := p.code
	p.close()
	return code, out
}

fn test_zone_mb_override_is_validated() {
	if os.getenv(zone_child_env) == '1' {
		// Child: run the real allocation and report the size. An invalid
		// override never gets here after the fix: i_error exits first.
		z := i_zone_base()
		println('ZONE_SIZE ${z.size}')
		return
	}
	// Below the minimum: rejected (non-zero exit), not a 1 MiB zone.
	mut code, mut out := zone_child_run('1')
	assert code != 0, 'VDoomZoneMB=1 must be rejected, got size output: ${out}'
	assert !out.contains('ZONE_SIZE 1048576')
	// Negative: rejected, not a panic from a negative slice length.
	code, out = zone_child_run('-1')
	assert code != 0, 'VDoomZoneMB=-1 must be rejected'
	assert !out.contains('ZONE_SIZE'), 'negative zone must not allocate: ${out}'
	// Non-numeric parses to 0 in V: rejected as non-positive.
	code, out = zone_child_run('abc')
	assert code != 0, 'VDoomZoneMB=abc must be rejected'
	assert !out.contains('ZONE_SIZE')
	// A valid override still allocates exactly what was asked for.
	code, out = zone_child_run('8')
	assert code == 0, 'VDoomZoneMB=8 must be accepted: ${out}'
	assert out.contains('ZONE_SIZE 8388608')
	// And the default with no override is untouched.
	z := i_zone_base()
	assert z.size == default_ram_mb * 1024 * 1024
}
