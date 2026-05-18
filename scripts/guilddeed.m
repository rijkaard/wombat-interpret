inherits housestuff;

trigger creation {

member loc placement_loc = 0x00, 0x00, (0x00 - 0x50);
	setObjVar(this, "lookAtText", "a guild deed");
	return(0x01);
}

trigger use {

member obj user = user;

member obj myHome;
	obj Q4UO;
	if (hasObjVar(user, "guildstoneId")) {
		barkTo(user, user, "You must resign from your current guild before founding another!");
		return(0x00);
	}
	Q4UO = isAnyMultiBelow(getLocation(user));
	myHome = Q4UO;
	if (myHome == NULL()) {
		barkTo(user, user, "You can only place a guildstone in a house or on a ship.");
		return(0x00);
	}
	if (!check_mobile_has_house_key(myHome, user)) {
		barkTo(user, user, "You can only place a guildstone in a house or ship you own!");
		return(0x00);
	}
	if (has_guildstone(myHome)) {
		barkTo(user, user, "Only one guildstone may reside in a given house or ship.");
		return(0x00);
	}

member loc place = getLocation(user);
	systemMessage(user, "Enter the name of your new guild:");
	textEntry(this, user, 0x1B, 0x00, "");
	return(0x00);
}

trigger textentry(0x1B) {
	if (isObscene(text)) {
		barkTo(user, user, "That name is not permissible.");
		return(0x00);
	}
	if (button != 0x00) {
		list Q53D = text, 0x01;
		multiMessageToLoc(placement_loc, "requestChangeName", Q53D);
		return(0x00);
	}
	barkTo(user, user, "Placement of guildstone cancelled.");
	return(0x00);
}

trigger message("cannotChangeName") {
	list Q4E0;
	copyList(Q4E0, args);
	string Q58D;
	string Q5C2 = Q4E0[0x01];
	Q58D = "There is already a guild named " + Q5C2 + " on this shard.";
	barkTo(user, user, Q58D);
	return(0x01);
}

trigger message("canChangeName") {
	string name = args[0x00];
	string Q58D = "A new guild hath been founded, to be called " + name + "!";
	barkTo(user, user, Q58D);
	obj guild = createNoResObjectAt(0x0ED5, place);
	if (!try_set_guildstone(myHome, guild)) {
		barkTo(user, user, "Only one guildstone may reside in on a given house or ship.");
		deleteObject(guild);
		return(0x00);
	}
	setObjVar(guild, "guildName", name);
	setObjVar(guild, "lookAtText", "The Guildstone for " + name);
	mark_for_multi_delete(guild);
	setObjVar(guild, "myHome", myHome);
	attachScript(guild, "guildstone");
	deleteObject(this);
	return(0x01);
}
