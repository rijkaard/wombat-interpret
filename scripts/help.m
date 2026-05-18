inherits globals;

function void notify_browser_starting(obj player) {
	systemMessageHued(crystal_obj, 0x35, "Please wait for your web browser to start...");
	return();
}

function void show_problem_description_prompt(obj player) {
	systemMessageHued(crystal_obj, 0x35, "Please enter a description of your problem:");
	return();
}

function void send_help_request(obj player) {
	systemMessageHued(crystal_obj, 0x35, "Your help request has been entered.");
	systemMessageHued(crystal_obj, 0x35, "The next available game master will respond as soon as possible.");
	return();
}

forward void close_help_menu(obj player, int cancelled);

forward void submit_help_request(obj player, int call_type, string category, string text);

forward void close_if_done_or_invalid(obj player, int num, int category);

forward void queue_help_request(obj player);

forward void open_gameplay_issues_menu(obj player);

forward void open_technical_billing_menu(obj player);

forward void open_gameplay_info_menu(obj player);

forward void open_tech_support_methods_menu(obj player);

forward void show_phone_support_info(obj player);

forward void show_email_support_info(obj player);

forward void show_billing_support_info(obj player);

forward void show_help_general(obj player);

forward void show_help_character(obj player);

forward void show_help_lost_items(obj player);

forward void show_help_item_usage(obj player);

forward void show_help_invisible_items(obj player);

forward void show_help_skill_loss(obj player);

function void close_help_menu(obj player, int cancelled) {
	if (was_cancelled) {
		systemMessageHued(crystal_obj, 0x35, "Help request aborted.");
	}
	detachScript(crystal_obj, "help");
	return();
}

function int check_gm_available(obj it) {
	if (!getGMCallStatus()) {
		systemMessageHued(this, 0x35, "We are sorry, but currently a GM is unavailable to answer your call.  Our in-game support hours are 2:00pm-12:00am CST, although we are monitoring the servers for problems during these off peak times.  Please try again during these times.");
		close_help_menu(this, 0x00);
		return(0x00);
	}
	return(0x01);
}

function void track_help_system_calls(obj player, int call_type) {
	if (call_type_id == 0x01) {
		int num = 0x00;
		if (hasObjVar(crystal_obj, "calls")) {
			num = getObjVar(crystal_obj, "calls");
		}
		num = num + 0x01;
		setObjVar(crystal_obj, "calls", num);
	}
	return();
}

function void submit_help_request(obj player, int call_type, string category, string text) {
	string message = category;
	concat(message, ": ");
	string loc_str;
	loc loc = getLocation(player);
	loc_str = "(";
	loc_str = loc_str + getX(loc);
	concat(loc_str, " ");
	loc_str = loc_str + getY(loc);
	concat(loc_str, " ");
	loc_str = loc_str + getZ(loc);
	concat(loc_str, ") ");
	concat(message, loc_str);
	concat(message, text);
	addHelpRequestToQueue(player, call_type, 0x00, message);
	track_help_system_calls(player, call_type);
	return();
}

function void close_if_done_or_invalid(obj player, int num, int category) {
	if ((num == 0x00) || (!isValid(player))) {
		close_help_menu(this, cancelled);
	}
	return();
}

function void queue_help_request(obj player) {
	callback(crystal_obj, 0x78, 0x70);
	return();
}

trigger callback(0x70) {
	close_help_menu(this, 0x01);
	return(0x00);
}

trigger creation {
	close_if_done_or_invalid(this, 0x01, 0x00);
	queue_help_request(this);
	open_gameplay_issues_menu(this);
	return(0x01);
}

function void open_gameplay_issues_menu(obj player) {
	list report_menu_options;
	appendToList(report_menu_options, 0x00);
	appendToList(report_menu_options, "CHARACTER IS PHYSICALLY STUCK:  This type of call can only be handled by a Game Master.  Game Master hours are 2:00pm to 12:00am CST.");
	appendToList(report_menu_options, 0x01);
	appendToList(report_menu_options, "ANOTHER PLAYER IS HARASSING ME:  Again, the only way for us to verify this kind of issue directly is for you to call a Game Master.  If the harassment occurs outside of Game Master hours, please send a message to our e-mail support.");
	appendToList(report_menu_options, 0x02);
	appendToList(report_menu_options, "CHARACTER CAN NOT CONTINUE: If your character is suffering from an error which is considered drastic and is preventing you from continuing within the game, please page a Game Master during the posted hours or write to our e-mail support.");
	appendToList(report_menu_options, 0x03);
	appendToList(report_menu_options, "CONTINUE:  If your choice was not listed here, select this option.");
	appendToList(report_menu_options, 0x04);
	appendToList(report_menu_options, "DONE");
	selectType(crystal_obj, crystal_obj, 0x64, "Please remember, Game Masters are only available to help with the following types of calls:  character cannot move, you are being harassed, or your character cannot continue.  Please choose the area in which you require assistance from below.", report_menu_options);
	return();
}

function void open_technical_billing_menu(obj player) {
	list report_menu_options;
	appendToList(report_menu_options, 0x00);
	appendToList(report_menu_options, "TECHNICAL SUPPORT:  Sound or video problems, client crashes, lag, latency, or other technical issues.  You may try to resolve these issues through our web page trouble-shooter, email, or you may speak to a technical support representative directly.");
	appendToList(report_menu_options, 0x01);
	appendToList(report_menu_options, "BILLING ISSUES:  If you cannot log into the game, if you believe your billing statement is in error, or just have general billing questions.");
	appendToList(report_menu_options, 0x02);
	appendToList(report_menu_options, "PREVIOUS:  If the option you need was not listed above.");
	appendToList(report_menu_options, 0x03);
	appendToList(report_menu_options, "CONTINUE: If the option you need was not listed above, nor on the previous menu.");
	appendToList(report_menu_options, 0x04);
	appendToList(report_menu_options, "DONE");
	selectType(crystal_obj, crystal_obj, 0x65, "Please select from the following options:", report_menu_options);
	return();
}

function void open_gameplay_info_menu(obj player) {
	list report_menu_options;
	appendToList(report_menu_options, 0x00);
	appendToList(report_menu_options, "GENERAL HINTS / GAMEPLAY QUESTIONS:  If you need a hint or just a push in the right direction, select this option.");
	appendToList(report_menu_options, 0x01);
	appendToList(report_menu_options, "REQUEST LATEST GAME INFORMATION:  We continuously update all new information regarding Ultima Online, plus any information about upcoming updates on our web page.");
	appendToList(report_menu_options, 0x02);
	appendToList(report_menu_options, "BUG SUBMISSION / LOST ITEMS:  You may submit any bugs which have adversely, or even beneficially, affected your character to our web page.");
	appendToList(report_menu_options, 0x03);
	appendToList(report_menu_options, "PREVIOUS:  If the option you need was not listed above.");
	appendToList(report_menu_options, 0x04);
	appendToList(report_menu_options, "DONE");
	selectType(crystal_obj, crystal_obj, 0x66, "Please select from the following options:", report_menu_options);
	return();
}

function void open_tech_support_methods_menu(obj player) {
	list report_menu_options;
	appendToList(report_menu_options, 0x00);
	appendToList(report_menu_options, "PHONE SUPPORT:  For information on phone support, choose this option.");
	appendToList(report_menu_options, 0x01);
	appendToList(report_menu_options, "E-MAIL SUPPORT:  For information on e-mail technical support, choose this option.");
	appendToList(report_menu_options, 0x02);
	appendToList(report_menu_options, "WEB SUPPORT:  Our web page has a full line of technical support issues currently known.  Please visit http://www.owo.com for the complete listing.  Select this option to automatically open your web browser to our support issues.");
	appendToList(report_menu_options, 0x03);
	appendToList(report_menu_options, "Select this option to return to the main page.");
	appendToList(report_menu_options, 0x04);
	appendToList(report_menu_options, "DONE");
	selectType(crystal_obj, crystal_obj, 0x67, "Technical support is considered to be sound/video problems, client crashes, lag, latency, or other technical issues.  If you have lost items or stats within the game, this is not a technical support issue, please return to the Main Menu.", report_menu_options);
	return();
}

function void show_phone_support_info(obj player) {
	list report_menu_options;
	appendToList(report_menu_options, 0x00);
	appendToList(report_menu_options, "Select this option to return to the main page.");
	appendToList(report_menu_options, 0x01);
	appendToList(report_menu_options, "Select this option to return to the previous menu.");
	appendToList(report_menu_options, 0x02);
	appendToList(report_menu_options, "DONE");
	selectType(crystal_obj, crystal_obj, 0x68, "Phone support can be reached at (512) 434-HELP.  Our technicians will be available to help you from 10:00am to 7:00pm CST.  We shut our phones down at 1:00pm to let your hard working technicians eat lunch.", report_menu_options);
	return();
}

function void show_email_support_info(obj player) {
	list report_menu_options;
	appendToList(report_menu_options, 0x00);
	appendToList(report_menu_options, "Select this option to return to the main page.");
	appendToList(report_menu_options, 0x01);
	appendToList(report_menu_options, "Select this option to return to the previous menu.");
	appendToList(report_menu_options, 0x02);
	appendToList(report_menu_options, "DONE");
	selectType(crystal_obj, crystal_obj, 0x69, "E-mail support can be reach by e-mailing:  support@owo.com.  Please give our representatives four working days when answering your e-mail request.", report_menu_options);
	return();
}

function void show_billing_support_info(obj player) {
	list report_menu_options;
	appendToList(report_menu_options, 0x00);
	appendToList(report_menu_options, "If you were not able to find the information you needed through the web page, you may also try to call (512) 434-HELP.  A representative will be available to help you from 10:00am to 7:00pm CST (M-F).  We do break from 1:00pm to 2:00pm for lunch.");
	appendToList(report_menu_options, 0x01);
	appendToList(report_menu_options, "Select this option to open your browser to the registration site.");
	appendToList(report_menu_options, 0x02);
	appendToList(report_menu_options, "Select this option to return to the main menu.");
	appendToList(report_menu_options, 0x03);
	appendToList(report_menu_options, "DONE");
	selectType(crystal_obj, crystal_obj, 0x6A, "Most billing inquiries are able to be answered through our billing web page.  To see the status of your account, you may either open your browser and go to:  http://ultima-registration.com , or you may select the option below to open your browser.", report_menu_options);
	return();
}

function void show_help_general(obj player) {
	list report_menu_options;
	appendToList(report_menu_options, 0x00);
	appendToList(report_menu_options, "If you were not able to find the information you needed through the web page, you may also write our e-mail support at:  support@owo.com");
	appendToList(report_menu_options, 0x01);
	appendToList(report_menu_options, "Would you like some information within the game?  Page a counselor.  Counselors are players, just like you, that have volunteered to avail their knowledge to other players.  There is no guarantee that a counselor will be in the game at this time as they are volunteer support.");
	appendToList(report_menu_options, 0x02);
	appendToList(report_menu_options, "Select this option to open your browser to the online guide.");
	appendToList(report_menu_options, 0x03);
	appendToList(report_menu_options, "Select this option to return to the main menu.");
	appendToList(report_menu_options, 0x04);
	appendToList(report_menu_options, "DONE");
	selectType(crystal_obj, crystal_obj, 0x6B, "Many of the gameplay questions that you may have are answered on our website.  To manually go to this address, you may open your browser to:  http://www.owo.com/guide/index.html", report_menu_options);
	return();
}

function void show_help_character(obj player) {
	list report_menu_options;
	appendToList(report_menu_options, 0x00);
	appendToList(report_menu_options, "ITEMS:  If you have lost an item, cannot use an item, have a problem with an item, or have general item questions.  Select this option.");
	appendToList(report_menu_options, 0x01);
	appendToList(report_menu_options, "SKILLS AND STATS:  Information about how to increase skills or stats, questions as to why they go up or down, or things that might influence stats or skills.  Select this option.");
	appendToList(report_menu_options, 0x02);
	appendToList(report_menu_options, "DONE");
	selectType(crystal_obj, crystal_obj, 0x6C, "Help for problems with your character.", report_menu_options);
	return();
}

function void show_help_lost_items(obj player) {
	list report_menu_options;
	appendToList(report_menu_options, 0x00);
	appendToList(report_menu_options, "SUBMIT:  Submit a bug report.");
	appendToList(report_menu_options, 0x01);
	appendToList(report_menu_options, "You see the item, but you cannot use it, equip it, or unequip it; even though it is on your person.");
	appendToList(report_menu_options, 0x02);
	appendToList(report_menu_options, "You cannot see the item, but others can see it, even though it is on your person.");
	appendToList(report_menu_options, 0x03);
	appendToList(report_menu_options, "DONE");
	selectType(crystal_obj, crystal_obj, 0x6D, "If you have lost items in the game, we are sorry.  Items can be lost to decay, theft, and rarely bugs.  We do not replace lost items within the game no matter how they were lost.  We encourage you to submit a bug report.", report_menu_options);
	return();
}

function void show_help_item_usage(obj player) {
	list report_menu_options;
	appendToList(report_menu_options, 0x00);
	appendToList(report_menu_options, "If you have tried both of these options, select this option to have a call entered into the Game Master queue, and someone will come to help you as soon as possible.");
	appendToList(report_menu_options, 0x01);
	appendToList(report_menu_options, "DONE");
	selectType(crystal_obj, crystal_obj, 0x6E, "Try the following suggestions if you can see the item but you cannot use it.  1) Try to log out of the game and back in.  This often fixes the problem.  2) Try to enter a dungeon and exit it.  This can also solve the problem.", report_menu_options);
	return();
}

function void show_help_invisible_items(obj player) {
	list report_menu_options;
	appendToList(report_menu_options, 0x00);
	appendToList(report_menu_options, "If you have tried both of these options, select this option to have a call entered into the Game Master queue, and someone will come to help you as soon as possible.");
	appendToList(report_menu_options, 0x01);
	appendToList(report_menu_options, "DONE");
	selectType(crystal_obj, crystal_obj, 0x6F, "Help with items that you cannot see, but others can see.  1) Try to log out of the game and back in.  This often fixes the problem.  2) Try to enter a dungeon and exit it.  This can also solve the problem.", report_menu_options);
	return();
}

function void show_help_skill_loss(obj player) {
	list report_menu_options;
	appendToList(report_menu_options, 0x00);
	appendToList(report_menu_options, "To visit the web site and see the skill documentation, select this option.");
	appendToList(report_menu_options, 0x01);
	appendToList(report_menu_options, "If your character is losing skill or attribute points quickly, say 10 points an hour, you may have a corrupted character.  Select this option to call a Game Master.");
	selectType(crystal_obj, crystal_obj, 0x70, "Ultima Online does have things which lower skills as well as raise them.  Skill atrophy occurs when a skill is used very little or when you have reached the pinnacle of the skills.  Sometimes a skill might be lowered so that another skill can raise.", report_menu_options);
	return();
}

trigger typeselected(0x64) {
	close_if_done_or_invalid(this, listindex, 0x01);
	queue_help_request(this);
	switch(objtype) {
	case 0x00
		if (check_gm_available(this)) {
			show_problem_description_prompt(this);
			textEntry(this, this, 0x01, 0x00, "");
		}
		break;
	case 0x01
		if (check_gm_available(this)) {
			show_problem_description_prompt(this);
			textEntry(this, this, 0x02, 0x00, "");
		}
		break;
	case 0x02
		show_help_character(this);
		break;
	case 0x03
		open_technical_billing_menu(this);
		break;
	case 0x04
		default
		close_help_menu(this, 0x01);
		break;
	}
	return(0x00);
}

trigger typeselected(0x65) {
	close_if_done_or_invalid(this, listindex, 0x01);
	queue_help_request(this);
	switch(objtype) {
	case 0x00
		open_tech_support_methods_menu(this);
		break;
	case 0x01
		show_billing_support_info(this);
		break;
	case 0x02
		open_gameplay_issues_menu(this);
		break;
	case 0x03
		open_gameplay_info_menu(this);
		break;
	case 0x04
		default
		close_help_menu(this, 0x01);
		break;
	}
	return(0x00);
}

trigger typeselected(0x66) {
	close_if_done_or_invalid(this, listindex, 0x01);
	queue_help_request(this);
	switch(objtype) {
	case 0x00
		show_help_general(this);
		break;
	case 0x01
		notify_browser_starting(this);
		webBrowse(this, "http://update.owo.com/");
		close_help_menu(this, 0x00);
		break;
	case 0x02
		notify_browser_starting(this);
		webBrowse(this, "http://www.owo.com/help/tech/bugs/bus_main.html");
		close_help_menu(this, 0x00);
		break;
	case 0x03
		open_technical_billing_menu(this);
		break;
	case 0x04
		default
		close_help_menu(this, 0x01);
		break;
	}
	return(0x00);
}

trigger typeselected(0x67) {
	close_if_done_or_invalid(this, listindex, 0x01);
	queue_help_request(this);
	switch(objtype) {
	case 0x00
		show_phone_support_info(this);
		break;
	case 0x01
		show_email_support_info(this);
		break;
	case 0x02
		notify_browser_starting(this);
		webBrowse(this, "http://www.owo.com/help/index.html");
		close_help_menu(this, 0x00);
		break;
	case 0x03
		open_gameplay_issues_menu(this);
		break;
	case 0x04
		default
		close_help_menu(this, 0x01);
		break;
	}
	return(0x00);
}

trigger typeselected(0x68) {
	close_if_done_or_invalid(this, listindex, 0x01);
	queue_help_request(this);
	switch(objtype) {
	case 0x00
		open_gameplay_issues_menu(this);
		break;
	case 0x01
		open_tech_support_methods_menu(this);
		break;
	case 0x02
		default
		close_help_menu(this, 0x01);
		break;
	}
	return(0x00);
}

trigger typeselected(0x69) {
	close_if_done_or_invalid(this, listindex, 0x01);
	queue_help_request(this);
	switch(objtype) {
	case 0x00
		open_gameplay_issues_menu(this);
		break;
	case 0x01
		open_tech_support_methods_menu(this);
		break;
	case 0x02
		default
		close_help_menu(this, 0x01);
		break;
	}
	return(0x00);
}

trigger typeselected(0x6A) {
	close_if_done_or_invalid(this, listindex, 0x01);
	queue_help_request(this);
	switch(objtype) {
	case 0x01
		notify_browser_starting(this);
		webBrowse(this, "http://ultima-registration.com");
		close_help_menu(this, 0x00);
		break;
	case 0x02
		open_gameplay_issues_menu(this);
		break;
	case 0x00
	case 0x04
		default
		close_help_menu(this, 0x01);
		break;
	}
	return(0x00);
}

trigger typeselected(0x6B) {
	close_if_done_or_invalid(this, listindex, 0x01);
	queue_help_request(this);
	switch(objtype) {
	case 0x00
		show_email_support_info(this);
		break;
	case 0x01
		show_problem_description_prompt(this);
		textEntry(this, this, 0x03, 0x00, "");
		break;
	case 0x02
		notify_browser_starting(this);
		webBrowse(this, "http://www.owo.com/guide/index.html");
		close_help_menu(this, 0x00);
		break;
	case 0x03
		open_gameplay_issues_menu(this);
		break;
	case 0x04
		default
		close_help_menu(this, 0x01);
		break;
	}
	return(0x00);
}

trigger typeselected(0x6C) {
	close_if_done_or_invalid(this, listindex, 0x01);
	queue_help_request(this);
	switch(objtype) {
	case 0x00
		show_help_lost_items(this);
		break;
	case 0x01
		show_help_skill_loss(this);
		break;
	case 0x02
		default
		close_help_menu(this, 0x01);
		break;
	}
	return(0x00);
}

trigger typeselected(0x6D) {
	close_if_done_or_invalid(this, listindex, 0x01);
	queue_help_request(this);
	switch(objtype) {
	case 0x00
		notify_browser_starting(this);
		webBrowse(this, "http://www.owo.com/help/tech/bugs/bus_main.html");
		close_help_menu(this, 0x00);
		break;
	case 0x01
		show_help_item_usage(this);
		break;
	case 0x02
		show_help_invisible_items(this);
		break;
	case 0x03
		default
		close_help_menu(this, 0x01);
		break;
	}
	return(0x00);
}

trigger typeselected(0x6E) {
	close_if_done_or_invalid(this, listindex, 0x01);
	queue_help_request(this);
	switch(objtype) {
	case 0x00
		if (check_gm_available(this)) {
			show_problem_description_prompt(this);
			textEntry(this, this, 0x04, 0x00, "");
		}
		break;
	case 0x01
		default
		close_help_menu(this, 0x01);
		break;
	}
	return(0x00);
}

trigger typeselected(0x6F) {
	close_if_done_or_invalid(this, listindex, 0x01);
	queue_help_request(this);
	switch(objtype) {
	case 0x00
		if (check_gm_available(this)) {
			show_problem_description_prompt(this);
			textEntry(this, this, 0x05, 0x00, "");
		}
		break;
	case 0x01
		default
		close_help_menu(this, 0x01);
		break;
	}
	return(0x00);
}

trigger typeselected(0x70) {
	close_if_done_or_invalid(this, listindex, 0x01);
	queue_help_request(this);
	switch(objtype) {
	case 0x00
		notify_browser_starting(this);
		webBrowse(this, "http://www.owo.com/guide/skills/main.html");
		close_help_menu(this, 0x00);
		break;
	case 0x01
		if (check_gm_available(this)) {
			show_problem_description_prompt(this);
			textEntry(this, this, 0x06, 0x00, "");
		}
		break;
	case 0x02
		default
		close_help_menu(this, 0x01);
		break;
	}
	return(0x00);
}

trigger textentry(0x01) {
	close_if_done_or_invalid(this, button, 0x01);
	send_help_request(this);
	submit_help_request(this, 0x01, "Stuck", text)close_help_menu(this, 0x00);
	return(0x00);
}

trigger textentry(0x02) {
	close_if_done_or_invalid(this, button, 0x01);
	send_help_request(this);
	submit_help_request(this, 0x01, "Harassment", text)close_help_menu(this, 0x00);
	return(0x00);
}

trigger textentry(0x03) {
	close_if_done_or_invalid(this, button, 0x01);
	send_help_request(this);
	submit_help_request(this, 0x00, "", text)close_help_menu(this, 0x00);
	return(0x00);
}

trigger textentry(0x04) {
	close_if_done_or_invalid(this, button, 0x01);
	send_help_request(this);
	submit_help_request(this, 0x01, "Unusable item", text)close_help_menu(this, 0x00);
	return(0x00);
}

trigger textentry(0x05) {
	close_if_done_or_invalid(this, button, 0x01);
	send_help_request(this);
	submit_help_request(this, 0x01, "Invisible item", text)close_help_menu(this, 0x00);
	return(0x00);
}

trigger textentry(0x06) {
	close_if_done_or_invalid(this, button, 0x01);
	send_help_request(this);
	submit_help_request(this, 0x01, "Stat/Skill Problem", text)close_help_menu(this, 0x00);
	return(0x00);
}
