inherits globals;

member int lockLevel;

function int lock_it(obj target, int start, int stop) {
	if (!hasObjVar(target, "isLocked")) {
		attachScript(target, "locked");
		lockLevel = random(start, stop);
		setObjVar(target, "isLocked", lockLevel);
		setObjVar(target, "lockLevel", lockLevel);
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
