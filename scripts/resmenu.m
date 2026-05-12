inherits spelskil;

function int check_resurrection_validity(int listindex, obj usedon) {
	if (listindex == 0x00) {
		return(0x00);
	}
	if (!isDead(usedon)) {
		return(0x00);
	}
	if ((!hasObjVar(usedon, "resurrectLocation")) || (!hasObjVar(usedon, "resurrectCaster"))) {
		return(0x00);
	}
	loc Q4VS = getLocation(usedon);
	loc there = getObjVar(usedon, "resurrectLocation");
	obj caster = getObjVar(usedon, "resurrectCaster");
	if (Q4VS != there) {
		systemMessage(usedon, "Thou hast wandered too far from the site of thy resurrection!");
		return(0x00);
	}
	loc target = getLocation(usedon);
	int object_height = getHeight(usedon);
	if (0x07 != canExistAt(target, object_height, 0x01)) {
		systemMessage(usedon, "Thou can not be resurrected there!");
		return(0x00);
	}
	return(0x01);
}

function void clear_resurrect_data(obj usedon) {
	removeObjVar(usedon, "resurrectLocation");
	removeObjVar(usedon, "resurrectCaster");
	removeObjVar(usedon, "resurrectType");
	removeObjVar(usedon, "resurrectDesc");
	return();
}

function void cancel_resurrection_menu(obj usedon) {
	setMobFlag(usedon, 0x02, 0x00);
	clear_resurrect_data(usedon);
	detachScript(usedon, "resmenu");
	return();
}

function void prompt_resurrection_choice(obj usedon) {
	string desc = getObjVar(usedon, "resurrectDesc");
	list menu_options;
	appendToList(menu_options, 0x00);
	appendToList(menu_options, "YES - You choose to try to come back to life now.");
	appendToList(menu_options, 0x01);
	appendToList(menu_options, "NO - You prefer to remain a ghost for now.");
	selectType(usedon, this, 0x2D, desc, menu_options);
	return();
}

trigger creation {
	callback(this, 0xB4, 0x7E);
	setMobFlag(this, 0x02, 0x01);
	prompt_resurrection_choice(this);
	return(0x01);
}

trigger logout {
	cancel_resurrection_menu(this);
	return(0x01);
}

trigger objectloaded {
	cancel_resurrection_menu(this);
	return(0x01);
}

trigger online {
	cancel_resurrection_menu(this);
	return(0x01);
}

trigger callback(0x7E) {
	cancel_resurrection_menu(this);
	return(0x01);
}

trigger typeselected(0x2D) {
	if (!check_resurrection_validity(listindex, user)) {
		cancel_resurrection_menu(this);
		return(0x01);
	}
	int Q65M = getObjVar(this, "resurrectType");
	switch(objtype) {
	case 0x00
		sfx(getLocation(user), 0x0214, 0x00);
		int Q527 = resurrect(user, 0x00);
		if (Q65M > 0x00) {
			setCurHP(user, 0x0A);
			if (Q65M > 0x01) {
				if (isInArea("heal", getLocation(this), 0x00)) {
					setCurHP(user, getMaxHP(user));
					setCurFatigue(user, getMaxFatigue(user));
				}
			}
		}
		callback(this, 0x00, 0x48);
		break;
	case 0x01
		default
		break;
	}
	cancel_resurrection_menu(this);
	return(0x01);
}
