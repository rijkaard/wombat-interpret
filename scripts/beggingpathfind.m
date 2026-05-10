inherits globals;

trigger creation {

member obj victim = getObjVar(this, "beggingVictim");
	removeObjVar(this, "beggingVictim");

member obj beggar = getObjVar(this, "beggingBeggar");
	removeObjVar(this, "beggingBeggar");
	return(0x00);
}

function void resolve_begging(obj beggar, obj victim) {
	removeObjVar(this, "beggingVictim");
	removeObjVar(this, "beggingBeggar");
	int gold_amount = getMoney(victim) / 0x0A;
	if (gold_amount > 0x0A) {
		gold_amount = 0x0A;
	}
	if (!getCompileFlag(0x01)) {
		gold_amount = gold_amount + (getNotoriety(beggar) / 0x0A);
	} else {
		int mod = gold_amount + getAdjKarma(beggar) / 0x07D0;
		gold_amount = gold_amount + mod;
	}
	if (gold_amount < 0x01) {
		bark(victim, "Thou dost not look trustworthy... no gold for thee today!");
		return();
	}
	if (gold_amount > getMoney(victim)) {
		bark(victim, "I have not enough money to give thee any!");
		return();
	}
	obj transferred_gold_item = transferGenericToContainer(this, victim, 0x0EED, gold_amount);
	if (transferred_gold_item == NULL()) {
		bark(victim, "I have not enough money to give thee any!");
		return();
	}
	obj given_item = giveItem(beggar, transferred_gold_item);
	if (given_item == NULL()) {
		bark(victim, "I have not enough money to give thee any!");
		return();
	}
	string bark_message = "Here, have ");
	string gold_amount_str = gold_amount;
	concat(bark_message, gold_amount_str);
	concat(bark_message, " gold coin");
	if (gold_amount > 0x01) {
		concat(bark_message, "s.");
	} else {
		concat(bark_message, ".");
	}
	toUpper(bark_message, 0x00, 0x01);
	bark(beggar, bark_message);
	if (given_item == NULL()) {
		int bar = teleport(transferred_gold_item, getLocation(beggar));
	}
	detachScript(this, "beggingpathfind");
	return();
}

trigger pathfound(0x12) {
	bark(this, "Let me see...");
	resolve_begging(this, victim);
	return(0x00);
}

trigger pathnotfound(0x12) {
	bark(this, "I dare not approach thee too closely, lest others think me an easy mark...");
	resolve_begging(this, victim);
	return(0x00);
}
