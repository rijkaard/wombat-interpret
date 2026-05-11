inherits sndfx;

function obj find_bounty_claim_for_killer(obj guard, obj killer) {
	obj current_item_in_contents;
	obj unused_variable;
	obj container_object = findClosestBBoard(getLocation(guard));
	list container_contents_list;
	int found_index = 0x00;
	int blah;
	string gold_amount_string;
	int Q463;
	getContents(container_contents_list, container_object);
	int contents_item_count = numInList(container_contents_list);
	for (int i = 0x00; i < contents_item_count; i++) {
		current_item_in_contents = container_contents_list[i];
		if (getObjType(current_item_in_contents) == 0x0EB0) {
			if (0x00) {
				blah = getResource(Q463, current_item_in_contents, "gold", 0x03, 0x02);
				gold_amount_string = Q463;
				bark(guard, "Message has " + gold_amount_string + " gold reward.");
			}
			if (hasObjVar(current_item_in_contents, "killer")) {
				unused_variable = getObjVar(current_item_in_contents, "killer");
				if (killer == unused_variable) {
					if (0x00) {
						bark(guard, "Posting for " + getName(killer) + " found!");
						blah = getResource(Q463, current_item_in_contents, "gold", 0x03, 0x02);
						gold_amount_string = Q463;
						bark(guard, "Message has " + gold_amount_string + " gold reward.");
					}
					return(current_item_in_contents);
				}
			}
		}
	}
	return(NULL());
}

trigger give {
	if (getObjType(givenobj) != 0x1DA0) {
		return(0x01);
	}
	if (!hasObjVar(givenobj, "bountyObjID")) {
		bark(this, "'Tis a decapitated head. How disgusting.");
		return(0x00);
	}
	if (!hasObjVar(givenobj, "bountyClaimant")) {
		bark(this, "'Tis a decapitated head. How disgusting.");
		return(0x00);
	}
	obj killer = getObjVar(givenobj, "bountyObjID");
	obj Q4DA = getObjVar(givenobj, "bountyClaimant");
	obj Q58D = find_bounty_claim_for_killer(this, killer);
	if (Q58D == NULL()) {
		bark(this, "There is indeed a price on this head, but not here. Travel on, my friend, to a precinct of the guards that will pay thee.");
		return(0x00);
	}
	if (getNotorietyLevel(giver) < 0x01) {
		bark(this, "We only accept bounty hunting from honorable folk! Away with thee!");
		return(0x00);
	}
	if (giver != Q4DA) {
		bark(this, "I had heard that this scum was taken care of. But thou didst not do the deed, and thus shall not get the reward!");
		deleteObject(Q58D);
		return(0x00);
	}
	deleteObject(givenobj);
	int Q463;
	string Q4GQ;
	int blah = getResource(Q463, Q58D, "gold", 0x03, 0x02);
	Q4GQ = Q463;
	obj reward = createNoResObjectAt(0x0EED, getLocation(giver));
	transferResources(reward, Q58D, Q463, "gold");
	if (giveItem(giver, reward) == NULL()) {
		int Q4TR = teleport(reward, getLocation(giver));
	}
	string Q65L = "The reward is " + Q463 + " gold pieces. Here you go!");
	bark(this, Q65L);
	deleteObject(Q58D);
	sfx(getLocation(giver), 0x35, 0x00);
	return(0x00);
}
