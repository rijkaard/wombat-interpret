inherits guildbase;

function void send_location_to_relay() {
	list args;
	appendToList(args, getLocation(this));
	multiMessageToLoc(getRelayLoc(this), "collect", args);
	return();
}

trigger online {
	send_location_to_relay();
	return(0x01);
}

trigger serverswitch {
	send_location_to_relay();
	return(0x01);
}

trigger message("requestCollection") {
	send_location_to_relay();
	return(0x01);
}
