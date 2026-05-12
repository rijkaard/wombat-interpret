inherits spelskil;

function int apply_harm(obj user, obj usedon, int Q5NM) {
	int hit = 0x00;
	if (is_valid_spell_target(usedon)) {
		hit = 0x01;
		loc caster_loc = getLocation(user);
		loc there = getLocation(usedon);
		faceHere(user, getDirectionInternal(caster_loc, there));
		doMobAnimation(usedon, 0x374A, 0x0A, 0x0F, 0x00, 0x00);
		sfx(there, 0x01F1, 0x00);
		int damage = apply_spell_damage(this, user, usedon, 0x01, reverse);
		handle_pvp_crime_report(user, usedon, 0x02, reverse);
	}
	trigger_mana_drain(this);
	return(hit);
}
