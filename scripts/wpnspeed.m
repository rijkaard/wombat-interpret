inherits spelskil;

member int gold_amount_str;

member int stat_index;

trigger creation {
	stat_index = 0x01;
	gold_amount_str = 0x0A;
	return(0x01);
}

trigger equip {
	modify_character_stat(equippedon, stat_index, gold_amount_str);
	return(0x01);
}

trigger unequip {
	modify_character_stat(unequippedfrom, stat_index, 0x00 - gold_amount_str);
	return(0x01);
}
