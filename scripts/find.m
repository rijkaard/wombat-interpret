member list Q4QN;

member int Q5E0;

function int filter_objects_by_criteria(list Q57R) {
	int message_queue_count = numInList(objects_to_filter_list);
	if (hasObjVar(this, "findScript")) {
		int previous_list_count = message_queue_count;
		message_queue_count = 0x00;
		string find_script_name = getObjVar(this, "findScript");
		for (int i = 0x00; i < previous_list_count; i++) {
			obj container_obj = objects_to_filter_list[0x00];
			removeItem(objects_to_filter_list, 0x00);
			if (hasScript(container_obj, find_script_name)) {
				message_queue_count++;
				append(objects_to_filter_list, container_obj);
			}
		}
	}
	if (hasObjVar(this, "findTemplate")) {
		previous_list_count = message_queue_count;
		message_queue_count = 0x00;
		int find_template_id = getObjVar(this, "findTemplate");
		for (i = 0x00; i < previous_list_count; i++) {
			container_obj = objects_to_filter_list[0x00];
			removeItem(objects_to_filter_list, 0x00);
			if (getTemplate(container_obj) == find_template_id) {
				message_queue_count++;
				append(objects_to_filter_list, container_obj);
			}
		}
	}
	if (hasObjVar(this, "findObjVarInt")) {
		previous_list_count = message_queue_count;
		message_queue_count = 0x00;
		string find_objvar_name = getObjVar(this, "findObjVarInt");
		int objvar_min_value = getObjVar(this, "minValue");
		int objvar_max_value = getObjVar(this, "maxValue");
		for (i = 0x00; i < previous_list_count; i++) {
			container_obj = objects_to_filter_list[0x00];
			removeItem(objects_to_filter_list, 0x00);
			if (hasObjVar(container_obj, find_objvar_name)) {
				int val = getObjVar(container_obj, find_objvar_name);
				if ((val >= objvar_min_value) && (val <= objvar_max_value)) {
					message_queue_count++;
					append(objects_to_filter_list, container_obj);
				}
			}
		}
	}
	if (hasObjVar(this, "findObjVarObj")) {
		previous_list_count = message_queue_count;
		message_queue_count = 0x00;
		find_objvar_name = getObjVar(this, "findObjVarObj");
		obj expected_objvar_value = getObjVar(this, "objValue");
		for (i = 0x00; i < previous_list_count; i++) {
			container_obj = objects_to_filter_list[0x00];
			removeItem(objects_to_filter_list, 0x00);
			if (hasObjVar(container_obj, find_objvar_name)) {
				if (expected_objvar_value == getObjVar(container_obj, find_objvar_name)) {
					message_queue_count++;
					append(objects_to_filter_list, container_obj);
				}
			}
		}
	}
	if (hasObjVar(this, "findFame")) {
		previous_list_count = message_queue_count;
		message_queue_count = 0x00;
		int fame_threshold = getObjVar(this, "findFame");
		for (i = 0x00; i < previous_list_count; i++) {
			container_obj = objects_to_filter_list[0x00];
			removeItem(objects_to_filter_list, 0x00);
			if (getFame(container_obj) >= fame_threshold) {
				message_queue_count++;
				append(objects_to_filter_list, container_obj);
			}
		}
	}
	return(message_queue_count);
}

function void scan() {
	clearList(Q4QN);
	if (hasObjVar(this, "findMobiles")) {
		getMobsInRange(Q4QN, getLocation(this), 0x1388);
	} else {
		if (hasObjVar(this, "findPlayers")) {
			getPlayersInRange(Q4QN, getLocation(this), 0x1388);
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
	int given_item = teleport(sender, getLocation(Q4QN[Q5FR]));
	return(0x00);
}
