inherits add_door_to_key;

function void update_keyring_appearance(obj Q5NV, int add) {
	int item_type_id = getObjType(keyring_object);
	list container_contents_list;
	getContents(container_contents_list, keyring_object);
	int num = numInList(container_contents_list);
	num = num + add;
	int newtype;
	if (num < 0x00) {
		newtype = 0x1011;
	} else {
		switch(num) {
		case 0x00
			newtype = 0x1011;
			break;
		case 0x01
		case 0x02
			newtype = 0x1769;
			break;
		case 0x03
		case 0x04
			newtype = 0x176A;
			break;
		default
			newtype = 0x176B;
			break;
		}
	}
	if (item_type_id != newtype) {
		setType(keyring_object, newtype);
	}
	return;
}

function int has_unlock_target(obj Q4XN) {
	return(hasObjVar(crystal_obj, "whatIUnlock"));
}

trigger use {
	systemMessage(user, "What do you want to unlock?");
	targetObj(user, this);
	return(0x00);
}

function int open_keyring(obj Q5NV, obj user) {
	obj container = getItemAtSlot(user, 0x15);
	if (container == NULL()) {
		return(0x01);
	}
	if (!isContainer(container)) {
		return(0x01);
	}
	list keys;
	getContents(keys, keyring);
	int num = numInList(keys);
	for (int i = 0x00; i < num; i++) {
		obj key = keys[i];
		int result = putObjContainer(key, container);
	}
	update_keyring_appearance(keyring, 0x00);
	systemMessage(user, "You open the keyring.");
	return(0x01);
}

function int attempt_unlock_with_keys(obj Q5NV, obj user, obj usedon) {
	list keys_in_keyring;
	getContents(keys_in_keyring, keyring_object);
	int num = numInList(keys_in_keyring);
	for (int key_index = 0x00; key_index < num; key_index++) {
		obj current_key_item = keys_in_keyring[key_index];
		if (can_unlock(current_key_item, usedon)) {
			if (toggle_lock(current_key_item, usedon)) {
				barkTo(usedon, user, "You lock " + getName(usedon) + ".");
			} else {
				barkTo(usedon, user, "You unlock " + getName(usedon) + ".");
			}
			return(0x01);
		}
	}
	barkTo(usedon, user, "You do not have a key for " + getName(usedon) + ".");
	return(0x01);
}

trigger targetobj {
	if (usedon == NULL()) {
		return(0x00);
	}
	if (usedon == this) {
		return(open_keyring(this, user));
	}
	return(attempt_unlock_with_keys(this, user, usedon));
}

trigger give {
	if (!has_unlock_target(givenobj)) {
		systemMessage(giver, "Only non-blank keys can be put on a keyring.");
		return(0x00);
	}
	update_keyring_appearance(this, 0x01);
	systemMessage(giver, "You put the key on the keyring.");
	int Q527 = putObjContainer(givenobj, this);
	return(0x00);
}

function int detach_object_script(obj Q4XN, string Q5OK) {
	if (hasScript(crystal_obj, script_name)) {
		detachScript(crystal_obj, script_name);
		return(0x01);
	}
	return(0x00);
}

trigger objectloaded {
	int Q5NC;
	Q5NC = detach_object_script(this, "5993");
	Q5NC = detach_object_script(this, "5994");
	Q5NC = detach_object_script(this, "5995");
	return(0x01);
}
