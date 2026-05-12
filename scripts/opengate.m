inherits spelskil;

member loc dest_loc;

member int is_active;

trigger creation {
	setX(dest_loc, getObjVar(this, "xPoint"));
	setY(dest_loc, getObjVar(this, "yPoint"));
	setZ(dest_loc, getObjVar(this, "zPoint"));
	return(0x00);
}

function void prompt_moongate_confirmation(obj me, obj player) {
	list menu_options;
	appendToList(menu_options, 0x00);
	appendToList(menu_options, "Yes");
	appendToList(menu_options, 0x01);
	appendToList(menu_options, "No");
	selectType(player, me, 0x2C, "Dost thou wish to step into the moongate?", menu_options);
	return();
}

function int teleport_player_to_dest(obj me, obj player) {
	teleport_followers(player, dest_loc);
	if (teleport(player, dest_loc)) {
		sfx(getLocation(player), 0x01FE, 0x00);
		return(0x01);
	}
	return(0x00);
}

function int exits_justice_region(obj me, obj player) {
	if ((inJusticeRegion(getLocation(me))) && (!inJusticeRegion(dest_loc))) {
		return(0x01);
	}
	return(0x00);
}

function int can_player_use_gate(obj gate, obj it) {
	if (!is_active) {
		return(0x00);
	}
	if (getDistanceInTiles(getLocation(gate), getLocation(it)) > 0x01) {
		return(0x00);
	}
	int player_z = getZ(getLocation(it));
	int gate_z = getZ(getLocation(gate));
	int gate_height = getHeight(gate);
	int gate_max_z = gate_z + gate_height;
	if ((player_z < gate_z) || (player_z > gate_max_z)) {
		return(0x00);
	}
	return(0x01);
}

function int handle_gate_enter(obj gate, obj Q68S) {
	if (!can_player_use_gate(gate, player)) {
		return(0x01);
	}
	reveal_and_notify(player);
	int result;
	if (exits_justice_region(gate, player)) {
		prompt_moongate_confirmation(gate, player);
		result = teleport(player, getLocation(gate));
		return(0x00);
	} else {
		result = teleport_player_to_dest(gate, player);
	}
	return(0x00);
}

trigger enterrange(0x00) {
	return(handle_gate_enter(this, target));
}

trigger use {
	if (getLocation(this) == getLocation(user)) {
		int Q527 = handle_gate_enter(this, user);
	}
	return(0x00);
}

trigger typeselected(0x2C) {
	if (listindex == 0x00) {
		return(0x00);
	}
	if (objtype != 0x00) {
		return(0x00);
	}
	if (!can_player_use_gate(this, user)) {
		return(0x00);
	}
	int Q527 = teleport_player_to_dest(this, user);
	return(0x00);
}

trigger callback(0x79) {
	loc Q4FZ = getLocation(this);
	int okay = 0x01;
	if (!hasObjVar(this, "sourceGate")) {
		deleteObject(this);
	}
	if (isAnyMultiAt(Q4FZ) != NULL()) {
		okay = 0x00;
	}
	if (has_gate_at_loc(Q4FZ, this)) {
		okay = 0x00;
	}
	list Q5QZ;
	appendToList(Q5QZ, okay);
	obj Q5UE = getObjVar(this, "sourceGate");
	appendToList(Q5QZ, this);
	multimessage(Q5UE, "gatestatus", Q5QZ);
	is_active = okay;
	if (!okay) {
		deleteObject(this);
	}
	return(0x01);
}

trigger message("gatestatus") {
	int i = args[0x00];
	if (i) {
		is_active = 0x01;
	} else {
		deleteObject(this);
	}
	return(0x01);
}
