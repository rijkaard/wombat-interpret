inherits sndfx;

member obj subject;

member loc portcullis_loc_1;

member loc portcullis_loc_2;

member loc earth_loc;

member loc fire_loc;

member loc wind_loc;

member loc water_loc;

member obj earth_marker;

member obj fire_marker;

member obj wind_marker;

member obj water_marker;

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
	earth_loc = 0x0470, 0x08B6, 0x14;
	fire_loc = 0x046D, 0x08B9, 0x14;
	wind_loc = 0x046A, 0x08B6, 0x14;
	water_loc = 0x046D, 0x08B3, 0x14;
	getObjectsAt(nearby_objects, earth_loc);
	for (int i = 0x00; i < numInList(nearby_objects); i++) {
		obj_type = getObjType(nearby_objects[i]);
		if (obj_type == 0x0F0E) {
			obj earth = nearby_objects[i];
			success++;
		}
	}
	clearList(nearby_objects);
	getObjectsAt(nearby_objects, fire_loc);
	for (i = 0x00; i < numInList(nearby_objects); i++) {
		obj_type = getObjType(nearby_objects[i]);
		if (obj_type == 0x1F2B) {
			obj fire = nearby_objects[i];
			success++;
		}
	}
	getObjectsAt(nearby_objects, wind_loc);
	for (i = 0x00; i < numInList(nearby_objects); i++) {
		obj_type = getObjType(nearby_objects[i]);
		if (obj_type == 0x19B8) {
			obj wind = nearby_objects[i];
			success++;
		}
	}
	clearList(nearby_objects);
	getObjectsAt(nearby_objects, water_loc);
	for (i = 0x00; i < numInList(nearby_objects); i++) {
		obj_type = getObjType(nearby_objects[i]);
		if (obj_type == 0x0FFA) {
			obj water = nearby_objects[i];
			success++;
		}
	}
	if (success >= 0x04) {
		deleteObject(earth);
		earth_marker = createGlobalObjectAt(0x1ECD, earth_loc);
		deleteObject(fire);
		fire_marker = createGlobalObjectAt(0x1ECD, fire_loc);
		deleteObject(wind);
		wind_marker = createGlobalObjectAt(0x1ECD, wind_loc);
		deleteObject(water);
		water_marker = createGlobalObjectAt(0x1ECD, water_loc);
		return(0x01);
	}
	return(0x00);
}

function void open_portcullis() {
	list portcullis;
	portcullis_loc_1 = 0x33, 0x46, 0x00;
	portcullis_loc_2 = 0x33, 0x45, 0x00;
	getObjectsAt(portcullis, portcullis_loc_1);
	for (int i = 0x00; i < numInList(portcullis); i++) {
		int obj_type = getObjType(portcullis[i]);
		if (obj_type == 0x06F6) {
			deleteObject(portcullis[i]);
		}
	}
	clearList(portcullis);
	getObjectsAt(portcullis, portcullis_loc_2);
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
	obj Q5JL = createGlobalObjectAt(0x06F6, portcullis_loc_1);
	obj Q5JM = createGlobalObjectAt(0x06F6, portcullis_loc_2);
	deleteObject(earth_marker);
	deleteObject(fire_marker);
	deleteObject(wind_marker);
	deleteObject(water_marker);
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
