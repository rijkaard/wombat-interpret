inherits globals;

function string build_hint_rumor_message(obj this) {
	obj crystal_obj;
	int item_type_id;
	int target_level;
	string target_name;
	string target_state;
	loc location;
	obj item_or_npc_reference;
	string possession_description;
	int quest_stage;
	int has_crystal_var;
	int location_description_type;
	string desc;
	loc location_coordinate;
	has_crystal_var = getHint(this, 0x03, item_type_id, crystal_obj, target_level, target_name, target_state, location, item_or_npc_reference, possession_description, quest_stage);
	if (has_crystal_var) {
		string hint_message;
		string location_area_name;
		hint_message = "I have heard rumors that ";
		if (possession_description == "") {
			hint_message = hint_message + target_name;
			hint_message = hint_message + " is ";
		} else {
			hint_message = hint_message + possession_description;
			hint_message = hint_message + " has ";
			hint_message = hint_message + target_name;
		}
		desc = "";
		location_description_type = getLocalizedDesc(location_area_name, location_coordinate, location, getLocation(this));
		loc actual_target_location = location;
		if (location_description_type > 0x00) {
			if ((location_description_type == 0x02) || (location_description_type == 0x04)) {
				desc = desc + "here ";
			}
			desc = desc + "in ";
			desc = desc + location_area_name;
			if (location_description_type == 0x03) {
				actual_target_location = location_coordinate;
			}
		}
		if (desc != "") {
			hint_message = hint_message + " ";
			hint_message = hint_message + desc;
			hint_message = hint_message + ", ";
		}
		loc Q4VS = getLocation(this);
		string compass_direction = getDirection(Q4VS, actual_target_location);
		hint_message = hint_message + compass_direction;
		hint_message = hint_message + ".";
	} else {
		hint_message = "I have heard no rumors.";
	}
	return(hint_message);
}

function string build_hint_debug_info(obj this) {
	obj crystal_obj;
	int item_type_id;
	int target_level;
	string target_name;
	string target_state;
	loc location;
	obj item_or_npc_reference;
	string possession_description;
	int quest_stage;
	int has_crystal_var;
	int location_description_type;
	string desc;
	loc location_coordinate;
	has_crystal_var = getHint(this, 0x03, item_type_id, crystal_obj, target_level, target_name, target_state, location, item_or_npc_reference, possession_description, quest_stage);
	if (has_crystal_var) {
		string hint_message;
		string location_area_name;
		hint_message = objToStr(crystal_obj);
		hint_message = hint_message + " ";
		location_area_name = target_level;
		hint_message = hint_message + location_area_name;
		hint_message = hint_message + " ";
		hint_message = hint_message + target_name;
		hint_message = hint_message + " ";
		hint_message = hint_message + target_state;
		hint_message = hint_message + " ";
		location_area_name = getX(location);
		hint_message = hint_message + location_area_name;
		hint_message = hint_message + " ";
		location_area_name = getY(location);
		hint_message = hint_message + location_area_name;
		hint_message = hint_message + " ";
		location_area_name = getZ(location);
		hint_message = hint_message + location_area_name;
		hint_message = hint_message + " ";
		location_area_name = objToStr(item_or_npc_reference);
		hint_message = hint_message + location_area_name;
		hint_message = hint_message + " ";
		hint_message = hint_message + possession_description;
		hint_message = hint_message + " ";
		location_area_name = quest_stage;
		hint_message = hint_message + location_area_name;
		hint_message = hint_message + " ";
		desc = "";
		location_description_type = getLocalizedDesc(location_area_name, location_coordinate, location, getLocation(this));
		if (location_description_type > 0x00) {
			if (location_description_type == 0x02) {
				desc = desc + "here ";
			}
			desc = desc + "in ";
			desc = desc + location_area_name;
		}
		hint_message = hint_message + "+";
		hint_message = hint_message + desc;
		hint_message = hint_message + "+ ";
		location_area_name = getX(location_coordinate);
		hint_message = hint_message + location_area_name;
		hint_message = hint_message + " ";
		location_area_name = getY(location_coordinate);
		hint_message = hint_message + location_area_name;
		hint_message = hint_message + " ";
		location_area_name = getZ(location_coordinate);
		hint_message = hint_message + location_area_name;
		hint_message = hint_message + " ";
	} else {
		hint_message = "None";
	}
	return(hint_message);
}

trigger speech("*") {
	list args;
	split(args, arg);
	string Q698;
	string hint;
	int Q55T = numInList(args);
	int i;
	for (i = 0x00; i < Q55T; i++) {
		Q698 = args[i];
		if (Q698 == "hint") {
			hint = build_hint_rumor_message(this);
			bark(this, hint);
			return(0x01);
		}
		if (Q698 == "hinttest") {
			hint = build_hint_debug_info(this);
			bark(this, hint);
			return(0x01);
		}
	}
	return(0x00);
}
