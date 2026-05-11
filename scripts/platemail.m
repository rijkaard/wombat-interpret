inherits spelskil;

member int Q4HY;

function void initialize_plate_mail_cost() {
	if (!hasObjVar(this, "plateMailCost")) {
		Q4HY = (0x00 - 0x05);
	} else {
		Q4HY = getObjVar(this, "plateMailCost");
		Q4HY = (0x00 - Q4HY);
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
	modify_character_stat(equippedon, 0x01, Q4HY);
	return(0x01);
}

trigger unequip {
	int Q463 = 0x00 - Q4HY;
	modify_character_stat(unequippedfrom, 0x01, Q463);
	return(0x01);
}
