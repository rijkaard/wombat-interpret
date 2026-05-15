inherits housedeed;

function void setup_extras(obj Q5AO, loc Q5CV) {
	obj item;
	if (Q5AO != NULL()) {
		setZ(Q5CV, getZ(Q5CV) + 0x07);
		setX(Q5CV, getX(Q5CV) - 0x02);
		setY(Q5CV, getY(Q5CV) + 0x01);
		item = createGlobalObjectAt(0x1074, Q5CV);
		mark_for_multi_delete(item);
		setY(Q5CV, getY(Q5CV) - 0x03);
		setX(Q5CV, getX(Q5CV) + 0x03);
		item = createGlobalObjectAt(0x1070, Q5CV);
		mark_for_multi_delete(item);
	}
	return();
}
