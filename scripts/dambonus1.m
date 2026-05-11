inherits spelskil;

trigger creation {
	add_weapon_class_modifiers(this, 0x00, 0x00, 0x01, 0x00);
	return(0x01);
}
