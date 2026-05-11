inherits housestuff;

trigger creation {
	setObjVar(this, "predesc", "a house key");
	setObjVar(this, "lookAtText", "a house key");
	return(0x01);
}

function void attach_lockdown_script(obj it) {
	attachScript(it, "lockdown");
	return();
}

function void detach_lockdown_script(obj it) {
	detachScript(it, "lockdown");
	return();
}

function int check_has_lockdown_script(obj it) {
	return(hasScript(it, "lockdown"));
}

function int key_unlocks_house(obj key, obj house) {
	list key_unlock_list;
	getObjListVar(key_unlock_list, key, "whatIUnlock");
	list unlock_list;
	if (hasObjVar(house, "myhousedoors")) {
		getObjListVar(unlock_list, house, "myhousedoors");
	}
	int contents_item_count = numInList(unlock_list);
	for (int door_index = 0x00; door_index < contents_item_count; door_index++) {
		if (isInList(key_unlock_list, unlock_list[door_index])) {
			return(0x01);
		}
	}
	return(0x00);
}

function int Q4X8(obj key, obj Q68S, obj it) {
	loc where = getLocation(Q68S);
	obj house = Q4YP(Q68S, where);
	if (!isValid(house)) {
		systemMessage(Q68S, "You are not around your house.");
		return(0x00);
	}
	if (!key_unlocks_house(key, house)) {
		systemMessage(Q68S, "This key is not for this house.");
		return(0x00);
	}
	if (check_has_lockdown_script(it)) {
		detach_lockdown_script(it);
		systemMessage(Q68S, "You release that locked down object.");
	} else {
		attach_lockdown_script(it);
		systemMessage(Q68S, "You lock that down.");
	}
	return(0x01);
}

function int check_has_locked_script(obj it) {
	return(hasScript(it, "locked"));
}

function int key_unlocks_object(obj key, obj it) {
	list key_unlock_list;
	getObjListVar(key_unlock_list, key, "whatIUnlock");
	return(isInList(key_unlock_list, it));
}
