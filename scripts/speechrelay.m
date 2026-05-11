function void register_speech_relay() {
	obj target_container = containedBy(this);
	if (target_container == NULL()) {
		return();
	}
	list transmitList;
	clearList(transmitList);
	if (hasObjVar(target_container, "transmitList")) {
		getObjListVar(transmitList, target_container, "transmitList");
	} else {
		attachScript(target_container, "speechrelay");
	}
	prependToList(transmitList, this);
	setObjVar(target_container, "transmitList", transmitList);
	return();
}

function void unregister_speech_relay() {
	obj target_container = containedBy(this);
	if (target_container == NULL()) {
		return();
	}
	if (hasObjVar(target_container, "transmitList")) {
		list transmitList;
		clearList(transmitList);
		getObjListVar(transmitList, target_container, "transmitList");
		removeSpecificItem(transmitList, this);
		if (numInList(transmitList) == 0x00) {
			removeObjVar(target_container, "transmitList");
			list empty_message_args;
			message(target_container, "removefromparent", empty_message_args);
			detachScript(target_container, "speechrelay");
		} else {
			setObjVar(target_container, "transmitList", transmitList);
		}
	}
	return();
}

trigger message("removefromparent") {
	unregister_speech_relay();
	return(0x01);
}

trigger creation {
	register_speech_relay();
	return(0x01);
}

trigger wasdropped {
	register_speech_relay();
	return(0x01);
}

trigger wasgotten {
	unregister_speech_relay();
	return(0x01);
}

trigger message("speechrelay") {
	debugMessage("(speechrelay):" + getName(this) + ":");
	if (hasObjVar(this, "transmitList")) {
		list transmitList;
		clearList(transmitList);
		getObjListVar(transmitList, this, "transmitList");
		int Q515 = 0x00;
		for (int i = 0x00; i < numInList(transmitList); i++) {
			if (containedBy(transmitList[i]) == this) {
				message(transmitList[i], "speechrelay", args);
			} else {
				removeItem(transmitList, i);
				Q515++;
				i--;
			}
		}
		if (Q515) {
			if (numInList(transmitList) == 0x00) {
				unregister_speech_relay();
				removeObjVar(this, "transmitList");
				detachScript(this, "speechrelay");
			} else {
				setObjVar(this, "transmitList", transmitList);
			}
		}
		return(0x00);
	}
	message(this, "speechrelayed", args);
	return(0x00);
}

trigger speech("*") {
	list args;
	appendToList(args, speaker);
	appendToList(args, arg);
	message(this, "speechrelay", args)return(0x01);
}
