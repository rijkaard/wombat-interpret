inherits spelskil;

function string get_magic_item_name(obj Q5F3) {
	string magic_item_name_value;
	if (hasObjVar(magic_item_object, "MagicItemName")) {
		magic_item_name_value = getObjVar(magic_item_object, "MagicItemName");
	} else {
		magic_item_name_value = "";
	}
	return(magic_item_name_value);
}

function string get_item_description(obj item) {
	string description_article = "";
	string full_item_description = "";
	int has_crystal_var = 0x00;
	int val = 0x00;
	description_article = getArticle(getObjType(item));
	has_crystal_var = getResource(val, item, "magic", 0x03, 0x02);
	if (has_crystal_var) {
		if (val > 0x00) {
			if (description_article != "") {
				description_article = description_article + " ";
			}
			description_article = description_article + "magic";
		}
	}
	if (description_article != "") {
		description_article = description_article + " ";
	}
	full_item_description = description_article + getNameByType(getObjType(item));
	return(full_item_description);
}

function obj find_item_owner_mobile(obj item) {
	obj parent_container;
	obj current_container = item;
	int first = 0x01;
	while ((first == 0x01) || (isContainer(current_container))) {
		first = 0x00;
		parent_container = containedBy(current_container);
		if (parent_container == NULL()) {
			return(NULL());
		}
		if (isPlayer(parent_container)) {
			return(parent_container);
		}
		if (isNPC(parent_container)) {
			return(parent_container);
		}
		current_container = parent_container;
	}
	return(NULL());
}

function string Q4JM(obj user, obj usedon) {
	string name;
	name = get_magic_item_name(usedon);
	if (name == "") {
		doLookAt(user, usedon);
		return(name);
	} else {
		if (hasObjVar(usedon, "charges")) {
			int charges = getObjVar(usedon, "charges");
			if (charges > 0x00) {
				name = name + " with " + charges + " charges";
			}
		}
		if (!(hasObjVar(usedon, "appraising"))) {
			systemMessage(user, "It is: " + name);
		}
		setObjVar(usedon, "beenIdentified", 0x01);
		setObjVar(usedon, "owner", user);
		setObjVar(usedon, "lookAtText2", name);
		attachScript(usedon, "magicitem");
		removeObjVar(usedon, "appraising");
	}
	return(name);
}
