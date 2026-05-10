inherits sk_table;

trigger message("canUseSkill") {
	return(0x00);
}

trigger callback(0x4D) {
	detachScript(this, "evaluate");
	return(0x00);
}

trigger message("useSkill") {
	callback(this, 0x0A, 0x4D);
	systemMessage(this, "What would you like to evaluate?");
	targetObj(this, this);
	return(0x00);
}

trigger targetobj {
	if (usedon == NULL()) {
		return(0x00);
	}
	if (!isMobile(usedon)) {
		return(0x00);
	}
	if (usedon == user) {
		barkTo(user, user, "Hmm, that person looks really silly.");
		return(0x00);
	}
	loc user_loc = getLocation(user);
	loc there = getLocation(usedon);
	if (getDistanceInTiles(user_loc, there) > 0x08) {
		return(0x00);
	}
	int skill = getSkillLevel(user, 0x10);
	int Q5TU = getIntelligence(usedon);
	skill = 0x64 - skill;
	skill = skill / 0x05;
	Q5TU = random(Q5TU - skill, Q5TU + skill);
	string bark_message;
	if (!skillTest(user, 0x10)) {
		bark_message = "You cannot quite judge ");
		concat(bark_message, getHisHer(usedon));
		concat(bark_message, " mental abilities.");
		barkTo(user, user, bark_message);
		return(0x00);
	}
	handleWatchingSkill(user, 0x10);
	Q5TU = Q5TU / 0x0A;
	bark_message = "slightly less intelligent than a rock";
	if (Q5TU == 0x01) {
		bark_message = "fairly stupid";
	}
	if (Q5TU == 0x02) {
		bark_message = "not the brightest";
	}
	if (Q5TU == 0x03) {
		bark_message = "about average";
	}
	if (Q5TU == 0x04) {
		bark_message = "moderately intelligent";
	}
	if (Q5TU == 0x05) {
		bark_message = "very intelligent";
	}
	if (Q5TU == 0x06) {
		bark_message = "extremely intelligent";
	}
	if (Q5TU == 0x07) {
		bark_message = "extraordinarily intelligent";
	}
	if (Q5TU == 0x08) {
		bark_message = "like a formidable intellect, well beyond even the extraordinary";
	}
	if (Q5TU == 0x09) {
		bark_message = "like a definite genius";
	}
	if (Q5TU > 0x09) {
		bark_message = "superhumanly intelligent in a manner you cannot comprehend";
	}
	string Q497 = getHeShe(usedon);
	toUpper(Q497, 0x00, 0x01);
	concat(Q497, " looks ");
	concat(Q497, bark_message);
	concat(Q497, ".");
	barkTo(usedon, user, Q497);
	return(0x00);
}
