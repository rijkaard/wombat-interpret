inherits spelskil;

function void disperse_corpse_contents(obj corpse) {
	list container_contents_list;
	getContents(container_contents_list, corpse);
	int num = numInList(container_contents_list);
	for (int i = 0x00; i < num; i++) {
		obj item_from_corpse = container_contents_list[i];
		if (isHair(item_from_corpse)) {
			deleteObject(item_from_corpse);
		} else {
			int has_crystal_var = teleport(item_from_corpse, getLocation(corpse));
		}
	}
	deleteObject(corpse);
	return();
}

function int is_player_corpse(obj Q68D) {
	if (getObjType(item_obj) == 0x2006) {
		return(0x01);
	}
	return(0x00);
}

function int get_summon_delay_ticks(obj it, obj caster, int Q5UZ, obj target) {
	int Q4NC = 0x04 * (0x3C + getSkillLevel(caster, 0x19) * 0x03);
	return(Q4NC);
}

function int Q4CT(obj caster, obj corpse) {
	loc Q4AO = getLocation(caster);
	loc Q4EE = getLocation(corpse);
	int Q4IJ = getDistanceInTiles(getLocation(caster), getLocation(corpse));
	if (Q4IJ > 0x05) {
		return(0x00);
	}
	if (!is_player_corpse(corpse)) {
		barkTo(caster, caster, "I must use a human corpse.");
		return(0x00);
	}
	return(0x01);
}

function int Q4MH(obj user, obj corpse) {
	loc Q4VS = getLocation(user);
	loc there = Q4VS;
	list Q5DR;
	there = getLocation(corpse);
	faceHere(user, getDirectionInternal(Q4VS, there));
	int Q5UZ = 0x00;
	int Q4NC = get_summon_delay_ticks(this, user, Q5UZ, corpse);
	int Q68G = 0x021D;
	obj daemon = createGlobalNPCAt(Q68G, there, 0x00);
	if (daemon == NULL()) {
		barkTo(user, user, "Something is in the way.");
		return(0x00);
	}
	doLocAnimation(there, 0x3728, 0x0A, 0x0A, 0x00, 0x00);
	doLocAnimation(there, 0x3728, 0x08, 0x14, 0x00, 0x00);
	attachScript(daemon, "destcrea");
	int Q5NC = initialize_pet_with_boss(daemon, user, 0x64, 0x01);
	disperse_corpse_contents(corpse);
	faceHere(daemon, getDirectionInternal(there, Q4VS));
	callback(daemon, Q4NC, 0x08);
	return(0x01);
}

trigger creation {
	setObjVar(this, "lookAtText", "Wand of Necromancy");
	return(0x01);
}

trigger use {
	if (!isEditing(user)) {
		return(0x00);
	}
	if (!isValid(user)) {
		return(0x00);
	}
	if (getTopmostContainer(this) != user) {
		return(0x00);
	}
	targetObj(user, this);
	return(0x00);
}

trigger targetobj {
	if (usedon == NULL()) {
		return(0x00);
	}
	if (!isEditing(user)) {
		return(0x00);
	}
	if (getTopmostContainer(this) != user) {
		return(0x00);
	}
	if (Q4CT(user, usedon)) {
		int Q527 = Q4MH(user, usedon);
	}
	return(0x00);
}
