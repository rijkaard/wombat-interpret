inherits globals;

trigger use {
	list args;
	if (!hasObjVar(this, "trapLocation")) {
		systemMessage(this, "No Trap Location Variable.");
		return(0x00);
	}
	loc trapLocation = getObjVar(this, "trapLocation");
	messageToRange(trapLocation, 0x02, "disarm", args);
	callback(this, 0x0258, 0x26);
	return(0x01);
}

trigger callback(0x26) {
	list args;
	loc trapLocation = getObjVar(this, "trapLocation");
	messageToRange(trapLocation, 0x02, "reset", args);
	return(0x00);
}
