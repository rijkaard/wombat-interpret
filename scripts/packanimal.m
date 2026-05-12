inherits sk_table;

function obj get_or_create_backpack(obj Q68D) {
	obj character_backpack = getBackpack(item_obj);
	if (character_backpack == NULL()) {
		character_backpack = createGlobalObjectIn(0x0E75, item_obj);
		if (!isValid(character_backpack)) {
			return(NULL());
		}
		if (!equipObj(character_backpack, item_obj, 0x15)) {
			deleteObject(character_backpack);
			return(NULL());
		}
	}
	return(character_backpack);
}

function int is_pet_loyal_to_owner(obj Q5HY, obj pet) {
	list boss_list;
	if (!hasObjListVar(pet, "myBoss")) {
		return(0x00);
	}
	getObjListVar(boss_list, pet, "myBoss");
	if (!isInList(boss_list, target_player)) {
		return(0x00);
	}
	if (!hasObjVar(pet, "myLoyalty")) {
		return(0x00);
	}
	int myLoyalty = getObjVar(pet, "myLoyalty");
	if (myLoyalty < 0x01) {
		return(0x00);
	}
	return(0x01);
}

trigger use {
	int Q4Q1;
	obj Q491 = get_or_create_backpack(this);
	if (Q491 == NULL()) {
		return(0x00);
	}
	if (isDead(user)) {
		return(0x00);
	}
	if (isEditing(user) || is_pet_loyal_to_owner(user, this)) {
		Q4Q1 = openContainer(user, Q491);
	} else {
		if (testSkill(user, 0x1C)) {
			Q4Q1 = openContainer(user, Q491);
		} else {
			ebarkTo(user, user, "You fail to peek into the animal's pack.");
		}
	}
	return(0x00);
}

function int can_access_pack(obj Q57P) {
	if (isDead(user)) {
		return(0x00);
	}
	if (isEditing(user) || is_pet_loyal_to_owner(user, this)) {
		return(0x01);
	}
	return(0x00);
}

trigger objaccess(0x05) {
	return(!can_access_pack(user))}

trigger objaccess(0x07) {
	return(!can_access_pack(user))}

trigger objaccess(0x08) {
	if (usedon == this) {
		return(0x01);
	}
	if (isContainer(usedon) && can_access_pack(user)) {
		int Q4Q1 = openContainer(user, usedon);
	}
	return(0x00);
}

trigger give {
	obj Q491 = get_or_create_backpack(this);
	if (Q491 == NULL()) {
		return(0x00);
	}
	if (!canHold(Q491, givenobj)) {
		if (!isEditing(giver)) {
			return(0x00);
		}
	}
	if (isEditing(giver) || is_pet_loyal_to_owner(giver, this)) {
		int Q52Q = putObjContainer(givenobj, Q491);
		return(0x01);
	}
	return(0x00);
}
