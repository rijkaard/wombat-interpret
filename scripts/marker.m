inherits globals;

function string get_mark_desc(loc dest_loc, loc Q5K4) {
	string desc;
	loc location_coordinate;
	int has_crystal_var = getLocalizedDesc(desc, location_coordinate, mark_loc, rune_loc);
	if (!has_crystal_var) {
		desc = "an unknown location";
	}
	return(desc);
}

function void update_rune_desc(obj item) {
	string text = "an unmarked recall rune";
	if (hasObjVar(rune, "markLoc")) {
		loc mark_loc = getObjVar(rune, "markLoc");
		loc rune_loc = getLocation(rune);
		string desc = get_mark_desc(mark_loc, rune_loc);
		text = "a recall rune for " + desc;
	}
	setObjVar(rune, "lookAtText", text);
	return();
}

trigger creation {
	update_rune_desc(this);
	return(0x01);
}

trigger message("marked") {
	update_rune_desc(this);
	return(0x01);
}

function void prompt_rune_desc(obj item, obj user) {
	if (!hasObjVar(rune, "markLoc")) {
		systemMessage(user, "That rune is not yet marked.");
		return();
	}
	systemMessage(user, "Please enter a description for this marked object:");
	textEntry(rune, user, 0x15, 0x00, "");
	return();
}

trigger textentry(0x15) {
	if (!hasObjVar(this, "markLoc")) {
		systemMessage(sender, "That rune is not yet marked.");
		return(0x00);
	}
	if (button == 0x00) {
		systemMessage(sender, "Request cancelled.");
		return(0x00);
	}
	string Q4HJ = "a recall rune for ";
	concat(Q4HJ, text);
	setObjVar(this, "lookAtText", Q4HJ);
	systemMessage(sender, "Rune now described as: " + Q4HJ);
	return(0x00);
}

trigger use {
	prompt_rune_desc(this, user);
	return(0x00);
}

trigger isstackableon {
	if ((hasObjVar(this, "markLoc")) || (hasObjVar(stackon, "markLoc"))) {
		return(0x00);
	}
	return(0x01);
}
