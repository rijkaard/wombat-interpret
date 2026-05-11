inherits globals;

function obj get_corpse_controller() {
	if (!hasObjVar(this, "controller")) {
		return(NULL());
	}
	obj owner = getObjVar(this, "controller");
	return(owner);
}

trigger use {
	int given_item = addToObjVarListSet(this, "users", getName(user));
	return(0x01);
}

trigger death {
	obj Q4GR = corpse;
	int Q4ED = getCorpseBodyType(this);
	if ((Q4ED == 0x0190) || (Q4ED == 0x0191)) {
		if (attacker != NULL()) {
			setObjVar(this, "murderer", getName(attacker));
		}
		setObjVar(this, "nameVar", getName(Q4GR));
	}
	if (isPlayer(Q4GR)) {
		setObjVar(this, "controller", Q4GR);
		if (hasObjVar(Q4GR, "crimeVictimList")) {
			removeObjVar(Q4GR, "crimeVictimList");
			setCriminal(Q4GR, 0x01E0);
			setObjVar(this, "criminal", 0x01);
		}
	}
	copyObjVar(this, Q4GR, "murderCount");
	copyObjVar(this, Q4GR, "criminal");
	copyObjVar(this, Q4GR, "crimeVictimList");
	copyObjVar(this, Q4GR, "lawfullyDamaged");
	copyObjVar(this, Q4GR, "aggressionVictimList");
	copyObjVar(this, Q4GR, "opposingGuilds");
	copyObjVar(this, Q4GR, "guildstoneId");
	copyObjVar(this, Q4GR, "guildType");
	return(0x01);
}

function void check_corpse_decay_health(obj user) {
	int corpse_body_type = getCorpseBodyType(this);
	if ((corpse_body_type == 0x0190) || (corpse_body_type == 0x0191)) {
		receiveUnhealthyActionFrom(this, user);
	}
	return();
}

trigger objaccess(0x04) {
	if (this == usedon) {
		return(0x01);
	}
	check_corpse_decay_health(user);
	return(0x01);
}

trigger objaccess(0x08) {
	if (this == usedon) {
		return(0x01);
	}
	check_corpse_decay_health(user);
	return(0x01);
}
