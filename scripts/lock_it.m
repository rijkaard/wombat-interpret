inherits globals;

member int lockLevel;

function int lock_it(obj Q4XN, int start, int stop) {
	if (!hasObjVar(Q4XN, "isLocked")) {
		attachScript(Q4XN, "locked");
		lockLevel = random(start, stop);
		setObjVar(Q4XN, "isLocked", lockLevel);
		setObjVar(Q4XN, "lockLevel", lockLevel);
		return(0x01);
	}
	return(0x00);
}

function int set_random_lock_level(obj Q4XN, int start, int stop) {
	lockLevel = random(start, stop);
	setObjVar(lock_target, "lockLevel", lockLevel);
	return(0x01);
}

function void apply_lock(obj Q4XN) {
	if (!hasObjVar(lock_target, "isLocked")) {
		int level = getObjVar(lock_target, "lockLevel");
		setObjVar(lock_target, "isLocked", level);
	}
	return();
}
