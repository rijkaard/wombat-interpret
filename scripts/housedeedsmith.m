inherits housedeed;

function void placeholder_cleanup_function(obj house, loc place) {
	obj Q63A;
	if (house != NULL()) {
		setZ(place, getZ(place) + 0x07);
		Q63A = createGlobalObjectAt(0x0FAF, place);
		mark_for_multi_delete(Q63A);
		setX(place, getX(place) + 0x01);
		Q63A = createGlobalObjectAt(0x0FB1, place);
		mark_for_multi_delete(Q63A);
	}
	return();
}
