inherits globals;

function void Q434(obj Q61K, int delay_ticks, int Q65M) {
	switch(Q65M) {
	case 0x00
		setObjVar(Q61K, "poisonImmunity", 0x01);
		if (delay_ticks != 0x00) {
			callback(Q61K, delay_ticks, 0x96)}
		;
		break;
	case 0x01
		setObjVar(Q61K, "coldImmunity", 0x01);
		if (delay_ticks != 0x00) {
			callback(Q61K, delay_ticks, 0x97)}
		;
		break;
	case 0x02
		setObjVar(Q61K, "fireImmunity", 0x01);
		if (delay_ticks != 0x00) {
			callback(Q61K, delay_ticks, 0x98)}
		;
		break;
	default
		bark(Q61K, "Invalid immunity type.");
		break;
	}
	return();
}

trigger callback(0x96) {
	removeObjVar(this, "poisonImmunity");
	return(0x01);
}

trigger callback(0x97) {
	removeObjVar(this, "coldImmunity");
	return(0x01);
}

trigger callback(0x98) {
	removeObjVar(this, "fireImmunity");
	return(0x01);
}
