inherits itemmanip;

function void consume_food(obj user, int Q4QY) {
	if (isAtHome(this)) {
		systemMessage(user, "You can't eat that, it belongs to someone else.");
		return();
	}
	loc food_location = getLocation(this);
	int food_satiety_value = getObjVar(this, "satiety");
	int satiety = getSatiety(user);
	if (satiety > 0x18) {
		systemMessage(user, "You are simply too full to eat any more!");
		return();
	}
	addSatiety(user, food_satiety_value);
	addFatigue(user, food_satiety_value);
	if (satiety < 0x05) {
		systemMessage(user, "You eat the food, but are still extremely hungry.");
	}
	if ((satiety >= 0x05) && (satiety < 0x0A)) {
		systemMessage(user, "You eat the food, and begin to feel more satiated.");
	}
	if ((satiety >= 0x0A) && (satiety < 0x14)) {
		systemMessage(user, "After eating the food, you feel much less hungry.");
	}
	if ((satiety >= 0x14) && (satiety < 0x18)) {
		systemMessage(user, "You feel quite full after consuming the food.");
	}
	if (satiety >= 0x18) {
		systemMessage(user, "You manage to eat the food, but you are stuffed!");
	}
	int eating_sound_random = random(0x01, 0x03);
	if (eating_sound_random == 0x01) {
		sfx(food_location, 0x3A, 0x00);
	}
	if (eating_sound_random == 0x02) {
		sfx(food_location, 0x3B, 0x00);
	}
	if (eating_sound_random == 0x03) {
		sfx(food_location, 0x3C, 0x00);
	}
	if (replacement_item_type_id != 0x00) {
		obj created_replacement_object = createGlobalObjectOn(this, replacement_item_type_id);
		destroyOne(this);
	} else {
		destroyOne(this);
	}
	return();
}
