inherits sk_table;

forward void Q4E8(obj user, obj Q66M, int Q4QY, string name);

function void Q4E9(obj user, obj Q66M, int Q4QY) {
	string name = "default";
	Q4E8(user, Q66M, Q4QY, name);
	return();
}

function int is_cooking_ingredient(int Q66P) {
	int ingredient_valid = 0x00;
	switch(item_type_id) {
	case 0x0DE9
	case 0x0FAC
	case 0x0FB1
	case 0x19AA
	case 0x19BB
		ingredient_valid = 0x01;
		break;
	}
	if ((item_type_id >= 0x0461) && (item_type_id <= 0x0466)) {
		ingredient_valid = 0x01;
	}
	if ((item_type_id >= 0x046A) && (item_type_id <= 0x046F)) {
		ingredient_valid = 0x01;
	}
	if ((item_type_id >= 0x0475) && (item_type_id <= 0x0480)) {
		ingredient_valid = 0x01;
	}
	if ((item_type_id >= 0x092B) && (item_type_id <= 0x0933)) {
		ingredient_valid = 0x01;
	}
	if ((item_type_id >= 0x0937) && (item_type_id <= 0x0942)) {
		ingredient_valid = 0x01;
	}
	if ((item_type_id >= 0x0945) && (item_type_id <= 0x0950)) {
		ingredient_valid = 0x01;
	}
	if ((item_type_id >= 0x0953) && (item_type_id <= 0x095E)) {
		ingredient_valid = 0x01;
	}
	if ((item_type_id >= 0x0961) && (item_type_id <= 0x096C)) {
		ingredient_valid = 0x01;
	}
	if ((item_type_id >= 0x0DE3) && (item_type_id <= 0x0DE8)) {
		ingredient_valid = 0x01;
	}
	if ((item_type_id >= 0x12EE) && (item_type_id <= 0x134D)) {
		ingredient_valid = 0x01;
	}
	if ((item_type_id >= 0x197A) && (item_type_id <= 0x19A9)) {
		ingredient_valid = 0x01;
	}
	if ((item_type_id >= 0x19AB) && (item_type_id <= 0x19B6)) {
		ingredient_valid = 0x01;
	}
	if ((item_type_id >= 0x1A19) && (item_type_id <= 0x1A74)) {
		ingredient_valid = 0x01;
	}
	if ((item_type_id >= 0x5D7E) && (item_type_id <= 0x5D93)) {
		ingredient_valid = 0x01;
	}
	if ((item_type_id >= 0x343B) && (item_type_id <= 0x346C)) {
		ingredient_valid = 0x01;
	}
	if ((item_type_id >= 0x3547) && (item_type_id <= 0x354C)) {
		ingredient_valid = 0x01;
	}
	if ((item_type_id >= 0x398C) && (item_type_id <= 0x399F)) {
		ingredient_valid = 0x01;
	}
	return(ingredient_valid);
}

function void Q4E8(obj user, obj Q66M, int Q4QY, string name) {
	if (isAtHome(this)) {
		systemMessage(user, "You can't use that, it belongs to someone else.");
		return();
	}
	int Q66P = getObjType(Q66M);
	if (is_cooking_ingredient(Q66P)) {
		if (!testSkill(user, 0x0D)) {
			systemMessage(user, "You burn the food to a crisp! It's ruined.");
			destroyOne(this);
			return();
		}
		if (name != "default") {
			if (hasObjVar(this, "NAME")) {
				removeObjVar(this, "NAME");
				setObjVar(this, "NAME", name);
			}
		}
		if (random(0x00, 0x01)) {
			barkTo(user, user, "Looks delicious.");
		} else {
			barkTo(user, user, "Mmmm, smells good.");
		}
		obj Q47F = getBackpack(user);
		int Q4TM;
		obj Q5CN = createGlobalObjectOn(this, Q4QY);
		if (!isInContainer(this)) {
			if (canHold(Q47F, Q5CN)) {
				Q4TM = putObjContainer(Q5CN, Q47F);
				systemMessage(user, "You put the cooked food into your backpack.");
			} else {
				Q4TM = teleport(Q5CN, getLocation(user));
				systemMessage(user, "You put the cooked food on the ground.");
			}
		}
		destroyOne(this);
	} else {
		systemMessage(user, "You can't cook on that.");
	}
	return();
}
