inherits sk_table;

function void append_list_as_natural_sentence(string output, list items) {
	int count;
	int item_count = numInList(items);
	for (count = 0x00; count < item_count; count++) {
		string current_item = items[count];
		if (count == (item_count - 0x01)) {
			output = output + current_item;
		}
		if (count == (item_count - 0x02)) {
			output = output + current_item + " and ";
		}
		if (count < (item_count - 0x02)) {
			output = output + current_item + ", ";
		}
	}
	return();
}

trigger message("canUseSkill") {
	return(0x00);
}

trigger callback(0x4D) {
	detachScript(this, "animlore");
	return(0x00);
}

trigger message("useSkill") {
	callback(this, 0x0A, 0x4D);
	systemMessage(this, "What animal should I look at?");
	targetObj(this, this);
	return(0x00);
}

trigger targetobj {
	if (usedon == NULL()) {
		return(0x00);
	}
	if (!isMobile(usedon)) {
		barkTo(this, this, "That's not an animal!");
		return(0x00);
	}
	if (isHuman(usedon)) {
		barkTo(this, this, "That's not an animal!");
		return(0x00);
	}
	loc user_loc = getLocation(this);
	loc there = getLocation(usedon);
	if (getDistanceInTiles(user_loc, there) > 0x10) {
		barkTo(usedon, this, "I am too far away to do that.");
		return(0x00);
	}
	int Q5TE = testSkillReal(this, 0x02);
	if (Q5TE <= 0x00) {
		barkTo(usedon, this, "You can't think of anything you know offhand.");
		return(0x00);
	}
	int Q48L = getObjType(usedon);
	string name;
	name = getName(usedon);
	int given_item;
	int count;
	list Q4Q7;
	list Q5RT;
	list Q5KP;
	list Q4HM;
	string Q4YK;
	string Q5UH;
	string bark_message;
	string output;
	string current_item;
	given_item = getResourcesOnObj(usedon, 0x01, Q5RT);
	removeSpecificItem(Q5RT, "spookiness");
	int Q5EP = numInList(Q5RT);
	for (count = 0x00; count < Q5EP; count++) {
		Q4YK = Q5RT[count];
		Q5UH = getResourceName(Q4YK, 0x01);
		setItem(Q5RT, Q5UH, count);
	}
	toUpper(name, 0x00, 0x01);
	output = name + " lives in ";
	append_list_as_natural_sentence(output, Q5RT);
	given_item = getResourcesOnObj(usedon, 0x00, Q4Q7);
	removeSpecificItem(Q4Q7, "spookiness");
	removeSpecificItem(Q4Q7, "jungle");
	int Q5EK = numInList(Q4Q7);
	for (count = 0x00; count < Q5EK; count++) {
		Q4YK = Q4Q7[count];
		Q5UH = getResourceName(Q4YK, 0x00);
		setItem(Q4Q7, Q5UH, count);
	}
	output = output + " and eats ";
	append_list_as_natural_sentence(output, Q4Q7);
	output = output + ".  ";
	given_item = getResourcesOnObj(usedon, 0x03, Q5KP);
	removeSpecificItem(Q5KP, "carnivoremeat");
	removeSpecificItem(Q5KP, "meat");
	removeSpecificItem(Q5KP, "spookiness");
	removeSpecificItem(Q5KP, "good");
	removeSpecificItem(Q5KP, "neutral");
	removeSpecificItem(Q5KP, "evil");
	removeSpecificItem(Q5KP, "orccamp");
	removeSpecificItem(Q5KP, "magic");
	int Q5EM = numInList(Q5KP);
	for (count = 0x00; count < Q5EM; count++) {
		Q4YK = Q5KP[count];
		Q5UH = getResourceName(Q4YK, 0x03);
		if (Q5UH == "cloth") {
			Q5UH = "wool";
		}
		if (Q5UH == "ridable") {
			Q5UH = "ability to carry";
		}
		if (Q5UH == "leather") {
			Q5UH = "hide");
		}
		setItem(Q5KP, Q5UH, count);
	}
	if (Q5EM > 0x00) {
		output = output + "They are sometimes used for their ";
		append_list_as_natural_sentence(output, Q5KP);
		output = output + ".  ";
	}
	given_item = getResourcesOnObj(usedon, 0x02, Q4HM);
	int Q5EI = numInList(Q4HM);
	for (count = 0x00; count < Q5EI; count++) {
		Q4YK = Q4HM[count];
		Q5UH = getResourceName(Q4YK, 0x02);
		setItem(Q5KP, Q5UH, count);
	}
	for (count = 0x00; count < Q5EI; count++) {
		list Q5LT;
		list Q47D;
		string Q5N3 = Q4HM[count];
		int Q4HK;
		given_item = getResource(Q4HK, usedon, Q5N3, 0x02, 0x01);
		if (Q4HK < 0x00) {
			if (!(Q5N3 == "danger")) {
				if (Q5N3 == "meat") {
					appendToList(Q47D, "carnivores");
				} else {
					appendToList(Q47D, Q5N3);
				}
			}
		}
		if (Q4HK > 0x00) {
			if (Q5N3 == "self") {
				appendToList(Q5LT, "others of their kind");
			} else {
				appendToList(Q5LT, Q5N3);
			}
		}
	}
	int Q5EO = numInList(Q5LT);
	if (Q5EO > 0x00) {
		output = output + "They are usually found near ";
		append_list_as_natural_sentence(output, Q5LT);
	}
	int Q5EH = numInList(Q47D);
	if (Q5EH > 0x00) {
		if (Q5EO > 0x00) {
			output = output + " but they will tend to avoid ";
		} else {
			output = output + "They will avoid ";
		}
		append_list_as_natural_sentence(output, Q47D);
	}
	string Q4XH;
	int Q614 = getHungerLevel(usedon);
	if (!hasHome(usedon)) {
		output = output + "This one has the worn-down look of a creature that lacks a lair or home to call its own. ";
	} else {
		int Q4IJ = getDistanceInTiles(getHome(usedon), getLocation(usedon));
		if (Q4IJ < 0x10) {
			output = output + "This appears to be its home. ";
		} else {
			if (Q4IJ > 0x46) {
				output = output + "It seems to be far from its normal home. ";
			} else {
				output = output + "Its home is probably nearby. ";
			}
		}
	}
	Q614 = Q614 / 0x0A;
	switch(Q614) {
	case 0x00
		Q4XH = "like it is starving.";
		break;
	case 0x01
		Q4XH = "near starving.";
		break;
	case 0x02
		Q4XH = "pretty hungry.";
		break;
	case 0x03
		Q4XH = "hungry.";
		break;
	case 0x04
	case 0x05
	case 0x06
		Q4XH = "moderately well-fed.";
		break;
	case 0x07
		Q4XH = "well-fed.";
		break;
	case 0x08
		Q4XH = "plump.";
		break;
	case 0x09
		Q4XH = "like it gets plenty to eat.";
		break;
	case 0x0A
		Q4XH = "replete, as if it has just eaten.";
		break;
	default
		Q4XH = "moderately well-fed.";
		break;
	}
	if (!hasObjListVar(usedon, "myBoss")) {
		output = output + "It looks " + Q4XH;
	}
	barkTo(this, this, output);
	setObjVar(usedon, "askedMyLoyalty", this);
	shortCallback(usedon, 0x01, 0x43);
	return(0x00);
}
