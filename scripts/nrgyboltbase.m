inherits spelskil;

member int Q5NQ;

member obj Q57L;

member obj Q57M;

function int launch_energy_bolt(obj user, obj usedon, int Q5NM) {
	int success = 0x00;
	if (is_valid_spell_target(usedon)) {
		loc user_loc = getLocation(user);
		loc there = getLocation(usedon);
		faceHere(user, getDirectionInternal(user_loc, there));
		doMissile_Mob2Mob(user, usedon, 0x379F, 0x07, 0x00, 0x01);
		sfx(user_loc, 0x020A, 0x00);
		Q57M = usedon;
		Q57L = user;
		callback(this, 0x01, 0x19);
		handle_pvp_crime_report(user, usedon, 0x02, is_reflected);
		Q5NQ = is_reflected;
		success = 0x01;
	}
	trigger_mana_drain_if_enabled(this, success);
	return(success);
}

trigger callback(0x19) {
	int Q527 = apply_spell_damage(this, Q57L, Q57M, 0x02, Q5NQ);
	if (isValid(Q57M)) {
		scriptTrig(Q57M, 0x01, Q57L);
	}
	trigger_mana_drain(this);
	return(0x00);
}
