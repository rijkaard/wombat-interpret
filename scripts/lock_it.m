inherits globals;

member int lockLevel;

function int lock_it(obj item, int start, int stop) {
	if (!hasObjVar(item, "isLocked")) {
		attachScript(item, "locked");
		lockLevel = random(start, stop);
		setObjVar(item, "isLocked", lockLevel);
		setObjVar(item, "lockLevel", lockLevel);
		return(0x01);
	}
	return(0x00);
}

function int set_random_lock_level(obj item, int start, int stop) {
	lockLevel = random(start, stop);
	setObjVar(lock_target, "lockLevel", lockLevel);
	return(0x01);
}

function void apply_lock(obj item) {
	if (!hasObjVar(lock_target, "isLocked")) {
		int level = getObjVar(lock_target, "lockLevel");
		setObjVar(lock_target, "isLocked", level);
	}
	return();
}
