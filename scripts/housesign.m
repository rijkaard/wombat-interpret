inherits housestuff;

function void clear_lock(obj lock_obj) {
	if (hasScript(it, "locked")) {
		detachScript(it, "locked");
	}
	if (hasObjVar(it, "isLocked")) {
		removeObjVar(it, "isLocked");
	}
	if (hasObjVar(it, "lockLevel")) {
		removeObjVar(it, "lockLevel");
	}
	return();
}

trigger creation {
	clear_lock(this);
	obj Q5AK = getMultiSlaveId(this);
	setObjVar(Q5AK, "myhousesign", this);
	return(0x01);
}

trigger objectloaded {
	clear_lock(this);
	return(0x01);
}

trigger use {
	obj Q5AK = getMultiSlaveId(this);
	if (has_house_key(Q5AK, user) || isEditing(user)) {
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
	if (has_house_key(Q5AK, sender) || isEditing(sender)) {
		if (text == "") {
			if (has_name(Q5AK)) {
				clear_name(Q5AK);
				barkTo(this, sender, "I now say nothing.");
			}
		} else {
			string Q5N7 = "I now say ";
			concat(Q5N7, text);
			concat(Q5N7, ".");
			barkTo(this, sender, Q5N7);
			set_name(Q5AK, text);
		}
	}
	return(0x00);
}

trigger lookedat {
	obj Q5AK = getMultiSlaveId(this);
	if (has_name(Q5AK)) {
		barkTo(this, looker, get_custom_multi_name(Q5AK));
		bark_decay_status(this, looker, "house");
		return(0x00);
	}
	bark_decay_status(this, looker, "house");
	return(0x01);
}
