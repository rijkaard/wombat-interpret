inherits spelskil;

member obj spell_obj;

function void end_casting_sequence(obj it) {
	setMobFlag(this, 0x02, 0x00);
	detachScript(it, "casting");
	return();
}

trigger creation {
	spell_obj = getObjVar(this, "spellObj");
	removeObjVar(this, "spellObj");
	setMobFlag(this, 0x02, 0x01);
	return(0x01);
}

trigger callback(0x80) {
	list Q5A8;
	appendToList(Q5A8, this);
	message(spell_obj, "castspell", Q5A8);
	end_casting_sequence(this);
	return(0x00);
}

trigger callback(0x82) {
	animate_spell_casting(this, 0x01);
	shortcallback(this, 0x04, 0x82);
	return(0x01);
}

trigger washit {
	int Q4IB = (get_spell_circle(spell_obj) - 0x01) * 0x03E8 / 0x07;
	Q4IB = Q4IB + damamt * 0x14;
	int Q5NC = getSkillSuccessChance(this, 0x19, Q4IB, 0x28) - random(0x00, 0x03E7);
	if (Q5NC <= 0x00) {
		systemMessage(this, "Your concentration is disturbed, thus ruining thy spell.");
		end_casting_sequence(this);
		return(0x01);
	}
	return(0x01);
}
