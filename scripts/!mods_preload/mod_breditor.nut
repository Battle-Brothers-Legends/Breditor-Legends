::Breditor <- {
	ID = "mod_breditor_legends",
	Name = "Breditor (Legends)",
	Version = "20.0.10"
};

::Breditor.HooksMod <- ::Hooks.register(::Breditor.ID, ::Breditor.Version, ::Breditor.Name);
::Breditor.HooksMod.require("vanilla >= 1.5.2-3", "mod_msu >= 1.9.0", "mod_legends >= 20.0.0");

// registered as normal JS rather than late JS, so add-ons that patch the screen load after it
::Hooks.registerJS("ui/mods/world_breditor_screen.js");
::Hooks.registerCSS("ui/mods/world_breditor_screen.css");

::Breditor.HooksMod.queue(">mod_msu", ">mod_legends", function() {
	::Breditor.Mod <- ::MSU.Class.Mod(::Breditor.ID, ::Breditor.Version, ::Breditor.Name);
	::Breditor.Mod.Registry.addModSource(::MSU.System.Registry.ModSourceDomain.GitHub, "https://github.com/Battle-Brothers-Legends/Breditor-Legends");
	::Breditor.Mod.Registry.setUpdateSource(::MSU.System.Registry.ModSourceDomain.GitHub);

	
	::mods_hookNewObjectOnce("states/world_state", function(o) {
	  local ws_init_ui = o.onInitUI;
	  o.onInitUI = function()
	  {
		ws_init_ui();
		this.m.WorldBreditorScreen <- this.new("scripts/ui/screens/world/world_breditor_screen");
		this.m.WorldBreditorScreen.setOnClosePressedListener(this.town_screen_main_dialog_module_onLeaveButtonClicked.bindenv(this));
		this.initLoadingScreenHandler();
	  }
	});
	
	::mods_hookNewObjectOnce("states/world_state", function(o) {
	  local ws_destroy_ui = o.onDestroyUI;
	  o.onDestroyUI = function()
	  {
		ws_destroy_ui();
		this.m.WorldBreditorScreen.destroy();
		this.m.WorldBreditorScreen = null;
	  }
	});
	
	::mods_hookNewObjectOnce("ui/screens/tooltip/tooltip_events", function(o) {
	  local queryTooltipData = o.general_queryUIElementTooltipData;
	  o.general_queryUIElementTooltipData = function(entityId, elementId, elementOwner)
	  {
		local tooltip = queryTooltipData(entityId, elementId, elementOwner);
		if(tooltip != null) return tooltip;
		if(elementId == "breditor-talent-tooltip")
		{
		  return [
			{
			  id = 1,
			  type = "title",
			  text = "Talent"
			},
			{
			  id = 2,
			  type = "description",
			  text = "Click to loop through talent levels. 0-1-2-3-0-1-2-3-..."
			},
		  ];
		}
/* 		else if(elementId == "breditor-stats-tooltip")
		{
		  return [
			{
			  id = 1,
			  type = "title",
			  text = "Attributes"
			},
 			{
			  id = 2,
			  type = "description",
			  text = "Current value of the respective attribute (without any bonuses from traits or equipment) // maximum possible starting value of the respective attribute for a character of this particular background."
			}, 
		  ];
		} */
		else if(elementId == "breditor-xp-tooltip")
		{
		  return [
			{
			  id = 1,
			  type = "title",
			  text = "+1 Level"
			},
 			{
			  id = 2,
			  type = "description",
			  text = "Gives the current bro the amount of XP it takes to reach the next level."
			}, 
		  ];
		}
		else if(elementId == "breditor-pp-tooltip")
		{
		  return [
			{
			  id = 1,
			  type = "title",
			  text = "Perk points"
			},
 			{
			  id = 2,
			  type = "description",
			  text = "This is your perk points."
			}, 
		  ];
		}
		else if(elementId == "breditor-op-tooltip")
		{
		  return [
			{
			  id = 1,
			  type = "title",
			  text = "OP"
			},
 			{
			  id = 2,
			  type = "description",
			  text = "Click to drink Oblivion Potion."
			}, 
		  ];
		}
		else if(elementId == "breditor-biography-tooltip")
		{
		  return [
			{
			  id = 1,
			  type = "title",
			  text = "Biography"
			},
			{
			  id = 2,
			  type = "description",
			  text = "Click to edit the background description of the selected character. %name%, %fullname% and %title% are replaced with the character's own."
			},
		  ];
		}
		else if(elementId == "breditor-yf-tooltip")
		{
		  return [
			{
			  id = 1,
			  type = "title",
			  text = "Youth Fountain"
			},
 			{
			  id = 2,
			  type = "description",
			  text = "Click to drink water from the Fountain of Youth. It will heal your injuries and improve your mood."
			}, 
		  ];
		}
		else if(elementId == "breditor-bg-tooltip")
		{
		  return [
			{
			  id = 1,
			  type = "title",
			  text = "Backgrounds"
			},
 			{
			  id = 2,
			  type = "description",
			  text = "Switches the trait panel to background mode that will allow you to change the background. Can be switched back too.\n[b][color=" + this.Const.UI.Color.NegativeValue + "]Warning! Backgrounds in Legends are a lot more complex than in Vanilla. Do not change them unless absolutely necessary.[/color][/b]\nChanging the background will merge the old perk tree with the new perk tree. So be careful with that or your perk screen will quickly become too cluttered with some perks ending up off the screen and as such non-selectable.[b][color=" + this.Const.UI.Color.NegativeValue + "]\n2nd warning! Do not ever attempt to change a background of an unarmed bro, it will break the game (Legends bug), your bro must have a weapon. And do not touch the donkeys.[/color][/b]\n3rd warning! If you play with dynamic perks disabled, only change the background after saving and loading, not right off the bat after starting a new campaign."
			}, 
		  ];
		}
		else if(elementId == "breditor-background-tooltip")
		{
		  local bgtemp = this.new(elementOwner);
		  return [
			{
			  id = 1,
			  type = "title",
			  text = bgtemp.m.Name,
			},
 			{
			  id = 2,
			  type = "description",
			  text = bgtemp.m.BackgroundDescription,
			}, 
		  ];
		}
		else if(elementId == "breditor-nicategory-tooltip")
		{
		  return [
			{
			  id = 1,
			  type = "title",
			  text = "Category of Named Items"
			},
 			{
			  id = 2,
			  type = "description",
			  text = "Choose the category of named items."
			}, 
		  ];
		}
		else if(elementId == "breditor-niupdateimage-tooltip")
		{
		  return [
			{
			  id = 1,
			  type = "title",
			  text = "Reroll"
			},
 			{
			  id = 2,
			  type = "description",
			  text = "Rerolls the item (can be used as first step to find preferred appearance)."
			}, 
		  ];
		}
		else if(elementId == "breditor-nifinalize-tooltip")
		{
		  return [
			{
			  id = 1,
			  type = "title",
			  text = "Add"
			},
 			{
			  id = 2,
			  type = "description",
			  text = "Adds the current item to your inventory."
			}, 
		  ];
		}
		else if(elementId == "breditor-partystrength-tooltip")
		{
		  return [
			{
			  id = 1,
			  type = "title",
			  text = "Party Strength"
			},
 			{
			  id = 2,
			  type = "description",
			  text = "Calculates your:\n- Party Strength\n- Contract Difficulty Multiplier\n- Enemy Party Difficulty Multiplier"
			}, 
		  ];
		}
		else if(elementId == "breditor-mirrorbattle-tooltip")
		{
		  return [
			{
			  id = 1,
			  type = "title",
			  text = "Mirror Battle"
			},
 			{
			  id = 2,
			  type = "description",
			  text = "Fight a clone of your party!\n(Not intended for actual gameplay, just for testing/fun)"
			}, 
		  ];
		}
		else if(elementId == "breditor-haircolor-tooltip")
		{
		  return [
			{
			  id = 1,
			  type = "title",
			  text = "Hair Color"
			},
 			{
			  id = 2,
			  type = "description",
			  text = "Unrelated to Export-Import feature. If you paste (CTRL+V) or type a 6-character color code into the same input window as for export-import and then press this button, it will dye the hair of the current bro respectively. \nHair color cannot be exported, imported or undone, it can only be replaced with another dye. Dye works as the second layer on top of the color you chose at barber\'s, so you can't dye black hair white (using white color ffffff = no dye at all)."
			}, 
		  ];
		}
		else if(elementId == "breditor-beardcolor-tooltip")
		{
		  return [
			{
			  id = 1,
			  type = "title",
			  text = "Beard Color"
			},
 			{
			  id = 2,
			  type = "description",
			  text = "Unrelated to Export-Import feature. If you paste (CTRL+V) or type a 6-character color code into the same input window as for export-import and then press this button, it will dye the beard of the current bro respectively. \nBeard color cannot be exported, imported or undone, it can only be replaced with another dye. Dye works as the second layer on top of the color you chose at barber\'s, so you can't dye black beard white (using white color ffffff = no dye at all)."
			}, 
		  ];
		}
		else if(elementId == "breditor-impexpstats-tooltip")
		{
		  return [
			{
			  id = 1,
			  type = "title",
			  text = "Export Main Stats"
			},
 			{
			  id = 2,
			  type = "description",
			  text = "Yes or No - defines if the export string contains info about the [b][color=" + this.Const.UI.Color.PositiveValue + "]main[/color][/b] stats of your current bro (in particular, export-import affects attributes, traits, perks, level, experience, appearance, talents). Click to change."
			}, 
		  ];
		}
		else if(elementId == "breditor-impexplifestats-tooltip")
		{
		  return [
			{
			  id = 1,
			  type = "title",
			  text = "Export Lifetime Statistics"
			},
 			{
			  id = 2,
			  type = "description",
			  text = "Yes or No - defines if the export string contains info about the lifetimes [b][color=" + this.Const.UI.Color.PositiveValue + "]statistics[/color][/b] of your bro - the amount of kills, the number of battles etc. Click to change."
			}, 
		  ];
		}
		else if(elementId == "breditor-impexpgear-tooltip")
		{
		  return [
			{
			  id = 1,
			  type = "title",
			  text = "Export Equipment"
			},
 			{
			  id = 2,
			  type = "description",
			  text = "Yes or No - defines if the export string contains info about the current [b][color=" + this.Const.UI.Color.PositiveValue + "]equipment[/color][/b] of your bro. It only saves standard characteristics of large categories of items, does not save exceptional properties of exceptional items. Click to change."
			}, 
		  ];
		}
		else if(elementId == "breditor-broexport-tooltip")
		{
		  return [
			{
			  id = 1,
			  type = "title",
			  text = "Export"
			},
 			{
			  id = 2,
			  type = "description",
			  text = "Press to generate a string with information about the current bro. Then click on the field with the string and press CTRL+A followed by CTRL+C to save it to clipboard."
			}, 
		  ];
		}
		else if(elementId == "breditor-broimport-tooltip")
		{
		  return [
			{
			  id = 1,
			  type = "title",
			  text = "Import"
			},
 			{
			  id = 2,
			  type = "description",
			  text = "Before using it, use CTRL+A followed by CTRL+V to paste a string with information about a bro into the respective field above (if it does not have a required string yet). [b][color=" + this.Const.UI.Color.NegativeValue + "]Make sure there are no other characters in that field, only the string as-is.[/color][/b]\nThen press this button and your currently selected bro will be replaced.\n[b][color=" + this.Const.UI.Color.NegativeValue + "]It is not recommended to export-import bros between different versions of the game, let alone between different modded versions.[/color][/b]"
			}, 
		  ];
		}
		else if(elementId == "breditor-pt-tooltip")
		{
		  return [
			{
			  id = 1,
			  type = "title",
			  text = "Perk Trees"
			},
 			{
			  id = 2,
			  type = "description",
			  text = "Loop through perk classes and groups (subclasses) until you find the one you need then click ADD to add this perk group to the current bro. Do not add too many perk groups or they will not fit your perk screen.\nIf you play with dynamic perks disabled, only change the perks after saving and loading, not right off the bat after starting a new campaign.\nYou can also click on perks individually to add or remove them."
			}, 
		  ];
		}
		else if(elementId == "breditor-addpt-tooltip")
		{
		  return [
			{
			  id = 1,
			  type = "title",
			  text = "Add Group"
			},
 			{
			  id = 2,
			  type = "description",
			  text = "Adds all perks from the current perk GROUP to your current bro."
			}, 
		  ];
		}
		else if(elementId == "breditor-delpt-tooltip")
		{
		  return [
			{
			  id = 1,
			  type = "title",
			  text = "Remove Class"
			},
 			{
			  id = 2,
			  type = "description",
			  text = "Removes all perks that belong to this CLASS (i.e. all weapon perks, all class perks, all magic perks) from your current bro."
			}, 
		  ];
		}
		else if(elementId == "breditor-delall-tooltip")
		{
		  return [
			{
			  id = 1,
			  type = "title",
			  text = "Delete Trees"
			},
 			{
			  id = 2,
			  type = "description",
			  text = "Removes ALL perks of every class from your current bro and gives back the perk points he spent on them. Use it to empty his perk tree before you add the perk groups of a different class."
			}, 
		  ];
		}
		else if(elementId == "breditor-profpoints-tooltip")
		{
		  return [
			{
			  id = 1,
			  type = "title",
			  text = "Profession points"
			},
 			{
			  id = 2,
			  type = "description",
			  text = "This is your profession points."
			}, 
		  ];
		}
		else if(elementId == "breditor-profxp-tooltip")
		{
		  return [
			{
			  id = 1,
			  type = "title",
			  text = "+1 Profession Level"
			},
 			{
			  id = 2,
			  type = "description",
			  text = "Gives the current bro the amount of profession experience it takes to gain a profession level, which grants a profession point."
			}, 
		  ];
		}
		else if(elementId == "breditor-traitmode-tooltip")
		{
		  return [
			{
			  id = 1,
			  type = "title",
			  text = "Traits"
			},
 			{
			  id = 2,
			  type = "description",
			  text = "Switches the panel below to trait mode, click a trait to add it to the current bro or to remove it."
			}, 
		  ];
		}
		else if(elementId == "breditor-prof-tooltip")
		{
		  return [
			{
			  id = 1,
			  type = "title",
			  text = "Professions"
			},
 			{
			  id = 2,
			  type = "description",
			  text = "Loop through the Legends profession branches (classes) and their tiers (groups), right click goes back. Click a profession below to teach it to the current bro, click it again to take it away."
			}, 
		  ];
		}
		else if(elementId == "breditor-addprof-tooltip")
		{
		  return [
			{
			  id = 1,
			  type = "title",
			  text = "Add Group"
			},
 			{
			  id = 2,
			  type = "description",
			  text = "Teaches all professions from the current TIER to your current bro."
			}, 
		  ];
		}
		else if(elementId == "breditor-delprof-tooltip")
		{
		  return [
			{
			  id = 1,
			  type = "title",
			  text = "Remove Class"
			},
 			{
			  id = 2,
			  type = "description",
			  text = "Takes all professions that belong to this BRANCH away from your current bro."
			}, 
		  ];
		}
		return null;
	  }
	});
	
	::mods_hookNewObjectOnce("states/world_state", function(o) {
	  local keyHandler = o.helper_handleContextualKeyInput;
	  o.helper_handleContextualKeyInput = function(key)
	  {
		// checked before the other handlers, some of them (World Editor) report every key as handled
		if(key.getState() == 0)
		{
		  if (key.getKey() == 34 && key.getModifier() == 1) //SHIFT + X
			if (!this.m.MenuStack.hasBacksteps() && !this.m.CharacterScreen.isVisible() && !this.m.WorldTownScreen.isVisible() && !this.m.EventScreen.isVisible() && !this.m.EventScreen.isAnimating())
			{
				this.setAutoPause(true);
				this.m.CustomZoom = this.World.getCamera().Zoom;
				this.World.getCamera().zoomTo(1.0, 4.0);
				this.Tooltip.hide();
				this.m.WorldScreen.hide();
				this.m.WorldBreditorScreen.show();
				this.Cursor.setCursor(this.Const.UI.Cursor.Hand);
				this.m.MenuStack.push(function ()
				{
					this.World.getCamera().zoomTo(this.m.CustomZoom, 4.0);
					this.m.WorldBreditorScreen.hide();
					this.m.WorldScreen.show();
					this.Cursor.setCursor(this.Const.UI.Cursor.Hand);
					this.setAutoPause(false);
				}, function ()
				{
					return !this.m.RelationsScreen.isAnimating();
				});
				return true;
			}
		}

		return keyHandler(key);
	  }
	});
	
	
	
	
});


