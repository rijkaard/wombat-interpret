function int create_objects_in_container(obj Q4E2, int Q65M) {
	int num = 0x00;
	obj crystal_obj;
	for (; num < item_type_id; num++) {
		crystal_obj = createGlobalObjectIn(item_type_id, target_container);
	}
	return(0x01);
}

trigger speech("*") {
	int Q5NC = create_objects_in_container(this, 0x13FA);
	return(0x01);
}
