inherits globals;

function void increment_fix_stats_counter(obj Q68S) {
	int num = 0x00;
	if (hasObjVar(target_player, "fixStats")) {
		num = getObjVar(target_player, "fixStats");
	}
	num++;
	setObjVar(target_player, "fixStats", num);
	return();
}

function int check_and_fix_stat_modifiers(obj Q68S) {
	int current_stat_mod;
	int real_stat_value;
	int stat_max_value;
	int has_crystal_var;
	int was_modified_flag = 0x00;
	for (int i = 0x00; i < 0x03; i++) {
		current_stat_mod = getStatMod(target_player, i);
		if (current_stat_mod != 0x00) {
			has_crystal_var = setStatMod(target_player, i, 0x00);
			was_modified_flag = 0x01;
		}
		real_stat_value = getRealStat(target_player, i);
		stat_max_value = getStatAttributeMax(target_player, i);
		if (real_stat_value != stat_max_value) {
			has_crystal_var = setStatAttributeMax(target_player, i, real_stat_value);
			was_modified_flag = 0x01;
		}
	}
	return(was_modified_flag);
}

function int fixStats(obj Q68S) {
	list Q4O3;
	loc Q5AH = getLocation(Q68S);
	int Q5TS;
	obj item;
	int Q5NC;
	int Q5NG;
	for (Q5TS = 0x01; Q5TS < 0x1A; Q5TS++) {
		item = getItemAtSlot(Q68S, Q5TS);
		append(Q4O3, item);
		if (item != NULL()) {
			Q5NC = teleport(item, Q5AH);
		}
	}
	Q5NG = check_and_fix_stat_modifiers(Q68S);
	int Q52R = numInList(Q4O3) + 0x01;
	for (Q5TS = 0x01; Q5TS < Q52R; Q5TS++) {
		item = Q4O3[Q5TS - 0x01];
		if (item != NULL()) {
			Q5NC = equipObj(item, Q68S, Q5TS);
		}
	}
	setNaturalAC(Q68S, 0x00);
	return(Q5NG);
}

function void Q4PM(obj it) {
	if (fixStats(it)) {
		bark(it, "Stat(s) fixed");
		increment_fix_stats_counter(it);
	}
	detachScript(it, "statfix");
	return();
}

function int is_recognized_npc_event(string Q5OQ) {
	if (event_name == "bounty") {
		return(0x01);
	}
	if (event_name == "giftbag") {
		return(0x01);
	}
	if (event_name == "statfix") {
		return(0x01);
	}
	if (event_name == "amnesty3") {
		return(0x01);
	}
	if (event_name == "amnesty4") {
		return(0x01);
	}
	if (event_name == "guarded") {
		return(0x01);
	}
	if (event_name == "counokay") {
		return(0x01);
	}
	if (event_name == "info") {
		return(0x01);
	}
	return(0x00);
}

function int Q5OP(obj it) {
	list Q5OO;
	getScripts(Q5OO, it);
	int num = numInList(Q5OO);
	string Q5OQ;
	for (int i = 0x00; i < num; i++) {
		Q5OQ = Q5OO[i];
		if (!is_recognized_npc_event(Q5OQ)) {
			return(0x00);
		}
	}
	return(0x01);
}

function void Q4C9(obj it) {
	if (Q5OP(it)) {
		Q4PM(it);
	} else {
		callback(it, random(0x1E, 0x3C), 0x77);
	}
	return();
}

trigger creation {
	Q4C9(this);
	return(0x01);
}

trigger callback(0x77) {
	Q4C9(this);
	return(0x01);
}
