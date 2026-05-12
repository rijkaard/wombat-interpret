inherits wearstat;

trigger creation {
	int_mod = 0x00 - 0x0A;
	return(0x01);
}

function void detach_wear_enchantment_script(obj it) {
	detachScript(it, "wearfblmd");
	return();
}
