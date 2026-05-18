inherits shipstuff;

member obj pending_close_plank;

member int pending_close_plank_type;

function void register_plank_to_ship(obj Q5IP) {
	obj parent_ship = getMultiSlaveId(plank_object);
	list Q5Z5;
	if (hasObjVar(parent_ship, "myhousedoors")) {
		getObjListVar(Q5Z5, parent_ship, "myhousedoors");
	}
	appendToList(Q5Z5, plank_object);
	setObjVar(parent_ship, "myhousedoors", Q5Z5);
	return;
}

trigger creation {
	int Q5NC = set_random_lock_level(this, 0x0100, 0x0100);
	apply_lock(this);
	pending_close_plank = NULL();
	pending_close_plank_type = 0x00;
	register_plank_to_ship(this);
	return(0x01);
}

function int validate_plank_graphic_match(int Q5T4, int Q65M) {
	switch(plank_type) {
	case 0x00
		switch(item_type_id) {
		case 0x3EB2
		case 0x3E85
		case 0x3EB1
		case 0x3E8A
			return(0x01);
		}
		break;
	case 0x01
		switch(item_type_id) {
		case 0x3EB1
		case 0x3E8A
		case 0x3EB2
		case 0x3E85
			return(0x01);
		}
		break;
	case 0x01
		break;
	}
	return(0x00);
}

function int is_valid_plank_combination(int Q5T4, int Q65M) {
	switch(plank_type) {
	case 0x00
		switch(item_type_id) {
		case 0x3ED4
		case 0x3E84
		case 0x3ED5
		case 0x3E89
			return(0x01);
		}
		break;
	case 0x01
		switch(item_type_id) {
		case 0x3ED5
		case 0x3E89
		case 0x3ED4
		case 0x3E84
			return(0x01);
		}
		break;
	}
	return(0x00);
}

function int rotate_plank_graphic(int Q5T4, int Q65M) {
	switch(plank_type) {
	case 0x00
		switch(item_type_id) {
		case 0x3ED4
			return(0x3EB2);
		case 0x3E84
			return(0x3E85);
		case 0x3ED5
			return(0x3EB1);
		case 0x3E89
			return(0x3E8A);
		case 0x3EB2
			return(0x3ED4);
		case 0x3E85
			return(0x3E84);
		case 0x3EB1
			return(0x3ED5);
		case 0x3E8A
			return(0x3E89);
		}
		break;
	case 0x01
		switch(item_type_id) {
		case 0x3ED5
			return(0x3EB1);
		case 0x3E89
			return(0x3E8A);
		case 0x3ED4
			return(0x3EB2);
		case 0x3E84
			return(0x3E85);
		case 0x3EB1
			return(0x3ED5);
		case 0x3E8A
			return(0x3E89);
		case 0x3EB2
			return(0x3ED4);
		case 0x3E85
			return(0x3E84);
		}
		break;
	}
	return(item_type_id);
}

function void update_plank_state(int Q5T4, obj Q5IB) {
	setType(plank, rotate_plank_graphic(plank_type, getObjType(plank)));
	int not_lockable = hasObjVar(plank, "notLockable");
	int is_open = is_valid_plank_combination(plank_type, getObjType(plank));
	if ((is_open) && (!not_lockable)) {
		int lock_value = 0x01;
		setObjVar(plank, "notLockable", lock_value);
	}
	if ((!is_open) && (not_lockable)) {
		removeObjVar(plank, "notLockable");
	}
	return;
}

function void toggle_plank_and_schedule_close(int Q5T4, obj Q5IB, int Q50S) {
	update_plank_state(plank_type, plank);
	if ((is_locked) && (pending_close_plank == NULL())) {
		pending_close_plank_type = plank_type;
		pending_close_plank = plank;
		callback(plank, 0x03, 0x55);
	}
	return;
}

function int handle_plank_use(int Q5T4, obj Q5IB, obj user) {
	try_refresh_decay_on_use(plank, user, "ship");
	remove_invis_and_hidesk(user, 0x00);
	int on_ship = isOnMulti(user, getMultiSlaveId(plank));
	int is_locked = hasObjVar(plank, "isLocked");
	int is_editing = isEditing(user);
	if (is_editing && is_locked && !on_ship) {
		barkTo(user, user, "That is locked, but you open it with your godly powers.");
	} else {
		if (is_locked && !on_ship) {
			barkTo(user, user, "That is locked.");
			return(0x00);
		}
	}
	if (is_valid_plank_combination(plank_type, getObjType(plank))) {
		loc plank_loc = getLocation(plank);
		if (getDistanceInTiles(plank_loc, getLocation(user)) > 0x09) {
			return(0x00);
		}
		loc board_loc = getLocation(plank);
		setZ(board_loc, getZ(board_loc) + getSurfaceHeight(plank));
		if ((!on_ship) && (getDistanceInTiles(plank_loc, getLocation(user)) > 0x01) && canSeeLoc(user, board_loc)) {
			int tele_result = teleport(user, board_loc);
			return(0x00 - 0x01);
		}
		if (areObjectsOn(plank)) {
			return(0x00);
		}
	}
	toggle_plank_and_schedule_close(plank_type, plank, is_locked);
	return(0x01);
}

function void update_plank_on_recycle(int Q5T4, obj Q5IB, int oldtype) {
	if (is_valid_plank_combination(plank_type, oldtype)) {
		update_plank_state(plank_type, plank);
	}
	return;
}

function int teleport_off_plank(obj item, loc place, int Q4ID, int num) {
	int result;
	loc candidate_loc = place;
	setZ(candidate_loc, getZ(candidate_loc) + 0x0F);
	for (int i = 0x00; i < num; i++) {
		if (canSeeLoc(mobile, candidate_loc)) {
			obj multi = get_multi_at_location(candidate_loc);
			if ((multi == NULL()) && (dropCheck(candidate_loc, mobile, getHeight(mobile)))) {
				if (i == 0x00) {
					int z_delta = getZ(candidate_loc) - getZ(place);
					if (z_delta < 0x00) {
						z_delta = z_delta * (0x00 - 0x01);
					}
					if (z_delta <= 0x03) {
						return(0x00);
					}
				}
				return(teleport(mobile, candidate_loc));
			}
		}
		moveDir(candidate_loc, dir);
	}
	return(0x00);
}

function int handle_plank_enter(int Q5T4, obj Q5IP, obj Q5HY) {
	obj ship = getMultiSlaveId(plank);
	int ship_dir = getObjVar(ship, "myshipdir");
	ship_dir = ship_dir * 0x02;
	int mobile_facing = getFacing(mobile);
	int dir_delta = ship_dir - mobile_facing;
	if (dir_delta < 0x00) {
		dir_delta = 0x08 + dir_delta;
	}
	int eject_threshold = 0x06;
	if (plank_type == 0x01) {
		eject_threshold = 0x02;
	}
	if (dir_delta == eject_threshold) {
		loc exit_loc = getLocation(mobile);
		moveDir(exit_loc, mobile_facing);
		moveDir(exit_loc, mobile_facing);
		return(!teleport_off_plank(mobile, exit_loc, mobile_facing, 0x09));
	} else {
		if (isNPC(mobile)) {
			if (!isOwnedPet(mobile)) {
				return(0x00);
			}
		}
	}
	return(0x01);
}

function int set_plank_state_var(obj Q5IP, int Q5T4, string Q677) {
	obj ship = getMultiSlaveId(plank);
	if (is_valid_plank_combination(plank_type, getObjType(plank))) {
		setObjVar(ship, var_name, 0x01);
		return(0x01);
	} else {
		setObjVar(ship, var_name, 0x00);
		return(0x00);
	}
	return(0x00);
}

function void play_music_to_ship_occupants(obj ship) {
	loc ship_location = getLocation(ship);
	list nearby_mobs;
	getPlayersInRange(nearby_mobs, ship_location, 0x07);
	for (int i = 0x00; i < numInList(nearby_mobs); i++) {
		obj current_player = nearby_mobs[i];
		if (isOnMulti(current_player, ship)) {
			musicTo(current_player, 0x20);
		}
	}
	return;
}

trigger callback(0x55) {
	int Q5T4 = pending_close_plank_type;
	obj Q5IB = pending_close_plank;
	if (pending_close_plank != NULL()) {
		if (is_valid_plank_combination(Q5T4, getObjType(Q5IB))) {
			if (areObjectsOn(Q5IB)) {
				callback(Q5IB, 0x03, 0x55);
				return(0x01);
			}
			update_plank_state(Q5T4, Q5IB);
			string Q677 = "shiprightplank";
			if (Q5T4) {
				Q677 = "shipleftplank";
			}
			int Q527 = set_plank_state_var(this, Q5T4, Q677);
		}
		pending_close_plank = NULL();
		pending_close_plank_type = 0x00;
	}
	return(0x01);
}

function void handle_ghost_plank_use(int Q5T4, obj Q5IB, obj user) {
	if (isDead(user) && isManifesting(user)) {
		int is_open = is_valid_plank_combination(plank_type, getObjType(plank));
		if (!is_open) {
			int on_ship = isOnMulti(user, getMultiSlaveId(plank));
			int is_locked = hasObjVar(plank, "isLocked");
			if ((!on_ship) && (is_locked)) {
				barkTo(user, user, "That is locked.");
			} else {
				toggle_plank_and_schedule_close(plank_type, plank, is_locked);
			}
		}
	}
	return();
}
