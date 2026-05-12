inherits spelskil;

function int summon_water_elemental(obj user) {
	int success = 0x00;
	int duration;
	loc user_loc = getLocation(user);
	loc there = find_summon_location(user);
	if (!isInMap(there)) {
		display_spell_fizzle_effect(user);
		systemMessage(user, "There is no room to summon that here.");
	} else {
		faceHere(user, getDirectionInternal(user_loc, there));
		list loc_objects;
		getObjectsAt(loc_objects, there);
		if (hasObjVar(this, "magicItemModifier")) {
			int item_modifier = getObjVar(this, "magicItemModifier");
			duration = 0x06 * item_modifier;
		} else {
			if (getSkillLevel(user, 0x19) < 0x0A) {
				duration = 0x14;
			} else {
				duration = 0x14 * getSkillLevel(user, 0x19) / 0x05;
			}
		}
		obj water = createGlobalNPCAt(0x0257, there, 0x00);
		if (water != NULL()) {
			doLocAnimation(there, 0x3728, 0x0A, 0x0A, 0x00, 0x00);
			sfx(there, 0x0217, 0x00);
			setType(water, 0x10);
			animateMobile(water, 0x0C, 0x0F, 0x01, 0x00, 0x00);
			attachScript(water, "destcrea");
			setObjVar(water, "summonDifficulty", 0x02EE);
			int pet_init_result = initialize_pet_with_boss(water, user, 0x64, 0x01);
			callback(water, duration, 0x08);
			success = 0x01;
		} else {
			bark(user, "Whoops...something got in the way.");
		}
	}
	trigger_mana_drain(this);
	return(success);
}
