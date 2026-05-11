inherits spelskil;

member int Q4N4;

member int Q66A;

trigger creation {
	Q4N4 = 0x00 - 0x05;
	Q66A = 0x05;
	setObjVar(this, "lookAtText", "a magical wizard's hat");
	return(0x01);
}

trigger objectloaded {
	Q4N4 = 0x00 - 0x05;
	Q66A = 0x05;
	return(0x01);
}

trigger equip {
	for (int s = 0x00; s < 0x02; s++) {
		modify_character_stat(equippedon, s, Q4N4);
	}
	modify_character_stat(equippedon, 0x02, Q66A);
	return(0x01);
}

trigger unequip {
	int Q5NN = 0x00 - Q4N4;
	int Q5NP = 0x00 - Q66A;
	for (int s = 0x00; s < 0x02; s++) {
		modify_character_stat(unequippedfrom, s, Q5NN);
	}
	modify_character_stat(unequippedfrom, 0x02, Q5NP);
	return(0x01);
}
