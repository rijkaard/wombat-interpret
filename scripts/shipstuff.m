inherits multistuff;

member int Q43W;

member int Q58A;

member int Q5NG;

member int Q65T;

trigger creation {
	if (!Q58A) {
		Q43W = 0x03;
		Q58A = 0x01;
	}
	return(0x01);
}

function void attach_ship_hack_to_occupants(obj ship) {
	list nearby_players;
	getPlayersOnMulti(nearby_players, ship);
	int num = numInList(nearby_players);
	for (int door_index = 0x00; door_index < num; door_index++) {
		obj player = nearby_players[door_index];
		attachScript(player, "shipnakedhack");
	}
	return();
}

function int try_move_direction_with_fallback(obj Q5AK, int Q4IE, int Q58B) {
	loc location;
	int has_crystal_var;
	location = getLocation(parent_ship);
	for (int remaining_moves = move_distance; remaining_moves > 0x00; remaining_moves--) {
		moveDir(location, primary_direction);
	}
	has_crystal_var = moveMultiCheck(parent_ship, location, Q43W);
	if (has_crystal_var <= 0x00) {
		int fallback_direction = (primary_direction + 0x04) % 0x08;
		while ((has_crystal_var <= 0x00) && (move_distance > 0x01)) {
			move_distance--;
			moveDir(location, fallback_direction);
			has_crystal_var = moveMultiCheck(parent_ship, location, Q43W);
		}
	}
	return(has_crystal_var);
}

function int calculate_relative_plank_direction(obj ship, int Q5M5) {
	int ship_direction = getObjVar(ship, "myshipdir");
	return((((ship_direction * 0x02) + direction_offset) % 0x08));
}

function int Q5SP(obj Q5AK, int Q4IE, int Q58B) {
	return(try_move_direction_with_fallback(Q5AK, calculate_relative_plank_direction(Q5AK, Q4IE), Q58B));
}

function int calculate_multi_index(int myshiptype, int Q4IE) {
	return(0x00 + (myshiptype * 0x04) + (primary_direction * 0x01));
}

function int rotate_ship_multi(obj Q5AK, int Q4IE, int Q4AG) {
	string threat_message;
	int myshiptype = getObjVar(parent_ship, "myshiptype");
	int multi_check_index = 0x00 + (myshiptype * 0x04) + (primary_direction * 0x01);
	int has_crystal_var = recycleMultiCheckRotate(parent_ship, multi_check_index, Q43W, rotation_angle);
	if (has_crystal_var > 0x00) {
		setObjVar(parent_ship, "myshipdir", primary_direction);
	}
	return(has_crystal_var);
}

function obj create_multi_with_collision_check(int Q5SR, int Q4ID, loc place) {
	Q5NG = (0x00 - 0x06);
	int z_coordinate = 0x00;
	z_coordinate--;
	int multi_type_offset = 0x00 + (ship_size * 0x04) + (compass_direction * 0x01);
	obj parent_ship = NULL();
	if (areMobilesInMultiArea(multi_type_offset, place)) {
		Q5NG = (0x00 - 0x09);
		return(NULL());
	}
	parent_ship = makeMultiInstCheck(place, multi_type_offset, Q43W, 0x00, Q5NG, 0x00, z_coordinate, z_coordinate);
	return(parent_ship);
}

function obj Q5SD(int Q5SR, loc place) {
	obj ship;
	int Q4IE = 0x05;
	ship = create_multi_with_collision_check(Q5SR, 0x00, place);
	if (ship != NULL()) {
		Q4IE = 0x00;
	}
	if (Q4IE != 0x05) {
		setObjVar(ship, "myshipdir", Q4IE);
		setObjVar(ship, "myshiptype", Q5SR);
		string Q5AS;
		getCurrentTimeStr(Q5AS);
		setObjVar(ship, "creationtime", Q5AS);
	}
	return(ship);
}

function int has_ship_command(obj Q62O) {
	return(hasObjVar(target_object, "shipcommand"));
}

function int Q5SJ(obj ship) {
	obj Q62O = getObjVar(ship, "myshiptillerman");
	if (Q62O == NULL()) {
		return(0x00);
	}
	return(has_ship_command(Q62O));
}

function int Q5S4(obj ship, int Q5M5, obj Q62O) {
	int Q4ID = calculate_relative_plank_direction(ship, Q5M5);
	int Q58G = getMultiType(ship);
	loc Q4OI;
	loc Q4OJ;
	int Q5NC = getMultiExtents(Q58G, Q4OI, Q4OJ);
	int Q44G = getX(Q4OJ) - getX(Q4OI) + 0x01;
	int Q44I = getY(Q4OJ) - getY(Q4OI) + 0x01;
	loc Q5CP = getLocation(ship);
	int Q5EE = 0x00;
	int Q5EF = 0x00;
	switch(Q4ID) {
	case 0x00
	case 0x04
		Q5EF = Q44I;
		break;
	case 0x01
	case 0x03
	case 0x05
	case 0x07
		Q5EE = Q44G;
		Q5EF = Q44I;
		break;
	case 0x02
	case 0x06
		Q5EE = Q44G;
		break;
	default
		Q5EE = Q44G;
		Q5EF = Q44I;
		break;
	}
	int Q44F = 0x00;
	int Q44H = 0x00;
	switch(Q4ID) {
	case 0x00
		Q44H = 0x00;
		break;
	case 0x01
		Q44F = 0x02;
		Q44H = 0x00;
		break;
	case 0x02
		Q44F = 0x02;
		break;
	case 0x03
		Q44F = 0x02;
		Q44H = 0x04;
		break;
	case 0x04
		Q44H = 0x04;
		break;
	case 0x05
		Q44F = 0x06;
		Q44H = 0x04;
		break;
	case 0x06
		Q44F = 0x06;
		break;
	case 0x07
		Q44F = 0x06;
		Q44H = 0x00;
		break;
	default
		break;
	}
	for (; Q5EE > 0x00; Q5EE--) {
		moveDir(Q5CP, Q44F);
	}
	for (; Q5EF > 0x00; Q5EF--) {
		moveDir(Q5CP, Q44H);
	}
	if (isInMap(Q5CP)) {
		if (hasObjVar(Q62O, "oldshipcommand")) {
			removeObjVar(Q62O, "oldshipcommand");
		}
		int Q5ND = moveMultiCheck(ship, Q5CP, Q43W);
		Q65T = 0x01;
		return(Q5ND);
	}
	attach_ship_hack_to_occupants(ship);
	return(moveMultiMapSwitch(ship, Q5CP, Q43W));
}

function int calculate_component_cost(int Q65M) {
	int multi_type_offset = 0x00 + (item_type_id * 0x04);
	return(getNumInMultiType(multi_type_offset) * 0xDC);
}
