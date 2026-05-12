member list scan_results;

member int match_count;

function int filter_objects(list Q57R) {
	int match_count = numInList(objects_to_filter);
	if (hasObjVar(this, "findScript")) {
		int previous_list_count = match_count;
		match_count = 0x00;
		string find_script_name = getObjVar(this, "findScript");
		for (int i = 0x00; i < previous_list_count; i++) {
			obj candidate = objects_to_filter[0x00];
			removeItem(objects_to_filter, 0x00);
			if (hasScript(candidate, find_script_name)) {
				match_count++;
				append(objects_to_filter, candidate);
			}
		}
	}
	if (hasObjVar(this, "findTemplate")) {
		previous_list_count = match_count;
		match_count = 0x00;
		int find_template_id = getObjVar(this, "findTemplate");
		for (i = 0x00; i < previous_list_count; i++) {
			candidate = objects_to_filter[0x00];
			removeItem(objects_to_filter, 0x00);
			if (getTemplate(candidate) == find_template_id) {
				match_count++;
				append(objects_to_filter, candidate);
			}
		}
	}
	if (hasObjVar(this, "findObjVarInt")) {
		previous_list_count = match_count;
		match_count = 0x00;
		string find_objvar_name = getObjVar(this, "findObjVarInt");
		int objvar_min_value = getObjVar(this, "minValue");
		int objvar_max_value = getObjVar(this, "maxValue");
		for (i = 0x00; i < previous_list_count; i++) {
			candidate = objects_to_filter[0x00];
			removeItem(objects_to_filter, 0x00);
			if (hasObjVar(candidate, find_objvar_name)) {
				int val = getObjVar(candidate, find_objvar_name);
				if ((val >= objvar_min_value) && (val <= objvar_max_value)) {
					match_count++;
					append(objects_to_filter, candidate);
				}
			}
		}
	}
	if (hasObjVar(this, "findObjVarObj")) {
		previous_list_count = match_count;
		match_count = 0x00;
		find_objvar_name = getObjVar(this, "findObjVarObj");
		obj expected_objvar_value = getObjVar(this, "objValue");
		for (i = 0x00; i < previous_list_count; i++) {
			candidate = objects_to_filter[0x00];
			removeItem(objects_to_filter, 0x00);
			if (hasObjVar(candidate, find_objvar_name)) {
				if (expected_objvar_value == getObjVar(candidate, find_objvar_name)) {
					match_count++;
					append(objects_to_filter, candidate);
				}
			}
		}
	}
	if (hasObjVar(this, "findFame")) {
		previous_list_count = match_count;
		match_count = 0x00;
		int fame_threshold = getObjVar(this, "findFame");
		for (i = 0x00; i < previous_list_count; i++) {
			candidate = objects_to_filter[0x00];
			removeItem(objects_to_filter, 0x00);
			if (getFame(candidate) >= fame_threshold) {
				match_count++;
				append(objects_to_filter, candidate);
			}
		}
	}
	return(match_count);
}

function void scan() {
	clearList(scan_results);
	if (hasObjVar(this, "findMobiles")) {
		getMobsInRange(scan_results, getLocation(this), 0x1388);
	} else {
		if (hasObjVar(this, "findPlayers")) {
			getPlayersInRange(scan_results, getLocation(this), 0x1388);
		}
	}
	match_count = filter_objects(scan_results);
	return();
}

trigger use {
	if (!isEditing(user)) {
		systemMessage(user, "This is a GM only tool.");
		return(0x01);
	}
	systemMessage(user, "Enter a search command:");
	textEntry(this, user, 0x029A, 0x00, "Enter a search command:");
	return(0x01);
}

trigger textentry(0x029A) {
	if (!isEditing(sender)) {
		systemMessage(sender, "This is a GM only tool.");
		return(0x00);
	}
	if (text == "scan") {
		scan();
		systemMessage(sender, "" + match_count + " matching mobiles were found.");
		return(0x00);
	}
	int Q5FR = text;
	if ((Q5FR < 0x00) || (Q5FR >= match_count)) {
		systemMessage(sender, "Invalid mobile");
		return(0x00);
	}
	int Q4Q1 = teleport(sender, getLocation(scan_results[Q5FR]));
	return(0x00);
}
