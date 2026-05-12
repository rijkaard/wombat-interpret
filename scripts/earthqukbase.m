inherits spelskil;

member int count;

member list targets;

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

function int cast_earthquake(obj user) {
	int success = 0x00;
	loc user_loc = getLocation(user);
	count = 0x00;
	sfx(user_loc, 0x020D, 0x00);
	clearList(targets);
	list mobs_nearby;
	getMobsInRange(mobs_nearby, user_loc, 0x0A);
	for (int i = 0x00; i < numInList(mobs_nearby); i++) {
		obj victim = mobs_nearby[i];
		if (is_valid_spell_target(victim)) {
			if (is_valid_quake_target(user, victim)) {
				appendToList(targets, victim);
			}
		}
	}
	obj victim;
	int damage;
	int dmg_result;
	for (i = 0x00; i < numInList(targets); i++) {
		success = 0x01;
		victim = targets[i];
		damage = getCurHP(victim) - (getMaxHP(victim) / 0x02);
		if (isNPC(victim)) {
			damage = damage / 0x04;
		}
		disableBehaviors(victim);
		earthquake_base_handler(victim);
		handle_pvp_crime_report(user, victim, 0x01, 0x00);
		if (damage > 0x00) {
			dmg_result = apply_spell_damage_typed(this, damage, user, victim, 0x08, 0x00);
			success = 0x01;
		}
	}
	shortcallback(this, 0x02, 0x36);
	trigger_mana_drain(this);
	return(0x01);
}

trigger callback(0x36) {
	obj Q692;
	if (count < 0x03) {
		for (int Q61N = 0x00; Q61N < numInList(targets); Q61N++) {
			Q692 = targets[Q61N];
			if (isValid(Q692)) {
				earthquake_base_handler(Q692);
			}
		}
		shortcallback(this, 0x02, 0x36);
		count++;
		return(0x00);
	} else {
		for (Q61N = 0x00; Q61N < numInList(targets); Q61N++) {
			Q692 = targets[Q61N];
			if (isValid(Q692)) {
				enableBehaviors(Q692);
			}
		}
	}
	trigger_mana_drain(this);
	return(0x00);
}
