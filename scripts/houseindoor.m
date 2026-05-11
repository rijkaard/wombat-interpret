inherits housestuff;

trigger creation {
	int Q53S = set_random_lock_level(this, 0x0100, 0x0100);
	obj Q5AK = getMultiSlaveId(this);
	setObjVar(Q5AK, "myhousedoor", this);
	list unlock_list;
	if (hasObjVar(Q5AK, "myhousedoors")) {
		getObjListVar(unlock_list, Q5AK, "myhousedoors");
	}
	appendToList(unlock_list, this);
	setObjVar(Q5AK, "myhousedoors", unlock_list);
	return(0x01);
}

trigger use {
	if (hasObjVar(this, "isLocked")) {
		int Q5GC = isOnMulti(user, getMultiSlaveId(this));
		int Q4IE = getDirectionInternal(getLocation(user), getLocation(this));
		if ((Q5GC) && (Q4IE >= 0x05) && (Q4IE <= 0x07)) {
			barkTo(user, user, "That is locked, but is usable from the inside.");
			return(0x01);
		}
		barkTo(user, user, "That is locked.");
		return(0x00);
	}
	return(0x01);
}
