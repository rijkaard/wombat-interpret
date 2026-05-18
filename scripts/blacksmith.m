inherits itemmanip;

forward void Q555();

forward void cleanup();

forward void craft_item();

member obj crafter;

member list recipe_indices;

function void collect_metals_from_container(list metal, obj Q57Q) {
	clearList(metal);
	for (int metal_type_id = 0x1BEF; metal_type_id <= 0x1BF4; metal_type_id++) {
		getObjectsOfTypeIn(metal, container_obj, metal_type_id);
	}
	return();
}

function int count_metal(obj Q57Q) {
	int total = 0x00;
	list metal;
	clearList(metal);
	collect_metals_from_container(metal, container);
	for (int num = numInList(metal); num > 0x00; num--) {
		int amount;
		int result = getResource(amount, metal[0x00], "metal", 0x03, 0x02);
		total = total + amount;
		removeItem(metal, 0x00);
	}
	return(total);
}

function void transfer_metal_to_item(obj Q4F0, obj crafter, int Q571) {
	int total;
	list metal;
	clearList(metal);
	collect_metals_from_container(metal, source);
	for (int num = numInList(metal); num > 0x00; num--) {
		int metal_qty;
		obj metal_obj = metal[0x00];
		int result = getResource(metal_qty, metal_obj, "metal", 0x03, 0x02);
		if (amount >= metal_qty) {
			transferResources(item, metal_obj, metal_qty, "metal");
			deleteObject(metal_obj);
			removeItem(metal, 0x00);
			amount = amount - metal_qty;
		} else {
			transferResources(item, metal_obj, amount, "metal");
			result = getResource(metal_qty, metal_obj, "metal", 0x03, 0x02);
			if (metal_qty < 0x01) {
				deleteObject(metal_obj);
			}
			break;
		}
	}
	clearList(metal);
	return();
}

function int check_material_requirements(int Q5NY, int metal, int Q55Z) {
	if (getArrayIntElem(0x00, 0x04, recipe_index) > metal) {
		return(0x00);
	}
	if (getArrayIntElem(0x00, 0x05, recipe_index) > required_skill) {
		return(0x00);
	}
	return(0x01);
}

function void open_crafting_menu(obj user, string Q636) {
	list recipe_list;
	clearList(recipe_list);
	for (int i = 0x00; i < numInList(recipe_indices); i++) {
		int recipe_index = recipe_indices[i];
		append(recipe_list, getArrayIntElem(0x00, 0x00, recipe_index));
		append(recipe_list, getArrayIntElem(0x00, 0x01, recipe_index));
		append(recipe_list, getArrayStrElem(0x00, 0x02, recipe_index));
	}
	selectTypeAndHue(user, this, 0x00, callback_name, recipe_list);
	return();
}

function int collect_recipes(int metal, int Q55Z, int Q5VT, int Q5VN) {
	int Q5NY = Q5VT;
	while (Q5NY < 0x3D) {
		int Q4HG = getArrayIntElem(0x00, 0x03, Q5NY);
		if (Q4HG > Q5VN) {
			int Q4NT = numInList(recipe_indices);
			int Q4NV = collect_recipes(metal, Q55Z, Q5NY + 0x01, Q5VN + 0x01);
			int Q5C8 = numInList(recipe_indices) - Q4NT;
			if (Q5C8 > 0x01) {
				truncateList(recipe_indices, Q4NT);
				append(recipe_indices, Q5NY);
			}
			Q5NY = Q4NV;
		} else {
			if ((Q4HG < Q5VN) || (getArrayIntElem(0x00, 0x01, Q5NY) == 0x36)) {
				break;
			}
			if (check_material_requirements(Q5NY, metal, Q55Z)) {
				append(recipe_indices, Q5NY);
			}
			Q5NY++;
		}
	}
	return(Q5NY);
}

function int build_item_list(int Q5NY, int Q4HG, list Q65O) {
	int debug_enabled = hasObjVar(this, "debugSkillInfo");
	while (numInList(available_recipes)) {
		setArrayIntElem(0x00, 0x00, recipe_index, available_recipes[0x00]);
		setArrayIntElem(0x00, 0x03, recipe_index, skill_level);
		obj sample_item = createNoResObjectAt(available_recipes[0x00], getLocation(this));
		int required_resources = 0x00;
		int Q4Q1 = getResource(required_resources, sample_item, "metal", 0x03, 0x00);
		setArrayIntElem(0x00, 0x04, recipe_index, required_resources);
		int val;
		if (isReallyWeapon(sample_item)) {
			val = required_resources + (getWeaponSpeed(sample_item) * getAverageDamage(sample_item) / 0x0C);
		} else {
			val = required_resources + (getMaxArmorClass(sample_item) * 0x02);
		}
		setArrayIntElem(0x00, 0x05, recipe_index, val);
		string description = getNameByType(available_recipes[0x00]);
		toUpper(description, 0x00, 0x01);
		if (debug_enabled) {
			description = description + ". $" + val + ", " + required_resources + " metal";
		} else {
			description = "Build " + description + ", " + required_resources + " metal.";
		}
		setArrayStrElem(0x00, 0x02, recipe_index, description);
		deleteObject(sample_item);
		removeItem(available_recipes, 0x00);
		recipe_index++;
	}
	return(recipe_index);
}

function void init_recipe_table() {
	if (hasObjVar(this, "debugSkillInfo")) {
		deleteArray(0x00);
	}
	if (isArrayInit(0x00)) {
		return();
	}
	list row = 0x00, 0x01, "COL_NAME", 0x03, 0x04, 0x05;
	initArray(0x00, 0x06, 0x3D, row);
	int idx = 0x00;
	row = 0x0FAF, 0x00, "Repair an Item", 0x00;
	setArrayElems(0x00, 0x00, idx, row);
	idx++;
	row = 0x13ED, 0x36, "Build Armor", 0x01;
	setArrayElems(0x00, 0x00, idx, row);
	idx++;
	row = 0x13EC, 0x36, "Build Ring Armor", 0x02;
	setArrayElems(0x00, 0x00, idx, row);
	idx++;
	row = 0x13EB, 0x13EF, 0x13F0, 0x13EC;
	idx = build_item_list(idx, 0x02, row);
	row = 0x13BF, 0x36, "Build Chain Armor", 0x02;
	setArrayElems(0x00, 0x00, idx, row);
	idx++;
	row = 0x13BB, 0x13BE, 0x13BF;
	idx = build_item_list(idx, 0x02, row);
	row = 0x1415, 0x36, "Build Plate Armor", 0x02;
	setArrayElems(0x00, 0x00, idx, row);
	idx++;
	row = 0x1408, 0x36, "Build Helmets", 0x03;
	setArrayElems(0x00, 0x00, idx, row);
	idx++;
	row = 0x140A, 0x140C, 0x140E, 0x1408, 0x1412;
	idx = build_item_list(idx, 0x03, row);
	row = 0x1413, 0x1414, 0x1410, 0x1411, 0x1415, 0x1C04;
	idx = build_item_list(idx, 0x02, row);
	row = 0x1B74, 0x36, "Build Shields", 0x01;
	setArrayElems(0x00, 0x00, idx, row);
	idx++;
	row = 0x1B73, 0x1B72, 0x1B7B, 0x1B78, 0x1B74, 0x1B76;
	idx = build_item_list(idx, 0x01, row);
	row = 0x0F45, 0x36, "Build Weapons", 0x01;
	setArrayElems(0x00, 0x00, idx, row);
	idx++;
	row = 0x0F61, 0x36, "Build Blades", 0x02;
	setArrayElems(0x00, 0x00, idx, row);
	idx++;
	row = 0x0F51, 0x1441, 0x13FF, 0x1401, 0x13B6, 0x0F5E, 0x0F61, 0x13B9;
	idx = build_item_list(idx, 0x02, row);
	row = 0x13FB, 0x36, "Build Axes", 0x02;
	setArrayElems(0x00, 0x00, idx, row);
	idx++;
	row = 0x0F47, 0x0F49, 0x0F45, 0x1443, 0x0F4B, 0x13FB, 0x13B0;
	idx = build_item_list(idx, 0x02, row);
	row = 0x0F4D, 0x36, "Build Pole Arms", 0x02;
	setArrayElems(0x00, 0x00, idx, row);
	idx++;
	row = 0x1403, 0x0F62, 0x1405, 0x0F4D, 0x143F;
	idx = build_item_list(idx, 0x02, row);
	row = 0x1407, 0x36, "Build Bludgeoning Weapons", 0x02;
	setArrayElems(0x00, 0x00, idx, row);
	idx++;
	row = 0x0F5C, 0x143B, 0x1407, 0x1439, 0x143D;
	idx = build_item_list(idx, 0x02, row);
	debugMessage("BlackSmithing Loaded:  Allocated Rows= " + 0x3D + " Computed Rows:" + idx);
	int min_val = 0x000F4240;
	int max_val = 0x00;
	int i;
	int val;
	int min_type;
	int max_type;
	for (i = 0x01; i < idx; i++) {
		if (getArrayIntElem(0x00, 0x01, i) != 0x36) {
			val = getArrayIntElem(0x00, 0x05, i);
			if (max_val < val) {
				max_val = val;
				max_type = getArrayIntElem(0x00, 0x00, i);
			}
			if (min_val > val) {
				min_val = val;
				min_type = getArrayIntElem(0x00, 0x00, i);
			}
		}
	}
	debugMessage("Min Value=" + min_val + " (" + min_type + ") Max Value=" + max_val + " (" + max_type + ")");
	int range = max_val - min_val;
	for (i = 0x01; i < idx; i++) {
		if (getArrayIntElem(0x00, 0x01, i) != 0x36) {
			val = getArrayIntElem(0x00, 0x05, i);
			int norm_val = (val - min_val) * 0x03E8 / range;
			setArrayIntElem(0x00, 0x05, i, norm_val);
		}
	}
	return();
}

trigger creation {
	init_recipe_table();
	return(0x01);
}

trigger objectloaded {
	init_recipe_table();
	return(0x01);
}

function int check_anvil_and_forge(obj user) {
	int has_anvil = 0x00;
	int has_forge = 0x00;
	list nearby_objects;
	clearList(nearby_objects);
	getObjectsInRange(nearby_objects, getLocation(user), 0x03);
	int object_count = numInList(nearby_objects);
	for (int i = 0x00; i < object_count; i++) {
		int object_type = getObjType(nearby_objects[i]);
		switch(object_type) {
		case 0x0FAF
		case 0x0FB0
			has_anvil = 0x01;
			break;
		case 0x0FB1
			has_forge = 0x01;
			break;
		}
		if (object_type >= 0x197A) {
			if (object_type <= 0x19A9) {
				has_forge = 0x01;
			}
		}
	}
	if (!has_anvil) {
		string error_message = "You are not near an anvil";
		if (!has_forge) {
			error_message = error_message + " or a forge.";
		} else {
			error_message = error_message + ".";
		}
		systemMessage(user, error_message);
	} else {
		if (!has_forge) {
			systemMessage(user, "You are not near a forge.");
		}
	}
	return(has_anvil && has_forge);
}

trigger targetobj {
	cleanup();
	if (is_feature_disabled(user, "The blacksmith skill", 0x00)) {
		return(0x00);
	}
	if (!check_anvil_and_forge(user)) {
		return(0x00);
	}
	if (isWeapon(usedon) && hasResource(usedon, resourceTypeToId("metal"))) {
		if (isInContainer(usedon)) {
			obj container = getTopmostContainer(usedon);
			if (isMobile(container)) {
				if (container != user) {
					systemMessage(user, "You can't work on that item.");
					return(0x00);
				}
			}
		}
		int Q4G6 = getWeaponCurHP(usedon);
		int Q56H = getWeaponMaxHP(usedon);
		if ((Q56H == 0x00) || (Q4G6 >= Q56H)) {
			systemMessage(user, "That is already in full repair.");
			return(0x00);
		}
		int Q5MK = (Q56H - Q4G6) * 0x04E2 / Q56H - 0xFA;
		int Q4Q1;
		int success = testAndLearnSkill(user, 0x07, Q5MK, 0x32);
		Q56H--;
		Q4G6--;
		if (Q4G6 < 0x01) {
			systemMessage(user, "You destroyed the item.");
			deleteObject(usedon);
		} else {
			if (success > 0x00) {
				Q4G6 = Q56H;
				systemMessage(user, "You repair the item.");
			}
			Q4Q1 = setWeaponMaxHP(usedon, Q56H);
			Q4Q1 = setWeaponCurHP(usedon, Q4G6);
		}
		if (consume_item_durability(user, this)) {
			deleteObject(this);
		}
		return(0x00);
	}
	systemMessage(user, "You can't repair that.");
	return(0x00);
}

trigger use {
	if (is_feature_disabled(user, "The blacksmith skill", 0x00)) {
		return(0x00);
	}
	if (hasObjVar(this, "inUse")) {
		systemMessage(user, "That is being used by someone else.");
		return(0x00);
	} else {
		setObjVar(this, "inUse", 0x00);
		callBack(this, 0x3C, 0x1B);
	}
	crafter = user;
	systemMessage(user, "What would you like to do?");
	loc Q66U = getLocation(user);
	int Q4Q1;
	list Q5FD;
	int Q5E6;
	int Q620;
	int i;
	if (check_anvil_and_forge(user)) {
		int Q5TE = getSkillLevelReal(user, 0x07);
		int Q56Z = count_metal(user);
		clearList(recipe_indices);
		int Q5Z4 = collect_recipes(Q56Z, Q5TE + 0xFA, 0x00, 0x00);
		open_crafting_menu(user, "What would you like to do?");
	} else {
		cleanup();
	}
	return(0x00);
}

trigger typeselected(0x00) {
	if (is_feature_disabled(user, "The blacksmith skill", 0x00)) {
		return(0x00);
	}
	removeCallback(this, 0x4A);
	if (listindex == 0x00) {
		cleanup();
		return(0x00);
	}
	listindex--;
	if (listindex >= numInList(recipe_indices)) {
		cleanup();
		return(0x00);
	}
	int Q5NY = recipe_indices[listindex];
	if (Q5NY == 0x00) {
		systemMessage(user, "Select item to repair.");
		targetObj(user, this);
		return(0x00);
	}
	clearList(recipe_indices);
	if (getArrayIntElem(0x00, 0x01, Q5NY) != 0x36) {
		append(recipe_indices, Q5NY);
		shortCallback(this, 0x01, 0x4A);
		return(0x00);
	}
	int Q4HG = getArrayIntElem(0x00, 0x03, Q5NY);
	int Q56Z = count_metal(user);
	int Q5TE = getSkillLevelReal(user, 0x07);
	int Q5Z4 = collect_recipes(Q56Z, Q5TE + 0xFA, Q5NY + 0x01, Q4HG);
	open_crafting_menu(user, getArrayStrElem(0x00, 0x02, Q5NY));
	return(0x00);
}

trigger callback(0x1B) {
	cleanup();
	return(0x00);
}

trigger callback(0x4A) {
	int Q4Q1;
	sfx(getLocation(this), 0x2A, 0x00);
	int Q5L6 = random(0x00, 0x05);
	if (Q5L6) {
		shortCallback(this, Q5L6, 0x4A);
	} else {
		craft_item();
		if (hasObjVar(this, "inUse")) {
			removeObjVar(this, "inUse");
		}
	}
	return(0x00);
}

function void craft_item() {
	int result;
	int metal_count = count_metal(crafter);
	int recipe_index = recipe_indices[0x00];
	int required_metal = getArrayIntElem(0x00, 0x04, recipe_index);
	if (required_metal > metal_count) {
		systemMessage(crafter, "The amount of metal changed since you started smithing the ingots.");
		cleanup();
		return();
	}
	int newType = getArrayIntElem(0x00, 0x00, recipe_index);
	int success = testAndLearnSkill(crafter, 0x07, getArrayIntElem(0x00, 0x05, recipe_index), 0x32);
	obj new_item;
	if (success <= 0x00) {
		int metal_lost = required_metal * (0x00 - success) / 0x03E8 + 0x01;
		metal_count = metal_count - metal_lost;
		new_item = createNoResObjectIn(newType, crafter);
		transfer_metal_to_item(new_item, crafter, metal_lost);
		deleteObject(new_item);
		systemMessage(crafter, "You lost some metal.");
		cleanup();
		return();
	}
	new_item = createNoResObjectAt(newType, getLocation(crafter));
	transfer_metal_to_item(new_item, crafter, required_metal);
	obj backpack = getBackpack(crafter);
	if (canHold(backpack, new_item)) {
		int put_result = putObjContainer(new_item, backpack);
		systemMessage(crafter, "You create the item and put it in your backpack.");
	} else {
		systemMessage(crafter, "You create the item and put it at your feet.");
	}
	int quality_pct = 0x64;
	if (success >= 0x0258) {
		systemMessage(crafter, "Due to your exceptional skill, it's quality is higher than average.");
		quality_pct = 0x78;
	} else {
		if (success < 0x012C) {
			systemMessage(crafter, "You were barely able to make this item.  It's quality is below average.");
			quality_pct = 0x50;
		}
	}
	if (quality_pct != 0x64) {
		result = setWeaponMaxHP(new_item, getWeaponMaxHP(new_item) * quality_pct / 0x64);
		result = setWeaponCurHP(new_item, getWeaponCurHP(new_item) * quality_pct / 0x64);
		result = setMaxArmorClass(new_item, getMaxArmorClass(new_item) * quality_pct / 0x64);
		int avg_damage = getAverageDamage(new_item);
		if (avg_damage > 0x00) {
			int damage_modifier = avg_damage * (quality_pct - 0x64) / 0x64;
			add_weapon_class_modifiers(this, 0x00, 0x00, damage_modifier, 0x00);
		}
	}
	cleanup();
	if (consume_item_durability(crafter, this)) {
		deleteObject(this);
	}
	return();
}

function void cleanup() {
	clearList(recipe_indices);
	crafter = NULL();
	if (hasObjVar(this, "inUse")) {
		removeObjVar(this, "inUse");
	}
	return();
}
