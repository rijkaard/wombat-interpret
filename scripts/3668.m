inherits itemmanip;

trigger lookedat {
	barkTo(this, looker, "pile of boards");
	if (testSkill(looker, 0x0B)) {
		describe_resource_contents(looker, "wood");
	}
	return(0x00);
}
