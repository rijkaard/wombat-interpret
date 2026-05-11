inherits spelskil;

member int Q5NQ;

member obj Q57L;

member obj Q57M;

function int Q4KL(obj user, obj usedon, int Q5NM) {
	int Q5NC = 0x00;
	if (is_valid_spell_target(usedon)) {
		int damage;
		loc Q4VS = getLocation(user);
		loc there = getLocation(usedon);
		faceHere(user, getDirectionInternal(Q4VS, there));
		Q5NC = 0x01;
		doMissile_Mob2Mob(user, usedon, 0x36E4, 0x05, 0x00, 0x00);
		sfx(Q4VS, 0x01E5, 0x00);
		Q57M = usedon;
		Q57L = user;
		handle_pvp_crime_report(user, usedon, 0x02, Q5NM);
		callback(this, 0x01, 0x19);
		Q5NQ = Q5NM;
	}
	trigger_mana_drain_if_enabled(this, Q5NC);
	return(Q5NC);
}

trigger callback(0x19) {
	int Q527 = Q429(this, Q57L, Q57M, 0x01, Q5NQ);
	trigger_mana_drain(this);
	return(0x00);
}
