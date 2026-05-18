inherits housedeed;

function void placeholder_cleanup_function(obj house, loc place) {
	obj Q63A;
	if (house != NULL()) {
		setZ(place, getZ(place) + 0x07);
		setX(place, getX(place) - 0x02);
		setY(place, getY(place) - 0x02);
		Q63A = createGlobalObjectAt(0x192C, place);
		mark_for_multi_delete(Q63A);
		setY(place, getY(place) + 0x01);
		Q63A = createGlobalObjectAt(0x192E, place);
		mark_for_multi_delete(Q63A);
		setY(place, getY(place) + 0x01);
		Q63A = createGlobalObjectAt(0x1930, place);
		mark_for_multi_delete(Q63A);
		setY(place, getY(place) - 0x02);
		setX(place, getX(place) + 0x02);
		Q63A = createGlobalObjectAt(0x0931, place);
		mark_for_multi_delete(Q63A);
		setX(place, getX(place) + 0x01);
		Q63A = createGlobalObjectAt(0x0930, place);
		mark_for_multi_delete(Q63A);
	}
	return();
}
