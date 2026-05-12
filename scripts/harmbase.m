inherits spelskil;

function int Q4K8(obj user, obj usedon, int Q5NM) {
	int Q5NC = 0x00;
	if (is_valid_spell_target(usedon)) {
		Q5NC = 0x01;
		loc Q4VS = getLocation(user);
		loc there = getLocation(usedon);
		faceHere(user, getDirectionInternal(Q4VS, there));
		doMobAnimation(usedon, 0x374A, 0x0A, 0x0F, 0x00, 0x00);
		sfx(there, 0x01F1, 0x00);
		int Q527 = apply_spell_damage(this, user, usedon, 0x01, Q5NM);
		handle_pvp_crime_report(user, usedon, 0x02, Q5NM);
	}
	trigger_mana_drain(this);
	return(Q5NC);
}
