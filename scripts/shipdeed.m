inherits shipstuff;

function int create_ship_key(obj ship, obj user, obj Q5AO, int bank) {
	loc Q4VS = getLocation(user);
	list available_key_types = 0x100E, 0x100F, 0x1010, 0x1013;
	int num = random(0x00, (numInList(available_key_types) - 0x01));
	int selected_key_type = available_key_types[num];
	obj key_destination_container = NULL();
	if (bank) {
		fixBank(user);
		key_destination_container = getItemAtSlot(user, 0x1D);
		if (key_destination_container == NULL()) {
			key_destination_container = getBackpack(user);
			bank = 0x00;
		}
	} else {
		key_destination_container = getBackpack(user);
	}
	obj key = NULL();
	if (key_destination_container == NULL()) {
		key = createGlobalObjectAt(selected_key_type, Q4VS);
		barkTo(user, user, "A ship's key is now at my feet.");
	} else {
		key = createGlobalObjectIn(selected_key_type, key_destination_container);
		if (bank) {
			barkTo(user, user, "A ship's key is now in my safety deposit box.");
		} else {
			barkTo(user, user, "A ship's key is now in my backpack.");
		}
	}
	if (key == NULL()) {
		barkTo(user, user, "Ack, a key could not be created!");
		return(0x00);
	}
	attachScript(key, "key");
	attachScript(key, "shipkey");
	list Q5Z5;
	if (hasObjVar(ship_obj, "myhousedoors")) {
		getObjListVar(Q5Z5, ship_obj, "myhousedoors");
	}
	obj ship_door;
	int door_count = numInList(Q5Z5);
	for (int door_index = 0x00; door_index < door_count; door_index++) {
		ship_door = Q5Z5[door_index];
		attach_lockable_to_key(ship_door, key);
	}
	return(0x01);
}

trigger targetloc {
	if (!isInMap(place)) {
		return(0x00);
	}
	if (!check_deed_place_allowed(user, this)) {
		return(0x00);
	}
	int Q5SR;
	if (getDistanceInTiles(place, getLocation(user)) > 0x06) {
		barkTo(user, user, "That location is too far away.");
		return(0x01);
	}
	if (!hasObjVar(this, "myshiptype")) {
		Q5SR = 0x00;
	} else {
		Q5SR = getObjVar(this, "myshiptype");
	}
	placement_elev = 0x00 - 0x05;
	obj Q5AO = create_ship_at(Q5SR, place);
	if (Q5AO == NULL()) {
		string Q58D = format_placement_error_message(placement_elev, "ship", "water");
		barkTo(user, user, Q58D);
		return(0x01);
	}
	transferAllResources(Q5AO, this);
	obj Q62O = NULL();
	if (hasObjVar(Q5AO, "myshiptillerman")) {
		Q62O = getObjVar(Q5AO, "myshiptillerman");
	}
	if (Q62O != NULL()) {
		setObjVar(Q62O, "creatorId", user);
		string Q4F8 = getName(user);
		setObjVar(Q62O, "creatorName", Q4F8);
	}
	int Q5NC = create_ship_key(this, user, Q5AO, 0x00);
	Q5NC = create_ship_key(this, user, Q5AO, 0x01);
	deleteObject(this);
	return(0x01);
}

trigger use {
	if (!check_deed_place_allowed(user, this)) {
		return(0x00);
	}
	int Q5SR;
	if (!hasObjVar(this, "myshiptype")) {
		Q5SR = 0x00;
	} else {
		Q5SR = getObjVar(this, "myshiptype");
	}
	int multi = calculate_multi_index(Q5SR, 0x00);
	barkTo(user, user, "Where do you wish to place the ship?");
	targetlocmulti(user, this, multi, 0x00, 0x00, 0x00);
	return(0x01);
}

trigger creation {
	int Q5AU = 0x00;
	if (!hasObjVar(this, "myshiptype")) {
		setObjVar(this, "myshiptype", Q5AU);
	} else {
		Q5AU = getObjVar(this, "myshiptype");
	}
	setObjVar(this, "mybasevalue", calculate_component_cost(Q5AU));
	return(0x01);
}

trigger canbuy {
	if (!getCompileFlag(0x02)) {
		return(0x01);
	}
	if (!check_deed_buy_allowed(buyer, this)) {
		return(0x00);
	}
	return(0x01);
}
