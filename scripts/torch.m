inherits itemmanip;

forward void extinguish_light_source();

forward void Q63J(obj user);

function int activate_light_source() {
	int current_container_type = getObjType(this);
	switch(current_container_type) {
	case 0x0A28
	case 0x0F64
	case 0x0F6B
		setObjVar(this, "burning", 0x00);
		break;
	case 0x0A18
	case 0x0A1D
	case 0x0A25
		setObjVar(this, "fuel", 0x64);
		setObjVar(this, "burning", 0x00);
		break;
	case 0x0B1A
	case 0x0A0F
	case 0x0A15
	case 0x0A1A
	case 0x0A22
	case 0x0A12
		setObjVar(this, "fuel", 0x64);
		setObjVar(this, "burning", 0x01);
		callback(this, 0x1E, 0x39);
		break;
	case 0x0A26
	case 0x0A27
	case 0x0A29
	case 0x1853
	case 0x1857
	case 0x1849
	case 0x184D
		setObjVar(this, "burning", 0x00);
		break;
	case 0x0B1A
	case 0x0B1D
	case 0x0B26
	case 0x1854
	case 0x1858
	case 0x184A
	case 0x184E
		setObjVar(this, "burning", 0x01);
		break;
	}
	return(0x01);
}

function int light_torch_or_candle(obj user) {
	int current_container_type = getObjType(this);
	if (hasObjVar(this, "fuel")) {
		int fuel = getObjVar(this, "fuel");
	}
	switch(current_container_type) {
	case 0x0A26
		setObjVar(this, "burning", 0x01);
		setType(this, 0x0B1A);
		break;
	case 0x0A27
		setObjVar(this, "burning", 0x01);
		setType(this, 0x0B1D);
		break;
	case 0x0A29
		setObjVar(this, "burning", 0x01);
		setType(this, 0x0B26);
		break;
	case 0x1853
		setObjVar(this, "burning", 0x01);
		setType(this, 0x1854);
		break;
	case 0x1857
		setObjVar(this, "burning", 0x01);
		setType(this, 0x1858);
		break;
	case 0x1849
		setObjVar(this, "burning", 0x01);
		setType(this, 0x184A);
		break;
	case 0x184D
		setObjVar(this, "burning", 0x01);
		setType(this, 0x184E);
		break;
	case 0x0A28
		int container_result;
		obj user_backpack = getBackpack(user);
		obj lit_candle_object = requestCreateObjectAt(0x0A0F, getLocation(user));
		setObjVar(this, "fuel", 0x64);
		setObjVar(lit_candle_object, "burning", 0x01);
		attachscript(lit_candle_object, "torch");
		callback(lit_candle_object, 0x1E, 0x39);
		if (!isInContainer(this)) {
			container_result = teleport(lit_candle_object, getLocation(this));
			if (getQuantity(this) > 0x01) {
				destroyOne(this);
				if (canHold(user_backpack, this)) {
					systemMessage(user, "You put the remaining unlit candles into your backpack.");
					container_result = putObjContainer(this, user_backpack);
				} else {
					systemMessage(user, "You put the remaining unlit candles at your feet.");
					container_result = teleport(this, getLocation(user));
				}
			}
		} else {
			destroyOne(this);
			if (getItemAtSlot(user, 0x02) != NULL()) {
				systemMessage(user, "You cannot hold the candle, so it has been placed at your feet.");
			} else {
				container_result = equipObj(lit_candle_object, user, 0x02);
				systemMessage(user, "You put the candle in your left hand.");
			}
		}
		if (getQuantity(this) == 0x01) {
			destroyOne(this);
		}
		break;
	case 0x0F64
	case 0x0F6B
		user_backpack = getBackpack(user);
		obj lit_torch_object = requestCreateObjectAt(0x0A12, getLocation(user));
		setObjVar(this, "fuel", 0x64);
		setObjVar(lit_torch_object, "burning", 0x01);
		attachscript(lit_torch_object, "torch");
		callback(lit_torch_object, 0x1E, 0x39);
		if (!isInContainer(this)) {
			container_result = teleport(lit_torch_object, getLocation(this));
			if (getQuantity(this) > 0x01) {
				destroyOne(this);
				if (canHold(user_backpack, this)) {
					systemMessage(user, "You put the remaining unlit torches into your backpack.");
					container_result = putObjContainer(this, user_backpack);
				} else {
					systemMessage(user, "You put the remaining unlit torches at your feet.");
					container_result = teleport(this, getLocation(user));
				}
			}
		} else {
			destroyOne(this);
			if (getItemAtSlot(user, 0x02) != NULL()) {
				systemMessage(user, "You cannot hold the torch, so it has been placed at your feet.");
			} else {
				container_result = equipObj(lit_torch_object, user, 0x02);
				systemMessage(user, "You put the torch in your left hand.");
			}
		}
		if (getQuantity(this) == 0x01) {
			destroyOne(this);
		}
		break;
	case 0x0A18
	case 0x0A1D
	case 0x0A25
		if (fuel > 0x00) {
			setObjVar(this, "burning", 0x01);
			callback(this, 0x1E, 0x39);
			setType(this, current_container_type - 0x03);
		} else {
			systemMessage(user, "The lantern is out of fuel.");
		}
		break;
	default
		return(0x00);
		break;
	}
	sfx(getLocation(this), 0x47, 0x00);
	return(0x01);
}

function int blow_out_light_source(obj user) {
	int current_container_type = getObjType(this);
	if (hasObjVar(this, "fuel")) {
		int fuel = getObjVar(this, "fuel");
	}
	switch(current_container_type) {
	case 0x0B1A
		setObjVar(this, "burning", 0x00);
		setType(this, 0x0A26);
		break;
	case 0x0B1D
		setObjVar(this, "burning", 0x00);
		setType(this, 0x0A27);
		break;
	case 0x0B26
		setObjVar(this, "burning", 0x00);
		setType(this, 0x0A29);
		break;
	case 0x1854
		setObjVar(this, "burning", 0x00);
		setType(this, 0x1853);
		break;
	case 0x1858
		setObjVar(this, "burning", 0x00);
		setType(this, 0x1857);
		break;
	case 0x184A
		setObjVar(this, "burning", 0x00);
		setType(this, 0x1849);
		break;
	case 0x184E
		setObjVar(this, "burning", 0x00);
		setType(this, 0x184D);
		break;
	case 0x0A0F
		systemMessage(user, "You blow out the candle, and discard it.");
		destroyOne(this);
		break;
	case 0x0A12
		systemMessage(user, "You douse the torch, and discard it.");
		destroyOne(this);
		break;
	case 0x0A15
	case 0x0A1A
	case 0x0A22
		setObjVar(this, "burning", 0x00);
		setType(this, current_container_type + 0x03);
		break;
	default
		return(0x00);
		break;
	}
	sfx(getLocation(this), 0x47, 0x00);
	return(0x01);
}

function void Q63J(obj user) {
	if (!light_torch_or_candle(user)) {
		int Q527 = blow_out_light_source(user);
	}
	return();
}

function void extinguish_light_source() {
	int current_container_type = getObjType(this);
	switch(current_container_type) {
	case 0x0A0F
	case 0x0A28
	case 0x0A12
		deleteObject(this);
	case 0x0A15
		setObjVar(this, "burning", 0x00);
		setType(this, 0x0A18);
		break;
	case 0x0A1A
		setObjVar(this, "burning", 0x00);
		setType(this, 0x0A1D);
		break;
	case 0x0A22
		setObjVar(this, "burning", 0x00);
		setType(this, 0x0A25);
		break;
	}
	return();
}

trigger creation {
	return(activate_light_source());
}

trigger use {
	Q63J(user);
	return(0x01);
}

trigger callback(0x39) {
	int burning = getObjVar(this, "burning");
	if (burning == 0x01) {
		int fuel = getObjVar(this, "fuel");
		setObjVar(this, "fuel", fuel - 0x01);
		if (fuel - 0x01 > 0x00) {
			callback(this, 0x1E, 0x39);
		} else {
			extinguish_light_source();
		}
	}
	return(0x01);
}

trigger wasdropped {
	int Q62A = getObjType(this);
	int given_item;
	obj container;
	int burning = getObjVar(this, "burning");
	if (burning == 0x01) {
		container = containedBy(this);
		obj Q4O2;
		if (container != NULL()) {
			Q4O2 = getItemAtSlot(dropper, 0x01);
			if (Q4O2 == this) {
				return(0x01);
			}
			Q4O2 = getItemAtSlot(dropper, 0x02);
			if (Q4O2 == this) {
				return(0x01);
			}
			Q63J(dropper);
		}
	}
	return(0x01);
}

trigger message("ignite") {
	obj Q68S = args[0x00];
	int Q527 = light_torch_or_candle(Q68S);
	return(0x00);
}

trigger message("douse") {
	obj Q68S = args[0x00];
	int Q527 = blow_out_light_source(Q68S);
	return(0x00);
}

trigger message("toggle") {
	obj Q68S = args[0x00];
	Q63J(Q68S);
	return(0x00);
}
