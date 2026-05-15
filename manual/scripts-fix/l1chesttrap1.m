trigger use {
	list args;
	messageToRange(getLocation(this), 0x03, "trapCheck", args);
	return(0x01);
}
