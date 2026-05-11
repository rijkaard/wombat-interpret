inherits multistuff;

function string get_player_display_name(obj player) {
	string name;
	if (hasObjVar(player, "origName")) {
		name = getObjVar(player, "origName");
	} else {
		name = getName(player);
	}
	return(name);
}

function int get_guild_type() {
	if (!hasObjVar(this, "guildType")) {
		return(0x00);
	}
	return(getObjVar(this, "guildType"));
}

function string get_guild_type_article(int Q65M) {
	string item_adjective;
	switch(item_type_id) {
	case 0x02
		item_adjective = "an order";
		break;
	case 0x03
		item_adjective = "a chaos";
		break;
	default
		item_adjective = "a standard";
		break;
	}
	return(item_adjective);
}

function string get_guild_type_suffix(int Q65M) {
	string item_adjective;
	switch(item_type_id) {
	case 0x02
		item_adjective = "(Order)";
		break;
	case 0x03
		item_adjective = "(Chaos)";
		break;
	default
		item_adjective = "";
		break;
	}
	return(item_adjective);
}

function string get_guildstone_type_name(int Q65M) {
	string find_script_name;
	switch(item_type_id) {
	case 0x02
		find_script_name = "orderguildstone";
		break;
	case 0x03
		find_script_name = "chaosguildstone";
		break;
	default
		find_script_name = "guildstone";
		break;
	}
	return(find_script_name);
}

function string get_guild_type_identifier(int Q65M) {
	string find_script_name;
	switch(item_type_id) {
	case 0x02
		find_script_name = "orderguild";
		break;
	case 0x03
		find_script_name = "chaosguild";
		break;
	default
		find_script_name = "";
		break;
	}
	return(find_script_name);
}

function int Q56L(obj player, int Q65M) {
	string Q5OM = get_guild_type_identifier(Q65M);
	if (Q5OM == "") {
		return(0x01);
	}
	list args;
	if (hasScript(player, Q5OM)) {
		message(player, "checkGuildRequirements", args);
	} else {
		attachScript(player, Q5OM);
		message(player, "checkGuildRequirements", args);
		detachScript(player, Q5OM);
	}
	int Q56Y = getObjVar(player, "metGuildRequirements");
	removeObjVar(player, "metGuildRequirements");
	return(Q56Y);
}

function void Q5MP(obj player) {
	list args;
	if (!hasObjVar(player, "guildstoneId")) {
		message(player, "removedFromGuild", args);
		return();
	}
	obj Q4XN = getObjVar(player, "guildstoneId");
	list info = get_player_display_name(player);
	if (Q4XN == NULL()) {
		message(player, "removedFromGuild", args);
		return();
	}
	multimessage(Q4XN, "removeFromGuild", info);
	message(player, "removedFromGuild", args);
	return();
}
