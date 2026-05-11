inherits spelskil;

function void load_reagent_collection(obj usedon) {
	int dummy;
	for (int i = 0x00; i < 0x0B; i++) {
		obj garlic_reagent = requestCreateObjectIn(0x0F7A, usedon);
		if (garlic_reagent == NULL()) {
			return();
		}
		obj ginseng_reagent = requestCreateObjectIn(0x0F7B, usedon);
		if (ginseng_reagent == NULL()) {
			return();
		}
		obj mandrake_root = requestCreateObjectIn(0x0F84, usedon);
		if (mandrake_root == NULL()) {
			return();
		}
		obj nightshade_herb = requestCreateObjectIn(0x0F85, usedon);
		if (nightshade_herb == NULL()) {
			return();
		}
		obj blood_moss_herb = requestCreateObjectIn(0x0F86, usedon);
		if (blood_moss_herb == NULL()) {
			return();
		}
		obj black_pearl_reagent = requestCreateObjectIn(0x0F88, usedon);
		if (black_pearl_reagent == NULL()) {
			return();
		}
		obj sulfurous_ash = requestCreateObjectIn(0x0F8C, usedon);
		if (sulfurous_ash == NULL()) {
			return();
		}
		obj spider_silk_reagent = requestCreateObjectIn(0x0F8D, usedon);
		if (spider_silk_reagent == NULL()) {
			return();
		}
	}
	return();
}

trigger creation {
	load_reagent_collection(this);
	return(0x00);
}
