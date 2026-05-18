inherits identify;

member list seen_by;

forward void track_looker(obj owner);

forward int has_seen_item(obj looker);

trigger lookedat {
	if (hasObjVar(this, "owner")) {
		obj owner = getObjVar(this, "owner");
		track_looker(owner);
	}
	string name;
	name = get_item_description(this);
	if (hasObjVar(this, "beenIdentified")) {
		if (has_seen_item(looker) > 0x00) {
			string Q54S = getObjVar(this, "MagicItemName");
			name = Q54S;
			if (hasObjVar(this, "charges")) {
				int charges = getObjVar(this, "charges");
				if (charges > 0x00) {
					name = Q54S + "  charges: " + charges;
				}
			}
		}
	}
	barkTo(this, looker, name);
	return(0x00);
}

trigger creation {
	setObjVar(this, "lookAtText", get_item_description(this));
	return(0x00);
}

function void track_looker(obj owner) {
	if (isInList(seen_by, player)) {
		for (int list_index = 0x00; list_index < numInList(seen_by); list_index++) {
			obj current_player = seen_by[list_index];
			if (player == current_player) {
				return();
			}
		}
	} else {
		appendToList(seen_by, player);
	}
	if (numInList(seen_by) > 0x04) {
		removeItem(seen_by, 0x05);
	}
	return();
}

function int has_seen_item(obj looker) {
	for (int list_index = 0x00; list_index < numInList(seen_by); list_index++) {
		obj current_player = seen_by[list_index];
		if (looker == current_player) {
			return(0x01);
		}
	}
	return(0x00);
}
