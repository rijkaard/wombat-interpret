inherits globals;

member int lockLevel;

function int lock_it(obj lock_obj, int start, int stop) {
	if (!hasObjVar(lock_obj, "isLocked")) {
		attachScript(lock_obj, "locked");
		lockLevel = random(start, stop);
		setObjVar(lock_obj, "isLocked", lockLevel);
		setObjVar(lock_obj, "lockLevel", lockLevel);
		return(0x01);
	}
	return(0x00);
}

function int set_lock_level(obj lock_obj, int start, int stop) {
	lockLevel = random(start, stop);
	setObjVar(it, "lockLevel", lockLevel);
	return(0x01);
}

function void apply_lock(obj lock_obj) {
	if (!hasObjVar(lock_target, "isLocked")) {
		int level = getObjVar(lock_target, "lockLevel");
		setObjVar(lock_target, "isLocked", level);
	}
	return();
}
