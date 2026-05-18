inherits globals;

trigger use {
	list args;
	loc trapLocation = 0x154C, 0xBB, 0x00;
	messageToRange(trapLocation, 0x05, "reset", args);
	return(0x01);
}
