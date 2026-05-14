inherits globals;

forward void addMessage(list );

forward void show_messages();

forward int find_message_index(string );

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

function void show_messages() {
	list messages;
	getObjListVar(messages, this, "oracleMessages");
	if (numInList(messages) < 0x01) {
		bark(this, "No messages are set.");
		return();
	}
	string keyword;
	string t;
	list entry;
	for (int i = 0x00; i < numInList(messages); i++) {
		copyList(entry, messages[i]);
		keyword = entry[0x00];
		t = entry[0x01];
		bark(this, "'" + t + "', Keyword: '" + keyword + "'.'");
	}
	return();
}

function int find_message_index(string keyword) {
	int idx;
	list a;
	getObjListVar(a, this, "oracleMessages");
	list entry;
	string stored_keyword;
	for (int i = 0x00; i < numInList(a); i++) {
		copyList(entry, a[i]);
		stored_keyword = entry[0x00];
		if (keyword == stored_keyword) {
			return(idx);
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
	int Q4Y2 = find_message_index(text);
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
		show_messages();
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

function int match_keyword_index(list w) {
	list a;
	getObjListVar(a, this, "oracleMessages");
	string keyword;
	string word;
	list entry;
	for (int i = 0x00; i < numInList(w); i++) {
		word = w[i];
		for (int j = 0x00; j < numInList(a); j++) {
			copyList(entry, a[j]);
			keyword = entry[0x00];
			if (keyword == word) {
				return(j);
			}
		}
	}
	return(0xFF);
}

function string get_message_text(int idx) {
	list entry;
	list a;
	getObjListVar(a, this, "oracleMessages");
	copyList(entry, a[idx]);
	string text = entry[0x01];
	return(text);
}

trigger speech("*") {
	if (getDistanceInTiles(getLocation(this), getLocation(speaker)) > 0x04) {
		return(0x01);
	}
	list Q69B;
	split(Q69B, arg);
	int Q4QI = match_keyword_index(Q69B);
	if (Q4QI != 0xFF) {
		bark(this, get_message_text(Q4QI));
		return(0x00);
	}
	return(0x01);
}
