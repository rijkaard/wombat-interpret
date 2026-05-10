inherits hintupdate;

trigger decay {
	int Q65M = 0x02;
	int gold_amount = 0x00;
	if (!getResource(gold_amount, this, "magic", 0x03, 0x02)) {
		if (hasObjVar(this, "hintValue")) {
			gold_amount = getObjVar(this, "hintValue");
		} else {
			gold_amount = 0x01;
		}
	}
	if (gold_amount < 0x14) {
		Q65M = 0x03;
	} else {
		if (gold_amount < 0x50) {
			Q65M = 0x02;
		} else {
			Q65M = 0x00;
		}
	}
	hintupdate(Q65M, this);
	return(0x01);
}
