inherits globals;

member obj master;

member loc master_loc;

trigger creation {
	master_loc = 0x144F, 0x0261, 0x03;
	list Q5GN;
	getObjectsAt(Q5GN, master_loc);
	for (int i = 0x00; i < numInList(Q5GN); i++) {
		if (hasScript(Q5GN[i], "dec_orbmaster")) {
			master = Q5GN[i];
		}
	}
	return(0x00);
}

trigger use {
	list Q5DQ;
	message(master, "makeMeTalk", Q5DQ);
	return(0x00);
}

trigger speech("*") {
	list args = arg;
	message(master, "newAddition", args);
	return(0x00);
}
