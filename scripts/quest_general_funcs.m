inherits human_funcs;

forward int is_valid_quest_target(obj , obj );

forward void face_and_engage_target(obj , obj );

forward string build_quest_greeting(obj );

forward string build_quest_reward_message(obj );

forward void disable_npc_and_schedule_death(obj );

forward string Q4CO(obj , list );

forward string get_refusal_response_for_reward(obj , list );

forward string Q4CI(obj , list );

forward string get_quest_item_holder_location_response(obj , list );

forward string Q4BJ(obj , list );

forward void Q4MC(obj , obj , int );

forward string build_murder_justification_text();

function int is_valid_quest_target(obj this, obj target) {
	if (!isPlayer(target)) {
		return(0x00);
	}
	if (isDead(target)) {
		return(0x00);
	}
	if (!canSeeObj(this, target)) {
		return(0x00);
	}
	return(0x01);
}

function void face_and_engage_target(obj this, obj target) {
	faceHere(this, getDirectionInternal(getLocation(this), getLocation(target)));
	string current_item_in_contents = getName(target) + "!";
	bark(this, current_item_in_contents);
	setObjVar(this, "questTarget", target);
	walkTo(this, interpose(getLocation(this), getLocation(target)), 0x13);
	return();
}

trigger pathfound(0x13) {
	if (!hasObjVar(this, "questTarget")) {
		return(0x01);
	}
	obj target = getObjVar(this, "questTarget");
	faceHere(this, getDirectionInternal(getLocation(this), getLocation(target)));
	string Q58D = getObjVar(this, "questIntroMessage");
	bark(this, Q58D);
	removeObjVar(this, "questTarget");
	disable_npc_and_schedule_death(this);
	return(0x01);
}

function string build_quest_greeting(obj target) {
	list greeting_phrases = "Thou dost look like a likely sort. ", "Thou hast the look of an adventurer to thee. ", "I am in need of aid, and thou hast the look of an adventurer. ", "Mightest thou be able to help me? ", "Mightest thou be able to aid me? ", "Mightest thou be able to assist me? ", "I am in need of assistance! ", "I am in need of aid! ", "I am in need of help! ", "Dost thou suppose thou canst help me? ", "Dost thou suppose thou canst assist me? ", "Dost thou suppose thou canst aid me? ", "Couldst thou help me? ", "Couldst thou aid me? ", "Couldst thou assist me? ", "Thou seemst to be one who relishes a difficult task... ", "Surely thou wilt help me! ", "Surely thou wilt aid me! ", "Surely thou wilt assist me!", "Hmm, if thou hast a moment... ", "Couldst thou spare some of thy time? ", "If thou couldst find the time... ";
	string current_item_in_contents = greeting_phrases[random(0x00, (numInList(greeting_phrases) - 0x01))];
	if ((getNotoriety(target) > 0x64) || (getNotoriety(target) < (0x00 - 0x64))) {
		greeting_phrases = "I have heard of thy deeds. ", "Thy name precedes thee. ", "I have heard of thee. ", "I have heard of thy deeds. ", "I recognized thy face, for oft thou art mentioned by folk. ", "I recognized thee from descriptions and tales of thy doings. ", "Thou'rt the sort of powerful person who can best help me. ", "Thou'rt well-known as the sort of person who can help me. ", "Thy deeds make thee the best to be able to aid me. ", "I hope that my poor problem is not beneath thee. ", "My small problem may be beneath thy notice, but... ", "Given thy prowess, I am sure that thou canst solve my problem. ", "Given what thou hast accomplished, I am sure that thou canst help me. ";
		string fame_greeting = greeting_phrases[random(0x00, numInList(greeting_phrases) - 0x01)];
		current_item_in_contents = current_item_in_contents + fame_greeting;
	}
	return(current_item_in_contents);
}

function string build_quest_reward_message(obj this) {
	string threat_message;
	list reward_phrases;
	obj reward;
	reward = getObjVar(this, "questReward");
	if (reward == NULL()) {
		reward_phrases = "Alas, I have naught to offer thee in payment save rumors.", "Sadly, all I can offer thee in return is rumors.", "Rumors and news are all I can offer in payment.", "I have no reward to give thee, though.", "I have nothing to offer thee as a reward save rumors.", "I wish that I had aught to entice thee with, but all I can offer is rumors.", "Sadly, rumors and news are all I have to give thee in return.";
		threat_message = reward_phrases[random(0x00, numInList(reward_phrases) - 0x01)];
		return(threat_message);
	}
	reward_phrases = "I can pay thee.", "I can reward thee.", "I have some small payment to offer.", "I have some small reward to give.", "I can give thee a reward.", "I can give thee some payment.", "I can offer thee a small reward.", "I can offer thee some small payment.";
	threat_message = reward_phrases[random(0x00, numInList(reward_phrases) - 0x01)];
	reward_phrases = " As reward, I have ", " I can give thee ", " I would give thee ", " I could give thee ", " I might give thee ", " As reward, mayhap I have ", " Mayhap I can give thee ", " Mayhap I would give thee ", " Mayhap I could give thee ";
	threat_message = reward_phrases[random(0x00, numInList(reward_phrases) - 0x01)];
	threat_message = threat_message + getName(reward) + ".";
	return(threat_message);
}

function void disable_npc_and_schedule_death(obj this) {
	disableBehaviors(this);
	callBack(this, 0x2D, 0x38);
	return();
}

trigger callback(0x38) {
	disableBehaviors(this);
	int myLoyalty = 0x00;
	if (hasObjVar(this, "myLoyalty")) {
		myLoyalty = getObjVar(this, "myLoyalty");
	}
	if (myLoyalty < 0x01) {
		enableBehaviors(this);
		if (hasObjVar(this, "lastSpokeTo")) {
			obj Q54G = getObjVar(this, "lastSpokeTo");
			removeObjVar(this, "lastSpokeTo");
			if (hasObjVar(this, "wasAskedBuy")) {
				removeObjVar(this, "wasAskedBuy");
				return(0x00);
			}
			list Q5YQ;
			getTargets(Q5YQ, this);
			if (numInList(Q5YQ) > 0x00) {
				return(0x00);
			}
		}
	}
	return(0x00);
}

function string Q4CO(obj this, list args) {
	string Q58D;
	int Q4QI;
	string name;
	list Q4CV = "payment", "reward", "pay", "give";
	int i;
	if (!hasObjVar(this, "questReward")) {
		return(Q58D);
	}
	Q4QI = 0x00;
	for (i = 0x00; i < numInList(Q4CV); i++) {
		name = Q4CV[i];
		if (isInList(args, name)) {
			Q4QI = 0x01;
		}
	}
	if (Q4QI) {
		Q58D = build_quest_reward_message(this) + " ";
	}
	return(Q58D);
}

function string get_refusal_response_for_reward(obj this, list args) {
	obj reward;
	string name;
	list reward_name_words;
	int unused_variable = 0x00;
	list refusal_phrases;
	int i;
	string current_item_in_contents;
	if (!hasObjVar(this, "questReward")) {
		return(current_item_in_contents);
	}
	reward = getObjVar(this, "questReward");
	name = getName(reward);
	split(reward_name_words, name);
	for (i = 0x00; i < numInList(reward_name_words); i++) {
		name = reward_name_words[i];
		if (isInList(args, name)) {
			unused_variable = 0x01;
		}
	}
	if (unused_variable) {
		refusal_phrases = "Ah! I shan't give thee ", "Thou canst not have the ", "I will not simply give thee the ", "I shan't just give thee the ", "What? Nay, I will not just give thee ", "Ah! I will not simply hand thee ";
		current_item_in_contents = refusal_phrases[random(0x00, numInList(refusal_phrases) - 0x01)];
		current_item_in_contents = current_item_in_contents + getName(reward) + " lest thou dost as I ask." + " ";
		string fetch_reason_text = getObjVar(this, "questFetchReason");
		int required_item_type = getObjVar(this, "questFetchObjType");
		current_item_in_contents = current_item_in_contents + fetch_reason_text + getNameByType(required_item_type) + ". ";
		if (hasObjVar(this, "questItemHolder")) {
			obj hint_subject_object = getObjVar(this, "questItemHolder");
			if (hint_subject_object != NULL()) {
				current_item_in_contents = current_item_in_contents + getName(hint_subject_object) + " hath one, I hear. ";
			}
		}
	}
	return(current_item_in_contents);
}

function string Q4CI(obj this, list args) {
	int Q65M;
	int Q4QI = 0x00;
	string name;
	list Q5B5;
	int i;
	obj Q4WD;
	string Q58D;
	if (!hasObjVar(this, "questFetchObjType")) {
		return(Q58D);
	}
	Q65M = getObjVar(this, "questFetchObjType");
	Q4QI = 0x00;
	name = getNameByType(Q65M);
	split(Q5B5, name);
	for (i = 0x00; i < numInList(Q5B5); i++) {
		name = Q5B5[i];
		if (isInList(args, name)) {
			Q4QI = 0x01;
		}
	}
	if (Q4QI) {
		name = getObjVar(this, "questFetchReason");
		if (hasObjVar(this, "questItemHolder")) {
			Q4WD = getObjVar(this, "questItemHolder");
			name = getName(Q4WD);
			Q58D = getNameByType(Q65M) + "s? Hast thou spoken to " + name + "? " + build_quest_reward_message(this);
		} else {
			Q58D = getNameByType(Q65M) + "s? " + name + "one. " + build_quest_reward_message(this);
		}
		toUpper(Q58D, 0x00, 0x01);
		Q58D = Q58D + " ";
	}
	return(Q58D);
}

function string get_quest_item_holder_location_response(obj this, list args) {
	string current_item_in_contents;
	obj hint_subject_object;
	int item_type_id;
	string name;
	if (!hasObjVar(this, "questItemHolder")) {
		return(current_item_in_contents);
	}
	if (!hasObjVar(this, "questFetchObjType")) {
		return(current_item_in_contents);
	}
	hint_subject_object = getObjVar(this, "questItemHolder");
	item_type_id = getObjVar(this, "questFetchObjType");
	name = getName(hint_subject_object);
	if (isInList(args, name)) {
		current_item_in_contents = "Yes, " + getName(hint_subject_object) + " hath my " + getNameByType(item_type_id) + " and " + getHeShe(hint_subject_object) + " is " + getDirection(getLocation(this), getLocation(hint_subject_object)) + ".";
		toUpper(current_item_in_contents, 0x00, 0x01);
		if (getDistance(getLocation(this), getLocation(hint_subject_object)) == "right here") {
			current_item_in_contents = current_item_in_contents + " Just turn around and look.";
		} else {
			if (getDistance(getLocation(this), getLocation(hint_subject_object)) == "a long journey") {
				current_item_in_contents = current_item_in_contents + " Just turn around and look.";
			} else {
				current_item_in_contents = current_item_in_contents + getHeShe(hint_subject_object) + " is " + getDistance(getLocation(this), getLocation(hint_subject_object)) + " from here.";
				toUpper(current_item_in_contents, 0x00, 0x01);
			}
		}
	}
	return(current_item_in_contents);
}

function string Q4CF(obj this, list args) {
	string Q58D;
	if (!hasObjVar(this, "questMurderVictim")) {
		return(Q58D);
	}
	if (!hasObjVar(this, "questMurderReason")) {
		return(Q58D);
	}
	obj victim = getObjVar(this, "questMurderVictim");
	if (!isInList(args, getName(victim))) {
		return(Q58D);
	}
	Q58D = getName(victim) + "? Aye" + build_murder_justification_text();
	return(Q58D);
}

function string Q4BJ(obj this, list args) {
	string name;
	string Q69A;
	list Q5B5;
	string Q58D;
	obj Q61K;
	string Q59W;
	obj Q59I;
	int Q65M = 0x00;
	if (hasObjVar(this, "questDeliverObject")) {
		Q61K = getObjVar(this, "questDeliverObject");
		Q59W = getObjVar(this, "questDeliverReason");
		Q59I = getObjVar(this, "questItemDestination");
		Q65M = 0x01;
	}
	if (hasObjVar(this, "questDeliverObjectRec")) {
		Q61K = getObjVar(this, "questDeliverObjectRec");
	}
	if (Q61K == NULL()) {
		return(Q58D);
	}
	name = getName(Q61K);
	split(Q5B5, name);
	int Q4QI = 0x00;
	for (int i = 0x00; i < numInList(Q5B5); i++) {
		Q69A = Q5B5[i];
		if (isInList(args, Q69A)) {
			Q4QI = 0x01;
		}
	}
	if (!Q4QI) {
		return(Q58D);
	}
	Q58D = "Ah, " + name + ". ";
	if (Q65M) {
		Q58D = Q58D + Q59W + name + ". Couldst thou take this one to " + getName(Q59I) + "? " + build_quest_reward_message(Q59I);
	} else {
		Q58D = Q58D + "I am expecting one delivered.";
	}
	return(Q58D);
}

trigger speech("*") {
	list args;
	string Q58D;
	split(args, arg);
	if (isInList(args, "quest")) {
		if (hasObjVar(this, "questIntroMessage")) {
			string Q5N5 = getObjVar(this, "questIntroMessage");
			bark(this, Q5N5);
			disable_npc_and_schedule_death(this);
			return(0x00);
		}
	}
	Q58D = Q58D + Q4CO(this, args);
	Q58D = Q58D + get_refusal_response_for_reward(this, args);
	Q58D = Q58D + Q4CI(this, args);
	Q58D = Q58D + get_quest_item_holder_location_response(this, args);
	Q58D = Q58D + Q4CF(this, args);
	Q58D = Q58D + Q4BJ(this, args);
	if (Q58D != "") {
		bark(this, Q58D);
		disable_npc_and_schedule_death(this);
		return(0x00);
	}
	return(0x01);
}

function void Q4MC(obj this, obj giver, int Q4TZ) {
	list Q5N5 = "I shall tell all of thy deed.", "Thy reputation shall be cemented by what I shall tell!", "I thank thee kindly!", "I cannot tell thee how much this helps me!", "I thank thee indeed!", "I confess I never expected thee to aid me!", "I admit that I never expected thee to help me!", "Thou'rt amazing! I thank thee.", "My gratitude hath no bounds!", "I shall tell all my friends of thee!", "My thanks.", "I owe thee many thanks.", "Thou hast accomplished what I sought!", "From the bottom of my heart, I thank thee.";
	string Q58D = Q5N5[random(0x00, numInList(Q5N5) - 0x01)];
	Q58D = Q58D + " ";
	if (Q4TZ) {
		addNotoriety(giver, 0x01);
	} else {
		removeNotoriety(giver, 0x01);
	}
	obj reward = getObjVar(this, "questReward");
	if (reward == NULL()) {
		Q58D = Q58D + "I have no item to give thee, only news... " + generate_rumor_message(this, giver);
	} else {
		if (!hasObj(this, reward)) {
			Q58D = Q58D + " Alas, the reward I was to give thee has been lost! + But... " + generate_rumor_message(this, giver);
		} else {
			if (giveItem(giver, reward) == NULL()) {
				int Q4TR = teleport(reward, getLocation(giver));
			}
			Q58D = Q58D + " Please accept this " + getName(reward) + " as a reward.";
		}
	}
	bark(this, Q58D);
	disable_npc_and_schedule_death(this);
	return();
}

function string build_murder_justification_text() {
	string fetch_reason_text;
	list justification_phrases;
	if (random(0x00, 0x01)) {
		justification_phrases = ", someone nobody shall miss", ", whom even their mother disliketh", ", well-known as scum", ", a scab upon the face of the earth", ", who clearly deserveth to die", ", who is unworthy of thy blade, perhaps... but worthy of someone's", ". I am not the sort to dirty my hands", ", but I have standing in this town and dare not jeopardize it", "; I fear I cannot do it myself", "; I dare not do it myself", "; suspicion would fall 'pon me were I to do it myself", "; all would suspect me immediately";
		fetch_reason_text = justification_phrases[random(0x00, numInList(justification_phrases) - 0x01)];
	}
	justification_phrases = ". I'd like thee to kill them.", ". Thou shouldst kill them for me.", " and I'd like thee to kill them.", " and thou'rt a good choice for the murderer.", ". Thou mightest be a good choice for the murderer.", ". Kill them for me.";
	string kill_instruction_phrase = justification_phrases[random(0x00, numInList(justification_phrases) - 0x01)];
	fetch_reason_text = fetch_reason_text + kill_instruction_phrase;
	return(fetch_reason_text);
}
