inherits globals;

member obj subject;

member int bounty;

member int Q454;

member string Q5XI;

member list Q5XH;

trigger decay {
	return(0x00);
}

function void setup_callback_timer() {
	callbackAdvanced(this, 0x004F1A00, 0x01, 0x00);
	return();
}

function void broadcast_bounty_update() {
	if (!Q454) {
		return();
	}
	list args = subject, bounty, Q5XI;
	if (numInList(Q5XH) > 0x00) {
		appendToList(args, Q5XH);
	}
	messageToRange(getMasterObjLoc(0x00), 0x01, "updateBounty", args);
	return();
}

trigger lookedat {
	if (!isEditing(looker)) {
		return(0x00);
	}
	string Q452 = "(active)";
	if (!Q454) {
		Q452 = "(inactive)";
	}
	string Q520 = "???";
	if (numInList(Q5XH) > 0x00) {
		int Q523 = Q5XH[0x00];
		Q520 = Q523;
	}
	barkTo(this, looker, "Bounty for " + Q5XI + " (" + objtoint(subject) + ") with " + Q520 + " kills and " + bounty + " gold. " + Q452);
	return(0x00);
}

trigger creation {
	subject = getObjVar(this, "subject");
	removeObjVar(this, "subject");
	return(0x01);
}

trigger destroyed {
	if (subject == NULL()) {
		return(0x01);
	}
	broadcast_bounty_update();
	return(0x01);
}

function void send_bounty_info(obj recipient) {
	list args = subject, bounty, Q5XI;
	bark(this, "messaging via probe to (" + objtoint(recipient) + ").");
	send_delayed_message(recipient, "bountyInfo", args);
	return();
}

trigger message("setBountyActivity") {
	if (subject != oprlist(args, 0x00)) {
		return(0x01);
	}
	Q454 = oprlist(args, 0x01);
	setup_callback_timer();
	broadcast_bounty_update();
	return(0x01);
}

trigger message("addBounty") {
	debugMessage("addBounty args=");
	printList(args);
	if (subject != oprlist(args, 0x00)) {
		return(0x01);
	}
	bounty = bounty + oprlist(args, 0x01);
	if (args[0x02]) {
		Q454 = 0x01;
	}
	if (Q5XI == "") {
		Q5XI = args[0x03];
	}
	if (numInList(Q5XH) == 0x00) {
		if (numInList(args) > 0x04) {
			copyList(Q5XH, args[0x04]);
		}
	}
	setup_callback_timer();
	return(0x00);
}

trigger message("updateBountyDesc") {
	if (subject != oprlist(args, 0x00)) {
		return(0x01);
	}
	removeItem(args, 0x00);
	Q5XH = args;
	Q454 = 0x01;
	broadcast_bounty_update();
	return(0x01);
}

trigger message("consolidateBounty") {
	if (this == sender) {
		return(0x01);
	}
	if (subject != oprlist(args, 0x00)) {
		return(0x01);
	}
	args = subject, bounty, Q454, "", Q5XH;
	message(sender, "addBounty", args);
	setDefaultReturn(0x01);
	subject = NULL();
	deleteObjectNoFall(this);
	return(0x01);
}

trigger message("takeBounty") {
	if (!Q454) {
		return(0x01);
	}
	if (subject != oprlist(args, 0x00)) {
		return(0x01);
	}
	bark(this, "(" + objtoint(args[0x01]) + ") is collecting this bounty for " + Q5XI);
	send_bounty_info(args[0x01]);
	setDefaultReturn(0x01);
	bounty = 0x00;
	deleteObjectNoFall(this);
	return(0x00);
}

function void teleported() {
	list args = subject;
	messageToRange(getLocation(this), 0x01, "consolidateBounty", args);
	broadcast_bounty_update();
	callback(this, random(0x0E10, 0x0FA0), 0x2F);
	return();
}

trigger message("teleported") {
	teleported();
	return(0x00);
}

trigger serverswitch {
	teleported();
	return(0x00);
}

trigger callback(0x2F) {
	broadcast_bounty_update();
	callback(this, random(0x0E10, 0x0FA0), 0x2F);
	return(0x01);
}

trigger objectloaded {
	callback(this, 0x01, 0x2F);
	return(0x00);
}
