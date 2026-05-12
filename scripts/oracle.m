inherits globals;

forward void addMessage(list );

forward void display_oracle_messages();

forward int find_oracle_message_index(string );

member string pending_message_text;

trigger creation {
	list Q58D;
	setObjVar(this, "oracleMessages", Q58D);
	return(0x00);
}

function void addMessage(list Q58D) {
	list Q45T;
	getObjListVar(Q45T, this, "oracleMessages");
	appendToList(Q45T, Q58D);
	setObjVar(this, "oracleMessages", Q45T);
	bark(this, "Message added.");
	return();
}

function void display_oracle_messages() {
	list oracle_messages;
	getObjListVar(oracle_messages, this, "oracleMessages");
	if (numInList(oracle_messages) < 0x01) {
		bark(this, "No messages are set.");
		return();
	}
	string message_keyword;
	string t;
	list current_message_record;
	for (int i = 0x00; i < numInList(oracle_messages); i++) {
		copyList(current_message_record, oracle_messages[i]);
		message_keyword = current_message_record[0x00];
		t = current_message_record[0x01];
		bark(this, "'" + t + "', Keyword: '" + message_keyword + "'.'");
	}
	return();
}

function int find_oracle_message_index(string Q51K) {
	int message_index;
	list a;
	getObjListVar(a, this, "oracleMessages");
	list current_message_record;
	string record_keyword;
	for (int i = 0x00; i < numInList(a); i++) {
		copyList(current_message_record, a[i]);
		record_keyword = current_message_record[0x00];
		if (target_message_keyword == record_keyword) {
			return(message_index);
		}
	}
	return(0x00 - 0x01);
}

trigger textentry(0x22) {
	pending_message_text = text;
	bark(this, "Adding text '" + pending_message_text + "'.");
	systemMessage(sender, "Enter the keyword that will trigger this response.");
	textEntry(this, sender, 0x24, 0x00, "");
	return(0x00);
}

trigger textentry(0x24) {
	list u = text, pending_message_text;
	addMessage(u);
	return(0x00);
}

trigger textentry(0x23) {
	int Q4Y2 = find_oracle_message_index(text);
	if (Q4Y2 == (0x00 - 0x01)) {
		systemMessage(sender, "That keyword was not found.");
		return(0x00);
	}
	list a;
	getObjListVar(a, this, "oracleMessages");
	removeItem(a, Q4Y2);
	systemMessage(sender, "Oracle string removed.");
	setObjVar(this, "oracleMessages", a);
	return(0x00);
}

trigger use {
	int Q45V = 0x00;
	if (hasObjVar(user, "allowedToEditOracle")) {
		Q45V = 0x01;
	}
	if (isEditing(user)) {
		Q45V = 0x01;
	}
	if (!Q45V) {
		return(0x01);
	}
	list Q56N;
	appendToList(Q56N, 0x00);
	appendToList(Q56N, "View conversation strings.");
	appendToList(Q56N, 0x01);
	appendToList(Q56N, "Add a conversation string.");
	appendToList(Q56N, 0x02);
	appendToList(Q56N, "Remove a conversation string.");
	appendToList(Q56N, 0x03);
	appendToList(Q56N, "Clear all conversation strings.");
	selectType(user, this, 0x3A, "ORACLE CONTROL MENU", Q56N);
	return(0x00);
}

trigger typeselected(0x3A) {
	if (listindex == 0x00) {
		return(0x00);
	}
	switch(objtype) {
	case 0x00
		display_oracle_messages();
		break;
	case 0x01
		systemMessage(user, "Enter the text of the oracle message:");
		textEntry(this, user, 0x22, 0x00, "");
		break;
	case 0x02
		systemMessage(user, "Enter the keyword of the message to remove:");
		textEntry(this, user, 0x23, 0x00, "");
		break;
	case 0x03
		list Q48F;
		setObjVar(this, "oracleMessages", Q48F);
		systemMessage(user, "All oracle messages cleared.");
		break;
	default
		return(0x00);
		break;
	}
	return(0x00);
}

function int find_first_matching_message_index(list w) {
	list a;
	getObjListVar(a, this, "oracleMessages");
	string target_message_keyword;
	string input_keyword;
	list current_message_record;
	for (int i = 0x00; i < numInList(w); i++) {
		input_keyword = w[i];
		for (int board_index = 0x00; board_index < numInList(a); board_index++) {
			copyList(current_message_record, a[board_index]);
			target_message_keyword = current_message_record[0x00];
			if (target_message_keyword == input_keyword) {
				return(board_index);
			}
		}
	}
	return(0xFF);
}

function string get_oracle_message_text(int Q4XT) {
	list current_message_record;
	list a;
	getObjListVar(a, this, "oracleMessages");
	copyList(current_message_record, a[message_record_index]);
	string message_text = current_message_record[0x01];
	return(message_text);
}

trigger speech("*") {
	if (getDistanceInTiles(getLocation(this), getLocation(speaker)) > 0x04) {
		return(0x01);
	}
	list Q69B;
	split(Q69B, arg);
	int Q4QI = find_first_matching_message_index(Q69B);
	if (Q4QI != 0xFF) {
		bark(this, get_oracle_message_text(Q4QI));
		return(0x00);
	}
	return(0x01);
}
