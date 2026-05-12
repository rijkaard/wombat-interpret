inherits sndfx;

function int calculate_spell_cast_time_ms(int Q52T) {
	return((circle_level - 0x01) * 0x03E8 / 0x07);
}

function void animate_spell_casting(obj user, int Q68O) {
	int item_type_id = getObjType(user);
	if (item_type_id < 0xC8) {
		if (item_type_id == 0x16) {
			animateMobile(user, 0x04 + cast_type - 0x01, 0x04, 0x01, 0x00, 0x00);
			return();
		}
		if ((item_type_id != 0x18) && (item_type_id != 0x09) && (item_type_id != 0x0A) && (item_type_id != 0x04)) {
			return();
		}
		switch(cast_type) {
		case 0x01
			animateMobile(user, 0x0C, 0x07, 0x01, 0x00, 0x00);
			break;
		case 0x02
		case 0x03
			animateMobile(user, 0x0D, 0x07, 0x01, 0x00, 0x00);
			break;
		}
	} else {
		if (item_type_id >= 0x0190) {
			if (getItemAtSlot(user, 0x19) != NULL()) {
				return();
			}
			switch(cast_type) {
			case 0x01
				animateMobile(user, 0x10, 0x07, 0x01, 0x00, 0x00);
				break;
			case 0x02
			case 0x03
				animateMobile(user, 0x11, 0x06, 0x01, 0x00, 0x00);
				break;
			}
		}
	}
	return();
}

function int is_weapon_type(obj it) {
	int obj_type = getObjType(it);
	if ((obj_type < 0x1F2D) || (obj_type > 0x1F6C)) {
		return(0x00);
	}
	return(0x01);
}

function int is_specific_object(obj it) {
	if (!isValid(it)) {
		return(0x00)}
	if (getObjType(it) == 0x0EFA) {
		return(0x01);
	}
	return(0x00);
}

function int is_scroll(obj it) {
	if (is_weapon_type(it)) {
		obj container = containedBy(it);
		if (container == NULL()) {
			return(0x01);
		}
		if (!is_specific_object(container)) {
			return(0x01);
		}
	}
	return(0x00);
}

function int isScroll() {
	return(is_scroll(this));
}

function int check_sufficient_mana(obj user, int Q4EF) {
	if (required_mana > (getCurMana(user))) {
		barkToHued(user, user, 0x22, "Insufficient mana for this spell.");
		return(0x00);
	}
	return(0x01);
}

function int get_spell_index_from_item(obj it) {
	int num = getMiscData(it) - 0x01;
	return(num);
}

function int increment_spell_circle(int Q5UX) {
	return(spell_circle_id + 0x01);
}

function int get_spell_circle(obj Q4XN) {
	int circle = 0x02;
	if (is_weapon_type(spell_item)) {
		circle = (get_spell_index_from_item(spell_item) / 0x08) + 0x01;
	}
	return(circle);
}

function int calculate_spell_difficulty(int num) {
	return((num / 0x08) + 0x01);
}

function int get_spell_mana_cost(int Q52T) {
	int required_mana = 0x00;
	switch(circle_level) {
	case 0x01
		required_mana = 0x04;
		break;
	case 0x02
		required_mana = 0x06;
		break;
	case 0x03
		required_mana = 0x09;
		break;
	case 0x04
		required_mana = 0x0B;
		break;
	case 0x05
		required_mana = 0x0E;
		break;
	case 0x06
		required_mana = 0x14;
		break;
	case 0x07
		required_mana = 0x28;
		break;
	case 0x08
		required_mana = 0x32;
		break;
	}
	return(required_mana);
}

function int is_hand_free(obj it) {
	if (it == NULL()) {
		return(0x01);
	}
	if (is_specific_object(it)) {
		return(0x01);
	}
	return(0x00);
}

function int validate_cast_prereqs(obj user, int Q55B) {
	obj rightHand = getItemAtSlot(user, 0x01);
	obj leftHand = getItemAtSlot(user, 0x02);
	if (!is_hand_free(rightHand)) {
		barkToHued(user, user, 0x22, "Your hands must be free to cast spells.");
		return(0x00);
	}
	if (getCompileFlag(0x01)) {
		if (!is_hand_free(leftHand)) {
			barkToHued(user, user, 0x22, "Your hands must be free to cast spells.");
			return(0x00);
		}
	} else {
		if ((!isUsingVirtueShield(user)) && (!is_hand_free(leftHand))) {
			barkToHued(user, user, 0x22, "Your hands must be free to cast spells.");
			return(0x00);
		}
	}
	if (!check_sufficient_mana(user, mana_cost)) {
		barkToHued(user, user, 0x22, "Not enough mana to cast this spell.");
		return(0x00);
	}
	if (isDead(user)) {
		return(0x00);
	}
	return(0x01);
}

function int check_cast_conditions(obj user, loc usedon, int Q55B) {
	loc caster_loc = getLocation(user);
	if ((!areSpellsOkay(usedon)) || (!areSpellsOkay(caster_loc))) {
		barkToHued(user, user, 0x22, "You can not cast spells here.");
		return(0x00);
	}
	return(validate_cast_prereqs(user, mana_cost));
}

function int attempt_spell_cast(obj user, loc usedon, int Q5UX, int Q50V) {
	if (isPlayer(user)) {
		if (hasObjVar(user, "spellCastersLevel")) {
			removeObjVar(user, "spellCastersLevel");
		}
	}
	remove_invis_and_hidesk(user, 0x00);
	int circle = calculate_spell_difficulty(spell_index);
	int mana_cost = get_spell_mana_cost(circle);
	if (!check_cast_conditions(user, usedon, mana_cost)) {
		return(0x00);
	}
	int circle_reduction = 0x00;
	if (from_scroll) {
		circle_reduction = 0x02;
	}
	int cast_time_ms = calculate_spell_cast_time_ms(circle - circle_reduction);
	if (testAndLearnSkill(user, 0x19, cast_time_ms, 0x28) <= 0x00) {
		return(0x00);
	}
	loseMana(user, mana_cost);
	return(0x01);
}

function int try_cast_spell(obj user, loc usedon, obj Q5UY) {
	int from_scroll = is_scroll(spell_item);
	int spell_index = get_spell_index_from_item(spell_item);
	return(attempt_spell_cast(user, usedon, spell_index, from_scroll));
}

function int consume_spell_reagents(obj user, list Q5BD) {
	int current_reagent_type = 0x00;
	int insufficient_reagents_flag = 0x00;
	for (int reagent_index = 0x00; (reagent_index < numInList(Q5BD)) && (insufficient_reagents_flag == 0x00); reagent_index++) {
		current_reagent_type = Q5BD[reagent_index];
		if (getGeneric(user, current_reagent_type) <= 0x00) {
			insufficient_reagents_flag = 0x01;
			break;
		}
	}
	if (insufficient_reagents_flag == 0x01) {
		if (isPlayer(user)) {
			barkToHued(user, user, 0x22, "More reagents are needed for this spell.");
		}
		return(0x00);
	} else {
		for (int consumption_index = 0x00; consumption_index < numInList(Q5BD); consumption_index++) {
			current_reagent_type = Q5BD[consumption_index];
			destroyGeneric(user, current_reagent_type, 0x01);
		}
		return(0x01);
	}
	if (isPlayer(user)) {
		bark(user, "BUG! Please report: Invalid takeReagent return.");
	}
	return(0x00);
}

function void display_spell_fizzle_effect(obj user) {
	if (isPlayer(user)) {
		barkTo(user, user, "The spell fizzles.");
	}
	doMobAnimation(user, 0x3735, 0x06, 0x1E, 0x00, 0x00);
	sfx(getLocation(user), 0x5C, 0x00);
	return();
}

function obj create_object_at_good_z(int Q5F8, loc place) {
	int object_height = getTileHeight(obj_type);
	int upper_z_bound = getZ(place) + 0x10;
	int lower_z_bound = getZ(place) - 0x10;
	setZ(place, findGoodZ(place, lower_z_bound, upper_z_bound, object_height, 0x01));
	if (getZ(place) != (0x00 - 0x80)) {
		return(createGlobalObjectAt(obj_type, place));
	}
	return(NULL());
}

function int check_wall_in_z_range(loc where, int Q4VQ) {
	list objects_in_range;
	int base_z = getZ(where);
	int max_z = base_z + z_range;
	getObjectsAtInZRange(objects_in_range, where, base_z, max_z);
	int num = numInList(objects_in_range);
	obj it;
	for (int i = 0x00; i < num; i++) {
		it = objects_in_range[i];
		if (hasScript(it, "crtwall")) {
			return(0x01);
		}
	}
	return(0x00);
}

function obj create_object_if_no_wall(int Q5F8, loc place) {
	int tile_height = getTileHeight(obj_type);
	int upper_z = getZ(place) + 0x10;
	int lower_z = getZ(place) - 0x10;
	setZ(place, findGoodZ(place, lower_z, upper_z, tile_height, 0x01));
	if (getZ(place) != (0x00 - 0x80)) {
		if (!check_wall_in_z_range(place, tile_height)) {
			return(createGlobalObjectAt(obj_type, place));
		}
	}
	return(NULL());
}

function void populate_spell_reagents(list Q5LQ, int Q5UT) {
	switch(spell_id) {
	case 0x00
		reagent_list = 0x0F7B, 0x0F88;
		break;
	case 0x01
		reagent_list = 0x0F84, 0x0F85, 0x0F86;
		break;
	case 0x02
		reagent_list = 0x0F85, 0x0F88;
		break;
	case 0x03
		reagent_list = 0x0F84, 0x0F85, 0x0F8D;
		break;
	case 0x04
		reagent_list = 0x0F7A, 0x0F88;
		break;
	case 0x05
		reagent_list = 0x0F8D, 0x0F8C;
		break;
	case 0x06
		reagent_list = 0x0F84, 0x0F8C, 0x0F8D;
		break;
	case 0x07
		reagent_list = 0x0F84, 0x0F88;
		break;
	case 0x08
		reagent_list = 0x0F7B, 0x0F86;
		break;
	case 0x09
		reagent_list = 0x0F86, 0x0F88;
		break;
	case 0x0A
		reagent_list = 0x0F84, 0x0F85;
		break;
	case 0x0B
		reagent_list = 0x0F88, 0x0F8D;
		break;
	case 0x0C
		reagent_list = 0x0F84, 0x0F8C, 0x0F8D;
		break;
	case 0x0D
		reagent_list = 0x0F7B, 0x0F8C;
		break;
	case 0x0E
		reagent_list = 0x0F84, 0x0F85, 0x0F8C;
		break;
	case 0x0F
		reagent_list = 0x0F86, 0x0F88;
		break;
	case 0x10
		reagent_list = 0x0F84, 0x0F86;
		break;
	case 0x11
		reagent_list = 0x0F7A, 0x0F8C;
		break;
	case 0x12
		reagent_list = 0x0F8C, 0x0F7B, 0x0F84;
		break;
	case 0x13
		reagent_list = 0x0F88;
		break;
	case 0x14
		reagent_list = 0x0F7B, 0x0F86;
		break;
	case 0x15
		reagent_list = 0x0F7B, 0x0F86;
		break;
	case 0x16
		reagent_list = 0x0F7B, 0x0F8C;
		break;
	case 0x17
		reagent_list = 0x0F7B, 0x0F84;
		break;
	case 0x18
		reagent_list = 0x0F84, 0x0F85, 0x0F86;
		break;
	case 0x19
		reagent_list = 0x0F84, 0x0F85, 0x0F86, 0x0F8C;
		break;
	case 0x1A
		reagent_list = 0x0F84, 0x0F88, 0x0F8C;
		break;
	case 0x1B
		reagent_list = 0x0F7A, 0x0F8D, 0x0F8C;
		break;
	case 0x1C
		reagent_list = 0x0F84, 0x0F85, 0x0F86, 0x0F8D;
		break;
	case 0x1D
		reagent_list = 0x0F7A, 0x0F86, 0x0F8C;
		break;
	case 0x1E
		reagent_list = 0x0F7A, 0x0F86, 0x0F8D;
		break;
	case 0x1F
		reagent_list = 0x0F7A, 0x0F7B, 0x0F86;
		break;
	case 0x20
		reagent_list = 0x0F7A, 0x0F86, 0x0F88;
		break;
	case 0x21
		reagent_list = 0x0F84, 0x0F7A, 0x0F8D, 0x0F8C;
		break;
	case 0x22
		reagent_list = 0x0F7B, 0x0F84, 0x0F88;
		break;
	case 0x23
		reagent_list = 0x0F84, 0x0F86, 0x0F8D;
		break;
	case 0x24
		reagent_list = 0x0F7A, 0x0F86, 0x0F88, 0x0F8C;
		break;
	case 0x25
		reagent_list = 0x0F84, 0x0F86, 0x0F8D;
		break;
	case 0x26
		reagent_list = 0x0F7A, 0x0F88, 0x0F8D;
		break;
	case 0x27
		reagent_list = 0x0F7B, 0x0F86, 0x0F8D;
		break;
	case 0x28
		reagent_list = 0x0F84, 0x0F86, 0x0F8C;
		break;
	case 0x29
		reagent_list = 0x0F7A, 0x0F88;
		break;
	case 0x2A
		reagent_list = 0x0F7A, 0x0F86, 0x0F8C;
		break;
	case 0x2B
		reagent_list = 0x0F7B, 0x0F88;
		break;
	case 0x2C
		reagent_list = 0x0F7A, 0x0F7B, 0x0F86;
		break;
	case 0x2D
		reagent_list = 0x0F84, 0x0F86, 0x0F88, 0x0F8C;
		break;
	case 0x2E
		reagent_list = 0x0F7A, 0x0F85, 0x0F8D;
		break;
	case 0x2F
		reagent_list = 0x0F7B, 0x0F8C;
		break;
	case 0x30
		reagent_list = 0x0F7A, 0x0F7B, 0x0F86, 0x0F8C;
		break;
	case 0x31
		reagent_list = 0x0F7A, 0x0F86, 0x0F8D, 0x0F8C;
		break;
	case 0x32
		reagent_list = 0x0F8D, 0x0F8C;
		break;
	case 0x33
		reagent_list = 0x0F7A, 0x0F86, 0x0F8C;
		break;
	case 0x34
		reagent_list = 0x0F86, 0x0F7A, 0x0F7B, 0x0F8D;
		break;
	case 0x35
		reagent_list = 0x0F7A, 0x0F84, 0x0F86, 0x0F8C;
		break;
	case 0x36
		reagent_list = 0x0F7B, 0x0F8D, 0x0F86, 0x0F8C;
		break;
	case 0x37
		reagent_list = 0x0F7B, 0x0F86, 0x0F8D;
		break;
	case 0x38
		reagent_list = 0x0F7B, 0x0F85, 0x0F86, 0x0F8C;
		break;
	case 0x39
		reagent_list = 0x0F7A, 0x0F7B, 0x0F86, 0x0F88;
		break;
	case 0x3A
		reagent_list = 0x0F7B, 0x0F84, 0x0F85;
		break;
	case 0x3B
		reagent_list = 0x0F7B, 0x0F86, 0x0F8D;
		break;
	case 0x3C
		reagent_list = 0x0F7B, 0x0F86, 0x0F8D, 0x0F8C;
		break;
	case 0x3D
		reagent_list = 0x0F7B, 0x0F86, 0x0F8D;
		break;
	case 0x3E
		reagent_list = 0x0F7B, 0x0F86, 0x0F8D, 0x0F8C;
		break;
	case 0x3F
		reagent_list = 0x0F7B, 0x0F86, 0x0F8D;
		break;
	}
	return();
}

function string get_spell_rune_words(int Q5UT) {
	string name;
	switch(spell_id) {
	case 0x00
		name = "Uus Jux";
		break;
	case 0x01
		name = "In Mani Ylem";
		break;
	case 0x02
		name = "Rel Wis";
		break;
	case 0x03
		name = "In Mani";
		break;
	case 0x04
		name = "In Por Ylem";
		break;
	case 0x05
		name = "In Lor";
		break;
	case 0x06
		name = "Flam Sanct";
		break;
	case 0x07
		name = "Des Mani";
		break;
	case 0x08
		name = "Ex Uus";
		break;
	case 0x09
		name = "Uus Wis";
		break;
	case 0x0A
		name = "An Nox";
		break;
	case 0x0B
		name = "An Mani";
		break;
	case 0x0C
		name = "In Jux";
		break;
	case 0x0D
		name = "An Jux";
		break;
	case 0x0E
		name = "Uus Sanct";
		break;
	case 0x0F
		name = "Uus Mani";
		break;
	case 0x10
		name = "Rel Sanct";
		break;
	case 0x11
		name = "Vas Flam";
		break;
	case 0x12
		name = "An Por";
		break;
	case 0x13
		name = "In Nox";
		break;
	case 0x14
		name = "Ort Por Ylem";
		break;
	case 0x15
		name = "Rel Por";
		break;
	case 0x16
		name = "Ex Por";
		break;
	case 0x17
		name = "In Sanct Ylem";
		break;
	case 0x18
		name = "Vas An Nox";
		break;
	case 0x19
		name = "Vas Uus Sanct";
		break;
	case 0x1A
		name = "Des Sanct";
		break;
	case 0x1B
		name = "In Flam Grav";
		break;
	case 0x1C
		name = "In Vas Mani";
		break;
	case 0x1D
		name = "Por Ort Grav";
		break;
	case 0x1E
		name = "Ort Rel";
		break;
	case 0x1F
		name = "Kal Ort Por";
		break;
	case 0x20
		name = "In Jux Hur Ylem";
		break;
	case 0x21
		name = "An Grav";
		break;
	case 0x22
		name = "Kal In Ex";
		break;
	case 0x23
		name = "In Jux Sanct";
		break;
	case 0x24
		name = "Por Corp Wis";
		break;
	case 0x25
		name = "An Ex Por";
		break;
	case 0x26
		name = "In Nox Grav";
		break;
	case 0x27
		name = "Kal Xen";
		break;
	case 0x28
		name = "An Ort";
		break;
	case 0x29
		name = "Corp Por";
		break;
	case 0x2A
		name = "Vas Ort Flam";
		break;
	case 0x2B
		name = "An Lor Xen";
		break;
	case 0x2C
		name = "Kal Por Ylem";
		break;
	case 0x2D
		name = "Vas Des Sanct";
		break;
	case 0x2E
		name = "In Ex Grav";
		break;
	case 0x2F
		name = "Wis Quas";
		break;
	case 0x30
		name = "Vas Ort Grav";
		break;
	case 0x31
		name = "In Sanct Grav";
		break;
	case 0x32
		name = "Kal Vas Flam";
		break;
	case 0x33
		name = "Vas Rel Por";
		break;
	case 0x34
		name = "Ort Sanct";
		break;
	case 0x35
		name = "Vas An Ort";
		break;
	case 0x36
		name = "Flam Kal Des Ylem";
		break;
	case 0x37
		name = "Vas Ylem Rel";
		break;
	case 0x38
		name = "In Vas Por";
		break;
	case 0x39
		name = "Vas Corp Por";
		break;
	case 0x3A
		name = "An Corp";
		break;
	case 0x3B
		name = "Kal Vas Xen Hur";
		break;
	case 0x3C
		name = "Kal Vas Xen Corp";
		break;
	case 0x3D
		name = "Kal Vas Xen Ylem";
		break;
	case 0x3E
		name = "Kal Vas Xen Flam";
		break;
	case 0x3F
		name = "Kal Vas Xen An Flam";
		break;
	}
	return(name);
}

function string get_spell_name_by_index(int Q5UT) {
	string name;
	switch(spell_id) {
	case 0x00
		name = "Clumsy";
		break;
	case 0x01
		name = "Create Food";
		break;
	case 0x02
		name = "Feeblemind";
		break;
	case 0x03
		name = "Heal";
		break;
	case 0x04
		name = "Magic Arrow";
		break;
	case 0x05
		name = "Night Sight";
		break;
	case 0x06
		name = "Reactive Armor";
		break;
	case 0x07
		name = "Weaken";
		break;
	case 0x08
		name = "Agility";
		break;
	case 0x09
		name = "Cunning";
		break;
	case 0x0A
		name = "Cure";
		break;
	case 0x0B
		name = "Harm";
		break;
	case 0x0C
		name = "Magic Trap";
		break;
	case 0x0D
		name = "Magic Untrap";
		break;
	case 0x0E
		name = "Protection";
		break;
	case 0x0F
		name = "Strength";
		break;
	case 0x10
		name = "Bless";
		break;
	case 0x11
		name = "Fireball";
		break;
	case 0x12
		name = "Magic Lock";
		break;
	case 0x13
		name = "Poison";
		break;
	case 0x14
		name = "Telekinesis";
		break;
	case 0x15
		name = "Teleport";
		break;
	case 0x16
		name = "Unlock";
		break;
	case 0x17
		name = "Wall of Stone";
		break;
	case 0x18
		name = "Archcure";
		break;
	case 0x19
		name = "Archprotection";
		break;
	case 0x1A
		name = "Curse";
		break;
	case 0x1B
		name = "Fire Field";
		break;
	case 0x1C
		name = "Greater Heal";
		break;
	case 0x1D
		name = "Lightning";
		break;
	case 0x1E
		name = "Mana Drain";
		break;
	case 0x1F
		name = "Recall";
		break;
	case 0x20
		name = "Blade Spirits";
		break;
	case 0x21
		name = "Dispel Field";
		break;
	case 0x22
		name = "Incognito";
		break;
	case 0x23
		name = "Magic Reflection";
		break;
	case 0x24
		name = "Mind Blast";
		break;
	case 0x25
		name = "Paralyze";
		break;
	case 0x26
		name = "Poison Field";
		break;
	case 0x27
		name = "Summon Creature";
		break;
	case 0x28
		name = "Dispel";
		break;
	case 0x29
		name = "Energy Bolt";
		break;
	case 0x2A
		name = "Explosion";
		break;
	case 0x2B
		name = "Invisibility";
		break;
	case 0x2C
		name = "Mark";
		break;
	case 0x2D
		name = "Mass Curse";
		break;
	case 0x2E
		name = "Paralyze Field";
		break;
	case 0x2F
		name = "Reveal";
		break;
	case 0x30
		name = "Chain Lightning";
		break;
	case 0x31
		name = "Energy Field";
		break;
	case 0x32
		name = "Flamestrike";
		break;
	case 0x33
		name = "Gate Travel";
		break;
	case 0x34
		name = "Mana Vampire";
		break;
	case 0x35
		name = "Mass Dispel";
		break;
	case 0x36
		name = "Meteor Swarm";
		break;
	case 0x37
		name = "Polymorph";
		break;
	case 0x38
		name = "Earthquake";
		break;
	case 0x39
		name = "Energy Vortex";
		break;
	case 0x3A
		name = "Resurrection";
		break;
	case 0x3B
		name = "Summon Air Elemental";
		break;
	case 0x3C
		name = "Summon Daemon";
		break;
	case 0x3D
		name = "Summon Earth Elemental";
		break;
	case 0x3E
		name = "Summon Fire Elemental";
		break;
	case 0x3F
		name = "Summon Water Elemental";
		break;
	}
	return(name);
}

function string get_spell_name(int Q5UT) {
	string name;
	switch(spell_id) {
	case 0x00
		name = "clumsy";
		break;
	case 0x01
		name = "creatfod";
		break;
	case 0x02
		name = "feblmind";
		break;
	case 0x03
		name = "heal";
		break;
	case 0x04
		name = "magarrow";
		break;
	case 0x05
		name = "nitesite";
		break;
	case 0x06
		name = "reactarm";
		break;
	case 0x07
		name = "weaken";
		break;
	case 0x08
		name = "agility";
		break;
	case 0x09
		name = "cunning";
		break;
	case 0x0A
		name = "cure";
		break;
	case 0x0B
		name = "harm";
		break;
	case 0x0C
		name = "magctrap";
		break;
	case 0x0D
		name = "mguntrap";
		break;
	case 0x0E
		name = "protect";
		break;
	case 0x0F
		name = "strength";
		break;
	case 0x10
		name = "bless";
		break;
	case 0x11
		name = "fireball";
		break;
	case 0x12
		name = "magclock";
		break;
	case 0x13
		name = "poison";
		break;
	case 0x14
		name = "telknsis";
		break;
	case 0x15
		name = "teleport";
		break;
	case 0x16
		name = "unlock";
		break;
	case 0x17
		name = "wallston";
		break;
	case 0x18
		name = "archcure";
		break;
	case 0x19
		name = "aprotect";
		break;
	case 0x1A
		name = "curse";
		break;
	case 0x1B
		name = "firefild";
		break;
	case 0x1C
		name = "grtheal";
		break;
	case 0x1D
		name = "lightng";
		break;
	case 0x1E
		name = "manadran";
		break;
	case 0x1F
		name = "recall";
		break;
	case 0x20
		name = "bldsprts";
		break;
	case 0x21
		name = "dsplfild";
		break;
	case 0x22
		name = "incognto";
		break;
	case 0x23
		name = "magrflct";
		break;
	case 0x24
		name = "mindblst";
		break;
	case 0x25
		name = "paralyze";
		break;
	case 0x26
		name = "posnfild";
		break;
	case 0x27
		name = "summoncr";
		break;
	case 0x28
		name = "dispel";
		break;
	case 0x29
		name = "nrgybolt";
		break;
	case 0x2A
		name = "exploson";
		break;
	case 0x2B
		name = "invis";
		break;
	case 0x2C
		name = "mark";
		break;
	case 0x2D
		name = "mascurse";
		break;
	case 0x2E
		name = "parafild";
		break;
	case 0x2F
		name = "reveal";
		break;
	case 0x30
		name = "chainltg";
		break;
	case 0x31
		name = "nrgyfild";
		break;
	case 0x32
		name = "flamstrk";
		break;
	case 0x33
		name = "gatetrvl";
		break;
	case 0x34
		name = "manavamp";
		break;
	case 0x35
		name = "massdspl";
		break;
	case 0x36
		name = "meteor";
		break;
	case 0x37
		name = "polymrph";
		break;
	case 0x38
		name = "earthquk";
		break;
	case 0x39
		name = "nrgyvrtx";
		break;
	case 0x3A
		name = "resurect";
		break;
	case 0x3B
		name = "sumaire";
		break;
	case 0x3C
		name = "sumdaem";
		break;
	case 0x3D
		name = "sumearth";
		break;
	case 0x3E
		name = "sumfire";
		break;
	case 0x3F
		name = "sumh2o";
		break;
	}
	return(name);
}

function int calculate_spell_difficulty_variant(int num) {
	return((num / 0x08) + 0x01);
}

function int get_spell_graphic_id(int num) {
	if ((num < 0x00) || (num > 0x3F)) {
		return(0x00 - 0x01);
	}
	int graphic_id;
	if (num == 0x06) {
		graphic_id = 0x1F2D;
	} else {
		if ((num >= 0x00) && (num <= 0x05)) {
			graphic_id = 0x1F2E + num;
		} else {
			graphic_id = 0x1F34 + num - 0x07;
		}
	}
	return(graphic_id);
}

function int get_spell_obj_type(int num) {
	return(get_spell_graphic_id(num - 0x01));
}

function string get_spell_name_by_misc(int Q5UT) {
	return(get_spell_name(spell_num - 0x01));
}

function int check_and_consume_reagents(obj user, obj Q5UY) {
	if (is_scroll(spell_item)) {
		return(0x01);
	}
	list reagents;
	populate_spell_reagents(reagents, get_spell_index_from_item(spell_item));
	return(consume_spell_reagents(user, reagents));
}

function int has_free_hand_to_drink_potion(obj user) {
	obj rightHand = getItemAtSlot(user, 0x01);
	obj leftHand = getItemAtSlot(user, 0x02);
	if (leftHand != NULL()) {
		if (isWeapon(leftHand)) {
			barkToHued(user, user, 0x22, "You must have a free hand to drink a potion.");
			return(0x00);
		}
		if (rightHand != NULL()) {
			barkToHued(user, user, 0x22, "You must have a free hand to drink a potion.");
			return(0x00);
		}
	}
	return(0x01);
}

function int initialize_pet_with_boss(obj Q487, obj boss, int Q54B, int Q5DC) {
	list myBoss = boss;
	setObjVar(pet_object, "myBoss", myBoss);
	setObjVar(pet_object, "myLoyalty", loyalty_level);
	if (mark_as_pet_flag) {
		setObjVar(pet_object, "isPet", 0x01);
	}
	makeBeelineFailPathfind(pet_object, 0x01);
	disableBehaviors(pet_object);
	attachScript(pet_object, "pet");
	return(0x01);
}

function int calculate_damage_with_scaling_25(int damage) {
	int scaled_damage = damage * 0x19;
	if (scaled_damage > 0x03E8) {
		scaled_damage = 0x03E8;
	}
	return(scaled_damage);
}

function int calculate_damage_with_scaling_50(int Q52T) {
	int scaled_damage = circle_level * 0x32;
	if (scaled_damage > 0x03E8) {
		scaled_damage = 0x03E8;
	}
	return(scaled_damage);
}

function int apply_magic_resist_with_learn(obj user, obj usedon, int damage) {
	if (isDead(usedon)) {
		return(0x00);
	}
	if (testAndLearnSkill(usedon, 0x1A, calculate_damage_with_scaling_25(damage), 0x32) > 0x00) {
		systemMessage(usedon, "You feel yourself resisting magical energy!");
		return((damage + 0x01) / 0x02);
	}
	return(damage);
}

function int apply_magic_resist_no_learn(obj user, obj usedon, int damage) {
	if (isDead(usedon)) {
		return(0x00);
	}
	if (calculate_skill_success_roll(usedon, 0x1A, calculate_damage_with_scaling_25(damage), 0x28) > 0x00) {
		systemMessage(usedon, "You feel yourself resisting magical energy!");
		return((damage + 0x01) / 0x02);
	}
	return(damage);
}

function int check_magic_resist_with_learn(obj user, obj usedon, int Q52T) {
	if (isDead(usedon)) {
		return(0x00);
	}
	if (testAndLearnSkill(usedon, 0x1A, calculate_damage_with_scaling_50(circle_level), 0x32) > 0x00) {
		systemMessage(usedon, "You feel yourself resisting magical energy!");
		return(0x01);
	}
	return(0x00);
}

function int check_magic_resist_no_learn(obj user, obj usedon, int Q52T) {
	if (isDead(usedon)) {
		return(0x00);
	}
	if (calculate_skill_success_roll(usedon, 0x1A, calculate_damage_with_scaling_50(circle_level), 0x28) > 0x00) {
		systemMessage(usedon, "You feel yourself resisting magical energy!");
		return(0x01);
	}
	return(0x00);
}

function void handle_pvp_crime_report(obj user, obj usedon, int num, int Q5NO) {
	if (user == usedon) {
		return();
	}
	obj aggressor_object = user;
	obj victim = usedon;
	if (swap_aggressor_victim_flag) {
		aggressor_object = usedon;
		victim = user;
	}
	if (getCompileFlag(0x01)) {
		if (!canBeFreelyAggressedBy(victim, aggressor_object)) {
			committedCrimeAt(aggressor_object, getLocation(victim), 0x01E0);
		}
	} else {
		callGuards(aggressor_object, getLocation(victim), num);
	}
	return();
}

function void report_crime_at_location(obj user, loc where, int num, int Q5NO) {
	if (getCompileFlag(0x01)) {
		committedCrimeAt(user, where, 0x01E0);
	} else {
		callGuards(user, where, num);
	}
	return();
}

function int has_magic_reflection(obj user, obj target) {
	int has_reflection = 0x00;
	if (hasScript(target, "reflctor")) {
		has_reflection = 0x01;
	}
	return(has_reflection);
}

function int is_human(obj it) {
	return(isHuman(it));
}

function int clamp_damage_in_justice_region(obj Q5U8, obj target, int damage) {
	int adjusted_damage = damage;
	int human_flag = 0x01;
	int caster_in_justice = 0x00;
	if (caster != NULL()) {
		loc caster_loc = getLocation(caster);
		caster_in_justice = inJusticeRegion(caster_loc);
		if (isNPC(caster)) {
			if (!is_human(caster)) {
				human_flag = 0x00;
			}
		}
	}
	int target_in_justice = 0x00;
	if (target != NULL()) {
		loc target_loc = getLocation(target);
		target_in_justice = inJusticeRegion(target_loc);
		if (isNPC(target)) {
			if (!is_human(target)) {
				human_flag = 0x00;
			}
		}
	}
	if (human_flag && (caster_in_justice || target_in_justice)) {
		adjusted_damage = 0x00;
	}
	return(adjusted_damage);
}

function void apply_damage_clamped(obj Q5U8, obj target, int damage, int Q5NM) {
	int clamped_damage = clamp_damage_in_justice_region(caster, target, damage);
	if (reverse) {
		doDamage(target, caster, 0x00);
	}
	doDamage(caster, target, clamped_damage);
	return();
}

function void apply_typed_damage_clamped(obj Q5U8, obj target, int damage, int Q65M, int Q5NM) {
	int clamped_damage = clamp_damage_in_justice_region(caster, target, damage);
	if (reverse) {
		doDamage(target, caster, 0x00);
	}
	doDamageType(caster, target, clamped_damage, damage_type);
	return();
}

function int is_target_within_vertical_range(obj Q4P2, obj target) {
	if (isCounselor(target)) {
		return(0x00);
	}
	int in_range = 0x00;
	loc caster_location = getLocation(spell_effect_object);
	int caster_z_coordinate = getZ(caster_location);
	loc target_location = getLocation(target);
	int target_z_coordinate = getZ(target_location);
	int vertical_range_tolerance = 0x08;
	if (target_z_coordinate >= caster_z_coordinate) {
		int maximum_acceptable_z = caster_z_coordinate + vertical_range_tolerance;
		if (target_z_coordinate <= maximum_acceptable_z) {
			in_range = 0x01;
		}
	}
	return(in_range);
}

function void configure_scroll_scripts(obj scroll, string Q5OL) {
	if (script_to_attach == "") {
		return();
	}
	string scroll_type_string;
	int objtype = getObjType(scroll);
	scroll_type_string = objtype;
	if (!hasScript(scroll, scroll_type_string)) {
		attachScript(scroll, scroll_type_string);
	}
	if (!hasScript(scroll, script_to_attach)) {
		attachScript(scroll, script_to_attach);
	}
	if (hasScript(scroll, "magscroll")) {
		detachScript(scroll, "magscroll");
	}
	list attached_scripts_list;
	getScripts(attached_scripts_list, scroll);
	int target_script_count = 0x00;
	int scroll_type_script_count = 0x00;
	int Q5ET = 0x00;
	int vended_script_count = 0x00;
	int unused_variable = 0x00;
	int Q5EY = numInList(attached_scripts_list);
	for (int i = 0x00; i < Q5EY; i++) {
		unused_variable = 0x00;
		string current_script_name = attached_scripts_list[i];
		if (current_script_name == script_to_attach) {
			target_script_count++;
			unused_variable = 0x01;
		}
		if (current_script_name == scroll_type_string) {
			scroll_type_script_count++;
			unused_variable = 0x01;
		}
		if (current_script_name == "vended") {
			vended_script_count++;
			unused_variable = 0x01;
		}
		if (!unused_variable) {
			detachScript(scroll, current_script_name);
		}
	}
	return();
}

function void validate_and_configure_scroll(obj scroll) {
	int spell_num = getMiscData(scroll);
	int objtype = getObjType(scroll);
	if (objtype != get_spell_obj_type(spell_num)) {
		deleteObject(scroll);
		return();
	}
	configure_scroll_scripts(scroll, get_spell_name_by_misc(spell_num));
	return();
}

function int get_spell_animation_frame(int Q5VX, int Q463) {
	int num = 0x00;
	switch(stat_type) {
	case 0x00
		if (Q463 > 0x00) {
			num = 0x01;
		} else {
			num = 0x02;
		}
		break;
	case 0x01
		if (Q463 > 0x00) {
			num = 0x03;
		} else {
			num = 0x04;
		}
		break;
	case 0x02
		if (Q463 > 0x00) {
			num = 0x05;
		} else {
			num = 0x06;
		}
		break;
	}
	return(num);
}

function string get_stat_effect_script_name(int Q5VX, int Q463) {
	string script_name;
	int num = get_spell_animation_frame(stat_type, delta);
	switch(num) {
	case 0x01
		script_name = "strup";
		break;
	case 0x02
		script_name = "strdown";
		break;
	case 0x03
		script_name = "dexup";
		break;
	case 0x04
		script_name = "dexdown";
		break;
	case 0x05
		script_name = "intup";
		break;
	case 0x06
		script_name = "intdown";
		break;
	}
	return(script_name);
}

function int get_stat_effect_callback_type(int Q5VX, int Q463) {
	int num = get_spell_animation_frame(stat_type, delta);
	int callback_type = 0x00;
	switch(num) {
	case 0x01
		callback_type = 0x67;
		break;
	case 0x02
		callback_type = 0x68;
		break;
	case 0x03
		callback_type = 0x69;
		break;
	case 0x04
		callback_type = 0x6A;
		break;
	case 0x05
		callback_type = 0x6B;
		break;
	case 0x06
		callback_type = 0x6C;
		break;
	}
	return(callback_type);
}

function int has_stat_effect(obj user, int Q5VX, int Q463) {
	if (delta == 0x00) {
		return(0x00);
	}
	return(hasScript(user, get_stat_effect_script_name(stat_type, delta)));
}

function void apply_stat_effect(obj user, int Q5VX, int Q463, int Q4NC) {
	if (delta == 0x00) {
		return();
	}
	if (!isMobile(user)) {
		return();
	}
	string effect_script = get_stat_effect_script_name(stat_type, delta);
	int callback_type = get_stat_effect_callback_type(stat_type, delta);
	setObjVar(user, effect_script, delta);
	int stat_result = modifyStat(user, stat_type, delta);
	attachScript(user, effect_script);
	callback(user, duration, callback_type);
	return();
}

function void modify_character_stat(obj user, int Q5VX, int Q463) {
	if (!isMobile(user)) {
		return();
	}
	if (Q463 == 0x00) {
		return();
	}
	int result = modifyStat(user, stat_type, Q463);
	return();
}

function int apply_stat_effect_if_absent(obj user, int Q5VX, int Q463, int Q4NC) {
	if (delta == 0x00) {
		return(0x01);
	}
	if (!isMobile(user)) {
		return(0x00);
	}
	if (!has_stat_effect(user, stat_type, delta)) {
		apply_stat_effect(user, stat_type, delta, duration);
		return(0x01);
	}
	return(0x00);
}

function int get_stat_effect_sfx_id(int Q5VX, int Q463) {
	int num = get_spell_animation_frame(stat_type, delta);
	switch(num) {
	case 0x01
		return(0x01EE);
	case 0x02
		return(0x01E6);
	case 0x03
		return(0x01E7);
	case 0x04
		return(0x01DF);
	case 0x05
		return(0x01EB);
	case 0x06
		return(0x01E4);
	}
	return(0x00);
}

function int get_stat_gump_icon_id(int Q5VX, int Q4ID) {
	if (is_up) {
		return(0x375A);
	} else {
		return(0x3779);
	}
	return(0x00);
}

function int is_reflective_object(obj it) {
	return(hasScript(it, "reflctor"));
}

function void remove_stat_effect(obj it, int Q5VX, int Q4ID) {
	int delta = 0x01;
	if (!is_up) {
		delta = 0x00 - 0x01;
	}
	if (!isMobile(it)) {
		return();
	}
	string name = get_stat_effect_script_name(stat_type, delta);
	if (hasObjVar(it, name)) {
		delta = getObjVar(it, name);
		modify_character_stat(it, stat_type, 0x00 - delta);
		removeObjVar(it, name);
	}
	if (hasScript(it, name)) {
		detachScript(it, name);
	}
	return();
}

function void cure_poison_effect(obj it) {
	setPoisoned(it, 0x00);
	if (hasObjVar(it, "poison_strength")) {
		removeObjVar(it, "poison_strength");
	}
	detachScript(it, "poisoned");
	handleHealthGain(it);
	return();
}

function void trigger_spell_effect(obj Q5U8, obj target, int Q5NM) {
	if (is_reverse_trigger) {
		scriptTrig(origin_location, 0x01, target);
	} else {
		scriptTrig(target, 0x01, origin_location);
	}
	return();
}

function int validate_target_in_range(obj Q5KD, obj Q5KC, int Q5NM) {
	obj user = first_object;
	obj usedon = second_object;
	if (is_reverse_trigger) {
		user = second_object;
		usedon = first_object;
	}
	if (usedon == NULL()) {
		return(0x00);
	}
	if (second_object != NULL()) {
		if (getTopmostContainer(second_object) != first_object) {
			if (!canSeeObj(user, usedon)) {
				systemMessage(user, "Target can not be seen.");
				return(0x00);
			}
			if (getDistanceInTiles(getLocation(user), getLocation(usedon)) > 0x0C) {
				systemMessage(user, "Target is too far away.");
				return(0x00);
			}
		}
	}
	return(0x01);
}

function int is_spell_component(obj Q4XN) {
	int item_type_id = getObjType(crystal_obj);
	switch(item_type_id) {
	case 0x0DF2
	case 0x0DF3
	case 0x0DF4
	case 0x0DF5
	case 0x13F8
	case 0x13F9
		return(0x01);
		break;
	}
	return(0x00);
}

function int validate_spell_use(obj Q4XN, obj Q5KD, obj Q5KC, int Q5NM) {
	if (target == NULL()) {
		return(0x00);
	}
	if (is_spell_component(item)) {
		if ((!isEquipped(item)) || (containedBy(item) != user)) {
			systemMessage(user, "You must equip this item to use it.");
			return(0x00);
		}
	}
	return(validate_target_in_range(user, target, reverse));
}

function void remove_reflection_effect(obj it) {
	if (hasScript(it, "reflctor")) {
		doMobAnimation(it, 0x37B9, 0x0A, 0x05, 0x00, 0x00);
		detachScript(it, "reflctor");
	}
	return();
}

function int calculate_spell_damage_by_level(int Q52T) {
	int num;
	int die;
	int damage_bonus;
	switch(circle_level) {
	case 0x01
		num = 0x01;
		die = 0x03;
		damage_bonus = 0x03;
		break;
	case 0x02
		num = 0x01;
		die = 0x08;
		damage_bonus = 0x04;
		break;
	case 0x03
		num = 0x04;
		die = 0x04;
		damage_bonus = 0x04;
		break;
	case 0x04
		num = 0x03;
		die = 0x08;
		damage_bonus = 0x05;
		break;
	case 0x05
		num = 0x05;
		die = 0x08;
		damage_bonus = 0x06;
		break;
	case 0x06
		num = 0x06;
		die = 0x08;
		damage_bonus = 0x08;
		break;
	case 0x07
		num = 0x07;
		die = 0x08;
		damage_bonus = 0x0A;
		break;
	case 0x08
		num = 0x07;
		die = 0x08;
		damage_bonus = 0x0A;
		break;
	default
		return(0x00);
		break;
	}
	int damage = (num * random(0x01, die)) + damage_bonus;
	return(damage);
}

function int apply_skill_bonus_to_damage(int Q5TQ, int damage) {
	int skill_adjusted_damage = (damage * (0x32 + skill_level_bonus)) / 0x64;
	return(skill_adjusted_damage);
}

function int scale_damage_by_magery(obj Q5UY, obj Q4XN, int damage) {
	int skill_bonus = 0x00;
	if (isValid(spell_obj)) {
		if (hasObjVar(spell_obj, "magicItemDamage")) {
			int item_damage_mod = getObjVar(spell_obj, "magicItemDamage");
			skill_bonus = item_damage_mod * 0x0A;
		} else {
			if (isValid(caster)) {
				if (isMobile(caster)) {
					skill_bonus = getSkillLevel(caster, 0x19);
				}
			}
		}
	} else {
		if (isValid(caster)) {
			if (isMobile(caster)) {
				skill_bonus = getSkillLevel(caster, 0x19);
			}
		}
	}
	return(apply_skill_bonus_to_damage(skill_bonus, damage));
}

function int apply_spell_damage_typed(obj Q5UY, int Q45Y, obj Q5U8, obj dest, int Q65M, int Q5NQ) {
	int damage = base_damage;
	if (isNPC(dest)) {
		damage = base_damage * 0x02;
	}
	obj caster = caster;
	if (reverse) {
		caster = dest;
	}
	damage = scale_damage_by_magery(spell, caster, damage);
	if (isValid(dest)) {
		if (inJusticeRegion(getLocation(dest))) {
			damage = apply_magic_resist_no_learn(caster, dest, damage);
		} else {
			damage = apply_magic_resist_with_learn(caster, dest, damage);
		}
	}
	apply_typed_damage_clamped(caster, dest, damage, damage_type, reverse);
	return(damage);
}

function int apply_spell_damage_by_circle(obj Q5UY, int Q5UW, obj Q5U8, obj dest, int Q65M, int Q5NQ) {
	int damage = calculate_spell_damage_by_level(circle);
	return(apply_spell_damage_typed(spell, damage, caster, dest, damage_type, reverse));
}

function int apply_spell_damage(obj Q5UY, obj Q5U8, obj dest, int Q65M, int Q5NQ) {
	int circle = get_spell_circle(spell);
	return(apply_spell_damage_by_circle(spell, circle, caster, dest, damage_type, reverse));
}

function int apply_typed_damage_to_targets(int range, obj Q5UY, int Q45Y, obj Q5U8, list Q5YQ, int Q65M) {
	int num = numInList(targets);
	int damage = base_damage;
	if (num > 0x01) {
		damage = damage * 0x02;
	}
	int damage_per_target = damage / num;
	if ((base_damage > 0x00) && (damage_per_target <= 0x00)) {
		damage_per_target = 0x01;
	}
	obj target;
	int applied_damage;
	loc caster_loc = getLocation(caster);
	loc target_loc;
	int dist;
	int unused;
	for (int i = 0x00; i < num; i++) {
		target = targets[i];
		if (isValid(target)) {
			target_loc = getLocation(target);
			dist = getDistanceInTiles(caster_loc, target_loc);
			applied_damage = apply_spell_damage_typed(spell, damage_per_target, caster, target, damage_type, 0x00);
			scriptTrig(target, 0x01, caster);
		}
	}
	return(base_damage);
}

function int apply_circle_damage_to_targets(int range, obj Q5UY, int Q5UW, obj Q5U8, list Q5YQ, int Q65M) {
	int damage = calculate_spell_damage_by_level(circle);
	return(apply_typed_damage_to_targets(range, spell, damage, caster, targets, damage_type));
}

function int apply_circle_damage(int range, obj Q5UY, obj Q5U8, list Q5YQ, int Q65M) {
	int circle = get_spell_circle(spell);
	return(apply_circle_damage_to_targets(range, spell, circle, caster, targets, damage_type));
}

function void schedule_random_callback(obj Q4XN, int Q4AT, int Q540, int Q4VZ) {
	if (!hasCallback(crystal_obj, callback_type)) {
		shortcallback(crystal_obj, random(min_delay_ticks, max_delay_ticks), callback_type);
	}
	return();
}

function int adjust_notoriety_with_bounds(obj it, int Q463, int Q5JO, int Q5BI) {
	if (!isValid(it)) {
		return(0x00);
	}
	int current_notoriety;
	current_notoriety = getNotoriety(it);
	int new_notoriety = current_notoriety + Q463;
	if (Q463 > 0x00) {
		if (current_notoriety > maximum_notoriety) {
			new_notoriety = current_notoriety;
		} else {
			if (new_notoriety > maximum_notoriety) {
				new_notoriety = maximum_notoriety;
			}
		}
	}
	if (Q463 < 0x00) {
		if (current_notoriety < minimum_notoriety) {
			new_notoriety = current_notoriety;
		} else {
			if (new_notoriety < minimum_notoriety) {
				new_notoriety = minimum_notoriety;
			}
		}
	}
	if (new_notoriety != current_notoriety) {
		setNotoriety(it, new_notoriety);
		return(0x01);
	}
	return(0x00);
}

function int apply_helpful_spell_notoriety(obj Q5U8, obj dest, int Q5NM, int Q524, int Q54K) {
	obj aggressor = caster;
	obj recipient = dest;
	if (aggressor == recipient) {
		return(0x00);
	}
	if (reverse) {
		aggressor = dest;
		recipient = caster;
	}
	if (getCompileFlag(0x01)) {
		if (action_type == 0x01) {
			receiveHelpfulActionFrom(recipient, aggressor);
			int value = getKarma(recipient) / 0x05;
			changeKarma(aggressor, value);
		}
	}
	if (!getCompileFlag(0x01)) {
		int notoriety_cmp = NotorietyCompare(aggressor, recipient);
		if ((action_type == 0x01) && (notoriety_cmp == 0x01) && (!pet_has_boss(recipient, aggressor))) {
			int delta = 0x00 - ((circle_level + 0x01) / 0x02);
			int min_bound = (0x00 - (((circle_level + 0x01) / 0x02) * 0x18));
			if (adjust_notoriety_with_bounds(aggressor, delta, 0x00, min_bound)) {
				systemMessage(aggressor, "That action is frowned upon.");
			}
			return(delta);
		}
	}
	return(0x00);
}

function int apply_spell_notoriety(obj Q5U8, obj dest, int Q5NM, obj Q5UY) {
	return(apply_helpful_spell_notoriety(caster, dest, reverse, 0x01, get_spell_circle(spell)));
}

function void super_target_object(obj Q68S, obj Q68D) {
	superTargetObj(target_player, item_obj, 0x01);
	return();
}

function void super_target_location(obj Q68S, obj Q68D, int range) {
	superTargetLoc(target_player, item_obj, 0x01, range);
	return();
}

function void target_object_direct(obj Q68S, obj Q68D) {
	superTargetObj(target_player, item_obj, 0x02);
	return();
}

function void target_location_by_range(obj Q68S, obj Q68D, int range) {
	superTargetLoc(target_player, item_obj, 0x02, range);
	return();
}

function void mark_as_criminal(obj Q68S, int Q4NC) {
	setCriminal(target_player, Q4NC);
	return();
}

function loc find_summon_location(obj Q68S) {
	loc origin = getLocation(user);
	loc spot = origin;
	int find = findGoodSpotNearMin(spot, 0x01, 0x01, 0x10, 0x01);
	if ((!find) || (!is_obj_on_same_multi_as_loc(user, spot)) || (!canSeeLoc(user, spot))) {
		spot = (0x00 - 0x01), (0x00 - 0x01), (0x00 - 0x01);
	}
	return(spot);
}

function int calculate_spell_delay(obj caster, int Q52T) {
	return(0x0F + ((getSkillLevel(caster, 0x19) * 0x02) / circle_level));
}

function int has_callback_flag(obj Q68S) {
	if (hasCallback(target_player, 0x80)) {
		return(0x01);
	}
	return(0x00);
}

function int calculate_spell_mana_cost(int Q5US, int Q5UX) {
	switch(spell_circle_id) {
	case 0x20
		return((mana_cost_base + 0x01) * 0x05);
		break;
	case 0x27
		return((mana_cost_base + 0x01) * 0x05);
		break;
	case 0x3B
		return((mana_cost_base + 0x01) * 0x05);
		break;
	case 0x3C
		return((mana_cost_base + 0x01) * 0x05);
		break;
	case 0x3D
		return((mana_cost_base + 0x01) * 0x05);
		break;
	case 0x3E
		return((mana_cost_base + 0x01) * 0x05);
		break;
	case 0x3F
		return((mana_cost_base + 0x01) * 0x05);
		break;
	}
	return(mana_cost_base + 0x01);
}

function int has_targeting_script(obj Q68S) {
	return(hasScript(target_player, "targeting"));
}

function void begin_spell_cast(obj spell, obj caster) {
	if (has_callback_flag(caster) || has_targeting_script(caster)) {
		systemMessage(caster, "You are already casting a spell.");
		return();
	}
	if (getMobFlag(caster, 0x02)) {
		systemMessage(caster, "You can not cast a spell while frozen.");
		return();
	}
	int spell_index = get_spell_index_from_item(spell);
	int circle = calculate_spell_difficulty(spell_index);
	int mana_cost = get_spell_mana_cost(circle);
	if (!validate_cast_prereqs(caster, mana_cost)) {
		return();
	}
	setObjVar(caster, "spellObj", spell);
	attachScript(caster, "casting");
	int cast_delay_ticks = calculate_spell_mana_cost(circle, spell_index);
	shortcallback(caster, cast_delay_ticks, 0x80);
	shortcallback(caster, 0x00, 0x82);
	bark(caster, get_spell_rune_words(get_spell_index_from_item(spell)));
	return();
}

function obj extract_user_from_container(obj this, list args) {
	obj user = args[0x00];
	obj container = getTopmostContainer(this);
	if ((container != NULL()) && (container != user)) {
		user = NULL();
	}
	return(user);
}

function int is_teleporter(obj it) {
	if (hasScript(it, "teleporter")) {
		return(0x01);
	}
	if (hasScript(it, "dec_teleport")) {
		return(0x01);
	}
	if (hasScript(it, "des1_ankh_tele_1")) {
		return(0x01);
	}
	if (hasScript(it, "des1_ankh_tele_2")) {
		return(0x01);
	}
	if (hasScript(it, "despise_teleporter_four")) {
		return(0x01);
	}
	if (hasScript(it, "despise_teleporter_one")) {
		return(0x01);
	}
	if (hasScript(it, "despise_teleporter_three")) {
		return(0x01);
	}
	if (hasScript(it, "despise_teleporter_two")) {
		return(0x01);
	}
	if (hasScript(it, "dest_tele_one")) {
		return(0x01);
	}
	if (hasScript(it, "sha_tele_new")) {
		return(0x01);
	}
	if (hasScript(it, "sha_teleporter")) {
		return(0x01);
	}
	if (hasScript(it, "sha_teleporter2")) {
		return(0x01);
	}
	if (hasScript(it, "sha_teleporter3")) {
		return(0x01);
	}
	if (hasScript(it, "sha_teleporter4")) {
		return(0x01);
	}
	if (hasScript(it, "sha_teleporter5")) {
		return(0x01);
	}
	if (hasScript(it, "sha_teleporter6")) {
		return(0x01);
	}
	if (hasScript(it, "sha_teleporter7")) {
		return(0x01);
	}
	if (hasScript(it, "sha_teler_lever_2")) {
		return(0x01);
	}
	if (hasScript(it, "sha_teler_switch")) {
		return(0x01);
	}
	if (hasScript(it, "sha_teleroom_lever")) {
		return(0x01);
	}
	if (hasScript(it, "sha_teleroom_wall")) {
		return(0x01);
	}
	if (hasScript(it, "trap_tele_gen_er_one")) {
		return(0x01);
	}
	return(0x00);
}

function int has_teleporter_in_range(loc where, int range) {
	list objects;
	getObjectsInRange(objects, where, range);
	int num = numInList(objects);
	for (int i = 0x00; i < num; i++) {
		obj it = objects[i];
		if (is_teleporter(it)) {
			return(0x01);
		}
	}
	return(0x00);
}

function int create_field_wall(obj user, int objtype, loc place, int Q67X, int Q5EC, int walldur, int Q4UK, int Q4H9) {
	if (!canSeeLoc(user, place)) {
		return(0x00);
	}
	if (has_teleporter_in_range(place, 0x03)) {
		return(0x00);
	}
	obj wall_obj = create_object_if_no_wall(objtype, place);
	if (wall_obj != NULL()) {
		set_spell_caster(wall_obj, user);
		copyControllerInfo(wall_obj, user);
		setObjVar(wall_obj, "newType", new_type);
		setObjVar(wall_obj, "walltype", wall_type);
		setObjVar(wall_obj, "walldur", walldur);
		attachScript(wall_obj, "crtwall");
		shortcallback(wall_obj, delay_ticks, 0x2E);
		if (!getCompileFlag(0x01)) {
			if (is_harmful) {
				report_crime_at_location(user, place, 0x01, 0x00);
			}
		}
		return(0x01);
	}
	return(0x00);
}

function void begin_targeting(obj Q68S, obj Q5UY) {
	if (!has_targeting_script(user)) {
		attachScript(user, "targeting");
	}
	setObjVar(user, "targetingForObj", spell);
	return();
}

function int confirm_and_clear_targeting(obj Q68S, obj Q5UY) {
	if (!has_targeting_script(user)) {
		return(0x00);
	}
	obj targeting_obj;
	targeting_obj = getObjVar(user, "targetingForObj");
	if (spell != targeting_obj) {
		return(0x00);
	}
	detachScript(user, "targeting");
	removeObjVar(user, "targetingForObj");
	return(0x01);
}

function int is_spell_guaranteed_success(obj caster, int Q5US) {
	if (getSkillSuccessChance(caster, 0x19, calculate_spell_cast_time_ms(circle), 0x28) >= 0x01F4) {
		return(0x01);
	}
	return(0x00);
}

function int can_attempt_spell(obj caster, int Q5US) {
	if (getSkillSuccessChance(caster, 0x19, calculate_spell_cast_time_ms(circle), 0x28) > 0x00) {
		return(0x01);
	}
	return(0x00);
}

function int is_valid_harm_target(obj caster, obj victim) {
	if (caster == victim) {
		return(0x00);
	}
	if (getMobFlag(victim, 0x02)) {
		return(0x00);
	}
	if (isInvulnerable(victim)) {
		return(0x00);
	}
	return(0x01);
}

function void scatter_npc(obj it) {
	if (isNPC(it)) {
		if (is_valid_harm_target(NULL(), it)) {
			loc where = getLocation(it);
			setX(where, getX(where) + random(0x00, 0x0A) - 0x05);
			setY(where, getY(where) + random(0x00, 0x0A) - 0x05);
			walkTo(it, where, 0x17);
		}
	}
	return();
}

function int is_teleport_destination_allowed(loc where) {
	if (isInRegionWithPrefix("teleportation_in_no", where)) {
		return(0x00);
	}
	return(0x01);
}

function int is_teleport_source_allowed(loc where) {
	if (isInRegionWithPrefix("teleportation_out_no", where)) {
		return(0x00);
	}
	return(0x01);
}

function int validate_target_visibility_and_range(obj user, obj usedon, int range) {
	if (!canSeeObj(user, usedon)) {
		systemMessage(user, "Target cannot be seen.");
		return(0x00);
	}
	if (getDistanceInTiles(getLocation(user), getLocation(usedon)) > range) {
		systemMessage(user, "Target is too far away.");
		return(0x00);
	}
	return(0x01);
}

function int is_specific_type(obj it) {
	int item_type_id = getObjType(it);
	switch(item_type_id) {
	case 0x0F6C
		return(0x01);
		break;
	default
		return(0x00);
		break;
	}
	return(0x00);
}

function int has_gate_at_loc(loc where, obj Q68S) {
	list objects;
	getObjectsAt(objects, where);
	int num = numInList(objects);
	for (int i = 0x00; i < num; i++) {
		obj it = objects[i];
		if (it != exclude) {
			if (is_specific_type(it)) {
				return(0x01);
			}
		}
	}
	return(0x00);
}

function int gate_exists_at(loc where) {
	return(has_gate_at_loc(where, NULL()));
}

function int is_valid_spell_target(obj usedon) {
	if (isMobile(usedon)) {
		if (!isDead(usedon)) {
			if (!isCounselor(usedon)) {
				if (!getMobFlag(usedon, 0x01)) {
					return(0x01);
				}
			}
		}
	}
	return(0x00);
}

function int is_valid_object(obj usedon) {
	return(isValid(usedon));
}

function int is_location_in_map(loc place) {
	return(isInMap(place));
}

function void trigger_mana_drain(obj it) {
	shortcallback(it, 0x01, 0x48);
	return();
}

function void trigger_mana_drain_if_enabled(obj it, int Q5NC) {
	if (!disabled) {
		shortcallback(it, 0x01, 0x48);
	}
	return();
}
