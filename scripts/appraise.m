inherits identify;

trigger message("canUseSkill") {
	return(0x00);
}

trigger callback(0x4D) {
	detachScript(this, "appraise");
	return(0x00);
}

trigger message("useSkill") {
	callback(this, 0x0A, 0x4D);
	targetObj(this, this);
	systemMessage(this, "What do you wish to appraise and identify?");
	return(0x00);
}

trigger oortargetobj {
	string bark_message;
	if (usedon == NULL()) {
		return(0x00);
	}
	if (isMobile(usedon)) {
		barkTo(this, this, "It appears to be " + getName(usedon) + ".");
		return(0x00);
	}
	if (!isFreelyViewable(usedon, user)) {
		systemMessage(user, "You can't see that object well enough to identify it.");
		return(0x00);
	}
	int Q5TF = 0x64 - getSkillLevel(user, 0x03);
	Q5TF = 0x64 + (random(0x00 - Q5TF, Q5TF) / 0x02);
	string name;
	if (skillTest(user, 0x03)) {
		setObjVar(usedon, "appraising", 0x01);
		name = Q4JM(user, usedon);
	}
	if (name == "") {
		if (hasObjVar(usedon, "lookAtText")) {
			debugMessage("Void name with ObjVar");
			name = getObjVar(usedon, "lookAtText");
		} else {
			debugMessage("Void name no ObjVar");
			name = get_item_description(usedon);
		}
	}
	bark_message = "It appears to be " + name + ". ";
	if (!skillTest(user, 0x03)) {
		concat(bark_message, "You have no idea how much it might be worth.");
		barkTo(user, user, bark_message);
		return(0x00);
	}
	int Q4EF = getValue(usedon) * Q5TF / 0x64);
	concat(bark_message, "You guess the value of that item at ");
	string Q497 = Q4EF;
	concat(bark_message, Q497);
	concat(bark_message, " gold coin");
	if (Q4EF > 0x01) {
		concat(bark_message, "s.");
	} else {
		concat(bark_message, ".");
	}
	barkTo(user, user, bark_message);
	return(0x00);
}
