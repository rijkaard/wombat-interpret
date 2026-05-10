inherits spelskil;

function int Q4JJ(obj user, obj usedon) {
	int Q5NC = 0x00;
	if (Q50G(usedon)) {
		loc user_loc = getLocation(user);
		loc there = getLocation(usedon);
		faceHere(user, getDirectionInternal(user_loc, there));
		doLocAnimation(there, 0x376A, 0x09, 0x14, 0x00, 0x00);
		sfx(there, 0x0201, 0x00);
		if (hasScript(usedon, "destroy")) {
			deleteObject(usedon);
			Q5NC = 0x01;
		}
	}
	Q5UQ(this);
	return(Q5NC);
}
