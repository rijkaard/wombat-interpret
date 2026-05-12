inherits spelskil;

member int Q5NQ;

member obj Q57L;

member obj Q57M;

member int Q57H;

function int apply_mind_blast(obj user, obj usedon, int Q5NM) {
	int success = 0x00;
	if (is_valid_spell_target(usedon)) {
		int damage;
		loc user_loc = getLocation(user);
		loc there = getLocation(usedon);
		faceHere(user, getDirectionInternal(user_loc, there));
		doMobAnimation(usedon, 0x374A, 0x0A, 0x0F, 0x00, 0x00);
		sfx(there, 0x0213, 0x00);
		int int_diff = (getIntelligence(user) - getIntelligence(usedon));
		obj damage_target = usedon;
		obj damage_source = user;
		apply_damage_clamped(user, usedon, 0x00, is_reflected);
		if (int_diff <= 0x00) {
			int_diff = (getIntelligence(usedon) - getIntelligence(user));
			doMobAnimation(user, 0x374A, 0x0A, 0x0F, 0x00, 0x00);
			damage_target = user;
			damage_source = usedon;
		}
		damage = int_diff / 0x04;
		Q57M = damage_target;
		Q57H = damage;
		Q57L = damage_source;
		callback(this, 0x01, 0x19);
		handle_pvp_crime_report(user, usedon, 0x02, is_reflected);
		Q5NQ = is_reflected;
		success = 0x01;
	} else {
		bark(user, "This spell won't work on that!");
		display_spell_fizzle_effect(user);
	}
	trigger_mana_drain_if_enabled(this, success);
	return(success);
}

trigger callback(0x19) {
	int Q527 = apply_spell_damage_typed(this, Q57H, Q57L, Q57M, 0x08, Q5NQ);
	scriptTrig(Q57M, 0x01, Q57L);
	trigger_mana_drain(this);
	return(0x00);
}
