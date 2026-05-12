inherits spelskil;

function int apply_mana_drain(obj user, obj usedon, int Q5NM) {
	int success = 0x00;
	if (is_valid_spell_target(usedon)) {
		success = 0x01;
		loc user_loc = getLocation(user);
		loc there = getLocation(usedon);
		faceHere(user, getDirectionInternal(user_loc, there));
		doMobAnimation(usedon, 0x374A, 0x0A, 0x0F, 0x00, 0x00);
		sfx(there, 0x01F8, 0x00);
		if (!check_magic_resist_no_learn(user, usedon, 0x04)) {
			setCurMana(usedon, 0x00);
			scriptTrig(usedon, 0x01, user);
		}
		apply_damage_clamped(user, usedon, 0x00, is_reflected);
		handle_pvp_crime_report(user, usedon, 0x02, is_reflected);
	}
	trigger_mana_drain(this);
	return(success);
}
