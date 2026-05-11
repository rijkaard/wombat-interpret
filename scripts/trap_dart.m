inherits trap_globals;

trigger creation {
	setObjVar(this, "trapType", 0x03);
	setObjVar(this, "trapLevel", 0x01);
	return(0x00);
}

trigger message("removeTrap") {
	clear_trap_vars();
	detachScript(this, "trap_dart");
	return(0x00);
}

trigger message("triggerTrap") {
	obj user;
	user = args[0x00];
	if (get_is_locked(user, this) > 0x00) {
		return(0x01);
	}
	barkTo(this, user, "A dart imbeds itself into your flesh.");
	int Q52T = 0x01;
	if (hasObjVar(this, "trapLevel")) {
		Q52T = getObjVar(this, "trapLevel");
	}
	int damage = random(0x05, 0x0F) * Q52T;
	doDamage(this, user, damage);
	clear_trap_vars();
	detachScript(this, "trap_dart");
	return(0x01);
}
