inherits multistuff;

member int multi_check_flags;

member int initialized;

member int placement_elev;

member int did_normal_move;

trigger creation {
	if (!initialized) {
		multi_check_flags = 0x03;
		initialized = 0x01;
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
	has_crystal_var = moveMultiCheck(parent_ship, location, multi_check_flags);
	if (has_crystal_var <= 0x00) {
		int fallback_direction = (primary_direction + 0x04) % 0x08;
		while ((has_crystal_var <= 0x00) && (move_distance > 0x01)) {
			move_distance--;
			moveDir(location, fallback_direction);
			has_crystal_var = moveMultiCheck(parent_ship, location, multi_check_flags);
		}
	}
	return(has_crystal_var);
}

function int calculate_relative_plank_direction(obj ship, int Q5M5) {
	int ship_direction = getObjVar(ship, "myshipdir");
	return((((ship_direction * 0x02) + direction_offset) % 0x08));
}

function int move_ship_relative(obj Q5AK, int Q4IE, int Q58B) {
	return(try_move_direction_with_fallback(ship, calculate_relative_plank_direction(ship, direction_offset), move_distance));
}

function int calculate_multi_index(int myshiptype, int Q4IE) {
	return(0x00 + (myshiptype * 0x04) + (primary_direction * 0x01));
}

function int rotate_ship_multi(obj Q5AK, int Q4IE, int Q4AG) {
	string threat_message;
	int myshiptype = getObjVar(parent_ship, "myshiptype");
	int multi_check_index = 0x00 + (myshiptype * 0x04) + (primary_direction * 0x01);
	int has_crystal_var = recycleMultiCheckRotate(parent_ship, multi_check_index, multi_check_flags, rotation_angle);
	if (has_crystal_var > 0x00) {
		setObjVar(parent_ship, "myshipdir", primary_direction);
	}
	return(has_crystal_var);
}

function obj create_multi_with_collision_check(int Q5SR, int Q4ID, loc place) {
	placement_elev = (0x00 - 0x06);
	int z_coordinate = 0x00;
	z_coordinate--;
	int multi_type_offset = 0x00 + (ship_size * 0x04) + (compass_direction * 0x01);
	obj parent_ship = NULL();
	if (areMobilesInMultiArea(multi_type_offset, place)) {
		placement_elev = (0x00 - 0x09);
		return(NULL());
	}
	parent_ship = makeMultiInstCheck(place, multi_type_offset, multi_check_flags, 0x00, placement_elev, 0x00, z_coordinate, z_coordinate);
	return(parent_ship);
}

function obj create_ship_at(int Q5SR, loc place) {
	obj ship;
	int initial_dir = 0x05;
	ship = create_multi_with_collision_check(ship_type, 0x00, place);
	if (ship != NULL()) {
		initial_dir = 0x00;
	}
	if (initial_dir != 0x05) {
		setObjVar(ship, "myshipdir", initial_dir);
		setObjVar(ship, "myshiptype", ship_type);
		string creation_time;
		getCurrentTimeStr(creation_time);
		setObjVar(ship, "creationtime", creation_time);
	}
	return(ship);
}

function int has_ship_command(obj Q62O) {
	return(hasObjVar(target_object, "shipcommand"));
}

function int is_ship_moving(obj ship) {
	obj tillerman = getObjVar(ship, "myshiptillerman");
	if (tillerman == NULL()) {
		return(0x00);
	}
	return(has_ship_command(tillerman));
}

function int move_ship_or_map_switch(obj ship, int Q5M5, obj Q62O) {
	int direction = calculate_relative_plank_direction(ship, direction_offset);
	int multi_type = getMultiType(ship);
	loc min_bounds;
	loc max_bounds;
	int extents_result = getMultiExtents(multi_type, min_bounds, max_bounds);
	int width = getX(max_bounds) - getX(min_bounds) + 0x01;
	int height = getY(max_bounds) - getY(min_bounds) + 0x01;
	loc dest = getLocation(ship);
	int x_steps = 0x00;
	int y_steps = 0x00;
	switch(direction) {
	case 0x00
	case 0x04
		y_steps = height;
		break;
	case 0x01
	case 0x03
	case 0x05
	case 0x07
		x_steps = width;
		y_steps = height;
		break;
	case 0x02
	case 0x06
		x_steps = width;
		break;
	default
		x_steps = width;
		y_steps = height;
		break;
	}
	int x_dir = 0x00;
	int y_dir = 0x00;
	switch(direction) {
	case 0x00
		y_dir = 0x00;
		break;
	case 0x01
		x_dir = 0x02;
		y_dir = 0x00;
		break;
	case 0x02
		x_dir = 0x02;
		break;
	case 0x03
		x_dir = 0x02;
		y_dir = 0x04;
		break;
	case 0x04
		y_dir = 0x04;
		break;
	case 0x05
		x_dir = 0x06;
		y_dir = 0x04;
		break;
	case 0x06
		x_dir = 0x06;
		break;
	case 0x07
		x_dir = 0x06;
		y_dir = 0x00;
		break;
	default
		break;
	}
	for (; x_steps > 0x00; x_steps--) {
		moveDir(dest, x_dir);
	}
	for (; y_steps > 0x00; y_steps--) {
		moveDir(dest, y_dir);
	}
	if (isInMap(dest)) {
		if (hasObjVar(tillerman, "oldshipcommand")) {
			removeObjVar(tillerman, "oldshipcommand");
		}
		int move_result = moveMultiCheck(ship, dest, multi_check_flags);
		did_normal_move = 0x01;
		return(move_result);
	}
	attach_ship_hack_to_occupants(ship);
	return(moveMultiMapSwitch(ship, dest, multi_check_flags));
}

function int calculate_component_cost(int Q65M) {
	int multi_type_offset = 0x00 + (item_type_id * 0x04);
	return(getNumInMultiType(multi_type_offset) * 0xDC);
}
