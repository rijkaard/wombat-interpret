inherits globals;

forward void detach_if_unguarded();

trigger objectloaded {
	if (!hasObjVar(this, "myGuards")) {
		return(0x01);
	}
	list myGuards;
	getObjListVar(myGuards, this, "myGuards");
	int num = deduplicate_list(myGuards);
	setObjVar(this, "myGuards", myGuards);
	return(0x01);
}

function void validate_corpse(obj Q47S, obj corpse) {
	if (corpse == NULL()) {
		bark(Q47S, "CORPSE BAD (flobbitz)");
	} else {
		bark(Q47S, "CORPSE OK (flobbitz)");
	}
	return();
}

function void notify_guards_of_offense(int Q65M, obj user, obj Q5QN) {
	int i;
	obj current_guard;
	list myGuards;
	list valid_guards_list;
	if (!hasObjVar(this, "myGuards")) {
		return();
	}
	getObjListVar(myGuards, this, "myGuards");
	for (i = 0x00; i < numInList(myGuards); i++) {
		current_guard = myGuards[i];
		if (isValid(current_guard)) {
			appendToList(valid_guards_list, current_guard);
		}
	}
	setObjVar(this, "myGuards", valid_guards_list);
	if (inJusticeRegion(getLocation(this))) {
		return();
	}
	for (i = 0x00; i < numInList(valid_guards_list); i++) {
		current_guard = valid_guards_list[i];
		setObjVar(current_guard, "guardedObjectOffender", user);
		setObjVar(current_guard, "guardedObjectComplaint", offense_type);
		setObjVar(current_guard, "guardedObjectSecond", secondary_victim);
		setObjVar(current_guard, "guardedObjectSender", this);
		shortCallback(current_guard, 0x01, 0x52);
	}
	return();
}

trigger ooruse {
	detach_if_unguarded();
	if (isMobile(this)) {
		return(0x01);
	}
	notify_guards_of_offense(0x00, user, NULL());
	return(0x01);
}

function int has_guards_in_range() {
	list nearby_mobs;
	obj x;
	obj y;
	if (!hasObjVar(this, "myGuards")) {
		return(0x00);
	}
	getMobsInRange(nearby_mobs, getLocation(this), 0x0A);
	for (int i = 0x00; i < numInList(nearby_mobs); i++) {
		obj nearby_mob = nearby_mobs[i];
		if (isInObjVarListSet(this, "myGuards", nearby_mob)) {
			return(0x01);
		}
	}
	return(0x00);
}

trigger enterrange(0x05) {
	detach_if_unguarded();
	if (!inJusticeRegion(getLocation(this))) {
		if (isMobile(this)) {
			if (has_guards_in_range()) {
				if (!isHidden(this)) {
					ebarkTo(this, target, "[guarded]");
				}
			}
		} else {
			if (getObjType(this) != 0x01) {
				if (has_guards_in_range()) {
					if (!isHidden(this)) {
						ebarkTo(this, target, getName(this) + " looks like it is being guarded.");
					}
				}
			}
		}
	}
	notify_guards_of_offense(0x01, target, NULL());
	return(0x01);
}

trigger gotattacked {
	detach_if_unguarded();
	notify_guards_of_offense(0x02, attacker, NULL());
	return(0x01);
}

trigger washit {
	detach_if_unguarded();
	notify_guards_of_offense(0x02, attacker, NULL());
	return(0x01);
}

trigger wasgotten {
	detach_if_unguarded();
	notify_guards_of_offense(0x02, getter, NULL());
	return(0x01);
}

trigger death {
	detach_if_unguarded();
	notify_guards_of_offense(0x03, attacker, corpse);
	return(0x01);
}

trigger lookedat {
	detach_if_unguarded();
	if (!inJusticeRegion(getLocation(this))) {
		if (!isHidden(this)) {
			ebarkTo(this, looker, "[guarded]");
		}
	}
	return(0x01);
}

function void detach_if_unguarded() {
	setDefaultReturn(0x01);
	if (has_guards_in_range()) {
		return();
	}
	removeObjVar(this, "myGuards");
	detachScript(this, "guarded");
	return();
}
