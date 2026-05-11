inherits globals;

function void change_object_type_and_scripts(obj Q5G0, int newType) {
	int old_object_type = getObjType(target_object);
	string old_type_string = old_object_type;
	string new_type_string = newType;
	if (old_object_type != newType) {
		setType(target_object, newType);
		attachScript(target_object, new_type_string);
		detachScript(target_object, old_type_string);
	}
	return();
}
