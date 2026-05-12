inherits statbase;

function int Q4IS(obj user, obj usedon, int Q5NM) {
	int Q5NC = apply_stat_spell(user, usedon, 0x01, 0x01, Q5NM);
	int Q527 = apply_spell_notoriety(user, usedon, Q5NM, this);
	return(Q5NC);
}
