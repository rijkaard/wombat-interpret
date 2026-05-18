inherits globals;

function obj get_vendor_container() {
	obj topmost_container = getTopmostContainer(this);
	if (topmost_container == NULL()) {
		return(NULL());
	}
	if (!hasScript(topmost_container, "vendor")) {
		return(NULL());
	}
	return(topmost_container);
}

function void cleanup() {
	if (isContainer(this)) {
		list Q4E4;
		getContents(Q4E4, this);
		while (numInList(Q4E4)) {
			list args;
			message(Q4E4[0x00], "cleanup", args);
			removeItem(Q4E4, 0x00);
		}
	}
	removeObjVar(this, "vendedOwner");
	removeObjVar(this, "vendedPrice");
	removeObjVar(this, "description");
	detachScript(this, "vended");
	return();
}

function obj get_owner() {
	if (hasObjVar(this, "vendedOwner")) {
		return(getObjVar(this, "vendedOwner"));
	}
	return(getObjVar(get_vendor_container(), "owner"));
}

function int get_vended_item_price() {
	if (!hasObjVar(this, "vendedPrice")) {
		return(0x00 - 0x01);
	}
	return(getObjVar(this, "vendedPrice"));
}

function int is_currency_object(obj b) {
	switch(getObjType(b)) {
	case 0x0FEF
	case 0x0FF0
	case 0x0FF1
	case 0x0FF2
		return(0x01);
		break;
	default
		return(0x00);
		break;
	}
	return(0x00);
}

function int can_remove_from_sale(obj t) {
	if (hasObjVar(t, "isLocked")) {
		barkTo(get_owner(), get_owner(), "Locked items may not be made not-for-sale.");
		return(0x01);
	}
	if (isContainer(t)) {
		if (!isRealContainer(t)) {
			switch(getObjType(t)) {
			case 0x0EFA
			case 0x0E3B
				break;
			default
				return(0x01);
			}
		} else {
			list Q4E4;
			getContents(Q4E4, t);
			for (int i = numInList(Q4E4); i; i--) {
				if ((!hasScript(Q4E4[0x00], "vended")) || ((!hasObjVar(Q4E4[0x00], "vendedPrice")))) {
					if (!can_remove_from_sale(Q4E4[0x00])) {
						barkTo(get_owner(), get_owner(), "To be not for sale, all contents of a container must be for sale.");
						return(0x00);
					}
				}
				removeItem(Q4E4, 0x00);
			}
		}
		return(0x01);
	}
	if (is_currency_object(t)) {
		return(0x01);
	}
	obj Q47J = containedBy(t);
	if (!isValid(Q47J)) {
		bark(get_owner(), "It's not in a container.");
		return(0x00);
	}
	if (hasObjVar(Q47J, "vendedPrice")) {
		return(0x01);
	}
	barkTo(get_owner(), get_owner(), "Only the following items may be made not-for-sale: books, containers, keyrings, and items in a for-sale container.");
	return(0x00);
}

function void checkStatus() {
	if (isContainer(this)) {
		list Q4E4;
		getContents(Q4E4, this);
		while (numInList(Q4E4)) {
			list args;
			if (!hasScript(Q4E4[0x00], "vended")) {
				attachScript(Q4E4[0x00], "vended");
			}
			message(Q4E4[0x00], "checkStatus", args);
			removeItem(Q4E4, 0x00);
		}
	}
	if (get_vended_item_price() < 0x00) {
		if (!can_remove_from_sale(this)) {
			setObjVar(this, "vendedPrice", getValue(this));
		}
	}
	return();
}

trigger textentry(0x1A) {
	if (sender != get_owner()) {
		return(0x00);
	}
	if (!isFreelyViewable(this, sender)) {
		return(0x00);
	}
	if (button == 0x00) {
		if (hasObjVar(this, "vendedPrice")) {
			removeObjVar(this, "vendedPrice");
		}
		scriptTrig(this, 0x1C, get_owner());
		return(0x00);
	}
	int price = text;
	if (price < 0x00) {
		systemMessage(get_owner(), "Only containers can be set to 'not for sale.'");
	}
	if (price > 0x000F4240) {
		price = 0x000F4240;
	}
	string Q5WX = price;
	string Q5G1 = text;
	removePrefix(text, Q5WX);
	if (Q5G1 == text) {
		if (can_remove_from_sale(this)) {
			price = 0x00 - 0x01;
		} else {
			return(0x00);
		}
	}
	removePrefix(text, " ");
	removePrefix(text, " ");
	removePrefix(text, ",");
	removePrefix(text, " ");
	removePrefix(text, " ");
	if (text == "") {
		removeObjVar(this, "description");
	} else {
		setObjVar(this, "description", text);
	}
	if (price < 0x00) {
		if (hasObjVar(this, "vendedPrice")) {
			removeObjVar(this, "vendedPrice");
		}
	} else {
		setObjVar(this, "vendedPrice", price);
	}
	scriptTrig(this, 0x1C, get_owner());
	return(0x00);
}

trigger wasgotten {
	if (isEditing(getter)) {
		return(0x01);
	}
	if (get_vended_item_price() == 0x00) {
		return(0x01);
	}
	if (getter != get_owner()) {
		systemMessage(getter, "To purchase items, say 'vendor buy'.");
		return(0x00);
	}
	return(0x01);
}

trigger wasdropped {
	if (get_vendor_container() == NULL()) {
		setDefaultReturn(0x01);
		cleanup();
	}
	return(0x01);
}

trigger creation {
	if (containedBy(this) != NULL()) {
		if (hasScript(containedBy(this), "vendor")) {
			return(0x00);
		}
	}
	systemMessage(get_owner(), "Type in a price and description for " + getName(this) + ": (ESC=Not for sale)");
	textEntry(this, get_owner(), 0x1A, 0x00, "Type in a price for " + getName(this) + ".");
	return(0x00);
}

trigger message("checkStatus") {
	checkStatus();
	return(0x00);
}

trigger lookedat {
	string Q5KK = get_vended_item_price();
	if (get_vended_item_price() == 0x00) {
		Q5KK = "FREE!";
	}
	if (get_vended_item_price() < 0x00) {
		Q5KK = "Not for sale.";
		if (!can_remove_from_sale(this)) {
			setObjVar(this, "vendedPrice", getValue(this));
			Q5KK = get_vended_item_price();
		}
	}
	string desc = "";
	if (hasObjVar(this, "description")) {
		desc = getObjVar(this, "description");
		desc = desc + ".  ";
	}
	barkTo(this, looker, desc + "Cost:" + Q5KK);
	return(0x01);
}

trigger give {
	if (giver != get_owner()) {
		barkTo(get_vendor_container(), giver, "I can only accept items from the shop owner.");
		return(0x00);
	}
	setObjVar(givenobj, "vendedOwner", giver);
	attachScript(givenobj, "vended");
	return(0x01);
}

trigger message("cleanup") {
	cleanup();
	return(0x00);
}

trigger message("purchase") {
	obj user = args[0x00];
	int Q4Q1;
	if (user == get_owner()) {
		systemMessage(user, "You take the item.");
		Q4Q1 = putObjContainer(this, getBackpack(user));
		cleanup();
		return(0x00);
	}
	obj vendor = get_vendor_container();
	int price = get_vended_item_price();
	if (price < 0x00) {
		systemMessage(user, "This item is not for sale.");
		return(0x00);
	}
	if (price == 0x00) {
		systemMessage(user, "You take " + getName(this) + ".");
		Q4Q1 = putObjContainer(this, getBackpack(user));
		cleanup();
		return(0x00);
	}
	obj gold = NULL();
	if (price > 0x00) {
		if (price <= getMoney(user)) {
			gold = transferGenericToContainer(vendor, user, 0x0EED, price);
			systemMessage(user, "You purchase " + getName(this) + ".");
		} else {
			if (price <= amtGoldInBank(user)) {
				Q4Q1 = withdrawFromBank(user, price);
				gold = transferGenericToContainer(vendor, user, 0x0EED, price);
				systemMessage(user, "You purchase " + getName(this) + " with the gold in your bank account.");
			} else {
				systemMessage(user, "You cannot afford this item.");
				return(0x00);
			}
		}
	}
	list goldOwnerList;
	list goldQuantityList;
	if (hasObjListVar(vendor, "goldOwnerList")) {
		getObjListVar(goldOwnerList, vendor, "goldOwnerList");
		getObjListVar(goldQuantityList, vendor, "goldQuantityList");
	}
	for (int i = 0x00; 0x01; i++) {
		if (i >= numInList(goldOwnerList)) {
			append(goldOwnerList, get_owner());
			append(goldQuantityList, price);
			break;
		}
		obj Q4FL = goldOwnerList[i];
		if (get_owner() == Q4FL) {
			int Q5WE = goldQuantityList[i];
			setItem(goldQuantityList, Q5WE + price, i);
			break;
		}
	}
	setObjVar(vendor, "goldOwnerList", goldOwnerList);
	setObjVar(vendor, "goldQuantityList", goldQuantityList);
	Q4Q1 = putObjContainer(this, getBackpack(user));
	cleanup();
	return(0x00);
}

trigger objectloaded {
	if (hasObjVar(this, "owner")) {
		if (!hasScript(this, "magicitem")) {
			removeObjVar(this, "owner");
		}
	}
	setObjVar(this, "vendedOwner", get_owner());
	if (hasObjVar(this, "price")) {
		int price = getObjVar(this, "price");
		setObjVar(this, "vendedPrice", price);
		removeObjVar(this, "price");
	}
	if (get_vendor_container() == NULL()) {
		cleanup();
		return(0x01);
	}
	return(0x01);
}
