inherits add_door_to_key;

function int check_mobile_has_house_key(obj house, obj Q5HY) {
	obj house_door_object = NULL();
	if (hasObjVar(house, "myhousedoor")) {
		house_door_object = getObjVar(house, "myhousedoor");
	}
	if (house_door_object == NULL()) {
		if (hasObjListVar(house, "myhousedoors")) {
			list unlock_list;
			getObjListVar(unlock_list, house, "myhousedoors");
			if (numInList(unlock_list) > 0x00) {
				house_door_object = unlock_list[0x00];
			}
		}
	}
	if (house_door_object == NULL()) {
		return(0x00);
	}
	obj has_crystal_var = mobileHasObjWithListObjOfObj(target_player, "whatIUnlock", house_door_object);
	if (has_crystal_var == NULL()) {
		return(0x00);
	}
	return(0x01);
}

function int Q4X6(obj house, obj Q5HY) {
	return(check_mobile_has_house_key(house, Q5HY));
}

function string format_placement_error_message(int num, string name, string terrain) {
	string current_item_in_contents = "A ";
	concat(current_item_in_contents, name);
	concat(current_item_in_contents, " can not be created here.");
	if (num == (0x00 - 0x09)) {
		current_item_in_contents = "A ";
		concat(current_item_in_contents, name);
		concat(current_item_in_contents, " can not be created here.  A living creature is blocking the ");
		concat(current_item_in_contents, name);
		concat(current_item_in_contents, ".");
		return(current_item_in_contents);
	}
	if (num == (0x00 - 0x05)) {
		current_item_in_contents = "A ";
		concat(current_item_in_contents, name);
		concat(current_item_in_contents, " can not be created here.  Either something is blocking the ");
		concat(current_item_in_contents, name);
		concat(current_item_in_contents, " or part of the ");
		concat(current_item_in_contents, name);
		concat(current_item_in_contents, " would not be on ");
		concat(current_item_in_contents, terrain);
		concat(current_item_in_contents, ".");
		return(current_item_in_contents);
	}
	if (num <= (0x00 - 0x02)) {
		current_item_in_contents = "An internal error occured.  Please notify a game master that you received this message.");
		return(current_item_in_contents);
	}
	if (num == (0x00 - 0x01)) {
		current_item_in_contents = "A ";
		concat(current_item_in_contents, name);
		concat(current_item_in_contents, " can not be created here.");
		return(current_item_in_contents);
	}
	if (num == 0x00) {
		current_item_in_contents = "A ";
		concat(current_item_in_contents, name);
		concat(current_item_in_contents, " can not be created here.  Either something is blocking the ");
		concat(current_item_in_contents, name);
		concat(current_item_in_contents, " or part of the ");
		concat(current_item_in_contents, name);
		concat(current_item_in_contents, " would not be on ");
		concat(current_item_in_contents, terrain);
		concat(current_item_in_contents, ".");
		return(current_item_in_contents);
	}
	if (num > 0x00) {
		current_item_in_contents = "";
		return(current_item_in_contents);
	}
	return(current_item_in_contents);
}

function void reset_multi_decay(obj multi) {
	if (getDecayMax(multi) == 0xFFFF) {
		return;
	}
	int location_description_type = setDecayCount(multi, 0x00);
	setObjVar(multi, "decayvisits", 0x00);
	return;
}

function int is_multi_decaying(obj multi) {
	int decay_count = getDecayCount(multi);
	if (decay_count > 0x00) {
		return(0x01);
	}
	return(0x00);
}

function int Q4TL(obj me) {
	obj multi = getMultiSlaveId(me);
	int Q4FW = getDecayCount(multi);
	if (getDecayMax(multi) == 0xFFFF) {
		resetMultiCarriedDecay(multi);
		return(0x00);
	}
	if (Q4FW > 0x00) {
		reset_multi_decay(multi);
		resetMultiCarriedDecay(multi);
		return(0x01);
	}
	return(0x00);
}

function int has_custom_multi_name(obj multi) {
	return(hasObjVar(multi, "mymultiname"));
}

function string Q58N(obj multi) {
	string name = getObjVar(multi, "mymultiname");
	return(name);
}

function void set_custom_multi_name(obj multi, string name) {
	setObjVar(multi, "mymultiname", name);
	return;
}

function void remove_custom_multi_name(obj multi) {
	removeObjVar(multi, "mymultiname");
	return;
}

function int Q58K(obj Q5AK, obj Q68S, string Q68D) {
	if (Q4X6(Q5AK, Q68S)) {
		if (Q4TL(Q5AK)) {
			string Q5CQ = "Your ";
			concat(Q5CQ, Q68D);
			concat(Q5CQ, "'s age and its contents have been refreshed.");
			systemMessage(Q68S, Q5CQ);
			string Q5AS;
			getCurrentTimeStr(Q5AS);
			setObjVar(Q5AK, "refreshtime", Q5AS);
			return(0x01);
		}
	}
	return(0x00);
}

function int Q58L(obj Q5AK, list Q68S, string Q68D) {
	int Q52R = numInList(Q68S);
	obj Q5HY;
	for (int i = 0x00; i < Q52R; i++) {
		Q5HY = Q68S[i];
		if (Q58K(Q5AK, Q5HY, Q68D)) {
			return(0x01);
		}
	}
	return(0x00);
}

function void Q4D1(obj me, obj Q68S, string Q68D) {
	obj Q5AK = getMultiSlaveId(me);
	if (is_multi_decaying(Q5AK)) {
		int Q527 = Q58K(Q5AK, Q68S, Q68D);
	}
	return();
}

function void Q58J(obj me, obj Q68S, string Q68D) {
	string Q5XK;
	obj multi = getMultiSlaveId(me);
	int Q4H3 = getDecayMax(multi);
	if (Q4H3 == 0xFFFF) {
		Q5XK = " is ageless.";
	} else {
		int decay_count = getDecayCount(multi);
		if (decay_count == 0x00) {
			Q5XK = " is like new.";
		} else {
			if (decay_count < (Q4H3 / 0x04)) {
				Q5XK = " is slightly worn.";
			} else {
				if (decay_count < (0x02 * Q4H3 / 0x04)) {
					Q5XK = " is somewhat worn.";
				} else {
					if (decay_count < (0x03 * Q4H3 / 0x04)) {
						Q5XK = " is fairly worn.";
					} else {
						if (decay_count < (0x13 * Q4H3 / 0x14)) {
							Q5XK = " is greatly worn.";
						} else {
							Q5XK = " is in danger of collapsing.";
						}
					}
				}
			}
		}
	}
	string Q5CQ = "This ";
	concat(Q5CQ, item_obj);
	concat(Q5CQ, Q5XK);
	barkTo(me, target_player, Q5CQ);
	return();
}

function int Q58Y(obj Q5AK) {
	list Q57V;
	loc Q4VS = getLocation(Q5AK);
	getMobsInRange(Q57V, Q4VS, 0x07);
	int num = numInList(Q57V);
	if (num > 0x00) {
		Q4TL(Q5AK);
		return(0x01);
	}
	return(0x00);
}

function int get_multi_decay_type(obj multi) {
	if (hasScript(multi, "housedecay")) {
		return(0x00);
	} else {
		if (hasScript(multi, "shipdecay")) {
			return(0x01);
		}
	}
	return(0x02);
}

function obj Q4YP(obj user, loc where) {
	list Q4ND;
	getObjectsInRange(Q4ND, where, 0x02);
	int num = numInList(Q4ND);
	for (int i = 0x00; i < num; i++) {
		obj it = Q4ND[i];
		if (isMultiComp(it)) {
			obj multi = getMultiSlaveId(it);
			if (get_multi_decay_type(multi) == 0x00) {
				if (Q4X6(multi, user)) {
					return(multi);
				}
			}
		}
	}
	return(NULL());
}

function void Q4WQ(obj house, obj it) {
	list Q5AV;
	if (hasObjListVar(house, "vendors")) {
		getObjListVar(Q5AV, house, "vendors");
	}
	appendToList(Q5AV, it);
	setObjVar(house, "vendors", Q5AV);
	return();
}

function int Q4WR(obj house) {
	list Q5AV;
	if (hasObjListVar(house, "vendors")) {
		getObjListVar(Q5AV, house, "vendors");
	}
	if (numInList(Q5AV) >= 0x01) {
		return(0x00);
	}
	return(0x01);
}

function void Q4WY(obj house, list Q5AV) {
	if (hasObjListVar(house, "vendors")) {
		getObjListVar(Q5AV, house, "vendors");
	}
	return();
}

function void Q4X2(obj house, obj vendor) {
	if (hasObjListVar(house, "vendors")) {
		list Q5AV;
		getObjListVar(Q5AV, house, "vendors");
		removeSpecificItem(Q5AV, vendor);
		if (numInList(Q5AV) > 0x00) {
			setObjVar(house, "vendors", Q5AV);
		} else {
			removeObjVar(house, "vendors");
		}
	}
	return();
}

function void Q4WS(obj house) {
	list Q5AV;
	Q4WY(house, Q5AV);
	obj vendor;
	int num = numInList(Q5AV);
	for (int i = 0x00; i < num; i++) {
		vendor = Q5AV[i];
		if (isValid(vendor)) {
			list args;
			appendToList(args, house);
			message(vendor, "housedecay", args);
		}
	}
	removeObjVar(house, "vendors");
	return();
}

function void remove_guildstone(obj multi) {
	removeObjVar(multi, "guildstone");
	return();
}

function void Q58I(obj multi, obj Q5WA) {
	setObjVar(multi, "guildstone", Q5WA);
	return();
}

function int has_guildstone(obj multi) {
	return(hasObjVar(multi, "guildstone"));
}

function obj Q58M(obj multi) {
	obj Q5WA = NULL();
	if (hasObjVar(multi, "guildstone")) {
		Q5WA = getObjVar(multi, "guildstone");
	}
	return(Q5WA);
}

function int Q58X(obj multi, obj Q5WA) {
	if (has_guildstone(multi)) {
		return(0x00);
	}
	Q58I(multi, Q5WA);
	return(0x01);
}

function int Q4ST(obj Q4H5) {
	if (!hasObjVar(ship_deed, "myshiptype")) {
		return(0x00 - 0x01);
	}
	return(getobjvar_int(ship_deed, "myshiptype"));
}

function int Q4S1(obj Q4H5) {
	if (!hasObjVar(ship_deed, "myhousetype")) {
		return(0x00 - 0x01);
	}
	return(getobjvar_int(ship_deed, "myhousetype"));
}

function int Q4A4(obj Q68S, int Q4OX) {
	if (getFameLevel(target_player) < Q4OX) {
		return(0x00);
	}
	return(0x01);
}

function int Q4A3(obj Q68S, int Q4X9) {
	int Q4OX = 0x00;
	switch(Q4X9) {
	case 0x00
	case 0x01
	case 0x02
	case 0x03
	case 0x04
	case 0x05
	case 0x14
		Q4OX = 0x02;
		break;
	case 0x06
	case 0x07
		Q4OX = 0x01;
		break;
	case 0x08
	case 0x09
	case 0x0A
		Q4OX = 0x03;
		break;
	case 0x0B
	case 0x0C
	case 0x0D
		Q4OX = 0x04;
		break;
	}
	return(Q4A4(Q68S, Q4OX));
}

function int Q4A6(obj Q68S, int Q5SR) {
	int Q4OX = 0x00;
	switch(Q5SR) {
	case 0x00
	case 0x01
		Q4OX = 0x02;
		break;
	case 0x02
	case 0x03
		Q4OX = 0x03;
		break;
	case 0x04
	case 0x05
		Q4OX = 0x04;
		break;
	}
	return(Q4A4(Q68S, Q4OX));
}

function int Q4A5(obj Q68S, obj Q4H5) {
	int Q65M = Q4S1(Q4H5);
	if (Q65M >= 0x00) {
		return(Q4A3(Q68S, Q65M));
	} else {
		Q65M = Q4ST(Q4H5);
		if (Q65M >= 0x00) {
			return(Q4A6(Q68S, Q65M));
		}
	}
	return(0x01);
}

function int Q591(obj Q4H5) {
	int Q65M = Q4S1(Q4H5);
	if (Q65M >= 0x00) {
		return(0x00);
	} else {
		Q65M = Q4ST(Q4H5);
		if (Q65M >= 0x00) {
			return(0x01);
		}
	}
	return(0x02);
}

function void handle_multi_callback(obj multi, obj Q68S) {
	return();
}

function obj get_multi_null_object(obj multi) {
	return(NULL());
}

function void cleanup_multi_object(obj Q68S, obj multi) {
	return();
}

function void process_multi_object_event(obj Q68S, obj multi) {
	return();
}

function obj get_null_result(obj Q68S) {
	return(NULL());
}

function obj get_null_object(obj Q68S) {
	return(NULL());
}

function obj Q596(obj Q68S, int Q65M) {
	switch(Q65M) {
	case 0x00
		return(get_null_object(Q68S));
		break;
	case 0x01
		return(get_null_result(Q68S));
		break;
	}
	return(NULL());
}

function int Q594(obj Q68S, int Q65M) {
	obj multi = Q596(Q68S, Q65M);
	if (multi != NULL()) {
		return(0x00);
	}
	return(0x01);
}

function int Q590(obj user, obj Q4H5) {
	if (getCompileFlag(0x02)) {
		if (!Q4A5(user, Q4H5)) {
			barkTo(Q4H5, user, "You are not famous enough to buy this!");
			return(0x00);
		}
	}
	return(0x01);
}

function int Q58Z(obj user, obj Q4H5) {
	if (getCompileFlag(0x02)) {
		if (!Q4A5(user, Q4H5)) {
			barkTo(Q4H5, user, "You are not famous enough to build this!");
			return(0x00);
		}
		if (!Q594(user, Q591(Q4H5))) {
			barkTo(Q4H5, user, "You already own one of those!");
			return(0x00);
		}
	}
	return(0x01);
}
