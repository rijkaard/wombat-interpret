inherits spelskil;

function int Q4MA(obj user, obj usedon, int Q5VX, int Q4ID, int Q5NM) {
	int Q5NC = 0x00;
	int Q463;
	int Q4NC;
	if (is_valid_spell_target(usedon)) {
		loc Q4VS = getLocation(user);
		loc there = getLocation(usedon);
		faceHere(user, getDirectionInternal(Q4VS, there));
		if (hasObjVar(this, "magicItemModifier")) {
			int Q52W = getObjVar(this, "magicItemModifier");
			Q4NC = 0x06 * Q52W;
			Q463 = Q52W;
		} else {
			Q4NC = 0x06 * getSkillLevel(user, 0x19) / 0x05 + 0x01;
			Q463 = getSkillLevel(user, 0x19) / 0x0A + 0x01;
		}
		if (!Q4ID) {
			Q463 = 0x00 - Q463;
		}
		if (!apply_stat_effect_if_absent(usedon, Q5VX, Q463, Q4NC)) {
			Q5NC = 0x01;
			display_spell_fizzle_effect(user);
		} else {
			doMobAnimation(usedon, get_stat_gump_icon_id(Q5VX, Q4ID), 0x0A, 0x0F, 0x00, 0x00);
			sfx(there, get_stat_effect_sfx_id(Q5VX, Q4ID), 0x00);
		}
		if (!Q4ID) {
			apply_damage_clamped(user, usedon, 0x00, Q5NM);
			handle_pvp_crime_report(user, usedon, 0x02, Q5NM);
			trigger_spell_effect(user, usedon, Q5NM);
			receiveUnhealthyActionFrom(usedon, user);
		}
	}
	trigger_mana_drain(this);
	return(Q5NC);
}
