inherits sndfx;

trigger creation {
	if (!hasObjVar(this, "nonHuman")) {
		return(0x00);
	}
	int Q519 = getObjVar(this, "nonHuman");

member int sfx_id;
	switch(Q519) {
	case 0x00
		setDefaultTextHue(this, 0x22);
		sfx_id = 0x01B0;
		break;
	case 0x01
		setDefaultTextHue(this, 0x59);
		sfx_id = 0x01D2;
		break;
	case 0x02
		setDefaultTextHue(this, 0x3A);
		sfx_id = 0x01A2;
		break;
	case 0x03
		setDefaultTextHue(this, 0x95);
		sfx_id = 0x01B6;
		break;
	default
	}
	return(0x01);
}

function void generate_nonhuman_speech(obj this, int Q52S) {
	string full_utterance;
	int word_count = random(0x02, max_word_count);
	int syllables_per_word;
	string current_syllable;
	string word_separator;
	int punctuation_chance;
	int capitalize_next_word;
	for (int i = 0x00; i < word_count; i++) {
		word_separator = " ";
		capitalize_next_word = 0x00;
		if (i != 0x00) {
			punctuation_chance = random(0x01, 0x0F);
			if (punctuation_chance < 0x0B) {
				word_separator = " ";
			} else {
				capitalize_next_word = 0x01;
				if (punctuation_chance > 0x0D) {
					word_separator = "! ";
				} else {
					word_separator = ". ";
				}
			}
		}
		if (random(0x00, 0x0A) < 0x03) {
			syllables_per_word = random(0x01, 0x05);
		} else {
			syllables_per_word = random(0x01, 0x03);
		}
		int nonhuman_type = 0x00;
		if (hasObjVar(this, "nonHuman")) {
			nonhuman_type = getObjVar(this, "nonHuman");
		}
		for (int syllable_index = 0x00; syllable_index < syllables_per_word; syllable_index++) {
			if (nonhuman_type == 0x00) {
				current_syllable = getOrcishSyllable(random(0x00, 0x7FFF));
			} else {
				if (nonhuman_type == 0x01) {
					current_syllable = getWispishSyllable(random(0x00, 0x7FFF));
				} else {
					if (nonhuman_type == 0x02) {
						current_syllable = getLizardishSyllable(random(0x00, 0x7FFF));
					} else {
						current_syllable = getRattishSyllable(random(0x00, 0x7FFF));
					}
				}
			}
			if ((syllable_index == 0x00) && (capitalize_next_word == 0x01)) {
				toUpper(current_syllable, 0x00, 0x01);
			}
			concat(word_separator, current_syllable);
		}
		concat(full_utterance, word_separator);
	}
	if (random(0x01, 0x05) == 0x01) {
		concat(full_utterance, "!");
	} else {
		concat(full_utterance, ".");
	}
	toUpper(full_utterance, 0x00, 0x02);
	bark(this, full_utterance);
	sfx(getLocation(this), sfx_id, 0x00);
	return();
}

trigger speech("*") {
	if (!isPlayer(speaker)) {
		return(0x01);
	}
	if (isDead(speaker)) {
		return(0x01);
	}
	if (!canSeeObj(this, speaker)) {
		return(0x01);
	}
	list Q5YQ;
	getTargets(Q5YQ, this);
	if (numInList(Q5YQ) > 0x00) {
		return(0x01);
	}
	if (!isFacingPerson(this, speaker)) {
		return(0x01);
	}
	list args;
	string Q618;
	list Q69D;
	split(args, arg);
	int Q52S = numInList(args) + 0x03;
	list Q69B = "meat", "gold", "kill", "killing", "slay", "sword", "axe", "spell", "magic", "spells", "swords", "axes", "mace", "maces", "monster", "monsters", "food", "run", "escape", "away", "help", "dead", "die", "dying", "lose", "losing", "life", "lives", "death", "ghost", "ghosts", "british", "blackthorn", "guild", "guilds", "dragon", "dragons", "game", "games", "ultima", "silly", "stupid", "dumb", "idiot", "idiots", "cheesy", "cheezy", "crazy", "dork", "jerk", "fool", "foolish", "ugly", "insult", "scum";
	Q69D = "meat", "kill", "pound", "crush", "yum yum", "crunch", "destroy", "murder", "eat", "munch", "massacre", "food", "monster", "evil", "run", "die", "lose", "dumb", "idiot", "fool", "crazy", "jabber incomprehensibly", "dinner", "lunch", "breakfast", "fight", "battle", "doomed", "rip apart", "tear apart", "smash", "edible?", "shred", "disembowel", "ugly", "smelly", "stupid", "hideous", "smell", "tasty", "invader", "attack", "raid", "plunder", "pillage", "treasure", "loser", "lose", "scum";
	list Q69C;
	int Q4QI = 0x00;
	for (int i = 0x00; i < numInList(Q69B); i++) {
		Q618 = Q69B[i];
		if (isInList(args, Q618)) {
			Q4QI = 0x01;
			appendToList(Q69D, Q618);
			appendToList(Q69C, Q618);
		}
	}
	if (Q4QI) {
		generate_nonhuman_speech(this, ((Q52S / 0x02) + 0x01));
		string Q4XX;
		if (random(0x00, 0x01) == 0x01) {
			Q618 = Q69D[random(0x00, (numInList(Q69D) - 0x01))];
		} else {
			Q618 = Q69C[random(0x00, (numInList(Q69C) - 0x01))];
		}
		string Q46C = Q69D[random(0x00, (numInList(Q69D) - 0x01))];
		int Q60R = random(0x00, 0x05);
		switch(Q60R) {
		case 0x00
			Q4XX = " Me " + Q618 + "? ";
			break;
		case 0x01
			toUpper(Q618, 0x00, 0x01);
			Q4XX = Q618 + " thee! ";
			break;
		case 0x02
			toUpper(Q618, 0x00, 0x01);
			Q4XX = Q618 + "?";
			break;
		case 0x03
			toUpper(Q618, 0x00, 0x01);
			toUpper(Q46C, 0x00, 0x01);
			Q4XX = Q618 + "! " + Q46C + ". ";
			break;
		case 0x04
			toUpper(Q618, 0x00, 0x01);
			Q4XX = Q618 + ". ";
			break;
		case 0x05
			toUpper(Q618, 0x00, 0x01);
			toUpper(Q46C, 0x00, 0x01);
			Q4XX = Q618 + "? " + Q46C + ". ";
			break;
		default
			Q4XX = "";
			break;
		}
		bark(this, Q4XX);
		generate_nonhuman_speech(this, ((Q52S / 0x02) + 0x01));
		return(0x00);
	}
	generate_nonhuman_speech(this, Q52S);
	return(0x00);
}

trigger 0x64 enterrange(0x05) {
	if (!isPlayer(target)) {
		return(0x01);
	}
	generate_nonhuman_speech(this, 0x07);
	return(0x01);
}

function void bark_nonhuman_speech(list Q4OL) {
	string x = phrases[random(0x00, numInList(phrases) - 0x01)];
	generate_nonhuman_speech(this, 0x03);
	bark(this, x);
	return();
}

trigger 0x64 death {
	list death_phrases = "Revenge!", "NOOooo!", "I... I...", "Me no die!", "Me die!", "Must... not die...", "Oooh, me hurt...", "Me dying?";
	bark_nonhuman_speech(death_phrases);
	return(0x01);
}

trigger 0x64 killedtarget {
	list phrases = "Ha! Thou dead!", "Thou not attack me! ", "Die!", "Die! Die!", "There!", "Thou, die!", "Fight me not!", "Ha! Be ghost now!";
	bark_nonhuman_speech(phrases);
	return(0x01);
}

trigger 0x64 washit {
	list phrases;
	if (damamt < 0x01) {
		phrases = "Ha! Bad fighter!", "You miss!", "Bad aim!", "Enemy fight bad!", "Me fight better!", "Thou art doomed...";
		bark_nonhuman_speech(phrases);
		return(0x01);
	}
	if (damamt < 0x05) {
		phrases = "Ouch!", "Me not hurt bad!", "Thou fight bad.", "Thy blows soft!", "You bad with weapon!";
	} else {
		phrases = "Ouch! Me hurt!", "No, kill me not!", "Me hurt!", "Away with thee!", "Oof! That hurt!", "Aaah! That hurt...", "Good blow!";
	}
	bark_nonhuman_speech(phrases);
	return(0x01);
}
