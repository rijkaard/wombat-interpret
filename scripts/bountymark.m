inherits sk_table;

trigger creation {
	if (0x00) {
		bark(this, "I am now bounty hunted!");
	}
	return(0x01);
}

function int get_killer_kill_count(obj killer) {
	if (!hasObjListVar(killer, "killcount")) {
		return(0x00);
	}
	list victim_name_list;
	getObjListVar(victim_name_list, killer, "killcount");
	return(numInList(victim_name_list));
}

trigger time("hour:12") {
	if (!hasObjListVar(this, "killcount")) {
		return(0x01);
	}
	list Q51M;
	getObjListVar(Q51M, this, "killcount");
	removeObjVar(this, "killcount");
	removeItem(Q51M, 0x01);
	if (numInList(Q51M) > 0x00) {
		setObjVar(this, "killcount", Q51M);
	}
	if (0x00) {
		bark(this, "Reducing bounty count.");
	}
	return(0x01);
}

function void penalize_player_stats(obj Q5HY) {
	if (0x00) {
		bark(target_player, "Penalizing stats.");
	}
	for (int i = 0x00; i < 0x2E; i++) {
		loseSkillLevel(target_player, i, (getSkillLevel(target_player, i) / 0x0A));
	}
	int given_item;
	for (i = 0x00; i < 0x03; i++) {
		given_item = modifyRealStat(target_player, i, (0x00 - getRealStat(target_player, i) / 0x0A));
	}
	removeObjVar(target_player, "killcount");
	return();
}

trigger death {
	if (!isPlayer(attacker)) {
		return(0x01);
	}
	if (getNotorietyLevel(attacker) < 0x01) {
		if (0x00) {
			bark(this, "Killer must be above neutral to collect bounty.");
		}
		return(0x01);
	}
	if (get_killer_kill_count(attacker) >= get_killer_kill_count(this)) {
		if (0x00) {
			bark(this, "You have a higher killcount than the victim and cannot claim the bounty.");
		}
		return(0x01);
	}
	obj head;
	barkTo(attacker, attacker, "As you kill them, you realize there is a bounty on their head! You take the head as evidence of your victory.");
	head = createGlobalObjectIn(0x1DA0, this);
	string Q65L = "the head of " + getName(this);
	setObjVar(head, "lookAtText", Q65L);
	if (giveItem(attacker, head) == NULL()) {
		int Q4TR = teleport(head, getLocation(attacker));
	}
	setObjVar(head, "bountyObjID", this);
	setObjVar(head, "bountyClaimant", attacker);
	penalize_player_stats(this);
	shortCallback(this, 0x7F, 0x01);
	return(0x01);
}

trigger callback(0x7F) {
	detachScript(this, "bountymark");
	return(0x01);
}
