inherits quest_general_funcs;

trigger creation {
	if (!hasObjVar(this, "questDeliverReason")) {
		debugMessage("Attempted to attach quest-deliver-asker without supplying a reason.");
		detachScript(this, "quest_deliver_asker");
		return(0x01);
	}
	if (!hasObjVar(this, "questDeliverObject")) {
		debugMessage("Attempted to attach quest-deliver-asker without supplying an object.");
		detachScript(this, "quest_fetch_asker");
		return(0x01);
	}
	if (!hasObjVar(this, "questItemDestination")) {
		debugMessage("Attempted to attach quest-deliver-asker without supplying a destination.");
		detachScript(this, "quest_fetch_asker");
		return(0x01);
	}

member string reason = getObjVar(this, "questDeliverReason");

member obj deliver_obj;

member obj destination;
	deliver_obj = getObjVar(this, "questDeliverObject");
	destination = getObjVar(this, "questItemDestination");
	return(0x01);
}

trigger 0x64 enterrange(0x05) {
	if (!is_valid_target(this, target)) {
		return(0x01);
	}
	string Q58D = get_intro_opener(target);
	string Q612;
	if (Q59U != NULL()) {
		Q612 = getName(Q59U);
	}
	Q58D = Q58D + Q59W + Q612 + ". ";
	Q58D = Q58D + "Couldst thou take this one to " + getName(Q59I) + "? ";
	Q58D = Q58D + get_reward_phrase(Q59I);
	Q58D = Q58D + " Payment will be upon delivery. Say 'agreed' if thou dost agree.";
	setObjVar(this, "questIntroMessage", Q58D);
	setObjVar(this, "questTarget", target);
	setObjVar(this, "questJustAsked", target);
	approach_target(this, target);
	return(0x01);
}

trigger speech("*") {
	if (!hasObjVar(this, "questJustAsked")) {
		return(0x01);
	}
	obj them = getObjVar(this, "questJustAsked");
	if (them != speaker) {
		return(0x01);
	}
	removeObjVar(this, "questJustAsked");
	list args;
	split(args, arg);
	if (!isInList(args, "agreed")) {
		return(0x01);
	}
	bark(this, "I thank thee! In that case, I wash my hands of the task. Here is the item.");
	setObjVar(Q59U, "valueless", 0x01);
	if (giveItem(speaker, Q59U) == NULL()) {
		int teleport_result = teleport(Q59U, getLocation(speaker));
	}
	removeObjVar(this, "questDeliverObject");
	removeObjVar(this, "questItemDestination");
	removeObjVar(this, "questDeliverReason");
	removeObjVar(this, "isActor");
	detachScript(this, "quest_deliver_asker");
	return(0x00);
}
