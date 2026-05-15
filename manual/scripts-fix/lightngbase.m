inherits spelskil;

member int reflected;

member obj spell_caster;

member obj spell_target;

function int cast_lightning(obj user, obj usedon, int is_reflected_flag) {
	int success = 0x00;
	if (is_targetable_mobile(usedon)) {
		int damage;
		loc user_loc = getLocation(user);
		loc there = getLocation(usedon);
		faceHere(user, getDirectionInternal(user_loc, there));
		doLightning(usedon);
		sfx(there, 0x29, 0x00);
		spell_target = usedon;
		spell_caster = user;
		report_obj_aggression(user, usedon, 0x02, is_reflected_flag);
		callback(this, 0x01, 0x19);
		reflected = is_reflected_flag;
		success = 0x01;
	}
	schedule_cleanup_if_miss(this, success);
	return(success);
}

trigger callback(0x19) {
	if (!isValid(spell_target)) {
		return(0x00);
	}
	int dmg = apply_spell_damage(this, spell_caster, spell_target, 0x02, reflected);
	schedule_cleanup(this);
	return(0x00);
}
