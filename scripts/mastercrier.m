inherits globals;

member list Q641;

trigger message("towncrieradd") {
	obj it = args[0x00];
	if (!isInList(Q641, it)) {
		appendToList(Q641, it);
	}
	return(0x01);
}

trigger message("towncrierremove") {
	obj it = args[0x00];
	if (isInList(Q641, it)) {
		removeSpecificItem(Q641, it);
	}
	return(0x01);
}

function void broadcast_to_criers(string Q56W, list args) {
	int num = numInList(Q641);
	for (int i = 0x00; i < num; i++) {
		obj it = Q641[i];
		multiMessage(it, msg_key, args);
	}
	return();
}

trigger message("towncrieraddmessage") {
	broadcast_to_criers("towncrieraddmessage", args);
	return(0x01);
}

trigger message("towncrierremovemessage") {
	broadcast_to_criers("towncrierremovemessage", args);
	return(0x01);
}

trigger decay {
	return(0x00);
}
