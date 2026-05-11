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
	Q4D1(this, user, "house");
	if (hasObjVar(this, "isLocked")) {
		obj multi = getMultiSlaveId(this);
		int Q5GC = isOnMulti(user, multi);
		int Q4IE = getDirectionInternal(getLocation(user), getLocation(this));
		if ((Q5GC) && (Q4IE >= 0x03) && (Q4IE <= 0x05)) {
			barkTo(user, user, "That is locked, but is usable from the inside.");
			return(0x01);
		}
		if (Q4X6(multi, user)) {
			barkTo(user, user, "You quickly unlock, use, and relock the door.");
			return(0x01);
		}
		if (isEditing(user)) {
			barkTo(user, user, "That is locked, but you open it with your godly powers.");
			return(0x01);
		}
		barkTo(user, user, "That is locked.");
		return(0x00);
	}
	return(0x01);
}
