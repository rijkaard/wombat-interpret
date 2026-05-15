inherits spelskil;

member int reflected;

member obj spell_caster;

member obj spell_target;

function int apply_flame_strike(obj user, obj usedon, int is_reflected_flag) {
	int success = 0x00;
	if (is_targetable_mobile(usedon)) {
		success = 0x01;
		loc caster_loc = getLocation(user);
		loc there = getLocation(usedon);
		faceHere(user, getDirectionInternal(caster_loc, there));
		doMobAnimation(usedon, 0x3709, 0x0A, 0x1E, 0x01, 0x00);
		sfx(there, 0x0208, 0x00);
		spell_target = usedon;
		spell_caster = user;
		report_obj_aggression(user, usedon, 0x02, is_reflected_flag);
		callback(this, 0x01, 0x19);
		reflected = is_reflected_flag;
	}
	schedule_cleanup_if_miss(this, success);
	return(success);
}

trigger callback(0x19) {
	int dmg = apply_spell_damage(this, spell_caster, spell_target, 0x04, reflected);
	scriptTrig(spell_target, 0x01, spell_caster);
	schedule_cleanup(this);
	return(0x00);
}
