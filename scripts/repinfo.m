trigger use {
	if (!hasObjVar(this, "usableByPublic")) {
		if (!isEditing(user)) {
			return(0x01);
		}
	}
	systemMessage(user, "Who would you like the status of?");
	targetObj(user, this);
	return(0x00);
}

function void display_object_list_var(obj user, obj target, string Q539) {
	if (!hasObjVar(target, var_name_list)) {
		return();
	}
	string current_item_in_contents = var_name_list + ": ";
	list object_list;
	getObjListVar(object_list, target, var_name_list);
	for (int i = 0x00; i < numInList(object_list); i++) {
		obj location_coordinate = object_list[i];
		if (!isValid(object_list[i])) {
			concat(current_item_in_contents, "(" + objtoint(location_coordinate) + "), ");
		} else {
			concat(current_item_in_contents, getName(location_coordinate) + ", ");
		}
	}
	systemMessage(user, current_item_in_contents);
	return();
}

function void display_integer_var(obj user, obj target, string Q676) {
	if (!hasObjVar(target, var_name)) {
		return();
	}
	string current_item_in_contents = var_name + ": ";
	int val = getObjVar(target, var_name);
	systemMessage(user, current_item_in_contents + val);
	return();
}

function void display_object_var(obj user, obj target, string Q676) {
	if (!hasObjVar(target, var_name)) {
		return();
	}
	string current_item_in_contents = var_name + ": ";
	obj location_coordinate = getObjVar(target, var_name);
	if (!isValid(location_coordinate)) {
		concat(current_item_in_contents, "(" + objtoint(location_coordinate) + "), ");
	} else {
		concat(current_item_in_contents, getName(location_coordinate) + ", ");
	}
	systemMessage(user, current_item_in_contents);
	return();
}

trigger targetobj {
	if (!hasObjVar(this, "usableByPublic")) {
		if (!isEditing(user)) {
			return(0x01);
		}
	}
	if (usedon == NULL()) {
		return(0x00);
	}
	systemMessage(user, "" + getName(usedon) + " has the following flags:");
	display_object_list_var(user, usedon, "aggressionVictimList");
	display_object_list_var(user, usedon, "lawfullyDamaged");
	display_object_list_var(user, usedon, "canReportIdList");
	display_object_list_var(user, usedon, "crimeVictimList");
	display_integer_var(user, usedon, "murderCount");
	display_integer_var(user, usedon, "criminal");
	display_object_var(user, usedon, "controller");
	return(0x00);
}
