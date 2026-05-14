trigger use {
	list nearby;
	getObjectsInRange(nearby, getLocation(this), 0x01);
	systemMessage(user, "Objects Here:");
	for (int i = (numInList(nearby) - 0x01); i >= 0x00; i--) {
		obj obj = nearby[i];
		int z = getZ(getLocation(obj));
		systemMessage(user, "(" + z + "-" + (z + getHeight(obj)) + ") '" + getName(obj) + "' Type:" + getObjType(obj));
	}
	return(0x01);
}
