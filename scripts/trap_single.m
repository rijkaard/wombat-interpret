function int apply_trap_effect(int Q443, obj victim, int Q673, int Q674, int Q675) {
	int damage;
	obj victim_obj = victim;
	string effect_message = effect_type;
	bark(victim_obj, effect_message);
	if ((effect_type == 0x01) || (effect_type == 0x02) || (effect_type == 0x03)) {
		int dice_count = damage_dice_count;
		int dice_sides = damage_dice_sides;
		int damage_mult_local = damage_multiplier;
		damage = damage_mult_local * (dice(dice_count, dice_sides));
	}
	if (effect_type == 0x01) {
		loseHP(victim_obj, damage);
		return(damage);
	}
	if (effect_type == 0x02) {
		int remaining_mana = getCurMana(victim_obj) - damage;
		if (remaining_mana < 0x00) {
			setCurMana(victim_obj, 0x00);
		} else {
			loseMana(victim_obj, damage);
		}
		return(damage);
	}
	if (effect_type == 0x03) {
		bark(victim_obj, "My move should be affected");
		int remaining_fatigue = getCurFatigue(victim_obj) - damage;
		if (remaining_fatigue < 0x00) {
			setCurFatigue(victim_obj, 0x00);
		} else {
			loseFatigue(victim_obj, damage);
		}
		return(damage);
	}
	if (effect_type == 0x04) {
		return(0x00);
	}
	if (effect_type == 0x05) {
		int dest_x = damage_dice_count;
		int dest_y = damage_dice_sides;
		int dest_z = damage_multiplier;
		loc dest_location = dest_x, dest_y, dest_z;
		if (!teleport(victim_obj, dest_location)) {
			return(0x00);
		}
		return(0x01);
	}
	return(0x00);
}
