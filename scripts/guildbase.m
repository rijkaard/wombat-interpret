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
	string type_article;
	switch(guild_type) {
	case 0x02
		type_article = "an order";
		break;
	case 0x03
		type_article = "a chaos";
		break;
	default
		type_article = "a standard";
		break;
	}
	return(type_article);
}

function string get_guild_type_suffix(int Q65M) {
	string type_suffix;
	switch(guild_type) {
	case 0x02
		type_suffix = "(Order)";
		break;
	case 0x03
		type_suffix = "(Chaos)";
		break;
	default
		type_suffix = "";
		break;
	}
	return(type_suffix);
}

function string get_guildstone_type_name(int Q65M) {
	string stone_script_name;
	switch(guild_type) {
	case 0x02
		stone_script_name = "orderguildstone";
		break;
	case 0x03
		stone_script_name = "chaosguildstone";
		break;
	default
		stone_script_name = "guildstone";
		break;
	}
	return(stone_script_name);
}

function string get_guild_script_name(int Q65M) {
	string guild_script_name;
	switch(guild_type) {
	case 0x02
		guild_script_name = "orderguild";
		break;
	case 0x03
		guild_script_name = "chaosguild";
		break;
	default
		guild_script_name = "";
		break;
	}
	return(guild_script_name);
}

function int check_guild_requirements(obj player, int Q65M) {
	string script_name = get_guild_script_name(guild_type);
	if (script_name == "") {
		return(0x01);
	}
	list args;
	if (hasScript(player, script_name)) {
		message(player, "checkGuildRequirements", args);
	} else {
		attachScript(player, script_name);
		message(player, "checkGuildRequirements", args);
		detachScript(player, script_name);
	}
	int met_requirements = getObjVar(player, "metGuildRequirements");
	removeObjVar(player, "metGuildRequirements");
	return(met_requirements);
}

function void resign_from_guild(obj player) {
	list args;
	if (!hasObjVar(player, "guildstoneId")) {
		message(player, "removedFromGuild", args);
		return();
	}
	obj guildstone = getObjVar(player, "guildstoneId");
	list info = get_player_display_name(player);
	if (guildstone == NULL()) {
		message(player, "removedFromGuild", args);
		return();
	}
	multimessage(guildstone, "removeFromGuild", info);
	message(player, "removedFromGuild", args);
	return();
}
