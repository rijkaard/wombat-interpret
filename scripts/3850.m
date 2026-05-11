inherits potion;

trigger use {
	if (!consume_potion(user)) {
		return(0x00);
	}
	if (has_free_hand_to_drink_potion(user) == 0x00) {
		return(0x00);
	}
	setInvisible(user, 0x00);
	int power = 0x01;
	if (hasObjVar(this, "power")) {
		power = getObjVar(this, "power");
	}
	if ((hasScript(user, "poisoned")) || (hasObjVar(user, "poison_strength"))) {
		systemMessage(user, "You are already poisoned.");
	} else {
		setObjVar(user, "poison_strength", power);
		attachScript(user, "poisoned");
	}
	obj Q4NN = createGlobalObjectOn(this, 0x0F0E);
	destroyOne(this);
	return(0x00);
}
