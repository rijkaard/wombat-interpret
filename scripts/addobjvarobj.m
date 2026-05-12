member obj item_to_add;

trigger use {
	item_to_add = NULL();
	systemMessage(user, "What would you like to add?");
	targetObj(user, this);
	return(0x00);
}

trigger targetobj {
	if (usedon == NULL()) {
		return(0x00);
	}
	if (item_to_add == NULL()) {
		item_to_add = usedon;
		systemMessage(user, "What would you like to add " + getName(usedon) + " to?");
		targetObj(user, this);
	} else {
		string Q5FA;
		if (hasObjVar(this, "objVarListSetName")) {
			Q5FA = getObjVar(this, "objVarListSetName");
			int Q4Q1 = addToObjVarListSet(usedon, Q5FA, item_to_add);
		}
		if (hasObjVar(this, "objVarObjName")) {
			Q5FA = getObjVar(this, "objVarObjName");
			setObjVar(usedon, Q5FA, item_to_add);
		}
	}
	return(0x00);
}
