inherits nrgyvrtxbase;

member list Q67L;

member list Q67K;

member list Q5CD;

member list Q5CC;

member obj Q67S;

member int Q4G9;

member obj trackee;

forward void select_and_pursue_target();

forward void pursue_and_strike(obj victim);

forward void strike_target(obj victim, int damage);

forward void Q5GP();

forward void remove_shields_by_type(int Q68Q);

forward void remove_dual_weapons();

trigger creation {
	if (random(0x00, 0x01F4) == 0x2A) {
		setType(this, 0xDC);
	}
	Q67S = this;
	loc Q4VS = getLocation(Q67S);
	setMaxFatigue(Q67S, 0x03E7);
	setCurFatigue(Q67S, 0x03E7);
	enableBehaviors(Q67S);
	getMobsInRange(Q67L, Q4VS, 0x06);
	for (int Q5GY; Q5GY < numInList(Q67L); Q5GY++) {
		setItem(Q67K, 0x01, Q5GY);
	}
	remove_dual_weapons();
	int Q68Q = 0x00;
	remove_shields_by_type(Q68Q);
	if (0x00 < numInList(Q67L)) {
		callback(Q67S, 0x05, 0x2F);
		select_and_pursue_target();
	} else {
		callback(Q67S, 0x05, 0x2F);
		shortcallback(Q67S, 0x01, 0x35);
	}
	return(0x00);
}

function void remove_shields_by_type(int Q68Q) {
	if (use_secondary_list == 0x00) {
		if (0x00 < numInList(Q67L)) {
			for (int item_index = 0x00; item_index < numInList(Q67L); item_index++) {
				int checked_item_type_id = getObjType(Q67L[item_index]);
				if (checked_item_type_id == 0x0335) {
					removeItem(Q67L, item_index);
					removeItem(Q67K, item_index);
				}
			}
		}
	} else {
		if (0x00 < numInList(Q5CD)) {
			for (item_index = 0x00; item_index < numInList(Q5CD); item_index++) {
				checked_item_type_id = getObjType(Q5CD[item_index]);
				if (checked_item_type_id == 0x0335) {
					removeItem(Q5CD, item_index);
					removeItem(Q5CC, item_index);
				}
			}
		}
	}
	return();
}

function void select_and_pursue_target() {
	loc self_loc = getLocation(Q67S);
	int dist;
	loc there;
	remove_dual_weapons();
	if (0x00 == numInList(Q67L)) {
		shortcallback(Q67S, 0x01, 0x35);
	}
	for (int i = 0x00; i < numInList(Q67L); i++) {
		if (isValid(Q67L[i])) {
			there = getLocation(Q67L[i]);
			dist = getDistanceInTiles(self_loc, there);
			if (dist == 0x00) {
				dist = 0x01;
			}
			int intelligence = getIntelligence(Q67L[i]);
			int skill = getSkillLevel(Q67L[i], 0x19);
			int priority = (intelligence + skill) / dist;
			setItem(Q67K, priority, i);
		} else {
			removeItem(Q67K, i);
			removeItem(Q67L, i);
		}
	}
	obj tmp_obj_a;
	int tmp_score_a;
	int unused_score;
	int unused_obj;
	obj tmp_obj_b;
	int tmp_score_b;
	int unused;
	int count = numInList(Q67K);
	string count_str = count;
	for (int outer; outer < numInList(Q67K); outer++) {
		for (int inner = 0x00; inner < count; inner++) {
			if (outer < inner) {
				if ((Q67K[outer]) < (Q67K[inner])) {
					if (isValid(Q67L[outer])) {
						tmp_score_a = Q67K[outer];
						tmp_obj_a = Q67L[outer];
						tmp_score_b = Q67K[inner];
						tmp_obj_b = Q67L[inner];
						setItem(Q67K, tmp_score_b, outer);
						setItem(Q67L, tmp_obj_b, outer);
						setItem(Q67K, tmp_score_a, inner);
						setItem(Q67L, tmp_obj_a, inner);
					}
				}
				if ((Q67K[outer]) == (Q67K[inner])) {
					if (isValid(Q67L[outer])) {
						loc loc_a = getLocation(Q67L[outer]);
						loc loc_b = getLocation(Q67L[inner]);
						int dist_a = getDistance(self_loc, loc_a);
						int dist_b = getDistance(self_loc, loc_b);
						if (dist_a > dist_b) {
							tmp_score_a = Q67K[outer];
							tmp_obj_a = Q67L[outer];
							tmp_score_b = Q67K[inner];
							tmp_obj_b = Q67L[inner];
							setItem(Q67K, tmp_score_b, outer);
							setItem(Q67L, tmp_obj_b, outer);
							setItem(Q67K, tmp_score_a, inner);
							setItem(Q67L, tmp_obj_a, inner);
						}
					}
				}
			}
		}
	}
	Q4G9 = numInList(Q67L);
	obj best_target = Q67L[0x00];
	pursue_and_strike(best_target);
	return();
}

function void pursue_and_strike(obj victim) {
	loc self_loc = getLocation(Q67S);
	loc there = getLocation(victim);
	trackee = victim;
	int dist = getDistanceInTiles(self_loc, there);
	if (dist < 0x01) {
		dist = 0x01;
		strike_target(victim, 0x1E);
	} else {
		walkTo(Q67S, there, 0x0E);
		shortcallback(Q67S, dist, 0x34);
	}
	return();
}

function void strike_target(obj victim, int damage) {
	loc self_loc = getLocation(Q67S);
	sfx(self_loc, 0x28, 0x00);
	if (!is_valid_spell_target(victim)) {
		return();
	}
	doDamageType(Q67S, victim, damage, 0x02);
	int stat_delta = 0x00 - 0x0A;
	int duration = 0xB4;
	for (int s = 0x00; s < 0x03; s++) {
		int effect_applied = apply_stat_effect_if_absent(victim, s, stat_delta, duration);
	}
	return();
}

function void remove_dual_weapons() {
	for (int item_index = 0x00; item_index < numInList(Q67L); item_index++) {
		int item_type_id = getObjType(Q67L[item_index]);
		if ((item_type_id == 0x0192) || (item_type_id == 0x0193)) {
			removeItem(Q67L, item_index);
			removeItem(Q67K, item_index);
		}
	}
	return();
}

trigger callback(0x34) {
	loc Q4VS = getLocation(Q67S);
	loc there = getLocation(trackee);
	int Q5R6 = getDistanceInTiles(Q4VS, there);
	if (Q5R6 <= 0x01) {
		strike_target(trackee, 0x0C);
		select_and_pursue_target();
	} else {
		getMobsInRange(Q5CD, Q4VS, 0x06);
		for (int Q5GY; Q5GY < numInList(Q5CD); Q5GY++) {
			setItem(Q5CC, 0x01, Q5GY);
		}
		int Q68Q = 0x01;
		remove_shields_by_type(Q68Q);
		if (0x00 < numInList(Q5CD)) {
			for (int Q5CI; Q5CI < numInList(Q5CD); Q5CI++) {
				int Q4XM = getObjType(Q5CD[Q5CI]);
				if ((Q4XM == 0x0192) || (Q4XM == 0x0193)) {
					removeItem(Q5CD, Q5CI);
					removeItem(Q5CC, Q5CI);
					return(0x00);
				}
				obj Q5C9 = Q5CD[Q5CI];
				if (isInList(Q67L, Q5C9)) {
					removeItem(Q5CD, Q5CI);
					removeItem(Q5CC, Q5CI);
				} else {
					appendToList(Q67L, Q5C9);
					appendToList(Q67K, 0x01);
				}
			}
		}
		if (Q4G9 == numInList(Q67L)) {
			walkTo(Q67S, there, 0x0E);
			shortcallback(Q67S, Q5R6, 0x34);
			return(0x00);
		}
		if (numInList(Q67L) < 0x01) {
			shortcallback(Q67S, Q5R6, 0x35);
			return(0x00);
		}
		select_and_pursue_target();
	}
	return(0x00);
}

trigger callback(0x35) {
	loc Q4VS = getLocation(Q67S);
	getMobsInRange(Q5CD, Q4VS, 0x06);
	for (int Q5GY; Q5GY < numInList(Q5CD); Q5GY++) {
		setItem(Q5CC, 0x01, Q5GY);
	}
	int Q68Q = 0x01;
	remove_shields_by_type(Q68Q);
	if (0x00 < numInList(Q5CD)) {
		for (int Q5CI; Q5CI < numInList(Q5CD); Q5CI++) {
			int Q4XM = getObjType(Q5CD[Q5CI]);
			if ((Q4XM == 0x0192) || (Q4XM == 0x0193)) {
				removeItem(Q5CD, Q5CI);
				removeItem(Q5CC, Q5CI);
				return(0x00);
			}
			obj Q5C9 = Q5CD[Q5CI];
			if (isInList(Q67L, Q5C9)) {
				removeItem(Q5CD, Q5CI);
				removeItem(Q5CC, Q5CI);
			} else {
				appendToList(Q67L, Q5C9);
				appendToList(Q67K, 0x01);
			}
		}
		select_and_pursue_target();
	} else {
		callback(Q67S, 0x02, 0x35);
	}
	return(0x00);
}

trigger enterrange(0x04) {
	if (!(isInList(Q67L, target))) {
		appendToList(Q67L, target);
		appendToList(Q67K, 0x00);
	}
	select_and_pursue_target();
	return(0x01);
}

trigger enterrange(0x00) {
	strike_target(target, 0x1E);
	select_and_pursue_target();
	return(0x01);
}

trigger callback(0x2F) {
	loc Q4VS = getLocation(Q67S);
	sfx(Q4VS, 0x15, 0x00);
	shortcallback(Q67S, 0x03, 0x2F);
	return(0x00);
}
