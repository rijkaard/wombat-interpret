inherits spelskil;

function void display_object_info(obj usedon, obj user) {
	if (!isEditing(user)) {
		return();
	}
	systemMessage(user, getName(usedon));
	systemMessage(user, "Loc=<" + getLocation(usedon) + ">");
	int num;
	int weapon_damage_sides;
	int mod;
	int weapon_damage_bonus;
	if (isContainer(usedon)) {
		int given_item = openContainer(user, usedon);
		list container_contents_list;
		getContents(container_contents_list, usedon);
		systemMessage(user, "# Items contained=" + numInList(container_contents_list));
	}
	if (isMobile(usedon)) {
		systemMessage(user, "Notoriety=" + getNotoriety(usedon));
		systemMessage(user, "Fame=" + getFame(usedon));
		systemMessage(user, "Karma=" + getKarma(usedon));
		getWeaponClass(usedon, num, weapon_damage_sides, mod, weapon_damage_bonus);
		systemMessage(user, "NaturalWC=" + num + "d" + weapon_damage_sides + "+" + mod);
		int s;
		int d;
		int i;
		s = getRealStat(usedon, 0x00);
		d = getRealStat(usedon, 0x01);
		i = getRealStat(usedon, 0x02);
		systemMessage(user, "Stats=" + s + "s " + d + "d " + i + "i  Total=" + (s + d + i));
		s = getStatMod(usedon, 0x00);
		d = getStatMod(usedon, 0x01);
		i = getStatMod(usedon, 0x02);
		systemMessage(user, "StatMods=" + s + "s " + d + "d " + i + "i  Total=" + (s + d + i));
		systemMessage(user, "Skill Total=" + getSkillTotal(usedon));
		int total_skill_mods = 0x00;
		for (i = 0x00; i < 0x2E; i++) {
			mod = getSkillMod(usedon, i);
			if (mod > 0x00) {
				total_skill_mods = total_skill_mods + mod;
				systemMessage(user, "#" + i + ": " + getSkillName(i) + " mod=" + mod);
			}
		}
		systemMessage(user, "Total skill mods=" + total_skill_mods);
	} else {
		systemMessage(user, "Type=" + getObjType(usedon));
		int hair_hue_offset = getHue(usedon);
		if (hair_hue_offset != 0x00) {
			systemMessage(user, "Hue=" + hair_hue_offset);
		}
	}
	systemMessage(user, "Value=" + getValue(usedon));
	systemMessage(user, "Weight=" + getWeight(usedon));
	if (isWeapon(usedon)) {
		getWeaponClass(usedon, num, weapon_damage_sides, mod, weapon_damage_bonus);
		systemMessage(user, "WC=" + num + "d" + weapon_damage_sides + "+" + mod);
		systemMessage(user, "AC=" + getCurArmorClass(usedon));
		systemMessage(user, "HP=(" + getWeaponCurHP(usedon) + "/" + getWeaponMaxHP(usedon) + ")");
		systemMessage(user, "Speed=" + getWeaponSpeed(usedon));
		systemMessage(user, "Eqpos=" + getEquipSlot(usedon));
		return();
	}
	return();
}

trigger use {
	targetObj(user, this);
	return(0x01);
}

trigger lookedat {
	display_object_info(this, looker);
	return(0x01);
}

trigger oortargetobj {
	display_object_info(usedon, user);
	return(0x00);
}
