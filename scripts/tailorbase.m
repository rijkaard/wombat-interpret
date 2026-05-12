inherits itemmanip;

member int is_useless;

function string get_container_resource_string(obj item) {
	int Q4Q1;
	int bar;
	string resource_count_string;
	int cloth_amount;
	int leather_amount;
	string resource_description;
	Q4Q1 = getResource(cloth_amount, item, "cloth", 0x03, 0x02);
	bar = getResource(leather_amount, item, "leather", 0x03, 0x02);
	if (cloth_amount > 0x00) {
		resource_count_string = cloth_amount;
		if (cloth_amount > 0x01) {
			resource_description = resource_count_string + " yards of cloth";
		} else {
			resource_description = resource_count_string + " yard of cloth";
		}
		return(resource_description);
	}
	if (leather_amount > 0x00) {
		resource_count_string = leather_amount;
		if (leather_amount > 0x01) {
			resource_description = resource_count_string + " yards of leather";
		} else {
			resource_description = resource_count_string + " yard of leather";
		}
		return(resource_description);
	}
	resource_description = "useless scraps";
	is_useless = 0x01;
	return(resource_description);
}

function string get_resource_description(obj item, int Q5KY) {
	string item_description;
	int object_type_id = getObjType(item);
	switch(object_type_id) {
	case 0x0F95
	case 0x0F96
	case 0x0F97
	case 0x0F98
	case 0x0F99
	case 0x0F9A
	case 0x0F9B
	case 0x0F9C
		if (use_plural == 0x01) {
			item_description = "bolts of cloth";
		} else {
			item_description = "a bolt of cloth";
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
		if (use_plural == 0x01) {
			item_description = "piles of folded cloth";
		} else {
			item_description = "a pile of folded cloth";
		}
		break;
	case 0x1765
	case 0x1766
	case 0x1767
	case 0x1768
		if (use_plural == 0x01) {
			item_description = "pieces of cloth";
		} else {
			item_description = "a piece of cloth";
		}
		break;
	case 0x1067
	case 0x1068
	case 0x1081
	case 0x1082
		if (use_plural == 0x01) {
			item_description = "pieces of leather";
		} else {
			item_description = "a piece of leather";
		}
		break;
	case 0x1078
	case 0x1079
		if (use_plural == 0x01) {
			item_description = "piles of hides";
		} else {
			item_description = "a pile of hides";
		}
		break;
	}
	return(item_description);
}

trigger lookedat {
	string Q53V;
	string Q45Z;
	string Q55J;
	is_useless = 0x00;
	int Q460 = getQuantity(this);
	string Q461 = Q460;
	Q45Z = get_container_resource_string(this);
	if (Q460 > 0x01) {
		Q55J = get_resource_description(this, 0x01);
		Q53V = Q461 + " " + Q55J + " (" + Q45Z + ") ";
	} else {
		Q55J = get_resource_description(this, 0x00);
		Q53V = Q55J + " (" + Q45Z + ") ";
	}
	barkTo(this, looker, Q53V);
	if (is_useless == 0x01) {
		systemMessage(looker, "You throw the useless pieces away.");
		is_useless = 0x00;
		deleteObject(this);
	}
	return(0x00);
}
