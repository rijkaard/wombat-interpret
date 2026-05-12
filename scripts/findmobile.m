member list Q4QN;

member int Q5E0;

function int filter_objects_by_criteria(list Q57R) {
	int match_count = numInList(objects_to_filter_list);
	if (hasObjVar(this, "findScript")) {
		int previous_list_count = match_count;
		match_count = 0x00;
		string find_script_name = getObjVar(this, "findScript");
		for (int i = 0x00; i < previous_list_count; i++) {
			obj candidate = objects_to_filter_list[0x00];
			removeItem(objects_to_filter_list, 0x00);
			if (hasScript(candidate, find_script_name)) {
				match_count++;
				append(objects_to_filter_list, candidate);
			}
		}
	}
	if (hasObjVar(this, "findTemplate")) {
		previous_list_count = match_count;
		match_count = 0x00;
		int find_template_id = getObjVar(this, "findTemplate");
		for (i = 0x00; i < previous_list_count; i++) {
			candidate = objects_to_filter_list[0x00];
			removeItem(objects_to_filter_list, 0x00);
			if (getTemplate(candidate) == find_template_id) {
				match_count++;
				append(objects_to_filter_list, candidate);
			}
		}
	}
	return(match_count);
}

function void scan() {
	clearList(Q4QN);
	if (hasObjVar(this, "findMobiles")) {
		getMobsInRange(Q4QN, getLocation(this), 0x01F4);
	} else {
		if (hasObjVar(this, "findPlayers")) {
			getPlayersInRange(Q4QN, getLocation(this), 0x01F4);
		}
	}
	Q5E0 = filter_objects_by_criteria(Q4QN);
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
		systemMessage(sender, "" + Q5E0 + " matching mobiles were found.");
		return(0x00);
	}
	int Q5FR = text;
	if ((Q5FR < 0x00) || (Q5FR >= Q5E0)) {
		systemMessage(sender, "Invalid mobile");
		return(0x00);
	}
	int Q4Q1 = teleport(sender, getLocation(Q4QN[Q5FR]));
	return(0x00);
}
