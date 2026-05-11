inherits globals;

function void restore_original_appearance() {
	if (hasObjVar(this, "origName")) {
		string s = getObjVar(this, "origName");
		removeObjVar(this, "origName");
		setRealName(this, s);
	}
	if (hasObjVar(this, "origSkinColor")) {
		int original_skin_color = getObjVar(this, "origSkinColor");
		removeObjVar(this, "origSkinColor");
		setPartialHue(this, original_skin_color);
	}
	if (hasObjVar(this, "origHairStyle")) {
		int original_hair_style = getObjVar(this, "origHairStyle");
		removeObjVar(this, "origHairStyle");
		int original_hair_color = 0x00;
		if (hasObjVar(this, "origHairColor")) {
			original_hair_color = getObjVar(this, "origHairColor");
			removeObjVar(this, "origHairColor");
		}
		obj hair_item = getItemAtSlot(this, 0x0B);
		if (hair_item != NULL()) {
			deleteObject(hair_item);
		}
		if (original_hair_style) {
			hair_item = createNoResObjectIn(original_hair_style, this);
			setHue(hair_item, original_hair_color);
			int hair_equip_result = equipObj(hair_item, this, 0x0B);
		}
	}
	if (hasObjVar(this, "origFacialHairStyle")) {
		int original_facial_hair_style = getObjVar(this, "origFacialHairStyle");
		removeObjVar(this, "origFacialHairStyle");
		int original_facial_hair_color = 0x00;
		if (hasObjVar(this, "origFacialHairColor")) {
			original_facial_hair_color = getObjVar(this, "origFacialHairColor");
			removeObjVar(this, "origFacialHairColor");
		}
		obj facial_hair_item = getItemAtSlot(this, 0x10);
		if (facial_hair_item != NULL()) {
			deleteObject(facial_hair_item);
		}
		if (original_facial_hair_style) {
			facial_hair_item = createNoResObjectIn(original_facial_hair_style, this);
			setHue(facial_hair_item, original_facial_hair_color);
			int facial_hair_equip_result = equipObj(facial_hair_item, this, 0x10);
		}
	}
	detachScript(this, "remincognito");
	return();
}

trigger callback(0x1D) {
	restore_original_appearance();
	return(0x01);
}

trigger message("undoincognito") {
	restore_original_appearance();
	return(0x01);
}
