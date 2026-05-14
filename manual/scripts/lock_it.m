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

function int set_lock_level(obj it, int start, int stop) {
	lockLevel = random(start, stop);
	setObjVar(it, "lockLevel", lockLevel);
	return(0x01);
}

function void apply_lock(obj item) {
	if (!hasObjVar(item, "isLocked")) {
		int level = getObjVar(item, "lockLevel");
		setObjVar(item, "isLocked", level);
	}
	return();
}
