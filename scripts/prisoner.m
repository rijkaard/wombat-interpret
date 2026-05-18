inherits globals;

function string get_kidnapping_plea() {
	list kidnapping_plea_options = "A kidnapping!", "Help!", "Help us, please!", "Adventurers needed!", "Seeking assistance", "In need of aid", "Canst thou help us?", "Shall any save our friend?", "A friend was kidnapped!", "Heroes wanted!", "Can any assist us?", "Kidnapped!", "Taken prisoner";
	string chosen_plea = kidnapping_plea_options[random(0x00, numInList(kidnapping_plea_options) - 0x01)];
	return(chosen_plea);
}

function string get_danger_exclamation() {
	list exclamation_options = "They are in terrible danger!", "Help!", "Help us, please!", "Please, someone help!", "Surely not all are cowards?", "We desperately need help!", "Canst thou help us?", "Shall any save our friend?", "A friend was kidnapped!", "Look not away from our need!", "Can any assist us?", "In Lord British's name, help!", "I fear for their life...";
	string chosen_exclamation = exclamation_options[random(0x00, numInList(exclamation_options) - 0x01)];
	return(chosen_exclamation);
}

function string get_random_negative_adjective() {
	list adjective_options = "foul", "vile", "evil", "dark", "cruel", "vicious", "scoundrelly", "dastardly", "cowardly", "craven", "foul and monstrous", "monstrous", "hideous", "terrible", "cruel, evil", "truly vile", "vicious and cunning", "";
	string chosen_adjective = adjective_options[random(0x00, numInList(adjective_options) - 0x01)];
	return(chosen_adjective);
}

function string get_location_description(string Q5NW) {
	if (location_code == "city_yew") {
		return("the city of Yew");
	}
	if (location_code == "city_minoc") {
		return("the city of Minoc");
	}
	if (location_code == "city_vesper") {
		return("the city of Vesper");
	}
	if (location_code == "city_cove") {
		return("the village of Cove");
	}
	if (location_code == "city_britain") {
		return("the city of Britain");
	}
	if (location_code == "city_moonglow") {
		return("the city of Moonglow");
	}
	if (location_code == "city_magincia") {
		return("the city of Magincia");
	}
	if (location_code == "city_ocllo") {
		return("the island of Ocllo");
	}
	if (location_code == "city_skara") {
		return("Skara Brae");
	}
	if (location_code == "city_trinsic") {
		return("Trinsic");
	}
	if (location_code == "city_nujelm") {
		return("Nujel'm");
	}
	if (location_code == "city_serphold") {
		return("Serpent's Hold");
	}
	if (location_code == "city_jhelom") {
		return("the city of Jhelom");
	}
	if (location_code == "city_bucden") {
		return("Buccaneer's Den");
	}
	if (location_code == "shrine") {
		return("any of the shrines of the Virtues");
	}
	if (location_code == "inn") {
		return("an inn where I can rest and recover");
	}
	if (location_code == "tavern") {
		return("a tavern where I can recover");
	}
	if (location_code == "city") {
		return("any city");
	}
	return("an inn");
}

trigger creation {
	disableBehaviors(this);
	setObjVar(this, "isPrisoner", 0x01);

member string location_code;
	list Q5JS = "inn", "tavern", "city", "shrine", "city_yew", "city_vesper", "city_minoc", "city_nujelm", "city_cove", "city_moonglow", "city_magincia", "city_ocllo", "city_serphold", "city_jhelom", "city_skara", "city_trinsic";
	location_code = Q5JS[random(0x00, numInList(Q5JS) - 0x01)];

member string location_desc = get_location_description(location_code);

member string villains;
	if (!hasObjVar(this, "questVillains")) {
		villains = "orcs";
	} else {
		villains = getObjVar(this, "questVillains");
	}
	obj Q48I = findClosestBBoard(getLocation(this));
	obj Q58D = createNoResObjectIn(0x0EB0, Q48I);
	loc Q5M7;
	string Q496;
	int Q4QX = getLocalizedDesc(Q496, Q5M7, getLocation(this), getLocation(Q48I));
	if (!Q4QX) {
		Q496 = "the woods";
	}
	list postText = get_kidnapping_plea(), "Help us please! " + getName(this) + " hath", "been kidnapped by ", get_random_negative_adjective() + " " + villains + "!", "We believe that " + getHeShe(this) + " is held in", Q496, getDistance(getLocation(Q48I), getLocation(this)), getDirection(getLocation(Q48I), getLocation(this)) + ".", get_danger_exclamation();
	setObjVar(Q58D, "postText", postText);
	setObjVar(this, "myBoardPost", Q58D);
	return(0x01);
}

trigger enterrange(0x08) {
	if (hasObjVar(this, "isPrisoner")) {
		if (!isPlayer(target)) {
			return(0x01);
		}
		switch(random(0x00, 0x05)) {
		case 0x00
			bark(this, "HELP!");
			break;
		case 0x01
			bark(this, "Help me!");
			break;
		case 0x02
			bark(this, "Canst thou aid me?!");
			break;
		case 0x03
			bark(this, "Help a poor prisoner!");
			break;
		case 0x04
			bark(this, "Help! Please!");
			break;
		case 0x05
			bark(this, "Aaah! Help me!");
			break;
		default
			break;
		}
	}
	return(0x01);
}

trigger enterrange(0x01) {
	if (hasObjVar(this, "isPrisoner")) {
		bark(this, "Quickly, I beg thee! Unlock my chains! If thou dost look at me close thou canst see them.");
	}
	return(0x01);
}

trigger use {
	if (!hasObjVar(this, "isPrisoner")) {
		callback(this, 0x64, 0x7A);
		return(0x01);
	}
	if (isDead(user)) {
		return(0x01);
	}
	if (hasObjVar(this, "myBoardPost")) {
		obj Q48K = getObjVar(this, "myBoardPost");
		deleteObject(Q48K);
	}
	bark(this, "*The chains are open.*");
	removeObjVar(this, "isPrisoner");
	followNpc(this, user, 0x00);
	setObjVar(this, "myRescuer", user);
	string Q58D = "I thank thee! If thou dost take me to " + location_desc + ", I am sure that thou wilt be rewarded!";
	bark(this, Q58D);
	callback(this, 0x05, 0x01);
	return(0x00);
}

trigger speech("*") {
	if (hasObjVar(this, "myRescuer")) {
		obj Q4O5 = getObjVar(this, "myRescuer");
		if (speaker == Q4O5) {
			followNpc(this, speaker, 0x00);
		}
	}
	return(0x01);
}

trigger callback(0x01) {
	if (!isInArea(location_code, getLocation(this), 0x00)) {
		callBack(this, 0x05, 0x01);
		return(0x01);
	}
	if (!hasObjVar(this, "myRescuer")) {
		enableBehaviors(this);
		callback(this, 0xC8, 0x7A);
		return(0x01);
	}
	stopFollowing(this);
	obj Q5MW = getObjVar(this, "myRescuer");
	string Q58D = "I thank thee, " + getName(Q5MW) + "!";
	removeObjVar(this, "myRescuer");
	bark(this, Q58D);
	if (!getCompileFlag(0x01)) {
		if (getNotoriety(Q5MW) < 0x7F) {
			addNotoriety(Q5MW, 0x01);
		}
	} else {
		changeFame(Q5MW, 0x03E8);
	}
	obj reward = requestCreateObjectAt(0x0EED, getLocation(Q5MW));
	int success;
	if (reward != NULL()) {
		success = requestAddQuantity(reward, random(0x64, 0x01F4));
	}
	if (!success) {
		bark(this, "I fear that I lied about a reward, however. I lack any funds.");
		deleteObject(reward);
		enableBehaviors(this);
		callback(this, 0xC8, 0x7A);
		return(0x01);
	}
	obj Q491 = getBackpack(Q5MW);
	success = putObjContainer(reward, Q491);
	enableBehaviors(this);
	callback(this, 0xC8, 0x7A);
	return(0x01);
}

trigger callback(0x7A) {
	deleteObject(this);
	return(0x01);
}
