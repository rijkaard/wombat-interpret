inherits globals;

forward void open_stable_conversation(obj , obj );

forward void claim_pets(obj , obj );

function void duplicate_stable_npc() {
	obj new_npc_copy = createGlobalNPCAtSpecificLoc(getTemplate(this), getLocation(this));
	if (!isValid(new_npc_copy)) {
		return();
	}
	copyAllObjVars(new_npc_copy, this);
	list container_contents_list;
	getContents(container_contents_list, this);
	debugMessage("Items found:" + numInList(container_contents_list));
	for (int i = numInList(container_contents_list) - 0x01; i >= 0x00; i--) {
		debugMessage(getName(container_contents_list[0x00]) + "(" + i + ")");
		int Q4Q1;
		if (isMobile(container_contents_list[0x00])) {
			Q4Q1 = putMobContainer(container_contents_list[0x00], new_npc_copy);
		} else {
			Q4Q1 = putObjContainer(container_contents_list[0x00], new_npc_copy);
		}
		removeItem(container_contents_list, 0x00);
	}
	return();
}

function int handle_armageddon(int Q52T) {
	debugMessage("Armageddon! (Stables)");
	if (stage < 0x02) {
		return(0x01);
	}
	duplicate_stable_npc();
	return(0x01);
}

trigger message("armageddon") {
	return(handle_armageddon(args[0x00]));
}

trigger message("stablescleanup") {
	deleteObject(this);
	return(0x01);
}

function int obj_list_var_contains(obj target, string Q5FM, obj Q4NJ) {
	if (!hasObjListVar(list_owner, list_var_name)) {
		return(0x00);
	}
	list Q4Q1;
	getObjListVar(Q4Q1, list_owner, list_var_name);
	return(isInList(Q4Q1, item_object));
}

trigger speech("*") {
	if (hasObjListVar(speaker, "petsStoredInStables")) {
		removeObjVar(speaker, "petsStoredInStables");
	}
	list Q69B;
	split(Q69B, arg);
	if (isInList(Q69B, "stable")) {
		open_stable_conversation(this, speaker);
		return(0x00);
	}
	if (isInList(Q69B, "claim")) {
		claim_pets(this, speaker);
		return(0x00);
	}
	return(0x01);
}

function void open_stable_conversation(obj this, obj speaker) {
	if (getMoney(speaker) < 0x1E) {
		if (amtGoldInBank(speaker) < 0x1E) {
			bark(this, "Thou dost not have 30 gold, not even in thy bank account.");
			return();
		}
	}
	list stable_contents_list;
	getContents(stable_contents_list, this);
	if (numInList(stable_contents_list) > 0x64) {
		bark(this, "I am sorry, my stables are full.");
		return();
	}
	bark(this, "I charge 30 gold per pet for a real week's stable time. I will withdraw it from thy bank account. Which animal wouldst thou like to stable here?");
	setObjVar(this, "petStablerAsker", speaker);
	targetObj(speaker, this);
	return();
}

function void claim_pets(obj this, obj speaker) {
	int result;
	list contents;
	getContents(contents, this);
	if (numInList(contents) < 0x01) {
		bark(this, "But I have no animals stabled with me at the moment!");
		return();
	}
	obj pet;
	list pet_list;
	obj current_pet;
	string response;
	for (int i = 0x00; i < numInList(contents); i++) {
		current_pet = contents[i];
		if (obj_list_var_contains(current_pet, "myBoss", speaker)) {
			response = response + "I have thy pet, " + getName(current_pet) + "... let me fetch it. ";
			result = teleport(current_pet, getLocation(speaker));
			removeObjVar(current_pet, "isInStables");
			detachScript(current_pet, "petzap");
			if (!result) {
				response = response + "I am sorry to inform thee that... well... it died. ";
				deleteObject(current_pet);
			}
		}
	}
	bark(this, response);
	return();
}

trigger targetobj {
	if (usedon == NULL()) {
		return(0x00);
	}
	if (isHuman(usedon)) {
		bark(this, "HA HA HA! Sorry, I am not an inn.");
		return(0x00);
	}
	if (hasScript(usedon, "destcrea")) {
		bark(this, "I can not stable summoned creatures.");
		return(0x00);
	}
	if (!hasObjVar(usedon, "myLoyalty")) {
		bark(this, "That's not tame to anyone!");
		return(0x00);
	}
	if (!hasObjListVar(usedon, "myBoss")) {
		bark(this, "That's not tame to anyone!");
		return(0x00);
	}
	if (!obj_list_var_contains(usedon, "myBoss", user)) {
		bark(this, "That's not your pet!");
		return(0x00);
	}
	if (getMoney(user) < 0x1E) {
		if (!withdrawAndDestroy(user, 0x1E)) {
			bark(this, "But thou hast not the funds in thy bank account!");
			return(0x00);
		}
	} else {
		destroyGeneric(user, 0x0EED, 0x1E);
	}
	int Q4Q1 = putMobContainer(usedon, this);
	if (!Q4Q1) {
		bark(this, "I am sorry, but my stables are full.");
		return(0x00);
	}
	attachScript(usedon, "petzap");
	setObjVar(user, "lastStablemasterUsed", this);
	setObjVar(usedon, "isInStables", 0x01);
	bark(this, "Very well, thy pet is stabled. Thou mayst recover it by saying 'claim' to me. In one real world week, I shall sell it off if it is not claimed!");
	return(0x00);
}
