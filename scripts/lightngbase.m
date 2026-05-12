inherits spelskil;

member int Q5NQ;

member obj Q57L;

member obj Q57M;

function int cast_lightning(obj user, obj usedon, int Q5NM) {
	int success = 0x00;
	if (is_valid_spell_target(usedon)) {
		int damage;
		loc user_loc = getLocation(user);
		loc there = getLocation(usedon);
		faceHere(user, getDirectionInternal(user_loc, there));
		doLightning(usedon);
		sfx(there, 0x29, 0x00);
		Q57M = usedon;
		Q57L = user;
		handle_pvp_crime_report(user, usedon, 0x02, reflected);
		callback(this, 0x01, 0x19);
		Q5NQ = reflected;
		success = 0x01;
	}
	trigger_mana_drain_if_enabled(this, success);
	return(success);
}

trigger callback(0x19) {
	if (!isValid(Q57M)) {
		return(0x00);
	}
	int Q527 = apply_spell_damage(this, Q57L, Q57M, 0x02, Q5NQ);
	trigger_mana_drain(this);
	return(0x00);
}
