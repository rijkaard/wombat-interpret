inherits sndfx;

forward void face_and_animate_action(obj , int );

forward void face_and_cast_action(obj , int );

forward int can_see_player_target(obj , obj );

forward void add_to_recent_memory(obj , obj );

forward void update_fame_memory(obj , obj , int );

forward void start_conversation_pause(obj );

forward int matches_target_keywords(obj , list );

forward int check_convo_eligibility(obj , obj , string );

forward string generate_rumor_message(obj , obj );

forward int get_current_target_count(obj );

forward int is_object_in_guard_list(obj , obj );

forward int is_direct_address(string , obj );

forward int is_target_in_recent_memory(obj , obj );

forward int is_target_in_fame_memory(obj , obj );

forward int is_famous_target(obj , obj );

forward int check_static_objects_at_location(obj , obj );

function void face_and_animate_action(obj this, int Q4ID) {
	faceHere(this, compass_direction);
	animateMobile(this, 0x20, 0x05, 0x01, 0x00, 0x03);
	return();
}

function void face_and_cast_action(obj this, int Q4ID) {
	faceHere(this, compass_direction);
	animateMobile(this, 0x21, 0x05, 0x01, 0x00, 0x01);
	return();
}

function int can_see_player_target(obj this, obj target) {
	if (!isHuman(target)) {
		return(0x00);
	}
	if (isNPC(target)) {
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

function void add_to_recent_memory(obj this, obj target) {
	list memoryRecent;
	if (hasObjVar(this, "memoryRecent")) {
		getObjListVar(memoryRecent, this, "memoryRecent");
	}
	removeSpecificItem(memoryRecent, target);
	appendToList(memoryRecent, target);
	if (0x00) {
		bark(this, "I am remembering ");
		bark(this, getName(target));
	}
	if (0x00) {
		debugMessage("Recognizing someone from a distance.");
	}
	if (numInList(memoryRecent) > 0x1E) {
		removeItem(memoryRecent, 0x00);
	}
	setObjVar(this, "memoryRecent", memoryRecent);
	return();
}

function void update_fame_memory(obj this, obj target, int mod) {
	if (!can_see_player_target(this, target)) {
		return();
	}
	loc my_loc = getLocation(this);
	loc target_loc = getLocation(target);
	int dist = getDistanceInTiles(my_loc, target_loc);
	list memoryNotoriety;
	list memoryRecent;
	if (hasObjVar(this, "memoryNotoriety")) {
		getObjListVar(memoryNotoriety, this, "memoryNotoriety");
	}
	if (hasObjVar(this, "memoryRecent")) {
		getObjListVar(memoryRecent, this, "memoryRecent");
	}
	int fame_val;
	if (!getCompileFlag(0x01)) {
		fame_val = getNotoriety(target) + mod;
	} else {
		fame_val = getFame(target) + mod;
	}
	if (fame_val < 0x00) {
		fame_val = 0x00 - fame_val;
	}
	list memory_entry;
	list forget_indices;
	int age;
	int entry_fame;
	obj entry_target;
	list new_entry;
	setItem(new_entry, target, 0x00);
	setItem(new_entry, fame_val, 0x01);
	setItem(new_entry, 0x00, 0x02);
	obj existing_target;
	int count = numInList(memoryNotoriety);
	if (0x00) {
		debugMessage("Updating memory of famous folks.");
	}
	for (int i = 0x00; i < count; i++) {
		copyList(memory_entry, memoryNotoriety[i]);
		entry_target = memory_entry[0x00];
		existing_target = new_entry[0x00];
		if (entry_target == existing_target) {
			removeItem(memoryNotoriety, i);
			count--;
			if (0x00) {
				debugMessage("Found this guy in notoriety memory, erasing.");
			}
			break;
		}
	}
	for (i = 0x00; i < count; i++) {
		copyList(memory_entry, memoryNotoriety[i]);
		age = memory_entry[0x02];
		entry_fame = memory_entry[0x01];
		entry_target = memory_entry[0x00];
		age++;
		setItem(memory_entry, age, 0x02);
		setItem(memoryNotoriety, memory_entry, i);
		if ((entry_fame - age) <= fame_val) {
			appendToList(forget_indices, i);
			if (0x00) {
				debugMessage("Found someone to forget.");
			}
		}
	}
	if (numInList(forget_indices) != 0x00) {
		int best_idx = 0x00;
		int min_fame = 0x0F;
		int forget_idx;
		for (i = 0x00; i < numInList(forget_indices); i++) {
			forget_idx = forget_indices[i];
			copyList(memory_entry, memoryNotoriety[forget_idx]);
			age = memory_entry[0x02];
			entry_fame = memory_entry[0x01];
			if (entry_fame < min_fame) {
				best_idx = i;
				min_fame = entry_fame;
			}
		}
		int remove_idx = forget_indices[best_idx];
		removeItem(memoryNotoriety, remove_idx);
		if (0x00) {
			debugMessage("Removing a forgettable person.");
		}
		appendToList(memoryNotoriety, new_entry);
	} else {
		if (numInList(memoryNotoriety) < 0x0A) {
			appendToList(memoryNotoriety, new_entry);
		}
	}
	setObjVar(this, "memoryNotoriety", memoryNotoriety);
	return();
}

function void start_conversation_pause(obj this) {
	if (!isGuard(this)) {
		disableBehaviors(this);
	}
	if (0x00) {
		bark(this, "Starting convo pause.");
	}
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
		list Q5N8;
		Q5N8 = "'Twas nice speaking with thee.", "I suppose I have other things to do.", "Thou seemst to be done speaking with me.", "Unless thou needest aught else, I am done with speaking.", "Unless thou needest aught else, I have my work to do.", "'A pleasure talking with thee.", "Farewell.", "Goodbye.", "Until later.", "Until we meet again.", "'Twas a pleasure.", "Farewell for now.", "Goodbye for now.", "Thou'rt done, and I have work to do.", "I have matters to attend to.", "Fare thee well.";
		if (getIntelligence(this) < 0x22) {
			Q5N8 = "'Twas nice speakin' with ye.", "I's got other things to do, I reckon.", "Thou seemst to be done speakin' to me.", "'Less'n thou needst aught else, I's done.", "'Less'n thou needst aught else, I's got work to be doing.", "Nice talkin' with thee.", "Farewell.", "Bye!", "'Til later.", "'Til we meet again.", "Farewell for now.", "Goodbye for now.", "Thee's done, and I have work to do.", "I's got things to do.", "Fare thee well.";
		}
		if (0x00) {
			bark(this, "Ending convo pause.");
		}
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
			if (getDistanceInTiles(getLocation(this), getLocation(Q54G)) < 0x05) {
				bark(this, Q5N8[random(0x00, (numInList(Q5N8) - 0x01))]);
			}
		}
	}
	return(0x00);
}

function int matches_target_keywords(obj this, list args) {
	int matched = 0x00;
	if (isInList(args, getName(this))) {
		matched = 0x01;
	}
	if (isShopkeeper(this)) {
		if (isInList(args, "shopkeep")) {
			matched = 0x01;
		}
		if (isInList(args, "shopkeeper")) {
			matched = 0x01;
		}
		if (isInList(args, "merchant")) {
			matched = 0x01;
		}
		if (isInList(args, "vendor")) {
			matched = 0x01;
		}
		if (isInList(args, "vender")) {
			matched = 0x01;
		}
	}
	if (isGuard(this)) {
		if (isInList(args, "guard")) {
			matched = 0x01;
		}
	}
	return(matched);
}

function int check_convo_eligibility(obj this, obj speaker, string arg) {
	loc my_loc = getLocation(this);
	loc there = getLocation(speaker);
	int dir = getDirectionInternal(my_loc, there);

member int facing_dir = dir;
	list args;
	split(args, arg);
	int eligible = 0x00;
	int send_init = 0x01;
	if (isDead(speaker)) {
		return(0x00);
	}
	if (!canSeeObj(this, speaker)) {
		return(0x00);
	}
	if (getDistanceInTiles(getLocation(this), getLocation(speaker)) > 0x05) {
		return(0x00);
	}
	obj lastSpokeTo = NULL();
	if (hasObjVar(this, "lastSpokeTo")) {
		lastSpokeTo = getObjVar(this, "lastSpokeTo");
		if (lastSpokeTo == speaker) {
			send_init = 0x00;
			if (getDistanceInTiles(getLocation(this), getLocation(speaker)) < 0x06) {
				faceHere(this, getDirectionInternal(getLocation(this), getLocation(speaker)));
			}
		}
	}
	if (!isFacingPerson(speaker, this)) {
		if (lastSpokeTo != NULL()) {
			if (getDistanceInTiles(getLocation(this), getLocation(speaker)) < 0x04) {
				if (lastSpokeTo == speaker) {
					eligible = 0x01;
					send_init = 0x00;
				}
			}
		}
		if (getDistanceInTiles(getLocation(speaker), getLocation(this)) < 0x02) {
			eligible = 0x01;
		}
		if (!matches_target_keywords(this, args)) {
			eligible = 0x00;
		}
		if (eligible) {
			faceHere(this, getDirectionInternal(getLocation(this), getLocation(speaker)));
			if (send_init) {
				replyTo(this, speaker, "@InternalConvinit");
			}
			start_conversation_pause(this);
			setObjVar(this, "lastSpokeTo", speaker);
			return(0x01);
		}
		return(0x00);
	}
	if (!isFacingPerson(this, speaker)) {
		if (0x00) {
			bark(this, "We are not facing each other.");
		}
		string word;
		int i;
		eligible = 0x00;
		if (isInList(args, getName(this))) {
			eligible = 0x01;
			if (0x00) {
				debugMessage("Detected my name in a speech trigger.");
			}
		}
		if (getDistanceInTiles(getLocation(speaker), getLocation(this)) < 0x04) {
			if (matches_target_keywords(this, args)) {
				eligible = 0x01;
			}
		}
		if (lastSpokeTo != NULL()) {
			if (lastSpokeTo == speaker) {
				send_init = 0x00;
				eligible = 0x01;
			}
		}
		if (!eligible) {
			return(0x00);
		}
		if (lastSpokeTo != NULL()) {
			if (lastSpokeTo != speaker) {
				if (getDistanceInTiles(getLocation(this), getLocation(lastSpokeTo)) < 0x05) {
					int dir_to_last = getDirectionInternal(getLocation(this), getLocation(lastSpokeTo));
					faceHere(this, dir_to_last);
					string excuse_msg = "Excuse me, " + getName(lastSpokeTo) + ", but " + getName(speaker) + " is calling me.";
					bark(this, excuse_msg);
					send_init = 0x01;
				}
			}
		}
		if (0x00) {
			debugMessage("Calling the convinit keyword.");
		}
		faceHere(this, dir);
		if (send_init) {
			replyTo(this, speaker, "@InternalConvinit");
		}
		int bow = 0x00;
		if (!getCompileFlag(0x01)) {
			if (getNotoriety(speaker) > 0x5A) {
				bow = 0x01;
			}
		} else {
			if (getFameLevel(speaker) > 0x03) {
				bow = 0x01;
			}
		}
		if (bow) {
			if (getSex(this) == 0x00) {
				face_and_cast_action(this, dir);
			} else {
				face_and_animate_action(this, dir);
			}
		}
		setObjVar(this, "lastSpokeTo", speaker);
		start_conversation_pause(this);
	}
	int can_walk = 0x01;
	if (hasObjVar(this, "myJobLocation")) {
		loc myJobLocation = getObjVar(this, "myJobLocation");
		if (getDistanceInTiles(getLocation(this), myJobLocation) > 0x10) {
			can_walk = 0x00;
		}
	}
	if (isGuard(this)) {
		can_walk = 0x00;
	}
	can_walk = 0x00;
	if (isInList(args, "come")) {
		if (can_walk) {
			walkTo(this, getLocation(speaker), 0x05);
			callback(this, 0x2D, 0x0C);
		}
	} else {
		if (getDistanceInTiles(my_loc, there) > 0x03) {
			if (can_walk) {
				walkTo(this, interpose(my_loc, there), 0x05);
				if (0x00) {
					debugMessage("Walking closer to speaker.");
				}
			}
		}
	}
	return(0x01);
}

trigger pathfound(0x05) {
	faceHere(this, facing_dir);
	return(0x00);
}

trigger pathnotfound(0x05) {
	faceHere(this, facing_dir);
	return(0x00);
}

function string generate_rumor_message(obj this, obj talker) {
	int intelligence_factor;
	int item_type_id;
	obj hint_target_object;
	int hint_confidence;
	string target_description_common;
	string target_description_refined;
	loc place;
	obj hint_subject_object;
	string location_name;
	int quest_stage;
	loc location_coordinate;
	string threat_message;
	string Q496;
	list threat_message_list;
	int has_valid_hint;
	intelligence_factor = getIntelligence(this) / 0x0A;
	has_valid_hint = getHint(this, intelligence_factor, item_type_id, hint_target_object, hint_confidence, target_description_common, target_description_refined, place, hint_subject_object, location_name, quest_stage);
	if ((hint_subject_object == this) || (hint_subject_object == talker)) {
		has_valid_hint = 0x00;
	}
	if (!has_valid_hint) {
		threat_message_list = "I have not heard any interesting tales lately.", "I can't tell thee much that thou dost not already know.", "I haven't heard much news that would be of interest to thee.", "I haven't heard much lately.", ",I can't tell thee much. I haven't heard anything interest ing.", "No rumors of note are circulating.", "'Tis a pity, but gossip is scarce these days.", "I have heard no rumors lately.", "The rumor mill seemeth to have taken a break lately, methinks.", "Life is dull, methinks, for I have not heard interesting rumors of late.";
		if (intelligence_factor < 0x04) {
			threat_message_list = "I's not heard much lately.", "Has ye heard about the donkey accident?", "Ain't no good gossip hereabouts.", "No stories worth tellin' these days.", "Ho-hum.", "I ain't been hearin' nothin'.", "I ain't been party to no gossip lately.", "I's heard nothing that'd interest thee, I assure ye.", "I 'aven't 'eard nothin' interestin'.", "I haven't picked up anythin' new.";
		}
		if (intelligence_factor > 0x06) {
			threat_message_list = "'Tis a failing of mine, but I follow the rumors of the common folk. None seem interesting of late, however.", "Quite a shame, but I have not heard any interesting tales of late.", "No tales of folly or woe, nor indeed any of powerful magical artifacts, have reached mine ears in the last few days.", "While petty gossip is a fault, surely restrained rumormongering is not!", "Alas, no rumors bear repeating these days.", "One could wish for a livelier life, with more tales to tell.", "I cannot tell thee much, I fear. No tales of interest have crossed my path.", "No new gossip has reached mine ears, to my great regret.", "Knowing thy elevated tastes, I fear that nothing I can tell thee would be of interest.", "New rumors have been slow in coming of late. I regret that I have none to pass along to thee!";
		}
		threat_message = threat_message_list[random(0x00, (numInList(threat_message_list) - 0x01))];
		return(threat_message);
	}
	string Q60S;
	string Q612;
	threat_message_list = "Rumor has it that ", "According to tales, ", "I have heard that ", "Thou didst not hear this from me, but ", "Hast thou heard that ", "Some say that ", "According to some, ", "'Tis bandied about that ", "The word is, ", "The word is that ", "'Tis rumored that ", "'Tis said that ", "Gossip has it that ", "Tongues are wagging! They say that ", "All that rumormongerers can think about is that ", "All I hear of these days is that ", "They are saying that ";
	threat_message = threat_message_list[random(0x00, 0x10)];
	if (location_name == "") {
		if (random(0x00, 0x09) > intelligence_factor) {
			threat_message = threat_message + target_description_common;
		} else {
			threat_message = threat_message + target_description_refined;
		}
		Q496 = Q496 + " is ";
	} else {
		threat_message = threat_message + location_name;
		threat_message = threat_message + " has ";
		if (random(0x00, 0x09) > intelligence_factor) {
			threat_message = threat_message + target_description_common;
		} else {
			threat_message = threat_message + target_description_refined;
		}
		threat_message = threat_message + " and " + getHeShe(hint_subject_object);
	}
	string current_target_entity;
	int location_description_type = getLocalizedDesc(Q496, location_coordinate, place, getLocation(this));
	if (location_description_type > 0x00) {
		if ((location_description_type == 0x02) || (location_description_type == 0x04)) {
			current_target_entity = current_target_entity + " here";
		}
		current_target_entity = current_target_entity + " in";
		current_target_entity = current_target_entity + Q496;
		if (location_description_type == 0x03) {
			place = location_coordinate;
		}
	}
	threat_message = threat_message + " ";
	loc Q4VS = getLocation(this);
	string compass_direction = getDirection(Q4VS, place);
	clearList(threat_message_list);
	threat_message_list = "may be about. ", "can be found. ", "might be nearby. ", "could be around. ", "is somewhere close. ", "is nearby. ", "might be found close by. ", "may be somewhere close. ";
	Q496 = threat_message_list[random(0x00, (numInList(threat_message_list) - 0x01))];
	clearList(threat_message_list);
	threat_message_list = "Look thee", "Hast thou looked", "Thou mightest look", "Hast thou checked", "I wonder if any have looked", "Possibly", "Perchance 'tis";
	string directional_prompt = threat_message_list[random(0x00, (numInList(threat_message_list) - 0x01))];
	if (current_target_entity != "") {
		threat_message = threat_message + " ";
		threat_message = threat_message + current_target_entity;
		threat_message = threat_message + ",";
	}
	threat_message = threat_message + Q496 + directional_prompt + " " + compass_direction + "?";
	return(threat_message);
}

function int get_current_target_count(obj this) {
	list current_targets;
	getTargets(current_targets, this);
	return(numInList(current_targets));
}

function int is_object_in_guard_list(obj this, obj target) {
	if (hasObjVar(this, "guardList")) {
		list guard_list;
		getObjListVar(guard_list, this, "guardList");
		for (int i = 0x00; i < numInList(guard_list); i++) {
			obj guard_entry = guard_list[i];
			if (guard_entry == obj_to_check) {
				return(0x01);
			}
		}
	}
	return(0x00);
}

function int is_direct_address(string arg, obj this) {
	list args;
	split(args, arg);
	if (numInList(args) < 0x02) {
		if (matches_target_keywords(this, args)) {
			return(0x01);
		}
	}
	return(0x00);
}

function int is_target_in_recent_memory(obj this, obj target) {
	list memoryRecent;
	if (hasObjVar(this, "memoryRecent")) {
		getObjListVar(memoryRecent, this, "memoryRecent");
	} else {
		return(0x00);
	}
	int found = 0x00;
	obj remembered_object;
	if (isInList(memoryRecent, target)) {
		found = 0x01;
		if (0x00) {
			debugMessage("Found target in recent memory");
		}
	}
	return(found);
}

function int is_target_in_fame_memory(obj this, obj target) {
	list memoryNotoriety;
	if (hasObjVar(this, "memoryNotoriety")) {
		getObjListVar(memoryNotoriety, this, "memoryNotoriety");
	} else {
		return(0x00);
	}
	list memory_entry;
	obj remembered_object;
	int contents_item_count = numInList(memoryNotoriety);
	for (int i = 0x00; i < contents_item_count; i++) {
		copyList(memory_entry, memoryNotoriety[i]);
		remembered_object = memory_entry[0x00];
		if (target == remembered_object) {
			return(0x01);
			if (0x00) {
				debugMessage("Found target in fame memory.");
			}
		}
	}
	return(0x00);
}

function int is_famous_target(obj this, obj target) {
	int in_recent = is_target_in_recent_memory(this, target);
	int in_fame = is_target_in_fame_memory(this, target);
	if (in_recent) {
		return(0x00);
	}
	if (in_fame) {
		return(0x01);
	}
	return(0x00);
}

function int check_static_objects_at_location(obj this, obj target) {
	list static_objects_list;
	getStaticObjectsAt(static_objects_list, getLocation(target_obj));
	if (0x00) {
		bark(this, "Static objects at target:");
		string debug = numInList(static_objects_list);
		bark(this, debug);
	}
	if (numInList(static_objects_list) > 0x00) {
		if (0x00) {
			debugMessage("Statics at chosen item.");
			for (int object_index = 0x00; object_index < numInList(static_objects_list); object_index++) {
				obj static_obj = static_objects_list[object_index];
				string object_name = getName(static_obj);
				bark(this, object_name);
			}
		}
		return(0x00);
	}
	return(0x01);
}
