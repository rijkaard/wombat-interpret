inherits bldsprtsbase;

member list Q67L;

member list Q67K;

member list Q5CD;

member list Q5CC;

member int Q4G9;

member obj trackee;

forward void select_and_pursue();

forward void pursue_victim(obj victim);

forward void apply_spirit_attack(obj victim, int damage);

forward void Q5GP();

forward void remove_artifact_by_mode(int Q68Q);

forward void remove_invalid_artifact_items();

trigger creation {
	loc Q4VS = getLocation(this);
	sfx(Q4VS, 0x0212, 0x00);
	setMaxFatigue(this, 0x03E7);
	setCurFatigue(this, 0x03E7);
	enableBehaviors(this);
	getMobsInRange(Q67L, Q4VS, 0x06);
	for (int Q5GY; Q5GY < numInList(Q67L); Q5GY++) {
		setItem(Q67K, 0x01, Q5GY);
	}
	remove_invalid_artifact_items();
	int Q68Q = 0x00;
	remove_artifact_by_mode(Q68Q);
	if (0x00 < numInList(Q67L)) {
		shortcallback(this, 0x03, 0x2F);
		select_and_pursue();
	} else {
		shortcallback(this, 0x03, 0x2F);
		shortcallback(this, 0x01, 0x35);
	}
	return(0x00);
}

function void remove_artifact_by_mode(int Q68Q) {
	if (artifact_mode_flag == 0x00) {
		if (0x00 < numInList(Q67L)) {
			for (int item_index = 0x00; item_index < numInList(Q67L); item_index++) {
				int checked_item_type_id = getObjType(Q67L[item_index]);
				if (isValid(Q67L[item_index])) {
					if (checked_item_type_id == 0x0336) {
						removeItem(Q67L, item_index);
						removeItem(Q67K, item_index);
					}
				}
			}
		}
	} else {
		if (0x00 < numInList(Q5CD)) {
			for (item_index = 0x00; item_index < numInList(Q5CD); item_index++) {
				if (!isValid(Q67L[item_index])) {
					checked_item_type_id = getObjType(Q5CD[item_index]);
					if (checked_item_type_id == 0x0336) {
						removeItem(Q5CD, item_index);
						removeItem(Q5CC, item_index);
					}
				}
			}
		}
	}
	return();
}

function void select_and_pursue() {
	loc my_loc = getLocation(this);
	int dist;
	loc there;
	remove_invalid_artifact_items();
	if (0x00 == numInList(Q67L)) {
		shortcallback(this, 0x01, 0x35);
	}
	for (int i = 0x00; i < numInList(Q67L); i++) {
		if (isValid(Q67L[i])) {
			there = getLocation(Q67L[i]);
			dist = getDistanceInTiles(my_loc, there);
			if (dist == 0x00) {
				dist = 0x01;
			}
			int strength = getStrength(Q67L[i]);
			int skill = (getSkillLevel(Q67L[i], 0x1B) + getSkillLevel(Q67L[i], 0x1F));
			int score = (strength + skill) / dist;
			setItem(Q67K, score, i);
		} else {
			removeItem(Q67K, i);
			removeItem(Q67L, i);
		}
	}
	obj swap_mob;
	int swap_score;
	int tmp_int_a;
	int tmp_int_b;
	obj swap_mob_b;
	int swap_score_b;
	int tmp_int_c;
	int count = numInList(Q67K);
	string count_str = count;
	for (int outer; outer < numInList(Q67K); outer++) {
		for (int inner = 0x00; inner < count; inner++) {
			if (outer < inner) {
				if ((Q67K[outer]) < (Q67K[inner])) {
					if (isValid(Q67L[outer])) {
						swap_score = Q67K[outer];
						swap_mob = Q67L[outer];
						swap_score_b = Q67K[inner];
						swap_mob_b = Q67L[inner];
						setItem(Q67K, swap_score_b, outer);
						setItem(Q67L, swap_mob_b, outer);
						setItem(Q67K, swap_score, inner);
						setItem(Q67L, swap_mob, inner);
					}
				}
				if ((Q67K[outer]) == (Q67K[inner])) {
					if (isValid(Q67L[outer])) {
						loc loc_a = getLocation(Q67L[outer]);
						loc loc_b = getLocation(Q67L[inner]);
						int dist_a = getDistance(my_loc, loc_a);
						int dist_b = getDistance(my_loc, loc_b);
						if (dist_a > dist_b) {
							swap_score = Q67K[outer];
							swap_mob = Q67L[outer];
							swap_score_b = Q67K[inner];
							swap_mob_b = Q67L[inner];
							setItem(Q67K, swap_score_b, outer);
							setItem(Q67L, swap_mob_b, outer);
							setItem(Q67K, swap_score, inner);
							setItem(Q67L, swap_mob, inner);
						}
					}
				}
			}
		}
	}
	Q4G9 = numInList(Q67L);
	obj best_target = Q67L[0x00];
	pursue_victim(best_target);
	return();
}

function void pursue_victim(obj victim) {
	loc my_loc = getLocation(this);
	loc there = getLocation(victim);
	trackee = victim;
	int dist = getDistanceInTiles(my_loc, there);
	if (dist < 0x01) {
		dist = 0x01;
		if (!isValid(victim)) {
			return();
		}
		apply_spirit_attack(victim, 0x14);
	} else {
		walkTo(this, there, 0x0F);
		shortcallback(this, dist, 0x34);
	}
	return();
}

function void apply_spirit_attack(obj victim, int damage) {
	if (!isValid(victim)) {
		return();
	}
	apply_typed_damage_clamped(this, victim, damage, 0x01, 0x00);
	sfx(getLocation(this), 0x023B, 0x00);
	if (is_valid_spell_target(victim)) {
		attachScript(victim, "poisoned");
		setObjVar(victim, "poison_strength", 0x02);
	}
	return();
}

function void remove_invalid_artifact_items() {
	for (int item_index = 0x00; item_index < numInList(Q67L); item_index++) {
		if (isValid(Q67L[item_index])) {
			int item_type_id = getObjType(Q67L[item_index]);
			if ((item_type_id == 0x0192) || (item_type_id == 0x0193)) {
				removeItem(Q67L, item_index);
				removeItem(Q67K, item_index);
			}
		}
	}
	return();
}

trigger callback(0x34) {
	loc Q4VS = getLocation(this);
	loc there = getLocation(trackee);
	int Q5R6 = getDistanceInTiles(Q4VS, there);
	if (Q5R6 <= 0x01) {
		if (!isValid(trackee)) {
			return(0x00);
		}
		apply_spirit_attack(trackee, 0x07);
		select_and_pursue();
	} else {
		getMobsInRange(Q5CD, Q4VS, 0x06);
		for (int Q5GY; Q5GY < numInList(Q5CD); Q5GY++) {
			setItem(Q5CC, 0x01, Q5GY);
		}
		int Q68Q = 0x01;
		remove_artifact_by_mode(Q68Q);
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
			walkTo(this, there, 0x0F);
			sfx(Q4VS, 0x023A, 0x00);
			shortcallback(this, Q5R6, 0x34);
			return(0x00);
		}
		if (numInList(Q67L) < 0x01) {
			sfx(Q4VS, 0x023A, 0x00);
			shortcallback(this, Q5R6, 0x35);
			return(0x00);
		}
		select_and_pursue();
	}
	sfx(Q4VS, 0x023A, 0x00);
	return(0x00);
}

trigger callback(0x35) {
	loc Q4VS = getLocation(this);
	getMobsInRange(Q5CD, Q4VS, 0x06);
	for (int Q5GY; Q5GY < numInList(Q5CD); Q5GY++) {
		setItem(Q5CC, 0x01, Q5GY);
	}
	int Q68Q = 0x01;
	remove_artifact_by_mode(Q68Q);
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
		select_and_pursue();
	} else {
		shortcallback(this, 0x02, 0x35);
	}
	sfx(Q4VS, 0x023A, 0x00);
	return(0x00);
}

trigger enterrange(0x04) {
	if (!(isInList(Q67L, target))) {
		appendToList(Q67L, target);
		appendToList(Q67K, 0x00);
	}
	select_and_pursue();
	return(0x01);
}

trigger enterrange(0x00) {
	if (!isValid(target)) {
		return(0x01);
	}
	apply_spirit_attack(target, 0x14)select_and_pursue();
	return(0x01);
}

trigger callback(0x2F) {
	loc Q4VS = getLocation(this);
	sfx(Q4VS, 0x023A, 0x00);
	shortcallback(this, 0x03, 0x2F);
	return(0x00);
}
