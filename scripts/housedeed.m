inherits housestuff;

function void placeholder_cleanup_function(obj Q5AO, loc Q5CV) {
	return();
}

function obj place_house_from_deed(obj Q4H5, obj user, loc place) {
	int house_type;
	if (!isHousingOkay(place, 0x01)) {
		barkTo(user, user, "Housing can not be created in this area.");
		return(NULL());
	}
	if (!hasObjVar(deed, "myhousetype")) {
		house_type = 0x00;
	} else {
		house_type = getobjvar_int(deed, "myhousetype");
	}
	loc adjusted_loc = adjust_placement_loc(house_type, place);
	placement_z_offset = (0x00 - 0x07);
	obj house = place_house(house_type, adjusted_loc);
	if (house == NULL()) {
		string error_msg = format_placement_error_message(placement_z_offset, "house", "valid terrain");
		barkTo(user, user, error_msg);
		return(house);
	}
	placeholder_cleanup_function(house, adjusted_loc);
	setObjVar(house, "mydeed", deed);
	return(house);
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
		deleteObject(house_object);
		return(0x00);
	}
	attachScript(key, "key");
	list Q5Z5;
	if (hasObjVar(house_object, "myhousedoors")) {
		getObjListVar(Q5Z5, house_object, "myhousedoors");
	}
	int door_count = numInList(Q5Z5);
	for (int door_index = 0x00; door_index < door_count; door_index++) {
		house_door_object = Q5Z5[door_index];
		attach_lockable_to_key(house_door_object, key);
	}
	if (house_sign_object != NULL()) {
		attach_lockable_to_key(house_sign_object, key);
	}
	attachScript(key, "housekey");
	return(0x01);
}

function int initialize_placed_house(obj Q5AO, obj Q4H5, obj user) {
	transferAllResources(house, deed);
	reset_multi_decay(house);
	obj door = NULL();
	if (hasObjVar(house, "myhousedoor")) {
		door = getobjvar_obj(house, "myhousedoor");
	}
	obj sign = NULL();
	if (hasObjVar(house, "myhousesign")) {
		sign = getobjvar_obj(house, "myhousesign");
	}
	string creator_name = getName(user);
	if (sign != NULL()) {
		setObjVar(sign, "creatorId", user);
		setObjVar(sign, "creatorName", creator_name);
	} else {
		setObjVar(house, "creatorId", user);
		setObjVar(house, "creatorName", creator_name);
	}
	int key_result = create_house_deed_key(user, house, door, sign, 0x00);
	key_result = create_house_deed_key(user, house, door, sign, 0x01);
	if (house != NULL()) {
		deleteObject(deed);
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
	obj Q5AO = place_house_from_deed(this, user, place);
	if (Q5AO != NULL()) {
		int Q5ND = initialize_placed_house(Q5AO, this, user);
	}
	return(0x01);
}

trigger use {
	if (!check_deed_place_allowed(user, this)) {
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
	setObjVar(this, "mybasevalue", get_house_base_value(Q5AU));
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
