inherits identify;

member list Q5HU;

forward void Q45W(obj Q4GA);

forward int Q4ZD(obj looker);

trigger lookedat {
	if (hasObjVar(this, "owner")) {
		obj Q4GA = getObjVar(this, "owner");
		Q45W(Q4GA);
	}
	string name;
	name = get_item_description(this);
	if (hasObjVar(this, "beenIdentified")) {
		if (Q4ZD(looker) > 0x00) {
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

function void Q45W(obj Q4GA) {
	if (isInList(Q5HU, Q4GA)) {
		for (int list_index = 0x00; list_index < numInList(Q5HU); list_index++) {
			obj current_player = Q5HU[list_index];
			if (Q4GA == current_player) {
				return();
			}
		}
	} else {
		appendToList(Q5HU, Q4GA);
	}
	if (numInList(Q5HU) > 0x04) {
		removeItem(Q5HU, 0x05);
	}
	return();
}

function int Q4ZD(obj looker) {
	for (int list_index = 0x00; list_index < numInList(Q5HU); list_index++) {
		obj current_player = Q5HU[list_index];
		if (looker == current_player) {
			return(0x01);
		}
	}
	return(0x00);
}
