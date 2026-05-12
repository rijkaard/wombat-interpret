inherits sk_table;

member int gold_total;

member int reagent_total;

member int item_total;

forward int Q4CB(obj it, list Q514);

function int is_gold_coin_type(obj Q68D) {
	int item_type_id = getObjType(item_obj);
	if (item_type_id == 0x0EED) {
		return(0x01);
	}
	return(0x00);
}

function int is_item_type_in_range_0f78_0f91(obj Q68D) {
	int item_type_id = getObjType(item_obj);
	if ((item_type_id >= 0x0F78) && (item_type_id <= 0x0F91)) {
		return(0x01);
	}
	return(0x00);
}

function int is_item_type_in_range_1be3_1bfa(obj Q68D) {
	int item_type_id = getObjType(item_obj);
	if ((item_type_id >= 0x1BE3) && (item_type_id <= 0x1BFA)) {
		return(0x01);
	}
	return(0x00);
}

function int Q4CA(obj Q68D) {
	if (is_item_type_in_range_0f78_0f91(Q68D)) {
		reagent_total = reagent_total + getQuantity(Q68D);
		if (reagent_total > 0x00013880) {
			return(0x01);
		}
	}
	if (is_gold_coin_type(Q68D)) {
		gold_total = gold_total + getQuantity(Q68D);
		if (gold_total > 0x00061A80) {
			return(0x01);
		}
	}
	if (is_item_type_in_range_1be3_1bfa(Q68D)) {
		item_total = item_total + getQuantity(Q68D);
		if (item_total > 0x2710) {
			return(0x01);
		}
	}
	if (isContainer(Q68D)) {
		list Q4E4;
		getContents(Q4E4, Q68D);
		if (Q4CB(Q68D, Q4E4)) {
			return(0x01);
		}
	}
	return(0x00);
}

function int Q4CB(obj it, list Q514) {
	obj Q68D;
	int num = numInList(Q514);
	for (int i = 0x00; i < num; i++) {
		Q68D = Q514[i];
		if (Q4CA(Q68D)) {
			return(0x01);
		}
	}
	return(0x00);
}

function int Q4BM(obj it) {
	if (isMobile(it)) {
		list Q4O4;
		getEquipment(Q4O4, it);
		obj bank = getItemAtSlot(it, 0x1D);
		if (bank != NULL()) {
			appendToList(Q4O4, bank);
		}
		if (Q4CB(it, Q4O4)) {
			return(0x01);
		}
	}
	if (isContainer(it)) {
		list Q4E4;
		getContents(Q4E4, it);
		if (Q4CB(it, Q4E4)) {
			return(0x01);
		}
	}
	if (!isMobile(it)) {
		if (Q4CA(it)) {
			return(0x01);
		}
	}
	return(0x00);
}

function int is_character_stats_invalid(obj Q68S) {
	int s = getRealStrength(target_player);
	int d = getRealDexterity(target_player);
	int i = getRealIntelligence(target_player);
	int base_stats_total = abs(s) + abs(d) + abs(i);
	int strength_mod_abs = abs(getStatMod(target_player, 0x00));
	int dexterity_mod_abs = abs(getStatMod(target_player, 0x01));
	int intelligence_mod_abs = abs(getStatMod(target_player, 0x02));
	int stat_mods_total = strength_mod_abs + dexterity_mod_abs + intelligence_mod_abs;
	if ((s < 0x00) || (d < 0x00) || (i < 0x00) || (s > 0x69) || (d > 0x69) || (i > 0x69) || (base_stats_total > 0xEB)) {
		return(0x01);
	}
	if ((strength_mod_abs > 0x0F) || (dexterity_mod_abs > 0x0F) || (intelligence_mod_abs > 0x0F) || (stat_mods_total > 0x28)) {
		return(0x01);
	}
	int cumulative_raw_skills = 0x00;
	int cumulative_skill_mods = 0x00;
	for (int skill_index = 0x00; skill_index < 0x2E; skill_index++) {
		int raw_skill_value = getSkillLevelNoStatNoMod(target_player, skill_index);
		int raw_skill_value_abs = abs(raw_skill_value);
		int skill_modifier_value = getSkillMod(target_player, skill_index);
		int skill_modifier_value_abs = abs(skill_modifier_value);
		if ((raw_skill_value < 0x00) || (raw_skill_value > 0x041A) || (skill_modifier_value_abs > 0x012C)) {
			return(0x01);
		}
		cumulative_raw_skills = cumulative_raw_skills + raw_skill_value_abs;
		cumulative_skill_mods = cumulative_skill_mods + skill_modifier_value_abs;
	}
	if ((cumulative_raw_skills > 0x1BBC) || (cumulative_skill_mods > 0x01F4)) {
		return(0x01);
	}
	return(0x00);
}

trigger creation {
	if ((!isEditing(this)) && (!hasObjVar(this, "checked"))) {
		string Q56O;
		int Q4QI;
		if (Q4BM(this)) {
			Q4QI = 0x01;
			Q56O = "autocheck: possible duper";
		}
		if (Q4QI) {
			if (getGMCallStatus()) {
				addHelpRequestToQueue(this, 0x01, 0x00, Q56O);
			} else {
				int Q450 = getAccountNum(this);
				int Q4B9 = getCharacterNum(this);
				string name = getName(this);
				logEntry(Q450, Q4B9, this, name, "cheating", "cheater", Q56O);
			}
		}
	}
	detachScript(this, "duperfind");
	return(0x01);
}
