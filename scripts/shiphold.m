inherits shipstuff;

function void register_ship_hold(obj Q4XN) {
	obj ship = getMultiSlaveId(crystal_obj);
	if (ship == NULL()) {
		return();
	}
	if (!hasObjVar(ship, "myshiphold")) {
		setObjVar(ship, "myshiphold", crystal_obj);
	}
	return();
}

trigger creation {
	register_ship_hold(this);
	return(0x01);
}

trigger objectloaded {
	register_ship_hold(this);
	return(0x01);
}

trigger use {
	if (isDead(user)) {
		return(0x00);
	}
	obj ship = getMultiSlaveId(this);
	if (ship == NULL()) {
		return(0x01);
	}
	if (!check_multi_at_location(user, ship)) {
		barkTo(user, user, "You must be on the ship to open the hold.");
		return(0x00);
	}
	if (Q5SJ(ship)) {
		barkTo(user, user, "I can not open the hold while the ship is moving.");
		return(0x00);
	}
	return(0x01);
}
