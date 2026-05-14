inherits statbase;

function int apply_weaken_spell(obj user, obj usedon, int Q5NM) {
	int fizzled = apply_stat_spell(user, usedon, 0x00, 0x00, reverse);
	return(fizzled);
}
