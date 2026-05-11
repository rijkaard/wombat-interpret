inherits virtueshield;

trigger equip {
	if (isNPC(equippedon)) {
		return(0x01);
	}
	if (getCompileFlag(0x01)) {
		if (hasScript(equippedon, "orderguild")) {
			return(0x01);
		}
	} else {
		if (Q4SN(equippedon) >= 0x05) {
			return(0x01);
		}
	}
	trigger_callback();
	return(0x00);
}
