inherits spelskil;

member int cur_mana;

member int caster_level;

member int initial_hp;

member int prev_hp;

member int max_hp;

member int last_damage_taken;

member int difficulty;

member int magery_difficulty;

member int attack_difficulty;

member int difficulty_roll_min;

member int selected_spell_level;

member int hp_threshold_high;

member int hp_heal_threshold;

member int hp_threshold_low;

member int hp_threshold_critical;

member int adjusted_spell_level;

member int spell_scroll_type;

forward void try_cast_spell(obj caster);

forward int consume_mana_if_available(obj user, int mana_cost);

forward int get_adjusted_spell_level(int selected_spell_level);

forward void pick_and_cast_spell(obj caster);

member list spell_list;

function int calculate_percentage_value(int maxValue, int Q5HW) {
	return((maxValue * percentage) / 0x64);
}

function int calculate_magic_resistance_difficulty() {
	magery_difficulty = 0x00;
	attack_difficulty = 0x00;
	if (cur_mana < 0x4E) {
		magery_difficulty++;
	}
	if (cur_mana < 0x1A) {
		magery_difficulty++;
	}
	if (cur_mana < 0x10) {
		magery_difficulty++;
	}
	if (cur_mana < 0x0A) {
		magery_difficulty++;
	}
	if (cur_mana < 0x06) {
		magery_difficulty++;
	}
	if (caster_level < 0x08) {
		attack_difficulty++;
	}
	if (caster_level < 0x06) {
		attack_difficulty++;
	}
	if (caster_level < 0x05) {
		attack_difficulty++;
	}
	if (caster_level < 0x04) {
		attack_difficulty++;
	}
	if (caster_level < 0x03) {
		attack_difficulty++;
	}
	if (magery_difficulty < attack_difficulty) {
		difficulty = attack_difficulty;
	} else {
		difficulty = magery_difficulty;
	}
	string magery_difficulty_string = magery_difficulty;
	string attack_difficulty_string = attack_difficulty;
	string b = difficulty;
	return(difficulty);
}

function int calculate_combat_difficulty_level() {
	magery_difficulty = 0x00;
	attack_difficulty = 0x00;
	if (cur_mana < 0x4E) {
		magery_difficulty++;
	}
	if (cur_mana < 0x1A) {
		magery_difficulty++;
	}
	if (cur_mana < 0x10) {
		magery_difficulty++;
	}
	if (cur_mana < 0x0A) {
		magery_difficulty++;
	}
	if (cur_mana < 0x06) {
		magery_difficulty++;
	}
	if (cur_mana < 0x04) {
		magery_difficulty++;
	}
	if (caster_level < 0x07) {
		attack_difficulty++;
	}
	if (caster_level < 0x06) {
		attack_difficulty++;
		attack_difficulty++;
	}
	if (caster_level < 0x05) {
		attack_difficulty++;
	}
	if (caster_level < 0x04) {
		attack_difficulty++;
	}
	if (caster_level < 0x03) {
		attack_difficulty++;
	}
	if (caster_level < 0x02) {
		attack_difficulty++;
	}
	if (magery_difficulty < attack_difficulty) {
		difficulty = attack_difficulty;
	} else {
		difficulty = magery_difficulty;
	}
	string magery_difficulty_string = magery_difficulty;
	string attack_difficulty_string = attack_difficulty;
	string b = difficulty;
	return(difficulty);
}

function int calculate_enhanced_difficulty_level() {
	magery_difficulty = 0x00;
	attack_difficulty = 0x00;
	if (cur_mana < 0x34) {
		magery_difficulty++;
	}
	if (cur_mana < 0x10) {
		magery_difficulty++;
	}
	if (caster_level < 0x07) {
		attack_difficulty++;
	}
	if (caster_level < 0x05) {
		attack_difficulty++;
	}
	if (magery_difficulty < attack_difficulty) {
		difficulty = attack_difficulty;
	} else {
		difficulty = magery_difficulty;
	}
	string magery_difficulty_string = magery_difficulty;
	string attack_difficulty_string = attack_difficulty;
	string b = difficulty;
	return(difficulty);
}

function int calculate_simple_difficulty_level() {
	magery_difficulty = 0x00;
	attack_difficulty = 0x00;
	if (cur_mana < 0x06) {
		magery_difficulty++;
	}
	if (caster_level < 0x04) {
		attack_difficulty++;
	}
	if (magery_difficulty < attack_difficulty) {
		difficulty = attack_difficulty;
	} else {
		difficulty = magery_difficulty;
	}
	string magery_difficulty_string = magery_difficulty;
	string attack_difficulty_string = attack_difficulty;
	string b = difficulty;
	return(difficulty);
}

function int pick_offensive_spell_level() {
	selected_spell_level = 0x00;
	if (random(0x00, 0x01) == 0x01) {
		difficulty_roll_min = calculate_combat_difficulty_level();
		selected_spell_level = selected_spell_level + 0x08;
	} else {
		if (cur_mana < 0x06) {
			if (random(0x00, 0x01) == 0x00) {
				selected_spell_level = selected_spell_level + 0x08;
			}
		}
		difficulty_roll_min = calculate_magic_resistance_difficulty();
	}
	selected_spell_level = selected_spell_level + random(difficulty_roll_min, 0x07);
	adjusted_spell_level = get_adjusted_spell_level(selected_spell_level);
	if (adjusted_spell_level == 0x00) {
		return(selected_spell_level);
	}
	return(adjusted_spell_level);
}

function int pick_combat_spell_level() {
	selected_spell_level = 0x08;
	difficulty_roll_min = calculate_combat_difficulty_level();
	selected_spell_level = selected_spell_level + random(difficulty_roll_min, 0x07);
	adjusted_spell_level = get_adjusted_spell_level(selected_spell_level);
	if (adjusted_spell_level == 0x00) {
		return(selected_spell_level);
	}
	return(adjusted_spell_level);
}

function int pick_neutral_spell_level() {
	selected_spell_level = 0x10;
	if (cur_mana < 0x0A) {
		selected_spell_level = 0x0F;
	} else {
		difficulty_roll_min = calculate_enhanced_difficulty_level();
		selected_spell_level = selected_spell_level + random(difficulty_roll_min, 0x02);
	}
	if (caster_level < 0x04) {
		return(0x00 - 0x10);
	}
	adjusted_spell_level = get_adjusted_spell_level(selected_spell_level);
	if (adjusted_spell_level == 0x00) {
		return(selected_spell_level);
	}
	return(adjusted_spell_level);
}

function int pick_good_spell_level() {
	selected_spell_level = 0x13;
	if (cur_mana < 0x04) {
		selected_spell_level = 0x0F;
	} else {
		difficulty_roll_min = calculate_simple_difficulty_level();
		selected_spell_level = selected_spell_level + random(difficulty_roll_min, 0x04);
	}
	if (caster_level < 0x02) {
		return(0x00 - 0x13);
	}
	adjusted_spell_level = get_adjusted_spell_level(selected_spell_level);
	if (adjusted_spell_level == 0x00) {
		return(selected_spell_level);
	}
	return(adjusted_spell_level);
}

function int pick_heal_spell_level() {
	selected_spell_level = 0x18;
	hp_heal_threshold = calculate_percentage_value(max_hp, 0x32);
	if (cur_mana < 0x0C) {
		selected_spell_level = 0x19;
	}
	if (hp_heal_threshold < initial_hp) {
		selected_spell_level = 0x19;
	}
	string spell_level_str = selected_spell_level;
	return(selected_spell_level);
}

function int get_spell_power_threshold() {
	string spell_id_string = selected_spell_level;
	if (caster_level < 0x06) {
		return(0x00);
	}
	return(0x1A);
}

trigger creation {
	initial_hp = getCurHP(this);
	max_hp = getMaxHP(this);
	hp_threshold_high = calculate_percentage_value(max_hp, 0x4B);
	hp_threshold_low = calculate_percentage_value(max_hp, 0x19);
	hp_threshold_critical = calculate_percentage_value(max_hp, 0x0A);
	prev_hp = initial_hp;
	return(0x01);
}

function void pick_and_cast_spell(obj caster) {
	obj target = getFirstVisableTargetInRange(caster, 0x09);
	if (target == NULL()) {
		return();
	}
	loc there = getLocation(target);
	int Q4WB = getCurHP(caster);
	cur_mana = getCurMana(caster);
	int intelligence = getIntelligence(caster);
	if (!hasObjVar(this, "spellCastersLevel")) {
		return();
	}
	caster_level = getObjVar(caster, "spellCastersLevel");
	int Q4Y4;
	if (!getCompileFlag(0x01)) {
		Q4Y4 = getNotoriety(caster);
	} else {
		Q4Y4 = getKarmaLevel(caster);
	}
	int Q5UN;
	int Q5X7;
	int Q4OE;
	int Q4AY;
	int targetType;
	int Q5MQ;
	int Q4GM;
	int neutral;
	int good;
	int heal;
	if (hp_threshold_high <= Q4WB) {
		Q5X7 = 0x01;
	}
	if (hp_threshold_low <= Q4WB) {
		if (Q4WB < hp_threshold_high) {
			Q5X7 = 0x02;
		}
	}
	if (hp_threshold_critical <= Q4WB) {
		if (Q4WB < hp_threshold_low) {
			Q5X7 = 0x03;
		}
	} else {
		Q5X7 = 0x04;
	}
	string Q4XE = hp_threshold_high;
	string Q4XD = hp_threshold_low;
	string Q4XC = hp_threshold_critical;
	string Q4UO = Q4WB;
	string Q5VH = Q5X7;
	Q4OE = 0x00;
	switch(Q5X7) {
	case 0x01
		Q4GM = 0x00;
		break;
	case 0x02
		Q4GM = 0x37;
		neutral = 0x28;
		good = 0x1C;
		heal = 0x03;
		break;
	case 0x03
		Q4GM = 0x50;
		neutral = 0x46;
		good = 0x3C;
		heal = 0x0F;
		break;
	case 0x04
		Q4GM = 0x5F;
		neutral = 0x5A;
		good = 0x55;
		heal = 0x0F;
		break;
	case 0x05
		Q4GM = 0x64;
		neutral = 0x64;
		good = 0x55;
		heal = 0x0F;
		break;
	default
		break;
	}
	list Q4OC = 0x1F4A, 0x03, 0x0A, 0x1F5A, 0x02, 0x1A, 0x1F3E, 0x03, 0x06, 0x1F47, 0x03, 0x0A, 0x1F40, 0x03, 0x06, 0x1F2E, 0x03, 0x02, 0x1F30, 0x03, 0x02, 0x1F34, 0x03, 0x02;
	list Q4GL = 0x1F5F, 0x03, 0x34, 0x1F57, 0x03, 0x1A, 0x1F56, 0x03, 0x1A, 0x1F52, 0x03, 0x10, 0x1F4A, 0x03, 0x0A, 0x1F3E, 0x03, 0x06, 0x1F38, 0x03, 0x04, 0x1F32, 0x03, 0x02;
	list Q5BK = 0x1F61, 0x03, 0x34, 0x1F50, 0x01, 0x10, 0x1F4B, 0x02, 0x0A;
	list Q4U0 = 0x1F3D, 0x01, 0x06, 0x1F3B, 0x01, 0x04, 0x1F3C, 0x01, 0x04, 0x1F36, 0x01, 0x04, 0x1F35, 0x01, 0x04;
	list Q4VN = 0x1F49, 0x01, 0x0A, 0x1F31, 0x01, 0x02;
	list Q4O6 = 0x1F58, 0x01, 0x1A;
	string Q47Q = cur_mana;
	if (cur_mana < 0x02) {
		int Q4AZ = random(0x01, 0x64);
		if (Q4AZ < 0x23) {
			attack(this, target);
			return();
		} else {
			return();
		}
	}
	Q4AY = random(0x00, 0x64);
	if (Q4GM <= Q4AY) {
		if (Q4Y4 < 0x00) {
			Q4OE = pick_offensive_spell_level();
			if (Q4OE < 0x08) {
				spell_scroll_type = Q4OC[Q4OE * 0x03];
				targetType = Q4OC[(Q4OE * 0x03) + 0x01];
				Q5MQ = Q4OC[(Q4OE * 0x03) + 0x02];
			} else {
				Q4OE = (Q4OE - 0x08);
				spell_scroll_type = Q4GL[Q4OE * 0x03];
				targetType = Q4GL[(Q4OE * 0x03) + 0x01];
				Q5MQ = Q4GL[(Q4OE * 0x03) + 0x02];
			}
		} else {
			Q4OE = (pick_combat_spell_level() - 0x08);
			spell_scroll_type = Q4GL[Q4OE * 0x03];
			targetType = Q4GL[(Q4OE * 0x03) + 0x01];
			Q5MQ = Q4GL[(Q4OE * 0x03) + 0x02];
		}
	}
	if (neutral <= Q4AY) {
		if (Q4AY < Q4GM) {
			Q4OE = (pick_neutral_spell_level() - 0x10);
			if (Q4OE == (0x00 - 0x10)) {
				pick_and_cast_spell(this);
				return();
			}
			spell_scroll_type = Q5BK[Q4OE * 0x03];
			targetType = Q5BK[(Q4OE * 0x03) + 0x01];
			Q5MQ = Q5BK[(Q4OE * 0x03) + 0x02];
		}
	}
	if (good <= Q4AY) {
		if (Q4AY < neutral) {
			Q4OE = (pick_good_spell_level() - 0x13);
			if (Q4OE == (0x00 - 0x13)) {
				pick_and_cast_spell(this);
				return();
			}
			spell_scroll_type = Q4U0[Q4OE * 0x03];
			targetType = Q4U0[(Q4OE * 0x03) + 0x01];
			Q5MQ = Q4U0[(Q4OE * 0x03) + 0x02];
		}
	}
	if (heal <= Q4AY) {
		if (Q4AY < good) {
			Q4OE = (pick_heal_spell_level() - 0x18);
			spell_scroll_type = Q4VN[Q4OE * 0x03];
			targetType = Q4VN[(Q4OE * 0x03) + 0x01];
			Q5MQ = Q4VN[(Q4OE * 0x03) + 0x02];
		}
	} else {
		Q4OE = (get_spell_power_threshold() - 0x1A);
		if (Q4OE == (0x00 - 0x1A)) {
			pick_and_cast_spell(this);
			return();
		}
		spell_scroll_type = Q4O6[Q4OE * 0x03];
		targetType = Q4O6[(Q4OE * 0x03) + 0x01];
		Q5MQ = Q4O6[(Q4OE * 0x03) + 0x02];
	}
	obj scroll = createGlobalObjectIn(spell_scroll_type, caster);
	if (scroll == NULL()) {
		return();
	}
	obj Q4GD;
	loc Q4GE;
	if (consume_mana_if_available(caster, Q5MQ) == 0x00) {
		deleteObject(scroll);
		list Q5DR;
		shortcallback(this, 0x01, 0x48);
		return();
	}
	setObjVar(scroll, "user", caster);
	string Q65H = targetType;
	switch(targetType) {
	case 0x01
		Q4GD = caster;
		setObjVar(scroll, "target", Q4GD);
		break;
	case 0x02
		Q4GD = target;
		setObjVar(scroll, "target", Q4GD);
		break;
	case 0x03
		Q4GD = target;
		setObjVar(scroll, "target", Q4GD);
		break;
	default
	}
	shortcallback(scroll, 0x00, 0x49);
	callback(caster, 0x03, 0x48);
	return();
}

function void try_cast_spell(obj caster) {
	if (getNumTargets(caster) <= 0x00) {
		return();
	}
	pick_and_cast_spell(caster);
	return();
}

function int on_attacked(obj me, obj attacker) {
	int unused;
	last_damage_taken = prev_hp - getCurHP(me);
	prev_hp = getCurHP(me);
	schedule_random_callback(this, 0x2D, 0x06, 0x0C);
	return(0x00);
}

trigger gotattacked {
	return(on_attacked(this, attacker));
}

trigger washit {
	return(on_attacked(this, attacker));
}

function int consume_mana_if_available(obj user, int mana_cost) {
	if (mana_cost > (getCurMana(this))) {
		return(0x00);
	}
	loseMana(this, mana_cost);
	return(0x01);
	return(0x00);
}

function int get_adjusted_spell_level(int selected_spell_level) {
	obj target = getFirstVisableTargetInRange(this, 0x09);
	if (target == NULL()) {
		return(spell_level);
	}
	int adjusted_level;
	switch(spell_level) {
	case 0x04
		if (hasScript(target, "poisoned")) {
			adjusted_level = 0x0D;
		}
		break;
	case 0x05
		if (hasScript(target, "dexdown")) {
			adjusted_level = 0x0F;
		}
		break;
	case 0x06
		if (hasScript(target, "intdown")) {
			adjusted_level = 0x0F;
		}
		break;
	case 0x07
		if (hasScript(target, "strdown")) {
			adjusted_level = 0x0F;
		}
		break;
	case 0x0B
		if (hasScript(target, "rempara")) {
			adjusted_level = 0x0C;
		}
		break;
	case 0x11
		if (hasScript(this, "reflctor")) {
			adjusted_level = 0x12;
		}
		break;
	case 0x14
		if (hasScript(this, "remprtct")) {
			adjusted_level = 0x19;
		}
		break;
	case 0x15
		if (hasScript(this, "strup")) {
			adjusted_level = 0x19;
		}
		break;
	case 0x16
		if (hasScript(this, "intup")) {
			adjusted_level = 0x19;
		}
		break;
	case 0x17
		if (hasScript(this, "dexup")) {
			adjusted_level = 0x19;
		}
		break;
	default
		adjusted_level = 0x00;
	}
	return(adjusted_level);
}

trigger callback(0x48) {
	schedule_random_callback(this, 0x2D, 0x06, 0x0C);
	return(0x01);
}

trigger callback(0x2D) {
	try_cast_spell(this);
	return(0x01);
}
