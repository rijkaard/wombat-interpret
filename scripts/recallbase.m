inherits spelskil;

member loc Q5G6;

member obj caster;

function int validate_recall_target(obj user, obj usedon) {
	if (usedon == NULL()) {
		return(0x00);
	}
	if ((containedBy(usedon) == NULL()) && (canSeeObj(user, usedon) != 0x01)) {
		bark(user, "I cannot see that object.");
		return(0x00);
	}
	if (isMobile(usedon)) {
		bark(user, "I cannot recall from that object.");
		return(0x00);
	}
	if (!hasObjVar(usedon, "markLoc")) {
		bark(user, "I cannot recall from that object.");
		return(0x00);
	}
	return(0x01);
}

function int Q4LY(obj user, obj usedon) {
	int Q5NC = 0x00;
	if (validate_recall_target(user, usedon)) {
		loc Q55E = getObjVar(usedon, "markLoc");
		Q5G6 = getLocation(user);
		caster = user;
		sfx(Q55E, 0x01FC, 0x00);
		int Q4OU = 0x00;
		if (getEncumbrance(caster) > 0x64) {
			systemMessage(caster, "Thou art too encumbered to move.");
			Q4OU = 0x01;
		}
		if (!Q4OU && (!is_teleport_source_allowed(Q5G6) || !is_teleport_destination_allowed(Q55E))) {
			systemMessage(caster, "You can not teleport into that area.");
			Q4OU = 0x01;
		}
		if (!Q4OU) {
			trigger_teleport_object(user, Q55E);
			Q5NC = 0x01;
		}
	}
	trigger_mana_drain(this);
	return(Q5NC);
}
