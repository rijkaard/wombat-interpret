inherits housestuff;

trigger creation {

member int guardFromUse = 0x01;
	if (hasObjVar(this, "guardFromUse")) {
		guardFromUse = getObjVar(this, "guardFromUse");
		if (0x00) {
			bark(this, "Getting guard from use behavior.");
		}
	}

member int guardFromProximity = 0x01;
	if (hasObjVar(this, "guardFromProximity")) {
		guardFromProximity = getObjVar(this, "guardFromProximity");
		if (0x00) {
			bark(this, "Getting guard from proximity behavior.");
		}
	}

member int guardFromAttack = 0x01;
	if (hasObjVar(this, "guardFromAttack")) {
		guardFromAttack = getObjVar(this, "guardFromAttack");
		if (0x00) {
			bark(this, "Getting guard from attack behavior.");
		}
	}

member int myGuardReaction = 0x01;
	if (hasObjVar(this, "myGuardReaction")) {
		myGuardReaction = getObjVar(this, "myGuardReaction");
		if (0x00) {
			bark(this, "Getting guard reaction.");
		}
	}

member int myPatrolDistance = 0x1E;
	if (hasObjVar(this, "myPatrolDistance")) {
		myPatrolDistance = getObjVar(this, "myPatrolDistance");
		if (0x00) {
			bark(this, "Getting patrol distance.");
		}
	}

member list guardList;

member list patrol_list;

member int patrol_idx;
	return(0x01);
}

trigger objectloaded {
	int num = deduplicate_list(guardList);
	return(0x01);
}

function void add_guard_protection(obj Q4UI, obj Q607) {
	if (!isValid(protected_object)) {
		return();
	}
	if (isInContainer(protected_object)) {
		bark(protected_object, "This is in a container and cannot be guarded.");
		return();
	}
	list existing_guards_list;
	if (!isInList(guardList, protected_object)) {
		appendToList(guardList, protected_object);
	}
	attachScript(protected_object, "guarded");
	if (hasObjVar(protected_object, "myGuards")) {
		getObjListVar(existing_guards_list, protected_object, "myGuards");
	}
	if (!isInList(existing_guards_list, guard_character)) {
		appendToList(existing_guards_list, guard_character);
	}
	setObjVar(protected_object, "myGuards", existing_guards_list);
	if (0x00) {
		bark(protected_object, "I am now guarded.");
	}
	return;
}

function void remove_guard_protection(obj Q4IO) {
	detachScript(guarded_object, "guarded");
	while (isInList(guardList, guarded_object)) {
		if (0x00) {
			bark(guarded_object, "I am not guarded anymore.");
		}
		removeSpecificItem(guardList, guarded_object);
	}
	return;
}

trigger callback(0x52) {
	int Q65N = 0x00;
	if (!hasObjVar(this, "guardedObjectOffender")) {
		return(0x00);
	}
	if (!hasObjVar(this, "guardedObjectComplaint")) {
		return(0x00);
	}
	if (!hasObjVar(this, "guardedObjectSecond")) {
		return(0x00);
	}
	if (!hasObjVar(this, "guardedObjectSender")) {
		return(0x00);
	}
	obj Q5ZR = getObjVar(this, "guardedObjectOffender");
	int Q615 = getObjVar(this, "guardedObjectComplaint");
	obj corpse = getObjVar(this, "guardedObjectSecond");
	obj sender = getObjVar(this, "guardedObjectSender");
	removeObjVar(this, "guardedObjectOffender");
	removeObjVar(this, "guardedObjectComplaint");
	removeObjVar(this, "guardedObjectSecond");
	removeObjVar(this, "guardedObjectSender");
	if (Q5ZR == this) {
		return(0x01);
	}
	if (hasObjListVar(this, "myBoss")) {
		list Q53J;
		getObjListVar(Q53J, this, "myBoss");
		obj Q5ZV;
		for (int i = 0x00; i < numInList(Q53J); i++) {
			Q5ZV = Q53J[i];
			if (Q5ZV == Q5ZR) {
				if (0x00) {
					bark(this, "My boss breached guard, so I don't care.");
				}
				return(0x01);
			}
		}
	}
	if (0x00) {
		string Q4TO = Q615;
		bark(this, Q4TO);
	}
	int Q4YQ = 0x00;
	switch(Q615) {
	case 0x00
		if (0x00) {
			bark(this, "Guarding from use.");
		}
		if (guardFromUse == 0x01) {
			Q65N = 0x01;
		}
		if (corpse != NULL()) {
			if (0x00) {
				bark(this, "Violated my owner's corpse!");
			}
			Q4YQ = 0x01;
		}
		setCriminal(Q5ZR, 0x01E0);
		break;
	case 0x01
		if (0x00) {
			bark(this, "Guarding from proximity!");
		}
		if (guardFromProximity == 0x01) {
			Q65N = 0x01;
		}
		break;
	case 0x02
		if (0x00) {
			bark(this, "Guarding from attack or theft!");
		}
		if (guardFromAttack == 0x01) {
			Q65N = 0x01;
		}
		Q4YQ = 0x01;
		break;
	case 0x03
		remove_guard_protection(sender);
		stopFollowing(this);
		add_guard_protection(corpse, this);
		if (0x00) {
			bark(this, "My guarded mobile died, so I am guarding its corpse!");
		}
		break;
	default
		if (0x00) {
			bark(this, "Fell through to default type!");
		}
		Q65N = 0x00;
		break;
	}
	int Q4MW;
	if (isMobile(sender) && Q4YQ) {
		Q65N = 0x01;
		Q4MW = 0x01;
	}
	if (Q4YQ) {
		Q65N = 0x01;
		Q4MW = 0x01;
	}
	if (!Q65N) {
		return(0x00);
	}
	if (!canSeeObj(this, sender)) {
		if (0x00) {
			bark(this, "Cannot see the guarded object.");
		}
		return(0x00);
	}
	if (!isInList(guardList, sender)) {
		if (0x00) {
			bark(this, "Not an object in my guardList.");
		}
		return(0x00);
	}
	int Q60U = myGuardReaction;
	if (Q4MW) {
		if (0x00) {
			bark(this, "Attack override!");
		}
		Q60U = 0x03;
	}
	switch(Q60U) {
	case 0x01
		if (hasObjVar(this, "isPet")) {
			string Q44N;
			Q44N = getName(this) + " looks somewhat annoyed.");
			bark(this, Q44N);
		} else {
			bark(this, "Please leave that alone.");
		}
		break;
	case 0x02
		loc Q47H = getLocation(Q5ZR);
		loc Q48C = interpose(Q47H, getLocation(sender));
		if (0x00) {
			bark(this, "Interposing myself!");
		}
		walkTo(this, Q48C, 0x02);
		break;
	case 0x03
		if (0x00) {
			bark(this, "Attacking the interloper!");
		}
		attack(this, Q5ZR);
		break;
	default
		if (0x00) {
			bark(this, "Couldn't interpret a guard reaction.");
		}
		return(0x00);
	}
	return(0x00);
}

trigger pathfound(0x02) {
	if (0x00) {
		bark(this, "I am interposed!");
	}
	return(0x00);
}

trigger pathnotfound(0x02) {
	if (0x00) {
		bark(this, "Can't get a path to interpose.");
	}
	return(0x00);
}

function void guard_location(loc Q5IM, obj this) {
	walkTo(this, target_loc, 0x03);
	obj placeholder = createNoResObjectAt(0x01, target_loc);
	add_guard_protection(placeholder, this);
	return;
}

trigger pathfound(0x03) {
	if (0x00) {
		bark(this, "Moved to place to guard.");
	}
	return(0x00);
}

trigger pathnotfound(0x03) {
	if (0x00) {
		bark(this, "I can't get to that place to guard it effectively.");
	}
	return(0x00);
}

function void remove_guard_at_location(loc Q5IM) {
	int found = 0x00;
	for (int i = 0x00; i < numInList(guardList); i = i + 0x01) {
		obj guarded_obj;
		guarded_obj = guardList[i];
		loc obj_loc = getLocation(guarded_obj);
		if (obj_loc == target_loc) {
			found = 0x01;
			break;
		}
	}
	if (!found) {
		return;
	}
	remove_guard_protection(guarded_obj);
	deleteObject(guarded_obj);
	return;
}

function void purge_invalid_guards() {
	for (int i = 0x00; i < numInList(guardList); i = i + 0x01) {
		if (!isValid(guardList[i])) {
			remove_guard_protection(guardList[i]);
		}
	}
	return;
}

function void update_patrol_list(obj this) {
	debugMessage("starting update of patrol path");
	list new_patrol_list;
	int in_range = 0x01;
	for (int i = 0x00; i < numInList(guardList); i = i + 0x01) {
		obj guarded_obj;
		loc obj_loc = getLocation(guarded_obj);
		guarded_obj = guardList[i];
		in_range = 0x01;
		int dist = getDistanceInTiles(getLocation(this), obj_loc);
		if (dist > myPatrolDistance) {
			if (!isMobile(guarded_obj)) {
				remove_guard_protection(guarded_obj);
			}
			in_range = 0x00;
		}
		if (in_range) {
			appendToList(new_patrol_list, guarded_obj);
		}
	}
	copyList(patrol_list, new_patrol_list);
	return;
}

function void do_patrol_step(obj this) {
	int myPatrolDelay = 0x1E;
	if (hasObjVar(this, "myPatrolDelay")) {
		myPatrolDelay = getObjVar(this, "myPatrolDelay");
	}
	update_patrol_list(this);
	if (patrol_idx == numInList(patrol_list)) {
		patrol_idx = 0x00;
	}
	if (numInList(patrol_list) < 0x01) {
		debugMessage("I have nothing in my list of items to patrol.");
		return();
	}
	loc where = getLocation(patrol_list[patrol_idx]));
	if (0x00) {
		bark(this, "Walking to next patrol point.");
	}
	walkTo(this, where, 0x04);
	patrol_idx++;
	int continue_patrol = 0x01;
	if (hasObjVar(this, "continuePatrol")) {
		continue_patrol = getObjVar(this, "continuePatrol");
	}
	if (continue_patrol == 0x01) {
		callBack(this, myPatrolDelay, 0x17);
	}
	return;
}

trigger callback(0x17) {
	do_patrol_step(this);
	return(0x01);
}

function int should_continue_patrol(obj Q5HY) {
	int patrol_continue_flag = getObjVar(patrol_obj, "continuePatrol");
	if (patrol_continue_flag == 0x01) {
		return(0x01);
	}
	return(0x00);
}

trigger pathnotfound(0x04) {
	if (0x00) {
		bark(this, "COuld not reach next patrol point.");
	}
	return(0x00);
}

trigger pathfound(0x04) {
	if (0x00) {
		bark(this, "At next patrol point.");
	}
	return(0x00);
}

trigger foundfood {
	for (int Q4BA = 0x00; Q4BA < numInList(guardList); Q4BA = Q4BA + 0x01) {
		obj Q5Z4 = guardList[Q4BA];
		if (target == Q5Z4) {
			if (0x00) {
				bark(target, "I'm guarded but my guard tried to eat me!");
			}
			return(0x00);
		}
	}
	return(0x01);
}

trigger callback(0x1A) {
	if (numInList(guardList) < 0x01) {
		return(0x00);
	}
	bark(this, "I am guarding the following:");
	string Q44Q;
	for (int Q53X = 0x00; Q53X < numInList(guardList); Q53X++) {
		Q44Q = getName(guardList[Q53X]);
		if (Q44Q != "unused") {
			bark(this, Q44Q);
		}
	}
	return(0x00);
}

function void clear_all_guard_protections(obj this) {
	obj guarded_obj;
	for (int i = 0x00; i < numInList(guardList); i++) {
		guarded_obj = guardList[i];
		remove_guard_protection(guarded_obj);
	}
	return();
}
