inherits housestuff;

function void placeholder_cleanup_function(obj Q5AO, loc Q5CV) {
	return();
}

function obj Q4WU(obj Q4H5, obj user, loc place) {
	int Q65M;
	if (!isHousingOkay(place, 0x01)) {
		barkTo(user, user, "Housing can not be created in this area.");
		return(NULL());
	}
	if (!hasObjVar(Q4H5, "myhousetype")) {
		Q65M = 0x00;
	} else {
		Q65M = getobjvar_int(Q4H5, "myhousetype");
	}
	loc Q5CV = Q4X1(Q65M, place);
	Q5NG = (0x00 - 0x07);
	obj Q5AO = Q4X5(Q65M, Q5CV);
	if (Q5AO == NULL()) {
		string Q58D = format_placement_error_message(Q5NG, "house", "valid terrain");
		barkTo(user, user, Q58D);
		return(Q5AO);
	}
	placeholder_cleanup_function(Q5AO, Q5CV);
	setObjVar(Q5AO, "mydeed", Q4H5);
	return(Q5AO);
}

function int create_house_deed_key(obj user, obj Q5AO, obj Q5AB, obj Q5AP, int bank) {
	loc user_location = getLocation(user);
	loc Q4VS = getLocation(house_door_object);
	moveDir(Q4VS, 0x04);
	list available_key_types = 0x100E, 0x100F, 0x1010, 0x1013;
	int num = random(0x00, (numInList(available_key_types) - 0x01));
	int selected_key_type = available_key_types[num];
	obj key = NULL();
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
	if (key_destination_container == NULL()) {
		key = createGlobalObjectAt(selected_key_type, user_location);
		barkTo(user, user, "A house key is now at my feet.");
	} else {
		key = createGlobalObjectIn(selected_key_type, key_destination_container);
		if (bank) {
			barkTo(user, user, "A house key is now in my safety deposit box.");
		} else {
			barkTo(user, user, "A house key is now in my backpack.");
		}
	}
	if (key == NULL()) {
		bark(user, "Ack, a key could not be created!");
		deleteObject(deed_object);
		return(0x00);
	}
	attachScript(key, "key");
	list unlock_list;
	if (hasObjVar(deed_object, "myhousedoors")) {
		getObjListVar(unlock_list, deed_object, "myhousedoors");
	}
	int contents_item_count = numInList(unlock_list);
	for (int door_index = 0x00; door_index < contents_item_count; door_index++) {
		house_door_object = unlock_list[door_index];
		attach_lockable_to_key(house_door_object, key);
	}
	if (optional_extra_door != NULL()) {
		attach_lockable_to_key(optional_extra_door, key);
	}
	attachScript(key, "housekey");
	return(0x01);
}

function int Q4WZ(obj Q5AO, obj Q4H5, obj user) {
	transferAllResources(Q5AO, Q4H5);
	reset_multi_decay(Q5AO);
	obj Q5AB = NULL();
	if (hasObjVar(Q5AO, "myhousedoor")) {
		Q5AB = getobjvar_obj(Q5AO, "myhousedoor");
	}
	obj Q5AP = NULL();
	if (hasObjVar(Q5AO, "myhousesign")) {
		Q5AP = getobjvar_obj(Q5AO, "myhousesign");
	}
	string Q4F8 = getName(user);
	if (Q5AP != NULL()) {
		setObjVar(Q5AP, "creatorId", user);
		setObjVar(Q5AP, "creatorName", Q4F8);
	} else {
		setObjVar(Q5AO, "creatorId", user);
		setObjVar(Q5AO, "creatorName", Q4F8);
	}
	int Q5NC = create_house_deed_key(user, Q5AO, Q5AB, Q5AP, 0x00);
	Q5NC = create_house_deed_key(user, Q5AO, Q5AB, Q5AP, 0x01);
	if (Q5AO != NULL()) {
		deleteObject(Q4H5);
	}
	return(0x01);
}

trigger targetloc {
	if (!isInMap(place)) {
		return(0x00);
	}
	if (!Q58Z(user, this)) {
		return(0x00);
	}
	obj Q5AO = Q4WU(this, user, place);
	if (Q5AO != NULL()) {
		int Q5ND = Q4WZ(Q5AO, this, user);
	}
	return(0x01);
}

trigger use {
	if (!Q58Z(user, this)) {
		return(0x00);
	}
	int Q65M;
	if (!hasObjVar(this, "myhousetype")) {
		Q65M = 0x00;
	} else {
		Q65M = getobjvar_int(this, "myhousetype");
	}
	loc Q63N;
	loc Q48Y;
	int Q4XN = calculate_door_gump_id(Q65M, 0x00);
	int Q69W = 0x00;
	if (getMultiExtents(Q4XN, Q63N, Q48Y)) {
		Q69W = getY(Q48Y);
	}
	barkTo(user, user, "Where do you wish to build the house?");
	targetlocmulti(user, this, Q4XN, 0x00, Q69W, 0x00);
	return(0x01);
}

trigger creation {
	int Q5AU = 0x00;
	if (!hasObjVar(this, "myhousetype")) {
		setObjVar(this, "myhousetype", Q5AU);
	} else {
		Q5AU = getobjvar_int(this, "myhousetype");
	}
	setObjVar(this, "mybasevalue", Q4WX(Q5AU));
	return(0x01);
}

trigger canbuy {
	if (!getCompileFlag(0x02)) {
		return(0x01);
	}
	if (!Q590(buyer, this)) {
		return(0x00);
	}
	return(0x01);
}
