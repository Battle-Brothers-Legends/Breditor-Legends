"use strict";

var WorldBreditorScreen = function(_parent)
{
	this.mSQHandle = null;
	this.mRoster = null;
	this.mTraits = null;
	this.mBackgrounds = null;
	this.mPTree = null;
	this.mPTreeNames = []; // the perk tree tabs in display order, sent with the data
	this.mNItems = null;
	this.mData = null; //data on current bro, not everyone
	this.mMode = null;
	
	// generic containers
	this.mContainer = null;
    this.mDialogContainer = null;
    this.mListContainer = null;
    this.mListScrollContainer = null;
    this.mDetailsPanel = {
        Container: null,
        CharacterName: null,
    };
    this.mNamedItemsPanel = {
        Container: null,
		Image: null,
        Rows: 	[
		[{Row: null},{TypeButton: null, TBValue: 0},{NINameInput: null, NIName: 0, NIVariant: 0},{NIFinButton: null},{BroExpImpInput: null, MainS: true, LifeStats: false, Gear: false},],
		[{Row: null},{TypeButton: null, TBValue: 0},{SWButton: null, SWBValue: 0},{SInput: null, SIValue: 0, SIName: 0},{FreeSpaceText: null},],
		]
    };
	
	this.mPerkButtons = [{Button: null, Counter: 0}, {Button: null, Counter: 0}, {Container: null,Image: null}, {Container: null,Image: null}, {Container: null,Image: null}, {Container: null,Image: null}, {Container: null,Image: null}, {Container: null,Image: null}, {Container: null,Image: null}];

	// the Legends profession branches, a class per root with its number of groups (tiers)
	this.mProfTree = [];
	this.mProfButtons = [{Button: null, Counter: 0}, {Button: null, Counter: 0}, {Container: null,Image: null}, {Container: null,Image: null}, {Container: null,Image: null}, {Container: null,Image: null}, {Container: null,Image: null}, {Container: null,Image: null}, {Container: null,Image: null}];

	// controls
	this.mStatsOptions =
	{
		Hitpoints:
		{
			SVal: null,
			DownButton: null,
			UpButton: null,
			TalentButton: null,
			IconPath: Path.GFX + Asset.ICON_HEALTH,
			TooltipId: TooltipIdentifier.CharacterStats.Hitpoints,
			//R: null,
		},
		Stamina:
		{
			SVal: null,
			DownButton: null,
			UpButton: null,
			TalentButton: null,
			IconPath: Path.GFX + Asset.ICON_FATIGUE,
			TooltipId: TooltipIdentifier.CharacterStats.Fatigue,
			//R: null,
		},
		Initiative:
		{
			SVal: null,
			DownButton: null,
			UpButton: null,
			TalentButton: null,
			IconPath: Path.GFX + Asset.ICON_INITIATIVE,
			TooltipId: TooltipIdentifier.CharacterStats.Initiative,
			//R: null,
		},
		Bravery:
		{
			SVal: null,
			DownButton: null,
			UpButton: null,
			TalentButton: null,
			IconPath: Path.GFX + Asset.ICON_BRAVERY,
			TooltipId: TooltipIdentifier.CharacterStats.Bravery,
			//R: null,
		},
		MeleeSkill:
		{
			SVal: null,
			DownButton: null,
			UpButton: null,
			TalentButton: null,
			IconPath: Path.GFX + Asset.ICON_MELEE_SKILL,
			TooltipId: TooltipIdentifier.CharacterStats.MeleeSkill,
			//R: null,
		},
		RangedSkill:
		{
			SVal: null,
			DownButton: null,
			UpButton: null,
			TalentButton: null,
			IconPath: Path.GFX + Asset.ICON_RANGE_SKILL,
			TooltipId: TooltipIdentifier.CharacterStats.RangeSkill,
			//R: null,
		},
		MeleeDefense:
		{
			SVal: null,
			DownButton: null,
			UpButton: null,
			TalentButton: null,
			IconPath: Path.GFX + Asset.ICON_MELEE_DEFENCE,
			TooltipId: TooltipIdentifier.CharacterStats.MeleeDefense,
			//R: null,
		},
		RangedDefense:
		{
			SVal: null,
			DownButton: null,
			UpButton: null,
			TalentButton: null,
			IconPath: Path.GFX + Asset.ICON_RANGE_DEFENCE,
			TooltipId: TooltipIdentifier.CharacterStats.RangeDefense,
			//R: null,
		},
		PerkPoints:
		{
			SVal: null,
			DownButton: null,
			UpButton: null,
			IconPath: Path.GFX + 'ui/icons/special.png',
			TooltipId: 'breditor-pp-tooltip',
			//R: null,
		},
		ProfessionPoints:
		{
			SVal: null,
			DownButton: null,
			UpButton: null,
			IconPath: Path.GFX + Asset.ICON_XP_RECEIVED,
			TooltipId: 'breditor-profpoints-tooltip',
			//R: null,
		},
		ActionPoints:
		{
			SVal: null,
			DownButton: null,
			UpButton: null,
			IconPath: Path.GFX + Asset.ICON_ACTION_POINTS,
			TooltipId: TooltipIdentifier.CharacterStats.ActionPoints,
			//R: null,
		},
		DailyWage:
		{
			SVal: null,
			DownButton: null,
			UpButton: null,
			IconPath: Path.GFX +  'ui/icons/breditor_dm.png',
			TooltipId: TooltipIdentifier.Assets.DailyMoney,
			//R: null,
		},
		DailyFood:
		{
			SVal: null,
			DownButton: null,
			UpButton: null,
			IconPath: Path.GFX + 'ui/icons/breditor_df.png',
			TooltipId: TooltipIdentifier.Assets.DailyFood,
			//R: null,
		},
	};
	
	// the slot grid for traits and backgrounds, one row beside each stats row
	this.mTraitRows = 15;
	this.mTraitGridRows = 12; // the last three rows hold the perk and profession buttons instead of slots
	this.mTraitsPerRow = 16;
	this.mTraitOptions = [];
	for (var r = 0; r < this.mTraitRows; r++)
	{
		var row = [{Row: null}];
		for (var c = 0; c < (r < this.mTraitGridRows ? this.mTraitsPerRow : 0); c++)
		{
			row.push({Container: null, Image: null});
		}
		this.mTraitOptions.push(row);
	}
	
    // buttons
    this.mLeaveButton = null;

    // generics
    this.mIsVisible = false;

    // selected entry
    this.mSelectedEntry = null;
};

WorldBreditorScreen.prototype.isConnected = function ()
{
    return this.mSQHandle !== null;
};

WorldBreditorScreen.prototype.onConnection = function (_handle)
{
	this.mSQHandle = _handle;
	this.register($('.root-screen'));
};

WorldBreditorScreen.prototype.onDisconnection = function ()
{
	this.mSQHandle = null;
	this.unregister();
};

WorldBreditorScreen.prototype.getModule = function (_name)
{
	switch(_name)
	{
        default: return null;
	}
};

WorldBreditorScreen.prototype.getModules = function ()
{
	return [];
};

WorldBreditorScreen.prototype.createDIV = function (_parentDiv)
{
    var self = this;
	this.mMode = 1;
	
	// create: containers (init hidden!)
     this.mContainer = $('<div class="world-breditor-screen display-none opacity-none"/>');
     _parentDiv.append(this.mContainer);
	 
    // create: containers (init hidden!)
    var dialogLayout = $('<div class="l-breditor-dialog-container"/>');
    this.mContainer.append(dialogLayout);
    this.mDialogContainer = dialogLayout.createDialog('Breditor', '', '', true, 'dialog-1280-768');
	this.mDialogContainer.css('background-image', 'url("coui://gfx/ui/skin/dialog_breditor.png")');
	//self.mContainer.css('background-image', 'url("coui://gfx/ui/screens/loading_screen_07.jpg")'); //none to revert to no style, looks even weirder with hide/show
	
	this.mNamedItemsPanel.Container = $('<div class="l-named-container"/>');
	this.mDialogContainer.append(this.mNamedItemsPanel.Container);
	this.mNamedItemsPanel.Rows[0][0].Row = $('<div class="named-row"/>');
	this.mNamedItemsPanel.Container.append(this.mNamedItemsPanel.Rows[0][0].Row);
	this.mNamedItemsPanel.Rows[1][0].Row = $('<div class="named-row"/>');
	this.mNamedItemsPanel.Container.append(this.mNamedItemsPanel.Rows[1][0].Row);
	
	var NIType = $('<div class="ni-type-button"/>');
    this.mNamedItemsPanel.Rows[0][0].Row.append(NIType);
    this.mNamedItemsPanel.Rows[0][1].TypeButton = NIType.createTextButton("NI Category", function()
	{
         if(self.mSelectedEntry !== null)
        {
            self.FirstNIButton(true);
        } 
    }, '', 1);
	this.mNamedItemsPanel.Rows[0][1].TypeButton.bindTooltip({ contentType: 'ui-element', elementId: 'breditor-nicategory-tooltip' });
	this.mNamedItemsPanel.Rows[0][1].TypeButton.mousedown(function (event)
	{
		if (event.which === 3)
		{self.FirstNIButton(false);} //return false;
	});
	
	var NITypeTwo = $('<div class="ni-type-button"/>');
	NITypeTwo.css('top', '-1px');
    this.mNamedItemsPanel.Rows[1][0].Row.append(NITypeTwo);
    this.mNamedItemsPanel.Rows[1][1].TypeButton = NITypeTwo.createTextButton("NI Type", function()
	{
         if(self.mSelectedEntry !== null)
        {
            self.SecondNIButton(true);
        } 
    }, '', 1);
	this.mNamedItemsPanel.Rows[1][1].TypeButton.mousedown(function (event)
	{
		if (event.which === 3)
		{self.SecondNIButton(false);} //return false;
	});
	//this.mNamedItemsPanel.Rows[1][1].TypeButton.bindTooltip({ contentType: 'ui-element', elementId: 'breditor-nitype-tooltip' }); //covers the image, annoying
	
	var NIImageContainer = $('<div class="ni-image"/>');
	this.mNamedItemsPanel.Container.append(NIImageContainer);
	this.mNamedItemsPanel.Image = $('<img/>');
	this.mNamedItemsPanel.Image.css('width', '5.6rem');
	this.mNamedItemsPanel.Image.css('height', '5.6rem');
	this.mNamedItemsPanel.Image.css('margin', '5px 5px 5px 5px');
	NIImageContainer.append(this.mNamedItemsPanel.Image);
	//don't bother with tooltips for item icon
	
	var NIUPDButtonCont = $('<div class="ni-upd-button"/>');
    this.mNamedItemsPanel.Rows[0][0].Row.append(NIUPDButtonCont);
    var NIUPDButton = NIUPDButtonCont.createTextButton("Reroll", function()
	{
         if(self.mSelectedEntry !== null)
        {
            self.RerollNIData();
        } 
    }, '', 2);
	NIUPDButton.bindTooltip({ contentType: 'ui-element', elementId: 'breditor-niupdateimage-tooltip' }); 
	
	var NIStatSwitchCont = $('<div class="ni-statswitch-button"/>');
    this.mNamedItemsPanel.Rows[1][0].Row.append(NIStatSwitchCont);
    this.mNamedItemsPanel.Rows[1][2].SWButton = NIStatSwitchCont.createTextButton("", function()
	{
         if(self.mSelectedEntry !== null)
        {
            self.NISwitchStats(true, null);
        } 
    }, '', 4);
	this.mNamedItemsPanel.Rows[1][2].SWButton.mousedown(function (event)
	{
		if (event.which === 3)
		{self.NISwitchStats(false, null);} //return false;
	});
	
	var SICont = $('<div class="ni-stats-input"/>');
	this.mNamedItemsPanel.Rows[1][0].Row.append(SICont);
	this.mNamedItemsPanel.Rows[1][3].SInput = SICont.createInput('', 0, 4, null, null, 'title-font-medium font-bold font-color-brother-name', function (_input)
	{
		self.ProcessNIStatEdited(_input);
	}, 3);
	
	var SINameCont = $('<div class="ni-name-input"/>');
	this.mNamedItemsPanel.Rows[0][0].Row.append(SINameCont);
	this.mNamedItemsPanel.Rows[0][2].NINameInput = SINameCont.createInput('', 0, 50, null, null, 'title-font-medium font-bold font-color-brother-name', function (_input)
	{
		self.ProcessNINameEdited(_input);
	}, 4);
	
	var NIFinCont = $('<div class="ni-finalize-button"/>');
    this.mNamedItemsPanel.Rows[0][0].Row.append(NIFinCont);
    this.mNamedItemsPanel.Rows[0][3].NIFinButton = NIFinCont.createTextButton("Add Item", function()
	{
         if(self.mSelectedEntry !== null)
        {
            self.NIAddItem();
        } 
    }, '', 2);
	this.mNamedItemsPanel.Rows[0][3].NIFinButton.findButtonText().css('margin-left', '0.1rem');
	this.mNamedItemsPanel.Rows[0][3].NIFinButton.bindTooltip({ contentType: 'ui-element', elementId: 'breditor-nifinalize-tooltip' }); 
	
	this.mNamedItemsPanel.Rows[1][4].FreeSpaceText = $('<div class="ni-invspacetext text-font-medium font-color-brother-name"/>');
	this.mNamedItemsPanel.Rows[1][0].Row.append(this.mNamedItemsPanel.Rows[1][4].FreeSpaceText);
	
	
	
	var StrButtonContainer = $('<div class="party-strength-button"/>');
	this.mNamedItemsPanel.Rows[0][0].Row.append(StrButtonContainer);
    var StrButton = StrButtonContainer.createTextButton("Party Strength", function(_button)
	{
		if(self.mSQHandle !== null)
        {
			SQ.call(self.mSQHandle, 'BreditorCalculateSTR', true, function(_result)
			{
				_button.changeButtonText(_result);
			}); 
        }
    }, '', 4);
	StrButton.bindTooltip({ contentType: 'ui-element', elementId: 'breditor-partystrength-tooltip' });
	
	var MirrorButtonContainer = $('<div class="party-strength-button"/>');
	this.mNamedItemsPanel.Rows[1][0].Row.append(MirrorButtonContainer);
    var MirrorButton = MirrorButtonContainer.createTextButton("Mirror Battle", function(_button)
	{
		if(self.mSQHandle !== null)
        {
			SQ.call(self.mSQHandle, 'MirrorBattle', true); 
        }
    }, '', 4);
	MirrorButton.bindTooltip({ contentType: 'ui-element', elementId: 'breditor-mirrorbattle-tooltip' });
	
	
	
	var BroExpInpCont = $('<div class="expimp-input"/>');
	this.mNamedItemsPanel.Rows[0][0].Row.append(BroExpInpCont);
	this.mNamedItemsPanel.Rows[0][4].BroExpImpInput = BroExpInpCont.createInput('', 0, 1000000, null, null, 'title-font-medium font-bold font-color-brother-name', null, 2, function (_input)
	{
/* 		if (_input.getInputText().length <= 6){_input.css('font-size', '15px');}
		else {_input.css('font-size', '1px');} */
		_input.css('font-size', '1px');
	});
	this.mNamedItemsPanel.Rows[0][4].BroExpImpInput.css('font-size', '1px');
	
	var IEMainStatsCont = $('<div class="impexpsettingbutton"/>');
    this.mNamedItemsPanel.Rows[0][0].Row.append(IEMainStatsCont);
    var IEMainStatsButton = IEMainStatsCont.createTextButton("M|Y", function(_button)
	{
        if (self.mNamedItemsPanel.Rows[0][4].MainS == true){self.mNamedItemsPanel.Rows[0][4].MainS = false; _button.changeButtonText("M|N")}
		else {self.mNamedItemsPanel.Rows[0][4].MainS = true; _button.changeButtonText("M|Y")}
		
    }, '', 8);
	IEMainStatsButton.bindTooltip({ contentType: 'ui-element', elementId: 'breditor-impexpstats-tooltip' });
	
	var IELifeStatsCont = $('<div class="impexpsettingbutton"/>');
    this.mNamedItemsPanel.Rows[0][0].Row.append(IELifeStatsCont);
    var IELifeStatsButton = IELifeStatsCont.createTextButton("S|N", function(_button)
	{
        if (self.mNamedItemsPanel.Rows[0][4].LifeStats == true){self.mNamedItemsPanel.Rows[0][4].LifeStats = false; _button.changeButtonText("S|N")}
		else {self.mNamedItemsPanel.Rows[0][4].LifeStats = true; _button.changeButtonText("S|Y")}
		
    }, '', 8);
	IELifeStatsButton.bindTooltip({ contentType: 'ui-element', elementId: 'breditor-impexplifestats-tooltip' });
	
	var IEGearCont = $('<div class="impexpsettingbutton"/>');
    this.mNamedItemsPanel.Rows[0][0].Row.append(IEGearCont);
    var IEGearButton = IEGearCont.createTextButton("E|N", function(_button)
	{
        if (self.mNamedItemsPanel.Rows[0][4].Gear == true){self.mNamedItemsPanel.Rows[0][4].Gear = false; _button.changeButtonText("E|N")}
		else {self.mNamedItemsPanel.Rows[0][4].Gear = true; _button.changeButtonText("E|Y")}
		
    }, '', 8);
	IEGearButton.bindTooltip({ contentType: 'ui-element', elementId: 'breditor-impexpgear-tooltip' });
	
	var ExpButtonCont = $('<div class="impexpbutton"/>');
    this.mNamedItemsPanel.Rows[0][0].Row.append(ExpButtonCont);
    var ExpButton = ExpButtonCont.createTextButton("Export", function()
	{
         if(self.mSelectedEntry !== null)
        {
            self.ExportBroData();
        } 
    }, '', 2);
	ExpButton.bindTooltip({ contentType: 'ui-element', elementId: 'breditor-broexport-tooltip' }); 
	
	var ImpButtonCont = $('<div class="impexpbutton"/>');
    this.mNamedItemsPanel.Rows[1][0].Row.append(ImpButtonCont);
    var ImpButton = ImpButtonCont.createTextButton("Import", function()
	{
         if(self.mSelectedEntry !== null)
        {
            self.ImportBroData();
        } 
    }, '', 2);
	ImpButton.bindTooltip({ contentType: 'ui-element', elementId: 'breditor-broimport-tooltip' }); 
	
	var HairColorCont = $('<div class="hairbeardcolor"/>');
    this.mNamedItemsPanel.Rows[0][0].Row.append(HairColorCont);
    var HairColorButton = HairColorCont.createTextButton("HC", function(_button)
	{
		if(self.mSelectedEntry !== null && self.mSQHandle !== null && self.mNamedItemsPanel.Rows[0][4].BroExpImpInput.getInputText().length == 6)
        {
			SQ.call(self.mSQHandle, 'DyeMyHair', {BroId: self.mData.ID, Color: self.mNamedItemsPanel.Rows[0][4].BroExpImpInput.getInputText(), Type: 'Hair'}, function(_result)
			{if (typeof(_result) == "string")
			{	self.mNamedItemsPanel.Rows[0][4].BroExpImpInput.css('font-size', '15px');
				self.mNamedItemsPanel.Rows[0][4].BroExpImpInput.setInputTextBP(_result);}
			else
			{self.mData.ImagePath = _result.ImagePath;
			self.mData.BroImage.attr('src', Path.PROCEDURAL + _result['ImagePath']);}	
			}); 
        }
    }, '', 8);
	HairColorButton.bindTooltip({ contentType: 'ui-element', elementId: 'breditor-haircolor-tooltip' });
	
	var BeardColorCont = $('<div class="hairbeardcolor"/>');
    this.mNamedItemsPanel.Rows[1][0].Row.append(BeardColorCont);
    var BeardColorButton = BeardColorCont.createTextButton("BC", function(_button)
	{
		if(self.mSelectedEntry !== null && self.mSQHandle !== null && self.mNamedItemsPanel.Rows[0][4].BroExpImpInput.getInputText().length == 6)
        {
			SQ.call(self.mSQHandle, 'DyeMyHair', {BroId: self.mData.ID, Color: self.mNamedItemsPanel.Rows[0][4].BroExpImpInput.getInputText(), Type: 'Beard'}, function(_result)
			{if (typeof(_result) == "string")
			{	self.mNamedItemsPanel.Rows[0][4].BroExpImpInput.css('font-size', '15px');
				self.mNamedItemsPanel.Rows[0][4].BroExpImpInput.setInputTextBP(_result);}
			else
			{self.mData.ImagePath = _result.ImagePath;
			self.mData.BroImage.attr('src', Path.PROCEDURAL + _result['ImagePath']);}	
			}); 
        }
    }, '', 8);
	BeardColorButton.bindTooltip({ contentType: 'ui-element', elementId: 'breditor-beardcolor-tooltip' });
	
    // create tabs
    var tabButtonsContainer = $('<div class="l-tab-container"/>');
    this.mDialogContainer.findDialogTabContainer().append(tabButtonsContainer);

    // create content
    var content = this.mDialogContainer.findDialogContentContainer();

    // left column
    var column = $('<div class="column is-left"/>');
    content.append(column);
    var listContainerLayout = $('<div class="l-list-container"/>');
    column.append(listContainerLayout);
    this.mListContainer = listContainerLayout.createList(1.77/*8.85*/);
    this.mListScrollContainer = this.mListContainer.findListScrollContainer();

    // right column
    column = $('<div class="column is-right"/>');
    content.append(column);

    // details container
    var detailsFrame = $('<div class="l-details-frame"/>');
    column.append(detailsFrame);
    this.mDetailsPanel.Container = $('<div class="details-container display-none"/>');
    detailsFrame.append(this.mDetailsPanel.Container);

    // details: character container
    var detailsRow = $('<div class="row is-character-container"/>');
    this.mDetailsPanel.Container.append(detailsRow);
    var detailsColumn = $('<div class="column is-character-background-container"/>');
    detailsRow.append(detailsColumn);

    // details: background
    var backgroundRow = $('<div class="row is-top"/>');
    detailsColumn.append(backgroundRow);

    this.mDetailsPanel.CharacterName = $('<div class="name title-font-normal font-bold font-color-brother-name"/>');
    backgroundRow.append(this.mDetailsPanel.CharacterName);

	// the two buttons that switch the slot grid between traits and backgrounds
	var TraitModeLayout = $('<div class="mode-button is-traits"/>');
	backgroundRow.append(TraitModeLayout);
	var TraitModeButton = TraitModeLayout.createTextButton("Trait", function()
	{
		if(self.mSelectedEntry !== null)
		{
			self.SetMode(1);
		}
	}, '', 2);
	TraitModeButton.bindTooltip({ contentType: 'ui-element', elementId: 'breditor-traitmode-tooltip' });

	var BGModeLayout = $('<div class="mode-button is-backgrounds"/>');
	backgroundRow.append(BGModeLayout);
	var BGModeButton = BGModeLayout.createTextButton("Background", function()
	{
		if(self.mSelectedEntry !== null)
		{
			self.SetMode(2);
		}
	}, '', 2);
	BGModeButton.bindTooltip({ contentType: 'ui-element', elementId: 'breditor-bg-tooltip' });

	// details: controls
	for (var r = 0; r < this.mTraitOptions.length; r++) 
	{
	  var rrow = this.mTraitOptions[r][0];
	  rrow.Row = $('<div class="stats-row"/>');
	  detailsColumn.append(rrow.Row);
	}
	this.createAttributesControlDIV(this.mStatsOptions, detailsColumn);
	
	for (var r = 0; r < this.mTraitOptions.length; r++) 
	{
		var rrow = this.mTraitOptions[r][0];
		for (var trid = 1; trid < this.mTraitOptions[r].length; trid++) 
		{
			var trait = this.mTraitOptions[r][trid];
			trait.Container = $('<div class="l-trait-container"/>');
			rrow.Row.append(trait.Container);
			
 			trait.Image = $('<img class="trait-image"/>');
			//trait.Image.attr('src', Path.GFX + Asset.ICON_HEALTH);
			trait.Container.append(trait.Image); 
		}
	}
	var xprow = this.mTraitOptions[8][0]; // perk points
	var XPButtonLayout = $('<div class="l-talent-button-container"/>');
    xprow.Row.append(XPButtonLayout);
    var XPButton = XPButtonLayout.createTextButton("XP", function()
	{
        if(self.mSelectedEntry !== null)
        {
            self.giveXP();
        }
    }, '', 8);
	XPButton.bindTooltip({ contentType: 'ui-element', elementId: 'breditor-xp-tooltip' });
	
	var pprow = this.mTraitOptions[9][0]; // profession points
	var PPButtonLayout = $('<div class="l-talent-button-container"/>');
    pprow.Row.append(PPButtonLayout);
    var PPButton = PPButtonLayout.createTextButton("PP", function()
	{
        if(self.mSelectedEntry !== null)
        {
            self.givePP();
        }
    }, '', 8);
	PPButton.bindTooltip({ contentType: 'ui-element', elementId: 'breditor-profxp-tooltip' });
	
	var oprow = this.mTraitOptions[10][0]; // action points
	var OPButtonLayout = $('<div class="l-talent-button-container"/>');
    oprow.Row.append(OPButtonLayout);
    var OPButton = OPButtonLayout.createTextButton("OP", function()
	{
        if(self.mSelectedEntry !== null)
        {
            self.giveOP();
        }
    }, '', 8);
	OPButton.bindTooltip({ contentType: 'ui-element', elementId: 'breditor-op-tooltip' });
	
	var yfrow = this.mTraitOptions[11][0]; // daily wage
	var YFButtonLayout = $('<div class="l-talent-button-container"/>');
    yfrow.Row.append(YFButtonLayout);
    var YFButton = YFButtonLayout.createTextButton("YF", function()
	{
        if(self.mSelectedEntry !== null)
        {
            self.giveYF();
        }
    }, '', 8);
	YFButton.bindTooltip({ contentType: 'ui-element', elementId: 'breditor-yf-tooltip' });
	
	var dtrow = this.mTraitOptions[12][0]; // daily food
	var DTButtonLayout = $('<div class="l-talent-button-container"/>');
    dtrow.Row.append(DTButtonLayout);
    var DTButton = DTButtonLayout.createTextButton("DT", function()
	{
        if(self.mSelectedEntry !== null)
        {
            self.RemoveAllPG();
        }
    }, '', 8);
	DTButton.bindTooltip({ contentType: 'ui-element', elementId: 'breditor-delall-tooltip' });
	
	var ptrow = this.mTraitOptions[12][0];
	var PTFirstButtonLO = $('<div class="pt-button is-perks"/>');
    ptrow.Row.append(PTFirstButtonLO);
    this.mPerkButtons[0].Button = PTFirstButtonLO.createTextButton("Perk Class", function()
	{
        if(self.mSelectedEntry !== null)
        {
            self.FirstPerkButton(true);
        }
    }, '', 1);
	this.mPerkButtons[0].Button.mousedown(function (event)
	{
		if (event.which === 3)
		{self.FirstPerkButton(false);} //return false;
	});
	this.mPerkButtons[0].Button.bindTooltip({ contentType: 'ui-element', elementId: 'breditor-pt-tooltip' });
	
	var DELTraitsBLayout = $('<div class="l-talent-button-container is-perks"/>');
    ptrow.Row.append(DELTraitsBLayout);
    var DELTGButton = DELTraitsBLayout.createTextButton("DEL", function()
	{
        if(self.mSelectedEntry !== null)
        {
            self.RemovePG();
        }
    }, '', 8);
	DELTGButton.bindTooltip({ contentType: 'ui-element', elementId: 'breditor-delpt-tooltip' });
	
	var ptcrow = this.mTraitOptions[13][0];
	var PTSecondButtonLO = $('<div class="pt-button is-perks"/>');
    ptcrow.Row.append(PTSecondButtonLO);
    this.mPerkButtons[1].Button = PTSecondButtonLO.createTextButton("Perk Group", function()
	{
        if(self.mSelectedEntry !== null)
        {
            self.SecondPerkButton(true);
        }
    }, '', 1);
	this.mPerkButtons[1].Button.mousedown(function (event)
	{
		if (event.which === 3)
		{self.SecondPerkButton(false);} //return false;
	});
	this.mPerkButtons[1].Button.bindTooltip({ contentType: 'ui-element', elementId: 'breditor-pt-tooltip' });
	
	var AddPerksBLayout = $('<div class="l-talent-button-container is-perks"/>');
    ptcrow.Row.append(AddPerksBLayout);
    var AddPGButton = AddPerksBLayout.createTextButton("ADD", function()
	{
        if(self.mSelectedEntry !== null)
        {
            self.AddPG();
        }
    }, '', 8);
	AddPGButton.bindTooltip({ contentType: 'ui-element', elementId: 'breditor-addpt-tooltip' });
	
	var perksupercont = $('<div class="perk-supercontainer is-perks"/>');
	this.mTraitOptions[14][0].Row.append(perksupercont);
		
	for (var p = 2; p < this.mPerkButtons.length; p++) 
	{
		var perk = this.mPerkButtons[p];
		perk.Container = $('<div class="l-perk-container"/>');
		perksupercont.append(perk.Container);
		
		perk.Image = $('<img class="perk-image"/>');
		//perk.Image.attr('src', Path.GFX + Asset.ICON_HEALTH); //ui/icons/talent_0.png'
		perk.Container.append(perk.Image); 
	}
	
	// the profession buttons, the same three rows as the perk ones and to their right
	var ProfFirstButtonLO = $('<div class="pt-button is-professions"/>');
	ptrow.Row.append(ProfFirstButtonLO);
	this.mProfButtons[0].Button = ProfFirstButtonLO.createTextButton("Profession Class", function()
	{
		if(self.mSelectedEntry !== null)
		{
			self.FirstProfButton(true);
		}
	}, '', 1);
	this.mProfButtons[0].Button.mousedown(function (event)
	{
		if (event.which === 3)
		{self.FirstProfButton(false);}
	});
	this.mProfButtons[0].Button.bindTooltip({ contentType: 'ui-element', elementId: 'breditor-prof-tooltip' });
	
	var DELProfBLayout = $('<div class="l-talent-button-container is-professions"/>');
	ptrow.Row.append(DELProfBLayout);
	var DELProfButton = DELProfBLayout.createTextButton("DEL", function()
	{
		if(self.mSelectedEntry !== null)
		{
			self.RemoveProfClass();
		}
	}, '', 8);
	DELProfButton.bindTooltip({ contentType: 'ui-element', elementId: 'breditor-delprof-tooltip' });
	
	var ProfSecondButtonLO = $('<div class="pt-button is-professions"/>');
	ptcrow.Row.append(ProfSecondButtonLO);
	this.mProfButtons[1].Button = ProfSecondButtonLO.createTextButton("Profession Group", function()
	{
		if(self.mSelectedEntry !== null)
		{
			self.SecondProfButton(true);
		}
	}, '', 1);
	this.mProfButtons[1].Button.mousedown(function (event)
	{
		if (event.which === 3)
		{self.SecondProfButton(false);}
	});
	this.mProfButtons[1].Button.bindTooltip({ contentType: 'ui-element', elementId: 'breditor-prof-tooltip' });
	
	var AddProfBLayout = $('<div class="l-talent-button-container is-professions"/>');
	ptcrow.Row.append(AddProfBLayout);
	var AddProfButton = AddProfBLayout.createTextButton("ADD", function()
	{
		if(self.mSelectedEntry !== null)
		{
			self.AddProfGroup();
		}
	}, '', 8);
	AddProfButton.bindTooltip({ contentType: 'ui-element', elementId: 'breditor-addprof-tooltip' });
	
	var profsupercont = $('<div class="perk-supercontainer is-professions"/>');
	this.mTraitOptions[14][0].Row.append(profsupercont);
	
	for (var p = 2; p < this.mProfButtons.length; p++) 
	{
		var profession = this.mProfButtons[p];
		profession.Container = $('<div class="l-perk-container"/>');
		profsupercont.append(profession.Container);
		
		profession.Image = $('<img class="perk-image"/>');
		profession.Container.append(profession.Image); 
	}
	
    // create footer button bar
    var footerButtonBar = $('<div class="l-button-bar"/>');
    this.mDialogContainer.findDialogFooterContainer().append(footerButtonBar);

    // create: buttons
    var layout = $('<div class="l-leave-button"/>');
    footerButtonBar.append(layout);
    this.mLeaveButton = layout.createTextButton("Close", function()
	{
        self.notifyBackendCloseButtonPressed();
    }, '', 1);

    var biographyLayout = $('<div class="l-biography-button"/>');
    this.mDialogContainer.findDialogFooterContainer().append(biographyLayout);
    this.mBiographyButton = biographyLayout.createTextButton("Biography", function()
	{
        if(self.mSelectedEntry !== null)
        {
            self.editBiography();
        }
    }, '', 1);
	this.mBiographyButton.bindTooltip({ contentType: 'ui-element', elementId: 'breditor-biography-tooltip' });
	this.mBiographyPopup = null;

    this.mIsVisible = false;
};

WorldBreditorScreen.prototype.destroyDIV = function ()
{
	this.mSelectedEntry = null;
	
    this.mDetailsPanel.CharacterName.empty();
    this.mDetailsPanel.CharacterName.remove();
    this.mDetailsPanel.CharacterName = null;

    this.mDetailsPanel.Container.empty();
    this.mDetailsPanel.Container.remove();
    this.mDetailsPanel.Container = null;

    this.mListScrollContainer.empty();
    this.mListScrollContainer = null;
    this.mListContainer.destroyList();
    this.mListContainer.remove();
    this.mListContainer = null;

	this.mLeaveButton.remove();
    this.mLeaveButton = null;

    this.mDialogContainer.empty();
    this.mDialogContainer.remove();
    this.mDialogContainer = null;

    this.mContainer.empty();
    this.mContainer.remove();
    this.mContainer = null;
};

// the rows that hold one plain number, the others are attributes shown as base (current) / limit
WorldBreditorScreen.isPlainStat = function (_key)
{
	return _key == 'ActionPoints' || _key == 'DailyWage' || _key == 'DailyFood' || _key == 'PerkPoints' || _key == 'ProfessionPoints';
};

WorldBreditorScreen.prototype.createAttributesControlDIV = function (_definitions, _parentDiv)
{
	var self = this;
	var rowcounter = 0;
	$.each(_definitions, function (_key, _value)
	{
		var row = self.mTraitOptions[rowcounter][0].Row;
/* 		_value.SVal = $('<div class="statsvalues text-font-medium font-color-description"/>');
		row.append(_value.SVal);
 */
		
 		var leftStatsRowLayout = $('<div class="l-stats-row"/>');
		row.append(leftStatsRowLayout);

		var statsRowIconLayout = $('<div class="l-stats-row-icon"/>');
		leftStatsRowLayout.append(statsRowIconLayout);
		var statsRowIcon = $('<img class="row-icon-img"/>');
		statsRowIcon.attr('src', _value.IconPath);
		statsRowIconLayout.append(statsRowIcon);
		statsRowIcon.bindTooltip({ contentType: 'ui-element', elementId: _value.TooltipId });
		
		var inputLayout = $('<div class="l-input"/>');
		row.append(inputLayout);
		_value.SVal = inputLayout.createInput('', 0, 4, null, null, 'title-font-medium font-bold font-color-brother-name', function (_input)
		{
			self.ConfirmAttributeChange(_key, _input);
		}, 2, function (_input)
		{
			var iText = _input.getInputText();
			var iTextInd = iText.indexOf(' ');
			if (iTextInd > 0)
			{
				iText = iText.slice(0, iTextInd);
				_input.setInputText(iText);
			}
		});
/* 		var buttonLayout = $('<div class="l-decrease-button-container"/>');
        row.append(buttonLayout);
		_value.DownButton = buttonLayout.createTextButton("-1", function()
		{
            self.increaseLevelUpStatValue(_key, -1);
        }, 'font-bold', 8);
		var buttonLayoutTwo = $('<div class="l-increase-button-container"/>');
        row.append(buttonLayoutTwo);
		_value.UpButton = buttonLayoutTwo.createTextButton("+3", function()
		{
            self.increaseLevelUpStatValue(_key, 3);
        }, 'font-bold', 8);  */
		
		if (!WorldBreditorScreen.isPlainStat(_key))
		{
			var buttonLayoutThree = $('<div class="l-talent-button-container"/>');
			row.append(buttonLayoutThree);
			_value.TalentButton = buttonLayoutThree.createTextButton('', function()
			{
				self.changeTalents(_key);
			}, 'font-bold', 8);
			_value.TalentButton.bindTooltip({ contentType: 'ui-element', elementId: 'breditor-talent-tooltip' }); 
		}
		rowcounter +=1;
	});
};

 WorldBreditorScreen.prototype.ConfirmAttributeChange = function (_statName, _input)
{
	var stat = null;
	var statvalue = null;
    if (_statName in this.mStatsOptions) // _statName = Hitpoints etc.
    {
        stat = this.mStatsOptions[_statName];
    }
    if (_statName in this.mData)
    {
        statvalue = this.mData[_statName];
    }
	var inputtext = parseInt(_input.getInputText(), 10);
    if (!isNaN(inputtext))
    {
		if (WorldBreditorScreen.isPlainStat(_statName))
		{
			if (inputtext != statvalue)
			{
				var result = {
					BroId: this.mData.ID,
					StatName: _statName,
					Value: inputtext,
				}
				this.notifyBackendOnChangingAttributes(result);
				this.UpdateAttributes(this.mData.ID);
			}
			else
			{
				stat.SVal.setInputTextBP(this.mData[_statName]+'');
			}
		}
		else 
		{
			if (inputtext != statvalue.Max)
			{
				var result = {
					BroId: this.mData.ID,
					StatName: _statName,
					Value: inputtext,
				}
				this.notifyBackendOnChangingAttributes(result);
				this.UpdateAttributes(this.mData.ID);
			}
			else
			{
				stat.SVal.setInputTextBP(statvalue.Max+' ('+statvalue.MaxPlus+') / '+statvalue.BLimit);
			}
		}
    }
	else
	{
		if (WorldBreditorScreen.isPlainStat(_statName)) 
		{
			stat.SVal.setInputTextBP(this.mData[_statName]+'');
		}
		else
		{
			stat.SVal.setInputTextBP(statvalue.Max+' ('+statvalue.MaxPlus+') / '+statvalue.BLimit);
		}
	}
}; 

 WorldBreditorScreen.prototype.UpdateAttributes = function (_bro)
{
	var result = {
		BroId: _bro,
	}
	var data = this.mData;
	var self = this;
	this.notifyBackendOnUpdateAttributes(result, function(_result)
	{           
		$.each(self.mStatsOptions, function (_key, _value)
		{
			if (!WorldBreditorScreen.isPlainStat(_key) && _key in data) //don't this it Leo because it's inside the function
			{
				data[_key].Max = _result[_key].Max;
				data[_key].MaxPlus = _result[_key].MaxPlus;
				data[_key].BLimit = _result[_key].BLimit;
				//data[_key].Talent = _result[_key].Talent;
				self.mStatsOptions[_key].SVal.setInputTextBP(data[_key].Max+' ('+data[_key].MaxPlus+') / '+data[_key].BLimit);
			}
			else
			{
				data[_key] = _result[_key];
				self.mStatsOptions[_key].SVal.setInputTextBP(data[_key]+'');
			}
		});
	}); 
}; 

WorldBreditorScreen.prototype.changeTalents = function (_statName)
{
    var difference = this.mData.Level - this.mData.LevelUps;
	if (difference < 11)
	{
		var stat = null;
		var statvalue = null;
		if (_statName in this.mStatsOptions)
		{
			stat = this.mStatsOptions[_statName];
		}
		if (_statName in this.mData)
		{
			statvalue = this.mData[_statName];
		}
		
		if (statvalue.Talent == 3) 
		{
			statvalue.Talent = 0;
		}
		else
		{
			statvalue.Talent += 1;
		}
		var NStars = '';
		for (var stars = 0; stars < statvalue.Talent; stars++) {
		  NStars += '*';
		}
		this.mStatsOptions[_statName].TalentButton.changeButtonText(NStars);
		var result = {
			BroId: this.mData.ID,
			StatName: _statName,
			TalentValue: statvalue.Talent,
		}
		this.notifyBackendOnChangingTalents(result);
	}
};

WorldBreditorScreen.prototype.ToggleSkill = function (_row, _column, _counter)
{
	//this.mDetailsPanel.CharacterName.html(""+this.mTraits[_counter][0]);
	var self = this;
	var trait = this.mTraitOptions[_row][_column];
	var data = this.mData;
	var yesorno = 1;
	for (var i = 0; i < data.Traits.length; i++) 
	{
		if (data.Traits[i][1] == this.mTraits[_counter][1]) // by script, the glorious traits share one ID
		{
			yesorno = 0;
			trait.Container.css({ opacity: 0.33 });
			data.Traits.splice(i, 1);
			break;
		}
	}
 	if (yesorno == 1)
	{
		// a brother holds one skill per ID, so another version of the same trait is swapped out
		for (var i = data.Traits.length - 1; i >= 0; i--)
		{
			if (data.Traits[i][0] == this.mTraits[_counter][0])
			{
				for (var k = 0; k < this.mTraits.length; k++)
				{
					if (this.mTraits[k][1] == data.Traits[i][1] && k < this.mTraitGridRows * this.mTraitsPerRow)
					{
						this.mTraitOptions[Math.floor(k / this.mTraitsPerRow)][k % this.mTraitsPerRow + 1].Container.css({ opacity: 0.33 });
					}
				}
				data.Traits.splice(i, 1);
			}
		}
		trait.Container.css({ opacity: 1 });
		data.Traits.push(this.mTraits[_counter]);
	} 
		
	var result = {
		BroId: this.mData.ID,
		TraitId: this.mTraits[_counter][0],
		TraitLink: this.mTraits[_counter][1],
		YesOrNo: yesorno,
	}
	this.notifyBackendOnChangingTraits(result);
	this.UpdateAttributes(this.mData.ID);
};

WorldBreditorScreen.prototype.ChooseBG = function (_row, _column, _counter)
{
	//this.mDetailsPanel.CharacterName.html(""+this.mTraits[_counter][0]);
	
	var trait = this.mTraitOptions[_row][_column];
	var data = this.mData;
	var self = this;
	var traitcounter = 0;
	if (data.Background == this.mBackgrounds[_counter][0])
	{
	}
 	else
	{
		data.Background = this.mBackgrounds[_counter][0];
		var bgslength = this.mBackgrounds.length;
		for (var r = 0; r < this.mTraitOptions.length; r++) 
		{
			for (var trid = 1; trid < this.mTraitOptions[r].length; trid++) 
			{
				var trait = this.mTraitOptions[r][trid];
				if (traitcounter < bgslength)
				{
					trait.Container.css({ opacity: 0.33 });
					if (data.Background == this.mBackgrounds[traitcounter][0])
					{
						trait.Container.css({ opacity: 1 });
					}
				}
				traitcounter +=1;
			}
		}
	var result = {
		BroId: this.mData.ID,
		TraitLink: this.mBackgrounds[_counter][1],
	}
	this.notifyBackendOnChoosingBG(result, function(_result)
        {           
			self.mData.BackgroundImageObj.attr('src', Path.GFX + _result['BackgroundImagePath']);
			self.UpdateAttributes(self.mData.ID);
        }); 
	}
};

WorldBreditorScreen.prototype.giveXP = function ()
{
	var data = this.mData;
	var self = this;
	var result = {
		BroId: this.mData.ID,
	}
	this.notifyBackendOnGiveXP(result, function(_result)
        {           
            data.XpValue += 1000;
			data.Level = _result.Level;
            data.LevelUps = _result.LevelUps;
            data.PerkPoints = _result.PerkPoints;
			data.DailyWage = _result.DailyWage;
			var parsedText = XBBCODE.process({
				text: data['Name']+" (Lvl: "+data['Level']+" ("+data.LevelUps+"[img]gfx/ui/icons/leveled_up_bred.png[/img]), XP: "+data['XpValue']+")",
				removeMisalignedTags: false,
				addInLineBreaks: false
			});
			self.mDetailsPanel.CharacterName.html(parsedText.html);
			self.mStatsOptions.PerkPoints.SVal.setInputTextBP(data.PerkPoints+'');
			self.mStatsOptions.DailyWage.SVal.setInputTextBP(data.DailyWage+'');
        }); 
};

// enough profession experience for the next profession level
WorldBreditorScreen.prototype.givePP = function ()
{
	var data = this.mData;
	var self = this;
	if (this.mSQHandle === null)
	{
		return;
	}
	SQ.call(this.mSQHandle, 'OnGiveProfessionXP', {BroId: this.mData.ID}, function(_result)
	{
		data.ProfessionPoints = _result.ProfessionPoints;
		self.mStatsOptions.ProfessionPoints.SVal.setInputTextBP(data.ProfessionPoints+'');
	});
};

// 1 shows the traits, 2 the backgrounds
WorldBreditorScreen.prototype.SetMode = function (_mode)
{
	if (this.mMode != _mode)
	{
		this.SwitchMode();
	}
};

WorldBreditorScreen.prototype.giveOP = function ()
{
	var data = this.mData;
	var self = this;
	var result = {
		BroId: this.mData.ID,
	}
	this.notifyBackendOnGiveOP(result, function(_result)
        {           
            data.PerkPoints = _result.PerkPoints;
			self.mStatsOptions.PerkPoints.SVal.setInputTextBP(data.PerkPoints+'');
        }); 
};
WorldBreditorScreen.prototype.giveYF = function ()
{
	var data = this.mData;
	var self = this;
	var result = {
		BroId: this.mData.ID,
	}
	this.notifyBackendOnGiveYF(result, function(_result)
        {           
			self.FullyUpdateTheBloodyEntry();
        }); 
};

WorldBreditorScreen.prototype.editBiography = function ()
{
	var self = this;
	var broId = this.mData.ID;
	var broName = this.mData.Name;

	this.notifyBackendOnGetBiography({ BroId: broId }, function(_text)
	{
		if (self.mBiographyPopup !== null)
		{
			return;
		}

		self.mBiographyPopup = self.mContainer.createPopupDialog('Biography', broName, null, 'breditor-biography-popup');

		var content = $('<div class="breditor-biography-container"/>');
		var area = $('<textarea class="breditor-biography-input text-font-normal font-color-description"/>');
		area.val(_text);
		content.append(area);
		self.mBiographyPopup.addPopupDialogContent(content);

		self.mBiographyPopup.addPopupDialogOkButton(function (_dialog)
		{
			self.notifyBackendOnSetBiography({ BroId: broId, Text: area.val() });
			self.mBiographyPopup = null;
			_dialog.destroyPopupDialog();
		});
		self.mBiographyPopup.addPopupDialogCancelButton(function (_dialog)
		{
			self.mBiographyPopup = null;
			_dialog.destroyPopupDialog();
		});

		area.focus();
	});
};

WorldBreditorScreen.prototype.FirstNIButton = function (_moveforward)
{
	var pt_nitypenames = ['Weapons', 'Shields', 'Armor', 'Helmets', 'Legendary', 'Alchemy', 'Misc'];
	if (_moveforward)
	{
		this.mNamedItemsPanel.Rows[0][1].TBValue +=1;
		
		if (this.mNamedItemsPanel.Rows[0][1].TBValue == pt_nitypenames.length)
		{
			this.mNamedItemsPanel.Rows[0][1].TBValue = 0;
		}
	}
	else
	{
		this.mNamedItemsPanel.Rows[0][1].TBValue -=1;
		
		if (this.mNamedItemsPanel.Rows[0][1].TBValue == -1)
		{
			this.mNamedItemsPanel.Rows[0][1].TBValue = pt_nitypenames.length - 1;
		}
	}

	this.mNamedItemsPanel.Rows[0][1].TypeButton.changeButtonText(pt_nitypenames[this.mNamedItemsPanel.Rows[0][1].TBValue]);
	this.mNamedItemsPanel.Rows[1][1].TBValue = 0;
	
	this.RerollNIData();
};

WorldBreditorScreen.prototype.SecondNIButton = function (_moveforward)
{
	var pt_nitypenames = ['Weapons', 'Shields', 'Armor', 'Helmets', 'Legendary', 'Alchemy', 'Misc'];
	if (_moveforward)
	{
		this.mNamedItemsPanel.Rows[1][1].TBValue +=1;
		
		if (this.mNamedItemsPanel.Rows[1][1].TBValue == this.mNItems.Items[pt_nitypenames[this.mNamedItemsPanel.Rows[0][1].TBValue]].List.length)
		{
			this.mNamedItemsPanel.Rows[1][1].TBValue = 0;
		}
	}
	else
	{
		this.mNamedItemsPanel.Rows[1][1].TBValue -=1;
		
		if (this.mNamedItemsPanel.Rows[1][1].TBValue == -1)
		{
			this.mNamedItemsPanel.Rows[1][1].TBValue = this.mNItems.Items[pt_nitypenames[this.mNamedItemsPanel.Rows[0][1].TBValue]].List.length - 1;
		}
	}
	
	this.RerollNIData();
};

WorldBreditorScreen.prototype.RerollNIData = function ()
{
	var self = this;
	var pt_nitypenames = ['Weapons', 'Shields', 'Armor', 'Helmets', 'Legendary', 'Alchemy', 'Misc'];
	
	var result = {
		Item: this.mNItems.Items[pt_nitypenames[this.mNamedItemsPanel.Rows[0][1].TBValue]].List[this.mNamedItemsPanel.Rows[1][1].TBValue],
		ItemType: pt_nitypenames[this.mNamedItemsPanel.Rows[0][1].TBValue],
	}
	//this.mDetailsPanel.CharacterName.html(""+this.mNItems.Items[pt_nitypenames[this.mNamedItemsPanel.Rows[0][1].TBValue]].List[this.mNamedItemsPanel.Rows[1][1].TBValue]);
	this.notifyBackendNIReroll(result, function(_result)
        {           
			var NIname = _result.ID.split('.');
			NIname = NIname[NIname.length-1].replace('_', ' ').replace('_', ' ').replace('_', ' ').replace('named ', '').replace('legend ', '');
			self.mNamedItemsPanel.Rows[1][1].TypeButton.changeButtonText(NIname.charAt(0).toUpperCase() + NIname.slice(1));
			self.mNamedItemsPanel.Image.attr('src', Path.GFX + "ui/items/" +  _result.IconLarge);
			self.mNamedItemsPanel.Rows[0][2].NIName = _result.Name;
			self.mNamedItemsPanel.Rows[0][2].NIVariant = _result.Variant;
			self.mNamedItemsPanel.Rows[0][2].NINameInput.setInputTextBP(""+_result.Name);
			self.mNamedItemsPanel.Rows[1][4].FreeSpaceText.html(_result.Room+" slots left");
			//self.mNamedItemsPanel.Rows[0][3].NIFinButton.changeButtonText("Add (Empty: "+_result.Room+")");
			
			self.mNItems.CurrentItem.ConditionMax = null;
			self.mNItems.CurrentItem.StaminaModifier = null;
			self.mNItems.CurrentItem.MeleeDefense = null;
			self.mNItems.CurrentItem.RangedDefense = null;
			self.mNItems.CurrentItem.FatigueOnSkillUse = null;
			self.mNItems.CurrentItem.RegularDamage = null;
			self.mNItems.CurrentItem.RegularDamageMax = null;
			self.mNItems.CurrentItem.ArmorDamageMult = null;
			self.mNItems.CurrentItem.DirectDamageAdd = null;
			self.mNItems.CurrentItem.ChanceToHitHead = null;
			self.mNItems.CurrentItem.ShieldDamage = null;
			self.mNItems.CurrentItem.AdditionalAccuracy = null;
			self.mNItems.CurrentItem.AmmoMax = null;
			
			$.each(_result.Current, function (_key, _value)
			{
				self.mNItems.CurrentItem[_key] = _value;
			});
			self.NISwitchStats(false, 0);
        }); 
};

WorldBreditorScreen.prototype.NISwitchStats = function (_moveforward, _switchto)
{
	var self = this;
	var safearray = [];
	var pt_nitypenames = ['Weapons', 'Shields', 'Armor', 'Helmets', 'Legendary', 'Alchemy', 'Misc'];
	
	if (pt_nitypenames[this.mNamedItemsPanel.Rows[0][1].TBValue] == 'Legendary' || pt_nitypenames[this.mNamedItemsPanel.Rows[0][1].TBValue] == 'Alchemy' || pt_nitypenames[this.mNamedItemsPanel.Rows[0][1].TBValue] == 'Misc')
	{
		this.mNamedItemsPanel.Rows[1][2].SWButton.changeButtonText("Nothing to change");
		this.mNamedItemsPanel.Rows[1][3].SInput.setInputTextBP("");
	}
	else
	{
		var statarray = this.mNItems.Items[pt_nitypenames[this.mNamedItemsPanel.Rows[0][1].TBValue]].Stats;
		for (var r = 0; r < statarray.length; r++) 
		{
			if (self.mNItems.CurrentItem[statarray[r]] !== null)
			{
				safearray.push(statarray[r]);
			}
		}
		if (_switchto !== null)
		{
			this.mNamedItemsPanel.Rows[1][2].SWBValue = _switchto;
		}
		else
		{
			if (_moveforward)
			{
				this.mNamedItemsPanel.Rows[1][2].SWBValue +=1;
				if (this.mNamedItemsPanel.Rows[1][2].SWBValue == safearray.length)
				{
					this.mNamedItemsPanel.Rows[1][2].SWBValue = 0;
				}
			}
			else
			{
				this.mNamedItemsPanel.Rows[1][2].SWBValue -=1;
				if (this.mNamedItemsPanel.Rows[1][2].SWBValue == -1)
				{
					this.mNamedItemsPanel.Rows[1][2].SWBValue = safearray.length - 1;
				}
			}
		}
		
		this.mNamedItemsPanel.Rows[1][3].SIName = safearray[this.mNamedItemsPanel.Rows[1][2].SWBValue];
		if (this.mNamedItemsPanel.Rows[1][3].SIName != "DirectDamageAdd")
		{
			this.mNamedItemsPanel.Rows[1][2].SWButton.changeButtonText(this.mNamedItemsPanel.Rows[1][3].SIName);
		}
		else
		{
			this.mNamedItemsPanel.Rows[1][2].SWButton.changeButtonText("ArmorPenetration");
		}
		
		this.mNamedItemsPanel.Rows[1][3].SInput.setInputTextBP(""+self.mNItems.CurrentItem[safearray[this.mNamedItemsPanel.Rows[1][2].SWBValue]]);
	}
};

WorldBreditorScreen.prototype.ProcessNIStatEdited = function (_input)
{
	var inputtext = parseInt(_input.getInputText(), 10);
	var pt_nitypenames = ['Weapons', 'Shields', 'Armor', 'Helmets', 'Legendary', 'Alchemy', 'Misc'];
	if (pt_nitypenames[this.mNamedItemsPanel.Rows[0][1].TBValue] == 'Legendary' || pt_nitypenames[this.mNamedItemsPanel.Rows[0][1].TBValue] == 'Alchemy' || pt_nitypenames[this.mNamedItemsPanel.Rows[0][1].TBValue] == 'Misc')
	{
		this.mNamedItemsPanel.Rows[1][3].SInput.setInputTextBP("");
	}
    else if (!isNaN(inputtext))
    {
		this.mNItems.CurrentItem[this.mNamedItemsPanel.Rows[1][3].SIName] = inputtext;
		this.mNamedItemsPanel.Rows[1][3].SInput.setInputTextBP(""+inputtext);
    }
	else if (isNaN(inputtext))
	{
		this.mNamedItemsPanel.Rows[1][3].SInput.setInputTextBP(""+this.mNItems.CurrentItem[this.mNamedItemsPanel.Rows[1][3].SIName]);
	}
};

WorldBreditorScreen.prototype.ProcessNINameEdited = function (_input)
{
	var pt_nitypenames = ['Weapons', 'Shields', 'Armor', 'Helmets', 'Legendary', 'Alchemy', 'Misc'];
	if (pt_nitypenames[this.mNamedItemsPanel.Rows[0][1].TBValue] == 'Legendary' || pt_nitypenames[this.mNamedItemsPanel.Rows[0][1].TBValue] == 'Alchemy' || pt_nitypenames[this.mNamedItemsPanel.Rows[0][1].TBValue] == 'Misc')
	{
		this.mNamedItemsPanel.Rows[0][2].NINameInput.setInputTextBP(""+this.mNamedItemsPanel.Rows[0][2].NIName);
	}
    else
    {
		this.mNamedItemsPanel.Rows[0][2].NIName = _input.getInputText();
    }
};

WorldBreditorScreen.prototype.NIAddItem = function (_input)
{
	var self = this;
	var pt_nitypenames = ['Weapons', 'Shields', 'Armor', 'Helmets', 'Legendary', 'Alchemy', 'Misc'];
	
	var result = {
		Item: this.mNItems.Items[pt_nitypenames[this.mNamedItemsPanel.Rows[0][1].TBValue]].List[this.mNamedItemsPanel.Rows[1][1].TBValue],
		ItemType: pt_nitypenames[this.mNamedItemsPanel.Rows[0][1].TBValue],
		Stats: {},
	}
	result.Stats["Name"] = self.mNamedItemsPanel.Rows[0][2].NIName;
	result.Stats["Variant"] = self.mNamedItemsPanel.Rows[0][2].NIVariant;
	$.each(self.mNItems.CurrentItem, function (_key, _value)
	{
		if(self.mNItems.CurrentItem[_key] !== null)
		{
			result.Stats[_key] = _value;
		}
	});
	
	this.notifyBackendOnAddNI(result, function(_result)
        {           
			//self.mNamedItemsPanel.Rows[0][3].NIFinButton.changeButtonText("Add (Empty: "+_result.Room+")");
			self.mNamedItemsPanel.Rows[1][4].FreeSpaceText.html(_result.Room+" slots left");
        }); 	
	
};

WorldBreditorScreen.prototype.ExportBroData = function ()
{
	var self = this;
	if (!self.mNamedItemsPanel.Rows[0][4].MainS && !self.mNamedItemsPanel.Rows[0][4].LifeStats && !self.mNamedItemsPanel.Rows[0][4].Gear)
	{
		self.mNamedItemsPanel.Rows[0][4].BroExpImpInput.css('font-size', '15px');
		self.mNamedItemsPanel.Rows[0][4].BroExpImpInput.setInputTextBP("Oh, come on!");
		return;
	}
	var result = {
			BroId: this.mData.ID,
			MainS: self.mNamedItemsPanel.Rows[0][4].MainS,
			LifeStats: self.mNamedItemsPanel.Rows[0][4].LifeStats,
			Gear: self.mNamedItemsPanel.Rows[0][4].Gear,
	}
	
	this.notifyBackendOnExportBroData(result, function(_result)
        {           
			self.mNamedItemsPanel.Rows[0][4].BroExpImpInput.css('font-size', '1px');
			self.mNamedItemsPanel.Rows[0][4].BroExpImpInput.setInputTextBP(_result);
        }); 	
	//this.mNamedItemsPanel.Rows[0][2].NINameInput = SINameCont
};

WorldBreditorScreen.prototype.ImportBroData = function ()
{
	var self = this;
	var data = this.mData;
	if (this.mNamedItemsPanel.Rows[0][4].BroExpImpInput.getInputText() == "")
	{
		return;
	}
	var result = {
			BroId: this.mData.ID,
			IString: this.mNamedItemsPanel.Rows[0][4].BroExpImpInput.getInputText().split("%!"), //java does it better, it doesn't skip empty sections
			MainS: self.mNamedItemsPanel.Rows[0][4].MainS,
			LifeStats: self.mNamedItemsPanel.Rows[0][4].LifeStats,
			Gear: self.mNamedItemsPanel.Rows[0][4].Gear,
	}
	this.notifyBackendOnImportBroData(result, function(_result)
	{           
		if (typeof(_result) == "string")
		{
			self.mNamedItemsPanel.Rows[0][4].BroExpImpInput.css('font-size', '15px');
			self.mNamedItemsPanel.Rows[0][4].BroExpImpInput.setInputTextBP(_result);
		}
		else 
		{
			if (_result.hasMS)
			{
				self.FullyUpdateTheBloodyEntry();
			}
			else if (_result.hasGS)
			{
				data.ImagePath = _result.ImagePath;
				self.mData.BroImage.attr('src', Path.PROCEDURAL + _result['ImagePath']);
			}
			self.mNamedItemsPanel.Rows[1][4].FreeSpaceText.html(_result.Room+" slots left");
		}
	}); 
};

WorldBreditorScreen.prototype.FullyUpdateTheBloodyEntry = function ()
{
	var self = this;
	var data = this.mData;
	if(this.mSQHandle !== null)
    {
        SQ.call(this.mSQHandle, 'queryRosterInformation', self.mData.ID, function(_result)
		{           
			$.each(_result, function (_key, _value)
			{
				if (WorldBreditorScreen.isPlainStat(_key) && _key in data)
				{
					data[_key] = _value;
					self.mStatsOptions[_key].SVal.setInputTextBP(_value+'');
				}
				else if ((_key == 'Hitpoints' || _key == 'Stamina' || _key == 'Initiative' || _key == 'Bravery' || _key == 'MeleeSkill' || _key == 'RangedSkill' || _key == 'MeleeDefense' || _key == 'RangedDefense') && _key in data)
				{
					data[_key].Max = _value.Max;
					data[_key].MaxPlus = _value.MaxPlus;
					data[_key].BLimit = _value.BLimit;
					data[_key].Talent = _value.Talent;
					self.mStatsOptions[_key].SVal.setInputTextBP(data[_key].Max+' ('+data[_key].MaxPlus+') / '+data[_key].BLimit);
					var NStars = '';
					for (var stars = 0; stars < data[_key].Talent; stars++) {
					  NStars += '*';
					}
					self.mStatsOptions[_key].TalentButton.changeButtonText(NStars);
				}
				else if (_key in data)
				{
					data[_key] = _value;
				}
				if (data.Background == "background.legend_donkey" && self.mMode == 2) // copied from updatedetailspanel
				{
					self.SwitchMode();
				}
				var traitcounter = 0;
				var traitslength = self.mTraits.length;
				var bgslength = self.mBackgrounds.length;
				if (self.mMode == 1)
				{
					for (var r = 0; r < self.mTraitOptions.length; r++) 
					{
						for (var trid = 1; trid < self.mTraitOptions[r].length; trid++) 
						{
							var trait = self.mTraitOptions[r][trid];
							if (traitcounter < traitslength)
							{
								trait.Container.css({ opacity: 0.33 });
								for (var i = 0; i < data.Traits.length; i++) 
								{
									if (data.Traits[i][1] == self.mTraits[traitcounter][1])
									{
										trait.Container.css({ opacity: 1 });
									}
								}
								traitcounter +=1;
							}
						} 
					}
				}
				else if (self.mMode == 2)
				{
					for (var r = 0; r < self.mTraitOptions.length; r++) 
					{
						for (var trid = 1; trid < self.mTraitOptions[r].length; trid++) 
						{
							var trait = self.mTraitOptions[r][trid];
							if (traitcounter < bgslength)
							{
								trait.Container.css({ opacity: 0.33 });
								trait.Image.attr('src', Path.GFX+self.mBackgrounds[traitcounter][2]);
								if (data.Background == self.mBackgrounds[traitcounter][0])
								{
									trait.Container.css({ opacity: 1 });
								}
							}
							traitcounter +=1;
						}
					}
				}
				self.mData.BackgroundImageObj.attr('src', Path.GFX + _result['BackgroundImagePath']);
				self.mData.BroImage.attr('src', Path.PROCEDURAL + _result['ImagePath']);
				var parsedText = XBBCODE.process({
					text: data['Name']+" (Lvl: "+data['Level']+" ("+data.LevelUps+"[img]gfx/ui/icons/leveled_up_bred.png[/img]), XP: "+data['XpValue']+")",
					removeMisalignedTags: false,
					addInLineBreaks: false
				});
				self.mDetailsPanel.CharacterName.html(parsedText.html);
				self.mData.BroName.html(data['Name']);
				self.CorrectDisplayedPerks();
				self.CorrectDisplayedProfessions();
			});
		}); 
    }
};

WorldBreditorScreen.prototype.FirstPerkButton = function (_moveforward)
{
	var pt_classnames = this.mPTreeNames;
	if (_moveforward)
	{
		this.mPerkButtons[0].Counter +=1;
		if (this.mPerkButtons[0].Counter == pt_classnames.length)
		{
			this.mPerkButtons[0].Counter = 0;
		}
	}
	else
	{
		this.mPerkButtons[0].Counter -=1;
		if (this.mPerkButtons[0].Counter == -1)
		{
			this.mPerkButtons[0].Counter = pt_classnames.length - 1;
		}
	}

	this.mPerkButtons[0].Button.changeButtonText(pt_classnames[this.mPerkButtons[0].Counter]);
	this.mPerkButtons[1].Counter = 0;
	var tempo = this.mPTree[pt_classnames[this.mPerkButtons[0].Counter]][this.mPerkButtons[1].Counter].ID;
	this.mPerkButtons[1].Button.changeButtonText(tempo.replace('Tree','').replace('Class',''));
	this.CorrectDisplayedPerks();
};

WorldBreditorScreen.prototype.SecondPerkButton = function (_moveforward)
{
	var pt_classnames = this.mPTreeNames;
	var pt_subclasses = this.mPTree[pt_classnames[this.mPerkButtons[0].Counter]].length;
	if (_moveforward)
	{
		this.mPerkButtons[1].Counter +=1;
		if (this.mPerkButtons[1].Counter == pt_subclasses)
		{
			this.mPerkButtons[1].Counter = 0;
		}
	}
	else
	{
		this.mPerkButtons[1].Counter -=1;
		if (this.mPerkButtons[1].Counter == -1)
		{
			this.mPerkButtons[1].Counter = pt_subclasses - 1;
		}
	}
	
	var tempo = this.mPTree[pt_classnames[this.mPerkButtons[0].Counter]][this.mPerkButtons[1].Counter].ID;
	this.mPerkButtons[1].Button.changeButtonText(tempo.replace('Tree','').replace('Class',''));
	this.CorrectDisplayedPerks();
};

WorldBreditorScreen.prototype.CorrectDisplayedPerks = function ()
{
	var self = this;
	var pt_classnames = this.mPTreeNames;
	var perkcounter = 0;
	
	var plzsendhelp = {
		BroId: this.mData.ID,
		ButOne: pt_classnames[this.mPerkButtons[0].Counter],
		ButTwo: this.mPerkButtons[1].Counter,
	}
	this.notifyBackendOnBadBadPerks(plzsendhelp, function(_result)
        {           
			var perkcounter = 0;
			for (var p = 2; p < self.mPerkButtons.length; p++) 
			{
				var perk = self.mPerkButtons[p];
				if (perkcounter < _result.length)
				{
					perk.Image.attr('src', Path.GFX + _result[perkcounter].Icon); 
					perk.Image.bindTooltip({ contentType: 'ui-perk', entityId: self.mRoster[self.mRoster.length-1].ID, perkId: _result[perkcounter].ID });
				}
				else
				{
					perk.Image.attr('src', Path.GFX+'ui/icons/talent_0.png');
					perk.Image.unbindTooltip();
				}
				perkcounter +=1;
			} 
        }); 
};

WorldBreditorScreen.prototype.AddPG = function ()
{
	var pt_classnames = this.mPTreeNames;
	
	var sendingdhelp = {
		BroId: this.mData.ID,
		ButOne: pt_classnames[this.mPerkButtons[0].Counter],
		ButTwo: this.mPerkButtons[1].Counter,
	}
	this.notifyBackendOnAcceptingPG(sendingdhelp);
	this.CorrectDisplayedPerks();
};

WorldBreditorScreen.prototype.RemovePG = function ()
{
	var pt_classnames = this.mPTreeNames;
	var self = this;
	var data = this.mData;
	var sendingdhelp = {
		BroId: this.mData.ID,
		ButOne: pt_classnames[this.mPerkButtons[0].Counter],
	}
	this.notifyBackendOnRemovingPG(sendingdhelp, function(_result)
        {           
            data.PerkPoints = _result.PerkPoints;
			self.mStatsOptions.PerkPoints.SVal.html(data.PerkPoints);
        }); 
	
	this.CorrectDisplayedPerks();
};

// DT: every perk of every class, the backend clears them all when no class is sent
WorldBreditorScreen.prototype.RemoveAllPG = function ()
{
	var self = this;
	var data = this.mData;
	this.notifyBackendOnRemovingPG({BroId: this.mData.ID, ButOne: null}, function(_result)
	{
		data.PerkPoints = _result.PerkPoints;
		self.mStatsOptions.PerkPoints.SVal.setInputTextBP(data.PerkPoints+'');
	});
	this.CorrectDisplayedPerks();
};

WorldBreditorScreen.prototype.AddPerk = function (_counter)
{
	var pt_classnames = this.mPTreeNames;
	var sendingdhelp = {
		BroId: this.mData.ID,
		ButOne: pt_classnames[this.mPerkButtons[0].Counter],
		ButTwo: this.mPerkButtons[1].Counter,
		PerkId: _counter,
	}
	var self = this;
	var data = this.mData;
	this.notifyBackendOnAddingPerk(sendingdhelp, function(_result)
        {           
            data.PerkPoints = _result.PerkPoints;
			self.mStatsOptions.PerkPoints.SVal.html(data.PerkPoints);
        }); 
	this.CorrectDisplayedPerks();
};

WorldBreditorScreen.prototype.FirstProfButton = function (_moveforward)
{
	var classes = this.mProfTree.length;
	if (classes == 0)
	{
		return;
	}
	this.mProfButtons[0].Counter = (this.mProfButtons[0].Counter + (_moveforward ? 1 : classes - 1)) % classes;
	this.mProfButtons[1].Counter = 0;
	this.SetProfButtonTexts();
	this.CorrectDisplayedProfessions();
};

WorldBreditorScreen.prototype.SecondProfButton = function (_moveforward)
{
	if (this.mProfTree.length == 0)
	{
		return;
	}
	var groups = this.mProfTree[this.mProfButtons[0].Counter].Groups;
	this.mProfButtons[1].Counter = (this.mProfButtons[1].Counter + (_moveforward ? 1 : groups - 1)) % groups;
	this.SetProfButtonTexts();
	this.CorrectDisplayedProfessions();
};

WorldBreditorScreen.prototype.SetProfButtonTexts = function ()
{
	if (this.mProfTree.length == 0)
	{
		return;
	}
	this.mProfButtons[0].Button.changeButtonText(this.mProfTree[this.mProfButtons[0].Counter].Name);
	this.mProfButtons[1].Button.changeButtonText('Tier ' + (this.mProfButtons[1].Counter + 1));
};

// what is sent with every profession call: the bro, the class and the group
WorldBreditorScreen.prototype.getProfSelection = function ()
{
	return {
		BroId: this.mData.ID,
		ButOne: this.mProfButtons[0].Counter,
		ButTwo: this.mProfButtons[1].Counter,
	};
};

WorldBreditorScreen.prototype.CorrectDisplayedProfessions = function ()
{
	var self = this;
	if (this.mSQHandle === null || this.mData === null || this.mProfTree.length == 0)
	{
		return;
	}
	var broId = this.mData.ID;
	SQ.call(this.mSQHandle, 'RequestingProfessionData', this.getProfSelection(), function(_result)
	{
		for (var p = 2; p < self.mProfButtons.length; p++) 
		{
			var profession = self.mProfButtons[p];
			if (p - 2 < _result.length)
			{
				profession.Image.attr('src', Path.GFX + _result[p - 2].Icon);
				profession.Image.bindTooltip({ contentType: 'ui-profession', entityId: broId, professionId: _result[p - 2].ID });
			}
			else
			{
				profession.Image.attr('src', Path.GFX+'ui/icons/talent_0.png');
				profession.Image.unbindTooltip();
			}
		}
	});
};

WorldBreditorScreen.prototype.ToggleProfession = function (_index)
{
	if (this.mSQHandle === null || this.mData === null || this.mProfTree.length == 0)
	{
		return;
	}
	var selection = this.getProfSelection();
	selection.ProfessionId = _index;
	SQ.call(this.mSQHandle, 'ToggleProfession', selection);
	this.CorrectDisplayedProfessions();
};

WorldBreditorScreen.prototype.AddProfGroup = function ()
{
	if (this.mSQHandle === null || this.mData === null || this.mProfTree.length == 0)
	{
		return;
	}
	SQ.call(this.mSQHandle, 'AddProfessionGroup', this.getProfSelection());
	this.CorrectDisplayedProfessions();
};

WorldBreditorScreen.prototype.RemoveProfClass = function ()
{
	if (this.mSQHandle === null || this.mData === null || this.mProfTree.length == 0)
	{
		return;
	}
	SQ.call(this.mSQHandle, 'RemoveProfessionClass', this.getProfSelection());
	this.CorrectDisplayedProfessions();
};

WorldBreditorScreen.prototype.attachProfessionEventHandler = function(_profession, _index)
{
	var self = this;
	_profession.Container.click(this, function (_event)
	{
		self.ToggleProfession(_index);
	});
};

WorldBreditorScreen.prototype.createAssetDIV = function (_parentDiv, _imagePath, _classExtra)
{

};


WorldBreditorScreen.prototype.addListEntry = function (_data)
{
    var result = $('<div class="l-row"/>');
    this.mListScrollContainer.append(result);

    var entry = $('<div class="ui-control list-entry"/>');
    result.append(entry);
    entry.data('entry', _data);
    entry.click(this, function(_event)
	{
        var self = _event.data;
        self.selectListEntry($(this));
    });

    // left column
    var column = $('<div class="column is-left"/>');
    entry.append(column);

    var imageOffsetX = ('ImageOffsetX' in _data ? _data['ImageOffsetX'] : 0);
    var imageOffsetY = ('ImageOffsetY' in _data ? _data['ImageOffsetY'] : 0);
   _data.BroImage = column.createImage(Path.PROCEDURAL + _data['ImagePath'], function (_image)
	{
        _image.centerImageWithinParent(imageOffsetX, imageOffsetY, 0.64);
        _image.removeClass('opacity-none');
    }, null, 'opacity-none');

    // right column
    column = $('<div class="column is-right"/>');
    entry.append(column);

    // top row
    var row = $('<div class="row is-top"/>');
    column.append(row);

    var image = $('<img/>');
    image.attr('src', Path.GFX + _data['BackgroundImagePath']);
    row.append(image);
	_data.BackgroundImageObj = image;

    // bind tooltip
    image.bindTooltip({ contentType: 'ui-element', elementId: TooltipIdentifier.CharacterBackgrounds.Generic, elementOwner: TooltipIdentifier.ElementOwner.HireScreen, entityId: _data.ID });

    _data.BroName = $('<div class="name title-font-normal font-bold font-color-brother-name">' + _data[WorldTownScreenIdentifier.HireRosterEntry.Name] + '</div>');
    row.append(_data.BroName);

    // bottom row
    row = $('<div class="row is-bottom"/>');
    column.append(row);

};

WorldBreditorScreen.prototype.selectListEntry = function(_element, _scrollToEntry)
{
    if (_element !== null && _element.length > 0)
    {
        {
            this.mListContainer.deselectListEntries();
            _element.addClass('is-selected');

            // give the renderer some time to layout his shit...
            if (_scrollToEntry !== undefined && _scrollToEntry === true)
            {
                this.mListContainer.scrollListToElement(_element);
            }

            this.mSelectedEntry = _element;
            this.updateDetailsPanel(this.mSelectedEntry);
        }
    }
    else
    {
        this.mSelectedEntry = null;
        this.updateDetailsPanel(this.mSelectedEntry);
    }
};

WorldBreditorScreen.prototype.SwitchMode = function ()
{
	if (this.mData.Background == "background.legend_donkey" && this.mMode == 1)
	{
		return;
	}
	
	var traitcounter = 0;
	var traitslength = this.mTraits.length;
	var bgslength = this.mBackgrounds.length;
	var data = this.mData;
	if (this.mMode == 1)
	{
		//this.removeEventHandlers();
		for (var r = 0; r < this.mTraitOptions.length; r++) 
		{
			for (var trid = 1; trid < this.mTraitOptions[r].length; trid++) 
			{
				var trait = this.mTraitOptions[r][trid];
				trait.Image.attr('src', Path.GFX+'ui/icons/talent_0.png');
				trait.Image.unbindTooltip();
				if (traitcounter < bgslength)
				{
					trait.Container.css({ opacity: 0.33 });
					trait.Image.attr('src', Path.GFX+this.mBackgrounds[traitcounter][2]);
					trait.Image.unbindTooltip();
					trait.Image.bindTooltip({ contentType: 'ui-element', elementId: 'breditor-background-tooltip', elementOwner: this.mBackgrounds[traitcounter][1] });
					if (data.Background == this.mBackgrounds[traitcounter][0])
					{
						trait.Container.css({ opacity: 1 });
					}
					//this.attachSkillEventHandler(trait);
				}
				traitcounter +=1;
			}
		}
	}//-------------------------------------------------------------------------------------------------------------------
	else if (this.mMode == 2)
	{
		//this.removeEventHandlers();
		for (var r = 0; r < this.mTraitOptions.length; r++) 
		{
			for (var trid = 1; trid < this.mTraitOptions[r].length; trid++) 
			{
				var trait = this.mTraitOptions[r][trid];
				trait.Image.attr('src', Path.GFX+'ui/icons/talent_0.png');
				if (traitcounter < traitslength)
				{
					trait.Image.attr('src', Path.GFX+this.mTraits[traitcounter][2]);
					trait.Image.unbindTooltip();
					trait.Image.bindTooltip({ contentType: 'status-effect', entityId: this.mRoster[this.mRoster.length-1].ID, statusEffectId: this.mTraits[traitcounter][0] });
					trait.Container.css({ opacity: 0.33 });
					for (var i = 0; i < data.Traits.length; i++) 
					{
						if (data.Traits[i][1] == this.mTraits[traitcounter][1])
						{
							trait.Container.css({ opacity: 1 });
						}
					}
				}
				traitcounter +=1;
			}
		}
	}
	
	this.mMode = 3 - this.mMode;
};

WorldBreditorScreen.prototype.updateDetailsPanel = function(_element)
{
    if(_element !== null && _element.length > 0)
    {
		this.mData = _element.data('entry');
        var data = this.mData;
		
        var self = this;
		var parsedText = XBBCODE.process({
			text: data['Name']+" (Lvl: "+data['Level']+" ("+data.LevelUps+"[img]gfx/ui/icons/leveled_up_bred.png[/img]), XP: "+data['XpValue']+")",
			removeMisalignedTags: false,
			addInLineBreaks: false
		});
		self.mDetailsPanel.CharacterName.html(parsedText.html);
		self.mStatsOptions.Hitpoints.SVal.setInputTextBP(data.Hitpoints.Max+' ('+data.Hitpoints.MaxPlus+') / '+data.Hitpoints.BLimit);
		self.mStatsOptions.Stamina.SVal.setInputTextBP(data.Stamina.Max+' ('+data.Stamina.MaxPlus+') / '+data.Stamina.BLimit);
		self.mStatsOptions.Initiative.SVal.setInputTextBP(data.Initiative.Max+' ('+data.Initiative.MaxPlus+') / '+data.Initiative.BLimit);
		self.mStatsOptions.Bravery.SVal.setInputTextBP(data.Bravery.Max+' ('+data.Bravery.MaxPlus+') / '+data.Bravery.BLimit);
		self.mStatsOptions.MeleeSkill.SVal.setInputTextBP(data.MeleeSkill.Max+' ('+data.MeleeSkill.MaxPlus+') / '+data.MeleeSkill.BLimit);
		self.mStatsOptions.RangedSkill.SVal.setInputTextBP(data.RangedSkill.Max+' ('+data.RangedSkill.MaxPlus+') / '+data.RangedSkill.BLimit);
		self.mStatsOptions.MeleeDefense.SVal.setInputTextBP(data.MeleeDefense.Max+' ('+data.MeleeDefense.MaxPlus+') / '+data.MeleeDefense.BLimit);
		self.mStatsOptions.RangedDefense.SVal.setInputTextBP(data.RangedDefense.Max+' ('+data.RangedDefense.MaxPlus+') / '+data.RangedDefense.BLimit);
		self.mStatsOptions.ActionPoints.SVal.setInputTextBP(data.ActionPoints+'');
		self.mStatsOptions.DailyWage.SVal.setInputTextBP(data.DailyWage+'');
		self.mStatsOptions.DailyFood.SVal.setInputTextBP(data.DailyFood+'');
		self.mStatsOptions.PerkPoints.SVal.setInputTextBP(data.PerkPoints+'');		
		self.mStatsOptions.ProfessionPoints.SVal.setInputTextBP(data.ProfessionPoints+'');
		
		this.CorrectDisplayedPerks();
		this.CorrectDisplayedProfessions();
		$.each(this.mStatsOptions, function (_key, _value)
		{
			if (!WorldBreditorScreen.isPlainStat(_key) && _key in data) //don't this it Leo because it's inside the function
			{
				var NStars = '';
				for (var stars = 0; stars < data[_key].Talent; stars++) {
				  NStars += '*';
				}
				self.mStatsOptions[_key].TalentButton.changeButtonText(NStars);

			}
		});
		if (data.Background == "background.legend_donkey" && this.mMode == 2)
		{
			self.SwitchMode();
		}
		var traitcounter = 0;
		var traitslength = this.mTraits.length;
		var bgslength = this.mBackgrounds.length;
		if (this.mMode == 1)
		{
			for (var r = 0; r < this.mTraitOptions.length; r++) 
			{
				for (var trid = 1; trid < this.mTraitOptions[r].length; trid++) 
				{
					var trait = this.mTraitOptions[r][trid];
					if (traitcounter < traitslength)
					{
						trait.Container.css({ opacity: 0.33 });
						for (var i = 0; i < data.Traits.length; i++) 
						{
							if (data.Traits[i][1] == self.mTraits[traitcounter][1])
							{
								trait.Container.css({ opacity: 1 });
							}
						}
						traitcounter +=1;
					}
				} 
			}
		}
		else if (this.mMode == 2)
		{
			for (var r = 0; r < this.mTraitOptions.length; r++) 
			{
				for (var trid = 1; trid < this.mTraitOptions[r].length; trid++) 
				{
					var trait = this.mTraitOptions[r][trid];
					if (traitcounter < bgslength)
					{
						trait.Container.css({ opacity: 0.33 });
						trait.Image.attr('src', Path.GFX+this.mBackgrounds[traitcounter][2]);
						if (data.Background == this.mBackgrounds[traitcounter][0])
						{
							trait.Container.css({ opacity: 1 });
						}
					}
					traitcounter +=1;
				}
			}
		}
		this.notifyBackendEntrySelected(data['ID'], function(imagePath)
        {           
            self.mDetailsPanel.Container.removeClass('display-none').addClass('display-block');
        });
    }
    else
    {
        this.mDetailsPanel.Container.removeClass('display-block').addClass('display-none');
    }
};

WorldBreditorScreen.prototype.bindTooltips = function ()
{

};

WorldBreditorScreen.prototype.unbindTooltips = function ()
{

};


WorldBreditorScreen.prototype.create = function(_parentDiv)
{
    this.createDIV(_parentDiv);
    this.bindTooltips();
};

WorldBreditorScreen.prototype.destroy = function()
{
    this.unbindTooltips();
    this.destroyDIV();
};


WorldBreditorScreen.prototype.register = function (_parentDiv)
{
    console.log('WorldBreditorScreen::REGISTER');

    if (this.mContainer !== null)
    {
        console.error('ERROR: Failed to register Breditor Screen. Reason: Already initialized.');
        return;
    }

    if (_parentDiv !== null && typeof(_parentDiv) == 'object')
    {
        this.create(_parentDiv);
    }
};

WorldBreditorScreen.prototype.unregister = function ()
{
    console.log('WorldBreditorScreen::UNREGISTER');

    if (this.mContainer === null)
    {
        console.error('ERROR: Failed to unregister Breditor Screen. Reason: Not initialized.');
        return;
    }

    this.destroy();
};

WorldBreditorScreen.prototype.isRegistered = function ()
{
    if (this.mContainer !== null)
    {
        return this.mContainer.parent().length !== 0;
    }

    return false;
};


WorldBreditorScreen.prototype.show = function (_data)
{
    this.loadFromData(_data);

	if(!this.mIsVisible)
	{
		var self = this;

		var withAnimation = true;//(_data !== undefined && _data['withSlideAnimation'] !== null) ? _data['withSlideAnimation'] : true;
		if (withAnimation === true)
		{
			var offset = -(this.mContainer.parent().width() + this.mContainer.width());
			this.mContainer.css({ 'left': offset });
			this.mContainer.velocity("finish", true).velocity({ opacity: 1, left: '0', right: '0' }, {
				duration: Constants.SCREEN_SLIDE_IN_OUT_DELAY,
				easing: 'swing',
				begin: function () {
					$(this).removeClass('display-none').addClass('display-block');
					self.notifyBackendOnAnimating();
				},
				complete: function () {
					self.mIsVisible = true;
					self.notifyBackendOnShown();
				}
			});
		}
		else
		{
			this.mContainer.css({ opacity: 0 });
			this.mContainer.velocity("finish", true).velocity({ opacity: 1 }, {
				duration: Constants.SCREEN_FADE_IN_OUT_DELAY,
				easing: 'swing',
				begin: function() {
					$(this).removeClass('display-none').addClass('display-block');
					self.notifyBackendOnAnimating();
				},
				complete: function() {
					self.mIsVisible = true;
					self.notifyBackendOnShown();
				}
			});
		}
	}
};

WorldBreditorScreen.prototype.hide = function (_withSlideAnimation)
{
    var self = this;
	this.mNamedItemsPanel.Rows[0][4].BroExpImpInput.setInputTextBP("");

    var withAnimation = true;//(_withSlideAnimation !== undefined && _withSlideAnimation !== null) ? _withSlideAnimation : true;
    if (withAnimation === true)
    {
        var offset = -(this.mContainer.parent().width() + this.mContainer.width());
        this.mContainer.velocity("finish", true).velocity({ opacity: 0, left: offset },
		{
            duration: Constants.SCREEN_SLIDE_IN_OUT_DELAY,
            easing: 'swing',
            begin: function ()
            {
                $(this).removeClass('is-center');
                self.notifyBackendOnAnimating();
            },
            complete: function ()
            {
            	self.mIsVisible = false;
            	self.mListScrollContainer.empty();
                $(this).removeClass('display-block').addClass('display-none');
                self.notifyBackendOnHidden();
            }
        });
    }
    else
    {
    	this.mContainer.velocity("finish", true).velocity({ opacity: 0 },
		{
            duration: Constants.SCREEN_SLIDE_IN_OUT_DELAY,
            easing: 'swing',
            begin: function ()
            {
                $(this).removeClass('is-center');
                self.notifyBackendOnAnimating();
            },
            complete: function ()
            {
                self.mIsVisible = false;
                self.mListScrollContainer.empty();
                $(this).removeClass('display-block').addClass('display-none');
                self.notifyBackendOnHidden();
            }
        });
    }
};

WorldBreditorScreen.prototype.isVisible = function ()
{
    return this.mIsVisible;
};

WorldBreditorScreen.prototype.loadFromData = function (_data)
{
	if(_data === undefined || _data === null)
    {
        return;
    }

	if('Title' in _data && _data.Title !== null)
	{
		 this.mDialogContainer.findDialogTitle().html(_data.Title);
	}

/* 	if('SubTitle' in _data && _data.SubTitle !== null)
	{
		 this.mDialogContainer.findDialogSubTitle().html(_data.SubTitle);
	} */
	this.mMode = 1;
	this.mRoster = _data.Roster;
	this.mTraits = _data.Traits;
	this.mBackgrounds = _data.Backgrounds;
	this.mNItems = _data.NamedItems;
	this.mPTree = _data.PTree;
	this.mPTreeNames = _data.PTreeNames;
	var pt_classnames = this.mPTreeNames;
	this.mPerkButtons[0].Button.changeButtonText(pt_classnames[this.mPerkButtons[0].Counter]);
	var tempo = this.mPTree[pt_classnames[this.mPerkButtons[0].Counter]][this.mPerkButtons[1].Counter].ID;
	this.mPerkButtons[1].Button.changeButtonText(tempo.replace('Tree','').replace('Class',''));
	this.mProfTree = _data.ProfTree;
	this.SetProfButtonTexts();
	
	var traitcounter = 0;
	var traitslength = this.mTraits.length;
	for (var r = 0; r < this.mTraitOptions.length; r++) 
	{
		for (var trid = 1; trid < this.mTraitOptions[r].length; trid++) 
		{
 			var trait = this.mTraitOptions[r][trid];
			trait.Image.attr('src', Path.GFX+'ui/icons/talent_0.png');
			if (traitcounter < traitslength)
			{
				trait.Image.attr('src', Path.GFX+this.mTraits[traitcounter][2]);
				trait.Image.bindTooltip({ contentType: 'status-effect', entityId: _data.Roster[_data.Roster.length-1].ID, statusEffectId: this.mTraits[traitcounter][0] });
				trait.Container.css({ opacity: 0.33 });
				traitcounter +=1;
			}
		}
	}
	this.setupSkillEventHandlers();
	
	this.mNamedItemsPanel.Rows[0][1].TBValue = 0;
	this.mNamedItemsPanel.Rows[0][1].TypeButton.changeButtonText("Weapons");
	this.mNamedItemsPanel.Rows[1][1].TBValue = 0;
	this.RerollNIData();
	this.mNamedItemsPanel.Rows[0][4].BroExpImpInput.setInputTextBP("");
	//this.mNamedItemsPanel.Rows[1][1].TypeButton.changeButtonText(this.mNItems.Items["Weapons"].List[0]);
	
	//this.mStatsOptions.Hitpoints.TraitContainer[2].Image.attr('src', Path.GFX + Asset.ICON_FATIGUE); //self.mTraits[1][2]
	
	
    this.mListScrollContainer.empty();

    for(var i = 0; i < _data.Roster.length - 1; ++i)
    {
		var entry = _data.Roster[i];
        this.addListEntry(entry);
    }

    this.selectListEntry(this.mListContainer.findListEntryByIndex(0), true);
};

WorldBreditorScreen.prototype.setupSkillEventHandlers = function()
{
	this.removeEventHandlers();
	var traitcounter = 0;
	var traitslength = Math.max(this.mTraits.length, this.mBackgrounds.length);
	for (var r = 0; r < this.mTraitOptions.length; r++) 
	{
		for (var trid = 1; trid < this.mTraitOptions[r].length; trid++) 
		{
			var trait = this.mTraitOptions[r][trid];
			if (traitcounter < traitslength)
			{
				this.attachSkillEventHandler(trait);
			}
			traitcounter +=1;
		}
	}
	for (var p = 2; p < this.mPerkButtons.length; p++) 
	{
		var perk = this.mPerkButtons[p];
		this.attachPerkEventHandler(perk);
	}
	for (var p = 2; p < this.mProfButtons.length; p++) 
	{
		this.attachProfessionEventHandler(this.mProfButtons[p], p - 2);
	}
};

WorldBreditorScreen.prototype.attachSkillEventHandler = function(_trait)
{
	var self = this;
	_trait.Container.click(this, function (_event)
	{
		var traitcounter = 0;
		if (self.mMode == 1)
		{
			var traitslength = self.mTraits.length;
			for (var r = 0; r < self.mTraitOptions.length; r++) 
			{
				for (var trid = 1; trid < self.mTraitOptions[r].length; trid++) 
				{
					var trait = self.mTraitOptions[r][trid];
					if (traitcounter < traitslength && trait == _trait)
					{
						self.ToggleSkill(r, trid, traitcounter);
					}
					traitcounter +=1;
				}
			}
		}
		else if (self.mMode == 2)
		{
			var bgslength = self.mBackgrounds.length;
			for (var r = 0; r < self.mTraitOptions.length; r++) 
			{
				for (var trid = 1; trid < self.mTraitOptions[r].length; trid++) 
				{
					var trait = self.mTraitOptions[r][trid];
					if (traitcounter < bgslength && trait == _trait)
					{
						self.ChooseBG(r, trid, traitcounter);
					}
					traitcounter +=1;
				}
			}
		}
	});
};

WorldBreditorScreen.prototype.attachPerkEventHandler = function(_perk)
{
	var self = this;
	_perk.Container.click(this, function (_event)
	{
		var perkcounter = 0;
		for (var p = 2; p < self.mPerkButtons.length; p++) 
		{
			var perk = self.mPerkButtons[p];
			var secondcounter = 0;
			var tempo = self.mPTree[self.mPTreeNames[self.mPerkButtons[0].Counter]][self.mPerkButtons[1].Counter].Tree;
			for (var r = 0; r < tempo.length; r++) 
			{
				for (var c = 0; c < tempo.length; c++) 
				{
					if (perkcounter == secondcounter && perk == _perk)
					{
						//self.mDetailsPanel.CharacterName.html("pk "+perkcounter+" sc"+secondcounter);
						self.AddPerk(secondcounter);
					}
					secondcounter +=1;
				}
			}
			perkcounter +=1;
		}
	});
};

WorldBreditorScreen.prototype.removeEventHandlers = function()
{
	var traitslength = Math.max(this.mTraits.length, this.mBackgrounds.length);
	for (var r = 0; r < this.mTraitOptions.length; r++) 
	{
		for (var trid = 1; trid < this.mTraitOptions[r].length; trid++) 
		{
			var trait = this.mTraitOptions[r][trid];
			trait.Container.unbind('click');
		}
	}
	for (var p = 2; p < this.mPerkButtons.length; p++) 
	{
		var perk = this.mPerkButtons[p];
		perk.Container.unbind('click');
	}
	for (var p = 2; p < this.mProfButtons.length; p++) 
	{
		this.mProfButtons[p].Container.unbind('click');
	}
};

WorldBreditorScreen.prototype.notifyBackendOnConnected = function ()
{
	if(this.mSQHandle !== null)
	{
		SQ.call(this.mSQHandle, 'onScreenConnected');
	}
};

WorldBreditorScreen.prototype.notifyBackendOnDisconnected = function ()
{
	if(this.mSQHandle !== null)
	{
		SQ.call(this.mSQHandle, 'onScreenDisconnected');
	}
};

WorldBreditorScreen.prototype.notifyBackendOnShown = function ()
{
    if(this.mSQHandle !== null)
    {
        SQ.call(this.mSQHandle, 'onScreenShown');
    }
};

WorldBreditorScreen.prototype.notifyBackendOnHidden = function ()
{
    if(this.mSQHandle !== null)
    {
        SQ.call(this.mSQHandle, 'onScreenHidden');
    }
};

WorldBreditorScreen.prototype.notifyBackendOnAnimating = function ()
{
    if(this.mSQHandle !== null)
    {
        SQ.call(this.mSQHandle, 'onScreenAnimating');
    }
};

WorldBreditorScreen.prototype.notifyBackendCloseButtonPressed = function (_buttonID)
{
    this.mNamedItemsPanel.Rows[0][4].BroExpImpInput.setInputTextBP("");
	if(this.mSQHandle !== null)
    {
        SQ.call(this.mSQHandle, 'onClose', _buttonID);
    }
};

WorldBreditorScreen.prototype.notifyBackendOnChangingAttributes = function (_result)
{
    if(this.mSQHandle !== null)
    {
        SQ.call(this.mSQHandle, 'onChangeAttributes', _result);
    }
};

WorldBreditorScreen.prototype.notifyBackendOnUpdateAttributes = function (_result, _callback)
{
    if(this.mSQHandle !== null)
    {
        SQ.call(this.mSQHandle, 'BDUpdateAttributes', _result, _callback);
    }
};

WorldBreditorScreen.prototype.notifyBackendOnChangingTalents = function (_result)
{
    if(this.mSQHandle !== null)
    {
        SQ.call(this.mSQHandle, 'onChangeTalents', _result);
    }
};

WorldBreditorScreen.prototype.notifyBackendOnChangingTraits = function (_result)
{
    if(this.mSQHandle !== null)
    {
        SQ.call(this.mSQHandle, 'onChangeTraits', _result);
    }
};
WorldBreditorScreen.prototype.notifyBackendOnChoosingBG = function (_result, _callback)
{
    if(this.mSQHandle !== null)
    {
        SQ.call(this.mSQHandle, 'onChooseBG', _result, _callback);
    }
};

WorldBreditorScreen.prototype.notifyBackendOnGiveXP = function (_result, _callback)
{
    if(this.mSQHandle !== null)
    {
        SQ.call(this.mSQHandle, 'OnGiveXP', _result, _callback);
    }
};

WorldBreditorScreen.prototype.notifyBackendOnGiveOP = function (_result, _callback)
{
    if(this.mSQHandle !== null)
    {
        SQ.call(this.mSQHandle, 'OnGiveOP', _result, _callback);
    }
};

WorldBreditorScreen.prototype.notifyBackendOnGetBiography = function (_result, _callback)
{
    if(this.mSQHandle !== null)
    {
        SQ.call(this.mSQHandle, 'OnGetBiography', _result, _callback);
    }
};

WorldBreditorScreen.prototype.notifyBackendOnSetBiography = function (_result)
{
    if(this.mSQHandle !== null)
    {
        SQ.call(this.mSQHandle, 'OnSetBiography', _result);
    }
};

WorldBreditorScreen.prototype.notifyBackendOnGiveYF = function (_result, _callback)
{
    if(this.mSQHandle !== null)
    {
        SQ.call(this.mSQHandle, 'OnGiveYF', _result, _callback);
    }
};

WorldBreditorScreen.prototype.notifyBackendNIReroll = function (_result, _callback)
{
    if(this.mSQHandle !== null)
    {
        SQ.call(this.mSQHandle, 'NIReroll', _result, _callback);
    }
};

WorldBreditorScreen.prototype.notifyBackendOnAddNI = function (_result, _callback)
{
    if(this.mSQHandle !== null)
    {
        SQ.call(this.mSQHandle, 'AddNI', _result, _callback);
    }
};

WorldBreditorScreen.prototype.notifyBackendOnExportBroData = function (_result, _callback)
{
    if(this.mSQHandle !== null)
    {
        SQ.call(this.mSQHandle, 'ExportBro', _result, _callback);
    }
};

WorldBreditorScreen.prototype.notifyBackendOnImportBroData = function (_result, _callback)
{
    if(this.mSQHandle !== null)
    {
        SQ.call(this.mSQHandle, 'ImportBro', _result, _callback);
    }
};

WorldBreditorScreen.prototype.notifyBackendOnBadBadPerks = function (_result, _callback)
{
    if(this.mSQHandle !== null)
    {
        SQ.call(this.mSQHandle, 'RequestingPerkData', _result, _callback);
    }
};

WorldBreditorScreen.prototype.notifyBackendOnAcceptingPG = function (_result)
{
    if(this.mSQHandle !== null)
    {
        SQ.call(this.mSQHandle, 'AddPG', _result);
    }
};

WorldBreditorScreen.prototype.notifyBackendOnRemovingPG = function (_result, _callback)
{
    if(this.mSQHandle !== null)
    {
        SQ.call(this.mSQHandle, 'RemovePG', _result, _callback);
    }
};

WorldBreditorScreen.prototype.notifyBackendOnAddingPerk = function (_result, _callback)
{
    if(this.mSQHandle !== null)
    {
        SQ.call(this.mSQHandle, 'AddPerk', _result, _callback);
    }
};

WorldBreditorScreen.prototype.notifyBackendEntrySelected = function (_entryID, _callback)
{
	SQ.call(this.mSQHandle, 'onEntrySelected', _entryID, _callback);
};


registerScreen("WorldBreditorScreen", new WorldBreditorScreen());
