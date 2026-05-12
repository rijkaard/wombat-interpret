inherits spelskil;

member int Q5NQ;

member obj Q57L;

member obj Q57M;

member int Q57H;

function int Q4LB(obj user, obj usedon, int Q5NM) {
	int Q5NC = 0x00;
	if (is_valid_spell_target(usedon)) {
		int damage;
		loc Q4VS = getLocation(user);
		loc there = getLocation(usedon);
		faceHere(user, getDirectionInternal(Q4VS, there));
		doMobAnimation(usedon, 0x374A, 0x0A, 0x0F, 0x00, 0x00);
		sfx(there, 0x0213, 0x00);
		int Q4HB = (getIntelligence(user) - getIntelligence(usedon));
		obj Q5A1 = usedon;
		obj Q5A0 = user;
		apply_damage_clamped(user, usedon, 0x00, Q5NM);
		if (Q4HB <= 0x00) {
			Q4HB = (getIntelligence(usedon) - getIntelligence(user));
			doMobAnimation(user, 0x374A, 0x0A, 0x0F, 0x00, 0x00);
			Q5A1 = user;
			Q5A0 = usedon;
		}
		damage = Q4HB / 0x04;
		Q57M = Q5A1;
		Q57H = damage;
		Q57L = Q5A0;
		callback(this, 0x01, 0x19);
		handle_pvp_crime_report(user, usedon, 0x02, Q5NM);
		Q5NQ = Q5NM;
		Q5NC = 0x01;
	} else {
		bark(user, "This spell won't work on that!");
		display_spell_fizzle_effect(user);
	}
	trigger_mana_drain_if_enabled(this, Q5NC);
	return(Q5NC);
}

trigger callback(0x19) {
	int Q527 = Q428(this, Q57H, Q57L, Q57M, 0x08, Q5NQ);
	scriptTrig(Q57M, 0x01, Q57L);
	trigger_mana_drain(this);
	return(0x00);
}
