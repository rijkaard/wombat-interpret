inherits spelskil;

trigger creation {
	setObjVar(this, "defensive", 0x01);
	return(0x01);
}

function void try_paralyze_target(obj Q4P2, obj target) {
	if (!isValid(target)) {
		return();
	}
	if (isCounselor(target) || isDead(target)) {
		return();
	}
	if (is_target_within_vertical_range(source, target)) {
		sfx(getLocation(target), 0x0204, 0x00);
		if ((!hasScript(target, "rempara")) && (!getMobFlag(target, 0x02))) {
			int resist = 0x00;
			resist = check_magic_resist_no_learn(NULL(), target, 0x06);
			if (!resist) {
				setWaitState(target, 0x50);
				int wait_val = waitState(target);
				setMobFlag(target, 0x02, 0x01)attachScript(target, "rempara");
				receiveUnhealthyActionFrom(target, source);
				callback(target, 0x1E, 0x0D);
				scatter_npc(target);
			}
		}
	}
	return();
}

trigger enterrange(0x00) {
	try_paralyze_target(this, target);
	return(0x01);
}
