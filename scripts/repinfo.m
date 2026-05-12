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
	if (!hasObjVar(target, var_name)) {
		return();
	}
	string msg = var_name + ": ";
	list object_list;
	getObjListVar(object_list, target, var_name);
	for (int i = 0x00; i < numInList(object_list); i++) {
		obj list_item = object_list[i];
		if (!isValid(object_list[i])) {
			concat(msg, "(" + objtoint(list_item) + "), ");
		} else {
			concat(msg, getName(list_item) + ", ");
		}
	}
	systemMessage(user, msg);
	return();
}

function void display_integer_var(obj user, obj target, string Q676) {
	if (!hasObjVar(target, var_name)) {
		return();
	}
	string msg = var_name + ": ";
	int val = getObjVar(target, var_name);
	systemMessage(user, msg + val);
	return();
}

function void display_object_var(obj user, obj target, string Q676) {
	if (!hasObjVar(target, var_name)) {
		return();
	}
	string msg = var_name + ": ";
	obj list_item = getObjVar(target, var_name);
	if (!isValid(list_item)) {
		concat(msg, "(" + objtoint(list_item) + "), ");
	} else {
		concat(msg, getName(list_item) + ", ");
	}
	systemMessage(user, msg);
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
