inherits spelskil;

function int apply_stat_spell(obj user, obj usedon, int Q5VX, int Q4ID, int Q5NM) {
	int fizzled = 0x00;
	int delta;
	int duration;
	if (is_valid_spell_target(usedon)) {
		loc caster_loc = getLocation(user);
		loc there = getLocation(usedon);
		faceHere(user, getDirectionInternal(caster_loc, there));
		if (hasObjVar(this, "magicItemModifier")) {
			int magic_item_mod = getObjVar(this, "magicItemModifier");
			duration = 0x06 * magic_item_mod;
			delta = magic_item_mod;
		} else {
			duration = 0x06 * getSkillLevel(user, 0x19) / 0x05 + 0x01;
			delta = getSkillLevel(user, 0x19) / 0x0A + 0x01;
		}
		if (!is_up) {
			delta = 0x00 - delta;
		}
		if (!apply_stat_effect_if_absent(usedon, stat_type, delta, duration)) {
			fizzled = 0x01;
			display_spell_fizzle_effect(user);
		} else {
			doMobAnimation(usedon, get_stat_gump_icon_id(stat_type, is_up), 0x0A, 0x0F, 0x00, 0x00);
			sfx(there, get_stat_effect_sfx_id(stat_type, is_up), 0x00);
		}
		if (!is_up) {
			apply_damage_clamped(user, usedon, 0x00, reverse);
			handle_pvp_crime_report(user, usedon, 0x02, reverse);
			trigger_spell_effect(user, usedon, reverse);
			receiveUnhealthyActionFrom(usedon, user);
		}
	}
	trigger_mana_drain(this);
	return(fizzled);
}
