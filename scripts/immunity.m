inherits globals;

function void apply_immunity_buff(obj Q61K, int Q4NC, int Q65M) {
	switch(item_type_id) {
	case 0x00
		setObjVar(item_from_corpse, "poisonImmunity", 0x01);
		if (Q4NC != 0x00) {
			callback(item_from_corpse, Q4NC, 0x96)}
		;
		break;
	case 0x01
		setObjVar(item_from_corpse, "coldImmunity", 0x01);
		if (Q4NC != 0x00) {
			callback(item_from_corpse, Q4NC, 0x97)}
		;
		break;
	case 0x02
		setObjVar(item_from_corpse, "fireImmunity", 0x01);
		if (Q4NC != 0x00) {
			callback(item_from_corpse, Q4NC, 0x98)}
		;
		break;
	default
		bark(item_from_corpse, "Invalid immunity type.");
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
