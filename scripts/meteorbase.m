inherits spelskil;

member list Q5HT;

member obj Q57L;

function int apply_meteor_swarm(obj user, loc place) {
	int hit = 0x00;
	int damage;
	loc caster_loc = getLocation(user);
	faceHere(user, getDirectionInternal(caster_loc, place));
	list nearby_mobs;
	clearList(Q5HT);
	int crime_reported = 0x00;
	Q57L = user;
	getMobsInRange(nearby_mobs, place, 0x02);
	beginSequence();
	for (int x = 0x00; x < numInList(nearby_mobs); x++) {
		obj mob = nearby_mobs[x];
		if (is_valid_spell_target(mob)) {
			hit = 0x01;
			if (hasScript(mob, "reflctor")) {
				doMobAnimation(mob, 0x36B0, 0x0A, 0x0A, 0x00, 0x00);
				int damage = apply_spell_damage(this, user, user, 0x04, 0x01);
			} else {
				int delay_ticks;
				sfx(caster_loc, 0x0160, 0x00);
				doMissile_Mob2Mob(user, mob, 0x36D4, 0x07, 0x00, 0x01);
				if ((getDistanceInTiles(caster_loc, place)) > 0x06) {
					delay_ticks = 0x02;
				} else {
					delay_ticks = 0x01;
				}
				callback(this, delay_ticks, 0x19);
				appendToList(Q5HT, mob);
				if (!crime_reported) {
					crime_reported = 0x01;
					handle_pvp_crime_report(Q57L, mob, 0x02, 0x00);
				}
			}
		}
	}
	endSequence(0x01);
	trigger_mana_drain_if_enabled(this, hit);
	return(hit);
}

trigger callback(0x19) {
	int Q527 = apply_circle_damage(0x02, this, Q57L, Q5HT, 0x04);
	trigger_mana_drain(this);
	return(0x00);
}
