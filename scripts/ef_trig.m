inherits spelskil;

member int Q4W8;

trigger message("hitsomething") {
	obj caster = get_spell_caster(this);
	obj Q4U2 = args[0x00];
	if (caster == Q4U2) {
		Q4W8 = 0x01;
	}
	return(0x01);
}

function void Q41K(obj Q4P2, obj target, int Q4GH) {
	if (is_target_within_vertical_range(Q4P2, target)) {
		sfx(getLocation(target), 0x0211, 0x00);
		obj caster = get_spell_caster(Q4P2);
		if ((Q4W8) || (target == caster)) {
			caster = NULL();
		} else {
			list Q5DT;
			appendToList(Q5DT, caster);
			messageToRange(getLocation(this), 0x04, "hitsomething", Q5DT);
		}
		scatter_npc(target);
		int Q527 = apply_spell_damage_by_circle(NULL(), Q4GH, this, target, 0x02, 0x00);
	}
	return();
}

trigger enterrange(0x00) {
	Q41K(this, target, 0x07);
	callback(this, 0x01, 0x2F);
	return(0x01);
}

trigger callback(0x2F) {
	loc Q4VS = getLocation(this);
	list Q5HR;
	getMobsInRange(Q5HR, Q4VS, 0x01);
	for (int i = 0x00; i < numInList(Q5HR); i++) {
		obj target = Q5HR[i];
		Q41K(this, target, 0x03);
	}
	if (numInList(Q5HR) > 0x00) {
		callback(this, 0x01, 0x2F);
	} else {
		setObjVar(this, "defensive", 0x01);
	}
	return(0x01);
}
