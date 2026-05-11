inherits globals;

function int get_toggle_graphic_id(int Q5F8) {
	int opposite_state_id;
	if (switch_state_id == 0x1092) {
		opposite_state_id = 0x1091;
	}
	if (switch_state_id == 0x1091) {
		opposite_state_id = 0x1092;
	}
	if (switch_state_id == 0x108F) {
		opposite_state_id = 0x1090;
	}
	if (switch_state_id == 0x1090) {
		opposite_state_id = 0x108F;
	}
	return(opposite_state_id);
}

trigger use {
	int Q5F8 = getObjType(this);
	if (!hasObjVar(this, "working")) {
		setObjVar(this, "working", 0x01);
		int Q63F = get_toggle_graphic_id(getObjType(this));
		setType(this, Q63F);
		callback(this, 0x05, 0x24);
	}
	return(0x01);
}

trigger callback(0x24) {
	if (hasObjVar(this, "working")) {
		removeObjVar(this, "working");
	}
	int Q63F = get_toggle_graphic_id(getObjType(this));
	setType(this, Q63F);
	return(0x00);
}
