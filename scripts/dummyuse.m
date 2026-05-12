function void on_use(obj usedon) {
	return;
}

trigger use {
	on_use(this);
	return(0x01);
}
