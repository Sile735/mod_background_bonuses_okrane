::modBackgroundBonuses <- {
	Version = "1.16.1",
	ID = "backgroundBonuses",
	Name = "Background Bonuses",
};

::modBackgroundBonuses.HooksMod <- ::Hooks.register(::modBackgroundBonuses.ID, ::modBackgroundBonuses.Version, ::modBackgroundBonuses.Name);

::modBackgroundBonuses.HooksMod.queue(">mod_msu", function() {

	::modBackgroundBonuses.Mod <- ::MSU.Class.Mod(::modBackgroundBonuses.ID, ::modBackgroundBonuses.Version, ::modBackgroundBonuses.Name);

	local page = ::modBackgroundBonuses.Mod.ModSettings.addPage("General");
    local function add(elem) {
        page.addElement(elem);
    }
    ::modBackgroundBonuses.conf <- function(name) {
        return ::modBackgroundBonuses.Mod.ModSettings.getSetting(name).getValue();
    }

    add(::MSU.Class.BooleanSetting("forcePerkGroups", false, "Force Perk Groups",
        "If true, backgrounds with bonuses related to specific weapons will always roll that weapon's perk group in reforged (affected backgrounds: Juggler, Shepherd, Carpenter, Fletcher, Pirate)"));

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/adventurous_noble_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Gain ranged defense equal to 10% of resolve."
			});
			return ret;
		}	

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Gain ranged defense equal to 10% of resolve."
			});
			return ret;
		}	

		q.onUpdate = @(__original) function( _properties )
		{
			_properties.RangedDefense += 0.1 * this.getContainer().getActor().getCurrentProperties().getBravery();
			__original( _properties);
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/anatomist_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "All allies regain +1 hitpoints at the start of this unit's turn."
			});
			return ret;
		}	

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "All allies regain +1 hitpoints at the start of this unit's turn."
			});
			return ret;
		}	

		q.onTurnStart = @(__original) function( )
		{
			__original( );
			
			local actor = this.getContainer().getActor();
			local allies = this.Tactical.Entities.getInstancesOfFaction(actor.getFaction());
			this.Tactical.EventLog.log(this.Const.UI.getColorizedEntityName(actor) + " heals all allies for 1 HP.");
			foreach( ally in allies )
			{
				if (!ally.isPlacedOnMap())
				{
					continue;
				}	

				ally.m.Hitpoints = Math.min(ally.getHitpoints() + 1, ally.getHitpointsMax());
			}
		}
	});	

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/apprentice_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Continue gaining stats and perks until level 12."
			});
			return ret;
		}	

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Continue gaining stats and perks until level 12."
			});
			return ret;
		}	

		q.onUpdateLevel = @(__original) function( )
		{
			__original( );
			
			local actor = this.getContainer().getActor();
			local currLevel = actor.getLevel();
			if(actor.getLevel() == 12)
			{
				actor.fillAttributeLevelUpValues(1);
				actor.m.PerkPoints = actor.m.PerkPoints + 1;
			}
		}
	});
	
	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/assassin_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "All dagger attacks ignore 100% of armor."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "All dagger attacks ignore 100% of armor."
			});
			return ret;
		}

		q.onAnySkillUsed = @(__original) function( _skill, _targetEntity, _properties )
		{
			if( _targetEntity != null )
			{
				local weapon = _skill.getItem();
				if(weapon != null && weapon.isItemType(::Const.Items.ItemType.Weapon) && weapon.isWeaponType(::Const.Items.WeaponType.Dagger))
				{
					_properties.DamageDirectMult = 10.0;
				}
			}
			return __original( _skill, _targetEntity, _properties );
		}
	});
	
	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/assassin_southern_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Melee damage has +15% more armor piercing against enemies who are stunned, dazed, distracted, webbed, rooted, or netted."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Melee damage has +15% more armor piercing against enemies who are stunned, dazed, distracted, webbed, rooted, or netted."
			});
			return ret;
		}	

		q.onAnySkillUsed = @(__original) function( _skill, _targetEntity, _properties )
		{
			if( _targetEntity != null )
			{
				if(_skill.isAttack() && !_skill.isRanged() && (_targetEntity.getSkills().hasSkill("effects.stunned") || _targetEntity.getSkills().hasSkill("effects.dazed") || _targetEntity.getSkills().hasSkill("effects.distracted") || _targetEntity.getSkills().hasSkill("effects.rooted") || _targetEntity.getSkills().hasSkill("effects.net")))
				{ 
					_properties.DamageDirectMult += 0.15;
				}
			}
			return __original( _skill, _targetEntity, _properties );
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/barbarian_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Heals for 20% of damage dealt."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Heals for 20% of damage dealt."
			});
			return ret;
		}	

		q.onTargetHit = @(__original) function( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor )
		{
			if(_damageInflictedHitpoints > 0)
			{
				local actor = this.getContainer().getActor();
				if(actor.getHitpoints() < actor.getHitpointsMax())
				{
					actor.setHitpoints(this.Math.min(actor.getHitpointsMax(), actor.getHitpoints() + this.Math.round(_damageInflictedHitpoints * 0.2)));
				}
			}
			return __original( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor );
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/bastard_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Deals 15% increased damage to Noble House enemies."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Deals 15% increased damage to Noble House enemies."
			});
			return ret;
		}	

		q.onAnySkillUsed = @(__original) function( _skill, _targetEntity, _properties )
		{
			if( _targetEntity != null )
			{
				if(_skill.isAttack() && this.Const.EntityType.getDefaultFaction(_targetEntity.getType()) == this.Const.FactionType.NobleHouse)
				{
					_properties.MeleeDamageMult *= 1.15;
					_properties.RangedDamageMult *= 1.15;
				}
			}
			return __original( _skill, _targetEntity, _properties );
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/beast_hunter_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Deals 15% increased damage to beasts."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Deals 15% increased damage to beasts."
			});
			return ret;
		}	

		q.onAnySkillUsed = @(__original) function( _skill, _targetEntity, _properties )
		{
			if( _targetEntity != null )
			{
				if(_skill.isAttack() && (this.Const.EntityType.getDefaultFaction(_targetEntity.getType()) == this.Const.FactionType.Beasts || _targetEntity.getType() == this.Const.EntityType.BarbarianUnhold || _targetEntity.getType() == this.Const.EntityType.BarbarianUnholdFrost ))
				{
					_properties.MeleeDamageMult *= 1.15;
					_properties.RangedDamageMult *= 1.15;
				}
			}
			return __original( _skill, _targetEntity, _properties );
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/beggar_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Gain one extra perk point."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Gain one extra perk point."
			});
			return ret;
		}	

		q.onAdded = @(__original) function( )
		{
			local ret = __original();
			local actor = this.getContainer().getActor();
			actor.m.PerkPoints = actor.m.PerkPoints + 1;

			return ret;
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/belly_dancer_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Deal 5 damage to enemies whenever this character dodges their attack."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Deal 5 damage to enemies whenever this character dodges their attack."
			});
			return ret;
		}	

		q.onMissed = @(__original) function( _attacker, _skill )
		{
			local ret = __original( _attacker, _skill);
			if (!_skill.isAttack() || !_attacker.isAlive() || _attacker.isDying() || _attacker.getFaction() == this.Const.Faction.Player)
			{
				return ret;
			}

			local actor = this.getContainer().getActor();
			local _data = {Actor = actor, Attacker = _attacker};
			::Time.scheduleEvent(::TimeUnit.Virtual, 1, this.damageOnMissed, _data);
			
			return ret;
		}

		q.damageOnMissed <- function(_data)
		{
			local hitInfo = clone this.Const.Tactical.HitInfo;
			hitInfo.DamageRegular = 5;
			hitInfo.DamageArmor = 0.0;
			hitInfo.DamageDirect = 1.0;
			hitInfo.BodyPart = this.Const.BodyPart.Body;
			hitInfo.BodyDamageMult = 1.0;
			hitInfo.FatalityChanceMult = 0.0;
			_data.Attacker.onDamageReceived(_data.Actor, null, hitInfo);
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/bowyer_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Deals +1 additional damage with each tile distant from target."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Deals +1 additional damage with each tile distant from target."
			});
			return ret;
		}	

		q.onUpdate = @(__original) function( _properties )
		{
			if(this.getContainer().getActor().isPlacedOnMap())
			{
				_properties.DamageAdditionalWithEachTile = 1.0;
			}
			__original( _properties);
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/brawler_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Accumulates 50% less fatigue from enemy attacks, whether they hit or miss."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Accumulates 50% less fatigue from enemy attacks, whether they hit or miss."
			});
			return ret;
		}	

		q.onUpdate = @(__original) function( _properties )
		{
			__original( _properties);
			if(this.getContainer().getActor().isPlacedOnMap())
			{
				_properties.FatigueLossOnAnyAttackMult = 0.5;
			}
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/butcher_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Applies one additional stack of bleeding whenever dealing damage, regardless of weapon."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Applies one additional stack of bleeding whenever dealing damage, regardless of weapon."
			});
			return ret;
		}	

		q.onTargetHit = @(__original) function( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor )
		{
			__original( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor );
			
			if( _targetEntity.isAlive() && !_targetEntity.isDying() && _damageInflictedHitpoints >= 1 && !_targetEntity.getCurrentProperties().IsImmuneToBleeding)
			{
				local effect = this.new("scripts/skills/effects/bleeding_effect");
				effect.setDamage(1);
				_targetEntity.getSkills().add(effect);
			}
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/caravan_hand_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Deals 15% increased damage to bandits."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Deals 15% increased damage to bandits."
			});
			return ret;
		}	

		q.onAnySkillUsed = @(__original) function( _skill, _targetEntity, _properties )
		{
			if( _targetEntity != null )
			{
				if(_skill.isAttack() && (this.Const.EntityType.getDefaultFaction(_targetEntity.getType()) == this.Const.FactionType.Bandits || this.Const.EntityType.getDefaultFaction(_targetEntity.getType()) == this.Const.FactionType.OrientalBandits ))
				{
					_properties.MeleeDamageMult *= 1.15;
					_properties.RangedDamageMult *= 1.15;
				}
			}
			return __original( _skill, _targetEntity, _properties );
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/companion_1h_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Increase all stats by +2."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Increase all stats by +2."
			});
			return ret;
		}	

		q.onUpdate = @(__original) function( _properties )
		{
			__original( _properties);
			_properties.Hitpoints += 2;
			_properties.Bravery += 2;
			_properties.Stamina += 2;
			_properties.Initiative += 2;
			_properties.MeleeSkill += 2;
			_properties.RangedSkill += 2;
			_properties.MeleeDefense += 2;
			_properties.RangedDefense += 2;
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/companion_2h_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Increase all stats by +2."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Increase all stats by +2."
			});
			return ret;
		}	

		q.onUpdate = @(__original) function( _properties )
		{
			__original( _properties);
			_properties.Hitpoints += 2;
			_properties.Bravery += 2;
			_properties.Stamina += 2;
			_properties.Initiative += 2;
			_properties.MeleeSkill += 2;
			_properties.RangedSkill += 2;
			_properties.MeleeDefense += 2;
			_properties.RangedDefense += 2;
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/companion_ranged_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Increase all stats by +2."
			});
			return ret;
		}	

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Increase all stats by +2."
			});
			return ret;
		}	

		q.onUpdate = @(__original) function( _properties )
		{
			__original( _properties);
			_properties.Hitpoints += 2;
			_properties.Bravery += 2;
			_properties.Stamina += 2;
			_properties.Initiative += 2;
			_properties.MeleeSkill += 2;
			_properties.RangedSkill += 2;
			_properties.MeleeDefense += 2;
			_properties.RangedDefense += 2;
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/crucified_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "All single-target weapon skills, melee and ranged, have +1 max range."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "All single-target weapon skills, melee and ranged, have +1 max range."
			});
			return ret;
		}	

		q.onUpdate = @(__original) function( _properties )
		{
			local weapon = this.getContainer().getActor().getMainhandItem();
			if(weapon != null && weapon.isItemType(::Const.Items.ItemType.Weapon))
			{
				foreach (skill in weapon.getSkills())
				{
					if(skill.m.IsAOE == false)
					{
						skill.m.MaxRange += 1;
					}
				}
			}
			__original( _properties);
		}
	});
	
	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/cripple_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Gain +2 to all stats for each injury."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Gain +2 to all stats for each injury."
			});
			return ret;
		}	

		q.onUpdate = @(__original) function( _properties )
		{
			local injuries = this.getContainer().getActor().getSkills().query( this.Const.SkillType.Injury | this.Const.SkillType.SemiInjury);
			local numInj = injuries.len();

			_properties.Hitpoints += 2 * numInj;
			_properties.Bravery += 2 * numInj;
			_properties.Stamina += 2 * numInj;
			_properties.Initiative += 2 * numInj;
			_properties.MeleeSkill += 2 * numInj;
			_properties.RangedSkill += 2 * numInj;
			_properties.MeleeDefense += 2 * numInj;
			_properties.RangedDefense += 2 * numInj;

			__original( _properties);
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/crusader_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Deals 30% increased damage to undead."
			});
			return ret;
		}	

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Deals 30% increased damage to undead."
			});
			return ret;
		}	

		q.onAnySkillUsed = @(__original) function( _skill, _targetEntity, _properties )
		{
			if( _targetEntity != null )
			{
				if(_skill.isAttack() && (this.Const.EntityType.getDefaultFaction(_targetEntity.getType()) == this.Const.FactionType.Zombies || this.Const.EntityType.getDefaultFaction(_targetEntity.getType()) == this.Const.FactionType.Undead ))
				{
					_properties.MeleeDamageMult *= 1.3;
					_properties.RangedDamageMult *= 1.3;
				}
			}
			return __original( _skill, _targetEntity, _properties );
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/cultist_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Has a positive morale check upon allies dying."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Has a positive morale check upon allies dying."
			});
			return ret;
		}
		
		q.onUpdate = @(__original) function( _properties )
		{
			__original( _properties );

			_properties.IsAffectedByDyingAllies = false;
		}
		
		q.onOtherActorDeath = @(__original) function( _killer, _victim, _skill, _deathTile, _corpseTile, _fatalityType )
		{
			__original(  _killer, _victim, _skill, _deathTile, _corpseTile, _fatalityType  );
			
			local actor = this.getContainer().getActor();
			if( _victim.isAlliedWith(actor) )
			{
				actor.checkMorale(1, this.Const.Morale.AllyKilledBaseDifficulty);
			}
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/converted_cultist_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Has a positive morale check upon allies dying."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Has a positive morale check upon allies dying."
			});
			return ret;
		}
		
		q.onUpdate = @(__original) function( _properties )
		{
			__original( _properties );

			_properties.IsAffectedByDyingAllies = false;
		}
		
		q.onOtherActorDeath = @(__original) function( _killer, _victim, _skill, _deathTile, _corpseTile, _fatalityType )
		{
			__original(  _killer, _victim, _skill, _deathTile, _corpseTile, _fatalityType  );
			
			local actor = this.getContainer().getActor();
			if( _victim.isAlliedWith(actor) )
			{
				actor.checkMorale(1, this.Const.Morale.AllyKilledBaseDifficulty);
			}
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/daytaler_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Increase base fatigue by 30%. Regain -3 fatigue each turn."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Increase base fatigue by 30%. Regain -3 fatigue each turn."
			});
			return ret;
		}	
	
		q.onUpdate = @(__original) function( _properties )
		{
			local baseStamina = this.getContainer().getActor().getBaseProperties().Stamina;
			_properties.Stamina += baseStamina * 0.3;
			_properties.FatigueRecoveryRate += -3;
			__original( _properties);
		}
	});
	
	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/deserter_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Deals 20% increased damage when wavering, and 40% increased damage when breaking."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Deals 20% increased damage when wavering, and 40% increased damage when breaking."
			});
			return ret;
		}	

		q.onUpdate = @(__original) function( _properties )
		{
			if(this.getContainer().getActor().isPlacedOnMap())
			{
				local actor = this.getContainer().getActor();
				if (actor.getMoraleState() == this.Const.MoraleState.Wavering) 
				{
					_properties.DamageTotalMult *= 1.2;
				}
				if (actor.getMoraleState() == this.Const.MoraleState.Breaking)
				{
					_properties.DamageTotalMult *= 1.4;
				}
			}
			__original( _properties);
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/disowned_noble_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			local tooltipText = "";
			if (this.World.Assets.getOrigin().getID() != "scenario.anatomists")
			{
				tooltipText = "The effects of a positive morale state are twice as strong. The effects of negative morale states are 50% more potent.";
			}
			else
			{
				tooltipText = "The effects of negative morale states are 25% weaker."
			}
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = tooltipText
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			local tooltipText = "";
			if (this.World.Assets.getOrigin().getID() != "scenario.anatomists")
			{
				tooltipText = "The effects of a positive morale state are twice as strong. The effects of negative morale states are 50% more potent.";
			}
			else
			{
				tooltipText = "The effects of negative morale states are 25% weaker."
			}
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = tooltipText
			});
			return ret;
		}	

		q.onUpdate = @(__original) function( _properties )
		{
			if(this.getContainer().getActor().isPlacedOnMap())
			{
				local actor = this.getContainer().getActor();
				if (this.World.Assets.getOrigin().getID() != "scenario.anatomists")
				{
					if (actor.getMoraleState() == this.Const.MoraleState.Confident) 
					{
						_properties.MeleeSkillMult *= 1.1;
						_properties.RangedSkillMult *= 1.1;
						_properties.MeleeDefenseMult *= 1.1;
						_properties.RangedDefenseMult *= 1.1;
					}
					else if (actor.getMoraleState() == this.Const.MoraleState.Wavering)
					{
						_properties.BraveryMult *= 0.95;
						_properties.MeleeSkillMult *= 0.95;
						_properties.RangedSkillMult *= 0.95;
						_properties.MeleeDefenseMult *= 0.95;
						_properties.RangedDefenseMult *= 0.95;
					}
					else if (actor.getMoraleState() == this.Const.MoraleState.Breaking)
					{
						_properties.BraveryMult *= 0.9;
						_properties.MeleeSkillMult *= 0.9;
						_properties.RangedSkillMult *= 0.9;
						_properties.MeleeDefenseMult *= 0.9;
						_properties.RangedDefenseMult *= 0.9;
					}
					else if (actor.getMoraleState() == this.Const.MoraleState.Fleeing)
					{
						_properties.BraveryMult *= 0.85;
						_properties.MeleeSkillMult *= 0.85;
						_properties.RangedSkillMult *= 0.85;
						_properties.MeleeDefenseMult *= 0.85;
						_properties.RangedDefenseMult *= 0.85;
					}
				}
				else
				{
					if (actor.getMoraleState() == this.Const.MoraleState.Wavering)
					{
						_properties.BraveryMult *= 1.025;
						_properties.MeleeSkillMult *= 1.025;
						_properties.RangedSkillMult *= 1.025;
						_properties.MeleeDefenseMult *= 1.025;
						_properties.RangedDefenseMult *= 1.025;
					}
					else if (actor.getMoraleState() == this.Const.MoraleState.Breaking)
					{
						_properties.BraveryMult *= 1.05;
						_properties.MeleeSkillMult *= 1.05;
						_properties.RangedSkillMult *= 1.05;
						_properties.MeleeDefenseMult *= 1.05;
						_properties.RangedDefenseMult *= 1.05;
					}
					else if (actor.getMoraleState() == this.Const.MoraleState.Fleeing)
					{
						_properties.BraveryMult *= 1.075;
						_properties.MeleeSkillMult *= 1.075;
						_properties.RangedSkillMult *= 1.075;
						_properties.MeleeDefenseMult *= 1.075;
						_properties.RangedDefenseMult *= 1.075;
					}
				}
			}
			__original( _properties);
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/regent_in_absentia_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			local tooltipText = "";
			if (this.World.Assets.getOrigin().getID() != "scenario.anatomists")
			{
				tooltipText = "Will always be at confident morale.";
			}
			else
			{
				tooltipText = "Always gains the effects of confident morale, and will never be below steady morale."
			}
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = tooltipText
			});
			return ret;
		}	

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			local tooltipText = "";
			if (this.World.Assets.getOrigin().getID() != "scenario.anatomists")
			{
				tooltipText = "Will always be at confident morale.";
			}
			else
			{
				tooltipText = "Always gains the effects of confident morale, and will never be below steady morale."
			}
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = tooltipText
			});
			return ret;
		}	

		q.onUpdate = @(__original) function( _properties )
		{
			__original( _properties );

			if(this.getContainer().getActor().isPlacedOnMap())
			{
				local actor = this.getContainer().getActor();
				if (this.World.Assets.getOrigin().getID() != "scenario.anatomists")
				{
					actor.setMoraleState(this.Const.MoraleState.Confident);
				}
				else
				{
					actor.setMoraleState(this.Const.MoraleState.Steady);
					_properties.MeleeSkillMult *= 1.1;
					_properties.RangedSkillMult *= 1.1;
					_properties.MeleeDefenseMult *= 1.1;
					_properties.RangedDefenseMult *= 1.1;
				}
			}
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/eunuch_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Immune to charm, fear, and other mental effects."
			});
			return ret;
		}	

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Immune to charm, fear, and other mental effects."
			});
			return ret;
		}	

		q.onUpdate = @(__original) function( _properties )
		{
			__original( _properties );

			if(this.getContainer().getActor().isPlacedOnMap())
			{
				_properties.MoraleCheckBraveryMult[this.Const.MoraleCheckType.MentalAttack] = 1000.0;
			}
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/executioner_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Any hit that deals HP damage and leaves the enemy below 10% max HP will kill with a fatality."
			});
			return ret;
		}	

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Any hit that deals HP damage and leaves the enemy below 10% max HP will kill with a fatality."
			});
			return ret;
		}	

		q.onTargetHit = @(__original) function( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor )
		{
			local ret = __original( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor );
			
			if( _targetEntity.isAlive() && !_targetEntity.isDying() && _damageInflictedHitpoints >= 1 && _targetEntity.getHitpointsPct() < 0.1)
			{
				local actor = this.getContainer().getActor();
				local _data = {Actor = actor, Target = _targetEntity};
				::Time.scheduleEvent(::TimeUnit.Virtual, 1, this.damageExecute, _data);
			}
			return ret;
		}

		q.damageExecute <- function(_data)
		{
			local hitInfo = clone this.Const.Tactical.HitInfo;
			hitInfo.DamageRegular = 1000;
			hitInfo.DamageArmor = 0.0;
			hitInfo.DamageDirect = 1.0;
			hitInfo.BodyPart = this.Const.BodyPart.Body;
			hitInfo.BodyDamageMult = 1.0;
			hitInfo.FatalityChanceMult = 1000.0;
			_data.Target.onDamageReceived(_data.Actor, null, hitInfo);
		}
	});

	if( ::mods_getRegisteredMod("mod_reforged") == null )
	{
		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/farmhand_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Increases base fatigue by 10%. Gain +10% chance to hit with pitchforks and 5% with hooked blades."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Increases base fatigue by 10%. Gain +10% chance to hit with pitchforks and 5% with hooked blades."
				});
				return ret;
			}	

			q.onUpdate = @(__original) function( _properties )
			{
				local baseStamina = this.getContainer().getActor().getBaseProperties().Stamina;
				_properties.Stamina += baseStamina * 0.1;
				__original( _properties);
			}

			q.onAnySkillUsed = @(__original) function( _skill, _targetEntity, _properties )
			{
				__original(_skill, _targetEntity, _properties);	

				local weapon = _skill.getItem();
				if (weapon != null)
				{
					if (weapon.getID() == "weapon.pitchfork")
					{
						_properties.MeleeSkill += 10;
					}
					else if(weapon.getID() == "weapon.hooked_blade")
					{
						_properties.MeleeSkill += 5;
					}
				}
			}
		});
	}
	else
	{
		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/farmhand_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Increases base fatigue by 10%."
				});
				return ret;
			}	

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Increases base fatigue by 10%."
				});
				return ret;
			}	

			q.onUpdate = @(__original) function( _properties )
			{
				local baseStamina = this.getContainer().getActor().getBaseProperties().Stamina;
				_properties.Stamina += baseStamina * 0.1;
				__original( _properties);
			}
		});
	}

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/fisherman_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Can throw nets for 0 ap."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Can throw nets for 0 ap."
			});
			return ret;
		}	

		q.onAfterUpdate = @(__original) function( _properties )
		{
			__original( _properties );
			
			local netThrow = this.getContainer().getSkillByID("actives.throw_net");
			if(netThrow != null)
			{
				netThrow.m.ActionPointCost = 0;
			}
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/flagellant_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Has a positive morale check upon taking damage."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Has a positive morale check upon taking damage."
			});
			return ret;
		}
		
		q.onUpdate = @(__original) function( _properties )
		{
			__original( _properties );

			_properties.IsAffectedByLosingHitpoints = false;
		}
		
		q.onDamageReceived = @(__original) function( _attacker, _damageHitpoints, _damageArmor )
		{
			__original( _attacker, _damageHitpoints, _damageArmor );
			
			local actor = this.getContainer().getActor();
			actor.checkMorale(1, this.Const.Morale.OnHitBaseDifficulty);
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/monk_turned_flagellant_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Gain % bonus damage equal to % health lost."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Gain % bonus damage equal to % health lost."
			});
			return ret;
		}	

		q.onUpdate = @(__original) function( _properties )
		{
			local actor = this.getContainer().getActor();
			local pct = 1 - actor.getHitpointsPct();
			if (pct > 0)
			{
				_properties.DamageTotalMult *= 1 + pct;
			}
			__original( _properties);
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/gambler_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Roll the dice upon leveling. On a 1, stats increase by 1. On a 2-5, stats increase normally. On a 6, stats increase by maximum values +1."
			});
			return ret;
		}	

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Roll the dice upon leveling. On a 1, stats increase by 1. On a 2-5, stats increase normally. On a 6, stats increase by maximum values +1."
			});
			return ret;
		}	

		q.onUpdateLevel = @(__original) function( )
		{
			__original( );
			
			local actor = this.getContainer().getActor();
			local currLevel = actor.getLevel();
			if(currLevel <= 11)
			{	
				local num = Math.rand(1, 6);
				if( num == 1)
				{
					for(local i = 0; i != this.Const.Attributes.COUNT; i = ++i)
					{
						if(actor.m.Attributes[i].len() >= actor.m.LevelUps)
						{
							actor.m.Attributes[i].remove(actor.m.LevelUps - 1);
							actor.m.Attributes[i].insert(actor.m.LevelUps - 1, 1);
						}
					}
				}
				if( num == 6 )
				{
					for(local i = 0; i != this.Const.Attributes.COUNT; i = ++i)
					{
						if(actor.m.Attributes[i].len() >= actor.m.LevelUps)
						{
							actor.m.Attributes[i].remove(actor.m.LevelUps - 1);
							actor.m.Attributes[i].insert(actor.m.LevelUps - 1, this.Const.AttributesLevelUp[i].Max + (actor.m.Talents[i] >= 2 ? 1 : 0) + 1);
						}
					}
				}
			}
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/gladiator_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Gain 0.3% bonus damage in melee for each other unit, ally and enemy, not currently engaged in melee."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Gain 0.3% bonus damage in melee for each other unit, ally and enemy, not currently engaged in melee."
			});
			return ret;
		}	

		q.onUpdate = @(__original) function( _properties )
		{			
			if(this.getContainer().getActor().isPlacedOnMap())
			{
				local actor = this.getContainer().getActor();
				local watchers = 0;
				local units = this.Tactical.Entities.getAllInstances();
				foreach (faction in units)
				{
					foreach (unit in faction)
					{
						if (unit.getID() == actor.getID() || !unit.isPlacedOnMap())
						{
							continue;
						}
						if(!unit.isEngagedInMelee())
						{
							watchers++;
						}
					}
				}
				_properties.MeleeDamageMult *= 1 + (0.003 * watchers);
			}
			__original( _properties);
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/gravedigger_background", function(q) {
		
		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Gain +1 max fatigue for each ally who has died, up to +30."
			});
			return ret;
		}	

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Gain +1 max fatigue for each ally who has died, up to +30."
			});
			return ret;
		}	

		q.onUpdate = @(__original) function( _properties )
		{
			__original( _properties);
			
			_properties.Stamina += this.getContainer().getActor().m.Flags.get("mod_background_bonuses.GD_alliedDeaths") || 0;
		}

		q.onOtherActorDeath = @(__original) function( _killer, _victim, _skill, _deathTile, _corpseTile, _fatalityType )
		{
			__original(  _killer, _victim, _skill, _deathTile, _corpseTile, _fatalityType  );
			local actor = this.getContainer().getActor();
			local currentDeathsBonus = actor.m.Flags.get("mod_background_bonuses.GD_alliedDeaths") || 0;
			if(_victim.isPlayerControlled() && _fatalityType != ::Const.FatalityType.Unconscious && currentDeathsBonus < 30)
			{
				actor.m.Flags.increment("mod_background_bonuses.GD_alliedDeaths");
			}
		}
		
		q.onAdded = @(__original) function( )
		{
			if( this.m.IsNew )
			{
				this.getContainer().getActor().m.Flags.set("mod_background_bonuses.GD_alliedDeaths", 0);
			}
			return __original( );
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/graverobber_background", function(q) {
		
		q.m.HeadDamageTaken <- 0;
		q.m.BodyDamageTaken <- 0;

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Gain +2 head and body armor for each ally who has died, up to +60."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Gain +2 head and body armor for each ally who has died, up to +60."
			});
			return ret;
		}
		
		q.onCombatStarted = @(__original) function( )
		{
			this.m.HeadDamageTaken = 0;
			this.m.BodyDamageTaken = 0;
			return __original();
		}

		q.onCombatFinished = @(__original) function( )
		{
			this.m.HeadDamageTaken = 0;
			this.m.BodyDamageTaken = 0;
			return __original();
		}

		q.onUpdate = @(__original) function( _properties )
		{
			__original( _properties);

			local alliedDeathsBoost = this.getContainer().getActor().m.Flags.get("mod_background_bonuses.GR_alliedDeaths") || 0;
			_properties.Armor[this.Const.BodyPart.Head] += this.Math.max(0.0, alliedDeathsBoost - this.m.HeadDamageTaken);
			_properties.Armor[this.Const.BodyPart.Body] += this.Math.max(0.0, alliedDeathsBoost - this.m.BodyDamageTaken);
			_properties.ArmorMax[this.Const.BodyPart.Head] += alliedDeathsBoost;
			_properties.ArmorMax[this.Const.BodyPart.Body] += alliedDeathsBoost;
		}

		q.onOtherActorDeath = @(__original) function( _killer, _victim, _skill, _deathTile, _corpseTile, _fatalityType )
		{
			__original(  _killer, _victim, _skill, _deathTile, _corpseTile, _fatalityType  );
			
			local currentDeathsBonus = this.getContainer().getActor().m.Flags.get("mod_background_bonuses.GR_alliedDeaths") || 0;
			if(_victim.isPlayerControlled() && _fatalityType != ::Const.FatalityType.Unconscious && currentDeathsBonus < 60)
			{
				this.getContainer().getActor().m.Flags.increment("mod_background_bonuses.GR_alliedDeaths");
				this.getContainer().getActor().m.Flags.increment("mod_background_bonuses.GR_alliedDeaths");
			}
		}

		q.onBeforeDamageReceived = @(__original) function( _attacker, _skill, _hitInfo, _properties )
		{
			local alliedDeathsBoost = this.getContainer().getActor().m.Flags.get("mod_background_bonuses.GR_alliedDeaths") || 0;
			if (_hitInfo.BodyPart == this.Const.BodyPart.Head && (!this.getContainer().hasSkill("effects.ifrit_potion") || this.getContainer().getSkillByID("effects.ifrit_potion").m.HeadDamageTaken >= 25))
			{
				if (this.m.HeadDamageTaken >= alliedDeathsBoost)
				{
					return;
				}

				_properties.DamageArmorReduction += alliedDeathsBoost - this.m.HeadDamageTaken;
				this.m.HeadDamageTaken += _hitInfo.DamageArmor;
			}
			else if (_hitInfo.BodyPart == this.Const.BodyPart.Body && (!this.getContainer().hasSkill("effects.ifrit_potion") || this.getContainer().getSkillByID("effects.ifrit_potion").m.BodyDamageTaken >= 25))
			{
				if (this.m.BodyDamageTaken >= alliedDeathsBoost )
				{
					return;
				}

				_properties.DamageArmorReduction += alliedDeathsBoost - this.m.BodyDamageTaken;
				this.m.BodyDamageTaken += _hitInfo.DamageArmor;
			}
			return __original( _attacker, _skill, _hitInfo, _properties );
		}
		
		q.onAdded = @(__original) function( )
		{
			if( this.m.IsNew )
			{
				this.getContainer().getActor().m.Flags.set("mod_background_bonuses.GR_alliedDeaths", 0);
			}
			return __original( );
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hedge_knight_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Reduces armor penetrating damage by 10%."
			});
			return ret;
		}	

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Reduces armor penetrating damage by 10%."
			});
			return ret;
		}	

		q.onBeforeDamageReceived = @(__original) function( _attacker, _skill, _hitInfo, _properties )
		{
			if (_attacker != null && _attacker.getID() == this.getContainer().getActor().getID() || _skill == null || !_skill.isAttack() || !_skill.isUsingHitchance())
			{
				return __original( _attacker, _skill, _hitInfo, _properties);;
			}
			_properties.DamageReceivedDirectMult *= 0.9;

			return __original( _attacker, _skill, _hitInfo, _properties);
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/historian_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Has access to perks three tiers higher than this character's level."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Has access to perks three tiers higher than this character's level."
			});
			return ret;
		}	
		
		q.onAdded = @(__original) function( )
		{
			if( this.m.IsNew )
			{
				if( ::mods_getRegisteredMod("mod_dynamic_perks") == null )
				{
					this.getContainer().getActor().m.PerkPointsSpent += 3;
				}
				else
				{
					local level = this.getContainer().getActor().getLevel();
					this.getContainer().getActor().setPerkTier(level + 3);
				}
			}
		
			return __original( );
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/houndmaster_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Can release hounds for 0 ap."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Can release hounds for 0 ap."
			});
			return ret;
		}	

		q.onAfterUpdate = @(__original) function( _properties )
		{
			__original( _properties );
			
			local releaseHounds = this.getContainer().getSkillByID("actives.unleash_wardog");
			if(releaseHounds != null)
			{
				releaseHounds.m.ActionPointCost = 0;
			}
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hunter_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Vision is increased by +2."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Vision is increased by +2."
			});
			return ret;
		}	

		q.onUpdate = @(__original) function( _properties )
		{
			_properties.Vision = _properties.Vision + 2;
			__original( _properties );
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/slave_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Gives +2 max fatigue to each other non-indebted in the party."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Gives +2 max fatigue to each other non-indebted in the party."
			});
			return ret;
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/juggler_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Currently equipped throwing items that use ammo regain 1 ammo each turn."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Currently equipped throwing items that use ammo regain 1 ammo each turn."
			});
			return ret;
		}	

		q.onNewRound = @(__original) function( )
		{
			local ret = __original( );
			local weapon = this.getContainer().getActor().getMainhandItem();
			if (weapon == null || !weapon.isItemType(::Const.Items.ItemType.Weapon) || !weapon.isWeaponType(::Const.Items.WeaponType.Throwing) || weapon.getAmmoMax() == 0)
			{
				return ret;
			}
			weapon.setAmmo(::Math.min(weapon.getAmmoMax(), weapon.getAmmo() + 1));
			this.Tactical.EventLog.log(this.Const.UI.getColorizedEntityName(this.getContainer().getActor()) + " gains one extra ammo.");
			return ret;
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/killer_on_the_run_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Deals an additional +15% damage in melee on hits to the head."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Deals an additional +15% damage in melee on hits to the head."
			});
			return ret;
		}	
		
		q.onAnySkillUsed = @(__original) function( _skill, _targetEntity, _properties )
		{
			if (_skill.isAttack() && !_skill.isRanged())
			{
				_properties.DamageAgainstMult[this.Const.BodyPart.Head] *= 1.15;
			}
			return __original( _skill, _targetEntity, _properties );
		}
	});	

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/kings_guard_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Gains +3 action points each round."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Gains +3 action points each round."
			});
			return ret;
		}	

		q.onUpdate = @(__original) function( _properties )
		{
			__original( _properties);
			
			_properties.ActionPoints += 3;
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/lindwurm_slayer_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Immune to stuns and knockbacks. Deals +30% bonus melee damage to higher leveled enemies."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Immune to stuns and knockbacks. Deals +30% bonus melee damage to higher leveled enemies."
			});
			return ret;
		}	

		q.onUpdate = @(__original) function( _properties )
		{
			if(this.getContainer().getActor().isPlacedOnMap())
			{
				_properties.IsImmuneToStun = true;
				_properties.IsImmuneToKnockBackAndGrab = true;
			}
			__original( _properties);
		}

		q.onAnySkillUsed = @(__original) function( _skill, _targetEntity, _properties )
		{
			if( _targetEntity != null )
			{
				if (_skill.isAttack() && !_skill.isRanged() && this.getContainer().getActor().getXPValue() < _targetEntity.getXPValue())
				{
					_properties.MeleeDamageMult *= 1.3;
				}
			}
			return __original( _skill, _targetEntity, _properties );
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/lumberjack_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Axe skills cost 3 less fatigue."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Axe skills cost 3 less fatigue."
			});
			return ret;
		}	

		q.onAfterUpdate = @(__original) function( _properties )
		{
			__original( _properties );
			
			local weapon = this.getContainer().getActor().getMainhandItem();
			if(weapon != null && weapon.isItemType(::Const.Items.ItemType.Weapon) && weapon.isWeaponType(::Const.Items.WeaponType.Axe))
			{
				foreach (skill in weapon.getSkills())
				{
					skill.m.FatigueCost = skill.m.FatigueCost - 3;
				}
			}
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/manhunter_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Whip skills cost 2 less fatigue and gain +5 chance to hit."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Whip skills cost 2 less fatigue and gain +5 chance to hit."
			});
			return ret;
		}	

		q.onAfterUpdate = @(__original) function( _properties )
		{
			__original( _properties );
			
			local weapon = this.getContainer().getActor().getMainhandItem();
			if(weapon != null && (weapon.getID() == "weapon.battle_whip" || weapon.getID() == "weapon.thorned_whip" || weapon.getID() == "weapon.named_battle_whip"))
			{
				foreach (skill in weapon.getSkills())
				{
					skill.m.FatigueCost = skill.m.FatigueCost - 2;
				}
			}
		}

		q.onAnySkillUsed = @(__original) function( _skill, _targetEntity, _properties )
		{
			local weapon = _skill.getItem();
			if(weapon != null && (weapon.getID() == "weapon.battle_whip" || weapon.getID() == "weapon.thorned_whip" || weapon.getID() == "weapon.named_battle_whip"))
			{
				_properties.MeleeSkill += 5;
			}
			
			return __original( _skill, _targetEntity, _properties );
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/mason_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Base melee defense is increased by 75%. Melee skill is reduced by the same amount."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Base melee defense is increased by 75%. Melee skill is reduced by the same amount."
			});
			return ret;
		}	

		q.onUpdate = @(__original) function( _properties )
		{
			local baseMeleeDef = this.getContainer().getActor().getBaseProperties().MeleeDefense;
			_properties.MeleeDefense += Math.floor(baseMeleeDef * 0.75);
			_properties.MeleeSkill -= Math.floor(baseMeleeDef * 0.75);

			__original( _properties);
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/messenger_background", function(q) {
		
		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Reduces fatigue cost of movement by 50%."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Reduces fatigue cost of movement by 50%."
			});
			return ret;
		}

		q.onUpdate = @(__original) function( _properties )
		{
			if(this.getContainer().getActor().isPlacedOnMap())
			{
				_properties.MovementFatigueCostMult *= 0.5;
			}
			__original( _properties);
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/militia_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Deals 15% increased damage when allies outnumber enemies."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Deals 15% increased damage when allies outnumber enemies."
			});
			return ret;
		}
		
		q.onUpdate = @(__original) function( _properties )
		{
			if(this.getContainer().getActor().isPlacedOnMap())
			{
				local actor = this.getContainer().getActor();
				local numAllies = this.Tactical.Entities.getAlliesNum();
				local numHostiles = this.Tactical.Entities.getHostilesNum();
				if( numAllies > numHostiles )
				{
					_properties.MeleeDamageMult *= 1.15;
					_properties.RangedDamageMult *= 1.15;
				}
			}
			__original( _properties );
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/miller_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Gains HP equal to 25% of max fatigue."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Gains HP equal to 25% of max fatigue."
			});
			return ret;
		}	

		q.onUpdate = @(__original) function( _properties )
		{
			_properties.Hitpoints += Math.floor( _properties.Stamina * 0.25 );
			__original( _properties );
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/miner_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Deals an additional 10% damage to armor."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Deals an additional 10% damage to armor."
			});
			return ret;
		}	

		q.onUpdate = @(__original) function( _properties )
		{
			_properties.DamageArmorMult *= 1.1;
			__original( _properties );
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/minstrel_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Restores +3 fatigue to all allies if wielding a lute at the start of this unit's turn."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Restores +3 fatigue to all allies if wielding a lute at the start of this unit's turn."
			});
			return ret;
		}	

		q.onTurnStart = @(__original) function( )
		{
			__original( );
			
			local actor = this.getContainer().getActor();
			local weapon = actor.getMainhandItem();
			if(weapon != null && weapon.getID() == "weapon.lute")
			{
				this.Sound.play("sounds/enemies/dlc2/hexe_idle_30.wav", this.Const.Sound.Volume.Skill, actor.getPos());
				this.Sound.play("sounds/combat/lute_break_01.wav", this.Const.Sound.Volume.Skill, actor.getPos());
				this.Tactical.EventLog.log("All allies regain 3 fatigue from " + this.Const.UI.getColorizedEntityName(actor) + "'s song!");
				local allies = this.Tactical.Entities.getInstancesOfFaction(actor.getFaction());	
				foreach( ally in allies )
				{
					if (!ally.isPlacedOnMap() || ally.getID() == actor.getID())
					{
						continue;
					}
					ally.setFatigue(Math.max(0, ally.getFatigue() - 3));
				}
			}
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/monk_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Deals 15% increased damage to undead."
			});
			return ret;
		}	

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Deals 15% increased damage to undead."
			});
			return ret;
		}	

		q.onAnySkillUsed = @(__original) function( _skill, _targetEntity, _properties )
		{
			if( _targetEntity != null )
			{
				if(_skill.isAttack() && (this.Const.EntityType.getDefaultFaction(_targetEntity.getType()) == this.Const.FactionType.Zombies || this.Const.EntityType.getDefaultFaction(_targetEntity.getType()) == this.Const.FactionType.Undead ))
				{
					_properties.MeleeDamageMult *= 1.15;
					_properties.RangedDamageMult *= 1.15;
				}
			}
			return __original( _skill, _targetEntity, _properties );
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/pacified_flagellant_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Immune to bleeding."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Immune to bleeding."
			});
			return ret;
		}	

		q.onUpdate = @(__original) function( _properties )
		{
			if(this.getContainer().getActor().isPlacedOnMap())
			{
				_properties.IsImmuneToBleeding = true;
			}
			__original( _properties);
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/nomad_background", function(q) {
		
		q.m.FreeMovementUsed <- false;

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Regain 1 AP and 5 fatigue after the first movement action of each turn."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Regain 1 AP and 5 fatigue after the first movement action of each turn."
			});
			return ret;
		}	

		q.onMovementFinished = @(__original) function( )
		{
			if(this.m.FreeMovementUsed == false)
			{
				local actor = this.getContainer().getActor();
				actor.setActionPoints(this.Math.min(actor.getActionPointsMax(), actor.getActionPoints() + 1));
				actor.setFatigue(this.Math.max(0, actor.getFatigue() - 5));
				this.m.FreeMovementUsed = true;
			}

			return __original( );
		}
		
		q.onCombatStarted = @(__original) function( )
		{
			this.m.FreeMovementUsed = false;
			return __original();
		}

		q.onRoundEnd = @(__original) function( )
		{
			this.m.FreeMovementUsed = false;
			return __original( );
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/paladin_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Boosted stats of this bro's equipped famed weapons are increased by an additional 30% of the boost."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Boosted stats of this bro's equipped famed weapons are increased by an additional 30% of the boost."
			});
			return ret;
		}

		q.onUpdate = @(__original) function( _properties )
		{
			local weapon = this.getContainer().getActor().getMainhandItem();

			if(weapon != null && weapon.isItemType(::Const.Items.ItemType.Named))
			{
				if(weapon.m.BBRegularDamageOrig != null && weapon.m.RegularDamage != weapon.m.BBRegularDamageOrig)
				{
					_properties.DamageRegularMin += (weapon.m.RegularDamage - weapon.m.BBRegularDamageOrig) * 0.3;
					_properties.DamageRegularMax += (weapon.m.RegularDamageMax - weapon.m.BBRegularDamageMaxOrig) * 0.3;
				}
				if(weapon.m.BBDirectDamageAddOrig != null && this.Math.round(weapon.m.BBDirectDamageAddOrig*1000) != this.Math.round(weapon.m.DirectDamageAdd*1000))
				{
					_properties.DamageDirectAdd += (weapon.m.DirectDamageAdd - weapon.m.BBDirectDamageAddOrig) * 0.3;
				}
				if(weapon.m.BBArmorDamageMultOrig != null && this.Math.round(weapon.m.BBArmorDamageMultOrig*1000) != this.Math.round(weapon.m.ArmorDamageMult*1000))
				{
					_properties.DamageArmorMult *= 1 + ((weapon.m.ArmorDamageMult - weapon.m.BBArmorDamageMultOrig) * 0.3);
				}
				if (weapon.m.BBShieldDamageOrig != null && weapon.m.BBShieldDamageOrig != weapon.m.ShieldDamage)
				{
					//can't make use of this one
				}
				if (weapon.m.BBChanceToHitHeadOrig != null && weapon.m.BBChanceToHitHeadOrig != weapon.m.ChanceToHitHead)
				{
					_properties.HitChance[this.Const.BodyPart.Head] += (weapon.m.ChanceToHitHead - weapon.m.BBChanceToHitHeadOrig) * 0.3;
				}
				if (weapon.m.BBAdditionalAccuracyOrig != null && weapon.m.BBAdditionalAccuracyOrig != weapon.m.AdditionalAccuracy)
				{
					_properties.MeleeSkill += (weapon.m.AdditionalAccuracy - weapon.m.BBAdditionalAccuracyOrig) * 0.3;
					_properties.RangedSkill += (weapon.m.AdditionalAccuracy - weapon.m.BBAdditionalAccuracyOrig) * 0.3;
				}
				if (weapon.m.BBStaminaModifierOrig != null && weapon.m.BBStaminaModifierOrig != weapon.m.StaminaModifier)
				{
					_properties.Stamina += (weapon.m.StaminaModifier - weapon.m.BBStaminaModifierOrig) * 0.3;
				}
				if (weapon.m.BBFatigueOnSkillUseOrig != null && weapon.m.BBFatigueOnSkillUseOrig != weapon.m.FatigueOnSkillUse)
				{
					_properties.FatigueOnSkillUse += -1;
				}
				if (weapon.m.BBAmmoOrig != null && weapon.m.BBAmmoOrig != weapon.m.Ammo)
				{
					//can't make use of this one
				}
			}

			__original( _properties);
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/orc_slayer_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Deals 30% increased damage to greenskins."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Deals 30% increased damage to greenskins."
			});
			return ret;
		}	

		q.onAnySkillUsed = @(__original) function( _skill, _targetEntity, _properties )
		{
			if( _targetEntity != null )
			{
				if(_skill.isAttack() && (this.Const.EntityType.getDefaultFaction(_targetEntity.getType()) == this.Const.FactionType.Orcs || this.Const.EntityType.getDefaultFaction(_targetEntity.getType()) == this.Const.FactionType.Goblins ))
				{ 
					_properties.MeleeDamageMult *= 1.3;
					_properties.RangedDamageMult *= 1.3;
				}
			}
			return __original( _skill, _targetEntity, _properties );
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/peddler_background", function(q) {

		q.m.HeadDamageTaken <- 0;
		q.m.BodyDamageTaken <- 0;

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Gain +1 head and body armor per 1000 gold, up to +200."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Gain +1 head and body armor per 1000 gold, up to +200."
			});
			return ret;
		}
		
		q.onCombatStarted = @(__original) function( )
		{
			this.m.HeadDamageTaken = 0;
			this.m.BodyDamageTaken = 0;
			return __original();
		}

		q.onCombatFinished = @(__original) function( )
		{
			this.m.HeadDamageTaken = 0;
			this.m.BodyDamageTaken = 0;
			return __original();
		}

		q.onUpdate = @(__original) function( _properties )
		{
			local currentBoost = Math.floor( this.World.Assets.getMoney() / 1000 );
			if(currentBoost > 200)
			{
				currentBoost = 200;
			}
			_properties.Armor[this.Const.BodyPart.Head] += this.Math.max(0.0, currentBoost - this.m.HeadDamageTaken);
			_properties.Armor[this.Const.BodyPart.Body] += this.Math.max(0.0, currentBoost - this.m.BodyDamageTaken);
			_properties.ArmorMax[this.Const.BodyPart.Head] += currentBoost;
			_properties.ArmorMax[this.Const.BodyPart.Body] += currentBoost;

			__original( _properties);
		}

		q.onBeforeDamageReceived = @(__original) function( _attacker, _skill, _hitInfo, _properties )
		{
			local currentBoost = Math.floor( this.World.Assets.getMoney() / 1000 );
			if(currentBoost > 200)
			{
				currentBoost = 200;
			}
			if (_hitInfo.BodyPart == this.Const.BodyPart.Head && (!this.getContainer().hasSkill("effects.ifrit_potion") || this.getContainer().getSkillByID("effects.ifrit_potion").m.HeadDamageTaken >= 25))
			{
				if (this.m.HeadDamageTaken >= currentBoost)
				{
					return;
				}

				_properties.DamageArmorReduction += currentBoost - this.m.HeadDamageTaken;
				this.m.HeadDamageTaken += _hitInfo.DamageArmor;
			}
			else if (_hitInfo.BodyPart == this.Const.BodyPart.Body && (!this.getContainer().hasSkill("effects.ifrit_potion") || this.getContainer().getSkillByID("effects.ifrit_potion").m.BodyDamageTaken >= 25))
			{
				if (this.m.BodyDamageTaken >= currentBoost )
				{
					return;
				}

				_properties.DamageArmorReduction += currentBoost - this.m.BodyDamageTaken;
				this.m.BodyDamageTaken += _hitInfo.DamageArmor;
			}
			return __original( _attacker, _skill, _hitInfo, _properties );
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/pimp_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "All allies start combat at one higher morale state."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "All allies start combat at one higher morale state."
			});
			return ret;
		}	

		q.onCombatStarted = @(__original) function( )
		{
			__original( );

			local actor = this.getContainer().getActor();
			local allies = this.Tactical.Entities.getInstancesOfFaction(actor.getFaction());
			foreach( ally in allies )
			{
				if (ally.getID() == actor.getID() || !ally.isPlacedOnMap())
				{
					continue;
				}	

				if (ally.getMoraleState() == this.Const.MoraleState.Breaking || ally.getMoraleState() == this.Const.MoraleState.Wavering || ally.getMoraleState() == this.Const.MoraleState.Steady )
				{
					ally.setMoraleState(ally.getMoraleState()+1);
				}
			}
			this.Tactical.EventLog.log("All allies gain morale!");
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/poacher_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Deals 15% increased ranged damage if no allies are adjacent."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Deals 15% increased ranged damage if no allies are adjacent."
			});
			return ret;
		}	
		
		q.onUpdate = @(__original) function( _properties )
		{
			if (this.getContainer().getActor().isPlacedOnMap())
			{
				local actor = this.getContainer().getActor();
				local myTile = actor.getTile();
				local allies = this.Tactical.Entities.getInstancesOfFaction(actor.getFaction());
				local isAlone = true;
				foreach( ally in allies )
				{
					if (ally.getID() == actor.getID() || !ally.isPlacedOnMap())
					{
						continue;
					}	

					if (ally.getTile().getDistanceTo(myTile) <= 1)
					{
						isAlone = false;
						break;
					}
				}
				if(isAlone)
				{
					_properties.RangedDamageMult *= 1.15;
				}
			}
			return __original( _properties);	
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/raider_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Deals 15% increased damage to settlement and caravan factions."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Deals 15% increased damage to settlement and caravan factions."
			});
			return ret;
		}	

		q.onAnySkillUsed = @(__original) function( _skill, _targetEntity, _properties )
		{
			if( _targetEntity != null )
			{
				if(_skill.isAttack() && (this.Const.EntityType.getDefaultFaction(_targetEntity.getType()) == this.Const.FactionType.Settlement || this.Const.EntityType.getDefaultFaction(_targetEntity.getType()) == this.Const.FactionType.TradingCompany ))
				{
					_properties.MeleeDamageMult *= 1.15;
					_properties.RangedDamageMult *= 1.15;
				}
			}
			return __original( _skill, _targetEntity, _properties );
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/ratcatcher_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Can always apply poison for 0 ap. Gain +5 melee skill when using poisoned weapons."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Can always apply poison for 0 ap. Gain +5 melee skill when using poisoned weapons."
			});
			return ret;
		}	

		q.onAfterUpdate = @(__original) function( _properties )
		{
			__original( _properties );
			
			local poisonWeapon = this.getContainer().getSkillByID("actives.coat_with_poison");
			if(poisonWeapon != null)
			{
				poisonWeapon.m.ActionPointCost = 0;
			}
			local spiderPoisonWeapon = this.getContainer().getSkillByID("actives.coat_with_spider_poison");
			if(spiderPoisonWeapon != null)
			{
				spiderPoisonWeapon.m.ActionPointCost = 0;
			}
		}

		q.onUpdate = @(__original) function( _properties )
		{
			if(this.getContainer().getActor().isPlacedOnMap())
			{
				if( this.getContainer().getActor().getSkills().hasSkill("effects.poison_coat") || this.getContainer().getActor().getSkills().hasSkill("effects.spider_poison_coat") )
				{
					_properties.MeleeSkill += 5;
				}
			}
			__original( _properties);
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/refugee_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "-1 ap per tile moved, but fatigue cost of movement is increased by 50%."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "-1 ap per tile moved, but fatigue cost of movement is increased by 50%."
			});
			return ret;
		}	

		q.onUpdate = @(__original) function( _properties )
		{
			if(this.getContainer().getActor().isPlacedOnMap())
			{
				_properties.MovementAPCostAdditional -= 1;
				_properties.MovementFatigueCostMult *= 1.5;
			}
			__original( _properties);
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/retired_soldier_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Immune to 'Overwhelm' effect."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Immune to 'Overwhelm' effect."
			});
			return ret;
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/sellsword_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Increases damage dealt by a percentage equal to 10% of daily wage."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Increases damage dealt by a percentage equal to 10% of daily wage."
			});
			return ret;
		}	

		q.onUpdate = @(__original) function( _properties )
		{
			if(this.getContainer().getActor().isPlacedOnMap())
			{
				local actor = this.getContainer().getActor();
				local dailyWage = actor.getDailyCost();
				_properties.MeleeDamageMult *= 1 + (0.001 * dailyWage);
				_properties.RangedDamageMult *= 1 + (0.001 * dailyWage);
			}
			__original( _properties);
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/servant_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Less likely to be targeted by enemies."
			});
			return ret;
		}	

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Less likely to be targeted by enemies."
			});
			return ret;
		}	

		q.onUpdate = @(__original) function( _properties )
		{
			_properties.TargetAttractionMult *= 0.1;
			__original( _properties);
		}
	});	

	if( ::mods_getRegisteredMod("mod_reforged") == null )
	{
		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/shepherd_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Can use slings in melee range, and slings exert zone of control. Gain +10% chance to hit with slings."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Can use slings in melee range, and slings exert zone of control. Gain +10% chance to hit with slings."
				});
				return ret;
			}

			q.onAnySkillUsed = @(__original) function( _skill, _targetEntity, _properties )
			{
				__original(_skill, _targetEntity, _properties);	
	
				local weapon = _skill.getItem();
				if (weapon != null)
				{
					if (weapon.getID() == "weapon.staff_sling" || weapon.getID() == "weapon.nomad_sling")
					{
						_properties.RangedSkill += 10;
					}
				}
			}
		});
	}
	else
	{
		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/shepherd_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Can use slings in melee range, and slings exert zone of control."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Can use slings in melee range, and slings exert zone of control."
				});
				return ret;
			}	
		});
	}

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/squire_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Gain +1 melee skill per 20 days with the company, up to +30 melee skill."
			});
			return ret;
		}	

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Gain +1 melee skill per 20 days with the company, up to +30 melee skill."
			});
			return ret;
		}	

		q.onUpdate = @(__original) function( _properties )
		{
			local actor = this.getContainer().getActor();
			local hire = actor.getDaysWithCompany();
			local inc = this.Math.floor(hire / 20);
			inc = this.Math.min(inc, 30);
			if (inc >= 1)
			{
				_properties.MeleeSkill += inc;
			}
			__original( _properties);
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/swordmaster_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Has +1% armor piercing for every 5 initiative the user is faster than the target."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Has +1% armor piercing for every 5 initiative the user is faster than the target."
			});
			return ret;
		}	

		q.onAnySkillUsed = @(__original) function( _skill, _targetEntity, _properties )
		{
			if( _targetEntity != null )
			{
				if(_skill.isAttack() && !_skill.isRanged() && this.getContainer().getActor().getInitiative() > _targetEntity.getInitiative())
				{ 
					_properties.DamageDirectMult += 0.01 * Math.floor( (this.getContainer().getActor().getInitiative() - _targetEntity.getInitiative()) / 5 );
				}
			}
			return __original( _skill, _targetEntity, _properties );
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/tailor_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Fully repairs their armor at the end of each battle."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Fully repairs their armor at the end of each battle."
			});
			return ret;
		}	

		q.onCombatFinished = @(__original) function()
		{
			local actor = this.getContainer().getActor();
			local helmet = actor.getItems().getItemAtSlot(this.Const.ItemSlot.Head);
			local armor = actor.getItems().getItemAtSlot(this.Const.ItemSlot.Body);
			if (helmet != null)
			{
				helmet.setArmor(helmet.getArmorMax());
			}
			if (armor != null)
			{
				armor.setArmor(armor.getArmorMax());
			}
			__original();
		}
	});	

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/thief_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Upon dodging a melee attack, has a chance equal to 10% of current initiative to disarm the attacker."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Upon dodging a melee attack, has a chance equal to 10% of current initiative to disarm the attacker."
			});
			return ret;
		}	

		q.onMissed = @(__original) function( _attacker, _skill )
		{
			local ret = __original( _attacker, _skill );
			if (_skill.isRanged() || !_attacker.isAlive() || _attacker.isAlliedWith(this.getContainer().getActor()) || Math.rand(1, 100) > this.getContainer().getActor().getCurrentProperties().Initiative * 0.1)
				return ret;

			local weapon = _attacker.getMainhandItem();
			if (weapon == null)
				return ret;

			local effect = ::new("scripts/skills/effects/disarmed_effect");
			_attacker.getSkills().add(effect);
			if (!effect.isGarbage()) effect.setTurns(2); // if effect wasn't removed during addition

			if (!this.getContainer().getActor().isHiddenToPlayer() && _attacker.getTile().IsVisibleForPlayer)
			{
				::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(this.getContainer().getActor()) + " has disarmed " + ::Const.UI.getColorizedEntityName(_attacker) + " for " + effect.m.TurnsLeft + " turn(s)");
			}
			return ret;
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/vagabond_background", function(q) {
		
		q.m.tilesMovedThisRound <- 0;
		q.m.tileBeforeSkillUsed <- null;

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Gain +5% damage for each tile moved this turn."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Gain +5% damage for each tile moved this turn."
			});
			return ret;
		}

		q.onUpdate = @(__original) function( _properties )
		{
			if(this.getContainer().getActor().isPlacedOnMap())
			{
				local currTile = this.getContainer().getActor().getTile();
				if(currTile != null )
				{
					if(this.m.tileBeforeSkillUsed != null)
					{
						local dist = currTile.getDistanceTo(this.m.tileBeforeSkillUsed);
						if(dist > 0)
						{
							this.m.tilesMovedThisRound += dist;
							this.m.tileBeforeSkillUsed = currTile;
						}
					}
					else
					{
						this.m.tileBeforeSkillUsed = currTile;
					}
				}
				_properties.MeleeDamageMult *= 1 + (this.m.tilesMovedThisRound * 0.05);
				_properties.RangedDamageMult *= 1 + (this.m.tilesMovedThisRound * 0.05);
			}
			__original( _properties);
		}

		q.onRoundEnd = @(__original) function( )
		{
			this.m.tilesMovedThisRound = 0;
			this.m.tileBeforeSkillUsed = this.getContainer().getActor().getTile();
			return __original( );
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/wildman_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Doubles max health when wearing neither head nor body armor."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Doubles max health when wearing neither head nor body armor."
			});
			return ret;
		}	

		q.onUpdate = @(__original) function( _properties )
		{
			local actor = this.getContainer().getActor();
			local bodyt = actor.getItems().getItemAtSlot(this.Const.ItemSlot.Body);
			local headt = actor.getItems().getItemAtSlot(this.Const.ItemSlot.Head);
			if (bodyt == null && headt == null)
			{
				_properties.Hitpoints = _properties.Hitpoints * 2;
			}
			__original( _properties);
		}
	});

	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/witchhunter_background", function(q) {

		q.getGenericTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Gains +1 max range with crossbows."
			});
			return ret;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Gains +1 max range with crossbows."
			});
			return ret;
		}	

		q.onUpdate = @(__original) function( _properties )
		{
			local weapon = this.getContainer().getActor().getMainhandItem();
			if(weapon != null && weapon.isItemType(::Const.Items.ItemType.Weapon) && weapon.isWeaponType(::Const.Items.WeaponType.Crossbow))
			{
				foreach (skill in weapon.getSkills())
				{
					skill.m.MaxRange += 1;
				}
			}
			return __original( _properties);
		}
	});
	
	//hooks into the base character to apply indebted bonus
	::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/character_background", function(q) {	

		q.onUpdate = @(__original) function( _properties )
		{
			local actor = this.getContainer().getActor();
			if(actor.getHireTime() > 0.0 || actor.m.PlaceInFormation < 255)
			{
				if(actor.getBackground() != null && ("getID" in actor.getBackground()) && actor.getBackground().getID() != "background.slave")
				{
					local roster = this.World.getPlayerRoster().getAll()
					foreach( ally in roster )
					{
						local name = ally.getName();
						if (("getBackground" in ally) && ally.getBackground() != null && ally.getBackground().getID() == "background.slave")
						{
							_properties.Stamina += 2;
						}	
					}			
				}
			}
			return __original( _properties );
		}
	});

	//hooks into sling_stone to apply shepherd bonus
	::modBackgroundBonuses.HooksMod.hook("scripts/skills/actives/sling_stone_skill", function(q) {

		q.isUsable = @(__original) function()
		{
			if(this.getContainer().getActor().isPlayerControlled() && ("getBackground" in this.getContainer().getActor()) && this.getContainer().getActor().getBackground() != null && this.getContainer().getActor().getBackground().getID() == "background.shepherd")
			{
				return this.skill.isUsable();
			}
			return __original();
		}	
	});

	//hooks into overwhelmed effect to apply retired soldier bonus
	::modBackgroundBonuses.HooksMod.hook("scripts/skills/effects/overwhelmed_effect", function(q) {

		q.onUpdate = @(__original) function( _properties )
		{
			if(this.getContainer().getActor().isPlayerControlled() && ("getBackground" in this.getContainer().getActor()) && this.getContainer().getActor().getBackground() != null && this.getContainer().getActor().getBackground().getID() == "background.retired_soldier")
			{
				return;
			}
			return __original( _properties );
		}	
	});

	//hooks into skill_container so shepherd slings have ZOC
	::modBackgroundBonuses.HooksMod.hook("scripts/skills/skill_container", function(q) {

		q.getAttackOfOpportunity = @(__original) function()
		{
			local ret = __original();
			local weapon = this.getActor().getMainhandItem();
			if(ret == null && this.getActor().isPlayerControlled() && ("getBackground" in this.getActor()) && this.getActor().getBackground() != null && this.getActor().getBackground().getID() == "background.shepherd" && weapon != null && weapon.isItemType(::Const.Items.ItemType.Weapon) && weapon.isWeaponType(::Const.Items.WeaponType.Sling))
			{
				return this.getSkillByID("actives.sling_stone");
			}
			return ret;
		}
	});

	//hook into named_weapon to apply oathtaker bonus
	::modBackgroundBonuses.HooksMod.hook("scripts/items/weapons/named/named_weapon", function(q) {

		q.m.BBRegularDamageOrig <- null;
		q.m.BBRegularDamageMaxOrig <- null;
		q.m.BBDirectDamageAddOrig <- null;
		q.m.BBArmorDamageMultOrig <- null;
		q.m.BBShieldDamageOrig <- null;
		q.m.BBChanceToHitHeadOrig <- null;
		q.m.BBAdditionalAccuracyOrig <- null;
		q.m.BBStaminaModifierOrig <- null;
		q.m.BBFatigueOnSkillUseOrig <- null;
		q.m.BBAmmoOrig <- null;

		q.randomizeValues = @(__original) function()
		{
			this.m.BBRegularDamageOrig = this.m.RegularDamage;
			this.m.BBRegularDamageMaxOrig = this.m.RegularDamageMax;
			this.m.BBDirectDamageAddOrig = this.m.DirectDamageAdd;
			this.m.BBArmorDamageMultOrig = this.m.ArmorDamageMult;
			this.m.BBShieldDamageOrig = this.m.ShieldDamage;
			this.m.BBChanceToHitHeadOrig = this.m.ChanceToHitHead;
			this.m.BBAdditionalAccuracyOrig = this.m.AdditionalAccuracy;
			this.m.BBStaminaModifierOrig = this.m.StaminaModifier;
			this.m.BBFatigueOnSkillUseOrig = this.m.FatigueOnSkillUse;
			this.m.BBAmmoOrig = this.m.Ammo;
			local ret = __original();
			return ret;
		}
	});

	//hook into artifact_weapon to apply oathtaker bonus
	if( ::mods_getRegisteredMod("mod_camps_and_artifacts") != null )
	{
		::modBackgroundBonuses.HooksMod.hook("scripts/items/weapons/artifact/artifact_weapon", function(q) {

			q.m.BBRegularDamageOrig <- null;
			q.m.BBRegularDamageMaxOrig <- null;
			q.m.BBDirectDamageAddOrig <- null;
			q.m.BBArmorDamageMultOrig <- null;
			q.m.BBShieldDamageOrig <- null;
			q.m.BBChanceToHitHeadOrig <- null;
			q.m.BBAdditionalAccuracyOrig <- null;
			q.m.BBStaminaModifierOrig <- null;
			q.m.BBFatigueOnSkillUseOrig <- null;
			q.m.BBAmmoOrig <- null;

			q.randomizeValues = @(__original) function()
			{
				this.m.BBRegularDamageOrig = this.m.RegularDamage;
				this.m.BBRegularDamageMaxOrig = this.m.RegularDamageMax;
				this.m.BBDirectDamageAddOrig = this.m.DirectDamageAdd;
				this.m.BBArmorDamageMultOrig = this.m.ArmorDamageMult;
				this.m.BBShieldDamageOrig = this.m.ShieldDamage;
				this.m.BBChanceToHitHeadOrig = this.m.ChanceToHitHead;
				this.m.BBAdditionalAccuracyOrig = this.m.AdditionalAccuracy;
				this.m.BBStaminaModifierOrig = this.m.StaminaModifier;
				this.m.BBFatigueOnSkillUseOrig = this.m.FatigueOnSkillUse;
				this.m.BBAmmoOrig = this.m.Ammo;
				local ret = __original();
				return ret;
			}
		});
	}

	if( ::mods_getRegisteredMod("mod_backgrounds_and_events") != null )
	{
		//hooks into fire_handgonne_skill to apply pirate bonus
		::modBackgroundBonuses.HooksMod.hook("scripts/skills/actives/fire_handgonne_skill", function(q) {

			q.isUsable = @(__original) function()
			{
				if(this.getContainer().getActor().isPlayerControlled() && ("getBackground" in this.getContainer().getActor()) && this.getItem().isLoaded() && this.getContainer().getActor().getBackground().getID() == "background.hackflows_pirate")
				{
					return this.skill.isUsable();
				}
				return __original();
			}	
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/arbalester_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "When using crossbows, hits knock targets back one tile."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "When using crossbows, hits knock targets back one tile."
				});
				return ret;
			}

			q.onTargetHit = @(__original) function( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor )
			{
				local ret = __original( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor );
				
				if( _targetEntity.isAlive() && !_targetEntity.isDying() )
				{
					if (_targetEntity.getCurrentProperties().IsImmuneToKnockBackAndGrab || _targetEntity.getCurrentProperties().IsRooted)
					{
						return ret;
					}

					local weapon = _skill.getItem();
					if(weapon != null && weapon.isItemType(::Const.Items.ItemType.Weapon) && weapon.isWeaponType(::Const.Items.WeaponType.Crossbow) && weapon.getID() != "weapon.goblin_crossbow")
					{
						local targetTile = _targetEntity.getTile();
						local actor = this.getContainer().getActor();
						local userTile = actor.getTile();
						local dir = userTile.getDirectionTo(targetTile);
						local knockedTo = null;

						if (targetTile.hasNextTile(dir))
						{
							local knockToTile = targetTile.getNextTile(dir);

							if (knockToTile.IsEmpty && knockToTile.Level - targetTile.Level <= 1)
							{
								knockedTo = knockToTile;
							}
						}
						
						if(knockedTo != null)
						{
							local skills = _targetEntity.getSkills();
							skills.removeByID("effects.shieldwall");
							skills.removeByID("effects.spearwall");
							skills.removeByID("effects.riposte");
							_targetEntity.setCurrentMovementType(this.Const.Tactical.MovementType.Involuntary);

							local damage = this.Math.max(0, this.Math.abs(knockedTo.Level - targetTile.Level) - 1) * this.Const.Combat.FallingDamage;
							
							this.Tactical.getNavigator().teleport(_targetEntity, knockedTo, null, null, true);
							_targetEntity.setHitpoints( Math.max(1, _targetEntity.getHitpoints() - damage) );
							_targetEntity.getSkills().update();
						}
					}
				}
			}	

			q.onAnySkillUsed = @(__original) function( _skill, _targetEntity, _properties )
			{
				if( _targetEntity != null )
				{
					local weapon = _skill.getItem();
					if(weapon != null && weapon.isItemType(::Const.Items.ItemType.Weapon) && weapon.isWeaponType(::Const.Items.WeaponType.Crossbow) )
					{ 
						_properties.DamageDirectMult += 0.2;
					}
				}
				return __original( _skill, _targetEntity, _properties );
			}
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/atilliator_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "An additional 15% of damage from crossbows ignores armor."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "An additional 15% of damage from crossbows ignores armor."
				});
				return ret;
			}	

			q.onAnySkillUsed = @(__original) function( _skill, _targetEntity, _properties )
			{
				if( _targetEntity != null )
				{
					local weapon = _skill.getItem();
					if(weapon != null && weapon.isItemType(::Const.Items.ItemType.Weapon) && weapon.isWeaponType(::Const.Items.WeaponType.Crossbow) )
					{ 
						_properties.DamageDirectMult += 0.15;
					}
				}
				return __original( _skill, _targetEntity, _properties );
			}
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/barkeep_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Cannot receive addict trait. Deals 25% increased damage when drunk."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Cannot receive addict trait. Deals 25% increased damage when drunk."
				});
				return ret;
			}	

			q.onUpdate = @(__original) function( _properties )
			{
				this.getContainer().getActor().getFlags().set("PotionsUsed", 0);
				__original( _properties);
			}

			q.onAnySkillUsed = @(__original) function( _skill, _targetEntity, _properties )
			{
				if( _targetEntity != null && this.getContainer().getActor().getSkills().hasSkill("effects.drunk"))
				{
					_properties.MeleeDamageMult *= 1.25;
					_properties.RangedDamageMult *= 1.25;
				}
				return __original( _skill, _targetEntity, _properties );
			}
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/berserker_background", function(q) {

			q.m.BB_TimesHit <- 0;

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Increase max HP by +2 upon being hit. Bonus lasts until end of battle."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Increase max HP by +2 upon being hit. Bonus lasts until end of battle."
				});
				return ret;
			}
			
			q.onCombatStarted = @(__original) function( )
			{
				this.m.BB_TimesHit = 0;
				return __original();
			}

			q.onDamageReceived = @(__original) function( _attacker, _damageHitpoints, _damageArmor )
			{
				__original( _attacker, _damageHitpoints, _damageArmor );
				this.m.BB_TimesHit += 1;
			}

			q.onCombatFinished = @(__original) function()
			{
				this.m.BB_TimesHit = 0;
				return __original();
			}

			q.onUpdate = @(__original) function( _properties )
			{
				if (this.getContainer().getActor().isPlacedOnMap())
				{
					_properties.Hitpoints += (this.m.BB_TimesHit * 2);
				}
				__original( _properties);
			}
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/blacksmith_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "The company's currently equipped weapons regain +10 durability at the end of combat."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "The company's currently equipped weapons regain +10 durability at the end of combat."
				});
				return ret;
			}	

			q.onCombatFinished = @(__original) function()
			{
				if (this.getContainer().getActor().isPlacedOnMap())
				{
					local roster = this.World.getPlayerRoster().getAll()
					foreach( ally in roster )
					{
						if (ally.isPlacedOnMap())
						{
							local weapon = ally.getMainhandItem();
							if(weapon != null && weapon.isItemType(::Const.Items.ItemType.Weapon) && !weapon.isIndestructible())
							{
								weapon.setCondition( Math.min(weapon.getConditionMax(), weapon.getCondition() + 10) );
							}
						}	
					}
				}

				return __original();
			}
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/bodyguard_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Much more likely to be targeted by enemies."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Much more likely to be targeted by enemies."
				});
				return ret;
			}	

			q.onUpdate = @(__original) function( _properties )
			{
				_properties.TargetAttractionMult *= 1.67;
				__original( _properties);
			}
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/bounty_hunter_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Gain 50 crowns for each kill. Reward is 10x larger for champion kills."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Gain 50 crowns for each kill. Reward is 10x larger for champion kills."
				});
				return ret;
			}	

			q.onOtherActorDeath = @(__original) function( _killer, _victim, _skill, _deathTile, _corpseTile, _fatalityType )
			{
				__original(  _killer, _victim, _skill, _deathTile, _corpseTile, _fatalityType  );
				
				local actor = this.getContainer().getActor();
				if( _killer != null && _killer.getID() == actor.getID() )
				{
					this.spawnIcon("status_effect_159", _deathTile);
					if(_victim.m.IsMiniboss)
					{
						this.World.Assets.setMoney(this.World.Assets.getMoney() + 500);
						this.Tactical.EventLog.log(this.Const.UI.getColorizedEntityName(actor) + " gains the company 500 crowns for killing " + this.Const.UI.getColorizedEntityName(_victim) + ".");
					}
					else
					{
						this.World.Assets.setMoney(this.World.Assets.getMoney() + 50);
						this.Tactical.EventLog.log(this.Const.UI.getColorizedEntityName(actor) + " gains the company 50 crowns for killing " + this.Const.UI.getColorizedEntityName(_victim) + ".");
					}
				}
			}
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/carpenter_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Melee and ranged defense of this unit's equipped shield is increased by 25%, and by 50% when using shieldwall."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Melee and ranged defense of this unit's equipped shield is increased by 25%, and by 50% when using shieldwall."
				});
				return ret;
			}	

			q.onUpdate = @(__original) function( _properties )
			{
				local item = this.getContainer().getActor().getItems().getItemAtSlot(this.Const.ItemSlot.Offhand);
				if(item != null && item.isItemType(this.Const.Items.ItemType.Shield) && item.getCondition() > 0 )
				{
					local mBonus = Math.ceil( item.getMeleeDefense() / 4.0 );
					local rBonus = Math.ceil( item.getRangedDefense() / 4.0 );
					_properties.MeleeDefense += mBonus;
					_properties.RangedDefense += rBonus;

					if(this.getContainer().getActor().getSkills().hasSkill("effects.shieldwall"))
					{
						_properties.MeleeDefense += mBonus;
						_properties.RangedDefense += rBonus;
					}
				}
				__original( _properties);
			}
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/cartographer_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Attacks gain 2% chance to hit with each tile distant from the target."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Attacks gain 2% chance to hit with each tile distant from the target."
				});
				return ret;
			}
			
			q.onAnySkillUsed = @(__original) function( _skill, _targetEntity, _properties )
			{
				local ret = __original( _skill, _targetEntity, _properties );
				if( _targetEntity != null )
				{
					if(_skill.isAttack())
					{
						_properties.HitChanceAdditionalWithEachTile += 2;
					}
				}
				return ret;
			}
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/champion_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Gain +7 to all stats while standing alone: no ally adjacent and at most one ally within 2 tiles (same as Lone Wolf)."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Gain +7 to all stats while standing alone: no ally adjacent and at most one ally within 2 tiles (same as Lone Wolf)."
				});
				return ret;
			}	

			q.onUpdate = @(__original) function( _properties )
			{
				// Changed (local edit): the bonus uses Reforged's Lone Wolf position rule instead of "furthest forward":
				// no ally adjacent, and at most one ally exactly 2 tiles away.
				local actor = this.getContainer().getActor();
				if (actor.isPlacedOnMap() && actor.getTile() != null)
				{
					local isAlone = true;
					local myTile = actor.getTile();
					local alliesAtTwo = 0;
					foreach (ally in ::Tactical.Entities.getInstancesOfFaction(actor.getFaction()))
					{
						if (ally.getID() == actor.getID() || !ally.isPlacedOnMap())
							continue;
						local dist = ally.getTile().getDistanceTo(myTile);
						if (dist == 1)
						{
							isAlone = false;
							break;
						}
						if (dist == 2)
							alliesAtTwo++;
					}
					if (isAlone && alliesAtTwo <= 1)
					{
						_properties.Stamina += 7;
						_properties.Bravery += 7;
						_properties.Initiative += 7;
						_properties.MeleeSkill += 7;
						_properties.RangedSkill += 7;
						_properties.MeleeDefense += 7;
						_properties.RangedDefense += 7;
					}
				}
				__original( _properties);
			}
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/cobbler_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Builds up three less fatigue for each tile traversed."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Builds up three less fatigue for each tile traversed."
				});
				return ret;
			}	

			q.onUpdate = @(__original) function( _properties )
			{
				_properties.MovementFatigueCostAdditional -= 3;
				__original( _properties);
			}
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/con_artist_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Any attack which deals at least 5 HP damage applies the distracted effect."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Any attack which deals at least 5 HP damage applies the distracted effect."
				});
				return ret;
			}	

			q.onTargetHit = @(__original) function( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor )
			{
				__original( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor );
				
				if( _targetEntity.isAlive() && !_targetEntity.isDying() && _damageInflictedHitpoints >= 5 )
				{
					local effect = this.new("scripts/skills/effects/distracted_effect");
					_targetEntity.getSkills().add(effect);
				}
			}
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/cook_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Is immune to fire damage and consumes no food from the stash."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Is immune to fire damage and consumes no food from the stash."
				});
				return ret;
			}	

			q.onUpdate = @(__original) function( _properties )
			{
				_properties.IsImmuneToFire = true;
				_properties.DailyFood = 0.0;
				__original( _properties);
			}
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/dissenter_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Morale checks from attacks made by this unit have a penalty to the target's resolve equal to 10% of this unit's resolve."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Morale checks from attacks made by this unit have a penalty to the target's resolve equal to 10% of this unit's resolve."
				});
				return ret;
			}	

			q.onUpdate = @(__original) function( _properties )
			{
				_properties.ThreatOnHit += _properties.Bravery * 0.1;
				__original( _properties);
			}
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/drifter_background", function(q) {

			q.m.StartTile <- null;
			
			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Gain +3 initiative for each tile distant this unit is from it's tile on battle start, up to +60."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Gain +3 initiative for each tile distant this unit is from it's tile on battle start, up to +60."
				});
				return ret;
			}	

			q.onUpdate = @(__original) function( _properties )
			{
				local actor = this.getContainer().getActor();
				if(actor.isPlacedOnMap() && this.m.StartTile != null)
				{
					local initMult = this.m.StartTile.getDistanceTo(actor.getTile());
					if(initMult > 20)
					{
						initMult = 20;
					}
					_properties.Initiative += 3 * initMult;
				}
				__original( _properties);
			}

			q.onCombatStarted = @(__original) function( )
			{
				if(this.getContainer().getActor().isPlacedOnMap())
				{
					this.m.StartTile = this.getContainer().getActor().getTile();
				}
				return __original();
			}
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/druid_background", function(q) {
			
			q.m.StartTile <- null;
			q.m.BonusUsed <- true;
			
			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "On turn start, gain a bonus depending on the terrain of starting tile."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				local actor = this.getContainer().getActor();
				if(actor.isPlacedOnMap())
				{
					local tile = actor.getTile();
					if(tile.Subtype == this.Const.Tactical.TerrainSubtype.None || tile.Subtype == this.Const.Tactical.TerrainSubtype.DirtRoad || tile.Subtype == this.Const.Tactical.TerrainSubtype.ClayRoad || tile.Subtype == this.Const.Tactical.TerrainSubtype.CobblestoneRoad)
					{
						ret.push({
							id = 10,
							type = "text",
							icon = "ui/icons/special.png",
							text = "No bonus when starting the turn on this terrain."
						});
					}
					else if(tile.Subtype == this.Const.Tactical.TerrainSubtype.Snow || tile.Subtype == this.Const.Tactical.TerrainSubtype.LightSnow)
					{
						ret.push({
							id = 10,
							type = "text",
							icon = "ui/icons/special.png",
							text = "Snow bonus: When starting the turn on this tile, the first attack this turn chills the target on hit."
						});
					}
					else if(tile.Subtype == this.Const.Tactical.TerrainSubtype.MurkyWater || tile.Subtype == this.Const.Tactical.TerrainSubtype.ShallowWater )
					{
						ret.push({
							id = 10,
							type = "text",
							icon = "ui/icons/special.png",
							text = "Water bonus: When starting the turn on this tile, restore 10 HP."
						});
					}
					else if(tile.Subtype == this.Const.Tactical.TerrainSubtype.MoistEarth || tile.Subtype == this.Const.Tactical.TerrainSubtype.PlashyGrass )
					{
						ret.push({
							id = 10,
							type = "text",
							icon = "ui/icons/special.png",
							text = "Swamp bonus: When starting the turn on this tile, the first attack this turn poisons the target on hit."
						});
					}
					else if(tile.Subtype == this.Const.Tactical.TerrainSubtype.Desert )
					{
						ret.push({
							id = 10,
							type = "text",
							icon = "ui/icons/special.png",
							text = "Desert bonus: When starting the turn on this tile, the first attack this turn burns the target tile on hit."
						});
					}
					else if(tile.Subtype == this.Const.Tactical.TerrainSubtype.FlatStone || tile.Subtype == this.Const.Tactical.TerrainSubtype.RoughStone )
					{
						ret.push({
							id = 10,
							type = "text",
							icon = "ui/icons/special.png",
							text = "Rocky bonus: When starting the turn on this tile, the threshold to inflict injuries for this turn is reduced by 50% (stacks with crippling strikes)."
						});
					}
					else if(tile.Subtype == this.Const.Tactical.TerrainSubtype.Forest )
					{
						ret.push({
							id = 10,
							type = "text",
							icon = "ui/icons/special.png",
							text = "Forest bonus: When starting the turn on this tile, the first attack this turn roots the target tile on hit."
						});
					}
					else if(tile.Subtype == this.Const.Tactical.TerrainSubtype.Grassland || tile.Subtype == this.Const.Tactical.TerrainSubtype.Dirt || tile.Subtype == this.Const.Tactical.TerrainSubtype.Steppe || tile.Subtype == this.Const.Tactical.TerrainSubtype.DrySteppe || tile.Subtype == this.Const.Tactical.TerrainSubtype.Tundra )
					{
						ret.push({
							id = 10,
							type = "text",
							icon = "ui/icons/special.png",
							text = "Plains bonus: When starting the turn on this tile, melee and ranged defense are increased by 15% of initiative."
						});
					}
				}
				else
				{
					ret.push({
						id = 10,
						type = "text",
						icon = "ui/icons/special.png",
						text = "On turn start, gain a bonus depending on the terrain of starting tile."
					});
				}
				return ret;
			}

			q.onBeforeTargetHit = @(__original) function( _skill, _targetEntity, _hitInfo )
			{
				__original( _skill, _targetEntity, _hitInfo );
				if(!this.m.BonusUsed)
				{
					if(this.m.StartTile.Subtype == this.Const.Tactical.TerrainSubtype.Desert)
					{
						this.m.BonusUsed = true;
						local p = {
							Type = "fire",
							Tooltip = "Fire rages here, melting armor and flesh alike",
							IsPositive = false,
							IsAppliedAtRoundStart = false,
							IsAppliedAtTurnEnd = true,
							IsAppliedOnMovement = false,
							IsAppliedOnEnter = false,
							IsByPlayer = true,
							Timeout = this.Time.getRound() + 2,
							Callback = this.Const.Tactical.Common.onApplyFire,
							function Applicable( _a )
							{
								return true;
							}
						};
						local targetTile = _targetEntity.getTile();
						if (targetTile != null && targetTile.Subtype != this.Const.Tactical.TerrainSubtype.Snow && targetTile.Subtype != this.Const.Tactical.TerrainSubtype.LightSnow && targetTile.Type != this.Const.Tactical.TerrainType.ShallowWater && targetTile.Type != this.Const.Tactical.TerrainType.DeepWater)
						{
							if (targetTile.Properties.Effect != null && targetTile.Properties.Effect.Type == "fire")
							{
								targetTile.Properties.Effect.Timeout = this.Time.getRound() + 2;
							}
							else
							{
								if (targetTile.Properties.Effect != null)
								{
									this.Tactical.Entities.removeTileEffect(targetTile);
								}
								targetTile.Properties.Effect = clone p;
								local particles = [];
					
								for( local i = 0; i < this.Const.Tactical.FireParticles.len(); i = ++i )
								{
									particles.push(this.Tactical.spawnParticleEffect(true, this.Const.Tactical.FireParticles[i].Brushes, targetTile, this.Const.Tactical.FireParticles[i].Delay, this.Const.Tactical.FireParticles[i].Quantity, this.Const.Tactical.FireParticles[i].LifeTimeQuantity, this.Const.Tactical.FireParticles[i].SpawnRate, this.Const.Tactical.FireParticles[i].Stages));
								}
			
								this.Tactical.Entities.addTileEffect(targetTile, targetTile.Properties.Effect, particles);
								targetTile.clear(this.Const.Tactical.DetailFlag.Scorchmark);
								targetTile.spawnDetail("impact_decal", this.Const.Tactical.DetailFlag.Scorchmark, false, true);
							}
						}
						if(_targetEntity.isAlive() && !_targetEntity.isDying())
						{
							this.Const.Tactical.Common.onApplyFire(targetTile, _targetEntity);
						}
					}
				}

			}

			q.onTargetHit = @(__original) function( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor )
			{
				__original( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor );
				
				if(!this.m.BonusUsed)
				{
					this.m.BonusUsed = true;
					if( _targetEntity.isAlive() && !_targetEntity.isDying() )
					{
						this.m.BonusUsed = true;
						if(this.m.StartTile.Subtype == this.Const.Tactical.TerrainSubtype.Snow || this.m.StartTile.Subtype == this.Const.Tactical.TerrainSubtype.LightSnow)
						{
							_targetEntity.getSkills().add(this.new("scripts/skills/effects/chilled_effect"));
						}
						else if(this.m.StartTile.Subtype == this.Const.Tactical.TerrainSubtype.MoistEarth || this.m.StartTile.Subtype == this.Const.Tactical.TerrainSubtype.PlashyGrass)
						{
							if(!_targetEntity.getCurrentProperties().IsImmuneToPoison)
							{
								local effect = this.new("scripts/skills/effects/spider_poison_effect");
								effect.setDamage(10);
								_targetEntity.getSkills().add(effect);
							}
						}
						else if(this.m.StartTile.Subtype == this.Const.Tactical.TerrainSubtype.Forest)
						{
							if(!_targetEntity.getCurrentProperties().IsImmuneToRoot && !_targetEntity.getCurrentProperties().IsRooted)
							{
								_targetEntity.getSkills().add(this.new("scripts/skills/effects/rooted_effect"));
								local breakFree = this.new("scripts/skills/actives/break_free_skill");
								breakFree.setDecal("roots_destroyed");
								breakFree.m.Icon = "skills/active_75.png";
								breakFree.m.IconDisabled = "skills/active_75_sw.png";
								breakFree.m.Overlay = "active_75";
								breakFree.m.SoundOnUse = this.m.SoundOnHitHitpoints;
								_targetEntity.getSkills().add(breakFree);
								_targetEntity.raiseRootsFromGround("bust_roots", "bust_roots_back");
							}
						}
					}
					
				}
			}

			q.onUpdate = @(__original) function( _properties )
			{
				__original( _properties);
				if( this.getContainer().getActor().isPlacedOnMap() && this.m.StartTile != null )
				{
					if( this.m.StartTile.Subtype == this.Const.Tactical.TerrainSubtype.FlatStone || this.m.StartTile.Subtype == this.Const.Tactical.TerrainSubtype.RoughStone )
					{
						_properties.ThresholdToInflictInjuryMult *= 0.5;
					}
					else if( this.m.StartTile.Subtype == this.Const.Tactical.TerrainSubtype.Grassland || this.m.StartTile.Subtype == this.Const.Tactical.TerrainSubtype.Dirt || this.m.StartTile.Subtype == this.Const.Tactical.TerrainSubtype.Steppe || this.m.StartTile.Subtype == this.Const.Tactical.TerrainSubtype.DrySteppe || this.m.StartTile.Subtype == this.Const.Tactical.TerrainSubtype.Tundra )
					{
						_properties.MeleeDefense += _properties.Initiative * 0.15;
						_properties.RangedDefense += _properties.Initiative * 0.15;
					}
				}
			}
		
			q.onTargetMissed = @(__original) function( _skill, _targetEntity )
			{
				__original( _skill, _targetEntity);
				this.m.BonusUsed = true;
			}

			q.onTurnStart = @(__original) function( )
			{
				local actor = this.getContainer().getActor();
				this.m.StartTile = actor.getTile();
				this.m.BonusUsed = false;
				if(this.m.StartTile.Subtype == this.Const.Tactical.TerrainSubtype.MurkyWater || this.m.StartTile.Subtype == this.Const.Tactical.TerrainSubtype.ShallowWater )
				{
					this.Tactical.EventLog.log("For starting the turn in water, " + this.Const.UI.getColorizedEntityName(actor) + " regains 10 HP.");
					actor.setHitpoints( Math.min(actor.getHitpointsMax(), actor.getHitpoints() + 10) );
					this.m.BonusUsed = true;
				}
				else if(this.m.StartTile.Subtype == this.Const.Tactical.TerrainSubtype.Snow || this.m.StartTile.Subtype == this.Const.Tactical.TerrainSubtype.LightSnow)
				{
					this.Tactical.EventLog.log("For starting the turn in snow, " + this.Const.UI.getColorizedEntityName(actor) + "'s first attack will chill on hit.");
				}
				else if(this.m.StartTile.Subtype == this.Const.Tactical.TerrainSubtype.MoistEarth || this.m.StartTile.Subtype == this.Const.Tactical.TerrainSubtype.PlashyGrass )
				{
					this.Tactical.EventLog.log("For starting the turn in swamp, " + this.Const.UI.getColorizedEntityName(actor) + "'s first attack will poison on hit.");
				}
				else if(this.m.StartTile.Subtype == this.Const.Tactical.TerrainSubtype.Desert )
				{
					this.Tactical.EventLog.log("For starting the turn in desert, " + this.Const.UI.getColorizedEntityName(actor) + "'s first attack will ignite the target tile on hit.");
				}
				else if(this.m.StartTile.Subtype == this.Const.Tactical.TerrainSubtype.FlatStone || this.m.StartTile.Subtype == this.Const.Tactical.TerrainSubtype.RoughStone )
				{
					this.Tactical.EventLog.log("For starting the turn on stone, " + this.Const.UI.getColorizedEntityName(actor) + "'s attacks have a 50% lowered threshold to inflict injuries.");
				}
				else if(this.m.StartTile.Subtype == this.Const.Tactical.TerrainSubtype.Grassland || this.m.StartTile.Subtype == this.Const.Tactical.TerrainSubtype.Dirt || this.m.StartTile.Subtype == this.Const.Tactical.TerrainSubtype.Steppe || this.m.StartTile.Subtype == this.Const.Tactical.TerrainSubtype.DrySteppe || this.m.StartTile.Subtype == this.Const.Tactical.TerrainSubtype.Tundra )
				{
					this.Tactical.EventLog.log("For starting the turn in plains, " + this.Const.UI.getColorizedEntityName(actor) + " gains melee and ranged defense equal to 15% of initiative.");
				}
				else if(this.m.StartTile.Subtype == this.Const.Tactical.TerrainSubtype.Forest)
				{
					this.Tactical.EventLog.log("For starting the turn in forest, " + this.Const.UI.getColorizedEntityName(actor) + "'s first attack will root the target on hit");
				}
				return __original( );
			}
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/falconer_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Can release falcons for free."
				});
				return ret;
			}

			q.onAfterUpdate = @(__original) function( _properties )
			{
				__original( _properties );
				
				local releaseFalcon = this.getContainer().getSkillByID("actives.release_falcon");
				if(releaseFalcon  != null)
				{
					releaseFalcon.m.ActionPointCost = 0;
				}
			}
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/fletcher_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "This unit's equipped quiver refills one arrow at the start of each turn."
				});
				return ret;
			}	

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "This unit's equipped quiver refills one arrow at the start of each turn."
				});
				return ret;
			}	

			q.onNewRound = @(__original) function( )
			{
				local ret = __original( );
				local ammo = this.getContainer().getActor().getItems().getItemAtSlot(this.Const.ItemSlot.Ammo);
				if ( ammo != null && ammo.getAmmoType() == this.Const.Items.AmmoType.Arrows)
				{
					ammo.setAmmo(::Math.min(ammo.getAmmoMax(), ammo.getAmmo() + 1));
					this.Tactical.EventLog.log(this.Const.UI.getColorizedEntityName(this.getContainer().getActor()) + " regains 1 ammo.");
				}
				return ret;
			}
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/folk_hero_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Gain +1 to either melee skill, melee defense, fatigue, or resolve for each kill made during settlement defense contracts."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				local stamBonus = this.getContainer().getActor().m.Flags.get("mod_background_bonuses.FH_stamina") || 0;
				local bravBonus = this.getContainer().getActor().m.Flags.get("mod_background_bonuses.FH_bravery") || 0;
				local mSkillBonus = this.getContainer().getActor().m.Flags.get("mod_background_bonuses.FH_meleeSkill") || 0;
				local mDefBonus = this.getContainer().getActor().m.Flags.get("mod_background_bonuses.FH_meleeDefense") || 0;
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Gain +1 to either melee skill, melee defense, fatigue, or resolve for each kill made during settlement defense contracts. Current bonuses: " + mSkillBonus + " Melee Skill, " + mDefBonus + " Melee Defense, " + stamBonus + " Fatigue, " + bravBonus + " Resolve."
				});
				return ret;
			}

			q.onOtherActorDeath = @(__original) function( _killer, _victim, _skill, _deathTile, _corpseTile, _fatalityType )
			{
				__original(  _killer, _victim, _skill, _deathTile, _corpseTile, _fatalityType  );
				
				local actor = this.getContainer().getActor();
				if( _killer != null && _killer.getID() == actor.getID() )
				{
					local contract = this.World.Contracts.getActiveContract();
					if(contract != null && (contract.getType() == "contract.defend_settlement_bandits" || contract.getType() == "contract.defend_settlement_greenskins" || contract.getType() == "contract.hunting_hexen" || contract.getType() == "contract.break_greenskin_siege" || contract.getType() == "contract.free_greenskin_prisoners" || contract.getType() == "contract.intercept_raiding_parties" || contract.getType() == "contract.last_stand") )
					{
						local randChoice = Math.rand(0, 3);
						switch(randChoice)
						{
							case 0 : this.getContainer().getActor().m.Flags.increment("mod_background_bonuses.FH_stamina"); this.Tactical.EventLog.log(this.Const.UI.getColorizedEntityName(actor) + " gains +1 permanent max fatigue."); break;
							case 1 : this.getContainer().getActor().m.Flags.increment("mod_background_bonuses.FH_bravery"); this.Tactical.EventLog.log(this.Const.UI.getColorizedEntityName(actor) + " gains +1 permanent max resolve."); break;
							case 2 : this.getContainer().getActor().m.Flags.increment("mod_background_bonuses.FH_meleeSkill"); this.Tactical.EventLog.log(this.Const.UI.getColorizedEntityName(actor) + " gains +1 permanent melee skill."); break;
							case 3 : this.getContainer().getActor().m.Flags.increment("mod_background_bonuses.FH_meleeDefense"); this.Tactical.EventLog.log(this.Const.UI.getColorizedEntityName(actor) + " gains +1 permanent melee defense."); break;
						}
					}
				}
			}

			q.onUpdate = @(__original) function( _properties )
			{
				__original( _properties);
				
				_properties.Stamina += this.getContainer().getActor().m.Flags.get("mod_background_bonuses.FH_stamina") || 0;
				_properties.Bravery += this.getContainer().getActor().m.Flags.get("mod_background_bonuses.FH_bravery") || 0;
				_properties.MeleeSkill += this.getContainer().getActor().m.Flags.get("mod_background_bonuses.FH_meleeSkill") || 0;
				_properties.MeleeDefense += this.getContainer().getActor().m.Flags.get("mod_background_bonuses.FH_meleeDefense") || 0;
			}
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/gardener_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "This unit's stats become the average of their own stats with the stats of all adjacent allies."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "This unit's stats become the average of their own stats with the stats of all adjacent allies."
				});
				return ret;
			}	

			q.onUpdate = @(__original) function( _properties )
			{
				local ret = __original( _properties );
				local actor = this.getContainer().getActor();
				if(actor.isPlacedOnMap())
				{
					local ownTile = actor.getTile();
					local staminaAvg = _properties.Stamina;
					local braveryAvg = _properties.Bravery;
					local initiativeAvg = _properties.Initiative;
					local meleeSkillAvg = _properties.MeleeSkill;
					local rangedSkillAvg = _properties.RangedSkill;
					local meleeDefenseAvg = _properties.MeleeDefense;
					local rangedDefenseAvg = _properties.RangedDefense;
					local numAvg = 1;
				
					local lowestPercentHealth = 1.0;
					for( local i = 5; i >= 0; i = --i )
					{
						if (!ownTile.hasNextTile(i))
						{
						}
						else
						{
							local tile = ownTile.getNextTile(i);	
						
							if (!tile.IsEmpty && tile.IsOccupiedByActor && tile.getEntity() != null && tile.getEntity().isPlayerControlled() && this.Math.abs(tile.Level - ownTile.Level) <= 1)
							{
								numAvg++;
								staminaAvg += tile.getEntity().getCurrentProperties().Stamina;
								braveryAvg += tile.getEntity().getCurrentProperties().Bravery;
								initiativeAvg += tile.getEntity().getCurrentProperties().Initiative;
								meleeSkillAvg += tile.getEntity().getCurrentProperties().MeleeSkill;
								rangedSkillAvg += tile.getEntity().getCurrentProperties().RangedSkill;
								meleeDefenseAvg += tile.getEntity().getCurrentProperties().MeleeDefense;
								rangedDefenseAvg += tile.getEntity().getCurrentProperties().RangedDefense;
							}
						}
					}
					if(numAvg > 1)
					{
						_properties.Stamina = staminaAvg / numAvg;
						_properties.Bravery = braveryAvg / numAvg;
						_properties.Initiative = initiativeAvg / numAvg;
						_properties.MeleeSkill = meleeSkillAvg / numAvg;
						_properties.RangedSkill = rangedSkillAvg / numAvg;
						_properties.MeleeDefense = meleeDefenseAvg / numAvg;
						_properties.RangedDefense = rangedDefenseAvg / numAvg;
					}
				}
				
				return ret;
			}
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/hangman_background", function(q) {

			q.m.DeathBonus <- 0;		

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Gain +3 resolve for each unit that has died this combat."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Gain +3 resolve for each unit that has died this combat."
				});
				return ret;
			}	

			q.onOtherActorDeath = @(__original) function( _killer, _victim, _skill, _deathTile, _corpseTile, _fatalityType )
			{
				__original(  _killer, _victim, _skill, _deathTile, _corpseTile, _fatalityType  );
				
				if( _fatalityType != ::Const.FatalityType.Unconscious )
				{
					this.m.DeathBonus += 3;
				}
			}

			q.onUpdate = @(__original) function( _properties )
			{
				_properties.Bravery += this.m.DeathBonus;
				__original( _properties);
			}

			q.onCombatStarted = @(__original) function( )
			{
				if(this.getContainer().getActor().isPlacedOnMap())
				{
					this.m.DeathBonus = 0;
				}
				return __original();
			}

			q.onCombatFinished = @(__original) function( )
			{
				this.m.DeathBonus = 0;
				return __original();
			}
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/herbalist_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Can bandage allies for 0 ap, and can bandage allies up to two tiles distant."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Can bandage allies for 0 ap, and can bandage allies up to two tiles distant."
				});
				return ret;
			}		

			q.onAfterUpdate = @(__original) function( _properties )
			{
				__original( _properties );
				
				local bandage = this.getContainer().getSkillByID("actives.bandage_ally");
				if(bandage != null)
				{
					bandage.m.ActionPointCost = 0;
					bandage.m.MaxRange = 2;
				}
			}
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/lancer_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Spears and polearms deal an additional 20% damage to armor."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Spears and polearms deal an additional 20% damage to armor."
				});
				return ret;
			}	

			q.onAnySkillUsed = @(__original) function( _skill, _targetEntity, _properties )
			{
				if( _targetEntity != null )
				{
					local weapon = _skill.getItem();
					if(weapon != null && weapon.isItemType(::Const.Items.ItemType.Weapon) && (weapon.isWeaponType(::Const.Items.WeaponType.Spear) || weapon.isWeaponType(::Const.Items.WeaponType.Polearm)) )
					{ 
						_properties.DamageArmorMult += 0.2;
					}
				}
				return __original( _skill, _targetEntity, _properties );
			}
		});
		
		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/leper_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Deals 10% of max HP to all adjacent units at the start of this unit's turn (only affects units who can bleed)."
				});
				return ret;
			}	

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Deals 10% of max HP to all adjacent units at the start of this unit's turn (only affects units who can bleed)."
				});
				return ret;
			}	

			q.onTurnStart = @(__original) function( )
			{
				local actor = this.getContainer().getActor();
				this.Sound.play("sounds/humans/human_coughing_01.wav", this.Const.Sound.Volume.Skill * 3, actor.getPos());
				local ownTile = actor.getTile();
				local didDamage = false;
				for( local i = 5; i >= 0; i = --i )
				{
					if (!ownTile.hasNextTile(i))
					{
					}
					else
					{
						local tile = ownTile.getNextTile(i);	

						if (!tile.IsEmpty && tile.getEntity().isAttackable() && !tile.getEntity().getCurrentProperties().IsImmuneToBleeding && this.Math.abs(tile.Level - ownTile.Level) <= 1)
						{
							if(! ("Background" in tile.getEntity().m) || tile.getEntity().getBackground() == null || (tile.getEntity().getBackground().getID() != "background.hackflows_leper" && tile.getEntity().getBackground().getID() != "background.anatomist"))
							{
								this.spawnIcon("status_effect_50", tile);
								didDamage = true;
								local hitInfo = clone this.Const.Tactical.HitInfo;
								hitInfo.DamageRegular = Math.floor(actor.getHitpointsMax() * 0.1);
								hitInfo.DamageArmor = 0.0;
								hitInfo.DamageDirect = 1.0;
								hitInfo.BodyPart = this.Const.BodyPart.Body;
								hitInfo.BodyDamageMult = 1.0;
								hitInfo.FatalityChanceMult = 0.0;
								tile.getEntity().onDamageReceived(actor, null, hitInfo);
							}
						}
					}
				}
				if(didDamage)
				{
					this.Tactical.EventLog.log(this.Const.UI.getColorizedEntityName(actor) + " deals " + Math.floor(actor.getHitpointsMax() * 0.1) + " damage to all adjacent units.");
				}
				return __original( );
			}
		});
		
		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/locksmith_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Always deals a minimum of 10 HP damage with each hit."
				});
				return ret;
			}	

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Always deals a minimum of 10 HP damage with each hit."
				});
				return ret;
			}	

			q.onUpdate = @(__original) function( _properties )
			{
				_properties.DamageMinimum = 10;
				__original( _properties);
			}
		});
		
		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/master_archer_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "The penalty to hitchance from obstructed line-of-sight is reduced by 20%."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "The penalty to hitchance from obstructed line-of-sight is reduced by 20%."
				});
				return ret;
			}	

			q.onUpdate = @(__original) function( _properties )
			{
				_properties.RangedAttackBlockedChanceMult *= 0.8;
				__original( _properties);
			}
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/myrmidon_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Gain +10% chance to hit bleeding enemies."
				});
				return ret;
			}	

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Gain +10% chance to hit bleeding enemies."
				});
				return ret;
			}	

			q.onAnySkillUsed = @(__original) function( _skill, _targetEntity, _properties )
			{
				if( _targetEntity != null && _targetEntity.getSkills().hasSkill("effects.bleeding"))
				{
					_skill.m.HitChanceBonus += 10;
				}
				return __original( _skill, _targetEntity, _properties );
			}
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/outlander_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Gain +1 to all stats for each tile distant from the nearest ally, up to +15."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Gain +1 to all stats for each tile distant from the nearest ally, up to +15."
				});
				return ret;
			}	

			q.onUpdate = @(__original) function( _properties )
			{
				if(this.getContainer().getActor().isPlacedOnMap() && this.getContainer().getActor().getTile() != null)
				{
					local tile = this.getContainer().getActor().getTile();
					local minDistance = 15;
					local roster = this.World.getPlayerRoster().getAll()
					foreach( ally in roster )
					{
						if (ally.isPlacedOnMap() && ally.getID() != this.getContainer().getActor().getID() && ally.getTile() != null)
						{
							local distance = tile.getDistanceTo(ally.getTile());
							if(distance < minDistance)
							{
								minDistance = distance;
							}
						}	
					}
					_properties.Stamina += minDistance;
					_properties.Bravery += minDistance;
					_properties.Initiative += minDistance;
					_properties.MeleeSkill += minDistance;
					_properties.RangedSkill += minDistance;
					_properties.MeleeDefense += minDistance;
					_properties.RangedDefense += minDistance;
				}
				__original( _properties);
			}
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/painter_background", function(q) {
			
			q.m.EngagedInCombat <- false;
			
			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Gains +15 to all stats. This bonus is lost upon dealing damage."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Gains +15 to all stats. This bonus is lost upon dealing damage."
				});
				return ret;
			}	

			q.onUpdate = @(__original) function( _properties )
			{
				if(this.getContainer().getActor().isPlacedOnMap() && !this.m.EngagedInCombat)
				{
					_properties.Stamina += 15;
					_properties.Bravery += 15;
					_properties.Initiative += 15;
					_properties.MeleeSkill += 15;
					_properties.RangedSkill += 15;
					_properties.MeleeDefense += 15;
					_properties.RangedDefense += 15;
				}
				__original( _properties);
			}

			q.onCombatStarted = @(__original) function( )
			{
				if(this.getContainer().getActor().isPlacedOnMap())
				{
					this.m.EngagedInCombat = false;
				}
				return __original();
			}
			
			q.onTargetHit = @(__original) function( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor )
			{
				this.m.EngagedInCombat = true;
				return __original( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor );
			}
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/paladin_commander_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Reduce damage received to armor and health by a flat amount equal to 2% of resolve."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Reduce damage received to armor and health by a flat amount equal to 2% of resolve."
				});
				return ret;
			}	

			q.onUpdate = @(__original) function( _properties )
			{
				_properties.DamageArmorReduction += Math.floor(_properties.getBravery() * 0.02);
				_properties.DamageRegularReduction += Math.floor(_properties.getBravery() * 0.02);
				__original( _properties);
			}
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/pirate_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Swapping to a handgonne automatically reloads it. Firing the handgonne costs +2 ap."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Swapping to a handgonne automatically reloads it. Firing the handgonne costs +2 ap."
				});
				return ret;
			}		
			
			q.onEquip = @(__original) function( _item )
			{
				local ret = __original( _item );
				if(this.getContainer().getActor().isPlacedOnMap())
				{
					local ammo = this.getContainer().getActor().getItems().getItemAtSlot(this.Const.ItemSlot.Ammo);
					if( _item != null && _item.isItemType(::Const.Items.ItemType.Weapon) && _item.isWeaponType(::Const.Items.WeaponType.Firearm) && !_item.isLoaded() && ammo != null && ammo.getAmmoType() == this.Const.Items.AmmoType.Powder && ammo.getAmmo() > 0)
					{
						_item.setLoaded(true);
						if(this.getContainer().getActor().getSkills().hasSkill("actives.reload_handgonne"))
						{
							this.getContainer().getActor().getSkills().removeByID("actives.reload_handgonne");
						}
						ammo.consumeAmmo();
					}
				}
				return ret;
			}	

			q.onAfterUpdate = @(__original) function( _properties )
			{
				__original( _properties );
				
				local fire = this.getContainer().getSkillByID("actives.fire_handgonne");
				if(fire != null)
				{
					fire.m.ActionPointCost += 2;
				}
			}

			q.onUpdate = @(__original) function( _properties )
			{
				local weapon = this.getContainer().getActor().getMainhandItem();
				if(weapon != null && weapon.isItemType(::Const.Items.ItemType.Weapon) && weapon.isWeaponType(::Const.Items.WeaponType.Firearm))
				{
					foreach (skill in weapon.getSkills())
					{
						skill.m.MinRange = 1;
					}
				}
				return __original( _properties);
			}
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/roofer_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Gains an additional +10% chance to hit for each level of height advantage over the target."
				});
				return ret;
			}	

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Gains an additional +10% chance to hit for each level of height advantage over the target."
				});
				return ret;
			}		

			q.onAnySkillUsed = @(__original) function( _skill, _targetEntity, _properties )
			{
				if( _targetEntity != null )
				{
					if(_skill.isAttack() && this.getContainer().getActor().getTile().Level - _targetEntity.getTile().Level >= 1)
					{
						_skill.m.HitChanceBonus += (this.getContainer().getActor().getTile().Level - _targetEntity.getTile().Level) * 10;
					}
				}
				return __original( _skill, _targetEntity, _properties );
			}
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/skirmisher_background", function(q) {
			
			q.m.HasThrown <- false;

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "The first attack each turn with a throwing item (except for slings) costs -2 AP."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "The first attack each turn with a throwing item (except for slings) costs -2 AP."
				});
				return ret;
			}		

			q.onAfterUpdate = @(__original) function( _properties )
			{
				__original( _properties );
				
				local weapon = this.getContainer().getActor().getMainhandItem();
				if(weapon != null && weapon.isItemType(::Const.Items.ItemType.Weapon) && weapon.isWeaponType(::Const.Items.WeaponType.Throwing) && !weapon.isWeaponType(::Const.Items.WeaponType.Sling) )
				{
					foreach (skill in weapon.getSkills())
					{
						if(!this.m.HasThrown)
						{
							skill.m.ActionPointCost = skill.m.ActionPointCost - 2;
						}
					}
				}
			}

			q.onAnySkillExecuted = @(__original) function( _skill, _targetTile, _targetEntity, _forFree )
			{
				local ret = __original( _skill, _targetTile, _targetEntity, _forFree );
				
				local weapon = _skill.getItem();
				if( _skill.isAttack() && _skill.isRanged() && weapon != null && weapon.isItemType(::Const.Items.ItemType.Weapon) && weapon.isWeaponType(::Const.Items.WeaponType.Throwing))
				{
					this.m.HasThrown = true;
				}
				
				return ret;
			}

			q.onTurnStart = @(__original) function( )
			{
				local ret = __original();

				this.m.HasThrown = false;
				return ret;
			}	
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/surgeon_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "On turn start, heal the lowest % HP adjacent ally 50% of their missing HP."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "On turn start, heal the lowest % HP adjacent ally 50% of their missing HP."
				});
				return ret;
			}	

			q.onTurnStart = @(__original) function( )
			{
				local actor = this.getContainer().getActor();
				local ownTile = actor.getTile();
				local allyToHeal = null;
				local lowestPercentHealth = 1.0;
				for( local i = 5; i >= 0; i = --i )
				{
					if (!ownTile.hasNextTile(i))
					{
					}
					else
					{
						local tile = ownTile.getNextTile(i);	
						
						if (!tile.IsEmpty && tile.IsOccupiedByActor && tile.getEntity() != null && tile.getEntity().isAlliedWithPlayer() && this.Math.abs(tile.Level - ownTile.Level) <= 1)
						{
							if(tile.getEntity().getHitpointsPct() < lowestPercentHealth)
							{
								lowestPercentHealth = tile.getEntity().getHitpointsPct();
								allyToHeal = tile.getEntity();
							}
						}
					}
				}
				if(allyToHeal != null)
				{
					local hpRestored = Math.ceil((allyToHeal.getHitpointsMax() - allyToHeal.getHitpoints()) / 2.0);
					allyToHeal.setHitpoints( Math.min(allyToHeal.getHitpointsMax(), allyToHeal.getHitpoints() + hpRestored) );
					this.Tactical.EventLog.log(this.Const.UI.getColorizedEntityName(this.getContainer().getActor()) + " heals " + this.Const.UI.getColorizedEntityName(allyToHeal) + " for " + hpRestored + " HP.");
				}
				
				return __original( );
			}
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/torturer_background", function(q) {
		
			q.m.LastTargetID <- 0;
			q.m.TargetMortal <- true;

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Deals 25% increased damage, but will never reduce enemies below 1 HP (unless they were already at 1 hp)."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Deals 25% increased damage, but will never reduce enemies below 1 HP (unless they were already at 1 hp)."
				});
				return ret;
			}

			q.onBeforeTargetHit = @(__original) function( _skill, _targetEntity, _hitInfo )
			{
				if(_targetEntity.m.Hitpoints > 1)
				{
					this.m.TargetMortal = _targetEntity.m.IsAbleToDie;
					this.m.LastTargetID = _targetEntity.getID();
					_targetEntity.m.IsAbleToDie = false;
				}
				return __original( _skill, _targetEntity, _hitInfo );
			}
		
			q.onTargetHit = @(__original) function( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor )
			{
				if( _targetEntity.getID() == this.m.LastTargetID )
				{
					_targetEntity.m.IsAbleToDie = this.m.TargetMortal;
				}
				return __original( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor );
			}

			q.onAnySkillUsed = @(__original) function( _skill, _targetEntity, _properties )
			{
				if( _targetEntity != null )
				{
					if(_skill.isAttack() )
					{
						_properties.MeleeDamageMult *= 1.25;
						_properties.RangedDamageMult *= 1.25;
					}
				}
				return __original( _skill, _targetEntity, _properties );
			}
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/town_watchman_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Gains +5 to all stats after waiting."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Gains +5 to all stats after waiting."
				});
				return ret;
			}		

			q.onUpdate = @(__original) function( _properties )
			{
				if(this.getContainer().getActor().isPlacedOnMap())
				{
					if( this.getContainer().getActor().m.IsWaitActionSpent )
					{
						_properties.Stamina += 5;
						_properties.Bravery += 5;
						_properties.Initiative += 5;
						_properties.MeleeSkill += 5;
						_properties.RangedSkill += 5;
						_properties.MeleeDefense += 5;
						_properties.RangedDefense += 5;
					}
				}
				__original( _properties);
			}
		});
	}

	if( ::mods_getRegisteredMod("mod_fantasybro") != null )
	{
		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/xxhero_background", function(q) {

			q.m.Clawed <- false;
			q.m.BB_HitpointsGained <- 0;
			q.m.BB_Bonus_AP <- 0;
			q.m.BB_AttackedLastTurn <- 0;
			q.m.BB_AttacksLastTurn <- 0;
			q.m.BB_Bonus_MDef_Wulin <- 0;
			q.m.BB_Bonus_MAtt_Wulin <- 0;
			q.m.BB_Pacifist_Bonus <- false;
			q.m.BB_Turns <- 0;

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();

				local textTooltip = "Gain +7 to all stats, and -1 to all stats at the end of each round.";
				local bb_race_type = (this.getContainer().getActor().m.Flags.get("race_value") || 0);
				if(bb_race_type == 1) //beastkin
				{
					textTooltip = "When nothing is equipped in the offhand, follow up each attack against adjacent targets with a clawed swipe.";
				}
				else if(bb_race_type == 2 || bb_race_type == 11) //elf
				{
					textTooltip = "Does not trigger attacks when moving through zone of control.";
				}
				else if(bb_race_type == 3) //goblin
				{
					textTooltip = "Gains +1 AP when wielding goblin weapons, doubled when famed.";
				}
				else if(bb_race_type == 4) //lizardman
				{
					textTooltip = "On hits that deal at least 10 HP damage, apply a stacking poison that reduces target's AP by one for one turn.";
				}
				else if(bb_race_type == 5) //orc
				{
					textTooltip = "Immune to stuns and knockbacks, and suffers no fatigue penalty for using orc weapons.";
				}
				else if(bb_race_type == 6) //skeleton
				{
					textTooltip = "Base fatigue is reduced by 70%. Skills and movement consume no fatigue.";
				}
				else if(bb_race_type == 7) //zombie
				{
					textTooltip = "Lose 5 non-lethal HP per turn. Regain 10 HP, 10 fatigue, and +1 AP upon ending a movement on a corpse.";
				}
				else if(bb_race_type == 8) //vampire
				{
					textTooltip = "Upon killing an enemy, gain temporary HP equal to 10% of their max health. Lasts until battle end.";
				}
				else if(bb_race_type == 9) //crimson elf female
				{
					textTooltip = "Any skill book skills that cost AP have their AP cost reduced by 2, to a minimum of 0.";
				}
				else if(bb_race_type == 10 || bb_race_type == 104) //umbra
				{
					textTooltip = "On turn start, gain +1 AP for each adjacent enemy.";
				}
				else if(bb_race_type == 100) //druid
				{
					textTooltip = "On hits that deal at least 5 HP damage, summon vines around the target.";
				}
				else if(bb_race_type == 101) //dark elf
				{
					textTooltip = "Has +30% armor piercing when attacking from behind.";
				}
				else if(bb_race_type == 102) //jotun
				{
					textTooltip = "Chill adjacent attacker upon being hit in melee.";
				}
				else if(bb_race_type == 103) //gray clan
				{
					textTooltip = "Modifications to melee skill, melee defense, ranged skill, ranged defense, and max hitpoints, both positive and negative, are increased by 50%."
				}
				else if(bb_race_type == 105) //maskman
				{
					textTooltip = "Deals 20% increased damage and has +20 melee skill for any attacks made outside of this bro's turn."
				}
				else if(bb_race_type == 106) //wulin
				{
					textTooltip = "Gains +2 melee defense for each attack the previous turn. Gains +2 melee skill for each time attacked the previous turn.";
				}
				else if(bb_race_type == 107) //dwarf
				{
					textTooltip = "If this bro did not attack on the previous turn, gain +1 AP, 20% damage reduction, and deal 20% increased damage.";
				}

				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = textTooltip
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();

				local textTooltip = "Gain +7 to all stats, and -1 to all stats at the end of each round.";
				local bb_race_type = (this.getContainer().getActor().m.Flags.get("race_value") || 0);
				if(bb_race_type == 1) //beastkin
				{
					textTooltip = "When nothing is equipped in the offhand, follow up each attack against adjacent targets with a clawed swipe.";
				}
				else if(bb_race_type == 2 || bb_race_type == 11) //elf
				{
					textTooltip = "Does not trigger attacks when moving through zone of control.";
				}
				else if(bb_race_type == 3) //goblin
				{
					textTooltip = "Gains +1 AP when wielding goblin weapons, doubled when famed.";
				}
				else if(bb_race_type == 4) //lizardman
				{
					textTooltip = "On hits that deal at least 10 HP damage, apply a stacking poison that reduces target's AP by one for one turn.";
				}
				else if(bb_race_type == 5) //orc
				{
					textTooltip = "Immune to stuns and knockbacks, and suffers no fatigue penalty for using orc weapons.";
				}
				else if(bb_race_type == 6) //skeleton
				{
					textTooltip = "Base fatigue is reduced by 70%. Skills and movement consume no fatigue.";
				}
				else if(bb_race_type == 7) //zombie
				{
					textTooltip = "Lose 5 non-lethal HP per turn. Regain 10 HP, 10 fatigue, and +1 AP upon ending a movement on a corpse.";
				}
				else if(bb_race_type == 8) //vampire
				{
					textTooltip = "Upon killing an enemy, gain temporary HP equal to 10% of their max health. Lasts until battle end.";
				}
				else if(bb_race_type == 9) //crimson elf female
				{
					textTooltip = "Any skill book skills that cost AP have their AP cost reduced by 2, to a minimum of 0.";
				}
				else if(bb_race_type == 10 || bb_race_type == 104) //umbra
				{
					textTooltip = "On turn start, gain +1 AP for each adjacent enemy.";
				}
				else if(bb_race_type == 100) //druid
				{
					textTooltip = "On hits that deal at least 5 HP damage, summon vines around the target.";
				}
				else if(bb_race_type == 101) //dark elf
				{
					textTooltip = "Has +30% armor piercing when attacking from behind.";
				}
				else if(bb_race_type == 102) //jotun
				{
					textTooltip = "Chill adjacent attacker upon being hit in melee.";
				}
				else if(bb_race_type == 103) //gray clan
				{
					textTooltip = "Modifications to melee skill, melee defense, ranged skill, ranged defense, and max hitpoints, both positive and negative, are increased by 50%."
				}
				else if(bb_race_type == 105) //maskman
				{
					textTooltip = "Deals 20% increased damage and has +20 melee skill for any attacks made outside of this bro's turn."
				}
				else if(bb_race_type == 106) //wulin
				{
					textTooltip = "Gains +2 melee defense for each attack the previous turn. Gains +2 melee skill for each time attacked the previous turn.";
				}
				else if(bb_race_type == 107) //dwarf
				{
					textTooltip = "If this bro did not attack on the previous turn, gain +1 AP, 20% damage reduction, and deal 20% increased damage.";
				}

				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = textTooltip
				});
				return ret;
			}

			q.onUpdate = @(__original) function( _properties )
			{
				local bb_race_type = (this.getContainer().getActor().m.Flags.get("race_value") || 0);

				if(bb_race_type == 1) //beastkin
				{
					this.getContainer().removeByID("special.double_grip");
				}
				else if(bb_race_type == 2 || bb_race_type == 11) //elf
				{
					_properties.IsImmuneToZoneOfControl = true;
				}
				else if(bb_race_type == 3) //goblin
				{
					local weapon = this.getContainer().getActor().getMainhandItem();
					if(weapon != null)
					{
						if(weapon.getID().find("goblin") != null)
						{
							_properties.ActionPoints += 1;
							if(weapon.isItemType(::Const.Items.ItemType.Named) || weapon.isItemType(::Const.Items.ItemType.Legendary) )
							{
								_properties.ActionPoints += 1;
							}
						}
					}
				}
				else if(bb_race_type == 5) //orc
				{
					_properties.IsProficientWithHeavyWeapons = true;
					_properties.IsImmuneToStun = true;
					_properties.IsImmuneToKnockBackAndGrab = true;
				}
				else if(bb_race_type == 6) //skeleton
				{
					local baseStamina = this.getContainer().getActor().getBaseProperties().Stamina;
					_properties.Stamina -= baseStamina * 0.7;
					_properties.MovementFatigueCostMult = 0.0;
					_properties.FatigueEffectMult = 0.0;
					_properties.FatigueLossOnAnyAttackMult = 0.0;
					this.getContainer().getActor().m.LevelFatigueCost = 0;
				}
				else if(bb_race_type == 8) //vampire
				{
					if (this.getContainer().getActor().isPlacedOnMap())
					{
						_properties.Hitpoints += this.m.BB_HitpointsGained;
					}
				}
				else if(bb_race_type == 10 || bb_race_type == 104) //umbra
				{
					_properties.ActionPoints += this.m.BB_Bonus_AP;
				}
				else if(bb_race_type == 106) //wulin
				{
					_properties.MeleeSkill += this.m.BB_Bonus_MAtt_Wulin;
					_properties.MeleeDefense += this.m.BB_Bonus_MDef_Wulin;
				}
				else if(bb_race_type == 107) //dwarf
				{
					if(this.m.BB_Pacifist_Bonus == true)
					{
						_properties.ActionPoints += 1;
						_properties.DamageReceivedTotalMult *= 0.8;
						_properties.MeleeDamageMult *= 1.2;
						_properties.RangedDamageMult *= 1.2;
					}
				}
				else if(bb_race_type == null || bb_race_type < 1 || (bb_race_type >= 12 && bb_race_type < 100) || bb_race_type > 107) //generic human, or edge case
				{
					_properties.Stamina += 7 - this.m.BB_Turns;
					_properties.Bravery += 7 - this.m.BB_Turns;
					_properties.Initiative += 7 - this.m.BB_Turns;
					_properties.MeleeSkill += 7 - this.m.BB_Turns;
					_properties.RangedSkill += 7 - this.m.BB_Turns;
					_properties.MeleeDefense += 7 - this.m.BB_Turns;
					_properties.RangedDefense += 7 - this.m.BB_Turns;
				}
				
				return __original( _properties);
			}

			q.onAnySkillUsed = @(__original) function( _skill, _targetEntity, _properties )
			{
				local bb_race_type = (this.getContainer().getActor().m.Flags.get("race_value") || 0);

				if(bb_race_type == 101) //dark elf
				{
					if(this.getContainer().getActor().isPlacedOnMap() && this.getContainer().getActor().getTile() != null)
					{
						local tile = this.getContainer().getActor().getTile();
						if(_targetEntity.getTile().Pos.X < tile.Pos.X)
						{
							_properties.DamageDirectMult += 0.3;
						}
					}
				}
				else if(bb_race_type == 105) //maskman
				{
					if (this.Tactical.TurnSequenceBar.getActiveEntity() == null || this.Tactical.TurnSequenceBar.getActiveEntity().getID() != this.getContainer().getActor().getID())
					{
						_properties.MeleeSkill += 20;
						_properties.MeleeDamageMult *= 1.2;
					}
				}

				return __original( _skill, _targetEntity, _properties );
			}

			q.onAfterUpdate = @(__original) function( _properties )
			{
				local bb_race_type = (this.getContainer().getActor().m.Flags.get("race_value") || 0);

				__original( _properties );
				
				if(bb_race_type == 9) //crimson elf
				{
					local container = this.getContainer();
					foreach (skill in container.m.Skills)
					{
						if(skill != null && skill.getID().find("actives.sb") != null && skill.m.ActionPointCost > 0)
						{
							skill.m.ActionPointCost -= 2;
							if(skill.m.ActionPointCost < 0)
							{
								skill.m.ActionPointCost = 0;
							}
						}
					}
				}
				else if(bb_race_type == 103) //grey clan
				{
					local baseProperties = this.getContainer().getActor().getBaseProperties();

					_properties.MeleeSkill += (_properties.MeleeSkill - baseProperties.MeleeSkill) / 2;
					_properties.MeleeDefense += (_properties.MeleeDefense - baseProperties.MeleeDefense) / 2;
					_properties.RangedSkill += (_properties.RangedSkill - baseProperties.RangedSkill) / 2;
					_properties.RangedDefense += (_properties.RangedDefense - baseProperties.RangedDefense) / 2;
					_properties.Hitpoints += (_properties.Hitpoints - baseProperties.Hitpoints) / 2;
				}
			}

			q.onTargetKilled = @(__original) function( _targetEntity, _skill )
			{
				local bb_race_type = (this.getContainer().getActor().m.Flags.get("race_value") || 0);

				if(bb_race_type == 8) //vampire
				{
					local hpGain = _targetEntity.getHitpointsMax() / 10;
					local actor = this.getContainer().getActor();
					local hpPct = actor.getHitpointsPct();
					local hpBefore = actor.getHitpoints();
					this.m.BB_HitpointsGained += hpGain;
					actor.setHitpoints(this.Math.min(actor.getHitpointsMax(), hpBefore + ((1-hpPct) * hpGain))); //to fix issue where chagnging properties.Hitpoints sets current HP to the same %
				}

				__original( _targetEntity, _skill );
			}

			q.onCombatStarted = @(__original) function( )
			{
				local bb_race_type = (this.getContainer().getActor().m.Flags.get("race_value") || 0);

				if(bb_race_type == 8) //vampire
				{
					this.m.BB_HitpointsGained = 0;
				}
				else if(bb_race_type == 10 || bb_race_type == 104) //umbra
				{
					this.m.BB_Bonus_AP = 0;
				}
				else if(bb_race_type == 106 ) //wulin
				{
					this.m.BB_Bonus_MAtt_Wulin = 0;
					this.m.BB_Bonus_MDef_Wulin = 0;
					this.m.BB_AttacksLastTurn = 0;
					this.m.BB_AttackedLastTurn = 0;
				}
				else if(bb_race_type == 107) //dwarf
				{
					this.m.BB_AttacksLastTurn = 0;
					this.m.BB_Pacifist_Bonus = false;
				}
				else if(bb_race_type == null || bb_race_type < 1 || (bb_race_type >= 12 && bb_race_type < 100) || bb_race_type > 107) //generic human
				{
					this.m.BB_Turns = -1;
				}
				
				return __original();
			}

			q.onCombatFinished = @(__original) function()
			{
				local bb_race_type = (this.getContainer().getActor().m.Flags.get("race_value") || 0);

				if(bb_race_type == 8) //vampire
				{
					this.m.BB_HitpointsGained = 0;
				}
				else if(bb_race_type == 10 || bb_race_type == 104) //umbra
				{
					this.m.BB_Bonus_AP = 0;
				}
				else if(bb_race_type == 106 ) //wulin
				{
					this.m.BB_Bonus_MAtt_Wulin = 0;
					this.m.BB_Bonus_MDef_Wulin = 0;
					this.m.BB_AttacksLastTurn = 0;
					this.m.BB_AttackedLastTurn = 0;
				}
				else if(bb_race_type == 107) //dwarf
				{
					this.m.BB_AttacksLastTurn = 0;
					this.m.BB_Pacifist_Bonus = false;
				}
				else if(bb_race_type == null || bb_race_type < 1 || (bb_race_type >= 12 && bb_race_type < 100) || bb_race_type > 107) //generic human
				{
					this.m.BB_Turns = 0;
				}

				return __original();
			}

			q.onTurnStart = @(__original) function( )
			{
				local bb_race_type = (this.getContainer().getActor().m.Flags.get("race_value") || 0);

				if(bb_race_type == 7) //zombie
				{
					local actor = this.getContainer().getActor();
					actor.setHitpoints( Math.max(1, actor.getHitpoints() - 5) );
				}
				__original( );
			}

			q.onRoundEnd = @(__original) function( )
			{
				local bb_race_type = (this.getContainer().getActor().m.Flags.get("race_value") || 0);

				if(bb_race_type == 10 || bb_race_type == 104) //umbra
				{
					local numSurrounded = 0;
					local tile = this.getContainer().getActor().getTile();

					for( local i = 0; i != 6; i = ++i )
					{
						if (!tile.hasNextTile(i))
						{
						}
						else
						{
							local next = tile.getNextTile(i);

							if (next.IsOccupiedByActor && this.Math.abs(next.Level - tile.Level) <= 1 && !next.getEntity().isNonCombatant() && !next.getEntity().isAlliedWith(this.getContainer().getActor()) )
							{
								numSurrounded += 1;
							}
						}
					}
					this.m.BB_Bonus_AP = numSurrounded;
				}
				else if(bb_race_type == 106 ) //wulin
				{
					this.m.BB_Bonus_MAtt_Wulin = this.m.BB_AttackedLastTurn * 2;
					this.m.BB_Bonus_MDef_Wulin = this.m.BB_AttacksLastTurn * 2;
					this.m.BB_AttacksLastTurn = 0;
					this.m.BB_AttackedLastTurn = 0;
				}
				else if(bb_race_type == 107) //dwarf
				{
					if(this.m.BB_AttacksLastTurn == 0)
					{
						this.m.BB_Pacifist_Bonus = true;
					}
					else
					{
						this.m.BB_Pacifist_Bonus = false;
					}
					this.m.BB_AttacksLastTurn = 0;
				}
				else if(bb_race_type == null || bb_race_type < 1 || (bb_race_type >= 12 && bb_race_type < 100) || bb_race_type > 107) //generic human
				{
					if(this.getContainer().getActor().isPlacedOnMap())
					{
						this.m.BB_Turns++;
					}
				}

				__original( );
			}

			q.onMissed = @(__original) function( _attacker, _skill )
			{
				local bb_race_type = (this.getContainer().getActor().m.Flags.get("race_value") || 0);

				if(bb_race_type == 106) //wulin
				{
					this.m.BB_AttackedLastTurn++;
				}
				return __original( _attacker, _skill );
			}

			q.onDamageReceived = @(__original) function( _attacker, _damageHitpoints, _damageArmor )
			{
				local bb_race_type = (this.getContainer().getActor().m.Flags.get("race_value") || 0);

				__original( _attacker, _damageHitpoints, _damageArmor );
				
				if(bb_race_type == 102) //jotun
				{
					if(this.getContainer().getActor().getTile().getDistanceTo(_attacker.getTile()) <= 1)
					{
						_attacker.getSkills().add(this.new("scripts/skills/effects/chilled_effect"));
					}
				}
				else if(bb_race_type == 106) //wulin
				{
					this.m.BB_AttackedLastTurn++;
				}
			}

			q.onTargetHit = @(__original) function( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor )
			{
				local bb_race_type = (this.getContainer().getActor().m.Flags.get("race_value") || 0);

				__original( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor );
				
				if(bb_race_type == 1) //beastkin
				{
					if(this.getContainer().getActor().getItems().getItemAtSlot(this.Const.ItemSlot.Offhand) == null && (this.getContainer().getActor().getItems().getItemAtSlot(this.Const.ItemSlot.Mainhand) == null || !this.getContainer().getActor().getItems().getItemAtSlot(this.Const.ItemSlot.Mainhand).isItemType(this.Const.Items.ItemType.TwoHanded)) && _targetEntity.isAlive() && !_targetEntity.isDying() && !this.m.Clawed && _targetEntity.getTile().getDistanceTo(this.getContainer().getActor().getTile()) <= 1)
					{
						this.m.Clawed = true;
						local actor = this.getContainer().getActor();
						local dmgMin = actor.getCurrentProperties().DamageRegularMin;
						local dmgMax = actor.getCurrentProperties().DamageRegularMax;
						local dmgMult = actor.getCurrentProperties().DamageRegularMult;
						local armorDmgMult = actor.getCurrentProperties().DamageArmorMult;
						local directDmgMult = actor.getCurrentProperties().DamageDirectMult;

						actor.getCurrentProperties().DamageRegularMin = 10 + actor.getLevel();
						actor.getCurrentProperties().DamageRegularMax = 20 + actor.getLevel();
						actor.getCurrentProperties().DamageRegularMult = 1.0;
						actor.getCurrentProperties().DamageArmorMult = 0.5;
						actor.getCurrentProperties().DamageDirectMult = 0.2;

						this.attackEntity(actor, _targetEntity, false);
						this.m.Clawed = false;

						actor.getCurrentProperties().DamageRegularMin = dmgMin;
						actor.getCurrentProperties().DamageRegularMax = dmgMax;
						actor.getCurrentProperties().DamageRegularMult = dmgMult;
						actor.getCurrentProperties().DamageArmorMult = armorDmgMult;
						actor.getCurrentProperties().DamageDirectMult = directDmgMult;
					}
				}
				else if(bb_race_type == 4) //lizardman
				{
					if( _targetEntity.isAlive() && !_targetEntity.isDying() && _damageInflictedHitpoints >= 10 && !_targetEntity.getCurrentProperties().IsImmuneToPoison && !_targetEntity.getFlags().has("undead"))
					{
						local effect = this.new("scripts/skills/effects/goblin_poison_effect");
						local statusDuration = _targetEntity.getCurrentProperties().NegativeStatusEffectDuration;
						_targetEntity.getCurrentProperties().NegativeStatusEffectDuration = -5;
						_targetEntity.getSkills().add(effect);
						_targetEntity.getCurrentProperties().NegativeStatusEffectDuration = statusDuration;
					}
				}
				else if(bb_race_type == 100) //druid
				{
					if( _targetEntity.isAlive() && !_targetEntity.isDying() )
					{
						if(_damageInflictedHitpoints >= 5 && !_targetEntity.getCurrentProperties().IsImmuneToRoot && !_targetEntity.getCurrentProperties().IsRooted)
						{
							_targetEntity.getSkills().add(this.new("scripts/skills/effects/rooted_effect"));
							local breakFree = this.new("scripts/skills/actives/break_free_skill");
							breakFree.setDecal("roots_destroyed");
							breakFree.m.Icon = "skills/active_75.png";
							breakFree.m.IconDisabled = "skills/active_75_sw.png";
							breakFree.m.Overlay = "active_75";
							breakFree.m.SoundOnUse = this.m.SoundOnHitHitpoints;
							_targetEntity.getSkills().add(breakFree);
							_targetEntity.raiseRootsFromGround("bust_roots", "bust_roots_back");
						}
					}
				}
				else if(bb_race_type == 106 || bb_race_type == 107) //wulin or dwarf
				{
					this.m.BB_AttacksLastTurn++;
				}
			}

			q.onTargetMissed = @(__original) function( _skill, _targetEntity )
			{
				local bb_race_type = (this.getContainer().getActor().m.Flags.get("race_value") || 0);

				__original( _skill, _targetEntity);
				
				if(bb_race_type == 1) //beastkin
				{
					if(this.getContainer().getActor().getItems().getItemAtSlot(this.Const.ItemSlot.Offhand) == null && (this.getContainer().getActor().getItems().getItemAtSlot(this.Const.ItemSlot.Mainhand) == null || !this.getContainer().getActor().getItems().getItemAtSlot(this.Const.ItemSlot.Mainhand).isItemType(this.Const.Items.ItemType.TwoHanded)) && _targetEntity.isAlive() && !_targetEntity.isDying() && !this.m.Clawed && _targetEntity.getTile().getDistanceTo(this.getContainer().getActor().getTile()) <= 1)
					{
						this.m.Clawed = true;
						local actor = this.getContainer().getActor();
						local dmgMin = actor.getCurrentProperties().DamageRegularMin;
						local dmgMax = actor.getCurrentProperties().DamageRegularMax;
						local dmgMult = actor.getCurrentProperties().DamageRegularMult;
						local armorDmgMult = actor.getCurrentProperties().DamageArmorMult;
						local directDmgMult = actor.getCurrentProperties().DamageDirectMult;

						actor.getCurrentProperties().DamageRegularMin = 10 + actor.getLevel();
						actor.getCurrentProperties().DamageRegularMax = 20 + actor.getLevel();
						actor.getCurrentProperties().DamageRegularMult = 1.0;
						actor.getCurrentProperties().DamageArmorMult = 0.5;
						actor.getCurrentProperties().DamageDirectMult = 0.2;

						this.attackEntity(actor, _targetEntity, false);
						this.m.Clawed = false;

						actor.getCurrentProperties().DamageRegularMin = dmgMin;
						actor.getCurrentProperties().DamageRegularMax = dmgMax;
						actor.getCurrentProperties().DamageRegularMult = dmgMult;
						actor.getCurrentProperties().DamageArmorMult = armorDmgMult;
						actor.getCurrentProperties().DamageDirectMult = directDmgMult;
					}
				}
				else if(bb_race_type == 106 || bb_race_type == 107) //wulin or dwarf
				{
					this.m.BB_AttacksLastTurn++;
				}
			}

			q.onMovementFinished = @(__original) function( )
			{
				local bb_race_type = (this.getContainer().getActor().m.Flags.get("race_value") || 0);
				
				if(bb_race_type == 7) //zombie
				{
					local tile = this.getContainer().getActor().getTile();
					if (tile.IsCorpseSpawned)
					{
						local corpse = tile.Properties.get("Corpse");
						if (!("WasUsedForZombieEating" in corpse))
						{
							local actor = this.getContainer().getActor();
							if (!::Tactical.TurnSequenceBar.isActiveEntity(actor))
							{
								return __original();
							}

							actor.setHitpoints( this.Math.min(actor.getHitpointsMax(), actor.getHitpoints() + 10) );
							actor.setActionPoints( actor.getActionPoints() + 1 );
							actor.setFatigue( this.Math.max(0, actor.getFatigue() - 10) );

							this.spawnIcon("status_effect_07", tile);
							tile.Properties.get("Corpse").WasUsedForZombieEating <- true;
						}
					}
				}

				return __original();
			}
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/xxi_female_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Upon being attacked by an adjacent entity, will attempt to move to an empty adjacent tile while ignoring ZOC."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Upon being attacked by an adjacent entity, will attempt to move to an empty adjacent tile while ignoring ZOC."
				});
				return ret;
			}

			q.onMissed = @(__original) function( _attacker, _skill )
			{
				__original( _attacker, _skill);
				local actor = this.getContainer().getActor();
				local ownTile = actor.getTile();
				if(ownTile.getDistanceTo(_attacker.getTile()) <= 1)
				{
					local tiles = [];
					this.Tactical.queryTilesInRange(ownTile, 1, 1, true, [], this.onQueryEvadeTiles1, tiles);
					if(tiles.len() > 0)
					{
						local teleTarget = tiles[Math.rand(0, tiles.len() - 1)];
						this.Tactical.getNavigator().teleport(actor, teleTarget, null, null, false, 1.5);
					}
					else
					{
						tiles = [];
						this.Tactical.queryTilesInRange(ownTile, 1, 1, true, [], this.onQueryEvadeTiles2, tiles);
						local teleTarget = tiles[Math.rand(0, tiles.len() - 1)];
						this.Tactical.getNavigator().teleport(actor, teleTarget, null, null, false, 1.5);
					}
				}
			}

			q.onDamageReceived = @(__original) function( _attacker, _damageHitpoints, _damageArmor )
			{
				__original( _attacker, _damageHitpoints, _damageArmor );
				
				local actor = this.getContainer().getActor();
				if (!actor.isAlive() || actor.isDying() || !actor.isPlacedOnMap())
				{
					return 0;
				}
				local lorekeeperPotionEffect = actor.m.Skills.getSkillByID("effects.lorekeeper_potion");
				local nineLivesSkill = actor.m.Skills.getSkillByID("perk.nine_lives");
				if(Math.round(actor.m.Hitpoints - _damageHitpoints) <= 0 && actor.m.IsAbleToDie && (lorekeeperPotionEffect == null || lorekeeperPotionEffect.isSpent()) && (nineLivesSkill == null || nineLivesSkill.isSpent()))
				{
					return 0;
				}
				local ownTile = actor.getTile();
				if(ownTile.getDistanceTo(_attacker.getTile()) <= 1)
				{
					local tiles = [];
					this.Tactical.queryTilesInRange(ownTile, 1, 1, true, [], this.onQueryEvadeTiles1, tiles);

					if(tiles.len() > 0)
					{
						local teleTarget = tiles[Math.rand(0, tiles.len() - 1)];
						this.Tactical.getNavigator().teleport(actor, teleTarget, null, null, false, 1.5);
					}
					else
					{
						tiles = [];
						this.Tactical.queryTilesInRange(ownTile, 1, 1, true, [], this.onQueryEvadeTiles2, tiles);
						local teleTarget = tiles[Math.rand(0, tiles.len() - 1)];
						this.Tactical.getNavigator().teleport(actor, teleTarget, null, null, false, 1.5);
					}
				}
			}

			q.onQueryEvadeTiles1 <- function( _tile, _tag )
			{
				if (_tile == null)
				{
					return;
				}
				if (!this.Tactical.isValidTileSquare(_tile.Coords.X, _tile.Coords.Y))
				{
					return;
				}
				if (_tile.Type == this.Const.Tactical.TerrainType.Impassable) 
				{
					return;
				}
				if (!_tile.IsEmpty)
				{
					return;
				}
				local adjTiles = ::MSU.Tile.getNeighbors(_tile);
				foreach( adjTile in adjTiles )
				{
					if(!adjTile.IsEmpty && adjTile.IsOccupiedByActor && adjTile.getEntity() != null && adjTile.getEntity().getFaction() != this.Const.Faction.Player && this.Math.abs(adjTile.Level - _tile.Level) <= 1)
					{
						return;
					}
				}
				_tag.push(_tile);
			}

			q.onQueryEvadeTiles2 <- function( _tile, _tag )
			{
				if (_tile == null)
				{
					return;
				}
				if (!this.Tactical.isValidTileSquare(_tile.Coords.X, _tile.Coords.Y))
				{
					return;
				}
				if (_tile.Type == this.Const.Tactical.TerrainType.Impassable) 
				{
					return;
				}
				if (!_tile.IsEmpty)
				{
					return;
				}
				_tag.push(_tile);
			}
		});
	}

	if( ::mods_getRegisteredMod("mod_necro") != null )
	{
		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/necro_background", function(q) {

			q.m.Minions <- [];

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Gains +1 to all stats for each controlled undead."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Gains +1 to all stats for each controlled undead."
				});
				return ret;
			}

			q.onUpdate = @(__original) function( _properties )
			{
				local numRaised = 0;
				foreach(minion in this.m.Minions)
				{
					if(minion != null && minion.isAlive())
					{
						numRaised++;
					}
				}
				_properties.Bravery += numRaised;
				_properties.Stamina += numRaised;
				_properties.Initiative += numRaised;
				_properties.MeleeSkill += numRaised;
				_properties.RangedSkill += numRaised;
				_properties.MeleeDefense += numRaised;
				_properties.RangedDefense += numRaised;

				__original( _properties);
			}

			q.onRaiseUndead = @(__original) function( _undead ) 
			{
		        this.m.Minions.push(_undead);
		        return __original( _undead );
		    }

			q.onCombatStarted = @(__original) function( )
			{
				this.m.Minions = [];
				return __original();
			}

			q.onCombatFinished = @(__original) function( )
			{
				this.m.Minions = [];
				return __original();
			}
		});
	}

	if( ::mods_getRegisteredMod("earnedFreedom") != null )
	{
		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/ef_freedman_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Immune to root effects (nets, webs, etc.)."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Immune to root effects (nets, webs, etc.)."
				});
				return ret;
			}

			q.onUpdate = @(__original) function( _properties )
			{
				if(this.getContainer().getActor().isPlacedOnMap())
				{
					_properties.IsImmuneToRoot = true;
				}
				__original( _properties);
			}
		});
	}

	if( ::mods_getRegisteredMod("blazing_deserts_plus") != null )
	{
		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/blade_dancer_background", function(q) {

			q.m.BB_KillsThisBattle <- 0;

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Gains +2% damage in melee for each unit this bro has killed this battle."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Gains +2% damage in melee for each unit this bro has killed this battle."
				});
				return ret;
			}

			q.onUpdate = @(__original) function( _properties )
			{
				_properties.MeleeDamageMult *= 1 + (0.02 * this.m.BB_KillsThisBattle);
				__original( _properties);
			}

			q.onTargetKilled = @(__original) function( _targetEntity, _skill )
			{
				this.m.BB_KillsThisBattle += 1;
				return __original( _targetEntity, _skill );
			}

			q.onCombatStarted = @(__original) function( )
			{
				this.m.BB_KillsThisBattle = 0;
				return __original();
			}

			q.onCombatFinished = @(__original) function( )
			{
				this.m.BB_KillsThisBattle = 0;
				return __original();
			}
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/crownling_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Gain bonus fatigue and resolve equal to 10% of daily wage."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Gain bonus fatigue and resolve equal to 10% of daily wage."
				});
				return ret;
			}

			q.onUpdate = @(__original) function( _properties )
			{
				local actor = this.getContainer().getActor();
				local dailyWage = actor.getDailyCost();
				_properties.Stamina += (0.1 * dailyWage);
				_properties.Bravery += (0.1 * dailyWage);
				__original( _properties);
			}
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/indemnifier_background", function(q) {

			q.m.BB_Bonus_AP <- 0;

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "On round start, gain +1 AP for every 25% missing HP."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "On round start, gain +1 AP for every 25% missing HP."
				});
				return ret;
			}

			q.onUpdate = @(__original) function( _properties )
			{
				_properties.ActionPoints += this.m.BB_Bonus_AP;
				__original( _properties);
			}

			q.onRoundEnd = @(__original) function( )
			{
				this.m.BB_Bonus_AP = 0;
				local pct = this.getContainer().getActor().getHitpointsPct();
				if(pct < 0.75)
				{
					this.m.BB_Bonus_AP++;
				}
				if(pct < 0.5)
				{
					this.m.BB_Bonus_AP++;
				}
				if(pct < 0.25)
				{
					this.m.BB_Bonus_AP++;
				}
				return __original();
			}

			q.onCombatStarted = @(__original) function( )
			{
				this.m.BB_Bonus_AP = 0;
				return __original();
			}

			q.onCombatFinished = @(__original) function( )
			{
				this.m.BB_Bonus_AP = 0;
				return __original();
			}
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/priest_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Gains +1 resolve for every two enemies this unit can see."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Gains +1 resolve for every two enemies this unit can see."
				});
				return ret;
			}

			q.onUpdate = @(__original) function( _properties )
			{
				if(this.getContainer().getActor().isPlacedOnMap())
				{
					local units = this.Tactical.Entities.getAllInstances();
					local actor = this.getContainer().getActor();
					local numEnemiesInView = 0;
					foreach( faction in units )
					{
						foreach( unit in faction )
						{
							if (!unit.isAlliedWith(actor) && unit.getTile().getDistanceTo(actor.getTile()) <= _properties.Vision + Math.max(0, actor.getTile().Level - unit.getTile().Level))
							{
								numEnemiesInView++;
							}
						}
					}
					_properties.Bravery += numEnemiesInView * 0.5;
				}
				__original( _properties);
			}
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/treasure_hunter_background", function(q) {

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Gains +20% damage against champions."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Gains +20% damage against champions."
				});
				return ret;
			}

			q.onAnySkillUsed = @(__original) function( _skill, _targetEntity, _properties )
			{
				if( _targetEntity != null )
				{
					if(_skill.isAttack() && ("IsMiniboss" in _targetEntity.m) && _targetEntity.m.IsMiniboss)
					{
						_properties.MeleeDamageMult *= 1.2;
						_properties.RangedDamageMult *= 1.2;
					}
				}
				return __original( _skill, _targetEntity, _properties );
			}
		});
	}

	if( ::mods_getRegisteredMod("of_flesh_and_faith_plus") != null )
	{
		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/oathbreaker_background", function(q) {

			q.m.BB_Incremented_Already <- false;

			q.getGenericTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Suffers a -10 penalty to resolve. Gains +1 resolve for every 2 victorious battles, up to +25."
				});
				return ret;
			}

			q.getTooltip = @(__original) function()
			{
				local ret = __original();
				ret.push({
					id = 10,
					type = "text",
					icon = "ui/icons/special.png",
					text = "Suffers a -10 penalty to resolve. Gains +1 resolve for every 2 victorious battles, up to +25."
				});
				return ret;
			}

			q.onUpdate = @(__original) function( _properties )
			{

				_properties.Bravery += -10 + Math.min(25, ((this.getContainer().getActor().m.Flags.get("mod_background_bonuses.OB_victoriousBattles") || 0) / 2));
				__original( _properties);
			}

			q.onCombatFinished = @(__original) function( )
			{
				if(!this.m.BB_Incremented_Already && this.getContainer().getActor().isPlacedOnMap() && (this.Tactical.Entities.getCombatResult() == this.Const.Tactical.CombatResult.EnemyDestroyed || this.Tactical.Entities.getCombatResult() == this.Const.Tactical.CombatResult.EnemyRetreated))
				{
					this.getContainer().getActor().m.Flags.increment("mod_background_bonuses.OB_victoriousBattles");
					this.m.BB_Incremented_Already = true;
				}
				return __original();
			}
			q.onCombatStarted = @(__original) function( )
			{
				this.m.BB_Incremented_Already = false;
				return __original();
			}
		});
	}

	//if playing reforged, force backgrounds with perk groups related to certain weapons to always roll if forcePerkGroups setting is set
	if( ::mods_getRegisteredMod("mod_reforged") != null )
	{
		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/shepherd_background", function(q) {

			q.getPerkGroupMultiplier = @(__original) function( _groupID, _perkTree )
			{
				if(::modBackgroundBonuses.conf("forcePerkGroups"))
				{
					switch(_groupID)
					{
						case "pg.rf_throwing":
							return -1;

						default:
							return __original(_groupID, _perkTree);
					}
				}
				return __original(_groupID, _perkTree);
			}	
		});

		::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/juggler_background", function(q) {

			q.getPerkGroupMultiplier = @(__original) function( _groupID, _perkTree )
			{
				if(::modBackgroundBonuses.conf("forcePerkGroups"))
				{
					switch(_groupID)
					{
						case "pg.rf_throwing":
							return -1;

						default:
							return __original(_groupID, _perkTree);
					}
				}
				return __original(_groupID, _perkTree);
			}	
		});

		if( ::mods_getRegisteredMod("mod_backgrounds_and_events") != null )
		{
			::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/carpenter_background", function(q) {

				q.getPerkGroupMultiplier = @(__original) function( _groupID, _perkTree )
				{
					if(::modBackgroundBonuses.conf("forcePerkGroups"))
					{
						switch(_groupID)
						{
							case "pg.rf_shield":
								return -1;

							default:
								return __original(_groupID, _perkTree);
						}
					}
					return __original(_groupID, _perkTree);
				}	
			});

			::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/fletcher_background", function(q) {

				q.getPerkGroupMultiplier = @(__original) function( _groupID, _perkTree )
				{
					if(::modBackgroundBonuses.conf("forcePerkGroups"))
					{
						switch(_groupID)
						{
							case "pg.rf_bow":
								return -1;

							default:
								return __original(_groupID, _perkTree);
						}
					}
					return __original(_groupID, _perkTree);
				}	
			});

			::modBackgroundBonuses.HooksMod.hook("scripts/skills/backgrounds/hackflows/pirate_background", function(q) {

				q.getPerkGroupMultiplier = @(__original) function( _groupID, _perkTree )
				{
					if(::modBackgroundBonuses.conf("forcePerkGroups"))
					{
						switch(_groupID)
						{
							case "pg.rf_crossbow":
								return -1;

							default:
								return __original(_groupID, _perkTree);
						}
					}
					return __original(_groupID, _perkTree);
				}	
			});
		}
	}

}, ::Hooks.QueueBucket.Late);

//todo: fix vagabond for roundabout movements
//priest bonus accounting for obstacles
//fix gravedigger/graverobber don't add for unconscious bros left on battlefield
