inherits housestuff;

function void unlock_door_object(obj Q4XN) {
	if (hasScript(crystal_obj, "locked")) {
		detachScript(crystal_obj, "locked");
	}
	if (hasObjVar(crystal_obj, "isLocked")) {
		removeObjVar(crystal_obj, "isLocked");
	}
	if (hasObjVar(crystal_obj, "lockLevel")) {
		removeObjVar(crystal_obj, "lockLevel");
	}
	return();
}

trigger creation {
	unlock_door_object(this);
	obj Q5AK = getMultiSlaveId(this);
	setObjVar(Q5AK, "myhousesign", this);
	return(0x01);
}

trigger objectloaded {
	unlock_door_object(this);
	return(0x01);
}

trigger use {
	obj Q5AK = getMultiSlaveId(this);
	if (mobile_has_house_key(Q5AK, user) || isEditing(user)) {
		systemMessage(user, "What dost thou wish the sign to say?");
		textEntry(this, user, 0x17, 0x00, "");
	}
	return(0x00);
}

trigger textentry(0x17) {
	if (button == 0x00) {
		return(0x00);
	}
	obj Q5AK = getMultiSlaveId(this);
	if (mobile_has_house_key(Q5AK, sender) || isEditing(sender)) {
		if (text == "") {
			if (has_custom_multi_name(Q5AK)) {
				remove_custom_multi_name(Q5AK);
				barkTo(this, sender, "I now say nothing.");
			}
		} else {
			string Q5N7 = "I now say ";
			concat(Q5N7, text);
			concat(Q5N7, ".");
			barkTo(this, sender, Q5N7);
			set_custom_multi_name(Q5AK, text);
		}
	}
	return(0x00);
}

trigger lookedat {
	obj Q5AK = getMultiSlaveId(this);
	if (has_custom_multi_name(Q5AK)) {
		barkTo(this, looker, get_custom_multi_name(Q5AK));
		bark_decay_status(this, looker, "house");
		return(0x00);
	}
	bark_decay_status(this, looker, "house");
	return(0x01);
}
