function int isOnAnyMulti(obj Q68S) {
	return(isAnyMultiBelow(getLocation(Q68S)) != NULL());
}

function int is_location_in_multi(loc where) {
	return(isAnyMultiBelow(where) != NULL());
}

function int are_objects_in_same_multi(obj Q44K, obj Q44L) {
	return(isAnyMultiBelow(getLocation(first_object)) == isAnyMultiBelow(getLocation(second_object)));
}

function int is_obj_on_same_multi_as_loc(obj Q44K, loc Q4G3) {
	return(isAnyMultiBelow(getLocation(first_object)) == isAnyMultiBelow(where));
}

function int is_obj_on_multi(obj Q68S, obj multi) {
	return(isAnyMultiBelow(getLocation(subject)) == multi);
}

function obj get_multi_at_location(loc Q4G3) {
	return(isAnyMultiBelow(where));
}

function obj get_multi_at_item_location(obj it) {
	return(isAnyMultiBelow(getLocation(it)));
}

function int is_feature_disabled(obj user, string Q5H3, int Q480) {
	if (is_disabled) {
		string disable_message;
		disable_message = feature_name;
		concat(disable_message, " has been temporarily disabled.");
		systemMessage(user, disable_message);
		return(0x01);
	}
	return(0x00);
}

function int pet_has_boss(obj pet, obj boss) {
	list boss_list;
	if (!hasObjListVar(pet, "myBoss")) {
		return(0x00);
	}
	getObjListVar(boss_list, pet, "myBoss");
	return(isInList(boss_list, boss));
}

function int can_resurrect_target(obj user, obj usedon) {
	if (usedon == NULL()) {
		return(0x00);
	}
	if (user == usedon) {
		systemMessage(user, "Thou can not resurrect thyself.");
		return(0x00);
	}
	if (isDead(user)) {
		systemMessage(user, "The resurrecter must be alive.");
		return(0x00);
	}
	if (canSeeObj(user, usedon) == 0x01) {
		if (isPlayer(usedon)) {
			if (!isDead(usedon)) {
				systemMessage(user, "Target is not dead.");
				return(0x00);
			}
			loc target = getLocation(usedon);
			int target_height = getHeight(usedon);
			if (0x07 != canExistAt(target, target_height, 0x01)) {
				systemMessage(user, "Target can not be resurrected at that location.");
				return(0x00);
			}
			loc user_loc = getLocation(user);
			if ((getDistanceInTiles(user_loc, target) > 0x01) || (!are_objects_in_same_multi(user, usedon))) {
				systemMessage(user, "Target is not close enough.");
				return(0x00);
			}
			return(0x01);
		} else {
			systemMessage(user, "Target is not a being.");
			return(0x00);
		}
	} else {
		systemMessage(user, "Target cannot be seen.");
		return(0x00);
	}
	return(0x00);
}

function void setup_resurrection(obj user, obj usedon, int Q65M, string desc) {
	setObjVar(usedon, "resurrectLocation", getLocation(usedon));
	setObjVar(usedon, "resurrectCaster", user);
	setObjVar(usedon, "resurrectType", resurrect_type);
	setObjVar(usedon, "resurrectDesc", desc);
	attachScript(usedon, "resmenu");
	return();
}

function int get_original_notoriety(obj Q68S) {
	int orig_notoriety;
	if (hasObjVar(target_player, "origNotoriety")) {
		orig_notoriety = getObjVar(target_player, "origNotoriety");
	} else {
		orig_notoriety = getNotoriety(target_player);
	}
	return(orig_notoriety);
}

function int get_original_notoriety_level(obj Q68S) {
	return(getNotorietyLevelByNot(get_original_notoriety(target)));
}

function int deduplicate_list(list Q5AG) {
	int duplicate_count = 0x00;
	list source_list;
	copyList(source_list, item_list);
	clearList(item_list);
	obj it;
	int num = numInList(source_list);
	for (int i = 0x00; i < num; i++) {
		it = source_list[i];
		if (isInList(item_list, it)) {
			duplicate_count++;
		} else {
			appendToList(item_list, it);
		}
	}
	return(duplicate_count);
}

function void remove_invis_and_hidesk(obj target, int Q5MG) {
	if (isInvisible(target_obj)) {
		setInvisible(target_obj, 0x00);
	}
	if (remove_hidesk) {
		if (hasScript(target_obj, "hidesk")) {
			detachScript(target_obj, "hidesk");
		}
	}
	return();
}

function void reveal(obj target) {
	remove_invis_and_hidesk(target, 0x01);
	return();
}

function void hide(obj target) {
	if (!isInvisible(target)) {
		setInvisible(target, 0x01);
	}
	return();
}

function void set_spell_caster(obj Q4P2, obj caster) {
	setObjVar(spell_effect_object, "caster", caster);
	return();
}

function obj get_spell_caster(obj Q4P2) {
	obj caster = NULL();
	if (hasObjVar(spell_effect_object, "caster")) {
		caster = getObjVar(spell_effect_object, "caster");
	}
	return(caster);
}

function int calculate_skill_success_roll(obj Q68S, int skill, int Q4IA, int Q46N) {
	return(getSkillSuccessChance(target_player, skill, minimum_skill_level, maximum_skill_level) - random(0x00, 0x03E7));
}

function void trigger_teleport_object(obj Q68D, loc where) {
	attachScript(item_obj, "teleobj");
	list destination_list;
	appendToList(destination_list, where);
	message(item_obj, "teleobj", destination_list);
	return();
}

function void add_weapon_class_modifiers(obj it, int Q5DU, int Q5DV, int Q5DW, int Q5DX) {
	int swing_class;
	int thrust_class;
	int slash_class;
	int pierce_class;
	getWeaponClass(it, swing_class, thrust_class, slash_class, pierce_class);
	swing_class = swing_class + swing_modifier;
	thrust_class = thrust_class + thrust_modifier;
	slash_class = slash_class + slash_modifier;
	pierce_class = pierce_class + pierce_modifier;
	setWeaponClass(it, swing_class, thrust_class, slash_class, pierce_class);
	return();
}

function void send_delayed_message(obj recipient, string Q56R, list args) {
	if (isValid(recipient)) {
		message(recipient, message_text, args);
		return();
	}
	obj relay_object = createNoResObjectAt(0x01, getLocation(this));
	setObjVar(relay_object, "recipient", recipient);
	attachScript(relay_object, "comprobe");
	prependToList(args, message_text);
	message(relay_object, "addMessage", args);
	int Q4Q1 = teleport(relay_object, getRelayLoc(recipient));
	clearList(args);
	if (isValid(relay_object)) {
		message(relay_object, "teleported", args);
	}
	return();
}

function int isHumanBodyType(int Q65M) {
	return((Q65M == 0x0190) || (Q65M == 0x0191));
}

function int is_human_corpse(obj it) {
	if (isCorpse(it)) {
		int item_type_id = getCorpseBodyType(it);
		if (isHumanBodyType(item_type_id)) {
			return(0x01);
		}
	}
	return(0x00);
}

function int is_poison_creature(obj victim) {
	if (!isMobile(victim)) {
		return(0x00);
	}
	int object_type = getObjType(victim);
	switch(object_type) {
	case 0x18
	case 0x1A
	case 0x32
	case 0x38
	case 0x03
		return(0x01);
		break;
	default
		return(0x00);
		break;
	}
	return(0x00);
}

function void cleanup_corpse_contents(obj corpse) {
	list container_contents_list;
	getContents(container_contents_list, corpse);
	int num = numInList(container_contents_list);
	for (int i = 0x00; i < num; i++) {
		obj item_from_corpse = container_contents_list[i];
		if (isHair(item_from_corpse)) {
			deleteObject(item_from_corpse);
		} else {
			int teleport_result = teleport(item_from_corpse, getLocation(corpse));
		}
	}
	deleteObject(corpse);
	return();
}

function loc find_valid_spawn_location(loc where) {
	loc target_location;
	list spawn_trees_list = 0x0FE6, 0x0FE7, 0x0FE8, 0x0FE9, 0x0FEA, 0x0FEB, 0x0FEC, 0x0FED, 0x0FEE;
	loc blah = where;
	if (objectsNearby(spawn_trees_list, blah, 0x06, 0x0FEA)) {
		target_location = blah;
		return(target_location);
	}
	list spawn_grass_list = 0x120E, 0x120F, 0x1210, 0x1211, 0x1212, 0x1213, 0x1214, 0x1215, 0x1216;
	if (objectsNearby(spawn_grass_list, blah, 0x06, 0x1216)) {
		target_location = blah;
		return(target_location);
	}
	return(target_location);
}

function int count_objects_in_range(obj user, int Q4KF, loc Q5HP) {
	list valid_item_types = 0x0A26, 0x0A27, 0x0A28, 0x0A29, 0x142F, 0x1433, 0x1437, 0x1853, 0x1857, 0x1C16;
	list nearby_objects;
	int count = 0x00;
	getObjectsInRange(nearby_objects, target_location, 0x02);
	int objects_count = numInList(nearby_objects);
	int valid_types_count = numInList(valid_item_types);
	for (int i = 0x00; i < objects_count; i++) {
		int object_type_id = getObjType(nearby_objects[i]);
		for (int type_index = 0x00; type_index < valid_types_count; type_index++) {
			if (object_type_id == (valid_item_types[type_index])) {
				count++;
				if (use_items_flag) {
					useItem(user, nearby_objects[i]);
				}
			}
		}
	}
	return(count);
}

function void reveal_and_notify(obj target) {
	remove_invis_and_hidesk(target, 0x00);
	list args;
	message(target, "uninvis", args);
	return();
}

function void set_look_at_text(obj it, string desc) {
	setObjVar(it, "lookAtText", desc);
	return();
}

function void cleanup_spellbook_item(obj it) {
	obj container = containedBy(it);
	if (container == NULL()) {
		destroyOne(it);
		return();
	}
	if (!isSpellbook(container)) {
		destroyOne(it);
	}
	return();
}

function int is_britannia_area(loc where) {
	return((getX(where) >= 0x1400) && (getY(where) >= 0x0900) && (getX(where) <= 0x17FF) && (getY(where) <= 0x0FFF));
}

function int is_leaving_britannia(loc Q5U8, loc dest) {
	return(is_britannia_area(origin) && (!is_britannia_area(dest)));
}

function int is_entering_britannia(loc Q5U8, loc dest) {
	return((!is_britannia_area(origin)) && is_britannia_area(dest));
}

function int is_crossing_britannia_boundary(loc Q5U8, loc dest) {
	return(is_entering_britannia(origin, dest) || is_leaving_britannia(origin, dest));
}

function int is_undead_npc(obj it) {
	if (isNPC(it)) {
		switch(getObjType(it)) {
		case 0x46
		case 0x47
		case 0x48
		case 0x4B
		case 0x4C
		case 0x50
		case 0x51
		case 0x55
		case 0x56
		case 0x57
		case 0x5F
		case 0xCE
		case 0x03E2
		case 0x023D
		case 0xD2
		case 0xDA
		case 0xDB
			return(0x01);
			break;
		}
	}
	return(0x00);
}

function int can_mobile_cross_boundary(obj Q68D, loc Q5U8, loc dest) {
	if (isPlayer(mobile)) {
		if (is_entering_britannia(origin, dest)) {
			if (isGoldAccount(mobile)) {
				return(0x01);
			} else {
				return(0x00);
			}
		} else {
			if (is_leaving_britannia(origin, dest)) {
				if (isRiding(mobile)) {
				}
			}
		}
		return(0x01);
	}
	if (isNPC(mobile)) {
		if (is_undead_npc(mobile)) {
			if (is_leaving_britannia(origin, dest)) {
				return(0x00);
			} else {
				return(0x01);
			}
		}
		return(0x01);
	}
	return(0x01);
}

function int check_britannia_boundary_allowed(obj Q68D, loc Q5U8, loc dest, string Q4HF) {
	if (!can_mobile_cross_boundary(mobile, origin, dest)) {
		string msg = "You must be a registered UO Gold user to ";
		concat(msg, action);
		concat(msg, ".");
		systemMessage(mobile, msg);
		return(0x00);
	}
	return(0x01);
}

function void teleport_followers(obj boss, loc destination) {
	list mobs;
	list boss_list;
	obj it;
	int should_teleport = 0x00;
	getMobsInRange(mobs, getLocation(boss), 0x19);
	for (int i = 0x00; i < numInList(mobs); i++) {
		it = mobs[i];
		should_teleport = 0x00;
		if (hasObjListVar(it, "myBoss")) {
			getObjListVar(boss_list, it, "myBoss");
			if (isInList(boss_list, boss)) {
				if (getLeader(it) == boss) {
					should_teleport = 0x01;
				}
			}
		} else {
			if (isNPC(it)) {
				if (getLeader(it) == boss) {
					should_teleport = 0x01;
				}
			}
		}
		if (should_teleport) {
			if (check_britannia_boundary_allowed(it, getLocation(it), destination, "teleport there")) {
				int r = teleport(it, destination);
			}
		}
	}
	return();
}
