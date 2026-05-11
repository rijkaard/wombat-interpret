inherits globals;

member int Q5M6;

trigger creation {
	callback(this, 0x0708, 0x74);
	return(0x01);
}

function int is_in_jail_location(obj Q4XN) {
	loc jail_location = 0x14AB, 0x0496, 0x00;
	loc character_location = getLocation(crystal_obj);
	if (getDistanceInTiles(jail_location, character_location) < 0x32) {
		return(0x01);
	}
	return(0x00);
}

function void teleport_jailed_player_to_unjail_location(obj Q4XN) {
	loc unjail_location = 0x05E0, 0x05F9, 0x28;
	if (hasObjVar(crystal_obj, "UnJailLoc")) {
		unjail_location = getObjVar(crystal_obj, "UnJailLoc");
		removeObjVar(crystal_obj, "UnJailLoc");
	}
	int container_result = teleport(crystal_obj, unjail_location);
	return();
}

trigger callback(0x74) {
	shortcallback(this, 0x01, 0x75);
	if (is_in_jail_location(this)) {
		Q5M6 = 0x01;
		teleport_jailed_player_to_unjail_location(this);
	}
	return(0x01);
}

trigger callback(0x75) {
	if (Q5M6) {
		systemMessage(this, "You have been released from jail");
	}
	if (hasObjVar(this, "UnJailLoc")) {
		removeObjVar(this, "UnJailLoc");
	}
	if (hasObjVar(this, "NoLogOut")) {
		removeObjVar(this, "NoLogOut");
	}
	detachScript(this, "jailcheck");
	return(0x01);
}
