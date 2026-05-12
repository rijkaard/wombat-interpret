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
	int discard;
	int was_modified_flag = 0x00;
	for (int i = 0x00; i < 0x03; i++) {
		current_stat_mod = getStatMod(target_player, i);
		if (current_stat_mod != 0x00) {
			discard = setStatMod(target_player, i, 0x00);
			was_modified_flag = 0x01;
		}
		real_stat_value = getRealStat(target_player, i);
		stat_max_value = getStatAttributeMax(target_player, i);
		if (real_stat_value != stat_max_value) {
			discard = setStatAttributeMax(target_player, i, real_stat_value);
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

function void fix_and_detach(obj it) {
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

function int has_only_recognized_scripts(obj it) {
	list scripts;
	getScripts(scripts, it);
	int num = numInList(scripts);
	string script_name;
	for (int i = 0x00; i < num; i++) {
		script_name = scripts[i];
		if (!is_recognized_npc_event(script_name)) {
			return(0x00);
		}
	}
	return(0x01);
}

function void check_and_fix_stats(obj it) {
	if (has_only_recognized_scripts(it)) {
		fix_and_detach(it);
	} else {
		callback(it, random(0x1E, 0x3C), 0x77);
	}
	return();
}

trigger creation {
	check_and_fix_stats(this);
	return(0x01);
}

trigger callback(0x77) {
	check_and_fix_stats(this);
	return(0x01);
}
