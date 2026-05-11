inherits globals;

function int get_random_hue_value() {
	int item_hue = 0x20;
	switch(random(0x00, 0x02)) {
	case 0x00
		item_hue = 0x40;
		break;
	case 0x01
		item_hue = 0x08FD;
		break;
	default
		break;
	}
	return(item_hue);
}

function obj create_gift_item(obj Q47J, int Q65M, int Q4DR, string lookAtText, string Q5OL) {
	obj item = requestCreateObjectIn(item_type_id, container_obj);
	if (item_hue) {
		setHue(item, item_hue);
	}
	if (lookAtText != "") {
		setObjVar(item, "lookAtText", lookAtText);
	}
	if (script_to_attach != "") {
		attachScript(item, script_to_attach);
	}
	setObjVar(item, "valueless", 0x01);
	return(item);
}

trigger creation {
	obj Q47J = requestCreateObjectIn(0x0E76, getBackpack(this));
	if (Q47J == NULL()) {
		return(0x00);
	}
	setHue(Q47J, get_random_hue_value());
	int Q5D8 = 0x01;
	if (!getCompileFlag(0x01)) {
		if (getNotorietyLevel(this) < 0x00) {
			Q5D8 = 0x00;
		}
	} else {
		if (getKarmaLevel(this) < 0x00) {
			Q5D8 = 0x00;
		}
	}
	obj item;
	if (Q5D8) {
		setObjVar(Q47J, "lookAtText", "Happy Holidays!");
		item = create_gift_item(Q47J, 0x1086, 0x00, "a wrist watch", "clock");
		if (random(0x00, 0x01)) {
			item = create_gift_item(Q47J, 0x1044, 0x01B0, "fruit cake", "");
		} else {
			item = create_gift_item(Q47J, 0x1040, 0x00, "", "");
		}
		if (random(0x00, 0x01)) {
			item = create_gift_item(Q47J, 0x099B, 0x00, "", "");
			setObjVar(item, "drinkType", "champagne");
		} else {
			item = create_gift_item(Q47J, 0x099F, 0x00, "", "");
			setObjVar(item, "drinkType", "eggnog");
		}
		list fruit = 0x09D0, 0x09D1, 0x09D2, 0x1721, 0x1726, 0x1727, 0x172C, 0x172D;
		item = create_gift_item(Q47J, fruit[random(0x00, numInList(fruit) - 0x01)], 0x00, "", "");
		item = create_gift_item(Q47J, 0x099A, 0x47, "a champagne glass", "");
		item = create_gift_item(Q47J, 0x099A, 0x22, "a champagne glass", "");
		item = create_gift_item(Q47J, 0x0DF5, 0x00, "a fireworks wand", "sparkler");
		item = create_gift_item(Q47J, 0x14EF, get_random_hue_value(), "Seasons Greetings", "");
	} else {
		setObjVar(Q47J, "lookAtText", "You were naughty this year!");
		item = create_gift_item(Q47J, 0x1044, 0x00, "", "");
		item = create_gift_item(Q47J, 0x19B9, 0x0455, "coal", "");
		item = create_gift_item(Q47J, 0x0DE1, 0x00, "switches", "");
		item = create_gift_item(Q47J, 0x14EF, get_random_hue_value(), "Maybe next year you will get a nicer gift.", "");
	}
	return(0x00);
}
