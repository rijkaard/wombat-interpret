inherits itemmanip;

forward void attempt_tailoring();

forward void create_garment();

forward void handle_tailoring_failure();

member obj Q62D;

member obj Q5UC;

member int Q5C5;

member int Q55M;

member int Q55S;

member int Q55N;

member int Q5UA;

trigger use {
	if (hasObjVar(this, "inUse")) {
		systemMessage(user, "Someone else is using that.");
		return(0x00);
	} else {
		setObjVar(this, "inUse", 0x00);
		callback(this, 0x3C, 0x1B);
	}
	systemMessage(user, "What cloth shall I use this sewing kit on?");
	targetObj(user, this);
	return(0x01);
}

trigger targetobj {
	if (usedon == NULL()) {
		if (hasObjVar(this, "inUse")) {
			removeObjVar(this, "inUse");
		}
		return(0x00);
	}
	Q62D = user;
	Q5UC = usedon;
	int Q4Q1;
	int Q66S = getObjType(usedon);
	switch(Q66S) {
	case 0x0F95
	case 0x0F96
	case 0x0F97
	case 0x0F98
	case 0x0F99
	case 0x0F9A
	case 0x0F9B
	case 0x0F9C
		if (isAtHome(usedon)) {
			systemMessage(user, "That cloth belongs to someone else.");
			if (hasObjVar(this, "inUse")) {
				removeObjVar(this, "inUse");
			}
			return(0x00);
		}
		if (hasObjVar(Q5UC, "inUse")) {
			systemMessage(user, "Someone else is using that cloth.");
			if (hasObjVar(this, "inUse")) {
				removeObjVar(this, "inUse");
			}
			return(0x00);
		} else {
			setObjVar(Q5UC, "inUse", 0x01);
			attachscript(Q5UC, "removeinuse");
			callback(Q5UC, 0x3C, 0x1B);
		}
		Q4Q1 = getResource(Q55M, Q5UC, "cloth", 0x03, 0x02);
		if (Q55M > 0x00) {
			Q55N = 0x01;
			Q5UA = getHue(Q5UC);
			list Q4DM = 0x1517, "shirts", 0x1539, "pants", 0x153D, "misc";
			selectType(Q62D, this, 0x11, "Choose a category.", Q4DM);
		} else {
			bark(user, "There's no cloth on that");
			if (hasObjVar(Q5UC, "inUse")) {
				removeObjVar(Q5UC, "inUse");
			}
			if (hasObjVar(this, "inUse")) {
				removeObjVar(this, "inUse");
			}
			return(0x00);
		}
		break;
	case 0x175D
	case 0x175E
	case 0x175F
	case 0x1760
	case 0x1761
	case 0x1762
	case 0x1763
	case 0x1764
	case 0x1765
	case 0x1766
	case 0x1767
	case 0x1768
		if (isAtHome(usedon)) {
			systemMessage(user, "That cloth belongs to someone else.");
			if (hasObjVar(this, "inUse")) {
				removeObjVar(this, "inUse");
			}
			return(0x00);
		}
		if (hasObjVar(Q5UC, "inUse")) {
			systemMessage(user, "Someone else is using that cloth.");
			if (hasObjVar(this, "inUse")) {
				removeObjVar(this, "inUse");
			}
			return(0x00);
		} else {
			setObjVar(Q5UC, "inUse", 0x01);
			attachscript(Q5UC, "removeinuse");
			callback(Q5UC, 0x3C, 0x1B);
		}
		Q4Q1 = getResource(Q55M, Q5UC, "cloth", 0x03, 0x02);
		if (Q55M > 0x00) {
			Q55N = 0x01;
			Q5UA = getHue(Q5UC);
			list cloth = 0x1517, "shirts", 0x1539, "pants", 0x153D, "misc", 0x0F95, "bolt of cloth";
			selectType(Q62D, this, 0x11, "Choose a category.", cloth);
		} else {
			bark(user, "There's no cloth on that");
			if (hasObjVar(Q5UC, "inUse")) {
				removeObjVar(Q5UC, "inUse");
			}
			if (hasObjVar(this, "inUse")) {
				removeObjVar(this, "inUse");
			}
			return(0x00);
		}
		break;
	case 0x1067
	case 0x1068
	case 0x1081
	case 0x1082
	case 0x1078
	case 0x1079
		if (isAtHome(usedon)) {
			systemMessage(user, "That leather belongs to someone else.");
			if (hasObjVar(this, "inUse")) {
				removeObjVar(this, "inUse");
			}
			return(0x00);
		}
		if (hasObjVar(Q5UC, "inUse")) {
			systemMessage(user, "Someone else is using that leather.");
			if (hasObjVar(this, "inUse")) {
				removeObjVar(this, "inUse");
			}
			return(0x00);
		} else {
			setObjVar(Q5UC, "inUse", 0x01);
			attachscript(Q5UC, "removeinuse");
			callback(Q5UC, 0x3C, 0x1B);
		}
		Q4Q1 = getResource(Q55M, Q5UC, "leather", 0x03, 0x02);
		if (Q55M > 0x00) {
			Q55N = 0x00;
			list leather = 0x1710, "footwear", 0x13CC, "leather armor", 0x13DB, "studded armor", 0x1C02, "female armor";
			selectType(Q62D, this, 0x12, "Choose a category.", leather);
		} else {
			bark(user, "There's no leather on that");
			if (hasObjVar(Q5UC, "inUse")) {
				removeObjVar(Q5UC, "inUse");
			}
			if (hasObjVar(this, "inUse")) {
				removeObjVar(this, "inUse");
			}
			return(0x00);
		}
		break;
	default
		systemMessage(user, "Can't use a sewing kit on that.");
		if (hasObjVar(this, "inUse")) {
			removeObjVar(this, "inUse");
		}
		break;
	}
	return(0x00);
}

trigger typeselected(0x11) {
	switch(listindex) {
	case 0x01
		list shirts = 0x1517, "Shirt - takes 8 cloth.", 0x1515, "Cloak - takes 14 cloth.", 0x1EFD, "Fancy shirt - takes 8 cloth.", 0x1EFF, "Fancy dress - takes 12 cloth.", 0x1F01, "Plain dress - takes 10 cloth.", 0x1F03, "Robe - takes 16 cloth.";
		selectType(Q62D, this, 0x13, "What kind of shirt?", shirts);
		break;
	case 0x02
		list pants = 0x1539, "Fancy pants - takes 8 cloth.", 0x1537, "Kilt - takes 8 cloth.", 0x1516, "Skirt - takes 10 cloth.";
		selectType(Q62D, this, 0x14, "What kind of pants?", pants);
		break;
	case 0x03
		list misc = 0x1544, "Skullcap - takes 2 cloth.", 0x1540, "Bandana - takes 2 cloth.", 0x1541, "Body sash - takes 4 cloth.", 0x153B, "Half apron - takes 6 cloth.", 0x153D, "Full apron - takes 10 cloth.";
		selectType(Q62D, this, 0x15, "What do you want to make?", misc);
		break;
	case 0x04
		list bolt = 0x0F95, "Bolt of cloth - takes 50 cloth.", 0x0F96, "Bolt of cloth - takes 50 cloth.", 0x0F97, "Bolt of cloth - takes 50 cloth.";
		selectType(Q62D, this, 0x3B, "What do you want to make?", bolt);
		break;
	default
		if (hasObjVar(Q5UC, "inUse")) {
			removeObjVar(Q5UC, "inUse");
		}
		if (hasObjVar(this, "inUse")) {
			removeObjVar(this, "inUse");
		}
		return(0x00);
		break;
	}
	return(0x00);
}

trigger typeselected(0x13) {
	Q5C5 = objtype;
	switch(objtype) {
	case 0x1517
	case 0x1EFD
		Q55S = 0x08;
		break;
	case 0x1F01
		Q55S = 0x0A;
		break;
	case 0x1EFF
		Q55S = 0x0C;
		break;
	case 0x1515
		Q55S = 0x0E;
		break;
	case 0x1F03
		Q55S = 0x10;
		break;
	default
		if (hasObjVar(Q5UC, "inUse")) {
			removeObjVar(Q5UC, "inUse");
		}
		if (hasObjVar(this, "inUse")) {
			removeObjVar(this, "inUse");
		}
		return(0x00);
		break;
	}
	int Q4Q1 = getResource(Q55M, Q5UC, "cloth", 0x03, 0x02);
	if (Q55S > Q55M) {
		barkTo(Q5UC, Q62D, "There's not enough material to make this.");
		if (hasObjVar(Q5UC, "inUse")) {
			removeObjVar(Q5UC, "inUse");
		}
		if (hasObjVar(this, "inUse")) {
			removeObjVar(this, "inUse");
		}
		return(0x00);
	}
	attempt_tailoring();
	if (hasObjVar(Q5UC, "inUse")) {
		removeObjVar(Q5UC, "inUse");
	}
	if (hasObjVar(this, "inUse")) {
		removeObjVar(this, "inUse");
	}
	return(0x00);
}

trigger typeselected(0x14) {
	Q5C5 = objtype;
	switch(objtype) {
	case 0x1539
	case 0x1537
		Q55S = 0x08;
		break;
	case 0x1516
		Q55S = 0x0A;
		break;
	default
		if (hasObjVar(Q5UC, "inUse")) {
			removeObjVar(Q5UC, "inUse");
		}
		if (hasObjVar(this, "inUse")) {
			removeObjVar(this, "inUse");
		}
		return(0x00);
		break;
	}
	int Q4Q1 = getResource(Q55M, Q5UC, "cloth", 0x03, 0x02);
	if (Q55S > Q55M) {
		barkTo(Q5UC, Q62D, "There's not enough material to make this.");
		if (hasObjVar(Q5UC, "inUse")) {
			removeObjVar(Q5UC, "inUse");
		}
		if (hasObjVar(this, "inUse")) {
			removeObjVar(this, "inUse");
		}
		return(0x00);
	}
	attempt_tailoring();
	if (hasObjVar(Q5UC, "inUse")) {
		removeObjVar(Q5UC, "inUse");
	}
	if (hasObjVar(this, "inUse")) {
		removeObjVar(this, "inUse");
	}
	return(0x00);
}

trigger typeselected(0x15) {
	Q5C5 = objtype;
	switch(objtype) {
	case 0x1544
	case 0x1540
		Q55S = 0x02;
		break;
	case 0x1541
		Q55S = 0x04;
		break;
	case 0x153B
		Q55S = 0x06;
		break;
	case 0x153D
		Q55S = 0x0A;
		break;
	default
		if (hasObjVar(Q5UC, "inUse")) {
			removeObjVar(Q5UC, "inUse");
		}
		if (hasObjVar(this, "inUse")) {
			removeObjVar(this, "inUse");
		}
		return(0x00);
		break;
	}
	int Q4Q1 = getResource(Q55M, Q5UC, "cloth", 0x03, 0x02);
	if (Q55S > Q55M) {
		barkTo(Q5UC, Q62D, "There's not enough material to make this.");
		if (hasObjVar(Q5UC, "inUse")) {
			removeObjVar(Q5UC, "inUse");
		}
		if (hasObjVar(this, "inUse")) {
			removeObjVar(this, "inUse");
		}
		return(0x00);
	}
	attempt_tailoring();
	if (hasObjVar(Q5UC, "inUse")) {
		removeObjVar(Q5UC, "inUse");
	}
	if (hasObjVar(this, "inUse")) {
		removeObjVar(this, "inUse");
	}
	return(0x00);
}

trigger typeselected(0x3B) {
	Q5C5 = objtype;
	switch(objtype) {
	case 0x0F95
	case 0x0F96
	case 0x0F97
		Q55S = 0x32;
		break;
	default
		if (hasObjVar(Q5UC, "inUse")) {
			removeObjVar(Q5UC, "inUse");
		}
		if (hasObjVar(this, "inUse")) {
			removeObjVar(this, "inUse");
		}
		return(0x00);
		break;
	}
	int Q4Q1 = getResource(Q55M, Q5UC, "cloth", 0x03, 0x02);
	if (Q55S > Q55M) {
		barkTo(Q5UC, Q62D, "There's not enough material to make this.");
		if (hasObjVar(Q5UC, "inUse")) {
			removeObjVar(Q5UC, "inUse");
		}
		if (hasObjVar(this, "inUse")) {
			removeObjVar(this, "inUse");
		}
		return(0x00);
	}
	attempt_tailoring();
	if (hasObjVar(Q5UC, "inUse")) {
		removeObjVar(Q5UC, "inUse");
	}
	if (hasObjVar(this, "inUse")) {
		removeObjVar(this, "inUse");
	}
	return(0x00);
}

trigger typeselected(0x12) {
	switch(listindex) {
	case 0x01
		list Q5SU = 0x170B, "Boots - take 8 leather.", 0x170D, "Sandals - take 4 leather.", 0x1710, "Shoes - take 6 leather.", 0x1712, "Thigh boots - take 10 leather.";
		selectType(Q62D, this, 0x26, "What kind of shoes?", Q5SU);
		break;
	case 0x02
		list Q52K = 0x13C7, "Leather gorget - takes 4 leather.", 0x13C6, "Leather gloves - takes 6 leather.", 0x13C5, "Leather sleeves - takes 8 leather.", 0x13CB, "Leather leggings - takes 10 leather.", 0x13CC, "Leather tunic - takes 12 leather.";
		selectType(Q62D, this, 0x16, "What kind of leather armor?", Q52K);
		break;
	case 0x03
		list Q5XD = 0x13D6, "Studded gorget - takes 6 leather.", 0x13D5, "Studded gloves - takes 8 leather.", 0x13D4, "Studded sleeves - takes 10 leather.", 0x13DA, "Studded leggings - takes 12 leather.", 0x13DB, "Studded tunic - takes 14 leather.";
		selectType(Q62D, this, 0x17, "What kind of studded armor?", Q5XD);
		break;
	case 0x04
		list Q4P0 = 0x1C00, "Shorts - take 4 leather.", 0x1C02, "One piece - takes 10 leather.", 0x1C06, "One Piece - takes 8 leather.", 0x1C08, "Skirt - takes 6 leather.", 0x1C0A, "Top - takes 4 leather.", 0x1C0C, "Top - takes 4 leather.";
		selectType(Q62D, this, 0x2A, "What kind of female armor?", Q4P0);
		break;
	default
		if (hasObjVar(Q5UC, "inUse")) {
			removeObjVar(Q5UC, "inUse");
		}
		if (hasObjVar(this, "inUse")) {
			removeObjVar(this, "inUse");
		}
		return(0x00);
		break;
	}
	return(0x00);
}

trigger typeselected(0x26) {
	Q5C5 = objtype;
	switch(objtype) {
	case 0x170D
		Q55S = 0x04;
		break;
	case 0x1710
		Q55S = 0x06;
		break;
	case 0x170B
		Q55S = 0x08;
		break;
	case 0x1712
		Q55S = 0x0A;
		break;
	default
		if (hasObjVar(Q5UC, "inUse")) {
			removeObjVar(Q5UC, "inUse");
		}
		if (hasObjVar(this, "inUse")) {
			removeObjVar(this, "inUse");
		}
		return(0x00);
		break;
	}
	int Q4Q1 = getResource(Q55M, Q5UC, "leather", 0x03, 0x02);
	if (Q55S > Q55M) {
		barkTo(Q5UC, Q62D, "There's not enough material to make this.");
		if (hasObjVar(Q5UC, "inUse")) {
			removeObjVar(Q5UC, "inUse");
		}
		if (hasObjVar(this, "inUse")) {
			removeObjVar(this, "inUse");
		}
		return(0x00);
	}
	attempt_tailoring();
	if (hasObjVar(Q5UC, "inUse")) {
		removeObjVar(Q5UC, "inUse");
	}
	if (hasObjVar(this, "inUse")) {
		removeObjVar(this, "inUse");
	}
	return(0x00);
}

trigger typeselected(0x16) {
	Q5C5 = objtype;
	switch(objtype) {
	case 0x13C7
		Q55S = 0x04;
		break;
	case 0x13C6
		Q55S = 0x06;
		break;
	case 0x13C5
		Q55S = 0x08;
		break;
	case 0x13CB
		Q55S = 0x0A;
		break;
	case 0x13CC
		Q55S = 0x0C;
		break;
	default
		if (hasObjVar(Q5UC, "inUse")) {
			removeObjVar(Q5UC, "inUse");
		}
		if (hasObjVar(this, "inUse")) {
			removeObjVar(this, "inUse");
		}
		return(0x00);
		break;
	}
	int Q4Q1 = getResource(Q55M, Q5UC, "leather", 0x03, 0x02);
	if (Q55S > Q55M) {
		barkTo(Q5UC, Q62D, "There's not enough material to make this.");
		if (hasObjVar(Q5UC, "inUse")) {
			removeObjVar(Q5UC, "inUse");
		}
		if (hasObjVar(this, "inUse")) {
			removeObjVar(this, "inUse");
		}
		return(0x00);
	}
	attempt_tailoring();
	if (hasObjVar(Q5UC, "inUse")) {
		removeObjVar(Q5UC, "inUse");
	}
	if (hasObjVar(this, "inUse")) {
		removeObjVar(this, "inUse");
	}
	return(0x00);
}

trigger typeselected(0x17) {
	Q5C5 = objtype;
	switch(objtype) {
	case 0x13D6
		Q55S = 0x06;
		break;
	case 0x13D5
		Q55S = 0x08;
		break;
	case 0x13D4
		Q55S = 0x0A;
		break;
	case 0x13DA
		Q55S = 0x0C;
		break;
	case 0x13DB
		Q55S = 0x0E;
		break;
	default
		if (hasObjVar(Q5UC, "inUse")) {
			removeObjVar(Q5UC, "inUse");
		}
		if (hasObjVar(this, "inUse")) {
			removeObjVar(this, "inUse");
		}
		return(0x00);
		break;
	}
	int Q4Q1 = getResource(Q55M, Q5UC, "leather", 0x03, 0x02);
	if (Q55S > Q55M) {
		barkTo(Q5UC, Q62D, "There's not enough material to make this.");
		if (hasObjVar(Q5UC, "inUse")) {
			removeObjVar(Q5UC, "inUse");
		}
		if (hasObjVar(this, "inUse")) {
			removeObjVar(this, "inUse");
		}
		return(0x00);
	}
	attempt_tailoring();
	if (hasObjVar(Q5UC, "inUse")) {
		removeObjVar(Q5UC, "inUse");
	}
	if (hasObjVar(this, "inUse")) {
		removeObjVar(this, "inUse");
	}
	return(0x00);
}

trigger typeselected(0x2A) {
	Q5C5 = objtype;
	switch(objtype) {
	case 0x1C00
	case 0x1C0A
	case 0x1C0C
		Q55S = 0x04;
		break;
	case 0x1C08
		Q55S = 0x06;
		break;
	case 0x1C06
		Q55S = 0x08;
		break;
	case 0x1C02
		Q55S = 0x0A;
		break;
	default
		if (hasObjVar(Q5UC, "inUse")) {
			removeObjVar(Q5UC, "inUse");
		}
		if (hasObjVar(this, "inUse")) {
			removeObjVar(this, "inUse");
		}
		return(0x00);
		break;
	}
	int Q4Q1 = getResource(Q55M, Q5UC, "leather", 0x03, 0x02);
	if (Q55S > Q55M) {
		barkTo(Q5UC, Q62D, "There's not enough material to make this.");
		if (hasObjVar(Q5UC, "inUse")) {
			removeObjVar(Q5UC, "inUse");
		}
		if (hasObjVar(this, "inUse")) {
			removeObjVar(this, "inUse");
		}
		return(0x00);
	}
	attempt_tailoring();
	if (hasObjVar(Q5UC, "inUse")) {
		removeObjVar(Q5UC, "inUse");
	}
	if (hasObjVar(this, "inUse")) {
		removeObjVar(this, "inUse");
	}
	return(0x00);
}

function void create_garment() {
	obj garment;
	int cloth_remainder = 0x32 - Q55S;
	obj leftover_cloth;
	list temp_list;
	int material_remaining = Q55M - Q55S;
	int result;
	obj backpack = getBackpack(Q62D);
	loc location = getLocation(Q62D);
	string name = getNameByType(Q5C5);
	if (Q55N) {
		Q55N = 0x00;
		switch(getObjType(Q5UC)) {
		case 0x0F95
		case 0x0F96
		case 0x0F97
		case 0x0F98
		case 0x0F99
		case 0x0F9A
		case 0x0F9B
		case 0x0F9C
			leftover_cloth = createNoResObjectAt(0x1766, getLocation(Q62D));
			garment = createNoResObjectAt(Q5C5, getLocation(Q62D));
			sfx(location, 0x0248, 0x00);
			transferResources(leftover_cloth, Q5UC, 0x32, "cloth");
			transferResources(garment, leftover_cloth, Q55S, "cloth");
			setHue(leftover_cloth, Q5UA);
			setHue(garment, Q5UA);
			if (canHold(backpack, leftover_cloth)) {
				int put_result = putObjContainer(leftover_cloth, backpack);
				systemMessage(Q62D, "You place the left-over cloth pieces into your backpack");
			} else {
				systemMessage(Q62D, "You place the left over cloth pieces at your feet.");
			}
			int src_cloth_amt;
			int leftover_cloth_amt;
			result = getResource(leftover_cloth_amt, leftover_cloth, "cloth", 0x03, 0x02);
			result = getResource(src_cloth_amt, Q5UC, "cloth", 0x03, 0x02);
			if ((getQuantity(Q5UC) == 0x01) && (src_cloth_amt < 0x32)) {
				deleteObject(Q5UC);
			}
			if ((getQuantity(leftover_cloth) == 0x01) && (leftover_cloth_amt < 0x01)) {
				deleteObject(leftover_cloth);
			}
			break;
		default
			garment = createNoResObjectAt(Q5C5, getLocation(Q62D));
			sfx(location, 0x0248, 0x00);
			transferResources(garment, Q5UC, Q55S, "cloth");
			setHue(garment, Q5UA);
			if ((getQuantity(Q5UC) == 0x01) && (material_remaining < 0x01)) {
				deleteObject(Q5UC);
			}
			break;
		}
	} else {
		garment = createNoResObjectAt(Q5C5, getLocation(Q62D));
		sfx(location, 0x0248, 0x00);
		transferResources(garment, Q5UC, Q55S, "leather");
		if ((getQuantity(Q5UC) == 0x01) && (material_remaining < 0x01)) {
			deleteObject(Q5UC);
		}
	}
	if (canHold(backpack, garment)) {
		put_result = putObjContainer(garment, backpack);
		systemMessage(Q62D, "You create the " + name + " and put it in your backpack.");
	} else {
		systemMessage(Q62D, "You create the " + name + " and put it at your feet.");
	}
	if (hasObjVar(Q5UC, "inUse")) {
		removeObjVar(Q5UC, "inUse");
	}
	if (hasObjVar(this, "inUse")) {
		removeObjVar(this, "inUse");
	}
	if (consume_item_durability(Q62D, this)) {
		deleteObject(this);
	}
	return();
}

function void handle_tailoring_failure() {
	obj created_cloth_item;
	int skill_tier_level;
	int damage_multiplier;
	int material_loss_amount;
	int transfer_amount;
	list unused_resource_list;
	int Q55R = Q55M - Q55S;
	int Q4Q1;
	obj user_backpack = getBackpack(Q62D);
	loc location = getLocation(Q62D);
	string resource_type;
	resource_type = "cloth";
	skill_tier_level = (getSkillLevelReal(Q62D, 0x22) / 0x64);
	switch(skill_tier_level) {
	case 0x0A
	case 0x09
	case 0x08
		damage_multiplier = 0x04;
		break;
	case 0x07
	case 0x06
	case 0x05
	case 0x04
		damage_multiplier = 0x02;
		break;
	default
		damage_multiplier = 0x01;
		break;
	}
	material_loss_amount = (Q55S / damage_multiplier) - (random(0x00, (Q55S / damage_multiplier)));
	if (hasObjVar(this, "inUse")) {
		removeObjVar(this, "inUse");
	}
	switch(getObjType(Q5UC)) {
	case 0x0F95
	case 0x0F96
	case 0x0F97
	case 0x0F98
	case 0x0F99
	case 0x0F9A
	case 0x0F9B
	case 0x0F9C
		transfer_amount = 0x32 - material_loss_amount;
		created_cloth_item = createNoResObjectAt(0x1766, getLocation(Q62D));
		transferResources(created_cloth_item, Q5UC, transfer_amount, "cloth");
		setHue(created_cloth_item, Q5UA);
		if (canHold(user_backpack, created_cloth_item)) {
			int container_insert_result = putObjContainer(created_cloth_item, user_backpack);
			systemMessage(Q62D, "You place the left-over cloth pieces into your backpack");
		} else {
			systemMessage(Q62D, "You place the left over cloth pieces at your feet.");
		}
		systemMessage(Q62D, "Tailoring failed. Some of the cloth is ruined.");
		int extracted_resource_amount;
		Q4Q1 = getResource(extracted_resource_amount, Q5UC, "cloth", 0x03, 0x02);
		if ((getQuantity(Q5UC) == 0x01) && (extracted_resource_amount < 0x32)) {
			deleteObject(Q5UC);
		}
		break;
	case 0x175D
	case 0x175E
	case 0x175F
	case 0x1760
	case 0x1761
	case 0x1762
	case 0x1763
	case 0x1764
	case 0x1765
	case 0x1766
	case 0x1767
	case 0x1768
		systemMessage(Q62D, "Tailoring failed. Some of the cloth is ruined.");
		returnResourcesToBank(Q5UC, material_loss_amount, "cloth");
		break;
	case 0x1067
	case 0x1068
	case 0x1081
	case 0x1082
	case 0x1078
	case 0x1079
		systemMessage(Q62D, "Tailoring failed. Some of the leather is ruined.");
		returnResourcesToBank(Q5UC, material_loss_amount, "leather");
		break;
	}
	Q4Q1 = getResource(extracted_resource_amount, Q5UC, resource_type, 0x03, 0x02);
	if ((getQuantity(Q5UC) == 0x01) && (extracted_resource_amount < 0x01)) {
		deleteObject(Q5UC);
	}
	return();
}

function void attempt_tailoring() {
	int skill_check = testSkillReal(Q62D, 0x22);
	if (skill_check < 0x01) {
		handle_tailoring_failure();
	} else {
		create_garment();
	}
	return();
}

trigger callback(0x1B) {
	if (hasObjVar(this, "inUse")) {
		removeObjVar(this, "inUse");
	}
	return(0x00);
}
