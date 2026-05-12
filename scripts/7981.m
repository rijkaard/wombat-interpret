inherits scrollbase;

trigger objectloaded {
	validate_and_configure_scroll(this);
	return(0x01);
}

trigger creation {
	attachScript(this, "reactarm");
	setObjVar(this, "lookAtText", "A Reactive Armor Scroll");
	setObjVar(this, "isScroll", 0x00);
	return(0x00);
}

trigger callback(0x48) {
	cleanup_spellbook_item(this);
	return(0x00);
}
