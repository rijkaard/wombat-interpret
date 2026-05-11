inherits spelskil;

member loc where;

trigger creation {
	where = getLocation(this);
	callback(this, 0x01, 0x94);
	return(0x01);
}

function void make_visible(obj Q4XN) {
	setInvisible(crystal_obj, 0x00);
	detachScript(crystal_obj, "reminvis");
	return();
}

trigger callback(0x94) {
	if (getLocation(this) != where) {
		make_visible(this);
	} else {
		callback(this, 0x01, 0x94);
	}
	return(0x00);
}

trigger callback(0x1F) {
	make_visible(this);
	return(0x00);
}

trigger message("uninvis") {
	make_visible(this);
	return(0x01);
}
