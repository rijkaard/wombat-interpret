inherits tilesets;

forward int is_location_excluded_from_scan(loc );

forward int is_valid_world_location(loc );

forward void apply_mountain_transition(loc );

forward void spawn_terrain_flora(loc );

forward void randomize_location_elevation(loc );

forward void set_random_tile(loc );

forward void shade_mountain_tile(loc );

forward void apply_water_embankment(loc );

forward void run_terrain_scan(int );

forward void restore_terrain_from_undo_history(int , loc );

forward void apply_terrain_raise(loc );

forward void apply_terrain_lower(loc );

forward void show_building_tools_menu(obj );

forward void request_elevation_filter_minimum();

forward void show_terrain_type_selector();

forward void request_terrain_scan_area();

forward void show_transition_type_menu();

forward void run_shade_mountains();

forward void show_embankment_type_selector();

forward void show_terrain_type_menu();

forward void prompt_elevation_and_randomization();

forward void show_random_tile_type_selector();

forward void run_undo_terrain();

forward void prompt_terrain_raise_amount();

forward void prompt_terrain_lower_amount();

trigger creation {

member obj gm;

member int elev_min;

member int elev_max;

member loc scan_start;

member loc scan_end;

member list tile_filter;

member int flora_type;

member list random_tiles;

member list transition_table;

member int elev_target;

member int elev_fudge;

member list undo_history;

member list mountain_tiles;

member list water_tiles;
	elev_min = 0x00 - 0x7F;
	elev_max = 0x7F;
	scan_start = 0x00, 0x00, 0x00;
	scan_end = 0x00, 0x00, 0x00;
	tile_filter = "None";
	transition_table = "None";
	return(0x01);
}

function int is_location_excluded_from_scan(loc Q5H7) {
	int elevation_value = getZ(location_to_check);
	if (elevation_value < elev_min) {
		return(0x01);
	}
	if (elevation_value > elev_max) {
		return(0x01);
	}
	if (numInList(tile_filter) < 0x02) {
		return(0x00);
	}
	int t = getTile(location_to_check);
	if (!isInList(tile_filter, t)) {
		return(0x01);
	}
	return(0x00);
}

function int is_valid_world_location(loc place) {
	int x = getX(place);
	int y = getY(place);
	int elevation_value = getZ(place);
	if (x < 0x00) {
		return(0x00);
	}
	if (x > 0x0BB8) {
		return(0x00);
	}
	if (y < 0x00) {
		return(0x00);
	}
	if (y > 0x0BB8) {
		return(0x00);
	}
	if (elevation_value > 0x7F) {
		return(0x00);
	}
	if (elevation_value < (0x00 - 0x7F)) {
		return(0x00);
	}
	return(0x01);
}

function int is_mountain_tile(int t) {
	return(isInList(mountain_tiles, t));
}

function int is_water_tile(int t) {
	return(isInList(water_tiles, t));
}

function void apply_mountain_transition(loc place) {
	int upper_left_tile;
	int upper_tile;
	int upper_right_tile;
	int left;
	int right;
	int lower_left_tile;
	int lower;
	int lower_right_tile;
	int current_tile = getTile(place);
	int x = getX(place);
	int y = getY(place);
	loc sample_loc = place;
	int c = 0x00;
	int transition_index = getTile(place);
	setX(sample_loc, x - 0x01);
	left = getTile(sample_loc);
	setY(sample_loc, y - 0x01);
	upper_left_tile = getTile(sample_loc);
	setX(sample_loc, x);
	upper_tile = getTile(sample_loc);
	setX(sample_loc, x + 0x01);
	upper_right_tile = getTile(sample_loc);
	setY(sample_loc, y);
	right = getTile(sample_loc);
	setY(sample_loc, y + 0x01);
	lower_right_tile = getTile(sample_loc);
	setX(sample_loc, x);
	lower = getTile(sample_loc);
	setX(sample_loc, x - 0x01);
	lower_left_tile = getTile(sample_loc);
	if (is_mountain_tile(current_tile)) {
		return();
	}
	if ((is_mountain_tile(upper_left_tile)) && (!is_mountain_tile(left)) && (!is_mountain_tile(upper_tile))) {
		transition_index = 0x07;
		c = 0x01;
	}
	if ((is_mountain_tile(upper_right_tile)) && (!is_mountain_tile(right)) && (!is_mountain_tile(upper_tile))) {
		transition_index = 0x08;
		c = 0x01;
	}
	if ((is_mountain_tile(lower_right_tile)) && (!is_mountain_tile(right)) && (!is_mountain_tile(lower))) {
		transition_index = 0x09;
		c = 0x01;
	}
	if ((is_mountain_tile(lower_left_tile)) && (!is_mountain_tile(left)) && (!is_mountain_tile(lower))) {
		transition_index = 0x0A;
		c = 0x01;
	}
	if ((is_mountain_tile(left)) && (!is_mountain_tile(right))) {
		transition_index = 0x03;
		c = 0x01;
	}
	if ((is_mountain_tile(right)) && (!is_mountain_tile(left))) {
		transition_index = 0x06;
		c = 0x01;
	}
	if ((is_mountain_tile(upper_tile)) && (!is_mountain_tile(lower))) {
		transition_index = 0x04;
		c = 0x01;
	}
	if ((is_mountain_tile(lower)) && (!is_mountain_tile(upper_tile))) {
		transition_index = 0x05;
		c = 0x01;
	}
	if ((is_mountain_tile(left)) && (is_mountain_tile(upper_tile))) {
		transition_index = 0x0D;
		c = 0x01;
	}
	if ((is_mountain_tile(left)) && (is_mountain_tile(lower))) {
		transition_index = 0x0C;
		c = 0x01;
	}
	if ((is_mountain_tile(right)) && (is_mountain_tile(upper_tile))) {
		transition_index = 0x0E;
		c = 0x01;
	}
	if ((is_mountain_tile(right)) && (is_mountain_tile(lower))) {
		transition_index = 0x0B;
		c = 0x01;
	}
	if (c) {
		setTile(place, transition_table[transition_index]);
	}
	return();
}

function void spawn_terrain_flora(loc place) {
	list s;
	string e;
	string coord_string;
	coord_string = "" + getX(place) + " " + getY(place) + " " + getZ(place);
	int x;
	if (random(0x00, 0x05) > 0x03) {
		switch(flora_type) {
		case 0x00
			s = "newtree", "underbrush", "newlog", "newrock";
			e = s[random(0x00, numInList(s) - 0x01)];
			escript(gm, e, coord_string);
			break;
		case 0x01
			if (random(0x00, 0x03)) {
				break;
			}
			s = 0x0D25, 0x0D26, 0x0D27, 0x0D28, 0x0D2A, 0x0D2C, 0x0D2E, 0x0D25, 0x0D26, 0x0D27, 0x0D28, 0x0D2A, 0x0D2C, 0x0D2E, 0x0D25, 0x0D26, 0x0D27, 0x0D28, 0x0D2A, 0x0D2C, 0x1363, 0x1364, 0x1365, 0x1366, 0x1367, 0x1368, 0x1369, 0x136A, 0x136B, 0x136C, 0x136D, 0x0D2E, 0x0D32, 0x0D32, 0x0D32, 0x0C95, 0x0C96, 0x0D31, 0x0D30, 0x0D35, 0x0D37;
			x = s[random(0x00, numInList(s) - 0x01)];
			createStatic(place, x);
			if (random(0x00, 0x01)) {
				if (x == 0x0D28) {
					createStatic(place, 0x0D29);
				}
				if (x == 0x0D2A) {
					createStatic(place, 0x0D2B);
				}
				if (x == 0x0D2C) {
					createStatic(place, 0x0D2D);
				}
				if (x == 0x0D2E) {
					createStatic(place, 0x0D2F);
				}
				if (x == 0x0D35) {
					createStatic(place, 0x0D36);
				}
			}
			break;
		case 0x02
			s = "newjtree", "newjbrush", "newjbrush", "newjbrush", "newjlog", "newrock", "newjshroom";
			e = s[random(0x00, numInList(s) - 0x01)];
			escript(gm, e, coord_string);
			break;
		case 0x03
			if (random(0x00, 0x0A)) {
				break;
			}
			s = 0x0CAF, 0x0CB0, 0x0CB5, 0x0CB6, 0x0C85, 0x0D29, 0x0D2B, 0x0D2D, 0x0D2F, 0x0D15, 0x0D16, 0x0D17, 0x0D18, 0x0D19, 0x0D15, 0x0D16, 0x0D17, 0x0D18, 0x0D19, 0x0D14, 0x0D13, 0x0D12, 0x1773, 0x1774, 0x177B, 0x177C, 0x1777, 0x1778, 0x1363, 0x1364, 0x1365, 0x1366, 0x1367, 0x1368, 0x1369, 0x136A, 0x136B, 0x136C, 0x136D;
			x = s[random(0x00, numInList(s) - 0x01)];
			createStatic(place, x);
			break;
		case 0x04
			escript(gm, "newtree", coord_string);
			break;
		case 0x05
			s = 0x0D08, 0x0D06, 0x0DC2, 0x0D07, 0x0DC3, 0x0DC1, 0x0D0A, 0x0DBC, 0x0D09, 0x0DBD, 0x0D0B, 0x0DBE, 0x0D04, 0x0CB7, 0x0CB8, 0x0CB9, 0x0CBA, 0x0CBB, 0x0CBC, 0x0CBD, 0x0CB7, 0x0CB8, 0x0CB9, 0x0CBA, 0x0CBB, 0x0CBC, 0x0CBD, 0x0CB7, 0x0CB8, 0x0CB9, 0x0CBA, 0x0CBB, 0x0CBC, 0x0CBD, 0x0CC4, 0x0C94, 0x0C93, 0x0C98, 0x0C97, 0x0CA7;
			x = s[random(0x00, numInList(s) - 0x01)];
			createStatic(place, x);
			break;
		case 0x06
			s = 0x0D08, 0x0D06, 0x0DC2, 0x0D07, 0x0DC3, 0x0DC1, 0x0D0A, 0x0DBC, 0x0D09, 0x0DBD, 0x0D0B, 0x0DBE, 0x0D04, 0x0D05, 0x324E, 0x3250, 0x324D, 0x324C, 0x0CF8, 0x0CFB, 0x0CFE, 0x0D01;
			x = s[random(0x00, numInList(s) - 0x01)];
			createStatic(place, x);
			loc adjacent_tile_location;
			if (x == 0x324E) {
				adjacent_tile_location = place;
				setY(place, (getY(place) - 0x01));
				createStatic(place, 0x324F);
			}
			if (x == 0x3250) {
				adjacent_tile_location = place;
				setX(place, (getX(place) - 0x01));
				createStatic(place, 0x324F);
			}
			break;
		case 0x07
			s = 0x1B7E, 0x1B7E, 0x1B7E, 0x1B7E, 0x1B7E, 0x0CD6, 0x0CD8, 0x0CD6, 0x0CD8, 0x0CD6, 0x0CD8, 0x0CD6, 0x0CD8, 0x0CD6, 0x0CD8, 0x0CD6, 0x0CD8, 0x0CD6, 0x0CD8, 0x0CD6, 0x0CD8, 0x0CD6, 0x0CD8, 0x0CD6, 0x0CD8, 0x0CD6, 0x0CD8, 0x0CD6, 0x0CD8, 0x0CD6, 0x0CD8, 0x0CD6, 0x0CD8, 0x0CD6, 0x0CD8, 0x0CD6, 0x0CD8, 0x0CD6, 0x0CD8, 0x0CD6, 0x0CD8, 0x0CD6, 0x0CD8, 0x0CD6, 0x0CD8, 0x0CD6, 0x0CD8, 0x0CD6, 0x0CD8;
			if (random(0x00, 0x07)) {
				x = s[random(0x00, numInList(s) - 0x01)];
				createStatic(place, x);
				if (x == 0x0CD6) {
					createStatic(place, 0x0CD7);
				}
				if (x == 0x0CD8) {
					createStatic(place, 0x0CD9);
				}
			} else {
				escript(gm, "newrock", coord_string);
			}
			break;
		case 0x08
			escript(gm, "underbrush", coord_string);
			break;
		case 0x09
			escript(gm, "newrock", coord_string);
			break;
		case 0x0A
			escript(gm, "newshroom", coord_string);
			break;
		default
			break;
		}
	}
	return();
}

function void randomize_location_elevation(loc place) {
	setElevation(place, elev_target + (random((0x00 - elev_fudge), elev_fudge)));
	return();
}

function void apply_terrain_raise(loc place) {
	int current_elevation = getZ(place);
	current_elevation = current_elevation + elev_target;
	setElevation(place, current_elevation);
	return();
}

function void apply_terrain_lower(loc place) {
	int current_elevation = getZ(place);
	current_elevation = current_elevation - elev_target;
	setElevation(place, current_elevation);
	return();
}

function void set_random_tile(loc place) {
	setTile(place, random_tiles[random(0x01, numInList(random_tiles) - 0x01)]);
	return();
}

function int is_terrain_flat_at_location(loc place) {
	int center_elevation;
	int south_elevation;
	int east_elevation;
	int southeast_elevation;
	center_elevation = getElevation(place);
	loc south_location = getX(place), getY(place) + 0x01, 0x00;
	south_elevation = getElevation(south_location);
	loc east_location = getX(place) + 0x01, getY(place), 0x00;
	east_elevation = getElevation(east_location);
	loc southeast_location = getX(place) + 0x01, getY(place) + 0x01, 0x00;
	southeast_elevation = getElevation(southeast_location);
	if (center_elevation != southeast_elevation) {
		return(0x00);
	}
	if (center_elevation != east_elevation) {
		return(0x00);
	}
	if (center_elevation != south_elevation) {
		return(0x00);
	}
	return(0x01);
}

function void shade_mountain_tile(loc place) {
	int center_elev;
	int south_elev;
	int east_elev;
	int southeast_elev;
	list t;
	t = 0x022C, 0x022D, 0x022E, 0x022F;
	center_elev = getElevation(place);
	loc south_loc = getX(place), getY(place) + 0x01, 0x00;
	south_elev = getElevation(south_loc);
	loc east_loc = getX(place) + 0x01, getY(place), 0x00;
	east_elev = getElevation(east_loc);
	loc southeast_loc = getX(place) + 0x01, getY(place) + 0x01, 0x00;
	southeast_elev = getElevation(southeast_loc);
	if (is_terrain_flat_at_location(place)) {
		t = 0x0230;
		setTile(place, t[random(0x00, numInList(t) - 0x01)]);
		return();
	}
	if ((center_elev > south_elev) && (southeast_elev == south_elev) && (center_elev > east_elev)) {
		t = 0x0229;
		setTile(place, t[random(0x00, numInList(t) - 0x01)]);
		return();
	}
	if ((south_elev > center_elev) && (south_elev > southeast_elev) && (east_elev > center_elev) && (east_elev > southeast_elev)) {
		t = 0x0227;
		setTile(place, t[random(0x00, numInList(t) - 0x01)]);
		return();
	}
	if (south_elev > east_elev) {
		t = 0x022B, 0x021F, 0x0220, 0x0221, 0x0222, 0x0223, 0x0224, 0x0225, 0x0226;
		setTile(place, t[random(0x00, numInList(t) - 0x01)]);
		return();
	}
	if (getTile(place) != 0x022B) {
		if (getTile(east_loc) == 0x022B) {
			t = 0x0220;
			setTile(place, t[random(0x00, numInList(t) - 0x01)]);
			return();
		}
	}
	setTile(place, t[random(0x00, numInList(t) - 0x01)]);
	return();
}

function void apply_water_embankment(loc place) {
	int upper_left_tile;
	int upper_tile;
	int upper_right_tile;
	int left;
	int right;
	int lower_left_tile;
	int lower;
	int lower_right_tile;
	int current_tile = getTile(place);
	int x = getX(place);
	int y = getY(place);
	loc sample_loc = place;
	int c = 0x00;
	loc elev_source_loc = place;
	int transition_index = getTile(place);
	setX(sample_loc, x - 0x01);
	left = getTile(sample_loc);
	setY(sample_loc, y - 0x01);
	upper_left_tile = getTile(sample_loc);
	setX(sample_loc, x);
	upper_tile = getTile(sample_loc);
	setX(sample_loc, x + 0x01);
	upper_right_tile = getTile(sample_loc);
	setY(sample_loc, y);
	right = getTile(sample_loc);
	setY(sample_loc, y + 0x01);
	lower_right_tile = getTile(sample_loc);
	setX(sample_loc, x);
	lower = getTile(sample_loc);
	setX(sample_loc, x - 0x01);
	lower_left_tile = getTile(sample_loc);
	if (is_water_tile(current_tile)) {
		return();
	}
	if ((is_water_tile(upper_left_tile)) && (!is_water_tile(left)) && (!is_water_tile(upper_tile))) {
		transition_index = 0x0D;
		c = 0x01;
		elev_source_loc = getX(place) - 0x01, getY(place) - 0x01, getZ(place);
	}
	if ((is_water_tile(upper_right_tile)) && (!is_water_tile(right)) && (!is_water_tile(upper_tile))) {
		transition_index = 0x0E;
		c = 0x01;
		elev_source_loc = getX(place) - 0x01, getY(place) + 0x01, getZ(place);
	}
	if ((is_water_tile(lower_right_tile)) && (!is_water_tile(right)) && (!is_water_tile(lower))) {
		transition_index = 0x0F;
		c = 0x01;
	}
	if ((is_water_tile(lower_left_tile)) && (!is_water_tile(left)) && (!is_water_tile(lower))) {
		transition_index = 0x10;
		c = 0x01;
	}
	if ((is_water_tile(left)) && (!is_water_tile(right))) {
		transition_index = random(0x01, 0x03);
		c = 0x01;
		elev_source_loc = getX(place) - 0x01, getY(place), getZ(place);
	}
	if ((is_water_tile(right)) && (!is_water_tile(left))) {
		transition_index = random(0x07, 0x09);
		c = 0x01;
	}
	if ((is_water_tile(upper_tile)) && (!is_water_tile(lower))) {
		transition_index = random(0x04, 0x06);
		c = 0x01;
		elev_source_loc = getX(place), getY(place) - 0x01, getZ(place);
	}
	if ((is_water_tile(lower)) && (!is_water_tile(upper_tile))) {
		transition_index = random(0x0A, 0x0C);
		c = 0x01;
	}
	if ((is_water_tile(left)) && (is_water_tile(upper_tile))) {
		transition_index = 0x0D + 0x06;
		c = 0x01;
	}
	if ((is_water_tile(left)) && (is_water_tile(lower))) {
		transition_index = 0x0C + 0x06;
		c = 0x01;
		elev_source_loc = getX(place) - 0x01, getY(place) + 0x01, getZ(place);
	}
	if ((is_water_tile(right)) && (is_water_tile(upper_tile))) {
		transition_index = 0x0E + 0x06;
		c = 0x01;
		elev_source_loc = getX(place) - 0x01, getY(place) - 0x01, getZ(place);
	}
	if ((is_water_tile(right)) && (is_water_tile(lower))) {
		transition_index = 0x0B + 0x06;
		c = 0x01;
	}
	if (c) {
		setTile(place, transition_table[transition_index]);
	}
	setElevation(place, getElevation(elev_source_loc));
	return();
}

function void restore_terrain_from_undo_history(int c, loc place) {
	return();
	int elevation_value = undo_history[c];
	int t = undo_history[c + 0x01];
	setElevation(place, elevation_value);
	setTile(place, t);
	return();
}

function void run_terrain_scan(int Q65M) {
	int start_x = getX(scan_start);
	int start_y = getY(scan_start);
	int end_x = getX(scan_end);
	int end_y = getY(scan_end);
	loc place;
	int y;
	int x;
	int elev;
	int c = 0x00;
	systemMessage(gm, "Starting terrain scan from " + scan_start + " to " + scan_end + ".");
	updatesOff();
	for (y = start_y; y < (end_y + 0x01); y++) {
		for (x = start_x; x < (end_x + 0x01); x++) {
			place = x, y, 0x00;
			elev = getElevation(place);
			place = x, y, elev;
			if (!is_location_excluded_from_scan(place)) {
				switch(mode) {
				case 0x01
					set_random_tile(place);
					break;
				case 0x02
					randomize_location_elevation(place);
					break;
				case 0x03
					apply_mountain_transition(place);
					break;
				case 0x04
					spawn_terrain_flora(place);
					break;
				case 0x05
					shade_mountain_tile(place);
					break;
				case 0x06
					apply_water_embankment(place);
					break;
				case 0x07
					break;
				case 0x08
					apply_terrain_raise(place);
					break;
				case 0x09
					apply_terrain_lower(place);
					break;
				default
					break;
				}
			}
		}
	}
	if (mode == 0x06) {
		copyList(tile_filter, water_tiles);
	}
	systemMessage(gm, "Terrain scan complete.");
	updatesOn();
	return();
}

trigger use {
	if (!isEditing(user)) {
		return(0x01);
	}
	show_building_tools_menu(user);
	return(0x00);
}

function void show_building_tools_menu(obj user) {
	list options;
	gm = user;
	string x = tile_filter[0x00];
	appendToList(options, 0x00);
	appendToList(options, "Set the elevation filter. Terrain scans currently affect only elevations between " + elev_min + " and " + elev_max + ".");
	appendToList(options, 0x01);
	appendToList(options, "Set the terrain tile filter. Currently set to " + x + ".");
	appendToList(options, 0x02);
	appendToList(options, "Change area of operation. Currently set to " + scan_start + " to " + scan_end + ".");
	appendToList(options, 0x03);
	appendToList(options, "Transition terrain.");
	appendToList(options, 0x04);
	appendToList(options, "Shade mountains (Defaults to mountain tiles unless overridden by the terrain tile filter).");
	appendToList(options, 0x05);
	appendToList(options, "Auto-embankments.");
	appendToList(options, 0x06);
	appendToList(options, "Place static items.");
	appendToList(options, 0x07);
	appendToList(options, "Change elevations.");
	appendToList(options, 0x08);
	appendToList(options, "Terrain fill.");
	appendToList(options, 0x09);
	appendToList(options, "Raise terrain.");
	appendToList(options, 0x0A);
	appendToList(options, "Lower terrain.");
	if (numInList(undo_history) > 0x00) {
		appendToList(options, 0x0B);
		appendToList(options, "Undo last operation.");
	}
	selectType(gm, this, 0x00, "Building tools menu.", options);
	return();
}

trigger typeselected(0x00) {
	if (listindex == 0x00) {
		return(0x00);
	}
	switch(objtype) {
	case 0x00
		request_elevation_filter_minimum();
		break;
	case 0x01
		show_terrain_type_selector();
		break;
	case 0x02
		request_terrain_scan_area();
		break;
	case 0x03
		show_transition_type_menu();
		break;
	case 0x04
		run_shade_mountains();
		break;
	case 0x05
		show_embankment_type_selector();
		break;
	case 0x06
		show_terrain_type_menu();
		break;
	case 0x07
		prompt_elevation_and_randomization();
		break;
	case 0x08
		show_random_tile_type_selector();
		break;
	case 0x09
		prompt_terrain_raise_amount();
		break;
	case 0x0A
		prompt_terrain_lower_amount();
		break;
	case 0x0B
		run_undo_terrain();
		break;
	default
		break;
	}
	return(0x00);
}

function void prompt_terrain_raise_amount() {
	systemMessage(gm, "Enter the amount by which to move terrain up.");
	textEntry(this, gm, 0x04, 0x00, "");
	return();
}

trigger textentry(0x04) {
	if (button == 0x00) {
		show_building_tools_menu(gm);
		return(0x00);
	}
	elev_target = text;
	run_terrain_scan(0x08);
	return(0x01);
}

function void prompt_terrain_lower_amount() {
	systemMessage(gm, "Enter the amount by which to move terrain lower.");
	textEntry(this, gm, 0x05, 0x00, "");
	return();
}

trigger textentry(0x05) {
	if (button == 0x00) {
		show_building_tools_menu(gm);
		return(0x00);
	}
	elev_target = text;
	run_terrain_scan(0x09);
	return(0x01);
}

function void request_elevation_filter_minimum() {
	systemMessage(gm, "Enter the low end of the elevation filter:");
	textEntry(this, gm, 0x00, 0x00, "");
	return();
}

trigger textentry(0x00) {
	if (button == 0x00) {
		show_building_tools_menu(gm);
		return(0x00);
	}
	elev_min = text;
	systemMessage(gm, "Enter the high end of the elevation filter:");
	textEntry(this, gm, 0x01, 0x00, "");
	return(0x00);
}

trigger textentry(0x01) {
	if (button == 0x00) {
		show_building_tools_menu(gm);
		return(0x00);
	}
	elev_max = text;
	show_building_tools_menu(gm);
	return(0x00);
}

function void show_terrain_type_selector() {
	list options;
	string n;
	for (int i = 0x00; i < numInList(terrains); i++) {
		appendToList(options, i);
		n = oprlist(terrains[i], 0x00);
		appendToList(options, n);
	}
	appendToList(options, numInList(options));
	appendToList(options, "None.");
	selectType(gm, this, 0x01, "Terrain types.", options);
	return();
}

trigger typeselected(0x01) {
	if (listindex == 0x00) {
		systemMessage(gm, "Setting of terrain type cancelled.");
		show_building_tools_menu(gm);
		return(0x00);
	}
	if (objtype > (numInList(terrains) - 0x01)) {
		tile_filter = "None";
	} else {
		copyList(tile_filter, terrains[objtype]);
	}
	show_building_tools_menu(gm);
	return(0x00);
}

function void request_terrain_scan_area() {
	systemMessage(gm, "Enter the area of operation for the terrain scan, in (x, y) (x, y) format:");
	textEntry(this, gm, 0x02, 0x00, "");
	return();
}

trigger textentry(0x02) {
	if (button == 0x00) {
		systemMessage(gm, "Setting of operations area cancelled.");
		show_building_tools_menu(gm);
		return(0x00);
	}
	list t;
	split(t, text);
	if (numInList(t) != 0x04) {
		systemMessage(gm, "Format for operations area incorrect.");
		request_terrain_scan_area();
		return(0x00);
	}
	string Q69G = t[0x00];
	string Q69P = t[0x01];
	string Q69I = t[0x02];
	string Q69R = t[0x03];
	int Q69N;
	int Q69O;
	int Q69Y;
	int Q69Z;
	Q69N = Q69G;
	Q69O = Q69I;
	Q69Y = Q69P;
	Q69Z = Q69R;
	scan_start = Q69N, Q69Y, 0x00;
	scan_end = Q69O, Q69Z, 0x00;
	show_building_tools_menu(gm);
	return(0x00);
}

function void show_transition_type_menu() {
	list options;
	string n;
	for (int i = 0x00; i < numInList(transitions); i++) {
		appendToList(options, i);
		n = oprlist(transitions[i], 0x00);
		appendToList(options, n);
	}
	appendToList(options, numInList(options));
	appendToList(options, "None.");
	selectType(gm, this, 0x02, "Transition types.", options);
	return();
}

trigger typeselected(0x02) {
	if (listindex == 0x00) {
		systemMessage(gm, "Setting of transition type cancelled.");
		show_building_tools_menu(gm);
		return(0x00);
	}
	if (objtype > (numInList(transitions) - 0x01)) {
		transition_table = "None";
	} else {
		copyList(transition_table, transitions[objtype]);
		copyList(mountain_tiles, transition_table[0x01]);
		copyList(water_tiles, transition_table[0x02]);
	}
	run_terrain_scan(0x03);
	return(0x00);
}

function void run_shade_mountains() {
	run_terrain_scan(0x05);
	return();
}

function void show_embankment_type_selector() {
	list embankment_options;
	string n;
	for (int i = 0x00; i < numInList(embankments); i++) {
		appendToList(embankment_options, i);
		n = oprlist(embankments[i], 0x00);
		appendToList(embankment_options, n);
	}
	appendToList(embankment_options, numInList(embankment_options));
	appendToList(embankment_options, "None.");
	selectType(gm, this, 0x05, "Embankment types.", embankment_options);
	return();
}

trigger typeselected(0x05) {
	if (listindex == 0x00) {
		systemMessage(gm, "Setting of embankment type cancelled.");
		show_building_tools_menu(gm);
		return(0x00);
	}
	if (objtype > (numInList(embankments) - 0x01)) {
		transition_table = "None";
	} else {
		copyList(transition_table, embankments[objtype]);
		copyList(water_tiles, tile_filter);
		tile_filter = "None";
	}
	run_terrain_scan(0x06);
	return(0x00);
}

function void show_terrain_type_menu() {
	list options;
	appendToList(options, 0x00);
	appendToList(options, "Full forest");
	appendToList(options, 0x01);
	appendToList(options, "Desert flora and rocks");
	appendToList(options, 0x02);
	appendToList(options, "Jungle");
	appendToList(options, 0x03);
	appendToList(options, "Grassland flora");
	appendToList(options, 0x04);
	appendToList(options, "Trees only");
	appendToList(options, 0x05);
	appendToList(options, "Swamp flora (run on muck only)");
	appendToList(options, 0x06);
	appendToList(options, "Swamp trees (run on swamp water only)");
	appendToList(options, 0x07);
	appendToList(options, "Arctic forest");
	appendToList(options, 0x08);
	appendToList(options, "Underbrush");
	appendToList(options, 0x09);
	appendToList(options, "Rocks");
	appendToList(options, 0x0A);
	appendToList(options, "Mushrooms");
	selectType(gm, this, 0x04, "Terrain types.", options);
	return();
}

trigger typeselected(0x04) {
	if (listindex == 0x00) {
		systemMessage(gm, "Terrain fill cancelled.");
		show_building_tools_menu(gm);
		return(0x00);
	}
	flora_type = objtype;
	run_terrain_scan(0x04);
	return(0x00);
}

function void run_undo_terrain() {
	run_terrain_scan(0x07);
	return();
}

function void prompt_elevation_and_randomization() {
	systemMessage(gm, "Enter the target elevation, then a +/- fudge factor for randomization, in the format (a, b):");
	textEntry(this, gm, 0x03, 0x00, "");
	return();
}

trigger textentry(0x03) {
	if (button == 0x00) {
		systemMessage(gm, "Elevation changes cancelled.");
		show_building_tools_menu(gm);
		return(0x00);
	}
	list t;
	split(t, text);
	if (numInList(t) != 0x02) {
		systemMessage(gm, "Format for elevations change incorrect.");
		prompt_elevation_and_randomization();
		return(0x00);
	}
	string Q69G = t[0x00];
	string Q69P = t[0x01];
	elev_target = Q69G;
	elev_fudge = Q69P;
	run_terrain_scan(0x02);
	show_building_tools_menu(gm);
	return(0x00);
}

function void show_random_tile_type_selector() {
	list options;
	string n;
	for (int i = 0x00; i < numInList(terrains); i++) {
		appendToList(options, i);
		n = oprlist(terrains[i], 0x00);
		appendToList(options, n);
	}
	appendToList(options, numInList(options));
	appendToList(options, "None.");
	selectType(gm, this, 0x03, "Terrain types.", options);
	return();
}

trigger typeselected(0x03) {
	if (listindex == 0x00) {
		systemMessage(gm, "Terrain fill cancelled.");
		show_building_tools_menu(gm);
		return(0x00);
	}
	if (objtype > (numInList(terrains) - 0x01)) {
		systemMessage(gm, "Terrain fill cancelled.");
		show_building_tools_menu(gm);
		return(0x00);
	} else {
		copyList(random_tiles, terrains[objtype]);
		run_terrain_scan(0x01);
	}
	show_building_tools_menu(gm);
	return(0x00);
}
