inherits globals;

function int get_kill_count(obj killer) {
	if (!hasObjListVar(killer, "killcount")) {
		return(0x00);
	}
	list victim_name_list;
	getObjListVar(victim_name_list, killer, "killcount");
	return(numInList(victim_name_list));
}

function void add_victim_to_kill_list(obj killer, obj victim) {
	list victim_name_list;
	if (hasObjListVar(killer, "killcount")) {
		getObjListVar(victim_name_list, killer, "killcount");
	}
	if (!0x00) {
		if (isInList(victim_name_list, getName(victim))) {
			return();
		}
	}
	if (0x00) {
		bark(killer, "Adding victim to the bounty list.");
	}
	appendToList(victim_name_list, getName(victim));
	setObjVar(killer, "killcount", victim_name_list);
	return();
}

function void prompt_murder_report(obj killer, obj victim) {
	if (hasObjVar(this, "bountyKiller")) {
		removeObjVar(this, "bountyKiller");
	}
	list report_menu_options;
	setObjVar(victim, "myLastKiller", killer);
	appendToList(report_menu_options, 0x00);
	appendToList(report_menu_options, "YES - You report them to Lord British's guards. This will increase the recorded murders under this person's name and may result in a bounty placed on their head.");
	appendToList(report_menu_options, 0x01);
	appendToList(report_menu_options, "NO - you forgive this person for killing you and do not report them to Lord British's guards.");
	selectType(victim, victim, 0x01, "You have been murdered! Do you wish to report this crime to Lord British's guards?", report_menu_options);
	if (0x00) {
		bark(killer, "Opening reporting menu.");
	}
	return();
}

trigger typeselected(0x01) {
	if (listindex == 0x00) {
		systemMessage(this, "You have cancelled the bounty reporting process.");
		detachScript(this, "bounty");
		return(0x01);
	}
	switch(objtype) {
	case 0x00
		if (!hasObjVar(this, "myLastKiller")) {
			systemMessage(this, "An error has occurred and your murder cannot be reported.");
			detachScript(this, "bounty");
			return(0x01);
		}
		obj killer = getObjVar(this, "myLastKiller");
		removeObjVar(this, "myLastKiller");
		add_victim_to_kill_list(killer, this);
		break;
	case 0x01
		systemMessage(this, "You have cancelled the bounty reporting process.");
		break;
	default
		systemMessage(this, "You have cancelled the bounty reporting process.");
		break;
	}
	return(0x01);
}

function int can_report_death(obj killer, obj victim) {
	int killer_kill_count = get_kill_count(killer);
	int victim_kill_count = get_kill_count(victim);
	if (!isPlayer(killer)) {
		return(0x00);
	}
	if (!isPlayer(victim)) {
		return(0x00);
	}
	if (killer_kill_count < victim_kill_count) {
		if (0x00) {
			bark(victim, "Killer's killcount lower than victim's");
		}
		systemMessage(victim, "You cannot report this death because the person who killed you has slain less people than you have.");
		return(0x00);
	}
	if (getNotorietyLevel(victim) < (0x00 - 0x01)) {
		if (0x00) {
			bark(victim, "Victim's notoriety too low to report.");
		}
		systemMessage(victim, "You cannot report this death to Lord British's guards because your notoriety is too low.");
		return(0x00);
	}
	if (isCriminal(victim)) {
		if (0x00) {
			bark(victim, "Victim flagged criminal");
		}
		systemMessage(victim, "You cannot report this death to Lord British's guards because you are flagged as a criminal because of your recent deeds.");
		return(0x00);
	}
	if (!hasObjVar(victim, "lastCriminal")) {
		if (0x00) {
			bark(victim, "Victim doesn't have lastCriminal attached");
		}
		return(0x00);
	}
	obj last_criminal = getObjVar(victim, "lastCriminal");
	if (last_criminal != killer) {
		if (0x00) {
			bark(victim, "Victim's last criminal doesn't match killer");
		}
		return(0x00);
	}
	return(0x01);
}

function int process_kill_report(obj killer, obj victim) {
	if (can_report_death(killer, victim)) {
		shortCallback(victim, 0x01, 0x8C);
		if (0x00) {
			bark(victim, "Allowed to report!");
		}
	}
	if (0x00) {
		bark(killer, "Returning killcount.");
		string kill_count_str;
		int count = get_kill_count(killer);
		kill_count_str = count;
		bark(killer, kill_count_str);
	}
	return(get_kill_count(killer));
}

trigger callback(0x8C) {
	if (getMobFlag(this, 0x02)) {
		shortCallback(this, 0x01, 0x8C);
		return(0x01);
	}
	obj killer = getObjVar(this, "bountyKiller");
	prompt_murder_report(killer, this);
	return(0x01);
}

function string get_hair_color_name(obj killer) {
	obj hair_item_in_slot = getItemAtSlot(killer, 0x0B);
	if (hair_item_in_slot == NULL()) {
		return("indeterminate color");
	}
	int hair_hue_offset = getHue(hair_item_in_slot);
	hair_hue_offset = hair_hue_offset - 0x044C;
	switch(hair_hue_offset) {
	case 0x01
	case 0x02
	case 0x03
		return("white");
		break;
	case 0x04
	case 0x05
	case 0x06
		return("graying");
		break;
	case 0x07
	case 0x08
		return("black hair");
	case 0x09
	case 0x0A
	case 0x0B
		return("copper");
		break;
	case 0x0C
	case 0x0D
	case 0x0E
	case 0x0F
		return("brown");
		break;
	case 0x10
		return("reddish brown");
		break;
	case 0x11
	case 0x12
	case 0x13
		return("blonde");
		break;
	case 0x14
	case 0x15
	case 0x16
		return("light brown");
		break;
	case 0x17
	case 0x18
		return("golden brown");
		break;
	case 0x19
	case 0x1A
	case 0x1B
		return("golden");
		break;
	case 0x1C
	case 0x1D
	case 0x1E
		return("bronze");
		break;
	case 0x1F
	case 0x20
		return("dark brown");
		break;
	case 0x21
	case 0x22
		return("sandy");
		break;
	case 0x23
	case 0x24
	case 0x25
		return("honey-colored");
		break;
	case 0x26
	case 0x27
	case 0x28
		return("red");
		break;
	case 0x29
	case 0x2A
	case 0x2B
		return("nut brown");
		break;
	case 0x2C
	case 0x2D
	case 0x2E
		return("rich brown");
		break;
	case 0x2F
	case 0x30
		return("very dark brown");
		break;
	}
	return("outlandishly colored");
}

function string get_hair_description_from_type(obj killer) {
	obj hair_item_in_slot = getItemAtSlot(killer, 0x0B);
	string selected_bounty_text;
	switch(getObjType(hair_item_in_slot)) {
	case 0x2049
		selected_bounty_text = "hair in two pigtails";
		break;
	case 0x2047
		selected_bounty_text = "curly hair";
		break;
	case 0x2046
		selected_bounty_text = "hair tied in buns";
		break;
	case 0x204A
		selected_bounty_text = "shaved head and topknot";
		break;
	case 0x203C
		selected_bounty_text = "hair worn long";
		break;
	case 0x2044
		selected_bounty_text = "a mohawk hairstyle";
		break;
	case 0x203D
		selected_bounty_text = "hair tied back";
		break;
	case 0x2045
		selected_bounty_text = "pageboy hair";
		break;
	case 0x2048
		selected_bounty_text = "receding hairline";
		break;
	case 0x203B
		selected_bounty_text = "hair worn short";
		break;
	default
		selected_bounty_text = "bald";
		break;
	}
	return(selected_bounty_text);
}

function string get_skin_tone_description(obj killer) {
	string selected_bounty_text;
	int skin_hue_offset = getHue(killer);
	skin_hue_offset = skin_hue_offset - 0x03E8;
	skin_hue_offset = skin_hue_offset - 0x8000;
	if (0x00) {
		string hue_debug_string = skin_hue_offset;
		bark(killer, hue_debug_string);
	}
	switch(skin_hue_offset) {
	case 0x0F
	case 0x16
	case 0x1D
	case 0x1E
	case 0x24
	case 0x25
		selected_bounty_text = "pale";
		break;
	case 0x08
	case 0x09
	case 0x17
	case 0x1F
	case 0x2C
	case 0x2D
	case 0x01
	case 0x02
	case 0x10
	case 0x11
	case 0x12
	case 0x2E
		selected_bounty_text = "fair";
		break;
	case 0x0A
	case 0x0B
	case 0x13
	case 0x18
	case 0x19
	case 0x20
	case 0x26
	case 0x27
	case 0x28
	case 0x2F
		selected_bounty_text = "tanned";
		break;
	case 0x03
	case 0x04
	case 0x05
	case 0x0C
	case 0x1A
	case 0x29
	case 0x2A
	case 0x30
	case 0x38
		selected_bounty_text = "copper";
		break;
	case 0x06
	case 0x07
	case 0x0D
	case 0x0E
	case 0x14
	case 0x15
	case 0x1B
	case 0x1C
	case 0x21
	case 0x22
	case 0x23
	case 0x2B
	case 0x31
	case 0x32
	case 0x39
		selected_bounty_text = "dark";
		break;
	case 0x33
	case 0x34
	case 0x35
		selected_bounty_text = "yellow";
		break;
	default
		selected_bounty_text = "pimply";
		break;
	}
	return(selected_bounty_text);
}

function string get_random_bounty_condemnation_phrase(obj killer) {
	list bounty_announcement_list = "hath murdered one too many!", "hath killed " + getHisHer(killer) + " last!", "shall not slay again!", "hath slain too many!", "cannot continue to kill!", "must be stopped.", "is a bloodthirsty monster.", "is a killer of the worst sort.", "hath no conscience!", "hath cowardly slain many.", "must die for all our sakes.", "sheds innocent blood!", "must fall to preserve us.", "must be taken care of.", "is a thug and must die.", "cannot be redeemed.", "is a shameless butcher.", "is a callous monster.", "is a cruel, casual killer.";
	string selected_bounty_text = bounty_announcement_list[random(0x00, numInList(bounty_announcement_list) - 0x01)];
	return(selected_bounty_text);
}

function string get_random_bounty_text(obj killer) {
	list bounty_announcement_list = "  A bounty is hereby offered", "  Lord British sets a price", "  Claim the reward! 'Tis", "  Lord Blackthorn set a price", "  The Paladins set a price", "  The Merchants set a price", "  Lord British's bounty ";
	string selected_bounty_text = bounty_announcement_list[random(0x00, numInList(bounty_announcement_list) - 0x01)];
	return(selected_bounty_text);
}

function obj find_bounty_parchment_by_killer(obj Q47Z, obj Q521) {
	obj current_item_in_contents;
	obj killer;
	obj unused_variable;
	list container_contents_list;
	getContents(container_contents_list, container_object);
	int contents_item_count = numInList(container_contents_list);
	for (int i = 0x00; i < contents_item_count; i++) {
		current_item_in_contents = container_contents_list[i];
		if (getObjType(current_item_in_contents) == 0x0EB0) {
			if (hasObjVar(current_item_in_contents, "killer")) {
				killer = getObjVar(current_item_in_contents, "killer");
				if (killer == killer_object) {
					return(current_item_in_contents);
				}
			}
		}
	}
	return(NULL());
}

function void postKillerToBB(obj killer) {
	if (!hasObjListVar(killer, "killcount")) {
		detachScript(this, "bounty");
		return();
	}
	list Q51M;
	getObjListVar(Q51M, killer, "killcount");
	obj Q47Z = findClosestBBoard(getLocation(this));
	obj Q58D;
	Q58D = find_bounty_parchment_by_killer(Q47Z, killer);
	if (Q58D == NULL()) {
		Q58D = createNoResObjectIn(0x0EB0, Q47Z);
	}
	setObjVar(Q58D, "killer", killer);
	obj bank = getItemAtSlot(killer, 0x1D);
	obj Q5NR = doTakeMoney(bank, 0x0EED, 0xC350);
	if (Q5NR == NULL()) {
		if (0x00) {
			bark(killer, "NULL reward!");
		}
	}
	string reward = "alas, zero";
	if (Q5NR != NULL()) {
		int Q48S = teleport(Q5NR, getLocation(killer));
		int Q463;
		int blah = getResource(Q463, Q5NR, "gold", 0x03, 0x02);
		if (0x00) {
			reward = Q463;
			systemMessage(killer, "Gold resource from bank:");
			systemMessage(killer, reward);
		}
		transferResources(Q58D, Q5NR, Q463, "gold");
		if (0x00) {
			blah = getResource(Q463, Q5NR, "gold", 0x03, 0x02);
			reward = Q463;
			systemMessage(killer, "Gold resource on gold after transfer:");
			systemMessage(killer, reward);
		}
		blah = getResource(Q463, Q58D, "gold", 0x03, 0x02);
		if (0x00) {
			reward = Q463;
			systemMessage(killer, "Gold resource from board:");
			systemMessage(killer, reward);
		}
		reward = Q463;
		if (0x00) {
			bark(killer, "reward!");
			bark(killer, reward);
		}
		deleteObject(Q5NR);
	}
	string Q5Y5;
	string Q5Y6;
	string Q67E;
	string Q67F;
	switch(random(0x00, 0x05)) {
	case 0x00
		default
		Q5Y5 = "Bounty for ";
		Q5Y6 = "!";
		break;
	case 0x01
		Q5Y5 = "";
		Q5Y6 = " must die!";
		break;
	case 0x02
		Q5Y5 = "A price on ";
		Q5Y6 = "!";
		break;
	case 0x03
		Q5Y5 = "";
		Q5Y6 = " outlawed!";
		break;
	case 0x04
		Q5Y5 = "Execute ";
		Q5Y6 = "!";
		break;
	case 0x05
		Q5Y5 = "WANTED: ";
		Q5Y6 = "!";
		break;
	}
	Q67E = Q51M[random(0x00, numInList(Q51M) - 0x01)];
	Q67F = Q51M[random(0x00, numInList(Q51M) - 0x01)];
	int Q600 = get_kill_count(killer);
	string dead = Q600;
	list postText = Q5Y5 + getName(killer) + Q5Y6, "  The foul scum known as", getName(killer), get_random_bounty_condemnation_phrase(killer), "For " + getHeShe(killer) + " is guilty of " + dead, "murders, among them those", "of " + Q67E + " and ", Q67F + ".", get_random_bounty_text(killer), "of " + reward + " gold pieces", "for " + getHisHer(killer) + " head!", "  A description:", "    - " + get_hair_color_name(killer) + " hair", "    - " + get_hair_description_from_type(killer), "    - " + get_skin_tone_description(killer) + " skin", "  If you kill " + getHimHer(killer) + ", bring the", "head to a guard here in this", "city to claim your reward.";
	setObjVar(Q58D, "postText", postText);
	return();
}

function void setBounty(obj killer) {
	string Q4GQ;
	postKillerToBB(killer);
	attachScript(killer, "bountymark");
	setNotoriety(killer, (0x00 - 0x7F));
	barkTo(killer, killer, "A bounty hath been issued for thee, and thy worldly goods are hereby confiscated!");
	obj bank = getItemAtSlot(killer, 0x1D);
	list Q47M;
	getContents(Q47M, bank);
	for (int i = 0x00; i < numInList(Q47M); i++) {
		bank = Q47M[i];
		if (0x00) {
			Q4GQ = "Deleting bank item: " + getName(bank);
			systemMessage(killer, Q4GQ);
		}
		deleteObject(bank);
	}
	return();
}

function void apply_bounty_on_kill(obj killer, obj victim) {
	if (process_kill_report(killer, victim) > 0x0A) {
		setBounty(killer);
	}
	return();
}

trigger creation {
	if (!hasObjVar(this, "bountyKiller")) {
		if (0x00) {
			bark(this, "Error attaching bounty script.");
		}
		detachScript(this, "bounty");
		return(0x01);
	}
	obj killer = getObjVar(this, "bountyKiller");
	apply_bounty_on_kill(killer, this);
	return(0x01);
}

trigger speech("add") {
	if (0x00) {
		apply_bounty_on_kill(speaker, this);
	}
	return(0x01);
}

trigger speech("count") {
	if (0x00) {
		string Q4Q1;
		int bar = get_kill_count(this);
		Q4Q1 = bar;
		bark(this, Q4Q1);
	}
	return(0x01);
}
