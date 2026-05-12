inherits spelskil;

member int Q5NQ;

member obj Q57L;

member obj Q57M;

function int apply_fireball(obj user, obj usedon, int Q5NM) {
	int success = 0x00;
	if (is_valid_spell_target(usedon)) {
		success = 0x01;
		int damage;
		loc caster_loc = getLocation(user);
		loc there = getLocation(usedon);
		faceHere(user, getDirectionInternal(caster_loc, there));
		sfx(caster_loc, 0x015E, 0x00);
		doMissile_Mob2Mob(user, usedon, 0x36D4, 0x07, 0x00, 0x01);
		Q57M = usedon;
		Q57L = user;
		callback(this, 0x01, 0x19);
		handle_pvp_crime_report(user, usedon, 0x02, reflected);
		Q5NQ = reflected;
	}
	trigger_mana_drain_if_enabled(this, success);
	return(success);
}

trigger callback(0x19) {
	int Q527 = apply_spell_damage(this, Q57L, Q57M, 0x04, Q5NQ);
	trigger_mana_drain(this);
	return(0x00);
}
