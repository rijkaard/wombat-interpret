inherits spelskil;

member int Q5X6;

member int Q4HZ;

member int Q4YI;

trigger creation {
	shortcallback(this, 0x01, 0x2F);
	return(0x01);
}

trigger callback(0x2F) {
	int Q54U;
	int Q4Q1 = getResource(Q54U, this, "magic", 0x03, 0x02);
	int charges = Q54U / 0x03;
	setObjVar(this, "charges", charges);
	return(0x01);
}

function void detach_wear_enchantment_script(obj it) {
	debugMessage("Error!  womfunc meant as pure virtual called!");
	return();
}

function int consume_charge() {
	int charges = 0x00;
	if (hasObjVar(this, "charges")) {
		charges = getObjVar(this, "charges");
	}
	if (charges <= 0x00) {
		removeObjVar(this, "charges");
	} else {
		setObjVar(this, "charges", charges - 0x01);
		returnResourcesToBank(this, 0x03, "magic");
	}
	return(charges);
}

function void apply_stat_modifiers(obj it, int add) {
	int str_mod = Q5X6;
	int da = Q4HZ;
	int int_mod = Q4YI;
	if (!add) {
		str_mod = 0x00 - Q5X6;
		da = 0x00 - Q4HZ;
		int_mod = 0x00 - Q4YI;
	}
	modify_character_stat(it, 0x00, str_mod);
	modify_character_stat(it, 0x01, da);
	modify_character_stat(it, 0x02, int_mod);
	return();
}

trigger equip {
	if (consume_charge()) {
		apply_stat_modifiers(equippedon, 0x01);
	} else {
		detach_wear_enchantment_script(this);
	}
	return(0x01);
}

trigger unequip {
	apply_stat_modifiers(unequippedfrom, 0x00);
	return(0x01);
}

trigger time("min:*0") {
	if (isEquipped(this)) {
		obj it = containedBy(this);
		if (!consume_charge()) {
			apply_stat_modifiers(it, 0x00);
			detach_wear_enchantment_script(this);
		}
	}
	return(0x01);
}
