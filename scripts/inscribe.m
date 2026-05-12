inherits spelskil;

member obj Q62D;

member obj Q56M;

member obj Q5U9;

member obj Q43Q;

member list Q5V0;

member list Q4PF;

member list Q5QM;

member list Q61M;

member list Q4QW;

member list Q4P4;

member list Q5T7;

member list Q5RM;

member list Q4NI;

member int finished;

forward void inscribe_spell(int Q5UT);

forward void clear_all_spell_lists();

function int show_inscription_menu(obj user, obj usedon) {
	if (isAtHome(usedon)) {
		systemMessage(user, "That scroll belongs to someone else.");
		if (hasObjVar(usedon, "inUse")) {
			removeObjVar(usedon, "inUse");
		}
		return(0x00);
	}
	obj spellbook = mobileContainsObjType(user, 0x0EFA);
	if (isValid(spellbook)) {
		int i;
		int n;
		obj scroll;
		int spell_index;
		int spell_circle;
		int mana_cost;
		int cur_mana = getCurMana(user);
		int flag;
		obj obj_ref;
		int result;
		list reagent_list;
		int count;
		int val;
		list list_buf;
		string spell_name;
		loc user_loc = getLocation(user);
		getContents(Q5V0, spellbook);
		int Q5EA;
		Q5EA = numInList(Q5V0);
		sortList(Q5V0, 0x04);
		for (i = 0x00; i < Q5EA; i++) {
			scroll = Q5V0[i];
			spell_index = get_spell_index_from_item(scroll);
			spell_circle = get_spell_circle(scroll);
			mana_cost = get_spell_mana_cost(spell_circle);
			if (!can_attempt_spell(Q62D, spell_circle)) {
				i++;
				continue;
			}
			if (cur_mana < mana_cost) {
				i++;
				continue;
			}
			spell_name = get_spell_name_by_index(spell_index);
			switch(spell_circle) {
			case 0x01
				appendToList(Q4PF, spell_index + 0x2080);
				appendToList(Q4PF, spell_name);
				break;
			case 0x02
				appendToList(Q5QM, spell_index + 0x2080);
				appendToList(Q5QM, spell_name);
				break;
			case 0x03
				appendToList(Q61M, spell_index + 0x2080);
				appendToList(Q61M, spell_name);
				break;
			case 0x04
				appendToList(Q4QW, spell_index + 0x2080);
				appendToList(Q4QW, spell_name);
				break;
			case 0x05
				appendToList(Q4P4, spell_index + 0x2080);
				appendToList(Q4P4, spell_name);
				break;
			case 0x06
				appendToList(Q5T7, spell_index + 0x2080);
				appendToList(Q5T7, spell_name);
				break;
			case 0x07
				appendToList(Q5RM, spell_index + 0x2080);
				appendToList(Q5RM, spell_name);
				break;
			case 0x08
				appendToList(Q4NI, spell_index + 0x2080);
				appendToList(Q4NI, spell_name);
				break;
			default
				break;
			}
		}
		list circle_options;
		if (numInList(Q4PF) > 0x00) {
			appendToList(circle_options, 0x20C0);
			appendToList(circle_options, "First Circle");
		}
		if (numInList(Q5QM) > 0x00) {
			appendToList(circle_options, 0x20C1);
			appendToList(circle_options, "Second Circle");
		}
		if (numInList(Q61M) > 0x00) {
			appendToList(circle_options, 0x20C2);
			appendToList(circle_options, "Third Circle");
		}
		if (numInList(Q4QW) > 0x00) {
			appendToList(circle_options, 0x20C3);
			appendToList(circle_options, "Fourth Circle");
		}
		if (numInList(Q4P4) > 0x00) {
			appendToList(circle_options, 0x20C4);
			appendToList(circle_options, "Fifth Circle");
		}
		if (numInList(Q5T7) > 0x00) {
			appendToList(circle_options, 0x20C5);
			appendToList(circle_options, "Sixth Circle");
		}
		if (numInList(Q5RM) > 0x00) {
			appendToList(circle_options, 0x20C6);
			appendToList(circle_options, "Seventh Circle");
		}
		if (numInList(Q4NI) > 0x00) {
			appendToList(circle_options, 0x20C7);
			appendToList(circle_options, "Eighth Circle");
		}
	} else {
		systemMessage(user, "You don't have a spellbook.");
		if (hasObjVar(usedon, "inUse")) {
			removeObjVar(usedon, "inUse");
		}
		return(0x00);
	}
	if (numInList(circle_options) > 0x00) {
		selectType(Q62D, this, 0x1C, "Choose a circle.", circle_options);
		return(0x01);
	} else {
		systemMessage(user, "You can't inscribe any spells.");
		if (hasObjVar(usedon, "inUse")) {
			removeObjVar(usedon, "inUse");
		}
		return(0x00);
	}
	return(0x01);
}

function int copy_book_to_target(obj user, obj usedon) {
	int item_type_id = getObjType(usedon);
	if (isAtHome(usedon)) {
		systemMessage(user, "That book belongs to someone else.");
		if (hasObjVar(usedon, "inUse")) {
			removeObjVar(usedon, "inUse");
		}
		return(0x00);
	}
	int source_book_page_count = getBookPages(usedon);
	if (Q5U9 == NULL()) {
		if (source_book_page_count == 0x00) {
			systemMessage(user, "Can't copy an empty book.");
			if (hasObjVar(usedon, "inUse")) {
				removeObjVar(usedon, "inUse");
			}
			return(0x00);
		}
		Q5U9 = usedon;
		systemMessage(user, "Select a book to copy this to.");
		targetObj(user, this);
	} else {
		if (item_type_id == 0x0FEF) {
			systemMessage(user, "Cannot write into that book.");
			if (hasObjVar(Q5U9, "inUse")) {
				removeObjVar(Q5U9, "inUse");
			}
			if (hasObjVar(usedon, "inUse")) {
				removeObjVar(usedon, "inUse");
			}
			return(0x00);
		}
		if (item_type_id == 0x0FF0) {
			systemMessage(user, "Cannot write into that book.");
			if (hasObjVar(Q5U9, "inUse")) {
				removeObjVar(Q5U9, "inUse");
			}
			if (hasObjVar(usedon, "inUse")) {
				removeObjVar(usedon, "inUse");
			}
			return(0x00);
		}
		if (usedon == Q5U9) {
			systemMessage(user, "Cannot copy a book onto itself.");
			if (hasObjVar(Q5U9, "inUse")) {
				removeObjVar(Q5U9, "inUse");
			}
			if (hasObjVar(usedon, "inUse")) {
				removeObjVar(usedon, "inUse");
			}
			return(0x00);
		}
		int minimum_skill_level = 0x96;
		int copy_failed_flag = 0x00;
		if (testAndLearnSkill(user, 0x17, minimum_skill_level, 0x32) <= 0x00) {
			copy_failed_flag = 0x01;
		} else {
			int copybook_result;
			copybook_result = copybook(usedon, Q5U9);
			sfx(getLocation(Q62D), 0x0249, 0x00);
			if (copybook_result == 0x00) {
				copy_failed_flag = 0x01;
			}
		}
		if (hasObjVar(Q5U9, "inUse")) {
			removeObjVar(Q5U9, "inUse");
		}
		if (hasObjVar(usedon, "inUse")) {
			removeObjVar(usedon, "inUse");
		}
		Q5U9 = NULL();
		if (copy_failed_flag) {
			systemMessage(user, "You fail to make a copy of the book.");
			return(0x00);
		} else {
			systemMessage(user, "You make a copy of the book.");
		}
	}
	return(0x01);
}

trigger message("canUseSkill") {
	return(0x00);
}

trigger callback(0x4D) {
	if (!finished) {
		systemMessage(this, "You have waited too long to make your inscribe selection, your inscription attempt has timed out.")}
	detachScript(this, "inscribe");
	clear_all_spell_lists();
	return(0x00);
}

function void schedule_inscription_callback(obj it, int Q4MY) {
	int callback_delay_ticks = 0x3C;
	if (is_immediate_callback) {
		callback_delay_ticks = 0x0A;
		finished = 0x01;
	}
	callback(it, callback_delay_ticks, 0x4D);
	return();
}

trigger message("useSkill") {
	schedule_inscription_callback(this, 0x00);
	systemMessage(this, "What would you like to inscribe?");
	Q5U9 = NULL();
	targetObj(this, this);
	return(0x00);
}

function int handle_inscription_target(obj user, obj usedon) {
	if (usedon == NULL()) {
		return(0x00);
	}
	if (hasObjVar(usedon, "inUse")) {
		systemMessage(user, "Someone else is inscribing that item.");
		return(0x00);
	}
	int obj_type = getObjType(usedon);
	switch(obj_type) {
	case 0x0EF3
	case 0x0E34
		Q56M = usedon;
		Q62D = user;
		setObjVar(Q56M, "inUse", 0x00);
		attachscript(Q56M, "removeinuse");
		callback(Q56M, 0x3C, 0x1B);
		return(show_inscription_menu(user, usedon));
		break;
	case 0x0FEF
	case 0x0FF0
	case 0x0FF1
	case 0x0FF2
		Q56M = usedon;
		Q62D = user;
		setObjVar(Q56M, "inUse", 0x00);
		attachscript(Q56M, "removeinuse");
		callback(Q56M, 0x3C, 0x1B);
		return(copy_book_to_target(user, usedon));
		break;
	default
		systemMessage(user, "Can't inscribe that item.");
		if (hasObjVar(Q5U9, "inUse")) {
			removeObjVar(Q5U9, "inUse");
		}
		if (hasObjVar(usedon, "inUse")) {
			removeObjVar(usedon, "inUse");
		}
		return(0x00);
		break;
	}
	return(0x01);
}

trigger targetobj {
	if (!handle_inscription_target(user, usedon)) {
		clear_all_spell_lists();
		schedule_inscription_callback(this, 0x01);
	} else {
		schedule_inscription_callback(this, 0x00);
	}
	return(0x00);
}

function int handle_spell_selection(obj user, int listindex, int objtype) {
	if (listindex == 0x00) {
		return(0x00);
	}
	switch(objtype) {
	case 0x20C0
		selectType(Q62D, this, 0x1D, "Choose a first circle spell.", Q4PF);
		break;
	case 0x20C1
		selectType(Q62D, this, 0x1E, "Choose a second circle spell.", Q5QM);
		break;
	case 0x20C2
		selectType(Q62D, this, 0x1F, "Choose a third circle spell.", Q61M);
		break;
	case 0x20C3
		selectType(Q62D, this, 0x20, "Choose a fourth circle spell.", Q4QW);
		break;
	case 0x20C4
		selectType(Q62D, this, 0x21, "Choose a fifth circle spell.", Q4P4);
		break;
	case 0x20C5
		selectType(Q62D, this, 0x22, "Choose a sixth circle spell.", Q5T7);
		break;
	case 0x20C6
		selectType(Q62D, this, 0x23, "Choose a seventh circle spell.", Q5RM);
		break;
	case 0x20C7
		selectType(Q62D, this, 0x24, "Choose a eighth circle spell.", Q4NI);
		break;
	default
		return(0x00);
		break;
	}
	if (hasObjVar(Q56M, "inUse")) {
		removeObjVar(Q56M, "inUse");
	}
	return(0x01);
}

trigger typeselected(0x1C) {
	if (!handle_spell_selection(user, listindex, objtype)) {
		clear_all_spell_lists();
		schedule_inscription_callback(this, 0x01);
	} else {
		schedule_inscription_callback(this, 0x00);
	}
	return(0x00);
}

function void handle_spell_type_selected(int listindex, int objtype) {
	if (listindex != 0x00) {
		inscribe_spell(objtype - 0x2080);
	}
	clear_all_spell_lists();
	schedule_inscription_callback(this, 0x01);
	return();
}

trigger typeselected(0x1D) {
	handle_spell_type_selected(listindex, objtype);
	return(0x00);
}

trigger typeselected(0x1E) {
	handle_spell_type_selected(listindex, objtype);
	return(0x00);
}

trigger typeselected(0x1F) {
	handle_spell_type_selected(listindex, objtype);
	return(0x00);
}

trigger typeselected(0x20) {
	handle_spell_type_selected(listindex, objtype);
	return(0x00);
}

trigger typeselected(0x21) {
	handle_spell_type_selected(listindex, objtype);
	return(0x00);
}

trigger typeselected(0x22) {
	handle_spell_type_selected(listindex, objtype);
	return(0x00);
}

trigger typeselected(0x23) {
	handle_spell_type_selected(listindex, objtype);
	return(0x00);
}

trigger typeselected(0x24) {
	handle_spell_type_selected(listindex, objtype);
	return(0x00);
}

function void inscribe_spell(int Q5UT) {
	list reagents;
	populate_spell_reagents(reagents, spell_index);
	loc caster_loc = getLocation(Q62D);
	if (!consume_spell_reagents(Q62D, reagents)) {
		systemMessage(Q62D, "You lack the necessary reagents to inscribe this spell.");
		return();
	}
	int circle = calculate_spell_difficulty(spell_index);
	int mana_cost = get_spell_mana_cost(circle);
	if (check_cast_conditions(Q62D, caster_loc, mana_cost)) {
		loseMana(Q62D, mana_cost);
		int failed = 0x00;
		int cast_time = calculate_spell_cast_time_ms(calculate_spell_difficulty_variant(spell_index));
		if (!can_attempt_spell(Q62D, calculate_spell_difficulty_variant(spell_index))) {
			failed = 0x01;
		}
		if (!failed) {
			if (testAndLearnSkill(Q62D, 0x17, cast_time, 0x32) <= 0x00) {
				failed = 0x01;
			}
		}
		if (failed) {
			systemMessage(Q62D, "You fail to inscribe the scroll, and the scroll is ruined.");
			destroyOne(Q56M);
			return();
		}
		int scroll_type = get_spell_graphic_id(spell_index);
		Q43Q = requestCreateObjectAt(scroll_type, getLocation(Q62D));
		destroyOne(Q56M);
		string scroll_script;
		scroll_script = scroll_type;
		attachscript(Q43Q, scroll_script);
		int place_result;
		obj backpack = getBackpack(Q62D);
		if (canHold(backpack, Q43Q)) {
			place_result = putObjContainer(Q43Q, backpack);
			sfx(getLocation(Q62D), 0x0249, 0x00);
			systemMessage(Q62D, "You inscribe the spell and put the scroll in your backpack.");
		} else {
			if (isValid(Q56M)) {
				place_result = teleport(Q56M, getLocation(Q62D));
			}
			sfx(getLocation(Q62D), 0x0249, 0x00);
			systemMessage(Q62D, "You inscribe the spell and put the scroll at your feet.");
		}
		if (isValid(Q56M)) {
			if (hasObjVar(Q56M, "inUse")) {
				removeObjVar(Q56M, "inUse");
			}
			if (hasScript(Q56M, "removeinuse")) {
				detachScript(Q56M, "removeinuse");
			}
		}
	} else {
		systemMessage(Q62D, "You fail to inscribe the scroll, and the scroll is ruined.");
		destroyOne(Q56M);
		return();
	}
	return();
}

function void clear_all_spell_lists() {
	clearList(Q5V0);
	clearList(Q4PF);
	clearList(Q5QM);
	clearList(Q61M);
	clearList(Q4QW);
	clearList(Q4P4);
	clearList(Q5T7);
	clearList(Q5RM);
	clearList(Q4NI);
	if (hasObjVar(Q56M, "inUse")) {
		removeObjVar(Q56M, "inUse");
	}
	if (hasScript(Q56M, "removeinuse")) {
		removeObjVar(Q56M, "removeinuse");
	}
	return();
}

trigger callback(0x1B) {
	if (hasObjVar(Q56M, "inUse")) {
		removeObjVar(Q56M, "inUse");
	}
	if (hasObjVar(Q5U9, "inUse")) {
		removeObjVar(Q5U9, "inUse");
	}
	return(0x01);
}
