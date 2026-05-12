inherits globals;

function int can_player_unlock_house(obj house, obj Q5HY) {
	obj house_door_object = NULL();
	if (hasObjListVar(house, "myhousedoors")) {
		list doors;
		getObjListVar(doors, house, "myhousedoors");
		if (numInList(doors) > 0x00) {
			house_door_object = doors[0x00];
		}
	} else {
		if (hasObjVar(house, "myhousedoor")) {
			house_door_object = getObjVar(house, "myhousedoor");
		}
	}
	if (house_door_object == NULL()) {
		return(0x00);
	}
	obj key_obj = mobileHasObjWithListObjOfObj(target_player, "whatIUnlock", house_door_object);
	if (key_obj == NULL()) {
		return(0x00);
	}
	return(0x01);
}

function void create_ship_claim_ticket_description(obj Q62K, obj ship, loc where) {
	string desc = "a ship claim ticket";
	loc location_coordinate;
	string location_description;
	int has_location_desc = getLocalizedDesc(location_description, location_coordinate, where, where);
	if (has_location_desc) {
		concat(desc, " from ");
		concat(desc, location_description);
	}
	setObjVar(ticket_object, "lookAtText", desc);
	return();
}

function obj create_ship_claim_ticket(obj ship, loc where) {
	list objects_on_ship;
	getObjectsOnMulti(objects_on_ship, ship);
	if (numInList(objects_on_ship) > 0x00) {
		return(NULL());
	}
	obj ticket = createGlobalObjectAt(0x0EFA, where);
	if (ticket == NULL()) {
		return(NULL());
	}
	setType(ticket, 0x14F2);
	setStatus(ticket, 0x80, 0x01);
	int ship_type = 0x00;
	if (hasObjVar(ship, "myshiptype")) {
		ship_type = getObjVar(ship, "myshiptype");
		setObjVar(ticket, "myshiptype", ship_type);
	}
	if (hasObjVar(ship, "mymultiname")) {
		string ship_name = getObjVar(ship, "mymultiname");
		setObjVar(ticket, "mymultiname", ship_name);
	}
	create_ship_claim_ticket_description(ticket, ship, where);
	setObjVar(ticket, "claimloc", where);
	setObjVar(ticket, "shipobj", ship);
	attachScript(ticket, "shipclaim");
	int put_result = putObjContainer(ship, ticket);
	return(ticket);
}

function void initiate_docking(obj user, obj Q4XN) {
	barkTo(crystal_obj, user, "What ship do you want to dock?");
	targetObj(user, crystal_obj);
	return();
}

trigger speech("*") {
	list Q69B;
	split(Q69B, arg);
	if (isInList(Q69B, "dock")) {
		initiate_docking(speaker, this);
		return(0x00);
	}
	return(0x01);
}

trigger targetobj {
	if (usedon == NULL()) {
		return(0x00);
	}
	if (!isValid(usedon)) {
		return(0x00);
	}
	if (getDistanceInTiles(getLocation(this), getLocation(usedon)) > 0x64) {
		barkTo(this, user, "That is too far away.");
		return(0x00);
	}
	if (isMultiComp(usedon) && (hasObjVar(getMultiSlaveId(usedon), "myshiptype"))) {
		obj ship = getMultiSlaveId(usedon);
		if (can_player_unlock_house(ship, user)) {
			obj Q62K = create_ship_claim_ticket(ship, getLocation(this));
			if (Q62K == NULL()) {
				barkTo(this, user, "I could not dock the ship.");
				barkTo(this, user, "Make sure the deck is clear.");
			} else {
				int Q528 = toMobile(Q62K, user);
				barkTo(this, user, "Here is your claim ticket.  I suggest you store it in your safety deposit box for safety.");
			}
		} else {
			barkTo(this, user, "You must have the key to the ship you wish to dock.");
		}
	} else {
		barkTo(this, user, "That is not a ship!");
	}
	return(0x00);
}
