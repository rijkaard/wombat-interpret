inherits spelskil;

function int Q4M2(obj user, obj usedon) {
	int Q5NC = 0x00;
	if (can_resurrect_target(user, usedon)) {
		loc Q4VS = getLocation(user);
		loc there = getLocation(usedon);
		faceHere(user, getDirectionInternal(Q4VS, there));
		doMobAnimation(usedon, 0x376A, 0x09, 0x20, 0x00, 0x00);
		sfx(there, 0x0214, 0x00);
		int Q527 = apply_spell_notoriety(user, usedon, 0x00, this);
		Q5NC = 0x01;
		setup_resurrection(user, usedon, 0x00, "It is possible for you to be resurrected now. Do you wish to try?");
	}
	trigger_mana_drain(this);
	return(Q5NC);
}
