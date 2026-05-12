inherits spelskil;

member int restore_done;

trigger callback(0x71) {
	detachScript(this, "polychec");
	return(0x01);
}

function void restore_polymorphed_character(obj it) {
	if (restore_done) {
		return();
	}
	int equip_result;
	list items_to_reequip;
	string Q53Y;
	int item_count;
	int objSlot;
	if (hasObjVar(it, "oldBodyType")) {
		setType(it, getObjVar(it, "oldBodyType"));
		removeObjVar(it, "oldBodyType");
	}
	if (hasObjVar(it, "oldHue")) {
		setHue(it, getObjVar(it, "oldHue"));
		removeObjVar(it, "oldHue");
	}
	if (hasObjListVar(it, "notMyItems")) {
		getObjListVar(items_to_reequip, it, "notMyItems");
		removeObjVar(it, "notMyItems");
	}
	item_count = numInList(items_to_reequip);
	for (int x = 0x00; x < item_count; x++) {
		objSlot = getObjVar(items_to_reequip[x], "objSlot");
		removeObjVar(items_to_reequip[x], "objSlot");
		equip_result = equipObj(items_to_reequip[x], it, objSlot);
	}
	shortcallback(it, 0x01, 0x71);
	restore_done = 0x01;
	return();
}

trigger death {
	restore_polymorphed_character(this);
	return(0x01);
}

trigger callback(0x14) {
	restore_polymorphed_character(this);
	return(0x00);
}
