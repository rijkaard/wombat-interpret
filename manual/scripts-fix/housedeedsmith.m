inherits housedeed;

function void setup_extras(obj Q5AO, loc Q5CV) {
	obj item;
	if (Q5AO != NULL()) {
		setZ(Q5CV, getZ(Q5CV) + 0x07);
		item = createGlobalObjectAt(0x0FAF, Q5CV);
		mark_for_multi_delete(item);
		setX(Q5CV, getX(Q5CV) + 0x01);
		item = createGlobalObjectAt(0x0FB1, Q5CV);
		mark_for_multi_delete(item);
	}
	return();
}
