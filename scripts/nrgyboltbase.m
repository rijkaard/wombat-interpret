inherits spelskil;

member int is_reflected;

member obj caster;

member obj target;

function int launch_energy_bolt(obj user, obj usedon, int Q5NM) {
	int success = 0x00;
	if (is_valid_spell_target(usedon)) {
		loc user_loc = getLocation(user);
		loc there = getLocation(usedon);
		faceHere(user, getDirectionInternal(user_loc, there));
		doMissile_Mob2Mob(user, usedon, 0x379F, 0x07, 0x00, 0x01);
		sfx(user_loc, 0x020A, 0x00);
		target = usedon;
		caster = user;
		callback(this, 0x01, 0x19);
		handle_pvp_crime_report(user, usedon, 0x02, is_reflected);
		is_reflected = is_reflected;
		success = 0x01;
	}
	trigger_mana_drain_if_enabled(this, success);
	return(success);
}

trigger callback(0x19) {
	int Q527 = apply_spell_damage(this, caster, target, 0x02, is_reflected);
	if (isValid(target)) {
		scriptTrig(target, 0x01, caster);
	}
	trigger_mana_drain(this);
	return(0x00);
}
