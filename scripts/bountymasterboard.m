inherits globals;

member list bounty_list;

member list registered_board_list;

trigger decay {
	return(0x00);
}

trigger objectloaded {
	clearList(bounty_list);
	clearList(registered_board_list);
	callback(this, 0x0A, 0x2F);
	return(0x01);
}

function int calculate_bounty_list_start_index() {
	int total_bounty_count = numInList(bounty_list);
	int start = total_bounty_count - 0x14;
	if (start < 0x00) {
		start = 0x00;
	}
	return(start);
}

function int get_active_bounties_count() {
	return(numInList(bounty_list));
}

trigger lookedat {
	int start = calculate_bounty_list_start_index();
	int Q4NR = get_active_bounties_count();
	int Q55T = 0x00;
	int Q576 = 0x00;
	if (Q4NR > 0x00) {
		Q55T = oprlist(bounty_list[Q4NR - 0x01], 0x01);
		Q576 = oprlist(bounty_list[start], 0x01);
	}
	barkTo(this, looker, "" + Q4NR + " bounties starting at #" + start + " and ranging from " + Q576 + " to " + Q55T + " are posted on " + numInList(registered_board_list) + " bounty boards.");
	return(0x00);
}

function void update_bounty_boards(int start, int Q4NR) {
	if (hasCallback(this, 0x2F)) {
		return();
	}
	for (int board_index = numInList(registered_board_list) - 0x01; board_index >= 0x00; board_index--) {
		list args;
		multiMessage(registered_board_list[board_index], "clearBounties", args);
		for (int i = total_bounty_count - 0x01; i >= start; i--) {
			debugMessage("updating board#" + board_index + " with bounty#" + i + ".");
			multiMessage(registered_board_list[board_index], "setBounty", bounty_list[i]);
		}
	}
	return();
}

trigger callback(0x2F) {
	update_bounty_boards(calculate_bounty_list_start_index(), get_active_bounties_count());
	return(0x01);
}

trigger message("registerBoard") {
	appendToList(registered_board_list, sender);
	return(0x01);
}

function int addBounty(list args) {
	int bounty = args[0x01];
	int Q5T8 = numInList(bounty_list);
	for (int i = 0x00; i < Q5T8; i++) {
		int Q4FD = oprlist(bounty_list[i], 0x01);
		if (bounty <= Q4FD) {
			break;
		}
	}
	if (Q5T8 >= 0x32) {
		if (i <= 0x00) {
			return(0x00 - 0x01);
		}
		i--;
		removeItem(bounty_list, 0x00);
	}
	insertInList(bounty_list, args, i);
	return(i);
}

trigger message("updateBounty") {
	obj subject = args[0x00];
	int bounty = args[0x01];
	int Q5T8 = numInList(bounty_list);
	string name = args[0x02];
	debugMessage("Bounty updating:  " + bounty + " gold for " + name + ".");
	for (int i = 0x00; i < Q5T8; i++) {
		obj Q4FO = oprlist(bounty_list[i], 0x00);
		if (Q4FO == subject) {
			break;
		}
	}
	int Q45H;
	int start;
	if (i == Q5T8) {
		if (bounty == 0x00) {
			return(0x01);
		}
		Q45H = addBounty(args);
		start = calculate_bounty_list_start_index();
		if (Q45H < start) {
			return(0x01);
		}
		update_bounty_boards(start, get_active_bounties_count());
	} else {
		int Q5FW = oprlist(bounty_list[i], 0x01);
		debugMessage("updating existing bounty from " + Q5FW + " to " + bounty + ".");
		if (Q5FW == bounty) {
			return(0x01);
		}
		removeItem(bounty_list, i);
		if (bounty > 0x00) {
			Q45H = addBounty(args);
			if (i < Q45H) {
				i = Q45H;
			}
		}
		start = calculate_bounty_list_start_index();
		if (i < start) {
			return(0x01);
		}
		update_bounty_boards(start, get_active_bounties_count());
	}
	return(0x01);
}
