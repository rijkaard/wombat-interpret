inherits sk_table;

forward void cook_item(obj user, obj ingredient, int result_type, string name);

function void cook_item_default(obj user, obj ingredient, int result_type) {
	string name = "default";
	cook_item(user, ingredient, result_type, name);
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

function void cook_item(obj user, obj ingredient, int result_type, string name) {
	if (isAtHome(this)) {
		systemMessage(user, "You can't use that, it belongs to someone else.");
		return();
	}
	int ingredient_type = getObjType(ingredient);
	if (is_cooking_ingredient(ingredient_type)) {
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
		obj backpack = getBackpack(user);
		int placed;
		obj cooked_item = createGlobalObjectOn(this, result_type);
		if (!isInContainer(this)) {
			if (canHold(backpack, cooked_item)) {
				placed = putObjContainer(cooked_item, backpack);
				systemMessage(user, "You put the cooked food into your backpack.");
			} else {
				placed = teleport(cooked_item, getLocation(user));
				systemMessage(user, "You put the cooked food on the ground.");
			}
		}
		destroyOne(this);
	} else {
		systemMessage(user, "You can't cook on that.");
	}
	return();
}
