inherits sndfx;

member obj subject;

member loc Q5JJ;

member loc Q5JK;

member loc Q5HH;

member loc Q5HI;

member loc Q5HJ;

member loc Q5HK;

member obj Q4WE;

member obj Q4WF;

member obj Q4WG;

member obj Q4WH;

forward int check_elements_placed();

forward void open_portcullis();

forward void spawn_daemon();

trigger speech("Relvinian") {
	list Q5HT;
	setObjVar(speaker, "spokeName", 0x01);
	getMobsAt(Q5HT, getLocation(this));
	for (int i = 0x00; i < numInList(Q5HT); i++) {
		if (hasObjVar(Q5HT[i], "spokeName")) {
			removeObjVar(Q5HT[i], "spokeName");
			subject = Q5HT[i];
			callback(this, 0x01, 0x2F);
			return(0x00);
		}
	}
	if (isValid(speaker)) {
		removeObjVar(speaker, "spokeName");
	}
	return(0x00);
}

trigger speech("relvinian") {
	list Q5HT;
	setObjVar(speaker, "spokeName", 0x01);
	getMobsAt(Q5HT, getLocation(this));
	for (int i = 0x00; i < numInList(Q5HT); i++) {
		if (hasObjVar(Q5HT[i], "spokeName")) {
			removeObjVar(Q5HT[i], "spokeName");
			subject = Q5HT[i];
			callback(this, 0x01, 0x2F);
			return(0x00);
		}
	}
	if (isValid(speaker)) {
		removeObjVar(speaker, "spokeName");
	}
	return(0x00);
}

trigger speech("RELVINIAN") {
	list Q5HT;
	setObjVar(speaker, "spokeName", 0x01);
	getMobsAt(Q5HT, getLocation(this));
	for (int i = 0x00; i < numInList(Q5HT); i++) {
		if (hasObjVar(Q5HT[i], "spokeName")) {
			removeObjVar(Q5HT[i], "spokeName");
			subject = Q5HT[i];
			callback(this, 0x01, 0x2F);
			return(0x00);
		}
	}
	if (isValid(speaker)) {
		removeObjVar(speaker, "spokeName");
	}
	return(0x00);
}

trigger callback(0x2F) {
	if (check_elements_placed() == 0x01) {
		open_portcullis();
	} else {
		spawn_daemon();
	}
	return(0x00);
}

function int check_elements_placed() {
	list nearby_objects;
	int success = 0x00;
	int obj_type;
	Q5HH = 0x0470, 0x08B6, 0x14;
	Q5HI = 0x046D, 0x08B9, 0x14;
	Q5HJ = 0x046A, 0x08B6, 0x14;
	Q5HK = 0x046D, 0x08B3, 0x14;
	getObjectsAt(nearby_objects, Q5HH);
	for (int i = 0x00; i < numInList(nearby_objects); i++) {
		obj_type = getObjType(nearby_objects[i]);
		if (obj_type == 0x0F0E) {
			obj earth = nearby_objects[i];
			success++;
		}
	}
	clearList(nearby_objects);
	getObjectsAt(nearby_objects, Q5HI);
	for (i = 0x00; i < numInList(nearby_objects); i++) {
		obj_type = getObjType(nearby_objects[i]);
		if (obj_type == 0x1F2B) {
			obj fire = nearby_objects[i];
			success++;
		}
	}
	getObjectsAt(nearby_objects, Q5HJ);
	for (i = 0x00; i < numInList(nearby_objects); i++) {
		obj_type = getObjType(nearby_objects[i]);
		if (obj_type == 0x19B8) {
			obj wind = nearby_objects[i];
			success++;
		}
	}
	clearList(nearby_objects);
	getObjectsAt(nearby_objects, Q5HK);
	for (i = 0x00; i < numInList(nearby_objects); i++) {
		obj_type = getObjType(nearby_objects[i]);
		if (obj_type == 0x0FFA) {
			obj water = nearby_objects[i];
			success++;
		}
	}
	if (success >= 0x04) {
		deleteObject(earth);
		Q4WE = createGlobalObjectAt(0x1ECD, Q5HH);
		deleteObject(fire);
		Q4WF = createGlobalObjectAt(0x1ECD, Q5HI);
		deleteObject(wind);
		Q4WG = createGlobalObjectAt(0x1ECD, Q5HJ);
		deleteObject(water);
		Q4WH = createGlobalObjectAt(0x1ECD, Q5HK);
		return(0x01);
	}
	return(0x00);
}

function void open_portcullis() {
	list portcullis;
	Q5JJ = 0x33, 0x46, 0x00;
	Q5JK = 0x33, 0x45, 0x00;
	getObjectsAt(portcullis, Q5JJ);
	for (int i = 0x00; i < numInList(portcullis); i++) {
		int obj_type = getObjType(portcullis[i]);
		if (obj_type == 0x06F6) {
			deleteObject(portcullis[i]);
		}
	}
	clearList(portcullis);
	getObjectsAt(portcullis, Q5JK);
	for (i = 0x00; i < numInList(portcullis); i++) {
		obj_type = getObjType(portcullis[i]);
		if (obj_type == 0x06F6) {
			deleteObject(portcullis[i]);
		}
	}
	callback(this, 0x012C, 0x1B);
	return();
}

trigger callback(0x1B) {
	obj Q5JL = createGlobalObjectAt(0x06F6, Q5JJ);
	obj Q5JM = createGlobalObjectAt(0x06F6, Q5JK);
	deleteObject(Q4WE);
	deleteObject(Q4WF);
	deleteObject(Q4WG);
	deleteObject(Q4WH);
	return(0x00);
}

function void spawn_daemon() {
	int delay;
	loc spawn_loc = 0x2E, 0x4D, 0x00;
	doLocAnimation(spawn_loc, 0x3728, 0x08, 0x14, 0x00, 0x00);
	obj daemon = createGlobalNPCAt(0x022F, spawn_loc, 0x00);
	sfx(spawn_loc, 0x0216, 0x00);
	setType(daemon, 0x0A);
	attachScript(daemon, "destcrea");
	delay = 0x0384;
	callback(daemon, delay, 0x08);
	doDamage(subject, daemon, 0x00);
	return();
}
