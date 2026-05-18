inherits housedeed;

function void placeholder_cleanup_function(obj house, loc place) {
	obj Q63A;
	if (house != NULL()) {
		setZ(place, getZ(place) + 0x07);
		setX(place, getX(place) - 0x01);
		setY(place, getY(place) - 0x02);
		Q63A = createGlobalObjectAt(0x1019, place);
		mark_for_multi_delete(Q63A);
		setX(place, getX(place) + 0x02);
		Q63A = createGlobalObjectAt(0x1061, place);
		mark_for_multi_delete(Q63A);
		setX(place, getX(place) + 0x01);
		Q63A = createGlobalObjectAt(0x1062, place);
		mark_for_multi_delete(Q63A);
	}
	return();
}
