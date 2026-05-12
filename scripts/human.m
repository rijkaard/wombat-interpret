inherits human_funcs;

forward int check_murder_witness(string );

forward int has_nearby_objects_to_scavenge(obj );

forward void scavenge_item(obj );

forward int Q5TJ(obj , obj , string );

forward int Q5LX(obj , obj , string );

forward int handle_need_speech(obj , obj , string );

forward int handle_time_speech(obj , obj , string );

forward int handle_whereis_speech(obj , obj , string );

forward int handle_shopkeeper_speech(obj , obj , string );

forward int handle_move_command(obj , obj , string );

function int can_accept_quest(int Q52T) {
	if (quest_difficulty_level < 0x02) {
		return(0x01);
	}
	if (hasScript(this, "stables")) {
		return(0x01);
	}
	if (isShopkeeper(this)) {
		return(0x00);
	}
	return(0x01);
}

trigger message("armageddon") {
	return(can_accept_quest(args[0x00]));
}

trigger message("getMyPriceModifier") {
	int Q60J = 0x00;
	int guildMember = 0xFF;
	int Q5SW = 0xFE;
	if (hasObjVar(this, "guildMember")) {
		Q5SW = getObjVar(this, "guildMember");
	}
	if (hasObjVar(sender, "guildMember")) {
		guildMember = getObjVar(sender, "guildMember");
	}
	if (Q5SW == guildMember) {
		Q60J = Q60J - 0x0A;
	}
	int Q5DJ;
	if (!getCompileFlag(0x01)) {
		Q5DJ = getNotoriety(sender);
		Q5DJ = Q5DJ / 0x05;
	} else {
		Q5DJ = getKarmaLevel(sender);
		Q5DJ = Q5DJ * 0x05;
	}
	Q60J = Q60J - Q5DJ;
	int Q44U = Q60J;
	if (Q44U < 0x00) {
		Q44U = Q44U * (0x00 - 0x01);
	}
	string x = Q44U;
	if (Q60J > 0x00) {
		bark(this, "Thou'rt not welcome as a customer here. I shall charge thee a premium of " + x + " above my normal price.");
	}
	if (Q60J < 0x00) {
		bark(this, "'Tis an honor to have thee as a patron. Please accept a discount of " + x + " on my wares!");
	}
	intRet(Q60J);
	return(0x01);
}

trigger speech("*") {
	if (speaker == this) {
		return(0x00);
	}
	if (get_current_target_count(this)) {
		bark(this, "I am too busy fighting to deal with thee!");
		return(0x00);
	}
	int Q5B3 = 0x00;
	debugMessage("Starting stock convo trigger.");
	if (0x00) {
		bark(this, "Standard convo trigger executing.");
	}
	if (isDead(speaker)) {
		return(0x01);
	}
	Q5B3 = is_direct_address(arg, this);
	int Q4QI;
	int i;
	if (!check_convo_eligibility(this, speaker, arg)) {
		if (0x00) {
			bark(this, "Failed convo facing check");
		}
		return(0x01);
	}
	debugMessage("Doing recognition of speaker.");
	if (is_famous_target(this, speaker)) {
		if (0x00) {
			debugMessage("Internal recognition keyword called.");
		}
		replyTo(this, speaker, "@InternalRecognition");
		start_conversation_pause(this);
	}
	if (!handle_shopkeeper_speech(this, speaker, arg)) {
		return(0x00);
	}
	if (!handle_move_command(this, speaker, arg)) {
		return(0x00);
	}
	if (!handle_whereis_speech(this, speaker, arg)) {
		return(0x00);
	}
	if (!handle_time_speech(this, speaker, arg)) {
		return(0x00);
	}
	if (!handle_need_speech(this, speaker, arg)) {
		return(0x00);
	}
	if (!Q5LX(this, speaker, arg)) {
		return(0x00);
	}
	if (!Q5TJ(this, speaker, arg)) {
		return(0x00);
	}
	if (!Q5B3) {
		if (0x00) {
			bark(this, "Responding now.");
		}
		replyTo(this, speaker, arg);
		start_conversation_pause(this);
	}
	add_to_recent_memory(this, speaker);
	return(0x00);
}

trigger enterrange(0x01) {
	if (hasObjVar(this, "StandingOnMe")) {
		return(0x01)}
	if (!can_see_player_target(this, target)) {
		return(0x01);
	}
	setObjVar(this, "StandingOnMe", target);
	callBack(this, 0x78, 0x0A);
	if (0x00) {
		debugMessage("Personal space trigger activated.");
	}
	return(0x01);
}

trigger leaverange(0x01) {
	if (hasObjVar(this, "StandingOnMe")) {
		removeObjVar(this, "StandingOnMe");
		if (0x00) {
			debugMessage("Removing personal space flag.");
		}
		return(0x01);
	}
	return(0x01);
}

trigger callback(0x0A) {
	if (get_current_target_count(this)) {
		return(0x00);
	}
	if (!hasObjVar(this, "StandingOnMe")) {
		return(0x00);
	}
	obj Q4UN = getObjVar(this, "StandingOnMe");
	loc Q61E = getLocation(Q4UN);
	loc Q4VS = getLocation(this);
	removeObjVar(this, "StandingOnMe");
	if (getDistanceInTiles(Q4VS, Q61E) < 0x02) {
		if (0x00) {
			bark(this, "You're standing too close, go away.");
		}
		replyTo(this, Q4UN, "@InternalPersonalSpace");
		setObjVar(this, "StandingOnMe", Q4UN);
		callBack(this, 0x64, 0x0A);
	}
	return(0x01);
}

trigger time("hour:**") {
	if (hasObjVar(this, "myJobLocation")) {
		loc place = getObjVar(this, "myJobLocation");
		walkTo(this, place, 0x06);
		return(0x01);
	}
	return(0x01);
}

trigger pathnotfound(0x06) {
	if (!hasObjVar(this, "myJobLocation")) {
		return(0x00);
	}
	loc place = getObjVar(this, "myJobLocation");
	int Q4Q1 = teleport(this, place);
	return(0x00);
}

trigger creation {
	callBack(this, 0xFA, 0x0B);
	if (0x00) {
		debugMessage("Initializing scavenger behavior.");
	}
	return(0x01);
}

function int has_nearby_objects_to_scavenge(obj this) {
	loc Q4VS = getLocation(this);
	int nearby_check = objIsInRange(Q4VS, 0x04);
	if (!nearby_check) {
		if (0x00) {
			debugMessage("Nothing nearby to scavenge.");
		}
		return(0x00);
	}
	return(0x01);
}

trigger callback(0x0B) {
	callback(this, 0x3C, 0x0B);
	if (!has_nearby_objects_to_scavenge(this)) {
		return(0x01);
	}
	scavenge_item(this);
	return(0x01);
}

function void scavenge_item(obj this) {
	list objects_in_range;
	getObjectsInRange(objects_in_range, getLocation(this), 0x04);
	int idx = random(0x00, numInList(objects_in_range) - 0x01);
	obj target = objects_in_range[idx];
	if (!check_static_objects_at_location(this, target)) {
		return();
	}
	if (getWeight(target) > 0x14) {
		if (0x00) {
			bark(this, "Tried to scavenge something too heavy. :P");
		}
		return();
	}
	if (!isMoveable(target, this)) {
		return();
	}
	if (is_object_in_guard_list(this, target)) {
		return();
	}
	if (getObjType(target) < 0x03) {
		return();
	}
	if (hasObjVar(this, "ScavengeLastItemGotten")) {
		obj last_item = getObjVar(this, "ScavengeLastItemGotten");
		if (hasObj(this, last_item)) {
			deleteObject(last_item);
		}
	}

member obj scavenge_item = target;
	walkTo(this, getLocation(target), 0x08);
	return();
}

trigger pathfound(0x08) {
	replyTo(this, this, "@InternalScavenger");
	if (0x00) {
		string Q4Q1 = getName(Q5OI);
		bark(this, "I found something to scavenge...");
		bark(this, Q4Q1);
	}
	loc there = getLocation(Q5OI);
	int Q4ON = getDirectionInternal(getLocation(this), there);
	face_and_animate_action(this, Q4ON);
	if (giveItem(this, Q5OI) == NULL()) {
		int bar = putObjContainer(Q5OI, this);
	}
	setObjVar(this, "ScavengeLastItemGotten", Q5OI);
	return(0x00);
}

trigger leaverange(0x05) {
	if (can_see_player_target(this, target)) {
		add_to_recent_memory(this, target);
	}
	return(0x01);
}

trigger enterrange(0x07) {
	if (!can_see_player_target(this, target)) {
		return(0x01);
	}
	if (0x00) {
		debugMessage("Someone is approaching.");
	}
	update_fame_memory(this, target, 0x00);
	int scum = 0x00;
	if (!getCompileFlag(0x01)) {
		if (getNotoriety(target) < (0x00 - 0x64)) {
			scum = 0x01;
		}
	} else {
		if (isMurderer(target)) {
			scum = 0x01;
		}
	}
	if (scum) {
		faceHere(this, getDirectionInternal(getLocation(this), getLocation(target)));
		list Q5N8 = "Thou'rt scum! Guards!", "Guards! A villain!", "'Tis a villain! Guards!", "Guards! Help!", "Help! Guards! Flood, fire, famine!", "Aaaah! They will kill me! Guards!", "Arrest this scum!", "Look! 'Tis that evil one! Guards!", "Beware! 'Tis that scoundrel! Guards!", "Look thee, a criminal! Guards!", "Thy like is not welcome here! Guards! Arrest this person!", "Scum like thee is not welcome here. Guards!", "To think I saw thee and lived! Guards!", "We tolerate not those like thee! Guards!", "Get out of here, scum! Guards!", "Guards! Guards!";
		string blah = Q5N8[random(0x00, numInList(Q5N8) - 0x01)];
		bark(this, blah);
		callGuards(target, getLocation(target), 0x02);
	}
	return(0x01);
}

trigger 0x012C enterrange(0x05) {
	if (!can_see_player_target(this, target)) {
		return(0x01);
	}
	if (!isFacingPerson(this, target)) {
		return(0x01);
	}
	if (is_famous_target(this, target)) {
		if (0x00) {
			debugMessage("Issuing greeting message.");
			bark(this, "Hello, I recognize you.");
		}
		int bow = 0x00;
		if (!getCompileFlag(0x01)) {
			if (getNotoriety(target) > 0x5A) {
				bow = 0x01;
			}
		} else {
			if (getFameLevel(target) > 0x03) {
				bow = 0x01;
			}
		}
		if (bow) {
			int Q602 = getDirectionInternal(getLocation(this), getLocation(target));
			if (getSex(this) == 0x00) {
				face_and_cast_action(this, Q602);
			} else {
				face_and_animate_action(this, Q602);
			}
		}
		replyTo(this, target, "@InternalRecognition");
		start_conversation_pause(this);
	}
	if (!check_static_objects_at_location(this, this)) {
		return(0x01);
	}
	if (hasObjVar(this, "myJobLocation")) {
		loc myJobLocation = getObjVar(this, "myJobLocation");
		if (getDistanceInTiles(getLocation(this), myJobLocation) > 0x10) {
			return(0x01);
		}
	}
	if (isShopkeeper(this)) {
		replyTo(this, target, "@InternalGreeting");
		start_conversation_pause(this);
	}
	return(0x01)}

trigger creation {
	int Q60C = random(0x01, 0xC8);
	int Q60J = 0x05;
	Q60C = (Q60C * Q60J) - 0x01 + random(0x00, 0x02);
	setDefaultTextHue(this, Q60C);
	if (!isShopkeeper(this)) {
		return(0x01);
	}
	loc Q59O = getLocation(this);
	setObjVar(this, "myJobLocation", Q59O);
	if (0x00) {
		bark(this, "Setting my job location.");
	}
	string myHomeShop;
	if (getSmallestArea(myHomeShop, Q59O)) {
		setObjVar(this, "myHomeShop", myHomeShop);
	}
	callBack(this, 0x64, 0x0C);
	setLoiterMode(this, 0x01);
	goLoiter(this, Q59O, 0x03E8);
	setBehavior(this, 0x02);
	return(0x01);
}

trigger callback(0x0C) {
	if (0x00) {
		bark(this, "Doing my job activity.");
		if (!hasObjVar(this, "myJobLocation")) {
			bark(this, "I am missing my job location.");
		}
		loc Q51B = getObjVar(this, "myJobLocation");
		int x = getX(Q51B);
		int y = getY(Q51B);
		string Q61A = x;
		string Q61B = y;
		string place = "My job location is " + Q61A + ", " + Q61B + ".";
		bark(this, place);
	}
	int Q60B = getHour();
	if (hasObjVar(this, "myJobLocation")) {
		loc there = getObjVar(this, "myJobLocation");
		walkTo(this, there, 0x0D);
		if (0x00) {
			debugMessage("Walking back to my job location.");
		}
	}
	callBack(this, 0x64, 0x0C);
	return(0x01);
}

function int Q5TJ(obj this, obj speaker, string arg) {
	if (!check_convo_eligibility(this, speaker, arg)) {
		return(0x01);
	}
	list Q619;
	split(Q619, arg);
	int Q4QI = 0x00;
	if (isInList(Q619, "train")) {
		Q4QI = 0x01;
	}
	if (isInList(Q619, "training")) {
		Q4QI = 0x01;
	}
	if (isInList(Q619, "teach")) {
		Q4QI = 0x01;
	}
	if (isInList(Q619, "teaching")) {
		Q4QI = 0x01;
	}
	if (isInList(Q619, "learn")) {
		Q4QI = 0x01;
	}
	if (isInList(Q619, "learning")) {
		Q4QI = 0x01;
	}
	if (isInList(Q619, "practice")) {
		Q4QI = 0x01;
	}
	if (isInList(Q619, "practicing")) {
		Q4QI = 0x01;
	}
	if (!Q4QI) {
		return(0x01);
	}
	if (isGuard(this)) {
		bark(this, "I am too busy to teach thee.");
		return(0x01);
	}
	if (hasObjListVar(this, "myBoss")) {
		bark(this, "I do not train whilst I am working.");
		return(0x01);
	}
	int Q4QQ = 0x00;
	list Q5TH = "parrying", "parry", "battle", "defense", "first", "aid", "heal", "healing", "medicine", "hide", "hiding", "steal", "stealing", "alchemy", "anatomy", "animal", "lore", "appraising", "identifying", "appraise", "item", "identification", "identify", "armslore", "arms", "beg", "begging", "blacksmith", "smith", "blacksmithy", "smithing", "blacksmithing", "bowyer", "bow", "arrow", "fletcher", "bowcraft", "fletching", "calm", "peace", "peacemaking", "camp", "camping", "carpentry", "woodwork", "woodworking", "cartography", "map", "mapmaking", "cooking", "cook", "detect", "hidden", "entice", "enticement", "enticing", "evaluate", "intelligence", "evaluating", "fish", "fishing", "incite", "provoke", "provoking", "provocation", "lockpicking", "lock", "pick", "picking", "locks", "magic", "magery", "sorcery", "wizardry", "mage", "resist", "resisting", "spells", "battle", "tactic", "tactics", "fight", "fighting", "peek", "peeking", "snoop", "snooping", "play", "instrument", "playing", "musician", "musicianship", "poisoning", "poison", "ranged", "missile", "missiles", "shoot", "shooting", "archery", "archer", "spirit", "ghost", "seance", "spiritualism", "tailoring", "tailor", "clothier", "tame", "taming", "taste", "tasting", "tinker", "tinkering", "vet", "veterinarian", "forensic", "forensics", "herd", "herding", "tracking", "track", "hunt", "hunting", "inscribe", "scroll", "inscribing", "inscription", "sword", "swords", "blade", "blades", "swordsman", "swordsmanship", "club", "clubs", "mace", "maces", "dagger", "daggers", "fence", "fencing", "hand", "wrestle", "wrestlinglumberjack", "lumberjacking", "woodcutting", "mining", "mine", "smelt";
	string Q5Z4;
	string Q60Z;
	for (int i = 0x00; i < numInList(Q5TH); i++) {
		Q5Z4 = Q5TH[i];
		if (isInList(Q619, Q5Z4)) {
			Q4QQ = 0x01;
			Q60Z = Q5Z4;
		}
	}
	if (!Q4QQ) {
		list Q56X;
		Q56X = "If thy desire is to learn, thou must say what thou wishest to learn.", "I cannot teach thee if thou dost not name what to learn!", "Without the name of a skill, 'tis difficult for me to teach thee.", "If thou namest a skill or ability, perhaps I can aid thee.", "If thou art desirous of practice in a craft or skill, name it when thou askest for aid.";
		if (getIntelligence(this) > 0x46) {
			Q56X = "'Tis a noble endeavor to seek to improve thyself. Perhaps if thou couldst name the particular skill thou seekest to improve?", "If thou failest to name what thou desirest me to teach, I cannot fulfill thy desire!", "'Tis a difficult task to instruct thee in mine arts, if thou dost not specify which of said arts thou seekest to master.", "If thou wouldst name the skill when thou askest, I could, perchance, aid thee.", "I presume that thou art on a quest to locate teachers of some ability. If this is indeed thy desire, name the skill as part of thy inquiry.";
		}
		if (getIntelligence(this) < 0x23) {
			Q56X = "I dunno what thou wishest to learn.", "If thou dost not tell me what thou'rt wantin' to learn, well...", "'Tis hard to teach thee without the name of the skill.", "I mebbe could help thee, methinks, if thou namest what thou'rt wishin' to learn.", "If thou wantest to learn a skill, thou needest name it when thou'rt askin'.";
		}
		string Q60K = Q56X[random(0x00, 0x04)];
		bark(this, Q60K);
		start_conversation_pause(this);
		list Q5TC;
		list Q5TA;
		int Q5E9 = 0x00;
		string Q59Z = "I can teach thee of ";
		if (0x00) {
			bark(this, "All known skill slots...");
		}
		for (int Q65G = 0x00; Q65G < (0x2E - 0x01); Q65G++) {
			if (0x00) {
				string Q49A = Q65G;
				if (getSkillLevelNoStat(this, Q65G) > 0x01) {
					bark(this, "Have slot #" + Q49A);
				}
			}
			int Q59Y = getSkillLevelNoStat(this, Q65G);
			if (Q59Y > (getSkillLevelNoStat(speaker, Q65G) * 0x03)) {
				if (Q5E9 < 0x05) {
					appendToList(Q5TC, Q65G);
					appendToList(Q5TA, Q59Y);
					Q5E9++;
				} else {
					int Q543 = 0x00;
					for (int Q5TB = 0x01; Q5TB < 0x05; Q5TB++) {
						if ((Q5TA[Q5TB]) < (Q5TA[Q543])) {
							Q543 = Q5TB;
						}
					}
					if ((Q5TA[Q543]) < Q59Y) {
						setItem(Q5TC, Q65G, Q543);
						setItem(Q5TA, Q59Y, Q543);
					}
				}
			}
		}
		if (Q5E9 == 0x00) {
			bark(this, "Alas, I cannot teach thee anything.");
			start_conversation_pause(this);
			return(0x00);
		}
		for (Q65G = 0x00; Q65G < Q5E9; Q65G++) {
			if (Q65G != 0x00) {
				Q59Z = Q59Z + ", ";
			}
			if (Q65G == (Q5E9 - 0x01)) {
				Q59Z = Q59Z + "and ";
			}
			switch(Q5TC[Q65G]) {
			case 0x00
				Q59Z = Q59Z + "alchemy";
				break;
			case 0x01
				Q59Z = Q59Z + "anatomy";
				break;
			case 0x02
				Q59Z = Q59Z + "animal lore";
				break;
			case 0x03
				Q59Z = Q59Z + "appraising and identifying items";
				break;
			case 0x04
				Q59Z = Q59Z + "arms lore";
				break;
			case 0x05
				Q59Z = Q59Z + "parrying attacks";
				break;
			case 0x06
				Q59Z = Q59Z + "begging";
				break;
			case 0x07
				Q59Z = Q59Z + "blacksmithing";
				break;
			case 0x08
				Q59Z = Q59Z + "the making of bows and fletching of arrows";
				break;
			case 0x09
				Q59Z = Q59Z + "peacemaking";
				break;
			case 0x0A
				Q59Z = Q59Z + "camping in the wilderness";
				break;
			case 0x0B
				Q59Z = Q59Z + "carpentry";
				break;
			case 0x0C
				Q59Z = Q59Z + "cartography and the making of maps";
				break;
			case 0x0D
				Q59Z = Q59Z + "cooking";
				break;
			case 0x0E
				Q59Z = Q59Z + "detecting hidden people";
				break;
			case 0x0F
				Q59Z = Q59Z + "enticing folk with music";
				break;
			case 0x10
				Q59Z = Q59Z + "evaluating people's intelligence";
				break;
			case 0x11
				Q59Z = Q59Z + "basic healing";
				break;
			case 0x12
				Q59Z = Q59Z + "fishing";
				break;
			case 0x13
				Q59Z = Q59Z + "forensic evaluation";
				break;
			case 0x14
				Q59Z = Q59Z + "herding animals";
				break;
			case 0x15
				Q59Z = Q59Z + "hiding in plain sight";
				break;
			case 0x16
				Q59Z = Q59Z + "provoking anger and causing fights";
				break;
			case 0x17
				Q59Z = Q59Z + "inscribing scrolls and books";
				break;
			case 0x18
				Q59Z = Q59Z + "picking locks";
				break;
			case 0x19
				Q59Z = Q59Z + "magery";
				break;
			case 0x1A
				Q59Z = Q59Z + "resisting magic spells";
				break;
			case 0x1B
				Q59Z = Q59Z + "battle tactics";
				break;
			case 0x1C
				Q59Z = Q59Z + "snooping in backpacks";
				break;
			case 0x1D
				Q59Z = Q59Z + "musicianship";
				break;
			case 0x1E
				Q59Z = Q59Z + "the deadly art of poisoning";
				break;
			case 0x1F
				Q59Z = Q59Z + "archery";
				break;
			case 0x20
				Q59Z = Q59Z + "spirit talking";
				break;
			case 0x21
				Q59Z = Q59Z + "stealing";
				break;
			case 0x22
				Q59Z = Q59Z + "tailoring";
				break;
			case 0x23
				Q59Z = Q59Z + "taming wild animals";
				break;
			case 0x24
				Q59Z = Q59Z + "food tasting";
				break;
			case 0x25
				Q59Z = Q59Z + "tinkering";
				break;
			case 0x26
				Q59Z = Q59Z + "tracking";
				break;
			case 0x27
				Q59Z = Q59Z + "veterinary healing";
				break;
			case 0x28
				Q59Z = Q59Z + "swordsmanship";
				break;
			case 0x29
				Q59Z = Q59Z + "clubs and maces";
				break;
			case 0x2A
				Q59Z = Q59Z + "fencing and daggers";
				break;
			case 0x2B
				Q59Z = Q59Z + "hand to hand combat and wrestling";
				break;
			case 0x2C
				Q59Z = Q59Z + "lumberjacking";
				break;
			case 0x2D
				Q59Z = Q59Z + "mining";
				break;
			default
				Q59Z = Q59Z + "idle chattering";
				break;
			}
		}
		Q59Z = Q59Z + ".";
		bark(this, Q59Z);
		return(0x00);
	}
	int Q5TI = 0xFF;
	if (Q60Z == "battle") {
		Q5TI = 0x05;
	}
	if (Q60Z == "defense") {
		Q5TI = 0x05;
	}
	if (Q60Z == "parry") {
		Q5TI = 0x05;
	}
	if (Q60Z == "parrying") {
		Q5TI = 0x05;
	}
	if (Q60Z == "first") {
		Q5TI = 0x11;
	}
	if (Q60Z == "aid") {
		Q5TI = 0x11;
	}
	if (Q60Z == "heal") {
		Q5TI = 0x11;
	}
	if (Q60Z == "healing") {
		Q5TI = 0x11;
	}
	if (Q60Z == "medicine") {
		Q5TI = 0x11;
	}
	if (Q60Z == "hide") {
		Q5TI = 0x15;
	}
	if (Q60Z == "hiding") {
		Q5TI = 0x15;
	}
	if (Q60Z == "steal") {
		Q5TI = 0x21;
	}
	if (Q60Z == "stealing") {
		Q5TI = 0x21;
	}
	if (Q60Z == "alchemy") {
		Q5TI = 0x00;
	}
	if (Q60Z == "anatomy") {
		Q5TI = 0x01;
	}
	if (Q60Z == "animal") {
		Q5TI = 0x02;
	}
	if (Q60Z == "lore") {
		Q5TI = 0x02;
	}
	if (Q60Z == "appraising") {
		Q5TI = 0x03;
	}
	if (Q60Z == "identifying") {
		Q5TI = 0x03;
	}
	if (Q60Z == "appraise") {
		Q5TI = 0x03;
	}
	if (Q60Z == "identify") {
		Q5TI = 0x03;
	}
	if (Q60Z == "identification") {
		Q5TI = 0x03;
	}
	if (Q60Z == "item") {
		Q5TI = 0x03;
	}
	if (Q60Z == "armslore") {
		Q5TI = 0x04;
	}
	if (Q60Z == "arms") {
		Q5TI = 0x04;
	}
	if (Q60Z == "beg") {
		Q5TI = 0x06;
	}
	if (Q60Z == "begging") {
		Q5TI = 0x06;
	}
	if (Q60Z == "blacksmith") {
		Q5TI = 0x07;
	}
	if (Q60Z == "blacksmithy") {
		Q5TI = 0x07;
	}
	if (Q60Z == "blacksmithing") {
		Q5TI = 0x07;
	}
	if (Q60Z == "smith") {
		Q5TI = 0x07;
	}
	if (Q60Z == "smithing") {
		Q5TI = 0x07;
	}
	if (Q60Z == "bowyer") {
		Q5TI = 0x08;
	}
	if (Q60Z == "bowcraft") {
		Q5TI = 0x08;
	}
	if (Q60Z == "bow") {
		Q5TI = 0x08;
	}
	if (Q60Z == "arrow") {
		Q5TI = 0x08;
	}
	if (Q60Z == "fletcher") {
		Q5TI = 0x08;
	}
	if (Q60Z == "fletching") {
		Q5TI = 0x08;
	}
	if (Q60Z == "calm") {
		Q5TI = 0x09;
	}
	if (Q60Z == "peace") {
		Q5TI = 0x09;
	}
	if (Q60Z == "peacemaking") {
		Q5TI = 0x09;
	}
	if (Q60Z == "camp") {
		Q5TI = 0x0A;
	}
	if (Q60Z == "camping") {
		Q5TI = 0x0A;
	}
	if (Q60Z == "carpentry") {
		Q5TI = 0x0B;
	}
	if (Q60Z == "woodwork") {
		Q5TI = 0x0B;
	}
	if (Q60Z == "woodworking") {
		Q5TI = 0x0B;
	}
	if (Q60Z == "cartography") {
		Q5TI = 0x0C;
	}
	if (Q60Z == "map") {
		Q5TI = 0x0C;
	}
	if (Q60Z == "mapmaking") {
		Q5TI = 0x0C;
	}
	if (Q60Z == "cooking") {
		Q5TI = 0x0D;
	}
	if (Q60Z == "cook") {
		Q5TI = 0x0D;
	}
	if (Q60Z == "detect") {
		Q5TI = 0x0E;
	}
	if (Q60Z == "detecting") {
		Q5TI = 0x0E;
	}
	if (Q60Z == "hidden") {
		Q5TI = 0x0E;
	}
	if (Q60Z == "entice") {
		Q5TI = 0x0F;
	}
	if (Q60Z == "enticement") {
		Q5TI = 0x0F;
	}
	if (Q60Z == "evaluate") {
		Q5TI = 0x10;
	}
	if (Q60Z == "evaluating") {
		Q5TI = 0x10;
	}
	if (Q60Z == "intelligence") {
		Q5TI = 0x10;
	}
	if (Q60Z == "fish") {
		Q5TI = 0x12;
	}
	if (Q60Z == "fishing") {
		Q5TI = 0x12;
	}
	if (Q60Z == "incite") {
		Q5TI = 0x16;
	}
	if (Q60Z == "provoke") {
		Q5TI = 0x16;
	}
	if (Q60Z == "provoking") {
		Q5TI = 0x16;
	}
	if (Q60Z == "provocation") {
		Q5TI = 0x16;
	}
	if (Q60Z == "lockpicking") {
		Q5TI = 0x18;
	}
	if (Q60Z == "lock") {
		Q5TI = 0x18;
	}
	if (Q60Z == "pick") {
		Q5TI = 0x18;
	}
	if (Q60Z == "picking") {
		Q5TI = 0x18;
	}
	if (Q60Z == "locks") {
		Q5TI = 0x18;
	}
	if (Q60Z == "magic") {
		Q5TI = 0x19;
	}
	if (Q60Z == "magery") {
		Q5TI = 0x19;
	}
	if (Q60Z == "mage") {
		Q5TI = 0x19;
	}
	if (Q60Z == "sorcery") {
		Q5TI = 0x19;
	}
	if (Q60Z == "wizardry") {
		Q5TI = 0x19;
	}
	if (Q60Z == "resist") {
		Q5TI = 0x1A;
	}
	if (Q60Z == "resisting") {
		Q5TI = 0x1A;
	}
	if (Q60Z == "spells") {
		Q5TI = 0x1A;
	}
	if (Q60Z == "battle") {
		Q5TI = 0x1B;
	}
	if (Q60Z == "tactic") {
		Q5TI = 0x1B;
	}
	if (Q60Z == "tactics") {
		Q5TI = 0x1B;
	}
	if (Q60Z == "fighting") {
		Q5TI = 0x1B;
	}
	if (Q60Z == "fight") {
		Q5TI = 0x1B;
	}
	if (Q60Z == "peek") {
		Q5TI = 0x1C;
	}
	if (Q60Z == "peeking") {
		Q5TI = 0x1C;
	}
	if (Q60Z == "snooping") {
		Q5TI = 0x1C;
	}
	if (Q60Z == "snoop") {
		Q5TI = 0x1C;
	}
	if (Q60Z == "play") {
		Q5TI = 0x1D;
	}
	if (Q60Z == "playing") {
		Q5TI = 0x1D;
	}
	if (Q60Z == "instrument") {
		Q5TI = 0x1D;
	}
	if (Q60Z == "musician") {
		Q5TI = 0x1D;
	}
	if (Q60Z == "musicianship") {
		Q5TI = 0x1D;
	}
	if (Q60Z == "poisoning") {
		Q5TI = 0x1E;
	}
	if (Q60Z == "poison") {
		Q5TI = 0x1E;
	}
	if (Q60Z == "ranged") {
		Q5TI = 0x1F;
	}
	if (Q60Z == "missile") {
		Q5TI = 0x1F;
	}
	if (Q60Z == "missiles") {
		Q5TI = 0x1F;
	}
	if (Q60Z == "shoot") {
		Q5TI = 0x1F;
	}
	if (Q60Z == "shooting") {
		Q5TI = 0x1F;
	}
	if (Q60Z == "archery") {
		Q5TI = 0x1F;
	}
	if (Q60Z == "archer") {
		Q5TI = 0x1F;
	}
	if (Q60Z == "spirit") {
		Q5TI = 0x20;
	}
	if (Q60Z == "ghost") {
		Q5TI = 0x20;
	}
	if (Q60Z == "ghosts") {
		Q5TI = 0x20;
	}
	if (Q60Z == "seance") {
		Q5TI = 0x20;
	}
	if (Q60Z == "spiritualism") {
		Q5TI = 0x20;
	}
	if (Q60Z == "spiritualism") {
		Q5TI = 0x20;
	}
	if (Q60Z == "tailoring") {
		Q5TI = 0x22;
	}
	if (Q60Z == "tailor") {
		Q5TI = 0x22;
	}
	if (Q60Z == "clothier") {
		Q5TI = 0x22;
	}
	if (Q60Z == "tame") {
		Q5TI = 0x23;
	}
	if (Q60Z == "taming") {
		Q5TI = 0x23;
	}
	if (Q60Z == "taste") {
		Q5TI = 0x24;
	}
	if (Q60Z == "tasting") {
		Q5TI = 0x24;
	}
	if (Q60Z == "tinker") {
		Q5TI = 0x25;
	}
	if (Q60Z == "tinkering") {
		Q5TI = 0x25;
	}
	if (Q60Z == "vet") {
		Q5TI = 0x27;
	}
	if (Q60Z == "veterinarian") {
		Q5TI = 0x27;
	}
	if (Q60Z == "veterinary") {
		Q5TI = 0x27;
	}
	if (Q60Z == "forensic") {
		Q5TI = 0x13;
	}
	if (Q60Z == "forensics") {
		Q5TI = 0x13;
	}
	if (Q60Z == "herd") {
		Q5TI = 0x14;
	}
	if (Q60Z == "herding") {
		Q5TI = 0x14;
	}
	if (Q60Z == "track") {
		Q5TI = 0x26;
	}
	if (Q60Z == "tracking") {
		Q5TI = 0x26;
	}
	if (Q60Z == "hunt") {
		Q5TI = 0x26;
	}
	if (Q60Z == "hunting") {
		Q5TI = 0x26;
	}
	if (Q60Z == "inscribe") {
		Q5TI = 0x17;
	}
	if (Q60Z == "scroll") {
		Q5TI = 0x17;
	}
	if (Q60Z == "inscribing") {
		Q5TI = 0x17;
	}
	if (Q60Z == "inscription") {
		Q5TI = 0x17;
	}
	if (Q60Z == "sword") {
		Q5TI = 0x28;
	}
	if (Q60Z == "swords") {
		Q5TI = 0x28;
	}
	if (Q60Z == "blade") {
		Q5TI = 0x28;
	}
	if (Q60Z == "blades") {
		Q5TI = 0x28;
	}
	if (Q60Z == "swordsman") {
		Q5TI = 0x28;
	}
	if (Q60Z == "swordsmanship") {
		Q5TI = 0x28;
	}
	if (Q60Z == "club") {
		Q5TI = 0x29;
	}
	if (Q60Z == "clubs") {
		Q5TI = 0x29;
	}
	if (Q60Z == "mace") {
		Q5TI = 0x29;
	}
	if (Q60Z == "maces") {
		Q5TI = 0x29;
	}
	if (Q60Z == "dagger") {
		Q5TI = 0x2A;
	}
	if (Q60Z == "daggers") {
		Q5TI = 0x2A;
	}
	if (Q60Z == "fence") {
		Q5TI = 0x2A;
	}
	if (Q60Z == "fencing") {
		Q5TI = 0x2A;
	}
	if (Q60Z == "hand") {
		Q5TI = 0x2B;
	}
	if (Q60Z == "wrestle") {
		Q5TI = 0x2B;
	}
	if (Q60Z == "wrestling") {
		Q5TI = 0x2B;
	}
	if (Q60Z == "lumberjack") {
		Q5TI = 0x2C;
	}
	if (Q60Z == "lumberjacking") {
		Q5TI = 0x2C;
	}
	if (Q60Z == "woodcutting") {
		Q5TI = 0x2C;
	}
	if (Q60Z == "mining") {
		Q5TI = 0x2D;
	}
	if (Q60Z == "mine") {
		Q5TI = 0x2D;
	}
	if (Q60Z == "smelt") {
		Q5TI = 0x2D;
	}
	if (Q5TI == 0xFF) {
		if (0x00) {
			bark(this, "Somehow I recognized a skill keyword but didn't see it the second time I checked...");
		}
		return(0x00);
	}
	if (getSkillLevelNoStat(this, Q5TI) < 0x64) {
		if (0x00) {
			bark(this, Q60Z);
		}
		bark(this, "'Tis not something I can teach thee of.");
		start_conversation_pause(this);
		return(0x00);
	}
	if (getSkillLevelNoStat(this, Q5TI) < getSkillLevelNoStat(speaker, Q5TI)) {
		bark(this, "I cannot teach thee, for thou knowest more than I!");
		start_conversation_pause(this);
		return(0x00);
	}
	int Q463 = (getSkillLevelNoStat(this, Q5TI) / 0x03) - getSkillLevelNoStat(speaker, Q5TI);
	if (Q463 < 0x0B) {
		bark(this, "I cannot teach thee, for thou knowest all I can teach!");
		start_conversation_pause(this);
		return(0x00);
	}
	string Q5ZZ = Q463;
	string Q44N = "I can teach thee, for a fee. For " + Q5ZZ + " gold coins, I can teach thee all I know. For less, I shall teach thee less.";
	bark(this, Q44N);
	start_conversation_pause(this);
	setObjVar(this, "trainerSkillToTeach", Q5TI);
	setObjVar(speaker, "trainingSkillToLearn", Q5TI);
	return(0x00);
}

function int Q5LX(obj this, obj speaker, string arg) {
	list args;
	int i;
	int Q4QI;
	if (!check_convo_eligibility(this, speaker, arg)) {
		return(0x01);
	}
	split(args, arg);
	list Q5B5;
	list memoryRecent;
	list memoryNotoriety;
	if (hasObjVar(this, "memoryRecent")) {
		getObjListVar(memoryRecent, this, "memoryRecent");
	}
	if (hasObjVar(this, "memoryNotoriety")) {
		getObjListVar(memoryNotoriety, this, "memoryNotoriety");
	}
	copyList(Q5B5, memoryRecent);
	if (0x00) {
		debugMessage("Added recent memory to the names check list.");
	}
	list Q61Q;
	obj Q609;
	int Q55T = numInList(memoryNotoriety);
	for (i = 0x00; i < Q55T; i++) {
		copyList(Q61Q, memoryNotoriety[i]);
		Q609 = Q61Q[0x00];
		appendToList(Q5B5, Q609);
		if (0x00) {
			debugMessage("Added a name from fame memory to the names check list.");
		}
	}
	int Q518;
	Q4QI = 0x00;
	string Q60L;
	string Q4BA;
	for (i = 0x00; i < numInList(args); i++) {
		Q60L = args[i];
		for (Q518 = 0x00; Q518 < numInList(Q5B5); Q518++) {
			Q4BA = getName(Q5B5[Q518]);
			if (Q60L == Q4BA) {
				Q4QI = 0x01;
				break;
			}
		}
	}
	if (!Q4QI) {
		Q4QI = check_murder_witness(arg);
	}
	if (Q4QI) {
		if (0x00) {
			debugMessage("Recognized a name in speech.");
		}
		Q60L = getName(Q5B5[Q518]);
		string Q4W7 = getName(speaker);
		if (Q60L != Q4W7) {
			replyTo(this, Q5B5[Q518], "@InternalNameRecognition");
			start_conversation_pause(this);
			if (0x00) {
				debugMessage("doing Convo Pause");
			}
			obj Q611 = Q5B5[Q518];
			string Q58D = getHeShe(Q611) + " is " + getDirection(getLocation(this), getLocation(Q611)) + ".";
			toUpper(Q58D, 0x00, 0x01);
			bark(this, Q58D);
			if (getDistance(getLocation(this), getLocation(Q611)) == "right here") {
				Q58D = "Just turn around and look.";
			} else {
				if (getDistance(getLocation(this), getLocation(Q611)) == "a long journey") {
					Q58D = "Just turn around and look.";
				} else {
					Q58D = getHeShe(Q611) + " is " + getDistance(getLocation(this), getLocation(Q611)) + " from here.";
					toUpper(Q58D, 0x00, 0x01);
					bark(this, Q58D);
				}
			}
			return(0x00);
		}
		if (0x00) {
			bark(this, "Speaker asked about himself.");
		}
	}
	return(0x01);
}

function int handle_need_speech(obj this, obj speaker, string arg) {
	list args;
	split(args, arg);
	int found = 0x00;
	int resource_amount;
	string bar;
	list resource_list;
	list resource_temp;
	string resource_name;
	if (getResourcesOnObj(this, 0x00, resource_temp)) {
		copyList(resource_list, resource_temp);
	}
	if (getResourcesOnObj(this, 0x02, resource_temp)) {
		for (int i = 0x00; i < (numInList(resource_temp) - 0x01); i++) {
			bar = resource_temp[i];
			appendToList(resource_list, bar);
		}
	}
	string word;
	for (i = 0x00; i < numInList(resource_list); i++) {
		for (int j = 0x00; j < numInList(args); j++) {
			bar = resource_list[i];
			word = args[j];
			if (bar == word) {
				found = 0x01;
				resource_name = resource_list[i];
			}
		}
	}
	if (found) {
		if (0x00) {
			bark(this, "Found something!");
			bark(this, resource_name);
		}
		bar = resource_name;
		if (getResource(resource_amount, this, resource_name, 0x00, 0x02)) {
			bar = getResourceName(resource_name, 0x00);
		} else {
			if (getResource(resource_amount, this, resource_name, 0x02, 0x02)) {
				bar = getResourceName(resource_name, 0x02);
			}
		}
		setObjVar(this, "CurrentNeedString", bar);
		replyTo(this, speaker, "@InternalNeedResponse");
		start_conversation_pause(this);
		return(0x00);
	}
	return(0x01);
}

function int handle_time_speech(obj this, obj speaker, string arg) {
	list args;
	split(args, arg);
	if (isInList(args, "time")) {
		string time_msg;
		int hour;
		string hour_str;
		int minute_bucket;
		string minute_str;
		int exact_hour = 0x00;
		minute_bucket = getMinute();
		hour = getHour();
		minute_bucket = minute_bucket / 0x05;
		switch(minute_bucket) {
		case 0x00
			minute_str = "";
			exact_hour = 0x01;
			break;
		case 0x01
			minute_str = "a few minutes past";
			break;
		case 0x02
			minute_str = "ten past";
			break;
		case 0x03
			minute_str = "quarter past";
			break;
		case 0x04
			minute_str = "twenty minutes past";
			break;
		case 0x05
			minute_str = "a few minutes shy of half-past";
			break;
		case 0x06
			minute_str = "half-past";
			break;
		case 0x07
			minute_str = "just over half-past";
			break;
		case 0x08
			minute_str = "lacking twenty minutes until";
			hour = hour + 0x01;
			break;
		case 0x09
			minute_str = "quarter of";
			hour = hour + 0x01;
			break;
		case 0x0A
			minute_str = "ten of";
			hour = hour + 0x01;
			break;
		case 0x0B
			minute_str = "almost";
			hour = hour + 0x01;
			exact_hour = 0x01;
			break;
		case 0x0C
			minute_str = "";
			exact_hour = 0x01;
			break;
		default
			minute_str = "no known minutes!";
			break;
		}
		if (hour > 0x17) {
			hour = 0x00;
		}
		switch(hour) {
		default
			hour_str = "no known hour!";
			break;
		case 0x00
			hour_str = "midnight";
			exact_hour = 0x00;
			break;
		case 0x0C
			hour_str = "noon";
			exact_hour = 0x00;
			break;
		case 0x01
		case 0x0D
			hour_str = "one";
			break;
		case 0x02
		case 0x0E
			hour_str = "two";
			break;
		case 0x03
		case 0x0F
			hour_str = "three";
			break;
		case 0x04
		case 0x10
			hour_str = "four";
			break;
		case 0x05
		case 0x11
			hour_str = "five";
			break;
		case 0x06
		case 0x12
			hour_str = "six";
			break;
		case 0x07
		case 0x13
			hour_str = "seven";
			break;
		case 0x08
		case 0x14
			hour_str = "eight";
			break;
		case 0x09
		case 0x15
			hour_str = "nine";
			break;
		case 0x0A
		case 0x16
			hour_str = "ten";
			break;
		case 0x0B
		case 0x17
			hour_str = "eleven";
			break;
		}
		if (exact_hour) {
			hour_str = hour_str + " o'clock";
		}
		if ((hour > 0x00) && (hour < 0x0B)) {
			hour_str = hour_str + " in the morning";
		}
		if ((hour > 0x0C) && (hour < 0x15)) {
			hour_str = hour_str + " in the afternoon";
		}
		if (hour > 0x14) {
			hour_str = hour_str + " at night";
		}
		time_msg = "It is " + minute_str + " " + hour_str + ".";
		bark(this, time_msg);
		start_conversation_pause(this);
		return(0x00);
	}
	return(0x01);
}

function int handle_move_command(obj this, obj speaker, string arg) {
	list args;
	split(args, arg);
	if (isInList(args, "move")) {
		if (!walk(this, random(0x00, 0x07))) {
			bark(this, "Excuse me?");
		}
		return(0x00)}
	return(0x01);
}

function int handle_whereis_speech(obj this, obj speaker, string arg) {
	list args;
	split(args, arg);
	int found_where = 0x00;
	string word;
	list args;
	int where_idx;
	for (int i = 0x00; i < numInList(args); i++) {
		word = args[i];
		if (word == "where") {
			found_where = 0x01;
			if (0x00) {
				bark(this, "Being asked where something is.");
			}
			where_idx = i;
		}
	}
	if (!found_where) {
		return(0x01);
	}
	;
	string area_key = "nothing";
	int exact_match = 0x00;
	found_where = 0x00;
	int is_singular = 0x01;
	for (i = where_idx; i < numInList(args); i++) {
		word = args[i];
		if (word == "shrine") {
			area_key = "shrine";
			exact_match = 0x01;
			is_singular = 0x00;
			found_where = 0x01;
		}
		if (word == "britain") {
			area_key = "city_britain";
			word = "city of Britain";
			exact_match = 0x01;
			found_where = 0x01;
		}
		if (word == "buccaneer") {
			area_key = "city_bucden";
			word = "island known as Buccaneer's Den";
			exact_match = 0x01;
			found_where = 0x01;
		}
		if (word == "jhelom") {
			area_key = "city_jhelom";
			word = "city of Jhelom";
			exact_match = 0x01;
			found_where = 0x01;
		}
		if (word == "magincia") {
			area_key = "city_magincia";
			word = "city of Magincia";
			exact_match = 0x01;
			found_where = 0x01;
		}
		if (word == "vesper") {
			area_key = "city_vesper";
			word = "lovely city of Vesper";
			exact_match = 0x01;
			found_where = 0x01;
		}
		if (word == "minoc") {
			area_key = "city_minoc";
			word = "rustic town of Minoc";
			exact_match = 0x01;
			found_where = 0x01;
		}
		if (word == "moonglow") {
			area_key = "city_moonglow";
			word = "magical city of Moonglow";
			exact_match = 0x01;
			found_where = 0x01;
		}
		if (word == "nujel") {
			area_key = "city_nujelm";
			word = "city of Nujel'm";
			exact_match = 0x01;
			found_where = 0x01;
		}
		if (word == "ocllo") {
			area_key = "city_ocllo";
			word = "strange land called Ocllo";
			exact_match = 0x01;
			found_where = 0x01;
		}
		if (word == "serpent") {
			area_key = "city_serphold";
			word = "fortress called Serpent's Hold";
			exact_match = 0x01;
			found_where = 0x01;
		}
		if (word == "skara") {
			area_key = "city_skara";
			word = "town of Skara Brae";
			exact_match = 0x01;
			found_where = 0x01;
		}
		if (word == "trinsic") {
			area_key = "city_trinsic";
			word = "walled city of Trinsic";
			exact_match = 0x01;
			found_where = 0x01;
		}
		if (word == "yew") {
			area_key = "city_yew";
			word = "city of Yew";
			exact_match = 0x01;
			found_where = 0x01;
		}
		if (word == "cove") {
			area_key = "city_cove";
			word = "township of Cove";
			exact_match = 0x01;
			found_where = 0x01;
		}
		if (word == "abbey") {
			area_key = "abbey";
			word = "Empath Abbey";
			exact_match = 0x01;
			found_where = 0x01;
		}
		if (word == "alchemist") {
			area_key = "alchemist";
			found_where = 0x01;
		}
		if (word == "animal") {
			area_key = "animaltrainer";
			word = "animal trainer";
			found_where = 0x01;
		}
		if ((word == "armorer") || (word == "armourer")) {
			area_key = "armorer";
			found_where = 0x01;
		}
		if ((word == "artisans") || (word == "artisan")) {
			area_key = "artisansguild";
			word = "artisans guild";
			exact_match = 0x01;
			if (word == "artisans") {
				is_singular = 0x00;
			}
			found_where = 0x01;
		}
		if ((word == "baker") || (word == "bakery")) {
			area_key = "baker";
			if (word == "bakery") {
				is_singular = 0x00;
			}
			found_where = 0x01;
		}
		if (word == "bank") {
			area_key = "bank";
			exact_match = 0x01;
			found_where = 0x01;
		}
		if ((word == "bard") || (word == "bards")) {
			area_key = "bard";
			if (word == "bards") {
				is_singular = 0x00;
			}
			found_where = 0x01;
		}
		if ((word == "bath") || (word == "baths")) {
			area_key = "bath";
			if (word == "baths") {
				is_singular = 0x00;
			}
			found_where = 0x01;
		}
		if (word == "beekeeper") {
			area_key = "beekeeper";
			found_where = 0x01;
		}
		if ((word == "smith") || (word == "blacksmith")) {
			area_key = "blacksmith";
			found_where = 0x01;
			is_singular = 0x00;
		}
		if (word == "blackthorn") {
			area_key = "blackthornkeep";
			word == "Blackthorn's keep";
			exact_match = 0x01;
			found_where = 0x01;
		}
		if ((word == "bowyer") || (word == "fletcher")) {
			area_key = "bowyer";
			found_where = 0x01;
		}
		if (word == "butcher") {
			area_key = "butcher";
			found_where = 0x01;
		}
		if (word == "carpenter") {
			area_key = "carpenter";
			found_where = 0x01;
		}
		if (word == "casino") {
			area_key = "casino";
			found_where = 0x01;
			is_singular = 0x00;
		}
		if (word == "cemetery") {
			area_key = "cemetery";
			is_singular = 0x00;
			found_where = 0x01;
		}
		if (word == "clothier") {
			area_key = "clothier";
			found_where = 0x01;
		}
		if (word == "cobbler") {
			area_key = "cobbler";
			found_where = 0x01;
		}
		if (word == "court") {
			area_key = "court";
			found_where = 0x01;
			exact_match = 0x01;
		}
		if (word == "customs") {
			area_key == "customs";
			found_where = 0x01;
			is_singular = 0x00;
		}
		if ((word == "docks") || (word == "dock")) {
			area_key = "docks";
			found_where = 0x01;
			if (word == "docks") {
				is_singular = 0x00;
			}
			exact_match = 0x01;
		}
		if ((word == "duel") || (word == "pit")) {
			area_key = "duelpit";
			word == "dueling pit";
			found_where = 0x01;
		}
		if (word == "farm") {
			area_key = "farm";
			exact_match = 0x01;
			found_where = 0x01;
		}
		if (word == "fish") {
			area_key = "fishery";
			found_where = 0x01;
		}
		if (word == "glassblower") {
			area_key = "glassblower";
			found_where = 0x01;
		}
		if ((word == "gypsy") || (word == "gypsies")) {
			area_key = "gypsy";
			if (word == "gypsies") {
				is_singular = 0x00;
			}
			exact_match = 0x01;
			found_where = 0x01;
		}
		if (word == "healer") {
			area_key = "healer";
			found_where = 0x01;
		}
		if (word == "herbalist") {
			area_key = "herbalist";
			found_where = 0x01;
		}
		if ((word == "inn") || (word == "hostel")) {
			area_key = "inn";
			exact_match = 0x01;
			found_where = 0x01;
			is_singular = 0x00;
		}
		if (word == "jail") {
			area_key = "jail";
			found_where = 0x01;
		}
		if (word == "jeweler") {
			area_key = "jeweler";
			found_where = 0x01;
		}
		if (word == "castle") {
			area_key = "lbcastle";
			exact_match = 0x01;
			is_singular = 0x00;
			found_where = 0x01;
		}
		if (word == "library") {
			area_key = "library";
			found_where = 0x01;
			is_singular = 0x00;
		}
		if (word == "lighthouse") {
			area_key = "lighthouse";
			exact_match = 0x01;
			is_singular = 0x00;
			found_where = 0x01;
		}
		if ((word == "magic") || (word == "mage")) {
			area_key = "magic";
			found_where = 0x01;
			word = "mage";
		}
		if (word == "merchant") {
			area_key = "merchant";
			found_where = 0x01;
		}
		if (word == "mill") {
			area_key = "mill";
			found_where = 0x01;
			is_singular = 0x00;
		}
		if (word == "observatory") {
			area_key = "observatory";
			is_singular = 0x00;
			exact_match = 0x01;
			found_where = 0x01;
		}
		if (word == "painter") {
			area_key = "painter";
			found_where = 0x01;
		}
		if (word == "paladin") {
			area_key = "paladin";
			exact_match = 0x01;
			found_where = 0x01;
		}
		if (word == "provisioner") {
			area_key = "provisioner";
			found_where = 0x01;
		}
		if (word == "shipwright") {
			area_key = "shipwright";
			exact_match = 0x01;
			found_where = 0x01;
		}
		if ((word == "stable") || (word == "stables")) {
			area_key = "stable";
			if (word == "stables") {
				is_singular = 0x00;
			}
			found_where = 0x01;
		}
		if (word == "tanner") {
			area_key = "tanner";
			found_where = 0x01;
		}
		if ((word == "tavern") || ((word == "pub") || (word == "bar"))) {
			area_key = "tavern";
			found_where = 0x01;
		}
		if (word == "temple") {
			area_key = "temple";
			found_where = 0x01;
			is_singular = 0x00;
		}
		if (word == "theater") {
			area_key = "theater";
			found_where = 0x01;
			is_singular = 0x00;
		}
		if (word == "tinker") {
			area_key = "tinker";
			found_where = 0x01;
		}
		if ((word == "vet") || (word == "veterinarian")) {
			area_key = "vet";
			found_where = 0x01;
		}
		if ((word == "weapons") || (word == "weaponeer")) {
			area_key = "weaponry";
			found_where = 0x01;
			if (word == "weapons") {
				is_singular = 0x00;
			}
		}
		if (word == "trainer") {
			area_key = "weapontrainer";
			found_where = 0x01;
		}
		if (word == "woodworker") {
			area_key = "woodworker";
			exact_match = 0x01;
			found_where = 0x01;
		}
		if (word == "guild") {
			string first_word;
			string guild_name;
			exact_match = 0x01;
			for (int j = 0x00; j < numInList(args); j++) {
				first_word = args[j];
				if (first_word == "bard") {
					guild_name = "bardic guild";
					area_key = "bardguild";
					found_where = 0x01;
				}
				if ((first_word == "fighter") || (first_word == "warrior")) {
					guild_name = "warrior's guild";
					area_key = "fighterguild";
					found_where = 0x01;
				}
				if (first_word == "healer") {
					guild_name = "healer's guild";
					area_key = "healer";
					found_where = 0x01;
				}
				if (first_word == "merchant") {
					guild_name = "merchant's guild";
					area_key = "merchantguild";
					found_where = 0x01;
				}
				if (first_word == "miner") {
					guild_name = "miner's guild";
					area_key = "minerguild";
					found_where = 0x01;
				}
				if (first_word == "ranger") {
					guild_name = "ranger's guild";
					area_key = "rangerguild";
					found_where = 0x01;
				}
				if (first_word == "tailor") {
					guild_name = "tailor's guild";
					area_key = "tailorguild";
					found_where = 0x01;
				}
				if (first_word == "tinker") {
					guild_name = "tinker's guild";
					area_key = "tinkerguild";
					found_where = 0x01;
				}
			}
		}
	}
	if (!found_where) {
		if (0x00) {
			bark(this, "Asked direction to nowhere I recognize.");
		}
		return(0x01);
	}
	string area_name;
	loc area_loc;
	loc my_loc = getLocation(this);
	found_where = findClosestArea(area_name, area_loc, area_key, my_loc, exact_match);
	if (area_name == "") {
		if (guild_name == "") {
			if (is_singular == 0x00) {
				area_name = word + "s";
			} else {
				area_name = word;
			}
		} else {
			area_name = guild_name;
		}
	}
	split(args, area_name);
	first_word = args[0x00];
	if (first_word == "the") {
		word = "";
	} else {
		word = "the ";
	}
	string direction_msg = "Thou seekest " + word + area_name + "?";
	bark(this, direction_msg);
	start_conversation_pause(this);
	if (!found_where) {
		bark(this, "I know not where to find that.");
		return(0x00);
	}
	string direction = getDirection(my_loc, area_loc);
	string distance = getDistance(my_loc, area_loc);
	direction_msg = "'Tis " + distance + " " + direction + " from here.";
	if (distance == "right here") {
		direction_msg = "But 'tis " + distance + "! Look thee " + direction + ".";
	}
	bark(this, direction_msg);
	return(0x00);
}

trigger convofunc("GetNeed") {
	string Q5N7;
	if (hasObjVar(this, "CurrentNeedString")) {
		if (0x00) {
			bark(this, "I had just stored my need.");
		}
		Q5N7 = getObjVar(this, "CurrentNeedString");
		removeObjVar(this, "CurrentNeedString");
		setConvoRet(Q5N7);
		return(0x00);
	}
	list Q4Q6;
	list Q4HN;
	list Q5XL;
	int Q4Q1;
	Q4Q1 = getResourcesOnObj(this, 0x00, Q4Q6);
	if (Q4Q1) {
		copyList(Q4Q6, Q5XL);
	}
	Q4Q1 = getResourcesOnObj(this, 0x02, Q4HN);
	string Q60N;
	if (Q4Q1) {
		if (numInList(Q5XL) > 0x00) {
			for (int i = 0x00; i < numInList(Q4HN); i++) {
				Q60N = Q4HN[i];
				appendToList(Q5XL, Q60N);
			}
		}
	}
	if (numInList(Q5XL) < 0x01) {
		setConvoRet("food");
		return(0x00);
	}
	int Q60R;
	Q60R = (random(0x01, numInList(Q5XL)));
	Q60R--;
	Q60N = Q5XL[Q60R];
	int bar = getResource(Q4Q1, this, Q60N, 0x00, 0x00);
	if (bar) {
		Q60N = getResourceName(Q60N, 0x00);
	} else {
		Q60N = getResourceName(Q60N, 0x02);
	}
	setConvoRet(Q60N);
	return(0x00);
}

trigger convofunc("Leave") {
	int Q602 = getDirectionInternal(getLocation(talker), getLocation(this));
	faceHere(this, Q602);
	removeObjVar(this, "lastSpokeTo");
	setConvoRet("");
	if (hasObjVar(this, "myBoss")) {
		list Q59Q;
		getObjListVar(Q59Q, this, "myBoss");
		if (!isInList(Q59Q, talker)) {
			stopFollowing(this);
		}
	}
	return(0x00);
}

trigger convofunc("Attack") {
	walkTo(this, getLocation(talker), 0x09);
	attack(this, talker);
	setConvoRet("");
	return(0x00);
}

trigger convofunc("getHint") {
	setConvoRet(generate_rumor_message(this, talker));
	return(0x00);
}

function int handle_shopkeeper_speech(obj this, obj speaker, string arg) {
	if (!isShopkeeper(this)) {
		return(0x01);
	}
	loc my_loc = getLocation(this);
	loc there = getLocation(speaker);
	if (getDistanceInTiles(my_loc, there) > 0x03) {
		return(0x01);
	}
	list words;
	string word;
	string arg_word;
	string sell_word;
	int i;
	int i;
	int j;
	int has_buy_keyword;
	int has_sell_keyword;
	has_buy_keyword = 0x00;
	has_sell_keyword = 0x00;
	split(words, arg);
	if (hasShopKeyword(words)) {
		has_buy_keyword = 0x01;
	}
	if (isInList(words, "sell")) {
		if (0x01) {
			has_sell_keyword = 0x01;
		}
	}
	if ((!has_buy_keyword) && (!has_sell_keyword)) {
		return(0x01);
	}
	if (!getCompileFlag(0x01)) {
		if (getNotoriety(speaker) < (0x00 - 0x5A)) {
			bark(this, "I shall not treat with scum like thee!");
			return(0x00);
		}
	} else {
		if (isMurderer(speaker)) {
			bark(this, "I shall not treat with scum like thee!");
			return(0x00);
		}
		if (getKarmaLevel(speaker) < (0x00 - 0x04)) {
			bark(this, "I shall not treat with scum like thee!");
			return(0x00);
		}
	}
	has_buy_keyword = 0x00;
	if (hasObjVar(this, "myJobLocation")) {
		loc myJobLocation = getObjVar(this, "myJobLocation");
		if (hasObjVar(this, "myHomeShop")) {
			string myHomeShop = getObjVar(this, "myHomeShop");
			scoreToSpace(myHomeShop);
			list home_shop_words;
			split(home_shop_words, myHomeShop);
			myHomeShop = home_shop_words[0x00];
			if (0x00) {
				bark(this, myHomeShop);
			}
			string current_area = "";
			list current_area_words;
			if (getSmallestArea(current_area, getLocation(this))) {
				scoreToSpace(current_area);
				split(current_area_words, current_area);
				current_area = current_area_words[0x00];
				if (0x00) {
					bark(this, current_area);
				}
			}
			if (current_area == myHomeShop) {
				has_buy_keyword = 0x01;
			}
		}
		if (hasObjVar(this, "NoRegion")) {
			has_buy_keyword = 0x01;
		}
		if (!has_buy_keyword) {
			bark(this, "I am sorry, I do not have my wares here with me. Let us go back to my shop.");
			if (hasObjVar(this, "myJobLocation")) {
				loc job_loc = getObjVar(this, "myJobLocation");
				walkTo(this, job_loc, 0x06);
			}
			return(0x00);
		}
	} else {
		bark(this, "Alas, I have no shop! I cannot do business with thee.");
		start_conversation_pause(this);
		return(0x00);
	}
	int guildMember = 0xFF;
	int my_guild = 0xFE;
	if (hasObjVar(this, "guildMember")) {
		my_guild = getObjVar(this, "guildMember");
	}
	if (hasObjVar(speaker, "guildMember")) {
		guildMember = getObjVar(speaker, "guildMember");
	}
	if (my_guild == guildMember) {
		bark(this, "As thou'rt of my same guild, I shall discount my wares to thee.");
		start_conversation_pause(this);
	}
	if (has_sell_keyword) {
		shopKeeperOpenBuying(this, speaker);
	} else {
		shopKeeperOpenBusiness(this, speaker);
	}
	setObjVar(this, "wasAskedBuy", 0x01);
	start_conversation_pause(this);
	return(0x00);
}

trigger sawdeath {
	if (attacker == NULL()) {
		return(0x00);
	}
	if ((!isHuman(victim)) || (!isHuman(attacker)) || (isGuard(attacker))) {
		return(0x00);
	}
	if (!canSeeObj(this, attacker)) {
		return(0x00);
	}
	if (!canSeeObj(this, victim)) {
		return(0x00);
	}
	list Q59E;
	if (hasObjVar(this, "myMurderWitnessList")) {
		getObjListVar(Q59E, this, "myMurderWitnessList");
	}
	list Q5OE = attacker, victim;
	appendToList(Q59E, Q5OE);
	if (numInList(Q59E) > 0x0A) {
		removeItem(Q59E, 0x00);
	}
	setObjVar(this, "myMurderWitnessList", Q59E);
	return(0x00);
}

function int check_murder_witness(string Q46R) {
	int i;
	list witness_list;
	int found = 0x00;
	if (!hasObjVar(this, "myMurderWitnessList")) {
		debugMessage("No murder list.");
		return(0x00);
	}
	getObjListVar(witness_list, this, "myMurderWitnessList");
	list entry;
	string msg;
	for (i = 0x00; i < numInList(witness_list); i++) {
		copyList(entry, witness_list[i]);
		if (name == getName(entry[0x00])) {
			msg = getName(entry[0x00]) + " is a bloody murderer! I saw " + getHimHer(entry[0x00]) + " kill " + getName(entry[0x01]) + " with my own eyes!";
			found = 0x01;
			break;
		}
		if (name == getName(entry[0x01])) {
			msg = getName(entry[0x01]) + " was brutally slain by " + getName(entry[0x00]) + "!" + " I saw it with my own eyes!";
			found = 0x01;
			break;
		}
	}
	if (found) {
		start_conversation_pause(this);
		obj attacker = entry[0x00];
		string loc_desc = getHeShe(attacker) + " is " + getDirection(getLocation(this), getLocation(attacker)) + ".";
		bark(this, loc_desc);
		if (getDirection(getLocation(this), getLocation(attacker)) != "right here") {
			loc_desc = "It is " + getDistance(getLocation(this), getLocation(attacker)) + " from here.";
			if (getDistance(getLocation(this), getLocation(attacker)) == "right here") {
				loc_desc = "Just turn around and look.";
			}
			bark(this, loc_desc);
			return(0x01);
		}
	}
	return(0x00);
}

trigger give {
	if (isGuard(this)) {
		bark(this, "Art thou trying to bribe me?");
		return(0x00);
	}
	if (mobileWillBuy(this, givenobj)) {
		if (!0x01) {
			bark(this, "I might be interested in buying this of thee.");
			intRet(0x00);
			return(0x01);
		}
	}
	if (hasObjVar(this, "trainerSkillToTeach")) {
		if (0x00) {
			bark(this, "I am teaching!");
		}
		if (hasObjVar(giver, "trainingSkillToLearn")) {
			if (0x00) {
				bark(this, "And the asker is learning.");
			}
			int Q5TI = getObjVar(this, "trainerSkillToTeach");
			int Q5U5 = getObjVar(giver, "trainingSkillToLearn");
			removeObjVar(this, "trainerSkillToTeach");
			removeObjVar(giver, "trainingSkillToLearn");
			if (Q5TI == Q5U5) {
				if (0x00) {
					bark(this, "And we agree on what to learn.");
				}
				int Q463;
				int Q51L = getResource(Q463, givenobj, "gold", 0x03, 0x02);
				if (0x00) {
					string Q50R = Q463;
					bark(this, Q50R);
					if (!Q51L) {
						bark(this, "Failed to get gold resource on item.");
					}
				}
				if (!Q51L) {
					bark(this, "I require gold in payment!");
					return(0x00);
				}
				if (Q463 < 0x0A) {
					bark(this, "'Tis but a pittance! I require 10 gold at a minimum.");
					return(0x00);
				}
				if (Q463 > 0x00) {
					if (0x00) {
						bark(this, "And I was paid.");
					}
					int Q55U = (getSkillLevelNoStat(this, Q5TI) / 0x03) - getSkillLevelNoStat(giver, Q5TI);
					if (Q463 > Q55U) {
						if (0x00) {
							bark(this, "Overpaid, even.");
						}
						Q463 = Q55U;
					}
					addSkillLevel(giver, Q5TI, Q463);
					bark(this, "Let me show thee something of how this is done.");
					start_conversation_pause(this);
					if ((isShopkeeper(this)) && (getObjType(givenobj) == 0x0EED)) {
						int Q5B1 = depositIntoBank(this, givenobj, Q463);
					} else {
						deleteObject(givenobj);
					}
					systemMessage(giver, "Your skill level increases.");
					intRet(0x01);
					return(0x00);
				}
			}
		}
	}
	list Q50W;
	int Q45Y;
	int i;
	int Q518;
	int Q4Q1;
	int Q4QI;
	list Q68E;
	list Q68F;
	list Q68L;
	string Q605;
	string Q616;
	string Q60A;
	string Q612;
	string Q60X;
	int Q4Z4;
	Q60X = getName(givenobj);
	if (getResourcesOnObj(givenobj, 0x03, Q50W)) {
		if (getResourcesOnObj(this, 0x00, Q68E)) {
			for (i = 0x00; i < numInList(Q68E); i++) {
				for (Q518 = 0x00; Q518 < numInList(Q50W); Q518++) {
					Q605 = Q68E[i];
					Q612 = Q50W[Q518];
					if (Q605 == Q612) {
						Q4Z4 = 0x01;
						Q4QI = 0x01;
						if (0x00) {
							bark(this, "Found a food match.");
						}
						Q60X = getResourceName(Q605, 0x00);
					}
				}
			}
		}
		if (getResourcesOnObj(this, 0x02, Q68F)) {
			for (i = 0x00; i < numInList(Q68F); i++) {
				for (Q518 = 0x00; Q518 < numInList(Q50W); Q518++) {
					Q616 = Q68F[i];
					Q612 = Q50W[Q518];
					if (Q616 == Q612) {
						setDesireLevel(this, 0x64);
						if (0x00) {
							bark(this, "Found a desire match.");
						}
						Q4QI = 0x01;
						Q60X = getResourceName(Q616, 0x02);
					}
				}
			}
		}
		string Q58D;
		Q58D = "Thou art giving me " + Q60X + "?";
		bark(this, Q58D);
		start_conversation_pause(this);
		obj Q60Y;
		int Q5ZP;
		int Q4NA;
		if (Q4QI) {
			int c = getValue(givenobj);
			if (!getCompileFlag(0x01)) {
				if (getNotorietyLevel(giver) <= 0x01) {
					addNotoriety(giver, 0x01);
				}
			} else {
				if (c > 0x03E8) {
					c = 0x03E8;
				}
				changeFame(giver, c);
				if (getKarmaLevel(this) < 0x00) {
					changeKarma(giver, (0x00 - c));
				} else {
					changeKarma(giver, c);
				}
			}
			if (getObjType(givenobj) == 0x0EED) {
				string Q44P;
				Q4NA = getResource(Q5ZP, givenobj, "gold", 0x03, 0x02);
				if (Q5ZP > 0xFA) {
					Q44P = "'Tis a noble gift.";
				} else {
					Q44P = "Money is always welcome.";
				}
				bark(this, Q44P);
			}
			start_conversation_pause(this);
			if (0x00) {
				bark(this, "Accepting item.");
			}
			if (isShopkeeper(this)) {
				if (getObjType(givenobj) == 0x0EED) {
					Q4NA = getResource(Q5ZP, givenobj, "gold", 0x03, 0x02);
					Q4NA = depositIntoBank(this, givenobj, Q5ZP);
					intRet(0x01);
					return(0x01);
				} else {
					Q4Q1 = putObjContainer(givenobj, this);
					if (!Q4Q1) {
						Q4Q1 = teleport(givenobj, getLocation(this));
						bark(this, "Oops, I dropped it.");
					}
				}
			} else {
				Q4Q1 = putObjContainer(givenobj, this);
				if (!Q4Q1) {
					Q4Q1 = teleport(givenobj, getLocation(this));
					bark(this, "Oops, I dropped it.");
				}
			}
			if (Q4Z4) {
				bark(this, "This tasteth good.");
				list Q5TW = 0x3C, 0x3B, 0x3A;
				sfx(getLocation(this), Q5TW[random(0x00, 0x02)], 0x00);
			}
			deleteObject(givenobj);
			list Q4XZ;
			obj Q4CW;
			obj Q4W2;
			int Q4W3 = 0x00;
			list Q67C;
			list Q5ZY;
			Q60Y = NULL();
			if (Q60Y == NULL()) {
				if (hasObjVar(this, "ScavengeLastItemGotten")) {
					obj Q60E = getObjVar(this, "ScavengeLastItemGotten");
					if (hasObj(this, Q60E)) {
						Q60Y = Q60E;
					}
				}
			}
			if (Q60Y == NULL()) {
				i = getValue(givenobj);
				if (getObjType(givenobj) == 0x0EED) {
					i = 0x00;
				}
				if (getObjType(givenobj) == 0x0EEE) {
					i = 0x00;
				}
				if (getObjType(givenobj) == 0x0EEF) {
					i = 0x00;
				}
				if (i) {
					Q60Y = transferGenericToContainer(this, this, 0x0EED, i);
					if (Q60Y != NULL()) {
						sfx(getLocation(giver), 0x35, 0x00);
					}
				}
			}
			update_fame_memory(this, giver, 0x32);
			if (hasObjVar(this, "myBoss")) {
				list Q59Q;
				getObjListVar(Q59Q, this, "myBoss");
				if (!isInList(Q59Q, giver)) {
					stopFollowing(this);
				}
			}
			setDesireLevel(this, 0xC8);
			if (Q60Y == NULL()) {
				bark(this, "I thank thee.");
				bark(this, generate_rumor_message(this, giver));
				intRet(0x01);
				return(0x00);
			}
			replyTo(this, giver, "@InternalAcceptItem");
			Q58D = "Please accept ";
			i = getObjType(Q60Y);
			Q58D = Q58D + getArticle(i);
			Q58D = Q58D + " ";
			Q58D = Q58D + getName(Q60Y);
			Q58D = Q58D + ".";
			if (giveItem(giver, Q60Y) == NULL()) {
				i = teleport(Q60Y, getLocation(giver));
			}
			bark(this, Q58D);
			intRet(0x01);
			return(0x00);
		}
	}
	setObjVar(this, "theItemGiven", Q60X);
	if (0x00) {
		bark(this, "Refusing item.");
	}
	bark(this, "I am not interested in this.");
	replyTo(this, giver, "@InternalRefuseItem");
	if (!canHold(giver, givenobj)) {
		bark(this, "Thy hands are full, so here 'tis, on the ground.");
		i = teleport(givenobj, getLocation(giver));
		start_conversation_pause(this);
		return(0x00);
	}
	if (giveItem(giver, givenobj) == NULL()) {
		bark(this, "Thy hands are full, so here 'tis, on the ground.");
		i = teleport(givenobj, getLocation(giver));
	}
	start_conversation_pause(this);
	return(0x00);
}

trigger convofunc("GetItem") {
	string theItemGiven;
	if (hasObjVar(this, "theItemGiven")) {
		theItemGiven = getObjVar(this, "theItemGiven");
		removeObjVar(this, "theItemGiven");
	} else {
		theItemGiven = "item";
	}
	setConvoRet(theItemGiven);
	return(0x00);
}

trigger gotattacked {
	update_fame_memory(this, attacker, 0x4B);
	return(0x01);
}

function void bark_random_message(list Q4OL) {
	string x = message_list[random(0x00, numInList(message_list) - 0x01)];
	bark(this, x);
	return();
}

trigger 0x64 death {
	list Q4GU = "I shall be avenged!", "NOOooo!", "I... I...", "No, I don't want to die...", "Argh! I am slain!", "Must stay... on feet...", "Oooh, that doth hurt...", "Am I dying?";
	if (isShopkeeper(this)) {
		Q4GU = "Whatever shall my family do without me?", "I hope the guards catch thee, scum!", "Ooh... that doth hurt.", "Must I die?", "Curse thee!", "I shall be avenged...", "I shall haunt thee for this deed!", "I spit on thee...";
	}
	bark_random_message(Q4GU);
	return(0x01);
}

trigger 0x64 killedtarget {
	list Q58D = "Ha! I knew that I could do it!", "Thou shouldst not have messed with me!", "Die, pathetic fool!", "Thou deservest to die!", "There, that taketh care of thee.", "So perish those who challenge me!", "Thou shouldst not have fought me.", "May thy soul rest in peace.", "May thy shade wander the wilderness forever!", "Have done with thee!";
	bark_random_message(Q58D);
	return(0x01);
}

trigger 0x64 washit {
	list Q58D;
	if (damamt < 0x01) {
		Q58D = "Ha! Thou art inept!", "Thou didst miss, fool!", "Thy aim is bad...", "Surely thou canst do better than that blow!", "Thou dost hit only air!", "Thou art no match for me!";
		bark_random_message(Q58D);
		return(0x01);
	}
	if (damamt < 0x05) {
		Q58D = "Ouch! Thou didst scratch me!", "Barely a flesh wound. Canst thou not do better?", "Pfft, thou fightest badly.", "Surely thou canst hit harder than that!", "A bare touch... Thou dost not wield thy weapon well!";
	} else {
		Q58D = "Ouch! A touch indeed!", "'Twill take more than that to kill me!", "Ow, thou didst get past my defenses!", "Away with thee, scum!", "Oof! That didst hurt!", "Aaah! I do bleed badly...", "A good blow on thy part... but not enough!";
	}
	bark_random_message(Q58D);
	return(0x01);
}
