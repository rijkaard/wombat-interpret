inherits spelskil;

member int count;

member list Q488;

function void earthquake_base_handler(obj Q486) {
	return();
}

function int is_valid_quake_target(obj caster, obj victim) {
	if (!is_valid_harm_target(caster, victim)) {
		return(0x00);
	}
	if (isGuard(victim)) {
		return(0x00);
	}
	return(0x01);
}

function int Q4JK(obj user) {
	int Q5NC = 0x00;
	loc Q4VS = getLocation(user);
	count = 0x00;
	sfx(Q4VS, 0x020D, 0x00);
	clearList(Q488);
	list Q5KB;
	getMobsInRange(Q5KB, Q4VS, 0x0A);
	for (int Q61N = 0x00; Q61N < numInList(Q5KB); Q61N++) {
		obj victim = Q5KB[Q61N];
		if (is_valid_spell_target(victim)) {
			if (is_valid_quake_target(user, victim)) {
				appendToList(Q488, victim);
			}
		}
	}
	obj Q68A;
	int Q45Y;
	int Q527;
	for (Q61N = 0x00; Q61N < numInList(Q488); Q61N++) {
		Q5NC = 0x01;
		Q68A = Q488[Q61N];
		Q45Y = getCurHP(Q68A) - (getMaxHP(Q68A) / 0x02);
		if (isNPC(Q68A)) {
			Q45Y = Q45Y / 0x04;
		}
		disableBehaviors(Q68A);
		earthquake_base_handler(Q68A);
		handle_pvp_crime_report(user, Q68A, 0x01, 0x00);
		if (Q45Y > 0x00) {
			Q527 = apply_spell_damage_typed(this, Q45Y, user, Q68A, 0x08, 0x00);
			Q5NC = 0x01;
		}
	}
	shortcallback(this, 0x02, 0x36);
	trigger_mana_drain(this);
	return(0x01);
}

trigger callback(0x36) {
	obj Q692;
	if (count < 0x03) {
		for (int Q61N = 0x00; Q61N < numInList(Q488); Q61N++) {
			Q692 = Q488[Q61N];
			if (isValid(Q692)) {
				earthquake_base_handler(Q692);
			}
		}
		shortcallback(this, 0x02, 0x36);
		count++;
		return(0x00);
	} else {
		for (Q61N = 0x00; Q61N < numInList(Q488); Q61N++) {
			Q692 = Q488[Q61N];
			if (isValid(Q692)) {
				enableBehaviors(Q692);
			}
		}
	}
	trigger_mana_drain(this);
	return(0x00);
}
