inherits spelskil;

member int gold_amount_str;

member int Q5VX;

trigger creation {
	Q5VX = 0x01;
	gold_amount_str = 0x0A;
	return(0x01);
}

trigger equip {
	Q43H(equippedon, Q5VX, gold_amount_str);
	return(0x01);
}

trigger unequip {
	Q43H(unequippedfrom, Q5VX, 0x00 - gold_amount_str);
	return(0x01);
}
