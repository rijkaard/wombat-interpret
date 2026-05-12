inherits spelskil;

function void apply_armor_bonus(obj Q4XN, int val) {
	int new_max_armor_class = getMaxArmorClass(armor);
	new_max_armor_class = new_max_armor_class + val;
	int result = setMaxArmorClass(this, new_max_armor_class);
	return();
}
