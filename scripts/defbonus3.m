inherits defbonus;

member int Q4H7;

trigger creation {
	Q4H7 = 0x96;
	apply_armor_bonus(this, Q4H7 / 0x0A);
	return(0x01);
}
