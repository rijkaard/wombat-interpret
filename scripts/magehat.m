inherits spelskil;

member int str_dex_mod;

member int int_mod;

trigger creation {
	str_dex_mod = 0x00 - 0x05;
	int_mod = 0x05;
	setObjVar(this, "lookAtText", "a magical wizard's hat");
	return(0x01);
}

trigger objectloaded {
	str_dex_mod = 0x00 - 0x05;
	int_mod = 0x05;
	return(0x01);
}

trigger equip {
	for (int s = 0x00; s < 0x02; s++) {
		modify_character_stat(equippedon, s, str_dex_mod);
	}
	modify_character_stat(equippedon, 0x02, int_mod);
	return(0x01);
}

trigger unequip {
	int Q5NN = 0x00 - str_dex_mod;
	int Q5NP = 0x00 - int_mod;
	for (int s = 0x00; s < 0x02; s++) {
		modify_character_stat(unequippedfrom, s, Q5NN);
	}
	modify_character_stat(unequippedfrom, 0x02, Q5NP);
	return(0x01);
}
