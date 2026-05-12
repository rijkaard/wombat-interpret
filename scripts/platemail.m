inherits spelskil;

member int dex_modifier;

function void initialize_plate_mail_cost() {
	if (!hasObjVar(this, "plateMailCost")) {
		dex_modifier = (0x00 - 0x05);
	} else {
		dex_modifier = getObjVar(this, "plateMailCost");
		dex_modifier = (0x00 - dex_modifier);
	}
	if (hasObjVar(this, "pmf")) {
		removeObjVar(this, "pmf");
	}
	return();
}

trigger creation {
	initialize_plate_mail_cost();
	return(0x01);
}

trigger objectloaded {
	initialize_plate_mail_cost();
	return(0x01);
}

trigger equip {
	modify_character_stat(equippedon, 0x01, dex_modifier);
	return(0x01);
}

trigger unequip {
	int Q463 = 0x00 - dex_modifier;
	modify_character_stat(unequippedfrom, 0x01, Q463);
	return(0x01);
}
