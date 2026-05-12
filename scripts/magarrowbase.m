inherits spelskil;

member int reflected;

member obj caster;

member obj target;

function int cast_magic_arrow(obj user, obj usedon, int Q5NM) {
	int success = 0x00;
	if (is_valid_spell_target(usedon)) {
		int damage;
		loc user_loc = getLocation(user);
		loc there = getLocation(usedon);
		faceHere(user, getDirectionInternal(user_loc, there));
		success = 0x01;
		doMissile_Mob2Mob(user, usedon, 0x36E4, 0x05, 0x00, 0x00);
		sfx(user_loc, 0x01E5, 0x00);
		target = usedon;
		caster = user;
		handle_pvp_crime_report(user, usedon, 0x02, reflected);
		callback(this, 0x01, 0x19);
		reflected = reflected;
	}
	trigger_mana_drain_if_enabled(this, success);
	return(success);
}

trigger callback(0x19) {
	int Q527 = apply_spell_damage(this, caster, target, 0x01, reflected);
	trigger_mana_drain(this);
	return(0x00);
}
