trigger speech("descr") {
	string desc;
	loc Q5M7;
	loc user_loc = getLocation(speaker);
	int x = (getLocalizedDesc(desc, Q5M7, user_loc, user_loc));
	bark(this, desc);
	return(0x00);
}
