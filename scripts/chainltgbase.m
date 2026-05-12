inherits spelskil;

member list Q5HT;

member obj Q57L;

member int Q5NQ;

function int apply_chain_lightning(obj user, loc place) {
	int hit = 0x00;
	loc caster_loc = getLocation(user);
	faceHere(user, getDirectionInternal(caster_loc, place));
	clearList(Q5HT);
	list nearby_mobs;
	getMobsInRange(nearby_mobs, place, 0x02);
	int mob_count = numInList(nearby_mobs);
	beginSequence();
	Q57L = user;
	Q5NQ = 0x00;
	int crime_reported = 0x00;
	for (int x = 0x00; x < mob_count; x++) {
		obj mob = nearby_mobs[x];
		if (is_valid_spell_target(mob)) {
			if (hasScript(mob, "reflctor")) {
				doLightning(user);
				detachScript(mob, "reflctor");
				int damage = apply_spell_damage(this, Q57L, Q57L, 0x02, 0x01);
				if (!crime_reported) {
					crime_reported = 0x01;
					handle_pvp_crime_report(user, mob, 0x02, 0x00);
				}
			} else {
				hit = 0x01;
				doLightning(mob);
				if (!crime_reported) {
					crime_reported = 0x01;
					handle_pvp_crime_report(user, mob, 0x02, 0x00);
				}
				callback(this, 0x01, 0x19);
				appendToList(Q5HT, mob);
			}
		}
	}
	endSequence(0x01);
	sfx(place, 0x29, 0x00);
	trigger_mana_drain_if_enabled(this, hit);
	return(hit);
}

trigger callback(0x19) {
	int Q527 = apply_circle_damage(0x02, this, Q57L, Q5HT, 0x02);
	trigger_mana_drain(this);
	return(0x00);
}
