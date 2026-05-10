inherits sk_table;

trigger message("canUseSkill") {
	return(0x00);
}

trigger callback(0x4D) {
	detachScript(this, "anatomy");
	return(0x00);
}

trigger message("useSkill") {
	callback(this, 0x0A, 0x4D);
	systemMessage(this, "Whom shall I examine?");
	targetObj(this, this);
	return(0x00);
}

trigger targetobj {
	if (usedon == NULL()) {
		return(0x00);
	}
	string bark_message;
	if (!isMobile(usedon)) {
		barkTo(usedon, user, "Only living things have anatomies!");
		return(0x00);
	}
	if (usedon == user) {
		barkTo(usedon, user, "You know yourself quite well enough already.");
		return(0x00);
	}
	loc user_loc = getLocation(user);
	loc there = getLocation(usedon);
	if (getDistanceInTiles(user_loc, there) > 0x08) {
		barkTo(usedon, user, "I am too far away to do that.");
		return(0x00);
	}
	int skill = getSkillLevel(user, 0x01);
	int Q5WF = getStrength(usedon);
	int Q4HY = getDexterity(usedon);
	skill = 0x64 - skill;
	skill = skill / 0x04;
	Q5WF = random(Q5WF - skill, Q5WF + skill);
	Q4HY = random(Q4HY - skill, Q4HY + skill);
	if (!skillTest(user, 0x01)) {
		bark_message = "You can not quite get a sense of ");
		concat(bark_message, getHisHer(usedon));
		concat(bark_message, " physical characteristics.");
		barkTo(usedon, user, bark_message);
		return(0x00);
	}
	handleWatchingSkill(user, 0x01);
	Q5WF = Q5WF / 0x0A;
	Q4HY = Q4HY / 0x0A;
	string Q5XC = "like they have trouble lifting small objects";
	string Q4I0 = "like they barely manage to stay standing";
	if (Q4HY == 0x01) {
		Q4I0 = "very clumsy";
	}
	if (Q4HY == 0x02) {
		Q4I0 = "somewhat uncoordinated";
	}
	if (Q4HY == 0x03) {
		Q4I0 = "moderately dexterous";
	}
	if (Q4HY == 0x04) {
		Q4I0 = "somewhat agile";
	}
	if (Q4HY == 0x05) {
		Q4I0 = "very agile";
	}
	if (Q4HY == 0x06) {
		Q4I0 = "extremely agile";
	}
	if (Q4HY == 0x07) {
		Q4I0 = "extraordinarily agile";
	}
	if (Q4HY == 0x08) {
		Q4I0 = " moves like quicksilver";
	}
	if (Q4HY == 0x09) {
		Q4I0 = "like one of the fastest people you have ever seen";
	}
	if (Q4HY > 0x09) {
		Q4I0 = "superhumanly agile";
	}
	if (Q5WF == 0x01) {
		Q5XC = "rather feeble";
	}
	if (Q5WF == 0x02) {
		Q5XC = "somewhat weak";
	}
	if (Q5WF == 0x03) {
		Q5XC = "to be of normal strength";
	}
	if (Q5WF == 0x04) {
		Q5XC = "somewhat strong";
	}
	if (Q5WF == 0x05) {
		Q5XC = "very strong";
	}
	if (Q5WF == 0x06) {
		Q5XC = "extremely strong";
	}
	if (Q5WF == 0x07) {
		Q5XC = "extraordinarily strong";
	}
	if (Q5WF == 0x08) {
		Q5XC = "strong as an ox";
	}
	if (Q5WF == 0x09) {
		Q5XC = "like one of the strongest people you have ever seen";
	}
	if (Q5WF > 0x09) {
		Q5XC = "superhumanly strong";
	}
	bark_message = getHeShe(usedon);
	if (Q4HY != 0x08) {
		concat(bark_message, " looks ");
	}
	concat(bark_message, Q4I0);
	concat(bark_message, " and ");
	concat(bark_message, Q5XC);
	concat(bark_message, ".");
	toUpper(bark_message, 0x00, 0x01);
	barkTo(usedon, user, bark_message);
	return(0x00);
}
