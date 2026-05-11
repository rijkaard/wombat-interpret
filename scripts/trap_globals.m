inherits globals;

forward void clear_trap_vars();

forward int get_is_locked(obj , obj );

function void clear_trap_vars() {
	removeObjVar(this, "trapLevel");
	removeObjVar(this, "trapType");
	return();
}

function int get_is_locked(obj user, obj this) {
	int locked = 0x00;
	if (hasObjVar(this, "isLocked")) {
		locked = getObjVar(this, "isLocked");
	}
	return(locked);
}

trigger creation {
	setObjVar(this, "isTrap", 0x01);
	return(0x00);
}

trigger use {
	list Q63G;
	Q63G = user, this;
	if (!hasObjVar(this, "disabled")) {
		message(this, "triggerTrap", Q63G);
	}
	return(0x01);
}
