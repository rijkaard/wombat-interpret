inherits spelskil;

function void apply_armor_bonus(obj Q4XN, int val) {
	int new_max_armor_class = getMaxArmorClass(crystal_obj);
	new_max_armor_class = new_max_armor_class + val;
	int has_crystal_var = setMaxArmorClass(this, new_max_armor_class);
	return();
}
