inherits spelskil;

function void apply_poison_field_to_target(obj Q4P2, obj target) {
	if (!isValid(target)) {
		return();
	}
	if (isCounselor(target) || isDead(target)) {
		return();
	}
	if (is_target_within_vertical_range(caster, target)) {
		sfx(getLocation(target), 0x0205, 0x00);
		if (!hasScript(target, "poisoned")) {
			int resist = 0x00;
			resist = check_magic_resist_no_learn(NULL(), target, 0x05);
			receiveUnhealthyActionFrom(target, caster);
			if (!resist) {
				setObjVar(target, "poison_strength", 0x02);
				attachScript(target, "poisoned");
				scatter_npc(target);
			}
		}
	}
	return();
}

trigger creation {
	shortCallback(this, 0x01, 0x2F);
	return(0x01);
}

trigger enterrange(0x00) {
	apply_poison_field_to_target(this, target);
	callback(this, 0x01, 0x2F);
	return(0x01);
}

trigger callback(0x2F) {
	loc Q4VS = getLocation(this);
	list Q5HR;
	getMobsInRange(Q5HR, Q4VS, 0x01);
	for (int i = 0x00; i < numInList(Q5HR); i++) {
		obj target = Q5HR[i];
		apply_poison_field_to_target(this, target);
	}
	if (numInList(Q5HR) > 0x00) {
		callback(this, 0x01, 0x2F);
	} else {
		setObjVar(this, "defensive", 0x01);
	}
	return(0x01);
}
