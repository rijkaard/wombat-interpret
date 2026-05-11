inherits spelskil;

function void detect_hidden_objects(obj user, loc place) {
	loc Q4VS = getLocation(user);
	faceHere(user, getDirectionInternal(Q4VS, place));
	int found_hidden = 0x00;
	if (testSkill(user, 0x0E)) {
		list nearby_entities;
		list nearby_objects_list;
		getMobsInRange(nearby_entities, place, 0x02);
		getObjectsInRange(nearby_objects_list, place, 0x02);
		concatList(nearby_entities, nearby_objects_list);
		for (int x = 0x00; x < numInList(nearby_entities); x++) {
			if (!isMobile(nearby_entities[x])) {
				if (hasObjVar(nearby_entities[x], "trapLevel")) {
					barkTo(nearby_entities[x], user, "You notice something funny about this object.");
					found_hidden = 0x01;
				}
			}
			if (isInvisible(nearby_entities[x]) && !isEditing(nearby_entities[x])) {
				found_hidden = 0x01;
				setInvisible(nearby_entities[x], 0x00);
				if (isPlayer(nearby_entities[x])) {
					barkTo(nearby_entities[x], nearby_entities[x], "You have been revealed!");
				}
			}
		}
	}
	if (!found_hidden) {
		systemMessage(user, "You can see nothing hidden there.");
	}
	return();
}

trigger message("canUseSkill") {
	return(0x00);
}

trigger callback(0x4D) {
	detachScript(this, "detcthid");
	return(0x00);
}

trigger message("useSkill") {
	callback(this, 0x0A, 0x4D);
	systemMessage(this, "Where will you search?");
	targetLoc(this, this);
	return(0x00);
}

trigger targetloc {
	if (!isInMap(place)) {
		return(0x00);
	}
	detect_hidden_objects(user, place)return(0x00);
}
