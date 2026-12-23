this.world_breditor_screen <- {
	m = {
		JSHandle = null,
		Visible = null,
		Animating = null,
		OnConnectedListener = null,
		OnDisconnectedListener = null,
		OnClosePressedListener = null
	},
	function isVisible()
	{
		return this.m.Visible != null && this.m.Visible == true;
	}

	function isAnimating()
	{
		if (this.m.Animating != null)
		{
			return this.m.Animating == true;
		}
		else
		{
			return false;
		}
	}

	function setOnConnectedListener( _listener )
	{
		this.m.OnConnectedListener = _listener;
	}

	function setOnDisconnectedListener( _listener )
	{
		this.m.OnDisconnectedListener = _listener;
	}

	function setOnClosePressedListener( _listener )
	{
		this.m.OnClosePressedListener = _listener;
	}

	function clearEventListener()
	{
		this.m.OnConnectedListener = null;
		this.m.OnDisconnectedListener = null;
		this.m.OnClosePressedListener = null;
	}

	function create()
	{
		this.m.Visible = false;
		this.m.Animating = false;
		this.m.JSHandle = this.UI.connect("WorldBreditorScreen", this);
	}

	function destroy()
	{
		this.clearEventListener();
		this.m.JSHandle = this.UI.disconnect(this.m.JSHandle);
	}

	function show( _withSlideAnimation = false )
	{
		if (this.m.JSHandle != null)
		{
			this.Tooltip.hide();
			this.m.JSHandle.asyncCall("show", this.queryRosterInformation());
		}
	}

	function hide( _withSlideAnimation = false )
	{
		if (this.m.JSHandle != null)
		{
			this.Tooltip.hide();
			this.m.JSHandle.asyncCall("hide", _withSlideAnimation);
		}
	}

	function onScreenConnected()
	{
		if (this.m.OnConnectedListener != null)
		{
			this.m.OnConnectedListener();
		}
	}

	function onScreenDisconnected()
	{
		if (this.m.OnDisconnectedListener != null)
		{
			this.m.OnDisconnectedListener();
		}
	}

	function onScreenShown()
	{
		this.m.Visible = true;
		this.m.Animating = false;
	}

	function onScreenHidden()
	{
		this.m.Visible = false;
		this.m.Animating = false;
		this.cantyouhaveonewaytocloseit();
	}

	function onScreenAnimating()
	{
		this.m.Animating = true;
	}

	function onClose()
	{
		if (this.m.OnClosePressedListener != null)
		{
			this.m.OnClosePressedListener();
		}
		this.cantyouhaveonewaytocloseit();
	}
	
	function cantyouhaveonewaytocloseit()
	{
 		local brothers = this.World.getPlayerRoster().getAll();
		foreach( b in brothers )
		{
			if(b.getTitle() == "ImmaBreditorBug")
			{
				this.World.getPlayerRoster().remove(b);
			}
			else
			{
				b.getSkills().update();
			}
			//this.logDebug("done");
		}; 
		this.World.State.getPlayer().calculateModifiers();
	}

	function queryRosterInformation(_id = null)
	{
		local fakebro = this.World.getPlayerRoster().create("scripts/entity/tactical/player");
		fakebro.setStartValuesEx(["cripple_background"]);
		fakebro.setTitle("ImmaBreditorBug");
		fakebro.setName("SendLog");
		
		local brothers = this.World.getPlayerRoster().getAll();
		local roster = [];
		//this.logDebug("1");
		local basestats = {
			Hitpoints = [50,60],
			Bravery = [30,40],
			Stamina = [90,100],
			MeleeSkill = [47,57],
			RangedSkill = [32,42],
			MeleeDefense = [0,5],
			RangedDefense = [0,5],
			Initiative = [100,110]
		};
		local traitstemp = clone this.Const.CharacterTraits;
		local extratraits = prepareyourtraits();
 		local injuries = clone this.Const.Injury.Permanent;
		local traits = [];
		// random traits first, then the permanent injuries, then the special traits
		foreach( trtmp in traitstemp )
		{
			traits.push([trtmp[0], trtmp[1]]); // a copy, the icon is pushed onto every entry below
		} 
		foreach( inj in injuries )
		{
			if (inj.ID != "injury.missing_hand") //bugged
			{
				local injfixed = [inj.ID, "scripts/skills/"+inj.Script];
				traits.push(injfixed);
			}
		} 
		foreach( trtxtr in extratraits )
		{
			traits.push(trtxtr);
		} 
		
		local thirdvalue = null;
		local traitstemp = null;
		foreach( tr in traits )
		{
			traitstemp = this.new(tr[1]);
			if (tr[0] == "racial.skeleton" || tr[0] == "perk.legend_zombie_bite")
			{
				thirdvalue = "ui/icons/unknown_traits.png";
			}
			else
			{
				thirdvalue = traitstemp.getIconColored();
			}
			tr.push(thirdvalue);
			if (!fakebro.getSkills().hasSkill(tr[0]))
			{
				fakebro.getSkills().add(this.new(tr[1]));
			}
		}
		
		local perkttreeeeee = this.getPerkTrees();
		
		foreach( perkgroup in perkttreeeeee )
		{
			foreach( perk in perkgroup )
			{
				fakebro.getBackground().addPerkGroup(perk.Tree);
			} 
		} 
		
		foreach( b in brothers )
		{
			if (_id != null && _id != b.getID())
			{continue;}
			local background = b.getBackground();
			local additionalstats = background.onChangeAttributes();
			//local properties = b.getCurrentProperties();
			
			local broskills = b.getSkills(); //b.getSkills().query(this.Const.SkillType.Trait),
			local brotraits = [];
			foreach( tr in traits )
			{
				// matched by script as well, the glorious traits share one ID
				local owned = broskills.getSkillByID(tr[0]);
				if (owned != null && this.IO.scriptFilenameByHash(owned.ClassNameHash) == tr[1])
				{
					brotraits.push(tr);
				}
			}
			
			local e = {
				ID = b.getID(),
				Name = b.getName(),
				ImagePath = b.getImagePath(),
				ImageOffsetX = b.getImageOffsetX(),
				ImageOffsetY = b.getImageOffsetY(),
				Background = background.getID(),
				BackgroundImagePath = background.getIconColored(),
				BackgroundText = background.getDescription(),
				XpValue = b.getXP(),
				Level = b.getLevel(),
				LevelUps = b.m.LevelUps,
				PerkPoints = b.getPerkPoints(),
				ProfessionPoints = b.getProfessionPoints(),
				Hitpoints = {
					Max = b.getBaseProperties().Hitpoints,
					MaxPlus = b.getHitpointsMax(),
					Talent = b.getTalents()[this.Const.Attributes.Hitpoints],
					BLimit = basestats.Hitpoints[1] + additionalstats.Hitpoints[1],
				},
				Stamina = {
					Max = b.getBaseProperties().Stamina,
					MaxPlus = b.getFatigueMax(),
					Talent = b.getTalents()[this.Const.Attributes.Fatigue],
					BLimit = basestats.Stamina[1] + additionalstats.Stamina[1],
				},
				Initiative = {
					Max = b.getBaseProperties().Initiative,
					MaxPlus = b.getInitiative(),
					Talent = b.getTalents()[this.Const.Attributes.Initiative],
					BLimit = basestats.Initiative[1] + additionalstats.Initiative[1],
				},
				Bravery = {
					Max = b.getBaseProperties().Bravery,
					MaxPlus = b.getBravery(),
					Talent = b.getTalents()[this.Const.Attributes.Bravery],
					BLimit = basestats.Bravery[1] + additionalstats.Bravery[1],
				},
				MeleeSkill = {
					Max = b.getBaseProperties().MeleeSkill,
					MaxPlus = b.m.CurrentProperties.getMeleeSkill(),
					Talent = b.getTalents()[this.Const.Attributes.MeleeSkill],
					BLimit = basestats.MeleeSkill[1] + additionalstats.MeleeSkill[1],
				},
				RangedSkill = {
					Max = b.getBaseProperties().RangedSkill,
					MaxPlus = b.m.CurrentProperties.getRangedSkill(),
					Talent = b.getTalents()[this.Const.Attributes.RangedSkill],
					BLimit = basestats.RangedSkill[1] + additionalstats.RangedSkill[1],
				},
				MeleeDefense = {
					Max = b.getBaseProperties().MeleeDefense,
					MaxPlus = b.m.CurrentProperties.getMeleeDefense(),
					Talent = b.getTalents()[this.Const.Attributes.MeleeDefense],
					BLimit = basestats.MeleeDefense[1] + additionalstats.MeleeDefense[1],
				},
				RangedDefense = {
					Max = b.getBaseProperties().RangedDefense,
					MaxPlus = b.m.CurrentProperties.getRangedDefense(),
					Talent = b.getTalents()[this.Const.Attributes.RangedDefense],
					BLimit = basestats.RangedDefense[1] + additionalstats.RangedDefense[1],
				},
				ActionPoints = b.getActionPointsMax(),
				DailyWage = b.getDailyCost(),
				DailyFood = b.getDailyFood(),
				Traits = brotraits,
			};
			if (_id != null && _id == b.getID())
			{return e;}
			roster.push(e);
		}

		return {
			Title = "Breditor",
			//SubTitle = "Edit characteristics of your soldiers",
			Roster = roster,
			Traits = traits,
			Backgrounds = prepareyourbgs(),
			NamedItems = prepareNI(),
			PTree = perkttreeeeee,
			PTreeNames = this.getPerkTreeNames(perkttreeeeee),
			ProfTree = this.getProfessionTreeNames(),
			//Assets = this.m.Parent.queryAssetsInformation()
		};
	}
	
	function onChangeAttributes( _result )
	{
		//this.logDebug("id "+_result.BroId+", stat "+_result.StatName+", value "+_result.Value);
		local brothers = this.World.getPlayerRoster().getAll();
		foreach( b in brothers )
		{
			if (b.getID() == _result.BroId)
			{
				if (_result.StatName == "PerkPoints")
				{
					b.m.PerkPoints = _result.Value;
					break;
				}
				else if (_result.StatName == "ProfessionPoints")
				{
					b.setProfessionPoints(this.Math.max(0, this.Math.min(255, _result.Value))); // saved as one byte
					break;
				}
				else if (_result.StatName == "DailyWage")
				{
					b.getBaseProperties().DailyWage = b.getBaseProperties().DailyWage - (b.m.CurrentProperties.DailyWage - _result.Value);
					//this.logDebug("getBaseProperties "+b.getBaseProperties()[_result.StatName]+", getDailyCost "+b.getDailyCost()+", CurrentProperties "+b.m.CurrentProperties[_result.StatName]);
					break;
				}
				else
				{
					b.getBaseProperties()[_result.StatName] = _result.Value;
					break;
				} 
			}
		};
	}
	
	function onChangeTalents( _result )
	{
		local talentconstants = 
		{
			Hitpoints = this.Const.Attributes.Hitpoints,
			Stamina = this.Const.Attributes.Fatigue,
			Initiative = this.Const.Attributes.Initiative,
			Bravery = this.Const.Attributes.Bravery,
			MeleeSkill = this.Const.Attributes.MeleeSkill,
			RangedSkill = this.Const.Attributes.RangedSkill,
			MeleeDefense = this.Const.Attributes.MeleeDefense,
			RangedDefense = this.Const.Attributes.RangedDefense,
		}
		local talentconst = talentconstants[_result.StatName];
		
		local brothers = this.World.getPlayerRoster().getAll();
		foreach( b in brothers )
		{
			if (b.getID() == _result.BroId)
			{
				b.m.Talents[talentconst] = _result.TalentValue;
				b.m.Attributes.clear();
				b.fillAttributeLevelUpValues(this.Const.XP.MaxLevelWithPerkpoints - b.getLevel() + b.m.LevelUps);
				break;
			}
		};
	}
	
	function onChangeTraits( _result )
	{
		//this.logDebug("broid:"+_result.BroId+", TraitId:"+_result.TraitId+", TraitLink:"+_result.TraitLink+", YN:"+_result.YesOrNo);
		local brothers = this.World.getPlayerRoster().getAll();
		foreach( b in brothers )
		{
			if (b.getID() == _result.BroId)
			{
				if (_result.YesOrNo == 1)
				{
					b.getSkills().removeByID(_result.TraitId); // another version of the same trait is swapped out
					b.getSkills().add(this.new(_result.TraitLink));
				}
				else if (_result.YesOrNo == 0)
				{
					b.getSkills().removeByID(_result.TraitId);
				}
				break;
			}
		};
	}
	
	function onChooseBG( _result )
	{
		local result = null;
		local brothers = this.World.getPlayerRoster().getAll();
		foreach( b in brothers )
		{
			if (b.getID() == _result.BroId)
			{
				local XPbackup = b.m.XP;
				local Levelbackup = b.m.Level;
				local LevelUpsbackup = b.m.LevelUps;
				local PerkPointsBackup = b.m.PerkPoints;
				local TitleBackup = b.m.Title;
				local bg = this.new(_result.TraitLink);
				local BackgroundText = b.getBackground().getDescription();
				
				bg.m.IsNew = false;
				local oldPerkTree = b.getBackground().m.CustomPerkTree;
				b.getSkills().removeByID(b.getBackground().getID());
				b.getSkills().add(bg);
				b.getBackground().m.Description = BackgroundText;
				b.getBackground().m.RawDescription = BackgroundText;
				b.getBackground().rebuildPerkTree(oldPerkTree);
				
				local additionalstats = b.getBackground().onChangeAttributes();
				b.m.XP = XPbackup;
				b.m.Level = Levelbackup;
				b.m.LevelUps = LevelUpsbackup;
				b.m.PerkPoints = PerkPointsBackup;
				b.m.Title = TitleBackup;
				result = 
				{
					BackgroundImagePath = bg.getIconColored(),
				};
				//background.buildDescription();
				//background.onSetAppearance();
				break;
			}
		};
		return result;
	}
	
	function OnGiveXP( _result )
	{
		local result = null;

		local brothers = this.World.getPlayerRoster().getAll();
		foreach( b in brothers )
		{
			if (b.getID() == _result.BroId)
			{
				local nextlevelXP = b.getXPForNextLevel() - b.m.XP;
				b.m.XP += nextlevelXP;
				b.m.CombatStats.XPGained += nextlevelXP;
				b.updateLevel();
				b.getSkills().update();
				result = 
				{
					Level = b.getLevel(),
					LevelUps = b.m.LevelUps,
					PerkPoints = b.getPerkPoints(),
					DailyWage = b.getDailyCost(),
				};
				break;
			}
		};
		return result;
	}
	
	// a full level of profession experience: the bro gains one profession level and keeps his progress
	function OnGiveProfessionXP( _result )
	{
		local bro = this.getBro(_result.BroId);
		local levels = ::Legends.Professions.Exp.Levels;

		if (bro.getProfessionLevel() < levels.len())
		{
			bro.addProfessionExp(levels[bro.getProfessionLevel()]);
		}

		return {
			ProfessionPoints = bro.getProfessionPoints()
		};
	}

	function OnGiveOP( _result )
	{
		local result = null;

		local brothers = this.World.getPlayerRoster().getAll();
		foreach( b in brothers )
		{
			if (b.getID() == _result.BroId)
			{
				local booze = this.new("scripts/items/misc/potion_of_oblivion_item").onUse(b);
				result = 
				{
					PerkPoints = b.getPerkPoints(),
				};
				break;
			}
		};
		return result;
	}
	
	function OnGetBiography( _result )
	{
		foreach( b in this.World.getPlayerRoster().getAll() )
		{
			if (b.getID() == _result.BroId)
			{
				return b.getBackground().m.RawDescription;
			}
		};
		return "";
	}

	function OnSetBiography( _result )
	{
		foreach( b in this.World.getPlayerRoster().getAll() )
		{
			if (b.getID() == _result.BroId)
			{
				b.getBackground().m.RawDescription = _result.Text;
				b.getBackground().buildDescription(true);
				break;
			}
		};
	}

	function OnGiveYF( _result )
	{
		local result = 0;
		local brothers = this.World.getPlayerRoster().getAll();
		foreach( b in brothers )
		{
			if (b.getID() == _result.BroId)
			{
				b.improveMood(10.0, "Who needs reasons for happiness?");
				local booze = this.new("scripts/items/special/fountain_of_youth_item").onUse(b);
 				b.getSprite("permanent_injury_1").setBrush("");
				b.getSprite("permanent_injury_2").setBrush("");
				b.getSprite("permanent_injury_3").setBrush("");
				b.getSprite("permanent_injury_4").setBrush(""); 
				break;
			}
		};
		return result;
	}
	
	function NIReroll( _result )
	{
		local result = 0;
		local item = this.new(_result.Item);
		local stats = 
		{
			Weapons = 
			{
				Stats = ["ConditionMax", "StaminaModifier", "RegularDamage", "RegularDamageMax", "ArmorDamageMult", "DirectDamageAdd", "FatigueOnSkillUse", "ChanceToHitHead", "ShieldDamage", "AdditionalAccuracy", "AmmoMax"],
			},
			Shields = 
			{
				Stats = ["ConditionMax", "StaminaModifier", "MeleeDefense", "RangedDefense", "FatigueOnSkillUse"],
			},
			Armor = 
			{
				Stats = ["ConditionMax", "StaminaModifier"],
			},
			Helmets = 
			{
				Stats = ["ConditionMax", "StaminaModifier"],
			},
		};
		if (_result.ItemType != "Legendary" && _result.ItemType != "Alchemy" && _result.ItemType != "Misc" && item.m.NameList.len() > 0)
		{
			item.setName(item.createRandomName());
		}
		result = 
		{
			ID = item.m.ID,
			Name = item.m.Name,
			Variant = item.m.Variant,
			IconLarge = item.m.Icon,
			Room = this.World.Assets.getStash().getNumberOfEmptySlots(),
			Irrelevant = [],
			Current = {},
		};
		if (_result.ItemType != "Legendary" && _result.ItemType != "Alchemy" && _result.ItemType != "Misc")
		{
			if (item.isItemType(this.Const.Items.ItemType.Weapon))
			{
				if (item.m.ShieldDamage <= 0) {result.Irrelevant.push("ShieldDamage");}
				if (item.m.AmmoMax <= 0) {result.Irrelevant.push("AmmoMax");}
				if (!item.isItemType(this.Const.Items.ItemType.RangedWeapon)) {result.Irrelevant.push("AdditionalAccuracy");}
				if (item.isItemType(this.Const.Items.ItemType.Ammo)) {result.Irrelevant.push("ConditionMax");}
			}
			local statsneeded = stats[_result.ItemType].Stats;
			foreach(stat in statsneeded)
			{
				if (result.Irrelevant.find(stat) == null)
				{
					result.Current[stat] <- item.m[stat];
					if(stat == "ArmorDamageMult")
					{
						result.Current.ArmorDamageMult = this.Math.round(result.Current.ArmorDamageMult*100);
					}
					else if(stat == "DirectDamageAdd")
					{
						result.Current.DirectDamageAdd = this.Math.round((result.Current.DirectDamageAdd+item.m.DirectDamageMult)*100);
					}
				}
			}
		}
		
		return result;
	}
	
	function AddNI( _result )
	{
		local result = 0;
		local item = null;
		
		if (this.World.Assets.getStash().getNumberOfEmptySlots() > 0)
		{
			if (_result.ItemType == "Legendary" || _result.ItemType == "Alchemy" || _result.ItemType == "Misc")
			{
				item = this.new(_result.Item);
				this.World.Assets.getStash().add(item);
			}
			else
			{
				item = this.new(_result.Item);
				this.World.Assets.getStash().add(item);
				foreach(stat, value in _result.Stats)
				{
					if(stat == "ArmorDamageMult")
					{
						item.m[stat] = value*0.01;
					}
					else if(stat == "DirectDamageAdd")
					{
						item.m[stat] = value * 0.01 - item.m.DirectDamageMult;
						//this.logDebug("item.m.DirectDamageMult "+item.m.DirectDamageMult+" value"+value+" item.m[stat] "+item.m[stat]);
					}
					else
					{
						item.m[stat] = value;
					}
					
					if(stat == "AmmoMax")
					{
						item.m.Ammo = item.m.AmmoMax;
					}
				}
				item.m.Condition = item.m.ConditionMax;
				item.updateVariant();
			}
		}

		result = 
		{
			Room = this.World.Assets.getStash().getNumberOfEmptySlots(),
		};
		return result;
	}
	
	function ExportBro( _result )
	{
		local result = "";
		local splitchar = "%!";
		local sprites = ["body",
			"head",
			"beard",
			"hair",
			"tattoo_body",
			"tattoo_head",
			"beard_top"
		];
		if (_result.MainS){result = result + "mainstatsbredata";}
		if (_result.LifeStats){result = result + "lifestatsbredata";}
		if (_result.Gear){result = result + "gearbredata";}
		result = result + splitchar;
		
		local brothers = this.World.getPlayerRoster().getAll();
		foreach( b in brothers )
		{
			if (b.getID() == _result.BroId)
			{
				if (_result.MainS)
				{
					//player.nut - skipped lifetime statistics, not sure if it's needed
					result = result + b.m.Level + splitchar;
					result = result + b.m.PerkPoints + splitchar;
					result = result + b.m.PerkPointsSpent + splitchar;
					result = result + b.m.LevelUps + splitchar;
					for( local i = 0; i != this.Const.Attributes.COUNT; i = ++i )
					{
						result = result + b.m.Talents[i] + splitchar;
					}
					for( local i = 0; i != this.Const.Attributes.COUNT; i = ++i )
					{
						result = result + b.m.Attributes[i].len() + splitchar;
						foreach( a in b.m.Attributes[i] )
						{
							result = result + a + splitchar;
						}
					}
					//LEGENDS - ignoring m.Formations
					result = result + b.m.VeteranPerks + splitchar;
					//------------------------------------------------------------------------------------------------
					//human.nut
					result = result + b.m.Body + splitchar;
					result = result + b.m.Ethnicity + splitchar;
					result = result + b.m.Gender + splitchar;
					result = result + b.m.VoiceSet + splitchar;
					//extra
					for( local i = 0; i < sprites.len(); i = ++i )
					{
						if (b.getSprite(sprites[i]).HasBrush)
						{
							result = result + "true" + splitchar;
							result = result + b.getSprite(sprites[i]).getBrush().Name + splitchar;
						}
						else
						{
							result = result + "false" + splitchar;
						}
					} 
					//------------------------------------------------------------------------------------------------
					//actor.nut
					result = result + b.m.BaseProperties.ActionPoints + splitchar;
					result = result + b.m.BaseProperties.Hitpoints + splitchar;
					result = result + b.m.BaseProperties.Bravery + splitchar;
					result = result + b.m.BaseProperties.Stamina + splitchar;
					result = result + b.m.BaseProperties.MeleeSkill + splitchar;
					result = result + b.m.BaseProperties.RangedSkill + splitchar;
					result = result + b.m.BaseProperties.MeleeDefense + splitchar;
					result = result + b.m.BaseProperties.RangedDefense + splitchar;
					result = result + b.m.BaseProperties.Initiative + splitchar;
					result = result + b.m.BaseProperties.DailyWage + splitchar;
					result = result + b.m.BaseProperties.DailyFood + splitchar;				
					result = result + b.m.Name + splitchar;
					result = result + b.m.Title + splitchar;
					result = result + b.getHitpointsPct() + splitchar;
					result = result + b.m.XP + splitchar;
					//------------------------------------------------------------------------------------------------
					//entity.nut - flags - fuck them
					//skill container
					local skillz = b.getSkills();
					local numSkills = 0;
					foreach( skill in skillz.m.Skills )
					{
						if (skill.isSerialized() && (!skill.isType(this.Const.SkillType.Injury) || skill.isType(this.Const.SkillType.PermanentInjury)) && !skill.isType(this.Const.SkillType.DrugEffect)){numSkills = ++numSkills;}
					}
					result = result + numSkills + splitchar;
					foreach( skill in skillz.m.Skills )
					{
						if (skill.isSerialized() && (!skill.isType(this.Const.SkillType.Injury) || skill.isType(this.Const.SkillType.PermanentInjury)) && !skill.isType(this.Const.SkillType.DrugEffect))
						{
							result = result + this.IO.scriptFilenameByHash(skill.ClassNameHash) + splitchar;
							//skill.nut
							result = result + skill.m.IsNew + splitchar;
							if (skill.isType(this.Const.SkillType.Background) && skill.m.ID != "trait.legend_intensive_training") //who thought it was a good idea?
							{
								result = result + skill.m.Description + splitchar;
								result = result + skill.m.RawDescription + splitchar;
								result = result + skill.m.Level + splitchar;
								result = result + skill.m.DailyCostMult + splitchar;
								//LEGENDS
								result = result + skill.isBackgroundType(this.Const.BackgroundType.Female) + splitchar;
								result = result + skill.isBackgroundType(this.Const.BackgroundType.ConvertedCultist) + splitchar;
								if (skill.m.CustomPerkTree == null)
								{	result = result + 0 + splitchar;	}
								else
								{	result = result + skill.m.CustomPerkTree.len() + splitchar;
									for( local i = 0; i < skill.m.CustomPerkTree.len(); i = i )
									{	result = result + skill.m.CustomPerkTree[i].len() + splitchar;
										for( local j = 0; j < skill.m.CustomPerkTree[i].len(); j = j )
										{	result = result + skill.m.CustomPerkTree[i][j] + splitchar;
											j = ++j;}
										i = ++i;}
								}
							}
							//LEGENDS
							if (skill.m.ID == "trait.legend_intensive_training")
							{	result = result + skill.m.HitpointsAdded + splitchar;
								result = result + skill.m.StaminaAdded + splitchar;
								result = result + skill.m.BraveAdded + splitchar;
								result = result + skill.m.IniAdded + splitchar;
								result = result + skill.m.MatkAdded + splitchar;
								result = result + skill.m.RatkAdded + splitchar;
								result = result + skill.m.MdefAdded + splitchar;
								result = result + skill.m.RdefAdded + splitchar;
								result = result + skill.m.BonusXP + splitchar;
								result = result + skill.m.TraitGained + splitchar;}
							if (skill.m.ID == "trait.pit_fighter" || skill.m.ID == "trait.arena_fighter" || skill.m.ID == "trait.arena_veteran")
							{	result = result + b.getFlags().getAsInt("ArenaFights") + splitchar;
								result = result + b.getFlags().getAsInt("ArenaFightsWon") + splitchar;}
						}
					}
					result = result + "Finish" + splitchar;
				}
				
				if (_result.LifeStats)
				{
					result = result + "LSBBegin" + splitchar;
					result = result + b.m.LifetimeStats.Kills + splitchar;
					result = result + b.m.LifetimeStats.Battles + splitchar;
					result = result + b.m.LifetimeStats.BattlesWithoutMe + splitchar;
					result = result + b.m.LifetimeStats.MostPowerfulVanquishedType + splitchar;
					result = result + b.m.LifetimeStats.MostPowerfulVanquished + splitchar;
					result = result + b.m.LifetimeStats.MostPowerfulVanquishedXP + splitchar;
					result = result + b.m.LifetimeStats.FavoriteWeapon + splitchar;
					result = result + b.m.LifetimeStats.FavoriteWeaponUses + splitchar;
					result = result + b.m.LifetimeStats.CurrentWeaponUses + splitchar;
					//LEGENDS
					local lstags = b.m.LifetimeStats.Tags;
					result = result + lstags.m.len() + splitchar;
					foreach( v in lstags.m )
					{	result = result + v.Key + splitchar;
						result = result + v.Value + splitchar;}
					result = result + "Finish" + splitchar;
				}
				
				if (_result.Gear)
				{
					result = result + "EqBBegin" + splitchar;
					local itemz = b.m.Items;
					//item container
					//result = result + itemz.m.UnlockedBagSlots + splitchar;
					local numItems = 0;
					for( local i = 0; i < this.Const.ItemSlot.COUNT; i = ++i )
					{
						for( local j = 0; j < this.Const.ItemSlotSpaces[i]; j = ++j )
						{
							if (itemz.m.Items[i][j] != null && itemz.m.Items[i][j] != -1){numItems = ++numItems;}
						}
					}
					result = result + numItems + splitchar;
					for( local i = 0; i < this.Const.ItemSlot.COUNT; i = ++i )
					{
						for( local j = 0; j < this.Const.ItemSlotSpaces[i]; j = ++j )
						{
							local curitem = itemz.m.Items[i][j];
							if (curitem != null && curitem != -1)
							{
								result = result + curitem.getCurrentSlotType() + splitchar;
								result = result + this.IO.scriptFilenameByHash(curitem.ClassNameHash) + splitchar;
								local HS = false;
								if ("HiddenString" in curitem.m){HS = true;
								result = result + curitem.m.HiddenString + splitchar;}
								//item.nut
								result = result + curitem.m.IsToBeRepaired + splitchar;
								result = result + curitem.m.Variant + splitchar;
								result = result + curitem.m.Condition + splitchar;
								result = result + curitem.m.PriceMult + splitchar;
								result = result + curitem.m.MagicNumber + splitchar;
								result = result + curitem.m.Name + splitchar; //not from item.nut, not always serialized but pretty much every item should have it
								//LEGENDS - so much redundancy...
								//result = result + curitem.getInstanceID + splitchar; //let's see if this works without it
								result = result + curitem.m.RuneVariant + splitchar;
								result = result + curitem.m.IsToBeSalvaged + splitchar;
								result = result + curitem.m.IsToBeRepairedQueue + splitchar;
								result = result + curitem.m.IsToBeSalvagedQueue + splitchar;
								result = result + curitem.m.RuneBonus1 + splitchar;
								result = result + curitem.m.RuneBonus2 + splitchar;
								//------------------------------------------------------------------------------------------------
								if(curitem.isItemType(this.Const.Items.ItemType.Ammo) && !curitem.isItemType(this.Const.Items.ItemType.Weapon)) //throwing weapons age gonna be serialized with other weapons
								{result = result + curitem.m.Ammo + splitchar;}
								if(curitem.isItemType(this.Const.Items.ItemType.Weapon))
								{	result = result + curitem.m.Ammo + splitchar;
									if(curitem.isItemType(this.Const.Items.ItemType.Named) || HS == true)
									{
										result = result + curitem.m.ConditionMax + splitchar;
										result = result + curitem.m.StaminaModifier + splitchar;
										result = result + curitem.m.RegularDamage + splitchar;
										result = result + curitem.m.RegularDamageMax + splitchar;
										result = result + curitem.m.ArmorDamageMult + splitchar;
										result = result + curitem.m.ChanceToHitHead + splitchar;
										result = result + curitem.m.ShieldDamage + splitchar;
										result = result + curitem.m.AdditionalAccuracy + splitchar;
										result = result + curitem.m.DirectDamageAdd + splitchar;
										result = result + curitem.m.FatigueOnSkillUse + splitchar;
										result = result + curitem.m.AmmoMax + splitchar;}
								}
								if(curitem.isItemType(this.Const.Items.ItemType.Shield))
								{	
									if(curitem.isItemType(this.Const.Items.ItemType.Named) || HS == true)
									{	result = result + curitem.m.ConditionMax + splitchar;
										result = result + curitem.m.StaminaModifier + splitchar;
										result = result + curitem.m.MeleeDefense + splitchar;
										result = result + curitem.m.RangedDefense + splitchar;
										result = result + curitem.m.FatigueOnSkillUse + splitchar;}
									if(curitem.m.ID == "shield.faction_kite_shield" || curitem.m.ID == "shield.faction_heater_shield")
									{	result = result + curitem.m.Faction + splitchar;}
								}
								local curitemdelegate = curitem[curitem.SuperName];
								local curitemtype = null;
								while (curitemdelegate != null)
								{	if (curitemdelegate.ClassName == "legend_armor") {curitemtype = "legend_armor"; break;}
									else if (curitemdelegate.ClassName == "legend_helmet") {curitemtype = "legend_helmet"; break;}
									else {
										if ("SuperName" in curitemdelegate) {curitemdelegate = curitemdelegate[curitemdelegate.SuperName]}
										else {break}
									}
								}
								if(curitemtype == "legend_helmet") //excluded condition because it's already serialized in the item section
								{	result = result + curitem.m.Upgrades.len() + splitchar;
									for(local upg = 0; upg != curitem.m.Upgrades.len(); upg = upg)
									{	local upgr = curitem.m.Upgrades[upg];
										if (upgr == null){result = result + false + splitchar;}
										else
										{	result = result + true + splitchar;
											result = result + this.IO.scriptFilenameByHash(upgr.ClassNameHash) + splitchar;
											result = result + upgr.m.IsToBeRepaired + splitchar;
											result = result + upgr.m.Variant + splitchar;
											result = result + upgr.m.Condition + splitchar;
											result = result + upgr.m.PriceMult + splitchar;
											result = result + upgr.m.MagicNumber + splitchar;
											result = result + upgr.m.Name + splitchar; //not from item.nut, not always serialized but pretty much every item should have it
											result = result + upgr.m.RuneVariant + splitchar;
											result = result + upgr.m.IsToBeSalvaged + splitchar;
											result = result + upgr.m.IsToBeRepairedQueue + splitchar;
											result = result + upgr.m.IsToBeSalvagedQueue + splitchar;
											result = result + upgr.m.RuneBonus1 + splitchar;
											result = result + upgr.m.RuneBonus2 + splitchar;
											result = result + upgr.m.ConditionMax + splitchar;
											result = result + upgr.m.StaminaModifier + splitchar;
											local HShu = false;
											if ("HiddenString" in upgr.m){HShu = true;
											result = result + upgr.m.HiddenString + splitchar;}
											local upgrdelegate = upgr[upgr.SuperName];
											local upgrtype = null;
											while (upgrdelegate != null)
											{	if (upgrdelegate.ClassName == "legend_named_helmet_upgrade") {upgrtype = "legend_named_helmet_upgrade"; break;}
												else {if("SuperName" in upgrdelegate) {upgrdelegate = upgrdelegate[upgrdelegate.SuperName]}
													else {break}
												}
											}
											if(upgrtype == "legend_named_helmet_upgrade" || HShu == true)
											{	result = result + upgr.m.ConditionMax + splitchar;
												result = result + upgr.m.StaminaModifier + splitchar;}
										}
										upg = ++upg;
									}
									if(curitem.isItemType(this.Const.Items.ItemType.Named) || HS == true)
									{	result = result + curitem.m.ConditionMax + splitchar;
										result = result + curitem.m.StaminaModifier + splitchar;}
								}
								if(curitemtype == "legend_armor") //for some reason the game serializes CM and SM even for regular armor
								{	result = result + curitem.m.ConditionMax + splitchar;
									result = result + curitem.m.StaminaModifier + splitchar;
									result = result + curitem.m.Upgrades.len() + splitchar;
									for(local upg = 0; upg != curitem.m.Upgrades.len(); upg = upg)
									{	local upgr = curitem.m.Upgrades[upg];
										if (upgr == null){result = result + false + splitchar;}
										else
										{	result = result + true + splitchar;
											result = result + this.IO.scriptFilenameByHash(upgr.ClassNameHash) + splitchar;
											result = result + upgr.m.IsToBeRepaired + splitchar;
											result = result + upgr.m.Variant + splitchar;
											result = result + upgr.m.Condition + splitchar;
											result = result + upgr.m.PriceMult + splitchar;
											result = result + upgr.m.MagicNumber + splitchar;
											result = result + upgr.m.Name + splitchar; //not from item.nut, not always serialized but pretty much every item should have it
											result = result + upgr.m.RuneVariant + splitchar;
											result = result + upgr.m.IsToBeSalvaged + splitchar;
											result = result + upgr.m.IsToBeRepairedQueue + splitchar;
											result = result + upgr.m.IsToBeSalvagedQueue + splitchar;
											result = result + upgr.m.RuneBonus1 + splitchar;
											result = result + upgr.m.RuneBonus2 + splitchar;
											result = result + upgr.m.ConditionMax + splitchar;
											result = result + upgr.m.StaminaModifier + splitchar;
											if ("HiddenString" in upgr.m){result = result + upgr.m.HiddenString + splitchar;}
											if(upgr.m.ID == "legend_armor.cloak_emperor" || upgr.m.ID == "legend_armor.cloak_rich" || upgr.m.ID == "legend_armor.named_tabard" || 
											(upgr.m.ID == "legend_armor.body.legend_as_cloak" && upgr.m.BraveryMult > 0) || (upgr.m.ID == "legend_armor.body.legend_as_tabard" && upgr.m.BraveryMult > 0))
											{result = result + upgr.m.BraveryMult + splitchar;}
											else if (upgr.m.ID == "legend_armor.body.legend_as_cloak" || upgr.m.ID == "legend_armor.body.legend_as_tabard")
											{result = result + upgr.m.Bravery + splitchar;}
										}
										upg = ++upg;
									}
									
								}
							}
						}
					}
					result = result + "Finish" + splitchar;
				} //gear end
				break;
			}
		};
		//result = result + "ImportFinished";
		this.logDebug(""+result);
		return result;
	}
	
	function ImportBro( _result )
	{
		local result = "Error01";
		local stringarray = this.ImportBroFixString(_result.IString);
		if (stringarray.len() < 5)
		{
			return result;
		}
		local hasMS = false;
		local hasLS = false;
		local hasGS = false;
		if (this.String.contains(stringarray[0], "mainstatsbredata")){hasMS = true && _result.MainS;}
		if (this.String.contains(stringarray[0], "lifestatsbredata")){hasLS = true && _result.LifeStats;}
		if (this.String.contains(stringarray[0], "gearbredata")){hasGS = true && _result.Gear;}
		local iesettings = {hasMS = hasMS,
			hasLS = hasLS,
			hasGS = hasGS,
		};
		if (!hasMS && !hasLS && !hasGS)
		{
			return "Cannot do that!";
		}
/* 		this.logDebug("hasMS "+hasMS+", _result.MainS "+_result.MainS+", string "+this.String.contains(stringarray[0], "mainstatsbredata"));
		this.logDebug("hasLS "+hasLS+", _result.LifeStats "+_result.LifeStats+", string "+this.String.contains(stringarray[0], "lifestatsbredata"));
		this.logDebug("hasGS "+hasGS+", _result.Gear "+_result.Gear+", string "+this.String.contains(stringarray[0], "gearbredata")); */
		
		local temprosterbro = this.World.getTemporaryRoster().create("scripts/entity/tactical/player");
		local testresult = null;
		try {testresult = this.ImportBroProcessBro(temprosterbro, stringarray, iesettings);}
		catch (err) {result = "Error02";};
		if (testresult != "Finish")
		{
			return result;
		}
		this.World.getTemporaryRoster().clear();
		local brothers = this.World.getPlayerRoster().getAll();
		foreach( b in brothers )
		{
			if (b.getID() == _result.BroId)
			{
				testresult = this.ImportBroProcessBro(b, stringarray, iesettings);
				this.logDebug(""+testresult);
				
				local skillz = b.getSkills();
				this.World.State.m.AppropriateTimeToRecalc = 0;
				skillz.update();
 				this.World.State.m.AppropriateTimeToRecalc = 1;
				this.World.State.getPlayer().calculateModifiers(); //takes fakebro cripple into account though
				result = iesettings;
				result.Room <- this.World.Assets.getStash().getNumberOfEmptySlots() - 3; //because fakebro cripple's 3
				if(hasGS){result.ImagePath <- b.getImagePath();}
				break;
			}
		};
		return result;
	}
	
	function ImportBroFixString( _result )
	{
		local result = [];
		//local splitchar = "%!";
		//local stringarray = split(_result, splitchar);
		local curvalue = null;
		foreach(kkey, vvalue in _result)
		{
			if (vvalue == "true"){result.push(true);}
			else if (vvalue == "false"){result.push(false);}
			else if (vvalue.find(".") && vvalue.len() < 15)
			{
				try {curvalue = vvalue.tofloat();}
				catch (err) {curvalue = vvalue;};
				result.push(curvalue);
			}	
			else if (vvalue.len() < 10)
			{
				try {curvalue = vvalue.tointeger();}
				catch (err) {curvalue = vvalue;};
				result.push(curvalue);
			}
			else {result.push(vvalue);}
		}
 		//foreach(kkey, vvalue in result){this.logDebug("key "+kkey+", type "+typeof(vvalue)+", value "+vvalue);} 
		return result;
	}
	
	function ImportBroProcessBro(b, stringarray, _iesettings)
	{
		local result = null;
		local sprites = ["body",
			"head",
			"beard",
			"hair",
			"tattoo_body",
			"tattoo_head",
			"beard_top"
		];
		local LSBBegin = 0;
		local EqBBegin = 0;
		foreach(_key, _value in stringarray)
		{
			if (_value == "LSBBegin" && _iesettings.hasLS) 
			{LSBBegin = _key+1}
			if (_value == "EqBBegin" && _iesettings.hasGS) 
			{EqBBegin = _key+1}
		}
		local leo = 1;
		if (_iesettings.hasMS)
		{
			//player.nut
			b.m.Level = stringarray[leo]; leo = ++leo;
			b.m.PerkPoints = stringarray[leo]; leo = ++leo;
			b.m.PerkPointsSpent = stringarray[leo]; leo = ++leo;
			b.m.LevelUps = stringarray[leo]; leo = ++leo;
			b.m.Talents.resize(this.Const.Attributes.COUNT, 0);
			for( local i = 0; i != this.Const.Attributes.COUNT; i = ++i )
			{
				b.m.Talents[i] = stringarray[leo]; leo = ++leo;
			}
			b.m.Attributes.resize(this.Const.Attributes.COUNT);
			for( local i = 0; i != this.Const.Attributes.COUNT; i = ++i )
			{
				b.m.Attributes[i] = [];
				local curattr = stringarray[leo]; leo = ++leo;
				b.m.Attributes[i].resize(curattr);
				for( local j = 0; j != curattr; j = ++j )
				{
					b.m.Attributes[i][j] = stringarray[leo]; leo = ++leo;
				}
			}
			//LEGENDS - ignoring m.Formations
			b.m.VeteranPerks = stringarray[leo]; leo = ++leo;
			//skipping some funny female bg stuff and other irrelevant info
			//------------------------------------------------------------------------------------------------
			//human.nut
			b.m.Body = stringarray[leo]; leo = ++leo;
			b.m.Ethnicity = stringarray[leo]; leo = ++leo;
			b.m.Gender = stringarray[leo]; leo = ++leo;
			b.m.VoiceSet = stringarray[leo]; leo = ++leo;
			b.m.Sound[this.Const.Sound.ActorEvent.NoDamageReceived] = this.Const.HumanSounds[b.m.VoiceSet].NoDamageReceived;
			b.m.Sound[this.Const.Sound.ActorEvent.DamageReceived] = this.Const.HumanSounds[b.m.VoiceSet].DamageReceived;
			b.m.Sound[this.Const.Sound.ActorEvent.Death] = this.Const.HumanSounds[b.m.VoiceSet].Death;
			b.m.Sound[this.Const.Sound.ActorEvent.Fatigue] = this.Const.HumanSounds[b.m.VoiceSet].Fatigue;
			b.m.Sound[this.Const.Sound.ActorEvent.Flee] = this.Const.HumanSounds[b.m.VoiceSet].Fatigue;
			//LEGENDS
			b.setGender(b.m.Gender, false);
			//extra
			local cursprite = null;
			for( local i = 0; i < sprites.len(); i = ++i )
			{
				cursprite = stringarray[leo]; leo = ++leo;
				if (cursprite)
				{
					b.getSprite(sprites[i]).setBrush(stringarray[leo]); leo = ++leo;
				}
				else
				{
					b.getSprite(sprites[i]).resetBrush();
					continue;
				}
			} 
			//------------------------------------------------------------------------------------------------
			//actor.nut
			b.m.BaseProperties.ActionPoints = stringarray[leo]; leo = ++leo;
			b.m.BaseProperties.Hitpoints = stringarray[leo]; leo = ++leo;
			b.m.BaseProperties.Bravery = stringarray[leo]; leo = ++leo;
			b.m.BaseProperties.Stamina = stringarray[leo]; leo = ++leo;
			b.m.BaseProperties.MeleeSkill = stringarray[leo]; leo = ++leo;
			b.m.BaseProperties.RangedSkill = stringarray[leo]; leo = ++leo;
			b.m.BaseProperties.MeleeDefense = stringarray[leo]; leo = ++leo;
			b.m.BaseProperties.RangedDefense = stringarray[leo]; leo = ++leo;
			b.m.BaseProperties.Initiative = stringarray[leo]; leo = ++leo;
			b.m.BaseProperties.DailyWage = stringarray[leo]; leo = ++leo;
			b.m.BaseProperties.DailyFood = stringarray[leo]; leo = ++leo;
			b.m.Name = stringarray[leo]; leo = ++leo;
			b.m.Title = stringarray[leo]; leo = ++leo;
			b.setHitpointsPct(this.Math.maxf(0.0, stringarray[leo])); leo = ++leo;
			b.m.XP = stringarray[leo]; leo = ++leo;
			//------------------------------------------------------------------------------------------------
			//entity.nut - flags - fuck them
			//skill container
			local skillz = b.getSkills();
			skillz.m.IsUpdating = true;
			local numSkills = stringarray[leo]; leo = ++leo;
			foreach( skill in skillz.m.Skills )
			{
				if (skill.isType(this.Const.SkillType.Background) || skill.isType(this.Const.SkillType.Trait) || skill.isType(this.Const.SkillType.Perk) || skill.isType(this.Const.SkillType.PermanentInjury) || skill.isType(this.Const.SkillType.TemporaryInjury))
				{
					if (!skill.isType(this.Const.SkillType.Special) && !skill.isType(this.Const.SkillType.Active) && (!skill.isType(this.Const.SkillType.StatusEffect) || (skill.isType(this.Const.SkillType.StatusEffect) && skill.isType(this.Const.SkillType.Perk)) || (skill.isType(this.Const.SkillType.StatusEffect) && skill.isType(this.Const.SkillType.Trait))) && 
					!skill.isType(this.Const.SkillType.Item)) //!skill.isType(this.Const.SkillType.Racial) && 
					{
						skill.removeSelf();
					}
				}
			}
			b.getFlags().set("ArenaFights", 0); 
			b.getFlags().set("ArenaFightsWon", 0); 
			for( local i = 0; i < numSkills; i = ++i )
			{
				//this.logDebug("leo "+stringarray[leo]);
				local skill = this.new(stringarray[leo]); leo = ++leo;
				//skill.nut
				skill.m.IsNew = stringarray[leo]; leo = ++leo;
				if (skill.isType(this.Const.SkillType.Background) && skill.m.ID != "trait.legend_intensive_training") //who thought it was a good idea?
				{
					skill.m.Description = stringarray[leo]; leo = ++leo;
					skill.m.RawDescription = stringarray[leo]; leo = ++leo;
					skill.m.Level = stringarray[leo]; leo = ++leo;
					skill.m.DailyCostMult = stringarray[leo]; leo = ++leo;
					//LEGENDS
					local isfemale = stringarray[leo]; leo = ++leo;
					if (isfemale){skill.addBackgroundType(this.Const.BackgroundType.Female); skill.setGender(1);}
					else{skill.setGender(0);}
					local isconverted = stringarray[leo]; leo = ++leo;
					if (isconverted){skill.addBackgroundType(this.Const.BackgroundType.ConvertedCultist);}
					skill.m.CustomPerkTree = [];
					local numRows = stringarray[leo]; leo = ++leo;
					for( local rr = 0; rr < numRows; rr = rr )
					{	local numPerks = stringarray[leo]; leo = ++leo;
						local perks = [];
						for( local j = 0; j < numPerks; j = j )
						{	perks.push(stringarray[leo]); leo = ++leo;
							j = ++j;}
						skill.m.CustomPerkTree.push(perks);
						rr = ++rr;
					}
					if (skill.m.CustomPerkTree != []){skill.buildPerkTree();} //if (skill.m.CustomPerkTree != null)
				}
				if (skill.m.ID == "perk.gifted") {skill.m.IsApplied = true;}
				//LEGENDS
				if (skill.m.ID == "trait.legend_intensive_training")
				{	skill.m.HitpointsAdded = stringarray[leo]; leo = ++leo;
					skill.m.StaminaAdded = stringarray[leo]; leo = ++leo;
					skill.m.BraveAdded = stringarray[leo]; leo = ++leo;
					skill.m.IniAdded = stringarray[leo]; leo = ++leo;
					skill.m.MatkAdded = stringarray[leo]; leo = ++leo;
					skill.m.RatkAdded = stringarray[leo]; leo = ++leo;
					skill.m.MdefAdded = stringarray[leo]; leo = ++leo;
					skill.m.RdefAdded = stringarray[leo]; leo = ++leo;
					skill.m.BonusXP = stringarray[leo]; leo = ++leo;
					skill.m.TraitGained = stringarray[leo]; leo = ++leo;}
				if (skill.m.ID == "trait.pit_fighter" || skill.m.ID == "trait.arena_fighter" || skill.m.ID == "trait.arena_veteran")	
				{	b.getFlags().set("ArenaFights", stringarray[leo]); leo = ++leo;
					b.getFlags().set("ArenaFightsWon", stringarray[leo]); leo = ++leo;}
				skillz.add(skill);
			}
			skillz.m.IsUpdating = false;
			if (stringarray[leo] != "Finish"){return null}
		}
		
		if (_iesettings.hasLS && LSBBegin != 0)
		{
			if (stringarray[leo] == "Finish" || leo == 1){leo = LSBBegin}
			b.m.LifetimeStats.Kills = stringarray[leo]; leo = ++leo;
			b.m.LifetimeStats.Battles = stringarray[leo]; leo = ++leo;
			b.m.LifetimeStats.BattlesWithoutMe = stringarray[leo]; leo = ++leo;
			b.m.LifetimeStats.MostPowerfulVanquishedType = stringarray[leo]; leo = ++leo;
			b.m.LifetimeStats.MostPowerfulVanquished = stringarray[leo]; leo = ++leo;
			b.m.LifetimeStats.MostPowerfulVanquishedXP = stringarray[leo]; leo = ++leo;
			b.m.LifetimeStats.FavoriteWeapon = stringarray[leo]; leo = ++leo;
			b.m.LifetimeStats.FavoriteWeaponUses = stringarray[leo]; leo = ++leo;
			b.m.LifetimeStats.CurrentWeaponUses = stringarray[leo]; leo = ++leo;
			//LEGENDS
			local lstags = b.m.LifetimeStats.Tags;
			local tagsquantity = stringarray[leo]; leo = ++leo;
			lstags.m = {};
			for( local ctag = 0; ctag < tagsquantity; ctag = ++ctag )
			{	local key = stringarray[leo]; leo = ++leo;
				local value = stringarray[leo]; leo = ++leo;
				lstags.set(key, value);}
			if (stringarray[leo] != "Finish"){return null}
		}
		
		if (_iesettings.hasGS && EqBBegin != 0)
		{
			if (stringarray[leo] == "Finish" || leo == 1){leo = EqBBegin}
			local itemz = b.m.Items;
			itemz.clear();
			//item container
			
			itemz.m.UnlockedBagSlots = b.getSkills().hasSkill("perk.bags_and_belts") ? 4 : 2;
			//itemz.m.UnlockedBagSlots = stringarray[leo]; leo = ++leo;
			local numItems = stringarray[leo]; leo = ++leo;
			for( local i = 0; i < numItems; i = ++i )
			{
				local slotType = stringarray[leo]; leo = ++leo;
				//this.logDebug("leo "+leo+" value "+stringarray[leo]+" id "+curitem.m.ID);
				local curitem = this.new(stringarray[leo]); leo = ++leo;
				local HS = false;
				if ("HiddenString" in curitem.m){HS = true;
				curitem.m.HiddenString = stringarray[leo]; leo = ++leo;}
				//item.nut
				curitem.m.IsToBeRepaired = stringarray[leo]; leo = ++leo;
				curitem.m.Variant = stringarray[leo]; leo = ++leo;
				curitem.m.Condition = stringarray[leo]; leo = ++leo;
				curitem.m.PriceMult = stringarray[leo]; leo = ++leo;
				curitem.m.MagicNumber = stringarray[leo]; leo = ++leo;
				curitem.m.Name = stringarray[leo]; leo = ++leo;
				//LEGENDS
				//curitem.m.OldID = stringarray[leo]; leo = ++leo; //let's see if this works without it
				curitem.m.OldID = curitem.getInstanceID();
				curitem.m.RuneVariant = stringarray[leo]; leo = ++leo;
				curitem.m.IsToBeSalvaged = stringarray[leo]; leo = ++leo;
				curitem.m.IsToBeRepairedQueue = stringarray[leo]; leo = ++leo;
				curitem.m.IsToBeSalvagedQueue = stringarray[leo]; leo = ++leo;
				curitem.m.RuneBonus1 = stringarray[leo]; leo = ++leo;
				curitem.m.RuneBonus2 = stringarray[leo]; leo = ++leo;
				//------------------------------------------------------------------------------------------------
				if(curitem.isItemType(this.Const.Items.ItemType.Ammo) && !curitem.isItemType(this.Const.Items.ItemType.Weapon)) //throwing weapons age gonna be serialized with other weapons
				{curitem.m.Ammo = stringarray[leo]; leo = ++leo;}
				if(curitem.isItemType(this.Const.Items.ItemType.Weapon))
				{	curitem.m.Ammo = stringarray[leo]; leo = ++leo;
					if(curitem.isItemType(this.Const.Items.ItemType.Named) || HS == true)
					{
						curitem.m.ConditionMax = stringarray[leo]; leo = ++leo;
						curitem.m.StaminaModifier = stringarray[leo]; leo = ++leo;
						curitem.m.RegularDamage = stringarray[leo]; leo = ++leo;
						curitem.m.RegularDamageMax = stringarray[leo]; leo = ++leo;
						curitem.m.ArmorDamageMult = stringarray[leo]; leo = ++leo;
						curitem.m.ChanceToHitHead = stringarray[leo]; leo = ++leo;
						curitem.m.ShieldDamage = stringarray[leo]; leo = ++leo;
						curitem.m.AdditionalAccuracy = stringarray[leo]; leo = ++leo;
						curitem.m.DirectDamageAdd = stringarray[leo]; leo = ++leo;
						curitem.m.FatigueOnSkillUse = stringarray[leo]; leo = ++leo;
						curitem.m.AmmoMax = stringarray[leo]; leo = ++leo;}
					curitem.m.Condition = this.Math.minf(curitem.m.ConditionMax, curitem.m.Condition);	
					if(curitem.m.Ammo != 0 && curitem.m.AmmoMax == 0)
					{	curitem.m.AmmoMax = curitem.m.Ammo;	}
					if(curitem.isRuned()){curitem.updateRuneSigil();}
				}
				if(curitem.isItemType(this.Const.Items.ItemType.Shield))
				{	
					if(curitem.isItemType(this.Const.Items.ItemType.Named) || HS == true)
					{	curitem.m.ConditionMax = stringarray[leo]; leo = ++leo;
						curitem.m.StaminaModifier = stringarray[leo]; leo = ++leo;
						curitem.m.MeleeDefense = stringarray[leo]; leo = ++leo;
						curitem.m.RangedDefense = stringarray[leo]; leo = ++leo;
						curitem.m.FatigueOnSkillUse = stringarray[leo]; leo = ++leo;}
					if(curitem.m.ID == "shield.faction_kite_shield" || curitem.m.ID == "shield.faction_heater_shield")
					{	curitem.m.Faction = stringarray[leo]; leo = ++leo;}
					curitem.m.Condition = this.Math.minf(curitem.m.ConditionMax, curitem.m.Condition);
					if(curitem.isRuned()){curitem.updateRuneSigil();}
				}
				local curitemdelegate = curitem[curitem.SuperName];
				local curitemtype = null;
				while (curitemdelegate != null)
				{	if (curitemdelegate.ClassName == "legend_armor") {curitemtype = "legend_armor"; break;}
					else if (curitemdelegate.ClassName == "legend_helmet") {curitemtype = "legend_helmet"; break;}
					else {
						if ("SuperName" in curitemdelegate) {curitemdelegate = curitemdelegate[curitemdelegate.SuperName]}
						else {break}
					}
				}
				if(curitemtype == "legend_helmet")
				{	local count = stringarray[leo]; leo = ++leo;
					curitem.m.Upgrades = [];
					for( local upg = 0; upg < count; upg = upg )
					{	curitem.m.Upgrades.push(null);
						if (!stringarray[leo]){leo = ++leo;}
						else
						{	leo = ++leo;
							local upgr = this.new(stringarray[leo]); leo = ++leo;
							upgr.m.IsToBeRepaired = stringarray[leo]; leo = ++leo;
							upgr.m.Variant = stringarray[leo]; leo = ++leo;
							upgr.m.Condition = stringarray[leo]; leo = ++leo;
							upgr.m.PriceMult = stringarray[leo]; leo = ++leo;
							upgr.m.MagicNumber = stringarray[leo]; leo = ++leo;
							upgr.m.Name = stringarray[leo]; leo = ++leo;
							upgr.m.OldID = curitem.getInstanceID();
							upgr.m.RuneVariant = stringarray[leo]; leo = ++leo;
							upgr.m.IsToBeSalvaged = stringarray[leo]; leo = ++leo;
							upgr.m.IsToBeRepairedQueue = stringarray[leo]; leo = ++leo;
							upgr.m.IsToBeSalvagedQueue = stringarray[leo]; leo = ++leo;
							upgr.m.RuneBonus1 = stringarray[leo]; leo = ++leo;
							upgr.m.RuneBonus2 = stringarray[leo]; leo = ++leo;
							upgr.m.ConditionMax = stringarray[leo]; leo = ++leo;
							upgr.m.StaminaModifier = stringarray[leo]; leo = ++leo;
							local HShu = false;
							if ("HiddenString" in upgr.m){HShu = true;
							upgr.m.HiddenString = stringarray[leo]; leo = ++leo;}
							local upgrdelegate = upgr[upgr.SuperName];
							local upgrtype = null;
							while (upgrdelegate != null)
							{	if (upgrdelegate.ClassName == "legend_named_helmet_upgrade") {upgrtype = "legend_named_helmet_upgrade"; break;}
								else {if("SuperName" in upgrdelegate) {upgrdelegate = upgrdelegate[upgrdelegate.SuperName]}
									else {break}
								}
							}
							if(upgrtype == "legend_named_helmet_upgrade" || HShu == true)
							{	upgr.m.ConditionMax = stringarray[leo]; leo = ++leo;
								upgr.m.StaminaModifier = stringarray[leo]; leo = ++leo;}
							curitem.m.Upgrades[upg] = upgr;
							upgr.updateVariant();
							curitem.m.Upgrades[upg].setArmor(curitem);
						}
						upg = ++upg;
					}
					if(curitem.isItemType(this.Const.Items.ItemType.Named) || HS == true)
					{	curitem.m.ConditionMax = stringarray[leo]; leo = ++leo;
						curitem.m.StaminaModifier = stringarray[leo]; leo = ++leo;}
					curitem.m.Condition = this.Math.minf(curitem.m.ConditionMax, curitem.m.Condition);
					if(curitem.isRuned()){curitem.updateRuneSigil();}
				}
				if(curitemtype == "legend_armor") //for some reason the game serializes CM and SM even for regular armor
				{	curitem.m.ConditionMax = stringarray[leo]; leo = ++leo;
					curitem.m.StaminaModifier = stringarray[leo]; leo = ++leo;
					local count = stringarray[leo]; leo = ++leo;
					curitem.m.Upgrades = [];
					for( local upg = 0; upg < count; upg = upg )
					{	curitem.m.Upgrades.push(null);
						if (!stringarray[leo]){leo = ++leo;}
						else
						{	leo = ++leo;
							local upgr = this.new(stringarray[leo]); leo = ++leo;
							upgr.m.IsToBeRepaired = stringarray[leo]; leo = ++leo;
							upgr.m.Variant = stringarray[leo]; leo = ++leo;
							upgr.m.Condition = stringarray[leo]; leo = ++leo;
							upgr.m.PriceMult = stringarray[leo]; leo = ++leo;
							upgr.m.MagicNumber = stringarray[leo]; leo = ++leo;
							upgr.m.Name = stringarray[leo]; leo = ++leo;
							upgr.m.OldID = curitem.getInstanceID();
							upgr.m.RuneVariant = stringarray[leo]; leo = ++leo;
							upgr.m.IsToBeSalvaged = stringarray[leo]; leo = ++leo;
							upgr.m.IsToBeRepairedQueue = stringarray[leo]; leo = ++leo;
							upgr.m.IsToBeSalvagedQueue = stringarray[leo]; leo = ++leo;
							upgr.m.RuneBonus1 = stringarray[leo]; leo = ++leo;
							upgr.m.RuneBonus2 = stringarray[leo]; leo = ++leo;
							upgr.m.ConditionMax = stringarray[leo]; leo = ++leo;
							upgr.m.StaminaModifier = stringarray[leo]; leo = ++leo;
							if ("HiddenString" in upgr.m){upgr.m.HiddenString = stringarray[leo]; leo = ++leo;}
							if(upgr.m.ID == "legend_armor.cloak_emperor" || upgr.m.ID == "legend_armor.cloak_rich" || upgr.m.ID == "legend_armor.named_tabard" || 
							(upgr.m.ID == "legend_armor.body.legend_as_cloak" && typeof(stringarray[leo]) == "float") || (upgr.m.ID == "legend_armor.body.legend_as_tabard" && typeof(stringarray[leo]) == "float"))
							{upgr.m.BraveryMult = stringarray[leo]; leo = ++leo;}
							else if (upgr.m.ID == "legend_armor.body.legend_as_cloak" || upgr.m.ID == "legend_armor.body.legend_as_tabard")
							{upgr.m.Bravery = stringarray[leo]; leo = ++leo;}
							curitem.m.Upgrades[upg] = upgr;
							upgr.updateVariant();
							curitem.m.Upgrades[upg].setArmor(curitem);
						}
						upg = ++upg;
					}
					curitem.m.Condition = this.Math.minf(curitem.m.ConditionMax, curitem.m.Condition);
				}
				curitem.updateVariant();
				local win = false;
				if (slotType == this.Const.ItemSlot.Bag)
				{win = itemz.addToBag(curitem);}
				else
				{win = itemz.equip(curitem);} //to hell with overflown items
			}
			if (stringarray[leo] != "Finish"){return null}
		} //gear end
		
		result = stringarray[leo];
		return result;
	}
	
	function DyeMyHair( _result )
	{
		local result = 0;
		local brothers = this.World.getPlayerRoster().getAll();
		foreach(charact, value in _result.Color)
		{if (value < 48 || (value > 57 && value < 65) || (value > 90 && value < 97) || value > 122)
			{return "Bad color!";}
		};
		foreach( b in brothers )
		{
			if (b.getID() == _result.BroId)
			{
				if (_result.Type == "Hair"){b.getSprite("hair").Color = this.createColor("#"+_result.Color);}
				if (_result.Type == "Beard"){b.getSprite("beard").Color = this.createColor("#"+_result.Color); 
				b.getSprite("beard_top").Color = this.createColor("#"+_result.Color);}
				b.getSkills().update(); //don't bother with b.updateOverlay()
				result = {
					ImagePath = b.getImagePath(),
				};
				break;
			}
		};
		return result;
	}

				
	function BreditorCalculateSTR( _result )
	{
		local result = "PS: ";
		this.World.State.getPlayer().updateStrength();
		
		local contract = this.new("scripts/contracts/contract").getScaledDifficultyMult() * 100;
		contract = contract.tointeger() *0.01;
		local factionaction = this.new("scripts/factions/faction_action").getScaledDifficultyMult() * 100;
		factionaction = factionaction.tointeger() *0.01;
		result = result + this.World.State.getPlayer().getStrength() + " / " + contract + " / " + factionaction;
		return result;
	}
	
	function MirrorBattle( _result )
	{
/* 		local b = this.World.getPlayerRoster().getAll()[0];
		local report = "Members of b.getSprite('hair').getclass():\n";
		foreach(member, value in b.getSprite("hair").getclass())
		{
			report = report + "member "+member+", type "+typeof(value)+", value "+value+"\n";
			if (typeof(value) == "table" || typeof(value) == "array")
			{
				foreach(kkey, vvalue in value)
				{
					report = report + "__key "+kkey+", type "+typeof(vvalue)+", value "+vvalue+"\n";
					if (typeof(vvalue) == "table" || typeof(vvalue) == "array")
					{
						foreach(kkkey, vvvalue in vvalue)
						{
							report = report + "____key "+kkkey+", type "+typeof(vvvalue)+", value "+vvvalue+"\n";
						}
					}
				}
			}
		}
		this.logDebug(report); */
		
		
 		this.onClose();
		local brothers = this.World.getPlayerRoster().getAll();
		local properties = this.World.State.getLocalCombatProperties(this.World.State.getPlayer().getPos());
		properties.CombatID = "Event";
		properties.Music = this.Const.Music.BanditTracks;
		properties.IsAutoAssigningBases = false;
		properties.Entities = [];
 		foreach( b in brothers )
		{
			local unit = clone this.Const.World.Spawn.Troops.BountyHunter;
			unit.Faction <- this.Const.Faction.Enemy;
			unit.Script = "scripts/entity/tactical/humans/broclone";
			unit.Strength = b.getLevel() * 3;
			unit.Cost = unit.Strength;
			properties.Entities.push(unit);
		} 
		this.World.State.startScriptedCombat(properties, false, true, true); 
	}
/* 				
				 */
	
/* 				local itemz = b.m.Items;
				for( local i = 0; i < this.Const.ItemSlot.COUNT; i = ++i )
				{
					for( local j = 0; j < this.Const.ItemSlotSpaces[i]; j = ++j )
					{
						if (itemz.m.Items[i][j] != null && itemz.m.Items[i][j] != -1)
						{
							local item = itemz.m.Items[i][j];
							if (i == this.Const.ItemSlot.Bag)
							{	itemz.removeFromBag(item);
								itemz.addToBag(item);	}
							else
							{	itemz.unequip(item);
								itemz.equip(item);	}
						}
					}
				} */
	
	function BDUpdateAttributes(_result)
	{
		local result = 0;
		local basestats = {
			Hitpoints = [50,60],
			Bravery = [30,40],
			Stamina = [90,100],
			MeleeSkill = [47,57],
			RangedSkill = [32,42],
			MeleeDefense = [0,5],
			RangedDefense = [0,5],
			Initiative = [100,110]
		};
		local brothers = this.World.getPlayerRoster().getAll();
		foreach( b in brothers )
		{
			if (b.getID() == _result.BroId)
			{
				b.getSkills().update();
				local background = b.getBackground();
				local additionalstats = background.onChangeAttributes();
				result = {
					PerkPoints = b.getPerkPoints(),
					ProfessionPoints = b.getProfessionPoints(),
					Hitpoints = {
						Max = b.getBaseProperties().Hitpoints,
						MaxPlus = b.getHitpointsMax(),
						Talent = b.getTalents()[this.Const.Attributes.Hitpoints],
						BLimit = basestats.Hitpoints[1] + additionalstats.Hitpoints[1],
					},
					Stamina = {
						Max = b.getBaseProperties().Stamina,
						MaxPlus = b.getFatigueMax(),
						Talent = b.getTalents()[this.Const.Attributes.Fatigue],
						BLimit = basestats.Stamina[1] + additionalstats.Stamina[1],
					},
					Initiative = {
						Max = b.getBaseProperties().Initiative,
						MaxPlus = b.getInitiative(),
						Talent = b.getTalents()[this.Const.Attributes.Initiative],
						BLimit = basestats.Initiative[1] + additionalstats.Initiative[1],
					},
					Bravery = {
						Max = b.getBaseProperties().Bravery,
						MaxPlus = b.getBravery(),
						Talent = b.getTalents()[this.Const.Attributes.Bravery],
						BLimit = basestats.Bravery[1] + additionalstats.Bravery[1],
					},
					MeleeSkill = {
						Max = b.getBaseProperties().MeleeSkill,
						MaxPlus = b.m.CurrentProperties.getMeleeSkill(),
						Talent = b.getTalents()[this.Const.Attributes.MeleeSkill],
						BLimit = basestats.MeleeSkill[1] + additionalstats.MeleeSkill[1],
					},
					RangedSkill = {
						Max = b.getBaseProperties().RangedSkill,
						MaxPlus = b.m.CurrentProperties.getRangedSkill(),
						Talent = b.getTalents()[this.Const.Attributes.RangedSkill],
						BLimit = basestats.RangedSkill[1] + additionalstats.RangedSkill[1],
					},
					MeleeDefense = {
						Max = b.getBaseProperties().MeleeDefense,
						MaxPlus = b.m.CurrentProperties.getMeleeDefense(),
						Talent = b.getTalents()[this.Const.Attributes.MeleeDefense],
						BLimit = basestats.MeleeDefense[1] + additionalstats.MeleeDefense[1],
					},
					RangedDefense = {
						Max = b.getBaseProperties().RangedDefense,
						MaxPlus = b.m.CurrentProperties.getRangedDefense(),
						Talent = b.getTalents()[this.Const.Attributes.RangedDefense],
						BLimit = basestats.RangedDefense[1] + additionalstats.RangedDefense[1],
					},
					ActionPoints = b.getActionPointsMax(),
					DailyWage = b.getDailyCost(),
					DailyFood = b.getDailyFood(),
				};
			}
		};
		return result;
	}

	function RequestingPerkData( _result )
	{
		local result = [];
		local r = 0;
		local perkttreeeeee = this.getPerkTrees();
		
		local brothers = this.World.getPlayerRoster().getAll();
		foreach( b in brothers )
		{
			if (b.getID() == _result.BroId)
			{
				local pt = perkttreeeeee[_result.ButOne][_result.ButTwo].Tree;
				foreach( index, arrAdd in pt )
				{
					foreach( _perk in arrAdd )
					{
						local perk = clone this.Const.Perks.PerkDefObjects[_perk];
						if (perk.ID in b.getBackground().m.PerkTreeMap)
						{
							 r = {
								ID = perk.ID,
								Icon = perk.Icon,
							};
						}
						else
						{
							r = {
								ID = perk.ID,
								Icon = perk.IconDisabled,
							};
						}
						result.push(r);
					}
				}
				break;
			}
		};
		return result;
	}
	
	function AddPG( _result )
	{
		local perkttreeeeee = this.getPerkTrees();
		
		local brothers = this.World.getPlayerRoster().getAll();
		foreach( b in brothers )
		{
			if (b.getID() == _result.BroId)
			{
				local category = perkttreeeeee[_result.ButOne];
				this.addPerkGroupToSection(b.getBackground(), category[_result.ButTwo].Tree, category);
				break;
			}
		};
	}

	// adds the perks of a group like addPerkGroup, but each one goes after the last perk of its category in the row instead of at the end
	function addPerkGroupToSection( _background, _tree, _category )
	{
		local section = {};

		foreach (group in _category)
		{
			foreach (row in group.Tree)
			{
				foreach (perk in row)
				{
					section[perk] <- true;
				}
			}
		}

		foreach (index, row in _tree)
		{
			foreach (perk in row)
			{
				if (_background.addPerk(perk, index))
				{
					this.movePerkIntoSection(_background, perk, section);
				}
			}
		}
	}

	// the perk was just added to the end of its row, it is moved behind the last perk of the section in that row
	function movePerkIntoSection( _background, _perk, _section )
	{
		local id = ::Const.Perks.PerkDefObjects[_perk].ID;
		local rowIndex = _background.m.PerkTreeMap[id].Row;
		local customRow = _background.m.CustomPerkTree[rowIndex];
		local last = -1;

		for (local i = customRow.len() - 2; i >= 0; i = --i)
		{
			if (customRow[i] in _section)
			{
				last = i;
				break;
			}
		}

		if (last == -1)
		{
			return;
		}

		customRow.remove(customRow.len() - 1);
		customRow.insert(last + 1, _perk);

		local row = _background.getPerkTree()[rowIndex];
		local def = row.remove(row.len() - 1);
		local afterID = ::Const.Perks.PerkDefObjects[customRow[last]].ID;

		foreach (i, other in row)
		{
			if (other.ID == afterID)
			{
				row.insert(i + 1, def);
				return;
			}
		}

		row.push(def);
	}
	
	function AddPerk( _result )
	{
		local result = null;
		local perkttreeeeee = this.getPerkTrees();
		local brothers = this.World.getPlayerRoster().getAll();
		foreach( b in brothers )
		{
			if (b.getID() == _result.BroId)
			{
				local bg = b.getBackground();
				local pt = perkttreeeeee[_result.ButOne][_result.ButTwo].Tree;
				local counter = 0;
				foreach( index, arrAdd in pt )
				{
					foreach( perkAdd in arrAdd )
					{
						if (counter == _result.PerkId)
						{
							//this.logDebug("countr "+counter+" perkid"+_result.PerkId+" row "+index+" column"+perkAdd);
							local perk = clone this.Const.Perks.PerkDefObjects[perkAdd];
							if (b.getSkills().hasSkill(perk.ID))
							{
								b.getSkills().removeAllByID(perk.ID);
								b.getSkills().collectGarbage(true);
								b.m.PerkPoints +=1;
								b.m.PerkPointsSpent = b.m.PerkPointsSpent - 1;
							}
							if (perk.ID in bg.m.PerkTreeMap)
							{
								foreach (indexkey in bg.getPerkTree())
								{
									for (local i = 0; i < indexkey.len(); i = ++i) //reversing this.getPerkTree()[_row].push(perk);
									{
										if (indexkey[i].ID == perk.ID)
										{
											indexkey.remove(i);
										}
									}
								}
								local cpt = bg.m.CustomPerkTree; //reversing this.m.CustomPerkTree[_row].push(_perk);
								foreach (indexkey in cpt)
								{
									for (local i = 0; i < indexkey.len(); i = ++i)
									{
										if (indexkey[i] == perkAdd)
										{
											indexkey.remove(i);
										}
									}
								}
								local ptm = bg.m.PerkTreeMap; //reversing this.m.PerkTreeMap[perk.ID] <- perk;
								local pid = perk.ID;
								delete ptm[pid];
/* 								local ppid = "perk.colossus";
 								this.logDebug(perk.ID in bg.m.PerkTreeMap);
								this.logDebug(ppid in bg.m.PerkTreeMap);  */
							}
							else
							{
								bg.addPerk(perkAdd, index);
							}
						}
						counter +=1;
					}
				}
				result = 
				{
					PerkPoints = b.getPerkPoints(),
				};
				break;
			}
		};
		return result;
	}
	
	function RemovePG( _result )
	{
		local result = null;
		local perkttreeeeee = this.getPerkTrees();
		local brothers = this.World.getPlayerRoster().getAll();
		foreach( b in brothers )
		{
			if (b.getID() == _result.BroId)
			{
				local bg = b.getBackground();
				// DEL sends the class it shows, DT sends none and clears every class, Leftovers included
				local classes = !("ButOne" in _result) || _result.ButOne == null ? perkttreeeeee : { [_result.ButOne] = perkttreeeeee[_result.ButOne] };
				foreach( pt in classes )
				foreach( tr in pt )
				{
					local perkgroup = tr.Tree;
					foreach( index, arrAdd in perkgroup )
					{
						foreach( perkAdd in arrAdd )
						{
							//this.logDebug("countr "+counter+" perkid"+_result.PerkId+" row "+index+" column"+perkAdd);
							local perk = clone this.Const.Perks.PerkDefObjects[perkAdd];
							if (b.getSkills().hasSkill(perk.ID))
							{
								b.getSkills().removeAllByID(perk.ID);
								b.getSkills().collectGarbage(true);
								if (b.m.PerkPointsSpent > 0) // a perk the bro got for free gives no point back
								{
									b.m.PerkPoints +=1;
									b.m.PerkPointsSpent = b.m.PerkPointsSpent - 1;
								}
							}
							if (perk.ID in bg.m.PerkTreeMap)
							{
/* 								local perktree = bg.getPerkTree()[index]; //reversing this.getPerkTree()[_row].push(perk);
								for (local i = 0; i < perktree.len(); i = ++i)
								{
									if (perktree[i].ID == perk.ID)
									{
										perktree.remove(i);
									}
								} */
								local perktree = bg.getPerkTree(); //reversing this.getPerkTree()[_row].push(perk);
								for (local i = 0; i < perktree.len(); i = ++i)
								{
									for (local k = 0; k < perktree[i].len(); k = ++k)
									{
										if (perktree[i][k].ID == perk.ID)
										{
											perktree[i].remove(k);
										}
									}
								}
/* 								local cpt = bg.m.CustomPerkTree[index]; //reversing this.m.CustomPerkTree[_row].push(_perk);
								for (local i = 0; i < cpt.len(); i = ++i)
								{
									if (cpt[i] == perkAdd)
									{
										cpt.remove(i);
									}
								} */
								local cpt = bg.m.CustomPerkTree; //reversing this.m.CustomPerkTree[_row].push(_perk);
								for (local i = 0; i < cpt.len(); i = ++i)
								{
									for (local k = 0; k < cpt[i].len(); k = ++k)
									{
										if (cpt[i][k] == perkAdd)
										{
											cpt[i].remove(k);
										}
									}
								}
								local ptm = bg.m.PerkTreeMap; //reversing this.m.PerkTreeMap[perk.ID] <- perk;
								local pid = perk.ID;
								delete ptm[pid];
								//this.logDebug(pid+"removed");
							}
						}
					}
				}
				result = 
				{
					PerkPoints = b.getPerkPoints(),
				};
				break;
			}
		};
		return result;
	}
	
	function getBro( _id )
	{
		foreach (bro in this.World.getPlayerRoster().getAll())
		{
			if (bro.getID() == _id)
			{
				return bro;
			}
		}

		return null;
	}

	// the Legends profession branches for the profession buttons: a class per root, a group per step away from that root
	function getProfessionTrees()
	{
		local branches = ::Legends.Professions.Branches;
		local roots = clone ::Legends.Professions.Trees.DefaultProfessionTree[0];
		roots.extend(branches.ExtraRoots);
		local trees = [];

		foreach (root in roots)
		{
			local groups = [];
			local seen = {};
			local current = [root];
			seen[root] <- true;

			while (current.len() != 0)
			{
				groups.push(current);
				local next = [];

				foreach (profession in current)
				{
					if (!(profession in branches.LeadsTo))
					{
						continue;
					}

					foreach (unlocked in branches.LeadsTo[profession])
					{
						if (!(unlocked in seen))
						{
							seen[unlocked] <- true;
							next.push(unlocked);
						}
					}
				}

				current = next;
			}

			trees.push({
				Name = ::Legends.Professions.ProfessionDefObjects[root].Name,
				Groups = groups
			});
		}

		trees.push({
			Name = "Favoured Enemy",
			Groups = [clone branches.FavouredEnemies]
		});
		return trees;
	}

	// what the screen needs for its two profession buttons
	function getProfessionTreeNames()
	{
		local names = [];

		foreach (tree in this.getProfessionTrees())
		{
			names.push({
				Name = tree.Name,
				Groups = tree.Groups.len()
			});
		}

		return names;
	}

	// the professions of the shown group, lit when the bro has learned them
	function RequestingProfessionData( _result )
	{
		local result = [];
		local bro = this.getBro(_result.BroId);

		if (bro == null)
		{
			return result;
		}

		foreach (profession in this.getProfessionTrees()[_result.ButOne].Groups[_result.ButTwo])
		{
			local def = ::Legends.Professions.ProfessionDefObjects[profession];
			result.push({
				ID = def.ID,
				Icon = bro.getSkills().hasSkill(def.ID) ? def.Icon : def.IconDisabled
			});
		}

		return result;
	}

	// teaches the clicked profession, or takes it away when the bro already has it
	function ToggleProfession( _result )
	{
		local bro = this.getBro(_result.BroId);
		local group = this.getProfessionTrees()[_result.ButOne].Groups[_result.ButTwo];

		if (bro == null || _result.ProfessionId >= group.len())
		{
			return;
		}

		local profession = group[_result.ProfessionId];

		if (::Legends.Professions.has(bro, profession))
		{
			::Legends.Professions.remove(bro, profession);
			::Legends.Professions.Branches.prunePlan(bro);
		}
		else
		{
			::Legends.Professions.grant(bro, profession);
		}

		bro.getSkills().update();
	}

	function AddProfessionGroup( _result )
	{
		local bro = this.getBro(_result.BroId);

		if (bro == null)
		{
			return;
		}

		foreach (profession in this.getProfessionTrees()[_result.ButOne].Groups[_result.ButTwo])
		{
			::Legends.Professions.grant(bro, profession);
		}

		bro.getSkills().update();
	}

	function RemoveProfessionClass( _result )
	{
		local bro = this.getBro(_result.BroId);

		if (bro == null)
		{
			return;
		}

		foreach (group in this.getProfessionTrees()[_result.ButOne].Groups)
		{
			foreach (profession in group)
			{
				::Legends.Professions.remove(bro, profession);
			}
		}

		::Legends.Professions.Branches.prunePlan(bro);
		bro.getSkills().update();
	}

	function gimmeperks()
	{
		local perkttreeeeee =
		{
			Weapons = clone this.Const.Perks.WeaponTrees.Tree,
			Armor = clone this.Const.Perks.DefenseTrees.Tree,
			Traits = clone this.Const.Perks.TraitsTrees.Tree,
			Class = clone this.Const.Perks.ClassTrees.Tree,
			Profession = [],
			Magic = clone this.Const.Perks.MagicTrees.Tree,
		};
		//perkttreeeeee.Magic.push(this.Const.Perks.TherianthropyTree); //----------------------------------------------------------------------------------------------------
		perkttreeeeee.Magic.push(this.Const.Perks.ValaRuneMagicTree);
		perkttreeeeee.Magic.push(this.Const.Perks.ValaSpiritMagicTree);
		//perkttreeeeee.Magic.push(this.Const.Perks.AlchemyMagicTree);

		// the Legends weapon and trade trees that are not part of its Class group
		local professions = [
			"ButcherClassTree",
			"ClubClassTree",
			"HammerClassTree",
			"InquisitionClassTree",
			"InventorClassTree",
			"KnifeClassTree",
			"LongswordClassTree",
			"MilitiaClassTree",
			"PickaxeClassTree",
			"PitchforkClassTree",
			"RaiderClassTree",
			"ScytheClassTree",
			"SharpshooterClassTree",
			"ShortbowClassTree",
			"ShovelClassTree",
			"SickleClassTree",
			"SlingClassTree",
			"SpearfisherClassTree",
			"StaffClassTree",
			"WoodaxeClassTree"
		];

		foreach (name in professions)
		{
			if (name in ::Const.Perks)
			{
				perkttreeeeee.Profession.push(::Const.Perks[name]);
			}
		}

		return perkttreeeeee;
	}

	// gimmeperks plus Leftovers, other mods add their own tabs by wrapping gimmeperks
	function getPerkTrees()
	{
		local trees = this.gimmeperks();
		this.addLeftovers(trees);
		return trees;
	}

	// every perk that is in none of the groups goes into Leftovers, seven to a group
	function addLeftovers( _trees )
	{
		local used = {};

		foreach (category in _trees)
		{
			foreach (group in category)
			{
				foreach (row in group.Tree)
				{
					foreach (perk in row)
					{
						used[perk] <- true;
					}
				}
			}
		}

		local rest = [];

		foreach (perk, def in ::Const.Perks.PerkDefObjects)
		{
			if (!(perk in used))
			{
				rest.push(perk);
			}
		}

		rest.sort(@(_a, _b) ::Const.Perks.PerkDefObjects[_a].ID <=> ::Const.Perks.PerkDefObjects[_b].ID);
		_trees.Leftovers <- [];
		local i = 0;

		do
		{
			local group = {
				ID = "Others " + (_trees.Leftovers.len() + 1),
				Descriptions = ["Others"],
				Tree = []
			};

			for (local row = 0; row < 7; row = ++row)
			{
				group.Tree.push(i < rest.len() ? [rest[i]] : []);
				i = ++i;
			}

			_trees.Leftovers.push(group);
		}
		while (i < rest.len());
	}

	// the order of the tabs: the Breditor ones, the ones other mods added, then Leftovers
	function getPerkTreeNames( _trees )
	{
		local names = [];

		foreach (name in ["Weapons", "Armor", "Traits", "Class", "Profession", "Magic"])
		{
			if (name in _trees && _trees[name].len() != 0)
			{
				names.push(name);
			}
		}

		local added = [];

		foreach (name, groups in _trees)
		{
			if (name != "Leftovers" && names.find(name) == null && groups.len() != 0)
			{
				added.push(name);
			}
		}

		added.sort();
		names.extend(added);
		names.push("Leftovers");
		return names;
	}

	// the special traits that are not in the random pool: origins, events, the arena, oaths
	function prepareyourtraits()
	{
		local scripts = [
			"scripts/skills/traits/player_character_trait",
			"scripts/skills/traits/addict_trait",
			"scripts/skills/traits/mad_trait",
			"scripts/skills/traits/old_trait",
			"scripts/skills/traits/arena_pit_fighter_trait",
			"scripts/skills/traits/arena_fighter_trait",
			"scripts/skills/traits/arena_veteran_trait",
			"scripts/skills/traits/legend_arena_champion_trait",
			"scripts/skills/traits/legend_arena_invictus_trait",
			"scripts/skills/traits/glorious_endurance_trait",
			"scripts/skills/traits/glorious_quickness_trait",
			"scripts/skills/traits/glorious_resolve_trait",
			"scripts/skills/traits/cultist_fanatic_trait",
			"scripts/skills/traits/cultist_zealot_trait",
			"scripts/skills/traits/cultist_acolyte_trait",
			"scripts/skills/traits/cultist_disciple_trait",
			"scripts/skills/traits/cultist_chosen_trait",
			"scripts/skills/traits/cultist_prophet_trait",
			"scripts/skills/traits/oath_of_camaraderie_trait",
			"scripts/skills/traits/oath_of_distinction_trait",
			"scripts/skills/traits/oath_of_dominion_trait",
			"scripts/skills/traits/oath_of_endurance_trait",
			"scripts/skills/traits/oath_of_fortification_trait",
			"scripts/skills/traits/oath_of_honor_trait",
			"scripts/skills/traits/oath_of_humility_trait",
			"scripts/skills/traits/oath_of_righteousness_trait",
			"scripts/skills/traits/oath_of_sacrifice_trait",
			"scripts/skills/traits/oath_of_valor_trait",
			"scripts/skills/traits/oath_of_vengeance_trait",
			"scripts/skills/traits/oath_of_wrath_trait",
			"scripts/skills/traits/legend_intensive_training_trait",
			"scripts/skills/traits/legend_cannibalistic_trait",
			"scripts/skills/traits/legend_deathly_spectre_trait",
			"scripts/skills/traits/legend_disciple_of_the_inquisition_trait",
			"scripts/skills/traits/legend_natural_order_trait",
			"scripts/skills/traits/legend_noble_killer_trait",
			"scripts/skills/traits/legend_undead_killer_trait",
			"scripts/skills/traits/legend_united_in_chains_trait",
			"scripts/skills/traits/legend_withering_aura_trait"
		];
		local known = {};
		foreach( tr in ::Const.CharacterTraits )
		{
			known[tr[0]] <- true;
		}

		local ret = [];
		foreach( script in scripts )
		{
			if (::IO.scriptHashByFilename(script) == null)
			{
				continue;
			}

			local id = this.new(script).getID();

			if (id in known)
			{
				continue;
			}

			ret.push([id, script]);
		}

		return ret;
	}
	
 	function prepareyourbgs()
	{
		// every background Legends defines, apart from the animal ones
		local bgs = [];

		foreach (id, def in ::Legends.Backgrounds.LookupMap)
		{
			if (def.Const.find("Horse") != null || def.Const.find("Donkey") != null)
			{
				continue;
			}

			if (::IO.scriptHashByFilename(def.Script) == null)
			{
				continue;
			}

			bgs.push([def.ID, def.Script, def.Icon]);
		}

		bgs.sort(@(_a, _b) _a[0] <=> _b[0]);
		return bgs;
	} 
	
 	function prepareNI() 
	{
		//this.World.Assets.getStash().getFirstEmptySlot()
		local namedstuff =
		{
			CurrentItem = {
				ConditionMax = null,
				StaminaModifier = null,
				MeleeDefense = null,
				RangedDefense = null,
				FatigueOnSkillUse = null,
				RegularDamage = null,
				RegularDamageMax = null,
				ArmorDamageMult = null,
				DirectDamageAdd = null,
				ChanceToHitHead = null,
				ShieldDamage = null,
				AdditionalAccuracy = null,
				AmmoMax = null,
			},
			Items = 
			{
				Weapons = 
				{
					Stats = ["ConditionMax", "StaminaModifier", "RegularDamage", "RegularDamageMax", "ArmorDamageMult", "DirectDamageAdd", "FatigueOnSkillUse", "ChanceToHitHead", "ShieldDamage", "AdditionalAccuracy", "AmmoMax"],
					Ref = "scripts/items/weapons/named/",
					Unwanted = "named_weapon",
					List = [],
				},
				Shields = 
				{
					Stats = ["ConditionMax", "StaminaModifier", "MeleeDefense", "RangedDefense", "FatigueOnSkillUse"],
					Ref = "scripts/items/shields/named/",
					Unwanted = "named_shield",
					List = [],
				},
				Armor = 
				{
					Stats = ["ConditionMax", "StaminaModifier"],
					Ref = "scripts/items/armor/named/",
					Unwanted = "named_armor",
					List = [],
				},
				Helmets = 
				{
					Stats = ["ConditionMax", "StaminaModifier"],
					Ref = "scripts/items/helmets/named/",
					Unwanted = "named_helmet",
					List = [],
				},
				Legendary = 
				{
					//Stats = [],
					List = ["scripts/items/legend_armor/legendary/legend_armor_of_davkul",
					"scripts/items/legend_armor/legendary/legend_emperors_armor",
					"scripts/items/legend_armor/legendary/legend_ijirok_armor",
/* 					"scripts/items/armor/legendary/armor_of_davkul",
					"scripts/items/armor/legendary/emperors_armor",
					"scripts/items/armor/legendary/ijirok_armor", */
					"scripts/items/helmets/legendary/emperors_countenance",
					"scripts/items/helmets/legendary/ijirok_helmet",
					"scripts/items/helmets/legendary/mask_of_davkul",
					"scripts/items/helmets/physician_mask",
					"scripts/items/shields/legendary/gilders_embrace_shield",
					"scripts/items/shields/special/craftable_kraken_shield",
					"scripts/items/weapons/legendary/lightbringer_sword",
					"scripts/items/weapons/legendary/obsidian_dagger",
					"scripts/items/shields/special/craftable_schrat_shield",
					"scripts/items/weapons/legendary/legend_mage_swordstaff",
					"scripts/items/weapons/legend_redback_dagger",
					"scripts/items/weapons/legend_mystic_staff",
					"scripts/items/weapons/legend_staff_vala", //"scripts/items/weapons/legend_slingstaff",
					"scripts/items/weapons/legend_crusader_sword",
					"scripts/items/accessory/legendary/cursed_crystal_skull",
					"scripts/items/accessory/undead_trophy_item",
					"scripts/items/accessory/orc_trophy_item",
					"scripts/items/accessory/goblin_trophy_item",
					"scripts/items/accessory/sergeant_badge_item",
					"scripts/items/accessory/hexen_trophy_item",
					"scripts/items/accessory/legend_demon_banshee_trophy_item",
					"scripts/items/accessory/legend_demonalp_trophy_item",
					"scripts/items/accessory/legend_hexen_leader_trophy_item",
					"scripts/items/accessory/legend_wolfsbane_necklace_item",
					"scripts/items/accessory/heavily_armored_wardog_item",
					"scripts/items/accessory/heavily_armored_warhound_item",
					"scripts/items/accessory/wolf_item",
					"scripts/items/accessory/legend_white_wolf_item",
					"scripts/items/accessory/legend_warbear_item",
					"scripts/items/accessory/falcon_item",
					"scripts/items/special/golden_goose_item",
					"scripts/items/accessory/oathtaker_skull_01_item",
					"scripts/items/accessory/oathtaker_skull_02_item",
					],
				},
				Alchemy = 
				{
					List = ["scripts/items/accessory/antidote_item",
					"scripts/items/accessory/berserker_mushrooms_item",
					"scripts/items/accessory/cat_potion_item",
					"scripts/items/accessory/iron_will_potion_item",
					"scripts/items/accessory/lionheart_potion_item",
					"scripts/items/accessory/night_vision_elixir_item",
					"scripts/items/accessory/poison_item",
					"scripts/items/accessory/spider_poison_item",
					"scripts/items/accessory/recovery_potion_item",
					"scripts/items/misc/miracle_drug_item",
					"scripts/items/misc/anatomist/alp_potion_item",
					"scripts/items/misc/anatomist/ancient_priest_potion_item",
					"scripts/items/misc/anatomist/apotheosis_potion_item",
					"scripts/items/misc/anatomist/direwolf_potion_item",
					"scripts/items/misc/anatomist/fallen_hero_potion_item",
					"scripts/items/misc/anatomist/geist_potion_item",
					"scripts/items/misc/anatomist/goblin_grunt_potion_item",
					"scripts/items/misc/anatomist/goblin_overseer_potion_item",
					"scripts/items/misc/anatomist/goblin_shaman_potion_item",
					"scripts/items/misc/anatomist/hexe_potion_item",
					"scripts/items/misc/anatomist/honor_guard_potion_item",
					"scripts/items/misc/anatomist/hyena_potion_item",
					"scripts/items/misc/anatomist/ifrit_potion_item",
					"scripts/items/misc/anatomist/ijirok_potion_item",
					"scripts/items/misc/anatomist/kraken_potion_item",
					"scripts/items/misc/anatomist/lindwurm_potion_item",
					"scripts/items/misc/anatomist/lorekeeper_potion_item",
					"scripts/items/misc/anatomist/nachzehrer_potion_item",
					"scripts/items/misc/anatomist/necromancer_potion_item",
					"scripts/items/misc/anatomist/necrosavant_potion_item",
					"scripts/items/misc/anatomist/orc_berserker_potion_item",
					"scripts/items/misc/anatomist/orc_warlord_potion_item",
					"scripts/items/misc/anatomist/orc_warrior_potion_item",
					"scripts/items/misc/anatomist/orc_young_potion_item",
					"scripts/items/misc/anatomist/rachegeist_potion_item",
					"scripts/items/misc/anatomist/schrat_potion_item",
					"scripts/items/misc/anatomist/serpent_potion_item",
					"scripts/items/misc/anatomist/skeleton_warrior_potion_item",
					"scripts/items/misc/anatomist/unhold_potion_item",
					"scripts/items/misc/anatomist/webknecht_potion_item",
					"scripts/items/misc/anatomist/wiederganger_potion_item",
					"scripts/items/misc/anatomist/research_notes_beasts_item",
					"scripts/items/misc/anatomist/research_notes_greenskins_item",
					"scripts/items/misc/anatomist/research_notes_legendary_item",
					"scripts/items/misc/anatomist/research_notes_undead_item",
					],
				},
				Misc = 
				{
					List = [],
				},
			},
		};
		
/* 		if (!::Legends.Mod.ModSettings.getSetting("UnlayeredArmor").getValue())
		{ */
		namedstuff.Items.Armor.Ref = "scripts/items/legend_armor/named/";
		namedstuff.Items.Misc.List = ["scripts/items/legend_armor/armor_upgrades/legend_additional_padding_upgrade",
		"scripts/items/legend_armor/armor_upgrades/legend_armor_stollwurm_scales_upgrade",
		"scripts/items/legend_armor/armor_upgrades/legend_armor_white_wolf_pelt_upgrade",
		"scripts/items/legend_armor/armor_upgrades/legend_barbarian_horn_upgrade",
		"scripts/items/legend_armor/armor_upgrades/legend_bone_platings_upgrade",
		"scripts/items/legend_armor/armor_upgrades/legend_direwolf_pelt_upgrade",
		"scripts/items/legend_armor/armor_upgrades/legend_heavy_gladiator_upgrade",
		"scripts/items/legend_armor/armor_upgrades/legend_horn_plate_upgrade",
		"scripts/items/legend_armor/armor_upgrades/legend_hyena_fur_upgrade",
		"scripts/items/legend_armor/armor_upgrades/legend_light_gladiator_upgrade",
		"scripts/items/legend_armor/armor_upgrades/legend_light_padding_replacement_upgrade",
		"scripts/items/legend_armor/armor_upgrades/legend_lindwurm_scales_upgrade",
		"scripts/items/legend_armor/armor_upgrades/legend_protective_runes_upgrade",
		"scripts/items/legend_armor/armor_upgrades/legend_serpent_skin_upgrade",
		"scripts/items/legend_armor/armor_upgrades/legend_unhold_fur_upgrade",
		"scripts/items/legend_armor/armor/legend_armor_hexe_leader_cloak_upgrade",
		"scripts/items/legend_armor/armor/legend_armor_redback_cloak_upgrade",
		];
/* 		}
		else
		{
			namedstuff.Items.Armor.Ref = "scripts/items/armor/named/";
			namedstuff.Items.Misc.List = ["scripts/items/armor_upgrades/additional_padding_upgrade",
			"scripts/items/armor_upgrades/barbarian_horn_upgrade",
			"scripts/items/armor_upgrades/bone_platings_upgrade",
			"scripts/items/armor_upgrades/direwolf_pelt_upgrade",
			"scripts/items/armor_upgrades/heavy_gladiator_upgrade",
			"scripts/items/armor_upgrades/horn_plate_upgrade",
			"scripts/items/armor_upgrades/hyena_fur_upgrade",
			"scripts/items/armor_upgrades/light_gladiator_upgrade",
			"scripts/items/armor_upgrades/light_padding_replacement_upgrade",
			"scripts/items/armor_upgrades/lindwurm_scales_upgrade",
			"scripts/items/armor_upgrades/protective_runes_upgrade",
			"scripts/items/armor_upgrades/serpent_skin_upgrade",
			"scripts/items/armor_upgrades/unhold_fur_upgrade",
			"scripts/items/armor_upgrades/legend_hexe_leader_cloak_upgrade",
			"scripts/items/armor_upgrades/legend_redback_cloak_upgrade",
			"scripts/items/armor_upgrades/legend_stollwurm_scales_upgrade",
			"scripts/items/armor_upgrades/legend_white_wolf_pelt_upgrade",
			];
		} */
		
		foreach(type, value in namedstuff.Items)
		{
			if (type != "Legendary" && type != "Alchemy" && type != "Misc")
			{
				value.List = this.IO.enumerateFiles(value.Ref); //array
				local unwantedind = value.List.find(value.Ref+value.Unwanted);
				if (unwantedind != null)
				{
					value.List.remove(unwantedind)
				}
			}
		}
		
/* 		if (!::Legends.Mod.ModSettings.getSetting("UnlayeredArmor").getValue())
		{ */
		namedstuff.Items.Helmets.List = [
			"scripts/items/legend_helmets/helm/legend_helmet_barbute_named",
			"scripts/items/legend_helmets/helm/legend_helmet_bascinet_named",
			"scripts/items/legend_helmets/helm/legend_helmet_crude_skull_helm",
			"scripts/items/legend_helmets/helm/legend_helmet_dentist_helmet",
			"scripts/items/legend_helmets/helm/legend_helmet_heavy_plate_helm_named",
			"scripts/items/legend_helmets/helm/legend_helmet_heavy_spiked_helm",
			"scripts/items/legend_helmets/helm/legend_helmet_italo_norman_helm_named",
			"scripts/items/legend_helmets/helm/legend_helmet_kettle_helm_named",
			"scripts/items/legend_helmets/helm/legend_helmet_legend_armet_01_named",
			"scripts/items/legend_helmets/helm/legend_helmet_southern_named_conic",
			"scripts/items/legend_helmets/helm/legend_helmet_stag_helm",
			"scripts/items/legend_helmets/helm/legend_helmet_swan_helm",
			"scripts/items/legend_helmets/helm/legend_helmet_tailed_conic",
			"scripts/items/legend_helmets/helm/legend_helmet_wallace_sallet_named",
			"scripts/items/legend_helmets/top/legend_helmet_bascinet_visor_named",
			"scripts/items/legend_helmets/top/legend_helmet_faceplate_full_01_named",
			"scripts/items/legend_helmets/top/legend_helmet_faceplate_full_gold",
			"scripts/items/legend_helmets/top/legend_helmet_faceplate_gold",
			"scripts/items/legend_helmets/top/legend_helmet_faceplate_raised",
			"scripts/items/legend_helmets/top/legend_helmet_golden_helm",
			"scripts/items/legend_helmets/top/legend_helmet_golden_mask",
			"scripts/items/legend_helmets/top/legend_helmet_wallace_sallet_visor_named",
			"scripts/items/legend_helmets/top/legend_helmet_warlock_skull"
		];
		namedstuff.Items.Legendary.List.push("scripts/items/legend_helmets/vanity/legend_helmet_demon_alp_helm");
		namedstuff.Items.Legendary.List.push("scripts/items/legend_helmets/vanity/legend_helmet_jester_hat");
		namedstuff.Items.Legendary.List.push("scripts/items/legend_helmets/vanity/legend_helmet_lindwurm_helm");
		namedstuff.Items.Legendary.List.push("scripts/items/legend_helmets/vanity/legend_helmet_mountain_helm");
		namedstuff.Items.Legendary.List.push("scripts/items/legend_helmets/vanity/legend_helmet_nach_helm");
		namedstuff.Items.Legendary.List.push("scripts/items/legend_helmets/vanity/legend_helmet_redback_helm");
		namedstuff.Items.Legendary.List.push("scripts/items/legend_helmets/vanity/legend_helmet_white_wolf_helm");
		namedstuff.Items.Legendary.List.push("scripts/items/legend_helmets/vanity/legend_helmet_witchhunter_helm");
/*		}
 		else
		{
			namedstuff.Items.Helmets.List.push("scripts/items/helmets/legendary/legend_demonalp_helmet");
			namedstuff.Items.Helmets.List.push("scripts/items/helmets/legendary/legend_redback_helmet");
			namedstuff.Items.Helmets.List.push("scripts/items/helmets/legendary/legend_skin_helmet");
			namedstuff.Items.Helmets.List.push("scripts/items/helmets/legendary/legend_stollwurm_helmet");
			namedstuff.Items.Helmets.List.push("scripts/items/helmets/legendary/legend_white_wolf_helmet");
		} */
		namedstuff.Items.Helmets.List.push("scripts/items/legend_helmets/named/legend_named_warlock_hood");
		
		namedstuff.Items.Armor.List.push("scripts/items/legend_armor/legendary/legend_armor_mountain_named");
		namedstuff.Items.Armor.List.push("scripts/items/legend_armor/legendary/legend_armor_named_warlock_cloak");
		namedstuff.Items.Armor.List.push("scripts/items/legend_armor/legendary/legend_skin_armor");
		namedstuff.Items.Armor.List.push("scripts/items/legend_armor/legendary/legend_lindwurm_armor");
		namedstuff.Items.Armor.List.push("scripts/items/legend_armor/cloth/legend_gambeson_named");
		namedstuff.Items.Armor.List.push("scripts/items/legend_armor/cloth/legend_tunic_noble_named");
		namedstuff.Items.Armor.List.push("scripts/items/legend_armor/chain/legend_armor_hauberk_full_named");
		namedstuff.Items.Armor.List.push("scripts/items/legend_armor/plate/legend_armor_leather_brigandine_named");
		namedstuff.Items.Armor.List.push("scripts/items/legend_armor/plate/legend_armor_leather_jacket_named");
		namedstuff.Items.Armor.List.push("scripts/items/legend_armor/plate/legend_armor_leather_lamellar_heavy_named");
		namedstuff.Items.Armor.List.push("scripts/items/legend_armor/plate/legend_armor_leather_studded_jacket_named");
		namedstuff.Items.Armor.List.push("scripts/items/legend_armor/plate/legend_armor_plate_full_greaves_named");
		namedstuff.Items.Armor.List.push("scripts/items/legend_armor/plate/legend_armor_plate_full_greaves_painted");
		namedstuff.Items.Armor.List.push("scripts/items/legend_armor/plate/legend_armor_scale_coat_named");
		namedstuff.Items.Armor.List.push("scripts/items/legend_armor/plate/legend_southern_named_plates");
		
		
		namedstuff.Items.Shields.List.push("scripts/items/shields/special/legend_craftable_greenwood_schrat_shield");
		namedstuff.Items.Shields.List.push("scripts/items/weapons/named/legend_named_parrying_dagger");
		local bloodydagger = namedstuff.Items.Weapons.List.find("scripts/items/weapons/named/legend_named_parrying_dagger");
		if (bloodydagger != null) {namedstuff.Items.Weapons.List.remove(bloodydagger);}
		local misctherest = ["scripts/items/tents/tent_craft",
		"scripts/items/tents/tent_enchant",
		"scripts/items/tents/tent_fletcher",
		"scripts/items/tents/tent_gather",
		"scripts/items/tents/tent_heal",
		"scripts/items/tents/tent_hunter",
		"scripts/items/tents/tent_repair",
		"scripts/items/tents/tent_scout",
		"scripts/items/tents/tent_scrap",
		"scripts/items/tents/tent_train",
		"scripts/items/misc/unhold_hide_item",
		"scripts/items/misc/vampire_dust_item",
		"scripts/items/tools/smoke_bomb_item",
		"scripts/items/tools/fire_bomb_item",
		"scripts/items/tools/daze_bomb_item",
		"scripts/items/tools/holy_water_item",
		"scripts/items/tools/reinforced_throwing_net",
		"scripts/items/tools/acid_flask_item",
		"scripts/items/accessory/bandage_item",
		"scripts/items/supplies/cured_rations_item",
		];
		namedstuff.Items.Misc.List.extend(misctherest);
		
		// drop every script that no longer exists
		foreach (type, value in namedstuff.Items)
		{
			value.List = value.List.filter(@(_idx, _script) ::IO.scriptHashByFilename(_script) != null);
		}

		return namedstuff;
	} 
	
	function PrintFrontEndReport( _result )
	{
		this.logDebug(_result); 
		//  SQ.call(this.mSQHandle, 'PrintFrontEndReport', "oilala");
		//  SQ.call(self.mSQHandle, 'PrintFrontEndReport', "oilala");
		// this.mSQHandle is a number = # of screen in registerScreens()
	}
	
	function onEntrySelected( _entityID )
	{
/* 		local roster = this.World.getTemporaryRoster();
		roster.clear();
		local temp = roster.create("scripts/entity/tactical/human");
		temp.copySpritesFrom(this.Tactical.getEntityByID(_entityID), [
			"body",
			"head",
			"beard",
			"hair",
			"tattoo_body",
			"beard_top"
		]);
		temp.setDirty(true);
		return temp.getImagePath(); */
	}

};

