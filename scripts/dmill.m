inherits housedeed;

function void placeholder_cleanup_function(obj house, loc place) {
	obj Q63A;
	if (house != NULL()) {
		loc Q5IO;
		Q5IO = place;
		changeLoc(Q5IO, 0x05, 0x00 - 0x06, 0x07);
		Q63A = createGlobalObjectAt(0x0943, Q5IO);
		mark_for_multi_delete(Q63A);
		changeLoc(Q5IO, 0x00 - 0x01, 0x00, 0x00);
		Q63A = createGlobalObjectAt(0x0944, Q5IO);
		mark_for_multi_delete(Q63A);
		changeLoc(Q5IO, 0x01, 0x00, 0x15);
		Q63A = createGlobalObjectAt(0x08D2, Q5IO);
		mark_for_multi_delete(Q63A);
		Q5IO = place;
		changeLoc(Q5IO, 0x03, 0x00, 0x08);
		Q63A = createGlobalObjectAt(0x192C, Q5IO);
		mark_for_multi_delete(Q63A);
		changeLoc(Q5IO, 0x00, 0x01, 0x00);
		Q63A = createGlobalObjectAt(0x192E, Q5IO);
		mark_for_multi_delete(Q63A);
		changeLoc(Q5IO, 0x00, 0x01, 0x00);
		Q63A = createGlobalObjectAt(0x1937, Q5IO);
		mark_for_multi_delete(Q63A);
	}
	return();
}
