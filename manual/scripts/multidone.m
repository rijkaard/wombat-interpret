trigger creation {
	list args;
	obj slave;
	obj deed;
	slave = getMultiSlaveId(this);
	if (slave != NULL()) {
		if (hasObjVar(slave, "mydeed")) {
			deed = getobjvar_obj(slave, "mydeed");
			appendToList(args, slave);
			message(deed, "multidone", args);
		}
	}
	detachScript(this, "multidone");
	return(0x01);
}
