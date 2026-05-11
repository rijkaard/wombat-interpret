inherits globals;

trigger use {
	targetObj(user, this);
	return(0x00);
}

function void dump_resource_info(obj Q4XN, int Q65M) {
	list resource_names;
	int cumulative_raw_skills;
	int count;
	string resource_name;
	string min_amount;
	string max_amount;
	string region_amount;
	string custom_amount;
	int target_level;
	string item_message_text = "Type ";
	string type_id_str = item_type_id;
	item_message_text = item_message_text + type_id_str;
	item_message_text = item_message_text + ":";
	bark(crystal_obj, item_message_text);
	int result_code = getResourcesOnObj(crystal_obj, item_type_id, resource_names);
	if (result_code == 0x00) {
		bark(crystal_obj, "error");
		return();
	}
	cumulative_raw_skills = numInList(resource_names);
	for (count = 0x00; count < cumulative_raw_skills; count++) {
		resource_name = resource_names[count];
		result_code = getResource(target_level, crystal_obj, resource_name, item_type_id, 0x00);
		if (result_code == 0x00) {
			min_amount = "error";
		} else {
			min_amount = target_level;
		}
		result_code = getResource(target_level, crystal_obj, resource_name, item_type_id, 0x01);
		if (result_code == 0x00) {
			max_amount = "error";
		} else {
			max_amount = target_level;
		}
		result_code = getResource(target_level, crystal_obj, resource_name, item_type_id, 0x02);
		if (result_code == 0x00) {
			region_amount = "error";
		} else {
			region_amount = target_level;
		}
		result_code = getResource(target_level, crystal_obj, resource_name, item_type_id, 0x03);
		if (result_code == 0x00) {
			custom_amount = "error";
		} else {
			custom_amount = target_level;
		}
		item_message_text = resource_name;
		item_message_text = item_message_text + " ";
		item_message_text = item_message_text + min_amount;
		item_message_text = item_message_text + " ";
		item_message_text = item_message_text + max_amount;
		item_message_text = item_message_text + " ";
		item_message_text = item_message_text + region_amount;
		item_message_text = item_message_text + " ";
		item_message_text = item_message_text + custom_amount;
		bark(crystal_obj, item_message_text);
	}
	return();
}

trigger targetobj {
	dump_resource_info(usedon, 0x00);
	dump_resource_info(usedon, 0x01);
	dump_resource_info(usedon, 0x02);
	dump_resource_info(usedon, 0x03);
	return(0x00);
}
