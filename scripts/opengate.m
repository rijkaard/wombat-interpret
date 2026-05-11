inherits spelskil;

member loc Q4OG;

member int Q5FU;

trigger creation {
	setX(Q4OG, getObjVar(this, "xPoint"));
	setY(Q4OG, getObjVar(this, "yPoint"));
	setZ(Q4OG, getObjVar(this, "zPoint"));
	return(0x00);
}

function void prompt_moongate_confirmation(obj me, obj player) {
	list report_menu_options;
	appendToList(report_menu_options, 0x00);
	appendToList(report_menu_options, "Yes");
	appendToList(report_menu_options, 0x01);
	appendToList(report_menu_options, "No");
	selectType(player, me, 0x2C, "Dost thou wish to step into the moongate?", report_menu_options);
	return();
}

function int Q4K2(obj me, obj player) {
	Q5Z2(player, Q4OG);
	if (teleport(player, Q4OG)) {
		sfx(getLocation(player), 0x01FE, 0x00);
		return(0x01);
	}
	return(0x00);
}

function int is_moongate_blocked_by_justice_region(obj me, obj player) {
	if ((inJusticeRegion(getLocation(me))) && (!inJusticeRegion(Q4OG))) {
		return(0x01);
	}
	return(0x00);
}

function int can_player_use_gate(obj gate, obj it) {
	if (!Q5FU) {
		return(0x00);
	}
	if (getDistanceInTiles(getLocation(gate), getLocation(it)) > 0x01) {
		return(0x00);
	}
	int player_z_coordinate = getZ(getLocation(it));
	int gate_z_coordinate = getZ(getLocation(gate));
	int gate_height = getHeight(gate);
	int gate_max_z = gate_z_coordinate + gate_height;
	if ((player_z_coordinate < gate_z_coordinate) || (player_z_coordinate > gate_max_z)) {
		return(0x00);
	}
	return(0x01);
}

function int Q4K3(obj gate, obj Q68S) {
	if (!can_player_use_gate(gate, Q68S)) {
		return(0x01);
	}
	Q48E(Q68S);
	int Q527;
	if (is_moongate_blocked_by_justice_region(gate, Q68S)) {
		prompt_moongate_confirmation(gate, Q68S);
		Q527 = teleport(Q68S, getLocation(gate));
		return(0x00);
	} else {
		Q527 = Q4K2(gate, Q68S);
	}
	return(0x00);
}

trigger enterrange(0x00) {
	return(Q4K3(this, target));
}

trigger use {
	if (getLocation(this) == getLocation(user)) {
		int Q527 = Q4K3(this, user);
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
	int Q527 = Q4K2(this, user);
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
	if (Q46M(Q4FZ, this)) {
		okay = 0x00;
	}
	list Q5QZ;
	appendToList(Q5QZ, okay);
	obj Q5UE = getObjVar(this, "sourceGate");
	appendToList(Q5QZ, this);
	multimessage(Q5UE, "gatestatus", Q5QZ);
	Q5FU = okay;
	if (!okay) {
		deleteObject(this);
	}
	return(0x01);
}

trigger message("gatestatus") {
	int i = args[0x00];
	if (i) {
		Q5FU = 0x01;
	} else {
		deleteObject(this);
	}
	return(0x01);
}
