inherits globals;

forward void open_stable_conversation(obj , obj );

forward void Q668(obj , obj );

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
		int given_item;
		if (isMobile(container_contents_list[0x00])) {
			given_item = putMobContainer(container_contents_list[0x00], new_npc_copy);
		} else {
			given_item = putObjContainer(container_contents_list[0x00], new_npc_copy);
		}
		removeItem(container_contents_list, 0x00);
	}
	return();
}

function int Q4UX(int Q52T) {
	debugMessage("Armageddon! (Stables)");
	if (Q52T < 0x02) {
		return(0x01);
	}
	duplicate_stable_npc();
	return(0x01);
}

trigger message("armageddon") {
	return(Q4UX(args[0x00]));
}

trigger message("stablescleanup") {
	deleteObject(this);
	return(0x01);
}

function int item_in_container_list(obj Q61K, string Q5FM, obj Q4NJ) {
	if (!hasObjListVar(item_from_corpse, list_var_name)) {
		return(0x00);
	}
	list given_item;
	getObjListVar(given_item, item_from_corpse, list_var_name);
	return(isInList(given_item, item_object));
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
		Q668(this, speaker);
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

function void Q668(obj this, obj speaker) {
	int given_item;
	list Q5I2;
	getContents(Q5I2, this);
	if (numInList(Q5I2) < 0x01) {
		bark(this, "But I have no animals stabled with me at the moment!");
		return();
	}
	obj Q5H7;
	list Q48U;
	obj Q59H;
	string Q58D;
	for (int i = 0x00; i < numInList(Q5I2); i++) {
		Q59H = Q5I2[i];
		if (item_in_container_list(Q59H, "myBoss", speaker)) {
			Q58D = Q58D + "I have thy pet, " + getName(Q59H) + "... let me fetch it. ";
			given_item = teleport(Q59H, getLocation(speaker));
			removeObjVar(Q59H, "isInStables");
			detachScript(Q59H, "petzap");
			if (!given_item) {
				Q58D = Q58D + "I am sorry to inform thee that... well... it died. ";
				deleteObject(Q59H);
			}
		}
	}
	bark(this, Q58D);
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
	if (!item_in_container_list(usedon, "myBoss", user)) {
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
	int given_item = putMobContainer(usedon, this);
	if (!given_item) {
		bark(this, "I am sorry, but my stables are full.");
		return(0x00);
	}
	attachScript(usedon, "petzap");
	setObjVar(user, "lastStablemasterUsed", this);
	setObjVar(usedon, "isInStables", 0x01);
	bark(this, "Very well, thy pet is stabled. Thou mayst recover it by saying 'claim' to me. In one real world week, I shall sell it off if it is not claimed!");
	return(0x00);
}
