inherits spelskil;

function void load_reagent_collection(obj usedon) {
	int dummy;
	for (int i = 0x00; i < 0x0B; i++) {
		obj garlic = requestCreateObjectIn(0x0F7A, usedon);
		if (garlic == NULL()) {
			return();
		}
		obj ginseng = requestCreateObjectIn(0x0F7B, usedon);
		if (ginseng == NULL()) {
			return();
		}
		obj mandrake_root = requestCreateObjectIn(0x0F84, usedon);
		if (mandrake_root == NULL()) {
			return();
		}
		obj nightshade = requestCreateObjectIn(0x0F85, usedon);
		if (nightshade == NULL()) {
			return();
		}
		obj blood_moss = requestCreateObjectIn(0x0F86, usedon);
		if (blood_moss == NULL()) {
			return();
		}
		obj black_pearl = requestCreateObjectIn(0x0F88, usedon);
		if (black_pearl == NULL()) {
			return();
		}
		obj sulfurous_ash = requestCreateObjectIn(0x0F8C, usedon);
		if (sulfurous_ash == NULL()) {
			return();
		}
		obj spider_silk = requestCreateObjectIn(0x0F8D, usedon);
		if (spider_silk == NULL()) {
			return();
		}
	}
	return();
}

trigger creation {
	load_reagent_collection(this);
	return(0x00);
}
