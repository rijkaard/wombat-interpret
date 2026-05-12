inherits spelskil;

member int reflected;

member obj caster;

member obj target;

function int apply_explosion(obj user, obj usedon, int Q5NM) {
	int success = 0x00;
	if (is_valid_spell_target(usedon)) {
		success = 0x01;
		int damage;
		loc caster_loc = getLocation(user);
		loc there = getLocation(usedon);
		faceHere(user, getDirectionInternal(caster_loc, there));
		doMobAnimation(usedon, 0x36BD, 0x14, 0x0A, 0x00, 0x00);
		sfx(there, 0x0207, 0x00);
		target = usedon;
		caster = user;
		callback(this, 0x03, 0x19);
		reflected = reflected;
		handle_pvp_crime_report(user, usedon, 0x02, reflected);
	}
	trigger_mana_drain_if_enabled(this, success);
	return(success);
}

trigger callback(0x19) {
	int Q527 = apply_spell_damage(this, caster, target, 0x04, reflected);
	trigger_mana_drain(this);
	return(0x00);
}
