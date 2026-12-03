#pragma semicolon 1
#pragma newdecls required

#define SELL_AMOUNT 1.0

float SellAmount()
{
	if(Arena_Mode())
		return 1.0;
	return SELL_AMOUNT;
}
bool PapPreviewMode[MAXPLAYERS];
float f_ConfirmSellDo[MAXPLAYERS];

enum
{
	PAP_DESC_BOUGHT,
	PAP_DESC_BOUGHT_AUTO,
	PAP_DESC_PREVIEW,
}

enum
{
	VIEW_TEUTON_NONE,
	VIEW_TEUTON_ONLY,
	VIEW_TEUTON_EXCEPTION,
}

enum
{
	BUY_RESULT_FAILURE = -1,
	BUY_RESULT_CANT_AFFORD,
	BUY_RESULT_ALREADY_HAS_ITEM,
	BUY_RESULT_SUCCESS,
}
enum
{
	WHITEOUT_DISABLE = 0,
	WHITEOUT_ENABLE = 1,
	WHITEOUT_ONLYLOADOUTAUTO = 2,
	WHITEOUT_ONLYLOADOUTAUTO_BLOCKBEFORE = 3
}

enum
{
	ROLE_NONE = 0,
	ROLE_RANGED_DPS,
	ROLE_MELEE_DPS,
	ROLE_MAGE,
	ROLE_MELEE_TANK,
	ROLE_RANGED_TANK,
	ROLE_MAGE_TANK,
	ROLE_HEALER,
	ROLE_BUILDER,
	ROLE_MAX
}

enum
{
	SUBROLE_NONE = 0,
	SUBROLE_SINGLE,
	SUBROLE_AOE,
	SUBROLE_MAX
}

enum
{
	ROLESTAGE_NONE = 0,
	ROLESTAGE_UPGRADE,
	ROLESTAGE_GEAR
}

enum
{
	ROLEMENU_NONE = 0,
	ROLEMENU_RANGED,
	ROLEMENU_MELEE,
	ROLEMENU_MAGE
}

#define ROLEDEBUFF_VULNERABILITY	(1 << 0)
#define ROLEDEBUFF_MITIGATION		(1 << 1)
#define ROLEDEBUFF_CROWD			(1 << 2)
#define ROLEBUFF_DPS				(1 << 0)
#define ROLEBUFF_SURVIVABILITY		(1 << 1)

enum
{
	RNODE_RANGED = 1,
	RNODE_MELEE,
	RNODE_DPS_RANGED_ST,
	RNODE_DPS_RANGED_AOE,
	RNODE_DPS_MELEE_ST,
	RNODE_DPS_MELEE_AOE,
	RNODE_TANK_MELEE,
	RNODE_TANK_RANGED,
	RNODE_HEALER,
	RNODE_BUILDER,
	RNODE_MAGE,
	RNODE_MAGE_ST,
	RNODE_MAGE_AOE,
	RNODE_KITS,
	RNODE_KITS_DPS,
	RNODE_KITS_TANK,
	RNODE_KITS_HEALER,
	RNODE_KITS_BUILDER,
	RNODE_KITS_MAGE,
	RNODE_STAGE,
	RNODE_MAX
}

enum
{
	TCOMP_NONE = 0,
	TCOMP_RANGED,
	TCOMP_RANGED_ST,
	TCOMP_RANGED_AOE,
	TCOMP_MELEE,
	TCOMP_MELEE_ST,
	TCOMP_MELEE_AOE,
	TCOMP_TANK,
	TCOMP_TANK_RANGED,
	TCOMP_TANK_MELEE,
	TCOMP_TANK_MAGE,
	TCOMP_HEALER,
	TCOMP_BUILDER,
	TCOMP_MAGE,
	TCOMP_MAGE_ST,
	TCOMP_MAGE_AOE,
	TCOMP_DEBUFF,
	TCOMP_DEBUFF_VULNERABILITY,
	TCOMP_DEBUFF_MITIGATION,
	TCOMP_DEBUFF_CROWD,
	TCOMP_BUFF,
	TCOMP_BUFF_DPS,
	TCOMP_BUFF_SURVIVABILITY,
	TCOMP_ALL_ST,
	TCOMP_ALL_AOE,
	TCOMP_MAX
}

#define ROLEMENU_FIRST	(-6000)
#define ROLESUB_FIRST	(-100000)
#define ROLESUB_LAST	(-900000)

static const char RoleNames[][] =
{
	"",
	"ranged_dps",
	"melee_dps",
	"mage",
	"melee_tank",
	"ranged_tank",
	"mage_tank",
	"healer",
	"builder"
};

static int ClientRole[MAXPLAYERS];
static int ClientSubRole[MAXPLAYERS];
static int ClientRoleExtra[MAXPLAYERS];
static int ClientRoleItem[MAXPLAYERS];
static int ClientRoleLock[MAXPLAYERS];
static int RoleMenuReturn[MAXPLAYERS];

static int RoleSkipNode[MAXPLAYERS];
static bool RoleGearPhase[MAXPLAYERS];

static int RoleWeaponNode[MAXPLAYERS];
static bool RoleStepHold[MAXPLAYERS];

static bool RoleLoadoutPaid[MAXPLAYERS];

static int RoleNpcFrom[MAXPLAYERS];
static int RoleNpcReturn[MAXPLAYERS];

static int TeamCompPage[MAXPLAYERS];
static int TeamCompWeapon[MAXPLAYERS];
static int TeamCompShow[MAXPLAYERS];
static int TeamCompRole[MAXPLAYERS];
static int TeamCompSub[MAXPLAYERS];
static int TeamCompExtra[MAXPLAYERS];
static int TeamCompDebuff[MAXPLAYERS];
static int TeamCompBuff[MAXPLAYERS];

static int RoleCountRole[ROLE_MAX];
static int RoleCountSub[SUBROLE_MAX];
static int RoleStarterDefiner;
static bool RoleStarterKit;
static bool RoleStarterGear;
static bool RoleAutoEquipBuy;
static int RoleStarterRole;
static bool RoleStarterReopen;
static bool RoleListLocked;
static int RoleListRole;
static int RoleListNode;
static int RoleListMenu;
static int RoleListCat;
static int RoleListSub;
static bool RoleListAll;
static bool RoleListCanBuy;
static bool RoleListUpgradeLeft;

#define ROLE_SALE_MAX	64
#define ROLE_SALE_DEPTH	4
static int RoleSaleCount;
static int RoleSaleItem[ROLE_SALE_MAX];
static int RoleSaleMark[ROLE_SALE_MAX];
static int RoleSaleUp[ROLE_SALE_MAX][ROLE_SALE_DEPTH];

#define ROLE_SORT_MAX	256
static ArrayList RoleOrder;
enum struct ItemInfo
{
	int Cost;
	int Cost_Unlock;
	char Desc[256];
	char Rogue_Desc[256];
	char ExtraDesc[256];
	char ExtraDesc_1[256];
	
	bool HasNoClip;
	bool NoSafeClip;
	bool SemiAuto;
	
	bool SemiAuto_SingularReload;
	
	bool NoHeadshot;
	
	float SemiAutoStats_FireRate;
	int SemiAutoStats_MaxAmmo;
	float SemiAutoStats_ReloadTime;
	
	bool NoLagComp;
	bool OnlyLagCompCollision;
	bool OnlyLagCompAwayEnemy;
	bool ExtendBoundingBox;
	bool DontMoveBuildingComp;
	bool DontMoveAlliedNpcs;
	bool BlockLagCompInternal;

	int IsWand;
	bool IsWrench;
	bool Visible_BuildingStats;
	bool IsSupport;
	bool IsAlone;
	bool InternalMeleeTrace;
	
	char Classname[36];
	char Custom_Name[64];

	int Index;
	int Attrib[32];
	float Value[32];
	int Attribs;

	int Index2;
	int Attrib2[32];
	float Value2[32];
	int Attribs2;

	int Ammo;
	int AmmoBuyMenuOnly;
	
	int Reload_ModeForce;
	float Backwards_Walk_Penalty;

	float DamageFallOffForWeapon; //Can this accept reversed?

	float BackstabCD;
	float BackstabDMGMulti;
	float BackstabHealOverThisTime;
	float BackstabHealTotal;
	bool BackstabLaugh;
	bool NoRefundWanted;
	float BackstabDmgPentalty;
	
	Function FuncAttack;
	Function FuncAttackInstant;
	Function FuncAttack2;
	Function FuncAttack3;
	Function FuncReload4;
	Function FuncOnDeploy;
	Function FuncOnHolster;
	Function Func_OnPlayerRunCmd;
	Function Func_WeaponCreated;
	Function Func_MapStart;
	Function Func_OnKill;
	Function Func_TakeDamage_Take;
	Function Func_TakeDamage_Deal;
	Function Func_TakeDamage_Post;
	Function Func_CustomTraceMelee;
	Function Func_OnInteractAlly;
	Function Func_OnEntityBuild;

	Function FuncOnPap;

	int WeaponSoundIndexOverride;
	int WeaponModelIndexOverride;
	float WeaponSizeOverride;
	float WeaponSizeOverrideViewmodel;
	char WeaponModelOverride[128];
//	char WeaponSoundOverrideString[255];
	char WeaponHudExtra[16];
	float ThirdpersonAnimModif;
	int WeaponVMTExtraSetting;
	int Weapon_Bodygroup;
	int Weapon_FakeIndex;
	float WeaponVolumeStiller;
	float WeaponVolumeRange;
	
	int Attack3AbilitySlot;
	bool VisualDescOnly;
	
	int SpecialAdditionViaNonAttribute; //better then spamming attribs.
	int SpecialAdditionViaNonAttributeInfo; //better then spamming attribs.

	int SpecialAttribRules;
	int SpecialAttribRules_2;

	int WeaponArchetype;
	int WeaponFaction1;
	int WeaponFaction2;
	int WeaponForceClass;
	
	int CustomWeaponOnEquip;
	int Weapon_Override_Slot;
	int Melee_AttackDelayFrame;
	bool Melee_Allows_Headshots;
	
	int ScrapCost;
	int UnboxRarity;
	bool CannotBeSavedByCookies;
	Function FuncOnBuy;
	Function FuncOnUnequipOrSell;
	int PackBranches;
	int PackSkip;
	int Role;
	int SubRole;
	int RoleDebuff;
	int RoleBuff;

	void Self(ItemInfo info)
	{
		info = this;
	}
	
	bool SetupKV(KeyValues kv, const char[] name, const char[] prefix="")
	{
		static char buffer[512];
		
		Format(buffer, sizeof(buffer), "%scost", prefix);
		this.Cost = kv.GetNum(buffer, -1);
		if(this.Cost < 0)
			return false;

		Format(buffer, sizeof(buffer), "%scost_unlock", prefix);
		this.Cost_Unlock = kv.GetNum(buffer, this.Cost);
		
		Format(buffer, sizeof(buffer), "%sdesc", prefix);
		kv.GetString(buffer, this.Desc, 256);

		Format(buffer, sizeof(buffer), "%sextra_desc", prefix);
		kv.GetString(buffer, this.ExtraDesc, 256);

		Format(buffer, sizeof(buffer), "%sextra_desc_more", prefix);
		kv.GetString(buffer, this.ExtraDesc_1, 256);

		Format(buffer, sizeof(buffer), "%srogue_desc", prefix);
		kv.GetString(buffer, this.Rogue_Desc, 256);
		
		Format(buffer, sizeof(buffer), "%sclassname", prefix);
		kv.GetString(buffer, this.Classname, 36);

		Format(buffer, sizeof(buffer), "%sindex", prefix);
		this.Index = kv.GetNum(buffer);

		Format(buffer, sizeof(buffer), "%sindex_2", prefix);
		this.Index2 = kv.GetNum(buffer);
		
		Format(buffer, sizeof(buffer), "%sammo", prefix);
		this.Ammo = kv.GetNum(buffer);

		Format(buffer, sizeof(buffer), "%sammoBuyOnly", prefix);
		this.AmmoBuyMenuOnly = kv.GetNum(buffer);
		
		Format(buffer, sizeof(buffer), "%sreload_mode", prefix);
		this.Reload_ModeForce = kv.GetNum(buffer);

		Format(buffer, sizeof(buffer), "%sdamage_falloff", prefix);
		this.DamageFallOffForWeapon		= kv.GetFloat(buffer, 0.9);

		Format(buffer, sizeof(buffer), "%sbackwards_walk_penalty", prefix);
		this.Backwards_Walk_Penalty		= kv.GetFloat(buffer, 0.7);

		Format(buffer, sizeof(buffer), "%sbackstab_cd", prefix);
		this.BackstabCD				= kv.GetFloat(buffer, 1.5);
		
		Format(buffer, sizeof(buffer), "%sbackstab_dmg_multi", prefix);
		this.BackstabDMGMulti		= kv.GetFloat(buffer, 0.0);
		
		Format(buffer, sizeof(buffer), "%sheal_over_this_time", prefix);
		this.BackstabHealOverThisTime		= kv.GetFloat(buffer, 0.0);

		Format(buffer, sizeof(buffer), "%sbackstab_total_heal", prefix);
		this.BackstabHealTotal		= kv.GetFloat(buffer, 0.0);

		Format(buffer, sizeof(buffer), "%sbackstab_laugh", prefix);
		this.BackstabLaugh		= view_as<bool>(kv.GetNum(buffer, 0));

		Format(buffer, sizeof(buffer), "%sno_refund_allowed", prefix);
		this.NoRefundWanted = view_as<bool>(kv.GetNum(buffer));

		//Format(buffer, sizeof(buffer), "%ssniperfix", prefix);
		//this.SniperBugged = view_as<bool>(kv.GetNum(buffer));
		
		/*
		
			//LagCompArgs, instead of harcoding indexes i will use bools and shit.
				
			"lag_comp" 						"0"
			"lag_comp_comp_collision" 		"0"
			"lag_comp_ignore_player" 		"0"
			"lag_comp_dont_move_building" 	"1"
				
			//These are the defaults for anything that shouldnt trigger lag comp at all.
				
		*/
		
		Format(buffer, sizeof(buffer), "%slag_comp", prefix);
		this.NoLagComp				= view_as<bool>(kv.GetNum(buffer));
		
		Format(buffer, sizeof(buffer), "%slag_comp_collision", prefix);
		this.OnlyLagCompCollision	= view_as<bool>(kv.GetNum(buffer));
		
		Format(buffer, sizeof(buffer), "%slag_comp_away_everything_enemy", prefix);
		this.OnlyLagCompAwayEnemy	= view_as<bool>(kv.GetNum(buffer));
		
		Format(buffer, sizeof(buffer), "%slag_comp_extend_boundingbox", prefix);
		this.ExtendBoundingBox		= view_as<bool>(kv.GetNum(buffer));
		
		Format(buffer, sizeof(buffer), "%slag_comp_dont_move_building", prefix);
		this.DontMoveBuildingComp	= view_as<bool>(kv.GetNum(buffer));
	
		Format(buffer, sizeof(buffer), "%slag_comp_dont_allied_npc", prefix);
		this.DontMoveAlliedNpcs	= view_as<bool>(kv.GetNum(buffer));
		
		Format(buffer, sizeof(buffer), "%slag_comp_block_internal", prefix);
		this.BlockLagCompInternal	= view_as<bool>(kv.GetNum(buffer));
		
		Format(buffer, sizeof(buffer), "%sno_clip", prefix);
		this.HasNoClip				= view_as<bool>(kv.GetNum(buffer));
		
		Format(buffer, sizeof(buffer), "%sno_safeclip", prefix);
		this.NoSafeClip				= view_as<bool>(kv.GetNum(buffer));
		
		Format(buffer, sizeof(buffer), "%ssemi_auto", prefix);
		this.SemiAuto				= view_as<bool>(kv.GetNum(buffer));
		
		Format(buffer, sizeof(buffer), "%sno_headshot", prefix);
		this.NoHeadshot				= view_as<bool>(kv.GetNum(buffer));

		Format(buffer, sizeof(buffer), "%sis_a_wand", prefix);
		this.IsWand	= view_as<int>(kv.GetNum(buffer));

		Format(buffer, sizeof(buffer), "%sis_a_wrench", prefix);
		this.IsWrench	= view_as<bool>(kv.GetNum(buffer));

		Format(buffer, sizeof(buffer), "%svisible_building_stats", prefix);
		this.Visible_BuildingStats	= view_as<bool>(kv.GetNum(buffer));

		Format(buffer, sizeof(buffer), "%sis_a_support", prefix);
		this.IsSupport	= view_as<bool>(kv.GetNum(buffer));

		Format(buffer, sizeof(buffer), "%signore_upgrades", prefix);
		this.IsAlone	= view_as<bool>(kv.GetNum(buffer));

		Format(buffer, sizeof(buffer), "%sinternal_melee_trace", prefix);
		this.InternalMeleeTrace	= view_as<bool>(kv.GetNum(buffer, 1));
		
		Format(buffer, sizeof(buffer), "%ssemi_auto_stats_fire_rate", prefix);
		this.SemiAutoStats_FireRate				= kv.GetFloat(buffer);
		
		Format(buffer, sizeof(buffer), "%ssemi_auto_stats_maxAmmo", prefix);
		this.SemiAutoStats_MaxAmmo				= kv.GetNum(buffer);
		
		Format(buffer, sizeof(buffer), "%ssemi_auto_stats_reloadtime", prefix);
		this.SemiAutoStats_ReloadTime			= kv.GetFloat(buffer);
	
		Format(buffer, sizeof(buffer), "%sweapon_sound_index_override", prefix);
		this.WeaponSoundIndexOverride	= view_as<bool>(kv.GetNum(buffer, 0));

	//	Format(buffer, sizeof(buffer), "%ssound_weapon_override_string", prefix);
	//	kv.GetString(buffer, this.WeaponSoundOverrideString, sizeof(buffer));

		Format(buffer, sizeof(buffer), "%smodel_weapon_override", prefix);
		kv.GetString(buffer, this.WeaponModelOverride, sizeof(this.WeaponModelOverride));

		Format(buffer, sizeof(buffer), "%sweapon_hud_extra", prefix);
		kv.GetString(buffer, this.WeaponHudExtra, sizeof(this.WeaponHudExtra));
		
		Format(buffer, sizeof(buffer), "%sweapon_vmt_setting", prefix);
		this.WeaponVMTExtraSetting	= view_as<bool>(kv.GetNum(buffer, -1));

		Format(buffer, sizeof(buffer), "%sweapon_bodygroup", prefix);
		this.Weapon_Bodygroup	= kv.GetNum(buffer, -1);

		Format(buffer, sizeof(buffer), "%sweapon_fakeindex", prefix);
		this.Weapon_FakeIndex	= kv.GetNum(buffer, -1);

		Format(buffer, sizeof(buffer), "%sweapon_custom_size", prefix);
		this.WeaponSizeOverride			= kv.GetFloat(buffer, 1.0);

		Format(buffer, sizeof(buffer), "%smodif_attackspeed_anim", prefix);
		this.ThirdpersonAnimModif			= kv.GetFloat(buffer, 1.0);

		Format(buffer, sizeof(buffer), "%sweapon_custom_size_viewmodel", prefix);
		this.WeaponSizeOverrideViewmodel			= kv.GetFloat(buffer, 1.0);

		Format(buffer, sizeof(buffer), "%sweapon_volume_stiller", prefix);
		this.WeaponVolumeStiller			= kv.GetFloat(buffer, 1.0);

		Format(buffer, sizeof(buffer), "%sweapon_volume_range", prefix);
		this.WeaponVolumeRange		= kv.GetFloat(buffer, 1.0);

		Format(buffer, sizeof(buffer), "%sbackstab_multi_dmg_penalty_bosses", prefix);
		this.BackstabDmgPentalty			= kv.GetFloat(buffer, 1.0);

		if(this.WeaponModelOverride[0])
		{
			this.WeaponModelIndexOverride = PrecacheModel(this.WeaponModelOverride, true);
		}
		else
		{
			this.WeaponModelIndexOverride = 0;
		}
	
		
		Format(buffer, sizeof(buffer), "%sfunc_attack", prefix);
		kv.GetString(buffer, buffer, sizeof(buffer));
		this.FuncAttack = GetFunctionByName(null, buffer);
		
		Format(buffer, sizeof(buffer), "%sfunc_attack_immediate", prefix);
		kv.GetString(buffer, buffer, sizeof(buffer));
		this.FuncAttackInstant = GetFunctionByName(null, buffer);
		
		Format(buffer, sizeof(buffer), "%sfunc_attack2", prefix);
		kv.GetString(buffer, buffer, sizeof(buffer));
		this.FuncAttack2 = GetFunctionByName(null, buffer);
		
		Format(buffer, sizeof(buffer), "%sfunc_attack3", prefix);
		kv.GetString(buffer, buffer, sizeof(buffer));
		this.FuncAttack3 = GetFunctionByName(null, buffer);
		
		Format(buffer, sizeof(buffer), "%sfunc_reload", prefix);
		kv.GetString(buffer, buffer, sizeof(buffer));
		this.FuncReload4 = GetFunctionByName(null, buffer);
		
		Format(buffer, sizeof(buffer), "%sfunc_ondeploy", prefix);
		kv.GetString(buffer, buffer, sizeof(buffer));
		this.FuncOnDeploy = GetFunctionByName(null, buffer);
		
		Format(buffer, sizeof(buffer), "%sfunc_onholster", prefix);
		kv.GetString(buffer, buffer, sizeof(buffer));
		this.FuncOnHolster = GetFunctionByName(null, buffer);

		Format(buffer, sizeof(buffer), "%sfunc_onplayerruncmd", prefix);
		kv.GetString(buffer, buffer, sizeof(buffer));
		this.Func_OnPlayerRunCmd = GetFunctionByName(null, buffer);

		Format(buffer, sizeof(buffer), "%sfunc_ontakedamage_take", prefix);
		kv.GetString(buffer, buffer, sizeof(buffer));
		this.Func_TakeDamage_Take = GetFunctionByName(null, buffer);

		Format(buffer, sizeof(buffer), "%sfunc_ontakedamage_take_post", prefix);
		kv.GetString(buffer, buffer, sizeof(buffer));
		this.Func_TakeDamage_Post = GetFunctionByName(null, buffer);

		Format(buffer, sizeof(buffer), "%sfunc_onkill", prefix);
		kv.GetString(buffer, buffer, sizeof(buffer));
		this.Func_OnKill = GetFunctionByName(null, buffer);

		Format(buffer, sizeof(buffer), "%sfunc_oninteractally", prefix);
		kv.GetString(buffer, buffer, sizeof(buffer));
		this.Func_OnInteractAlly = GetFunctionByName(null, buffer);

		Format(buffer, sizeof(buffer), "%sfunc_onbuildentity", prefix);
		kv.GetString(buffer, buffer, sizeof(buffer));
		this.Func_OnEntityBuild = GetFunctionByName(null, buffer);

		Format(buffer, sizeof(buffer), "%sfunc_ontakedamage_deal", prefix);
		kv.GetString(buffer, buffer, sizeof(buffer));
		this.Func_TakeDamage_Deal = GetFunctionByName(null, buffer);

		Format(buffer, sizeof(buffer), "%sfunc_customtracemelee", prefix);
		kv.GetString(buffer, buffer, sizeof(buffer));
		this.Func_CustomTraceMelee = GetFunctionByName(null, buffer);

		Format(buffer, sizeof(buffer), "%sfunc_weaponcreated", prefix);
		kv.GetString(buffer, buffer, sizeof(buffer));
		this.Func_WeaponCreated = GetFunctionByName(null, buffer);

		Format(buffer, sizeof(buffer), "%sfunc_mapstart", prefix);
		kv.GetString(buffer, buffer, sizeof(buffer));
		this.Func_MapStart = GetFunctionByName(null, buffer);

		if(this.Func_MapStart != INVALID_FUNCTION)
		{
			Call_StartFunction(null, this.Func_MapStart);
			Call_Finish();

		}


		Format(buffer, sizeof(buffer), "%sfunc_onpap", prefix);
		kv.GetString(buffer, buffer, sizeof(buffer));
		this.FuncOnPap = GetFunctionByName(null, buffer);
		
		Format(buffer, sizeof(buffer), "%sint_ability_onequip", prefix);
		this.CustomWeaponOnEquip 		= kv.GetNum(buffer);

		Format(buffer, sizeof(buffer), "%soverride_weapon_slot", prefix);
		this.Weapon_Override_Slot 		= kv.GetNum(buffer, -1);

		Format(buffer, sizeof(buffer), "%smelee_attack_frame_delay", prefix);
		this.Melee_AttackDelayFrame 		= kv.GetNum(buffer, 12);

		
		Format(buffer, sizeof(buffer), "%smelee_can_headshot", prefix);
		this.Melee_Allows_Headshots 		= view_as<bool>(kv.GetNum(buffer, 0));
		
		Format(buffer, sizeof(buffer), "%sattack_3_ability_slot", prefix);
		this.Attack3AbilitySlot			= kv.GetNum(buffer);
		
		Format(buffer, sizeof(buffer), "%svisual_desc_only", prefix);
		this.VisualDescOnly			= view_as<bool>(kv.GetNum(buffer, 0));
		
		Format(buffer, sizeof(buffer), "%sspecial_attribute", prefix);
		this.SpecialAdditionViaNonAttribute			= kv.GetNum(buffer);

		Format(buffer, sizeof(buffer), "%sspecial_attribute_info", prefix);
		this.SpecialAdditionViaNonAttributeInfo			= kv.GetNum(buffer, 0);
		
		static char buffers[64][16];
		Format(buffer, sizeof(buffer), "%sattributes", prefix);
		kv.GetString(buffer, buffer, sizeof(buffer));
		this.Attribs = ExplodeString(buffer, ";", buffers, sizeof(buffers), sizeof(buffers[])) / 2;
		for(int i; i < this.Attribs; i++)
		{
			this.Attrib[i] = StringToInt(buffers[i*2]);
			if(!this.Attrib[i])
			{
				LogMessage("Found invalid attribute on '%s'", name);
				this.Attribs = i;
				break;
			}
			
			this.Value[i] = StringToFloat(buffers[i*2+1]);
		}

		
		Format(buffer, sizeof(buffer), "%sattributes_check", prefix);
		this.SpecialAttribRules			= kv.GetNum(buffer);
		
		Format(buffer, sizeof(buffer), "%sattributes_2", prefix);
		kv.GetString(buffer, buffer, sizeof(buffer));
		this.Attribs2 = ExplodeString(buffer, ";", buffers, sizeof(buffers), sizeof(buffers[])) / 2;
		for(int i; i<this.Attribs2; i++)
		{
			this.Attrib2[i] = StringToInt(buffers[i*2]);
			if(!this.Attrib2[i])
			{
				LogMessage("Found invalid attribute_2 on '%s'", name);
				this.Attribs2 = i;
				break;
			}
			
			this.Value2[i] = StringToFloat(buffers[i*2+1]);
		}

		
		Format(buffer, sizeof(buffer), "%sattributes_check_2", prefix);
		this.SpecialAttribRules_2			= kv.GetNum(buffer);

		Format(buffer, sizeof(buffer), "%sweapon_archetype", prefix);
		this.WeaponArchetype			= kv.GetNum(buffer, 0);
		if(this.WeaponArchetype < 0 || this.WeaponArchetype >= sizeof(ItemArchetype))
		{
			this.WeaponArchetype = 0;
		}

		Format(buffer, sizeof(buffer), "%sweapon_faction", prefix);
		this.WeaponFaction1 = kv.GetNum(buffer);

		Format(buffer, sizeof(buffer), "%sweapon_faction2", prefix);
		this.WeaponFaction2 = kv.GetNum(buffer);

		Format(buffer, sizeof(buffer), "%sviewmodel_force_class", prefix);
		this.WeaponForceClass			= kv.GetNum(buffer, 0);

		Format(buffer, sizeof(buffer), "%sfunc_onbuy", prefix);
		kv.GetString(buffer, buffer, sizeof(buffer));
		this.FuncOnBuy = GetFunctionByName(null, buffer);

		Format(buffer, sizeof(buffer), "%sfunc_onunequip", prefix);
		kv.GetString(buffer, buffer, sizeof(buffer));
		this.FuncOnUnequipOrSell = GetFunctionByName(null, buffer);

		/*Format(buffer, sizeof(buffer), "%stier", prefix);
		this.Tier = kv.GetNum(buffer, -1);
		
		Format(buffer, sizeof(buffer), "%srarity", prefix);
		this.Rarity = kv.GetNum(buffer);
		if(this.Rarity > HighestTier)
			HighestTier = this.Rarity;*/
		
		Format(buffer, sizeof(buffer), "%sscrap_cost", prefix);
		this.ScrapCost = kv.GetNum(buffer, -1);

		Format(buffer, sizeof(buffer), "%sunbox_rarity", prefix);
		this.UnboxRarity = kv.GetNum(buffer, -1);
		
		Format(buffer, sizeof(buffer), "%scannotbesaved", prefix);
		this.CannotBeSavedByCookies = view_as<bool>(kv.GetNum(buffer));

		Format(buffer, sizeof(buffer), "%srole", prefix);
		kv.GetString(buffer, buffer, sizeof(buffer));
		this.Role = buffer[0] ? Store_RoleFromName(buffer) : -1;

		Format(buffer, sizeof(buffer), "%ssubrole", prefix);
		kv.GetString(buffer, buffer, sizeof(buffer));
		this.SubRole = buffer[0] ? Store_SubRoleFromName(buffer) : -1;

		Format(buffer, sizeof(buffer), "%srole_debuff", prefix);
		kv.GetString(buffer, buffer, sizeof(buffer));
		this.RoleDebuff = buffer[0] ? Store_RoleEffectMask(buffer, true) : -1;

		Format(buffer, sizeof(buffer), "%srole_buff", prefix);
		kv.GetString(buffer, buffer, sizeof(buffer));
		this.RoleBuff = buffer[0] ? Store_RoleEffectMask(buffer, false) : -1;

		Format(buffer, sizeof(buffer), "%spappaths", prefix);
		this.PackBranches = kv.GetNum(buffer, 1);
		
		Format(buffer, sizeof(buffer), "%spapskip", prefix);
		this.PackSkip = kv.GetNum(buffer);

		Format(buffer, sizeof(buffer), "%scustom_name", prefix);
		kv.GetString(buffer, this.Custom_Name, 64);

		return true;
	}
}

enum struct Item
{
	char Name[64];
	int Section;
	int Scale;
	int CostPerWave;
	int MaxCost;
	int MaxScaled;
	int Level;
	int Slot;
	bool Starter;
	bool ParentKit;
	bool ChildKit;
	bool MaxBarricadesBuild;
	bool Hidden;
	int WhiteOut;
	bool IgnoreSlots;
	char Tags[256];
	char Author[128];
	bool NoKit;
	bool ForceAllowWithKit; //For wrenches.
	bool Internal_ClickEnhance;
	int ViewTeutonOnly;
	
	ArrayList ItemInfos;
	
	int Owned[MAXPLAYERS];
	int Scaled[MAXPLAYERS];
	bool Equipped[MAXPLAYERS];
	int Sell[MAXPLAYERS];
	int BuyWave[MAXPLAYERS];
	int BuyPrice[MAXPLAYERS];
	float Cooldown1[MAXPLAYERS];
	float Cooldown2[MAXPLAYERS];
	float Cooldown3[MAXPLAYERS];
	int CurrentClipSaved[MAXPLAYERS];
	float m_flNextPrimaryAttack[MAXPLAYERS];
	bool BoughtBefore[MAXPLAYERS];
	int RogueBoughtRecently[MAXPLAYERS];
	bool AutoBought[MAXPLAYERS];
	
	bool NPCSeller;
	float NPCSeller_Discount;
	int NPCSeller_WaveStart;
	int NPCWeapon;
	bool NPCWeaponAlways;
	int GiftId;
	bool GregBlockSell;
	bool StaleCost;
	int GregOnlySell;
	bool RogueAlwaysSell;

	int RoleMask;
	int CatRoleMask;
	bool RoleMulti;
	bool RoleAddon;
	bool RoleFree;
	int RoleCountExtra;
	int RoleAutoEquip;
	int RoleStage;
	int RoleMenu;
	bool RoleReplaced;
	int RoleShow;
	char RoleShowName[64];
	int RoleOpenStage;
	bool RoleGrigori;

	int StarterCost;
	
	bool GetItemInfo(int index, ItemInfo info)
	{
		if(!this.ItemInfos || index >= this.ItemInfos.Length)
		{
			static ItemInfo BlankInfo;
			info = BlankInfo;
			return false;
		}
		
		this.ItemInfos.GetArray(index, info);
		return true;
	}
}

static const char AmmoNames[][] =
{
	"N/A",
	"Primary",
	"Secondary",
	"Scrap Metal",
	"Ball",
	"Food",
	"Jar",
	"Pistol Magazines",
	"Rockets",
	"Flamethrower Tank",
	"Flares",
	"Grenades",
	"Stickybombs",
	"Minigun Barrel",
	"Custom Bolt",
	"Medical Syringes",
	"Sniper Rifle Rounds",
	"Arrows",
	"SMG Magazines",
	"Revolver Rounds",
	"Shotgun Shells",
	"Healing Medicine",
	"Medigun Fluid",
	"Laser Battery",
	"Hand Grenade",
	"Potion Supply",
	"N/A",
	"N/A",
	"N/A"
};

static Handle AutoSaveTimer;
static ArrayList StoreItems;
static int NPCOnly[MAXPLAYERS];
static int NPCCash[MAXPLAYERS];
//static int NPCTarget[MAXPLAYERS];
static bool InLoadoutMenu[MAXPLAYERS];
//static KeyValues StoreBalanceLog;
static ArrayList StoreTags;
static ArrayList ChoosenTags[MAXPLAYERS];
static bool UsingChoosenTags[MAXPLAYERS];
static int LastMenuPage[MAXPLAYERS];
static int CurrentMenuPage[MAXPLAYERS];
static int CurrentMenuItem[MAXPLAYERS];
static Item LastBoughtWeapon[MAXPLAYERS];

static bool HasMultiInSlot[MAXPLAYERS][6];
static Function HolsterFunc[MAXPLAYERS] = {INVALID_FUNCTION, ...};
static bool HasBlacklistOrWhitelist;

bool IsInLoadoutMenu(int client)
{
	return InLoadoutMenu[client];
}
enum struct AutoPapInfo
{
	int index;
	int level;
}

static ArrayList AutoPapList[MAXPLAYERS + 1];
static int NextAutoBuy[MAXPLAYERS + 1];

void Store_OnCached(int client)
{
	if(!Store_HasNamedItem(client, "ZR Contest Nominator [???] Cash"))
	{
		int amount;

		if(Items_HasNamedItem(client, "ZR Contest 2024 Top 10"))
		{
			amount = 100;
		}
		else if(Items_HasNamedItem(client, "ZR Contest 2024 Top 20"))
		{
			amount = 75;
		}
		else if(Items_HasNamedItem(client, "ZR Contest 2024 Top 30"))
		{
			amount = 50;
		}
		
		if(Items_HasNamedItem(client, "ZR Contest 2024 Artist"))
			amount += 50;
		
		amount += SkillTree_GetByName(client, "Cash Up 1") * 2;
		amount += SkillTree_GetByName(client, "Cash Up 1 Infinite") / 5;
		amount += SkillTree_GetByName(client, "Cash Up 1 High") * 20;
		amount += SkillTree_GetByName(client, "Cash Up Barney 1") * 30;

		if(amount)
		{
			Store_SetNamedItem(client, "ZR Contest Nominator [???] Cash", 1);
			//Building_GiveRewardsUse(0, client, amount);
			CashReceivedNonWave[client] += amount;
			CashSpent[client] -= amount;
			CashSpentLoadout[client] -= amount;
		}
	}

	if(Items_HasNamedItem(client, "ZR Content Creator [???]"))
	{
		if(!Store_HasNamedItem(client, "ZR Content Creator [???] Cash"))
		{
			Store_SetNamedItem(client, "ZR Content Creator [???] Cash", 1);
			//Building_GiveRewardsUse(0, client, 50);
			CashReceivedNonWave[client] += 50;
			CashSpent[client] -= 50;
			CashSpentLoadout[client] -= 50;
		}
	}
}

void Store_WeaponSwitch(int client, int weapon)
{
	if(HolsterFunc[client] != INVALID_FUNCTION)
	{
		Call_StartFunction(null, HolsterFunc[client]);
		Call_PushCell(client);
		Call_Finish();

		HolsterFunc[client] = INVALID_FUNCTION;
	}

	if(weapon != -1)
	{
		EntityFuncPlayerRunCmd[client] 	= EntityFuncPlayerRunCmd[weapon];
		EntityOnAllyInteract[client] 		= EntityOnAllyInteract[weapon];
		EntityOnBuildObject[client] 		= EntityOnBuildObject[weapon];
		if(StoreWeapon[weapon] > 0)
		{
			static ItemInfo info;

			static Item item;
			StoreItems.GetArray(StoreWeapon[weapon], item);

			if(item.Owned[client] > 0 && item.GetItemInfo(item.Owned[client] - 1, info))
			{
				if(info.FuncOnDeploy != INVALID_FUNCTION)
				{
					Call_StartFunction(null, info.FuncOnDeploy);
					Call_PushCell(client);
					Call_PushCell(weapon);
					Call_PushCell(-1);
					Call_Finish();
				}

				HolsterFunc[client] = info.FuncOnHolster;
			}
		}
	}

	Store_RoleUpdate(client, weapon);
}

stock bool Store_ActiveCanMulti(int client)
{
	int weapon = GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon");
	if(weapon != -1)
	{
		char buffer[36];
		GetEntityClassname(weapon, buffer, sizeof(buffer));
		int slot = TF2_GetClassnameSlot(buffer, weapon);
		if(slot >= 0 && slot < sizeof(HasMultiInSlot[]))
			return HasMultiInSlot[client][slot];
	}

	return false;
}

float Ability_Check_Cooldown(int client, int what_slot, int thisWeapon = -1)
{
	int weapon = thisWeapon == -1 ? GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon") : thisWeapon;
	if(weapon != -1)
	{
		if(StoreWeapon[weapon] > 0)
		{
			static Item item;
			StoreItems.GetArray(StoreWeapon[weapon], item);
			
			switch(what_slot)
			{
				case 1:
					return item.Cooldown1[client] - GetGameTime();
				
				case 2:
					return item.Cooldown2[client] - GetGameTime();
				
				case 3:
					return item.Cooldown3[client] - GetGameTime();
			}

			ThrowError("Invalid slot %d", what_slot);
		}
	}
	return 0.0;
}

stock float CooldownReductionAmount(int client)
{
	float Cooldown = 1.0;
	if(CvarInfiniteCash.BoolValue)
		Cooldown *= 0.01;
	if(MazeatItemHas())
	{
		Cooldown *= 0.66;
	}
	if(HasSpecificBuff(client, "Ziberian Flagship Weaponry"))
	{
		Cooldown *= 0.85;
	}
	if(HasSpecificBuff(client, "Dimensional Turbulence"))
	{
		Cooldown *= 0.25;
	}
	if(HasSpecificBuff(client, "Ultra Rapid Fire"))
	{
		Cooldown *= 0.6;
	}
	if(Arena_Mode())
	{
		Cooldown *= 0.75;
	}
	if(i_CurrentEquippedPerk[client] & PERK_ENERGY_DRINK)
		Cooldown *= 0.8;
	if(i_CurrentEquippedPerk[client] & PERK_ENERGY_DRINK_X)
		Cooldown *= 0.6;
		
	return Cooldown;
}

void Ability_Apply_Cooldown(int client, int what_slot, float cooldown, int thisWeapon = -1, bool ignoreCooldown = false)
{
	int weapon = thisWeapon == -1 ? GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon") : thisWeapon;
	if(weapon != -1)
	{
		if(StoreWeapon[weapon] > 0)
			Store_ApplyCooldownIndex(client, StoreWeapon[weapon], what_slot, cooldown, ignoreCooldown);
	}
}

void Store_ApplyCooldownIndex(int client, int index, int what_slot, float cooldown, bool ignoreCooldown = false)
{
	static Item item;
	StoreItems.GetArray(index, item);
#if defined ZR
	if(!ignoreCooldown)
		cooldown *= CooldownReductionAmount(client);
#endif
	
	switch(what_slot)
	{
		case 1:
			item.Cooldown1[client] = cooldown + GetGameTime();
		
		case 2:
			item.Cooldown2[client] = cooldown + GetGameTime();
		
		case 3:
			item.Cooldown3[client] = cooldown + GetGameTime();
		
		default:
			ThrowError("Invalid slot %d", what_slot);
	}
	
	StoreItems.SetArray(index, item);
}

stock float Store_GetCooldownIndex(int client, int index, int what_slot)
{
	static Item item;
	StoreItems.GetArray(index, item);

	switch(what_slot)
	{
		case 1:
			return item.Cooldown1[client] - GetGameTime();
		
		case 2:
			return item.Cooldown2[client] - GetGameTime();
		
		case 3:
			return item.Cooldown3[client] - GetGameTime();
	}

	ThrowError("Invalid slot %d", what_slot);
	return 0.0;
}

void Store_OpenItemPage(int client)
{
	int weapon = GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon");
	if(weapon != -1 && StoreWeapon[weapon] > 0)
	{
		static Item item;
		StoreItems.GetArray(StoreWeapon[weapon], item);
		if(item.Owned[client] && (!item.Hidden || item.ChildKit))
		{
			NPCOnly[client] = 0;
			RoleMenuReturn[client] = 0;
			LastMenuPage[client] = 0;
			MenuPage(client, StoreWeapon[weapon]);
		}
	}
	else
	{
		SPrintToChat(client,"%t", "Cant Display");
	}
}

stock void Store_OpenItemThis(int client, int index)
{
	static Item item;
	StoreItems.GetArray(index, item);
	//if(ItemBuyable(item))
	{
		NPCOnly[client] = 0;
		RoleMenuReturn[client] = 0;
		LastMenuPage[client] = 0;
		MenuPage(client, index);
	}
}

void Store_SwapToItem(int client, int swap, bool SwitchDo = true)
{
	if(swap == -1)
		return;
	
	char classname[36], buffer[36];
	GetEntityClassname(swap, classname, sizeof(classname));

	int slot = TF2_GetClassnameSlot(classname, swap);
	
	int length = GetMaxWeapons(client);
	for(int i; i < length; i++)
	{
		if(GetEntPropEnt(client, Prop_Send, "m_hMyWeapons", i) == swap)
		{
			for(int a; a < length && a != i; a++)
			{
				int weapon = GetEntPropEnt(client, Prop_Send, "m_hMyWeapons", a);
				if(weapon > MaxClients)
				{
					GetEntityClassname(weapon, buffer, sizeof(buffer));
					if(TF2_GetClassnameSlot(buffer, weapon) == slot)
					{
						SetEntPropEnt(client, Prop_Send, "m_hMyWeapons", swap, a);
						SetEntPropEnt(client, Prop_Send, "m_hMyWeapons", weapon, i);
						break;
					}
				}
			}
		}
	}
	if(SwitchDo)
		SetPlayerActiveWeapon(client, swap);
	int WeaponValidCheck = 0;

	//make sure to fake swap aswell!
	while(WeaponValidCheck != swap)
	{
		WeaponValidCheck = Store_CycleItems(client, slot);
		if(WeaponValidCheck == -1)
			break;
	}
}

void Store_SwapItems(int client, bool SwitchDo = true, int activeweaponoverride = -1)
{
	//int suit = GetEntProp(client, Prop_Send, "m_bWearingSuit");
	//if(!suit)
	//	SetEntProp(client, Prop_Send, "m_bWearingSuit", true);

	int active = GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon");
	if(activeweaponoverride != -1)
	{
		active = activeweaponoverride;
	}
	if(active > MaxClients)
	{
		char buffer[36];
		GetEntityClassname(active, buffer, sizeof(buffer));
		
		int slot = TF2_GetClassnameSlot(buffer, active);
		
		int length = GetMaxWeapons(client);
		for(int i; i < length; i++)
		{
			int weapon = GetEntPropEnt(client, Prop_Send, "m_hMyWeapons", i);
			if(weapon == active)	// Active weapon is highest up in our slot
			{
				int lowestI, nextI;
				int lowestE = -1;
				int nextE = -1;
				int switchE = active;
				int switchI = i;
				for(int a; a < length; a++)
				{
					if(a != i)
					{
						weapon = GetEntPropEnt(client, Prop_Send, "m_hMyWeapons", a);
						if(weapon > MaxClients)
						{
							GetEntityClassname(weapon, buffer, sizeof(buffer));
							if(TF2_GetClassnameSlot(buffer, weapon) == slot)
							{
								if(a < switchI)
								{
									switchE = weapon;
									switchI = a;
								}

								if(lowestE == -1 || weapon < lowestE)
								{
									lowestE = weapon;
									lowestI = a;
								}

								if(weapon > active && (nextE == -1 || weapon < nextE))
								{
									nextE = weapon;
									nextI = a;
								}
							}
						}
					}
				}

				if(nextE == -1)
				{
					nextE = lowestE;
					nextI = lowestI;
				}

				/*GetEntityClassname(active, buffer, sizeof(buffer));
				
				GetEntityClassname(switchE, buffer, sizeof(buffer));
				
				if(nextE != -1)
				{
					GetEntityClassname(nextE, buffer, sizeof(buffer));
				}*/

				if(nextE != -1 && switchI != nextI)
				{
					SetEntPropEnt(client, Prop_Send, "m_hMyWeapons", nextE, switchI);
					SetEntPropEnt(client, Prop_Send, "m_hMyWeapons", switchE, nextI);
					
					//GetEntityClassname(nextE, buffer, sizeof(buffer));
					//FakeClientCommand(client, "use %s", buffer);
					if(SwitchDo)
						SetPlayerActiveWeapon(client, nextE);
					//SetEntPropEnt(client, Prop_Send, "m_hActiveWeapon", weapon);
					//SetEntPropFloat(weapon, Prop_Send, "m_flNextPrimaryAttack", GetGameTime() + );
					
					//float time = GetGameTime() + 0.7;
					//if(GetEntPropFloat(client, Prop_Send, "m_flNextAttack") < time)
					//	SetEntPropFloat(client, Prop_Send, "m_flNextAttack", time);
				}
				break;
			}
			else if(weapon != -1)	// Another weapon is highest up in our slot
			{
				GetEntityClassname(weapon, buffer, sizeof(buffer));
				if(TF2_GetClassnameSlot(buffer, weapon) == slot)
				{
					if(SwitchDo)
						SetPlayerActiveWeapon(client, weapon);
					break;
				}
			}
		}
	}

	//if(suit)
	//	SetEntProp(client, Prop_Send, "m_bWearingSuit", false);
}

// Returns the top most weapon (or -1 for no change)
int Store_CycleItems(int client, int slot, bool ChangeWeapon = true)
{
	char buffer[36];
	
	int topWeapon = -1;
	int firstWeapon = -1;
	int previousIndex = -1;
	int length = GetMaxWeapons(client);
	for(int i; i < length; i++)
	{
		int weapon = GetEntPropEnt(client, Prop_Send, "m_hMyWeapons", i);
		if(weapon != -1)
		{
			GetEntityClassname(weapon, buffer, sizeof(buffer));
			if(TF2_GetClassnameSlot(buffer, weapon) == slot)
			{
				if(firstWeapon == -1)
					firstWeapon = weapon;

				if(previousIndex != -1)
				{
					// Replace this weapon with the previous slot (1 <- 2)
					if(ChangeWeapon)
						SetEntPropEnt(client, Prop_Send, "m_hMyWeapons", weapon, previousIndex);
					if(topWeapon == -1)
						topWeapon = weapon;
				}

				previousIndex = i;
			}
		}
	}

	if(firstWeapon != -1)
	{
		// First to Last (7 <- 0)
		if(ChangeWeapon)
			SetEntPropEnt(client, Prop_Send, "m_hMyWeapons", firstWeapon, previousIndex);
	}

	return topWeapon;
}

void Store_ConfigSetup()
{
	delete AutoSaveTimer;
	Zero(f_ConfirmSellDo);
	ClearAllTempAttributes();
	delete StoreTags;
	StoreTags = new ArrayList(ByteCountToCells(32));

	if(StoreItems)
	{
		Item item;
		int length = StoreItems.Length;
		for(int i; i < length; i++)
		{
			StoreItems.GetArray(i, item);
			delete item.ItemInfos;
		}

		delete StoreItems;
	}
	
//	delete StoreBalanceLog;
	StoreItems = new ArrayList(sizeof(Item));

	VScript_SetupStoreTable();
	
	char buffer[PLATFORM_MAX_PATH];
	BuildPath(Path_SM, buffer, sizeof(buffer), CONFIG_CFG, "weapons");
	KeyValues kv = new KeyValues("Weapons");
	kv.SetEscapeSequences(true);
	kv.ImportFromFile(buffer);
	
	char blacklist[6][32];
	zr_tagblacklist.GetString(buffer, sizeof(buffer));
	int blackcount;
	if(buffer[0])
		blackcount = ExplodeString(buffer, ",", blacklist, sizeof(blacklist), sizeof(blacklist[]));
	
	char whitelist[6][32];
	zr_tagwhitelist.GetString(buffer, sizeof(buffer));
	int whitecount;
	if(buffer[0])
		whitecount = ExplodeString(buffer, ",", whitelist, sizeof(whitelist), sizeof(whitelist[]));
	
	HasBlacklistOrWhitelist = (whitecount > 0 || blackcount > 0);
	
	kv.GotoFirstSubKey();
	do
	{
		ConfigSetup(-1, kv, 0, false, false, whitelist, whitecount, blacklist, blackcount);
	} while(kv.GotoNextKey());

	delete kv;

	Store_RoleSetup();

//	BuildPath(Path_SM, buffer, sizeof(buffer), CONFIG_CFG, "weapons_usagelog");
//	StoreBalanceLog = new KeyValues("UsageLog");
//	StoreBalanceLog.ImportFromFile(buffer);

	AutoSaveTimer = CreateTimer(10.0, AutoSaveTime, 1);

//	Gunsaw_StoreReloaded();
}

static Action AutoSaveTime(Handle timer, int client)
{
	int user = client + 1;
	if(user > MaxClients)
		user = 1;
	
	AutoSaveTimer = CreateTimer(10.0, AutoSaveTime, user);

	if(IsClientInGame(client) && !IsFakeClient(client))
		Database_SaveGameData(client, DBPrio_Normal);
	
	return Plugin_Continue;
}

static void ConfigSetup(int section, KeyValues kv, int hiddenType, bool noKits, bool rogueSell, const char[][] whitelist, int whitecount, const char[][] blacklist, int blackcount)
{
	int cost = hiddenType == 2 ? 0 : kv.GetNum("cost", -1);
	bool isItem = cost >= 0;
	
	char buffer[128], buffers[12][32];
	
	Item item;
	item.Section = section;
	item.Level = kv.GetNum("level");
	item.Hidden = view_as<bool>(kv.GetNum("hidden", hiddenType ? 1 : 0));
	if(whitecount || blackcount)
	{
		kv.GetString("filter", buffer, sizeof(buffer));
		if(buffer[0] || isItem)
		{
			int filters = ExplodeString(buffer, ";", buffers, sizeof(buffers), sizeof(buffers[]));
			
			if(whitecount && (item.Hidden || zr_tagwhitehard.BoolValue))
			{
				item.Hidden = true;
				
				for(int a; a < filters; a++)
				{
					for(int b; b < whitecount; b++)
					{
						if(StrEqual(buffers[a], whitelist[b], false))
						{
							item.Hidden = false;
							break;
						}
					}
					
					if(!item.Hidden)
						break;
				}
			}
			
			if(blackcount)
			{
				for(int a; a < filters; a++)
				{
					for(int b; b < blackcount; b++)
					{
						if(StrEqual(buffers[a], blacklist[b], false))
						{
							item.Hidden = true;
							break;
						}
					}
					
					if(item.Hidden)
						break;
				}
			}
		}
	}

	item.Starter = view_as<bool>(kv.GetNum("starter"));
	item.WhiteOut = view_as<int>(kv.GetNum("whiteout"));
	item.IgnoreSlots = view_as<bool>(kv.GetNum("ignore_equip_region"));
	item.RogueAlwaysSell = view_as<bool>(kv.GetNum("rogue_always_sell", rogueSell ? 1 : 0));
	item.NoKit = view_as<bool>(kv.GetNum("nokit", noKits ? 1 : 0));
	item.ForceAllowWithKit = view_as<bool>(kv.GetNum("forcewithkits"));
	item.Internal_ClickEnhance = view_as<bool>(kv.GetNum("enhanceweapon_click"));
	item.ViewTeutonOnly = kv.GetNum("teuton_only", VIEW_TEUTON_NONE);
	Store_RoleReadItemKeys(kv, item);
	kv.GetString("textstore", item.Name, sizeof(item.Name));
	item.GiftId = item.Name[0] ? Items_NameToId(item.Name) : -1;
	kv.GetSectionName(item.Name, sizeof(item.Name));
	item.Name[0] = CharToUpper(item.Name[0]);
	
	// VSript Table
	kv.SetNum("parent", item.Section);
	kv.SetNum("hidden", item.Hidden ? 1 : 0);
	kv.SetNum("rogue_always_sell", item.RogueAlwaysSell ? 1 : 0);
	kv.SetNum("nokit", item.NoKit ? 1 : 0);

	if(isItem)
	{
		item.Scale = kv.GetNum("scale");
		item.CostPerWave = kv.GetNum("extracost_per_wave");
		item.MaxBarricadesBuild = view_as<bool>(kv.GetNum("max_barricade_buy_logic"));
		item.MaxCost = kv.GetNum("maxcost");
		item.MaxScaled = kv.GetNum("max_times_scale");
		item.Slot = kv.GetNum("slot", -1);
		item.GregBlockSell = view_as<bool>(kv.GetNum("greg_block_sell"));
		item.StaleCost = view_as<bool>(kv.GetNum("stale_cost"));
		item.StarterCost = kv.GetNum("starter_cost");
		item.GregOnlySell = kv.GetNum("greg_only_sell");
		item.NPCWeapon = kv.GetNum("npc_type", -1);
		item.NPCWeaponAlways = item.NPCWeapon > 9;
		item.ChildKit = hiddenType == 2;
		
		// VSript Table
		kv.SetNum("childkit", hiddenType == 2 ? 1 : 0);
		VScript_AddStoreTable(kv, item.Name);

		if(!item.ChildKit)
		{
			item.ParentKit = view_as<bool>(kv.GetNum("weaponkit"));
			
			kv.GetString("author", item.Author, sizeof(item.Author));
			kv.GetString("tags", item.Tags, sizeof(item.Tags));
			
			int tags = ExplodeString(item.Tags, ";", buffers, sizeof(buffers), sizeof(buffers[]));
			for(int i; i < tags; i++)
			{
				if(StoreTags.FindString(buffers[i]) == -1)
					StoreTags.PushString(buffers[i]);
			}
		}
		
		item.ItemInfos = new ArrayList(sizeof(ItemInfo));
		
		ItemInfo info;
		info.SetupKV(kv, item.Name);
		Store_RoleResolveLevel(info, ROLE_NONE, SUBROLE_NONE, 0, 0);
		int baseRole = info.Role;
		int baseSub = info.SubRole;
		int baseDebuff = info.RoleDebuff;
		int baseBuff = info.RoleBuff;
		item.ItemInfos.PushArray(info);

		if(item.ParentKit)
		{
			if(kv.GotoFirstSubKey())
			{
				int sec = StoreItems.PushArray(item);
				
				do
				{
					ConfigSetup(sec, kv, 2, item.NoKit, item.RogueAlwaysSell, whitelist, 0, blacklist, 0);
				}
				while(kv.GotoNextKey());
				kv.GoBack();
			}
		}
		else
		{
			for(int i=1; ; i++)
			{
				Format(info.Custom_Name, sizeof(info.Custom_Name), "pap_%d_", i);
				if(!info.SetupKV(kv, item.Name, info.Custom_Name))
					break;
				
				Store_RoleResolveLevel(info, baseRole, baseSub, baseDebuff, baseBuff);
				item.ItemInfos.PushArray(info);
			}

			StoreItems.PushArray(item);
		}
	}
	else if(kv.GotoFirstSubKey())
	{
		// VSript Table
		VScript_AddStoreTable(kv, item.Name);

		item.Slot = -1;
		int sec = StoreItems.PushArray(item);
		
		do
		{
			ConfigSetup(sec, kv, item.Hidden ? 1 : 0, item.NoKit, item.RogueAlwaysSell, whitelist, whitecount, blacklist, blackcount);
		}
		while(kv.GotoNextKey());
		kv.GoBack();
	}
}

bool Store_CanPapItem(int client, int index)
{
	if(index > 0)
	{
		static Item item;
		StoreItems.GetArray(index, item);
		/*
		if(Rogue_UnlockStore())
		{
			if(item.ChildKit)
			{
				static Item parent;
				StoreItems.GetArray(item.Section, parent);

				if(!parent.NPCSeller && !parent.RogueAlwaysSell)
					return false;
			}
			else if(!item.NPCSeller && !RogueAlwaysSell(item))
			{
				return false;
			}
		}
		*/

//		if(!Gunsaw_CanPapItem(client, index))
//			return false;

		if(item.Owned[client])
		{
			ItemInfo info;
			if(!item.GetItemInfo(item.Owned[client] - 1, info) || info.PackBranches < 1)
				return false;

			if(!item.GetItemInfo(item.Owned[client] + info.PackSkip, info))
				return false;
			
			return view_as<bool>(info.Cost);
		}
	}
	return false;
}
void Store_PackMenu(int client, int index, int owneditemlevel = -1, int owner, bool Preview = false)
{
	if(!IsValidClient(owner))
		return;
		
	if(!IsValidClient(client))
		return;
		
	CheckClientLateJoin(client);
	if(index > 0)
	{
		PapPreviewMode[client] = Preview;
		static Item item;
		StoreItems.GetArray(index, item);
		if(item.Owned[client] || Preview)
		{
			ItemInfo info;
			int OwnedItemIndex = item.Owned[client];
			if(Preview)
			{
				OwnedItemIndex = owneditemlevel;
			}
			if(item.GetItemInfo(OwnedItemIndex - 1, info))
			{
				int count = info.PackBranches;
				if(count > 0)
				{
					Menu menu = new Menu(Store_PackMenuH);
					CancelClientMenu(client);
					SetStoreMenuLogic(client, false);

					int cash = Store_GetPlayerCash(client, false);
					char buf[84];
					if(PapPreviewMode[client])
					{
						Format(buf, sizeof(buf), "%T", "Preview Mode Pap", client);
						cash = 999999;
					}
					else if(StarterCashMode[client])
						Format(buf, sizeof(buf), "%T", "Loadout Credits",client, cash);
					else
						Format(buf, sizeof(buf), "%T", "Credits",client, cash);

					TranslateItemName(client, item.Name, info.Custom_Name, info.Custom_Name, sizeof(info.Custom_Name));
					menu.SetTitle("%T\n \n%T\n \n%s\n \n%s\n ", "TF2: Zombie Riot", client, "Pap Auto Enhancement Notice", client, buf, info.Custom_Name);
					
					int skip = info.PackSkip;
					count += skip;

					char data[64], buffer[128];
					/*
					if(count > 1)
					{
						zr_tagwhitelist.GetString(buffer, sizeof(buffer));
						if(StrContains(buffer, "realtime") != -1)
							count = 1;
					}
					What in the god damn?!
					*/
					int userid = EntIndexToEntRef(client);
					if(IsValidClient(owner))
					{
						userid = EntIndexToEntRef(owner);
					}
					char dataFirst[64];
					Format(dataFirst, sizeof(dataFirst), "%i;%i;%i", index, (OwnedItemIndex), userid);
					
					for(int i = skip; i < count; i++)
					{
						if(item.GetItemInfo(OwnedItemIndex + i, info) && info.Cost)
						{
							ItemCostPap(item, info.Cost);

							bool disable = !CvarInfiniteCash.BoolValue && (info.Cost <= 0 || info.Cost > 900000);
							
//							Format(data, sizeof(data), "%d;%d;%d;%d", index, OwnedItemIndex + i, entity, userid);
							Format(data, sizeof(data), "%i;%i;%i", index, (OwnedItemIndex + i), userid);
							TranslateItemName(client, item.Name, info.Custom_Name, info.Custom_Name, sizeof(info.Custom_Name));
							Format(buffer, sizeof(buffer), "%s ($%d)", info.Custom_Name, info.Cost);
							if (Store_IsItemInClientAutoPapList(client, index, OwnedItemIndex + i))
								Format(buffer, sizeof(buffer), "%s [%T]", buffer, "Selected For Purchase", client);
							
							menu.AddItem(data, buffer, disable ? ITEMDRAW_DISABLED : ITEMDRAW_DEFAULT);

							if(info.Desc[0])
							{
								char DescWeapon[64];
								char DescWeaponFuse[128];
								Format(DescWeaponFuse, sizeof(DescWeaponFuse), "%s-explain-%s", dataFirst,data);
								Format(DescWeapon, sizeof(DescWeapon), "%T\n ", "Describe This Weapon", client);
								menu.AddItem(DescWeaponFuse, DescWeapon, disable ? ITEMDRAW_DISABLED : ITEMDRAW_DEFAULT);
							}
						}
					}
					
					if(!data[0])
					{
						Format(buffer, sizeof(buffer), "%T", "Cannot Pap this", client);
						menu.AddItem("", buffer, ITEMDRAW_DISABLED);
					}
					
					menu.Pagination = 6;
					menu.ExitBackButton = true;
					menu.ExitButton = true;
					menu.Display(client, MENU_TIME_FOREVER);
				}
			}
		}
	}
}

public int Store_PackMenuH(Menu menu, MenuAction action, int client, int choice)
{
	
	switch(action)
	{
		case MenuAction_End:
		{
			delete menu;
		}
		case MenuAction_Cancel:
		{
			ResetStoreMenuLogic(client);
			
			if(choice == MenuCancel_ExitBack)
				MenuPage(client, -1);
		}
		case MenuAction_Select:
		{
			ResetStoreMenuLogic(client);
			char buffer[64];

			menu.GetItem(choice, buffer, sizeof(buffer));
			if(StrContains(buffer, "-explain-", false) != -1)
			{
				char valuesChar[2][64];
				ExplodeString(buffer, "-explain-", valuesChar, sizeof(valuesChar), sizeof(valuesChar[]));
				//remove explain from text.

				int values[3];
				ExplodeStringInt(valuesChar[0], ";", values, sizeof(values));

				int ValuesDisplay[3];
				ExplodeStringInt(valuesChar[1], ";", ValuesDisplay, sizeof(ValuesDisplay));
				
				static Item item;
				StoreItems.GetArray(values[0], item);
				int OwnedItemIndex = ValuesDisplay[1];

				if(OwnedItemIndex)
				{
					ItemInfo info;
					if(item.GetItemInfo(ValuesDisplay[1], info) && info.Cost)
					{ 	
						PrintPapDescription(client, item, info, PAP_DESC_PREVIEW);
					}
				}

				Store_PackMenu(client, values[0], values[1], EntRefToEntIndex(values[2]), PapPreviewMode[client]);
				return 0;
			}
			
			int values[3];
			ExplodeStringInt(buffer, ";", values, sizeof(values));
			
			static Item item;
			StoreItems.GetArray(values[0], item);
			int OwnedItemIndex = item.Owned[client];
			if(PapPreviewMode[client]) //so it atelast displays
				OwnedItemIndex = values[1];

			if(OwnedItemIndex)
			{
				bool showNext = true;
				//int owner = -1;
				if (!PapPreviewMode[client])
				{
					if (Store_TryToPapWeapon(client, item, values[0], values[1], PAP_DESC_BOUGHT, false) != BUY_RESULT_SUCCESS)
					{
						if (!Store_IsItemInClientAutoPapList(client, values[0], values[1]))
						{
							Store_AddToClientAutoPapList(client, values[0], values[1]);
							SPrintToChat(client, "%t", "Pap Auto Enhancement Selected");
						}
						else
						{
							Store_RemoveFromClientAutoPapList(client, values[0]);
							SPrintToChat(client, "%t", "Pap Auto Enhancement Deselected");
						}
						
						showNext = false;
					}
				}
				
				//If client clicks on anything, view that pap instead.
				if (showNext)
					values[1] += 1;
				
				Store_PackMenu(client, values[0], values[1], EntRefToEntIndex(values[2]), PapPreviewMode[client]);
			}
		}
	}
	return 0;
}

int Store_TryToPapWeapon(int client, Item item, int index, int level, int descType, bool autoLoadout)
{
	ItemInfo info;
	if(!item.GetItemInfo(level, info) || !info.Cost)
		return BUY_RESULT_FAILURE;

	ItemCostPap(item, info.Cost);
	if(Store_GetPlayerCash(client, false) < info.Cost)
		return BUY_RESULT_CANT_AFFORD;
	
	if (item.Owned[client] > level)
		return BUY_RESULT_ALREADY_HAS_ITEM;
	
	Store_SpendPlayerCash(client, info.Cost);
	item.Owned[client] = level + 1;
	item.CurrentClipSaved[client] = -5;

	if(item.ChildKit)
	{
		// Increase sellback value of parent kit
		static Item other;
		StoreItems.GetArray(item.Section, other);

		if(other.Sell[client] < 0) //weapons with no cost start at -21312831293729139127389 so lets fix that
		{
			other.Sell[client] = 0;
		}

		other.Sell[client] += RoundToCeil(float(info.Cost) * SellAmount());
		other.BuyWave[client] = -1;
		other.Owned[client] = level + 1;

		StoreItems.SetArray(item.Section, other);

		// Packs all weapons part of the same kit
		ItemInfo info2;
		int length = StoreItems.Length;
		for(int i; i < length; i++)
		{
			StoreItems.GetArray(i, other);
			if(other.Section == item.Section && i != index)
			{
				if(other.GetItemInfo(level, info2) && info2.Cost) // If vaild, set new pack level
				{
					other.Owned[client] = level + 1;
					StoreItems.SetArray(i, other);
				}
			}
		}
	}
	else
	{
		if(item.Sell[client] < 0) //weapons with no cost start at -21312831293729139127389 so lets fix that
		{
			item.Sell[client] = 0;
		}
		item.Sell[client] += RoundToCeil(float(info.Cost) * SellAmount());
		item.BuyWave[client] = -1;
	}

	StoreItems.SetArray(index, item);
	
	TF2_StunPlayer(client, 0.0, 0.0, TF_STUNFLAG_SOUND, 0);
	
	SetDefaultHudPosition(client);
	
	ShowSyncHudText(client, SyncHud_Notifaction, "Your weapon was Enhanced");
	PrintPapDescription(client, item, info, descType);
	
	Store_ApplyAttribs(client);
	Store_GiveAll(client, GetClientHealth(client));
	
	if (!autoLoadout && AutoLoadouts_IsClientUsing(client))
		AutoLoadouts_RemoveEnhancementsFromClientList(client);
	
	LastBoughtWeapon[client] = item;

	Function Func = info.FuncOnPap;

	if(Func && Func != INVALID_FUNCTION)
	{
		Call_StartFunction(null, Func);
		Call_PushCell(client);
		Call_PushArrayEx(item, sizeof(item), SM_PARAM_COPYBACK);
		Call_Finish();
	}

	Store_RoleUpdate(client, -2, true);

	CheckClientLateJoin(client);
	return BUY_RESULT_SUCCESS;
}

void PrintPapDescription(int client, Item item, ItemInfo info, int type = PAP_DESC_BOUGHT)
{
	//This code is ass
	TranslateItemName(client, item.Name, info.Custom_Name, info.Custom_Name, sizeof(info.Custom_Name));
	char bufferHeader[128];
	
	switch (type)
	{
		case PAP_DESC_BOUGHT:
			FormatEx(bufferHeader, sizeof(bufferHeader), "%T", "Pap Weapon Upgraded", client, info.Custom_Name);	
		
		case PAP_DESC_BOUGHT_AUTO:
			FormatEx(bufferHeader, sizeof(bufferHeader), "%T", "Pap Weapon Auto Upgraded", client, info.Custom_Name);	
		
		case PAP_DESC_PREVIEW:
			FormatEx(bufferHeader, sizeof(bufferHeader), "%T", "Pap Weapon Preview", client, info.Custom_Name);
	}
	
	SPrintToChat(client, "%s", bufferHeader);
	
	char bufferSizeSplit[512];
	char DescDo[256];
	Format(DescDo, sizeof(DescDo), "%s", info.Desc);
	char DescDo2[256];
	Format(DescDo2, sizeof(DescDo2), "%s", info.Rogue_Desc);
	TranslateItemName(client, DescDo, DescDo2, bufferSizeSplit, sizeof(bufferSizeSplit));
	char Display1[240];
	char Display2[240];
	Format(Display1, sizeof(Display1), "%s", bufferSizeSplit);
	if(strlen(bufferSizeSplit) > 240) //If 240 exists, split.
	{
		Format(Display2, sizeof(Display2), "%s", bufferSizeSplit[239]);
		CPrintToChat(client, "%s%s-", STORE_COLOR ,Display1);
	}
	else
		CPrintToChat(client, "%s%s", STORE_COLOR ,Display1);

	if(Display2[0])
		CPrintToChat(client, "%s%s", STORE_COLOR ,Display2);
}

void Store_RogueEndFightReset()
{
	static Item item;
	int length = StoreItems.Length;
	for(int i; i<length; i++)
	{
		StoreItems.GetArray(i, item);
		for(int c; c<MAXPLAYERS; c++)
		{
			item.RogueBoughtRecently[c] = 0;
		}
		StoreItems.SetArray(i, item);
	}
	Ammo_Count_Ready += 5;
}

void Store_Reset()
{
	for(int c; c<MAXPLAYERS; c++)
	{
		StarterCashMode[c] = true;
		if(CvarInfiniteCash.BoolValue || PapModeDo == PAP_MODE_BUILDING_ONLY)
		{
			StarterCashMode[c] = false;
		}
		CashSpent[c] = 0;
		CashSpentTotal[c] = 0;
		CashSpentLoadout[c] = 0;
		Store_RoleResetClient(c);
	}
	static Item item;
	int length = StoreItems.Length;
	for(int i; i<length; i++)
	{
		StoreItems.GetArray(i, item);
		item.NPCSeller = false;
		item.NPCSeller_WaveStart = 0;
		item.NPCSeller_Discount = 1.0;
		for(int c; c<MAXPLAYERS; c++)
		{
			item.Owned[c] = 0;
			item.Scaled[c] = 0;
			item.Equipped[c] = false;
			item.Cooldown1[c] = 0.0;
			item.Cooldown2[c] = 0.0;
			item.Cooldown3[c] = 0.0;
			item.BoughtBefore[c] = false;
			item.RogueBoughtRecently[c] = 0;
			item.CurrentClipSaved[c] = 0;
			item.m_flNextPrimaryAttack[c] = 0.0;
		}
		StoreItems.SetArray(i, item);
	}
	for(int c; c<MAXPLAYERS; c++)
	{
		CashSpentGivePostSetup[c] = 0;
		CashSpentGivePostSetupWarning[c] = false;
	}
//	if(StoreBalanceLog)
//	{
//		char buffer[PLATFORM_MAX_PATH];
//		BuildPath(Path_SM, buffer, sizeof(buffer), CONFIG_CFG, "weapons_usagelog");
//		StoreBalanceLog.ExportToFile(buffer);
//	}
}

/*bool Store_HasAnyItem(int client)
{
	static Item item;
	static ItemInfo info;
	int length = StoreItems.Length;
	for(int i; i<length; i++)
	{
		StoreItems.GetArray(i, item);
		if(item.Owned[client])
		{
			item.GetItemInfo(item.Owned[client] - 1, info);
			if(info.Cost)
				return true;
		}
	}
	
	return false;
}*/

int Store_HasNamedItem(int client, const char[] name)
{
	static Item item;
	int length = StoreItems.Length;
	for(int i; i<length; i++)
	{
		StoreItems.GetArray(i, item);
		if(StrEqual(name, item.Name, false))
			return item.Owned[client];
	}
	
	ThrowError("Unknown item name %s", name);
	return 0;
}

int Store_HasIndexItem(int client, int index)
{
	int length = StoreItems.Length;
	if(index < 0 || index >= length)
		return 0;
	
	static Item item;
	StoreItems.GetArray(index, item);
	return item.Owned[client];
}

void Store_SetNamedItem(int client, const char[] name, int amount)
{
	static Item item;
	int length = StoreItems.Length;
	for(int i; i<length; i++)
	{
		StoreItems.GetArray(i, item);
		if(StrEqual(name, item.Name, false))
		{
			item.Owned[client] = amount;
			item.Sell[client] = 0;
			item.BuyWave[client] = -1;
			StoreItems.SetArray(i, item);
			return;
		}
	}
	
	ThrowError("Unknown item name %s", name);
}

void Store_SetClientItem(int client, int index, int owned, int scaled, int equipped, int sell)
{
	static Item item;
	StoreItems.GetArray(index, item);
	
	item.Owned[client] = owned;
	item.Scaled[client] = scaled;
	item.Equipped[client] = view_as<bool>(equipped);
	item.Sell[client] = sell;
	item.BuyWave[client] = -1;
	
	if(item.ParentKit)
	{
		if (item.Equipped[client])
			Store_EquipAllItemsFromKit(client, item, index);
		else
			Store_UnequipAllItemsFromKit(client, index, true);
	}
	
	StoreItems.SetArray(index, item);
}

static bool ItemBuyable(const Item item)
{
	if(item.Hidden)
		return false;
	
	if(item.Section > 0)
	{
		static Item item2;
		StoreItems.GetArray(item.Section, item2);
		if(item2.Hidden)
			return false;
		
		while(item2.Section > 0)
		{
			StoreItems.GetArray(item2.Section, item2);
			if(item2.Hidden)
				return false;
		}
	}
	

	return true;
}

void Store_BuyNamedItem(int client, const char name[64], bool free)
{
	static Item item;
	int items = StoreItems.Length;
	for(int a; a<items; a++)
	{
		StoreItems.GetArray(a, item);
		if(StrEqual(name, item.Name))
		{
			if(ItemBuyable(item) && Store_RoleCanBuy(client, a, item))
			{
				static ItemInfo info;
				item.GetItemInfo(0, info);
				
				int base = info.Cost;
				ItemCost(client, item, info.Cost);

				// Don't try to buy an item we already own
				if (item.Owned[client] > 0)
				{
					if(!free && item.RoleReplaced && base > 0)
						RoleLoadoutPaid[client] = true;
					
					return;
				}
				
				if(info.Cost > 0 && free)
					return;
				
				if(info.Cost > 1000 && Rogue_UnlockStore() && !item.NPCSeller)
				{
					break;
				}
				else if(info.Cost > 1000 && !Rogue_UnlockStore() && info.Cost_Unlock > CurrentCash)
				{
					break;
				}
				else if(info.Cost_Unlock > 1000 && StarterCashMode[client])
				{
					break;
				}
				if((base < 1001 || CurrentCash >= base) && (CurrentCash - CashSpent[client]) >= info.Cost)
				{
					bool MoneyTake = true;
					Store_BuyClientItem(client, a, item, info);
					
					if(MoneyTake)
					{
						Store_SpendPlayerCash(client, info.Cost);
						item.BuyPrice[client] = info.Cost;

						item.Sell[client] = ItemSell(base, info.Cost);
						if(item.GregOnlySell == 2)
						{
							item.BuyPrice[client] = 0;
							item.Sell[client] = 0;
						}
					}
					else
					{
						item.BuyPrice[client] = 0;
						item.Sell[client] = 0;
					}
					item.RogueBoughtRecently[client] += 1;
					item.BuyWave[client] = Waves_GetRoundScale();
					if(info.NoRefundWanted)
					{
						item.BuyWave[client] = -1;
						item.Sell[client] = item.Sell[client] / 2;
					}
					if(!item.BoughtBefore[client])
					{
						item.BoughtBefore[client] = true;
					//	StoreBalanceLog.Rewind();
					//	StoreBalanceLog.SetNum(item.Name, StoreBalanceLog.GetNum(item.Name) + 1);
					}
					StoreItems.SetArray(a, item);

					if(item.RoleReplaced && base > 0)
						RoleLoadoutPaid[client] = true;
					
					return;
				}
			}
			break;
		}
	}
	
	TranslateItemName(client, name, _, item.Name, sizeof(item.Name));
	PrintToChat(client, "%t", "Could Not Buy Item", item.Name);
}

bool Store_EquipSlotSuffix(int client, int slot, char[] buffer, int blength)
{
	if(slot >= 0)
	{
		int length = StoreItems.Length;
		static Item item;
		for(int i; i<length; i++)
		{
			StoreItems.GetArray(i, item);
			if(item.Equipped[client] && item.Slot == slot)
			{
				static ItemInfo info;
				item.GetItemInfo(0, info);
				Format(buffer, blength, "%s {%T%i}", buffer, "Slot ", client,item.Slot);
				return true;
			}
		}
	}

	return false;
}

void Store_EquipSlotCheck(int client, Item mainItem)
{
	if(mainItem.IgnoreSlots || mainItem.BuyWave[client] == -2)
		return;
	
	int slot = mainItem.Slot;

	static ItemInfo info;
	mainItem.GetItemInfo(0, info);
	bool isWeapon = (!mainItem.ChildKit && info.Classname[0] && TF2_GetClassnameSlot(info.Classname) <= TFWeaponSlot_Melee);
	
	int length = StoreItems.Length;
	static Item subItem;
	for(int i; i < length; i++)
	{
		StoreItems.GetArray(i, subItem);
		if(subItem.Equipped[client] && !subItem.IgnoreSlots && !subItem.ChildKit && mainItem.BuyWave[client] != -2)
		{
			subItem.GetItemInfo(0, info);
			
			if(!subItem.ForceAllowWithKit && !mainItem.ForceAllowWithKit)
			{
				if(mainItem.ParentKit)
				{
					if(subItem.NoKit || (!subItem.ChildKit && info.Classname[0] && TF2_GetClassnameSlot(info.Classname) <= TFWeaponSlot_Melee))
					{
						TranslateItemName(client, subItem.Name, info.Custom_Name, info.Custom_Name, sizeof(info.Custom_Name));
						PrintToChat(client, "%s was unequipped", info.Custom_Name);
						Store_Unequip(client, i);
						continue;
					}
				}
				else if(mainItem.NoKit || isWeapon)
				{
					if(subItem.ParentKit)
					{
						TranslateItemName(client, subItem.Name, info.Custom_Name, info.Custom_Name, sizeof(info.Custom_Name));
						PrintToChat(client, "%s was unequipped", info.Custom_Name);
						Store_Unequip(client, i);
						continue;
					}
				}
			}

			if(slot >= 0 && subItem.Slot == slot)
			{
				TranslateItemName(client, subItem.Name, info.Custom_Name, info.Custom_Name, sizeof(info.Custom_Name));
				PrintToChat(client, "%s was unequipped", info.Custom_Name);
				Store_Unequip(client, i);
				continue;
			}
		}
	}
}

bool Store_HasWeaponKit(int client)
{
	static Item item;
	int length = StoreItems.Length;
	for(int i; i < length; i++)
	{
		StoreItems.GetArray(i, item);
		if(item.ParentKit && item.Equipped[client])
			return true;
	}

	return false;
}

void Store_BuyClientItem(int client, int index, Item item, const ItemInfo info)
{
	Store_EquipSlotCheck(client, item);

	item.Scaled[client]++;
	item.Owned[client] = 1;
	item.Equipped[client] = true;
	item.Sell[client] = 0;
	item.BuyWave[client] = -1;

	if(item.ParentKit)
		Store_EquipAllItemsFromKit(client, item, index);
	
	if(info.FuncOnBuy != INVALID_FUNCTION)
	{
		Call_StartFunction(null, info.FuncOnBuy);
		Call_PushCell(client);
		Call_Finish();
	}

	Store_RoleOnBuy(client, index, item, info);
}

void Store_ClientDisconnect(int client)
{
	Store_WeaponSwitch(client, -1);
	
	Database_SaveGameData(client, DBPrio_High);
}

void Store_ResetClient(int client)
{
	CashSpent[client] = 0;
	CashSpentGivePostSetup[client] = 0;
	CashSpentGivePostSetupWarning[client] = false;
	CashSpentTotal[client] = 0;
	CashSpentLoadout[client] = 0;
	Store_RoleResetClient(client);
	StarterCashMode[client] = true;
	if(CvarInfiniteCash.BoolValue || PapModeDo == PAP_MODE_BUILDING_ONLY)
	{
		StarterCashMode[client] = false;
	}
	static Item item;
	// Clients can connect before the store configuration has been loaded.
	int length = StoreItems ? StoreItems.Length : 0;
	for(int i; i<length; i++)
	{
		StoreItems.GetArray(i, item);
		if(item.Owned[client] || item.Scaled[client] || item.Equipped[client] || item.AutoBought[client])
		{
			item.Owned[client] = 0;
			item.Scaled[client] = 0;
			item.Equipped[client] = false;
			item.AutoBought[client] = false;
			StoreItems.SetArray(i, item);
		}
	}

	UsingChoosenTags[client] = false;
	NextAutoBuy[client] = 0;
	AutoLoadouts_RemovePlayerLoadout(client);
	delete ChoosenTags[client];
}

int Store_GetPlayerCash(int client, bool ignoreStarterStore)
{
	if (ignoreStarterStore || !StarterCashMode[client])
		return (CurrentCash + GlobalExtraCash) - CashSpent[client];
	
	// Starter Store
	int maxCash = StartCash;
	maxCash -= CashSpentLoadout[client];
	return maxCash;
}

void Store_SpendPlayerCash(int client, int amount)
{
	CashSpent[client] += amount;
	CashSpentTotal[client] += amount;
	CashSpentLoadout[client] += amount;
}

public void ReShowSettingsHud(int client)
{
	char buffer [128];
	Menu menu2 = new Menu(Settings_MenuPage);
	menu2.SetTitle("%T", "Settings Page", client);

	Format(buffer, sizeof(buffer), "%T", "Armor Hud Setting", client);
	menu2.AddItem("-2", buffer);

	Format(buffer, sizeof(buffer), "%T", "Hurt Hud Setting", client);
	menu2.AddItem("-8", buffer);

	Format(buffer, sizeof(buffer), "%T", "Weapon Hud Setting", client);
	menu2.AddItem("-14", buffer);

	Format(buffer, sizeof(buffer), "%T", "Notif Hud Setting", client);
	menu2.AddItem("-20", buffer);

	Format(buffer, sizeof(buffer), "%T", "Zombie Volume Setting Show", client);
	menu2.AddItem("-55", buffer);


	Format(buffer, sizeof(buffer), "%T", "Low Health Shake", client);

	Format(buffer, sizeof(buffer), "%T", "Weapon Screen Shake", client);
	if(b_HudScreenShake[client])
	{
		Format(buffer, sizeof(buffer), "%s %s", buffer, "[X]");
	}
	else
	{
		Format(buffer, sizeof(buffer), "%s %s", buffer, "[ ]");
	}
	menu2.AddItem("-41", buffer);

	Format(buffer, sizeof(buffer), "%T", "Hit Marker", client);
	if(b_HudHitMarker[client])
	{
		Format(buffer, sizeof(buffer), "%s %s", buffer, "[X]");
	}
	else
	{
		Format(buffer, sizeof(buffer), "%s %s", buffer, "[ ]");
	}
	menu2.AddItem("-42", buffer);

	Format(buffer, sizeof(buffer), "%T", "Disable Map Music", client);
	if(b_IgnoreMapMusic[client])
	{
		Format(buffer, sizeof(buffer), "%s %s", buffer, "[X]");
	}
	else
	{
		Format(buffer, sizeof(buffer), "%s %s", buffer, "[ ]");
	}
	menu2.AddItem("-80", buffer);

	Format(buffer, sizeof(buffer), "%T", "Disable Ambient Music", client);
	if(b_DisableDynamicMusic[client])
	{
		Format(buffer, sizeof(buffer), "%s %s", buffer, "[X]");
	}
	else
	{
		Format(buffer, sizeof(buffer), "%s %s", buffer, "[ ]");
	}
	menu2.AddItem("-81", buffer);

	
	Format(buffer, sizeof(buffer), "%T", "Enable Ammobox Count Perma", client);
	if(b_EnableRightSideAmmoboxCount[client])
	{
		Format(buffer, sizeof(buffer), "%s %s", buffer, "[X]");
	}
	else
	{
		Format(buffer, sizeof(buffer), "%s %s", buffer, "[ ]");
	}
	menu2.AddItem("-82", buffer);

	
	Format(buffer, sizeof(buffer), "%T", "Enable Visible Downs", client);
	if(b_EnableCountedDowns[client])
	{
		Format(buffer, sizeof(buffer), "%s %s", buffer, "[X]");
	}
	else
	{
		Format(buffer, sizeof(buffer), "%s %s", buffer, "[ ]");
	}
	menu2.AddItem("-83", buffer);

	Format(buffer, sizeof(buffer), "%T", "Enable Visual Clutter", client);
	if(b_EnableClutterSetting[client])
	{
		Format(buffer, sizeof(buffer), "%s %s", buffer, "[X]");
	}
	else
	{
		Format(buffer, sizeof(buffer), "%s %s", buffer, "[ ]");
	}
	menu2.AddItem("-84", buffer);
	/*
	Format(buffer, sizeof(buffer), "%T", "Enable Numeral Armor", client);
	if(b_EnableNumeralArmor[client])
	{
		Format(buffer, sizeof(buffer), "%s %s", buffer, "[X]");
	}
	else
	{
		Format(buffer, sizeof(buffer), "%s %s", buffer, "[ ]");
	}
	menu2.AddItem("-85", buffer);
	*/

	Format(buffer, sizeof(buffer), "%T", "Display Backwards Walk Notif", client);
	if(b_BackwardsWalkNotif[client])
	{
		Format(buffer, sizeof(buffer), "%s %s", buffer, "[X]");
	}
	else
	{
		Format(buffer, sizeof(buffer), "%s %s", buffer, "[ ]");
	}
	menu2.AddItem("-71", buffer);

	if(!zr_interactforcereload.BoolValue)
		Format(buffer, sizeof(buffer), "%T", "Interact With Reload", client);
	else
		Format(buffer, sizeof(buffer), "%T", "Interact With Spray", client);

	if(b_InteractWithReload[client])
	{
		Format(buffer, sizeof(buffer), "%s %s", buffer, "[X]");
	}
	else
	{
		Format(buffer, sizeof(buffer), "%s %s", buffer, "[ ]");
	}
	menu2.AddItem("-73", buffer);

	Format(buffer, sizeof(buffer), "%T", "Disable Setup Music", client);
	if(b_DisableSetupMusic[client])
	{
		Format(buffer, sizeof(buffer), "%s %s", buffer, "[X]");
	}
	else
	{
		Format(buffer, sizeof(buffer), "%s %s", buffer, "[ ]");
	}
	menu2.AddItem("-90", buffer);

	Format(buffer, sizeof(buffer), "%T", "Disable Status Effect Hints", client);
	if(b_DisableStatusEffectHints[client])
	{
		Format(buffer, sizeof(buffer), "%s %s", buffer, "[X]");
	}
	else
	{
		Format(buffer, sizeof(buffer), "%s %s", buffer, "[ ]");
	}
	Format(buffer, sizeof(buffer), "%T", "Disable Status Lastmann Music", client);
	if(b_LastManDisable[client])
	{
		Format(buffer, sizeof(buffer), "%s %s", buffer, "[X]");
	}
	else
	{
		Format(buffer, sizeof(buffer), "%s %s", buffer, "[ ]");
	}

	menu2.AddItem("-96", buffer);
	Format(buffer, sizeof(buffer), "%T", "DamageHud Setting", client);
	if(b_DisplayDamageHudSettingInvert[client])
	{
		Format(buffer, sizeof(buffer), "%s %s", buffer, "[X]");
	}
	else
	{
		Format(buffer, sizeof(buffer), "%s %s", buffer, "[ ]");
	}
	menu2.AddItem("-97", buffer);

	Format(buffer, sizeof(buffer), "%T", "Fix First Sound Play Manually", client);
	Format(buffer, sizeof(buffer), "%s", buffer);
	menu2.AddItem("-86", buffer);

	if(CvarStoreRoles.BoolValue && Level[client] >= ROLE_UNLOCK_LEVEL)
	{
		Format(buffer, sizeof(buffer), "%T", "Use Beginner Store", client);
		if(b_UseBeginnerStore[client])
		{
			Format(buffer, sizeof(buffer), "%s %s", buffer, "[X]");
		}
		else
		{
			Format(buffer, sizeof(buffer), "%s %s", buffer, "[ ]");
		}
		menu2.AddItem("-98", buffer);
	}

	if(CvarStoreRoles.BoolValue)
	{
		Format(buffer, sizeof(buffer), "%T", "Use Classic Starter Store", client);
		if(b_ClassicStarterStore[client])
		{
			Format(buffer, sizeof(buffer), "%s %s", buffer, "[X]");
		}
		else
		{
			Format(buffer, sizeof(buffer), "%s %s", buffer, "[ ]");
		}
		menu2.AddItem("-93", buffer);

		Format(buffer, sizeof(buffer), "%T", "Use Classic Main Store", client);
		if(b_ClassicMainStore[client])
		{
			Format(buffer, sizeof(buffer), "%s %s", buffer, "[X]");
		}
		else
		{
			Format(buffer, sizeof(buffer), "%s %s", buffer, "[ ]");
		}
		menu2.AddItem("-92", buffer);

		Format(buffer, sizeof(buffer), "%T", "Skip Sub-Roles in store", client);
		if(b_SkipSubRoles[client])
		{
			Format(buffer, sizeof(buffer), "%s %s", buffer, "[X]");
		}
		else
		{
			Format(buffer, sizeof(buffer), "%s %s", buffer, "[ ]");
		}
		menu2.AddItem("-94", buffer);
	}

	Format(buffer, sizeof(buffer), "%T", "See Tutorial Again", client);
	Format(buffer, sizeof(buffer), "%s", buffer);
	menu2.AddItem("-95", buffer);
	

	
	Format(buffer, sizeof(buffer), "%T", "Back", client);
	menu2.AddItem("-999", buffer);
	menu2.Pagination = 1;
	
	menu2.Display(client, MENU_TIME_FOREVER);
}


public void ReShowArmorHud(int client)
{
	char buffer[24];

	Menu menu2 = new Menu(Settings_MenuPage);
	menu2.SetTitle("%T", "Armor Hud Setting Inside", client,f_ArmorHudOffsetX[client],f_ArmorHudOffsetY[client]);

	Format(buffer, sizeof(buffer), "%T", "Move Hud Up", client);
	menu2.AddItem("-3", buffer);

	Format(buffer, sizeof(buffer), "%T", "Move Hud Down", client);
	menu2.AddItem("-4", buffer);

	Format(buffer, sizeof(buffer), "%T", "Move Hud Left", client);
	menu2.AddItem("-5", buffer);

	Format(buffer, sizeof(buffer), "%T", "Move Hud Right", client);
	menu2.AddItem("-6", buffer);

	Format(buffer, sizeof(buffer), "%T", "Reset to Default", client);
	menu2.AddItem("-7", buffer);
					
	Format(buffer, sizeof(buffer), "%T", "Back", client);
	menu2.AddItem("-1", buffer);

	menu2.Display(client, MENU_TIME_FOREVER);
}

public void ReShowHurtHud(int client)
{
	char buffer[24];
	

	Menu menu2 = new Menu(Settings_MenuPage);
	menu2.SetTitle("%T", "Hurt Hud Setting Inside", client,f_HurtHudOffsetX[client],f_HurtHudOffsetY[client]);

	Format(buffer, sizeof(buffer), "%T", "Move Hud Up", client);
	menu2.AddItem("-9", buffer);

	Format(buffer, sizeof(buffer), "%T", "Move Hud Down", client);
	menu2.AddItem("-10", buffer);

	Format(buffer, sizeof(buffer), "%T", "Move Hud Left", client);
	menu2.AddItem("-11", buffer);

	Format(buffer, sizeof(buffer), "%T", "Move Hud Right", client);
	menu2.AddItem("-12", buffer);

	Format(buffer, sizeof(buffer), "%T", "Reset to Default", client);
	menu2.AddItem("-13", buffer);
					
	Format(buffer, sizeof(buffer), "%T", "Back", client);
	menu2.AddItem("-1", buffer);

	menu2.Display(client, MENU_TIME_FOREVER);
	
	Calculate_And_Display_hp(client, client, 0.0, true); //Apply hud update so they know where it is now
}

public void ReShowWeaponHud(int client)
{
	char buffer[24];
	

	Menu menu2 = new Menu(Settings_MenuPage);
	menu2.SetTitle("%T", "Weapon Hud Setting Inside", client,f_WeaponHudOffsetX[client],f_WeaponHudOffsetY[client]);

	Format(buffer, sizeof(buffer), "%T", "Move Hud Up", client);
	menu2.AddItem("-15", buffer);

	Format(buffer, sizeof(buffer), "%T", "Move Hud Down", client);
	menu2.AddItem("-16", buffer);

	Format(buffer, sizeof(buffer), "%T", "Move Hud Left", client);
	menu2.AddItem("-17", buffer);

	Format(buffer, sizeof(buffer), "%T", "Move Hud Right", client);
	menu2.AddItem("-18", buffer);

	Format(buffer, sizeof(buffer), "%T", "Reset to Default", client);
	menu2.AddItem("-19", buffer);
					
	Format(buffer, sizeof(buffer), "%T", "Back", client);
	menu2.AddItem("-1", buffer);

	menu2.Display(client, MENU_TIME_FOREVER);
}

public void ReShowNotifHud(int client)
{
	char buffer[24];
	

	Menu menu2 = new Menu(Settings_MenuPage);
	menu2.SetTitle("%T", "Notif Hud Setting Inside", client,f_NotifHudOffsetX[client],f_NotifHudOffsetY[client]);

	Format(buffer, sizeof(buffer), "%T", "Move Hud Up", client);
	menu2.AddItem("-21", buffer);

	Format(buffer, sizeof(buffer), "%T", "Move Hud Down", client);
	menu2.AddItem("-22", buffer);

	Format(buffer, sizeof(buffer), "%T", "Move Hud Left", client);
	menu2.AddItem("-23", buffer);

	Format(buffer, sizeof(buffer), "%T", "Move Hud Right", client);
	menu2.AddItem("-24", buffer);

	Format(buffer, sizeof(buffer), "%T", "Reset to Default", client);
	menu2.AddItem("-25", buffer);
					
	Format(buffer, sizeof(buffer), "%T", "Back", client);
	menu2.AddItem("-1", buffer);

	ShowSyncHudText(client,  SyncHud_Notifaction, "%t", "nothing");

	menu2.Display(client, MENU_TIME_FOREVER);
}


public void ReShowVolumeHud(int client)
{
	char buffer[24];

	Menu menu2 = new Menu(Settings_MenuPage);
	int volumeSettingShow = RoundToNearest(((f_ZombieVolumeSetting[client] + 1.0) * 100.0));
	
	menu2.SetTitle("%T", "Zombie Volume Setting", client,volumeSettingShow);

	Format(buffer, sizeof(buffer), "%T", "Turn up volume", client);
	menu2.AddItem("-63", buffer);

	Format(buffer, sizeof(buffer), "%T", "Turn down volume", client);
	menu2.AddItem("-64", buffer);

	Format(buffer, sizeof(buffer), "%T", "Back", client);
	menu2.AddItem("-1", buffer);

	menu2.Display(client, MENU_TIME_FOREVER);
}

public int Settings_MenuPage(Menu menu, MenuAction action, int client, int choice)
{
	

	switch(action)
	{
		case MenuAction_End:
		{
			delete menu;
		}
		case MenuAction_Cancel:
		{
			if(choice == MenuCancel_ExitBack)
			{
				static Item item;
				menu.GetItem(0, item.Name, sizeof(item.Name));
				int index = StringToInt(item.Name);
				if(index < 0)
				{
					item.Section = -1;
				}
				else
				{
					StoreItems.GetArray(index, item);
					if(item.Section != -1)
						StoreItems.GetArray(item.Section, item);
				}

				LastMenuPage[client] = 0;
				MenuPage(client, item.Section);
			}
			/*
			else if(choice != MenuCancel_Disconnected)
			{
				StopSound(client, SNDCHAN_STATIC, "#items/tf_music_upgrade_machine.wav");
			}
			*/
		}
		case MenuAction_Select:
		{
			char buffer[24];
			menu.GetItem(choice, buffer, sizeof(buffer));
			int id = StringToInt(buffer);
			switch(id)
			{
				case -2:
				{
					ReShowArmorHud(client);
				}
				case -3: //Move Armor Hud Up
				{
					f_ArmorHudOffsetX[client] -= 0.005;
					ReShowArmorHud(client);
				}
				case -4: //Move Armor Hud Down
				{
					f_ArmorHudOffsetX[client] += 0.005;
					ReShowArmorHud(client);
				}
				case -5: //Move Armor Hud Left
				{
					f_ArmorHudOffsetY[client] -= 0.005;
					ReShowArmorHud(client);
				}
				case -6: //Move Armor Hud right
				{
					f_ArmorHudOffsetY[client] += 0.005;
					ReShowArmorHud(client);
				}
				case -7: //ResetARmorHud To default
				{
					f_ArmorHudOffsetX[client] = -0.085;
					f_ArmorHudOffsetY[client] = 0.0;
					
					ReShowArmorHud(client);
				}
				
				//HURT HUD STUFF!
				case -8:
				{
					ReShowHurtHud(client);
				}
				case -9: //Move Armor Hud Up
				{
					f_HurtHudOffsetX[client] -= 0.005;
					ReShowHurtHud(client);
				}
				case -10: //Move Armor Hud Down
				{
					f_HurtHudOffsetX[client] += 0.005;
					ReShowHurtHud(client);
				}
				case -11: //Move Armor Hud Left
				{
					f_HurtHudOffsetY[client] -= 0.005;
					ReShowHurtHud(client);
				}
				case -12: //Move Armor Hud right
				{
					f_HurtHudOffsetY[client] += 0.005;
					ReShowHurtHud(client);
				}
				case -13: //ResetARmorHud To default
				{
					f_HurtHudOffsetX[client] = 0.0;
					f_HurtHudOffsetY[client] = 0.0;
					
					ReShowHurtHud(client);
				}

				//Weapon HUD STUFF!
				case -14:
				{
					ReShowWeaponHud(client);
				}
				case -15: //Move Armor Hud Up
				{
					f_WeaponHudOffsetX[client] -= 0.005;
					ReShowWeaponHud(client);
				}
				case -16: //Move Armor Hud Down
				{
					f_WeaponHudOffsetX[client] += 0.005;
					ReShowWeaponHud(client);
				}
				case -17: //Move Armor Hud Left
				{
					f_WeaponHudOffsetY[client] -= 0.005;
					ReShowWeaponHud(client);
				}
				case -18: //Move Armor Hud right
				{
					f_WeaponHudOffsetY[client] += 0.005;
					ReShowWeaponHud(client);
				}
				case -19: //ResetARmorHud To default
				{
					f_WeaponHudOffsetX[client] = 0.0;
					f_WeaponHudOffsetY[client] = 0.0;
					
					ReShowWeaponHud(client);
				}

				case -20:
				{
					ReShowNotifHud(client);
				}
				case -21: //Move Armor Hud Up
				{
					f_NotifHudOffsetX[client] -= 0.005;
					ReShowNotifHud(client);
				}
				case -22: //Move Armor Hud Down
				{
					f_NotifHudOffsetX[client] += 0.005;
					ReShowNotifHud(client);
				}
				case -23: //Move Armor Hud Left
				{
					f_NotifHudOffsetY[client] -= 0.005;
					ReShowNotifHud(client);
				}
				case -24: //Move Armor Hud right
				{
					f_NotifHudOffsetY[client] += 0.005;
					ReShowNotifHud(client);
				}
				case -25: 
				{
					f_NotifHudOffsetX[client] = 0.0;
					f_NotifHudOffsetY[client] = 0.0;
					
					ReShowNotifHud(client);
				}
				case -40: 
				{
					if(b_HudLowHealthShake_UNSUED[client])
					{
						b_HudLowHealthShake_UNSUED[client] = false;
					}
					else
					{
						b_HudLowHealthShake_UNSUED[client] = true;
					}
					
					ReShowSettingsHud(client);
				}
				case -41: 
				{
					if(b_HudScreenShake[client])
					{
						b_HudScreenShake[client] = false;
					}
					else
					{
						b_HudScreenShake[client] = true;
					}
					ReShowSettingsHud(client);
				}
				case -42: 
				{
					if(b_HudHitMarker[client])
					{
						b_HudHitMarker[client] = false;
					}
					else
					{
						b_HudHitMarker[client] = true;
					}
					ReShowSettingsHud(client);
				}
				case -80:
				{
					if(b_IgnoreMapMusic[client])
					{
						b_IgnoreMapMusic[client] = false;
					}
					else
					{
						b_IgnoreMapMusic[client] = true;
					}
					ReShowSettingsHud(client);
				}
				case -81:
				{
					b_DisableDynamicMusic[client] = !b_DisableDynamicMusic[client];
					ReShowSettingsHud(client);
				}
				case -82:
				{
					b_EnableRightSideAmmoboxCount[client] = !b_EnableRightSideAmmoboxCount[client];
					ReShowSettingsHud(client);
				}
				case -83:
				{
					b_EnableCountedDowns[client] = !b_EnableCountedDowns[client];
					ReShowSettingsHud(client);
				}
				case -84:
				{
					b_EnableClutterSetting[client] = !b_EnableClutterSetting[client];
					PrintToChat(client,"%t", "Enable Visual Clutter Desc");
				}
				case -85:
				{
					b_EnableNumeralArmor[client] = !b_EnableNumeralArmor[client];
					ReShowSettingsHud(client);
					
				}
				case -86:
				{
					Manual_SoundcacheFixTest(client, 1);
				}
				case -98:
				{
					if(Level[client] >= ROLE_UNLOCK_LEVEL)
						b_UseBeginnerStore[client] = !b_UseBeginnerStore[client];
					
					ReShowSettingsHud(client);
				}
				case -93:
				{
					b_ClassicStarterStore[client] = !b_ClassicStarterStore[client];
					ReShowSettingsHud(client);
				}
				case -92:
				{
					b_ClassicMainStore[client] = !b_ClassicMainStore[client];
					ReShowSettingsHud(client);
				}
				case -94:
				{
					b_SkipSubRoles[client] = !b_SkipSubRoles[client];
					ReShowSettingsHud(client);
				}
				case -95:
				{
					if(Dungeon_Mode())
						ExplainToClientDungeon(client, true);
					else
						StartTutorial(client);
				}
				case -64: //Lower Volume
				{
					f_ZombieVolumeSetting[client] -= 0.05;
					if(f_ZombieVolumeSetting[client] < -1.0)
					{
						f_ZombieVolumeSetting[client] = -1.0;
					}
					ReShowVolumeHud(client);
				}
				case -63: //Up volume
				{
					f_ZombieVolumeSetting[client] += 0.05;
					if(f_ZombieVolumeSetting[client] > 0.0)
					{
						f_ZombieVolumeSetting[client] = 0.0;
					}
					ReShowVolumeHud(client);
				}
				case -71: 
				{
					if(b_BackwardsWalkNotif[client])
					{
						b_BackwardsWalkNotif[client] = false;
					}
					else
					{
						b_BackwardsWalkNotif[client] = true;
					}
					ReShowSettingsHud(client);
				}
				case -72: 
				{
					
					f_Data_InBattleHudDisableDelay[client] += 1.0;

					if(f_Data_InBattleHudDisableDelay[client] > 3.0)
					{
						f_Data_InBattleHudDisableDelay[client] = -2.0;
					}
					ReShowSettingsHud(client);
				}
				case -73: 
				{
					if(b_InteractWithReload[client])
					{
						b_InteractWithReload[client] = false;
					}
					else
					{
						b_InteractWithReload[client] = true;
					}
					PrintToChat(client,"%t", "Enable Reload Interact Desc");
					ReShowSettingsHud(client);
				}
				case -90: 
				{
					if(b_DisableSetupMusic[client])
					{
						b_DisableSetupMusic[client] = false;
					}
					else
					{
						if(PrepareMusicVolume[client] > 0.0)
						{
 							StopSound(client, SNDCHAN_STATIC, "#zombiesurvival/setup_music_extreme_z_battle_dokkan.mp3");
							PrepareMusicVolume[client] = 0.0;
							SetMusicTimer(client, GetTime() + 1);	
						}
						b_DisableSetupMusic[client] = true;
					}
					
					ReShowSettingsHud(client);
				}
				case -96: 
				{
					if(b_LastManDisable[client])
					{
						b_LastManDisable[client] = false;
					}
					else
					{
						b_LastManDisable[client] = true;
					}
					PrintToChat(client,"%t", "Disable Status Lastmann Music Explain");
					ReShowSettingsHud(client);
				}
				case -97:
				{
					if(b_DisplayDamageHudSettingInvert[client])
					{
						b_DisplayDamageHudSettingInvert[client] = false;
					}
					else
					{
						b_DisplayDamageHudSettingInvert[client] = true;
					}
					PrintToChat(client,"%t", "DamageHud Setting Explain");
					ReShowSettingsHud(client);
				}
				case -91: 
				{
					if(b_DisableStatusEffectHints[client])
					{
						b_DisableStatusEffectHints[client] = false;
					}
					else
					{
						b_DisableStatusEffectHints[client] = true;
					}
					
					ReShowSettingsHud(client);
				}
				case -55: //Show Volume Hud
				{
					ReShowVolumeHud(client);
				}
				case -1: //Move Armor Hud right
				{
					ReShowSettingsHud(client);
				}
				default:
				{
					LastMenuPage[client] = 0;
					MenuPage(client, -1);
				}
			}
		}

	}
	return 0;
}

bool Store_GetNextItem(int client, int &i, int &owned, int &scale, int &equipped, int &sell, char[] buffer="", int size=0, int &hidden = 0)
{
	static Item item;
	int length = StoreItems.Length;
	for(; i < length; i++)
	{
		StoreItems.GetArray(i, item);
		if(!item.ChildKit && (item.Owned[client] || item.Scaled[client] || item.Equipped[client]))
		{
			owned = item.Owned[client];
			scale = item.Scaled[client];
			equipped = item.Equipped[client];
			sell = item.Sell[client];
			hidden = item.Hidden;
			
			if(size)
			{
				strcopy(buffer, size, item.Name);
			}
			
			return true;
		}
	}
	return false;
}

// If timed is less than 0, super sale
void Store_DiscountNamedItem(const char[] name, int timed = 0, float discount = -1.0)
{
	int length = StoreItems.Length;
	for(int i; i < length; i++)
	{
		static Item item;
		StoreItems.GetArray(i, item);
		if(StrEqual(name, item.Name, false))
		{
			if(timed)
			{
				item.NPCSeller_Discount = discount < 0.0 ? 0.7 : discount;
				item.NPCSeller_WaveStart = timed;
			}
			else
			{
				item.NPCSeller_Discount = discount < 0.0 ? (timed < 0 ? 0.7 : 0.8) : discount;
				item.NPCSeller = true;
			}

			StoreItems.SetArray(i, item);
			return;
		}
	}

	PrintToChatAll("ERROR: Store_DiscountNamedItem::%s:%d:%f unknown item", name, timed, discount);
}

void Store_RandomizeNPCStore(int StoreFlags, int addItem = 0, float override = -1.0)
{
	int amount;
	int length = StoreItems.Length;
	int[] indexes = new int[length];
	bool rogue = Rogue_Mode();
	int unlock = Rogue_UnlockStore();

	static Item item;
	static ItemInfo info;
	int GrigoriCashLogic = CurrentCash;
	//we dont want to go above this cash amount.
	if(GrigoriCashLogic > 70000)
		GrigoriCashLogic = 70000;

	//If we are in unlock mode, i.e. rogue2, then we want to have a minimim cash amount.
	if(unlock)
	{
		if(GrigoriCashLogic < 3700)
			GrigoriCashLogic = 3700;
	}

	
	for(int i; i < length; i++)
	{
		StoreItems.GetArray(i, item);
		//In here we get each and every single store item that exists in ZR
		//This will not happen if we want to reset the store entirely.
		if((StoreFlags & ZR_STORE_RESET))
		{
			//We want to entirely reset the store...
			item.NPCSeller_Discount = 1.0;
			item.NPCSeller = false;
			item.NPCSeller_WaveStart = 0;
			StoreItems.SetArray(i, item);
			continue;
		}
		//NEVER GO ON SALE, ALWAYS SAME COST.
		if(!unlock && item.StaleCost)
		{
			continue;
		}
		if(item.GregOnlySell == 2 && (!(StoreFlags & ZR_STORE_RESET)))
		{
			//We always sell this if unbought
			//Some items have to be always sold no matter what, in this case its grigori's ammo.
			float ApplySale = 0.7;
			if(override >= 0.0)
				ApplySale = override;

			item.NPCSeller_Discount = ApplySale;
			item.NPCSeller = true;

			for(int c = 1; c <= MaxClients; c++)
			{
				if(item.Owned[c] || item.BoughtBefore[c])
				{
					item.NPCSeller = false;
					break;
				}
			}
			
			StoreItems.SetArray(i, item);
			continue;
			//We only want to do this to the item.
			//it never really has to be reset.
		}

		//Any item thats within a sale thats time limited should tick down here.
		if((StoreFlags & ZR_STORE_WAVEPASSED))
		{
			if(item.NPCSeller_WaveStart > 0)
			{
				if((item.NPCSeller_WaveStart -1) <= 0)
				{
					item.NPCSeller_Discount = 1.0;
					item.NPCSeller = false;
					//remove said sale
				}
				item.NPCSeller_WaveStart--;
				StoreItems.SetArray(i, item);
				continue;
			}
		}
		if(!unlock)
		{
			//in normal zr, we have a few different rules.
			if((StoreFlags & ZR_STORE_DEFAULT_SALE))
			{
				if((item.GregOnlySell && item.GregOnlySell != 2) || (item.ItemInfos && item.GiftId == -1 && !item.NPCWeaponAlways && !item.GregBlockSell && (!item.Hidden)))
				{
					item.GetItemInfo(0, info);
					if(info.Cost > 0 && info.Cost_Unlock > ((GrigoriCashLogic / 3)- 1000) && info.Cost_Unlock < GrigoriCashLogic)
						indexes[amount++] = i;
				}

				if(item.NPCSeller && addItem == 0 && item.NPCSeller_WaveStart <= 0)
				{
					item.NPCSeller = false;
					item.NPCSeller_Discount = 1.0;
					StoreItems.SetArray(i, item);
				}
			}
		}
		else
		{
			//We want to add a few items to the aviable unlock list in rogue2
			if((StoreFlags & ZR_STORE_DEFAULT_SALE))
			{
				if(item.GregOnlySell || (item.ItemInfos && item.GiftId == -1 && !item.NPCWeaponAlways && !item.GregBlockSell && (!item.Hidden)))
				{
					if(!item.NPCSeller && !RogueAlwaysSell(item))
					{
						item.GetItemInfo(0, info);
						if(info.Cost > 0 && info.Cost_Unlock < (GrigoriCashLogic / 3))
							indexes[amount++] = i;
					}
					//if we assume a sale like this is happening, thenwe must reset all previously sold items!
				}
			}
		}
	}


	
	//we dont want to call the bottom part if we are to reset the store!
	//or just pass waves for indication purposes...
	if((StoreFlags & ZR_STORE_WAVEPASSED) || (StoreFlags & ZR_STORE_RESET))
		return;
	
	if(IsValidEntity(EntRefToEntIndex(SalesmanAlive)))
	{
		if(i_SpecialGrigoriReplace == 0)
		{
			if(addItem == 0)
				CPrintToChatAll("{green}Father Grigori{default}: My child, I'm offering new wares!");
			else
				CPrintToChatAll("{green}Father Grigori{default}: My child, I'm offering extra for a limited time!");
		}
		else
		{
			if(addItem == 0)
				CPrintToChatAll("{purple}The World Machine{default}: Come here! I managed to get some items!");
			else
				CPrintToChatAll("{purple}The World Machine{default}: Come here! I managed to get some items, but they vanish fast!");
		}
		bool OneSuperSale = (override < 0.0 && !rogue);
		SortIntegers(indexes, amount, Sort_Random);
		int SellsMax = GrigoriMaxSells;
		if(addItem != 0)
			SellsMax = addItem;
		
		for(int i; i<SellsMax && i<amount; i++) //amount of items to sell
		{
			StoreItems.GetArray(indexes[i], item);
			if(item.NPCSeller)
			{
				SellsMax++;
				continue;
			}
			float ApplySale = 0.8;
			if(rogue)
				ApplySale = 0.5;
				
			if(override >= 0.0)
				ApplySale = override;
				
			item.NPCSeller_Discount = ApplySale;
			if(addItem != 0 && item.NPCSeller_WaveStart <= 0)
			{
				CPrintToChatAll("{green}%s [$$]",item.Name);
				item.NPCSeller_WaveStart = Waves_ScaleDuration(3);
				if(item.NPCSeller_Discount == 0.8)
					item.NPCSeller_Discount = 0.7;
			}
			else if(OneSuperSale)
			{
				CPrintToChatAll("{green}%s [$$]",item.Name);
				OneSuperSale = false;
				item.NPCSeller_Discount = 0.7;
			}
			else if(item.NPCSeller_WaveStart <= 0)
			{
				CPrintToChatAll("{palegreen}%s%s",item.Name, item.NPCSeller_Discount < 1.0 ? " [$]" : "");
			}
			item.NPCSeller = true;
			StoreItems.SetArray(indexes[i], item);
			
			if(item.Section != -1)
			{
				static Item ParentItem;
				//In here we will give any parent of said sold item the discount!
				for(int SemiInfLoop ; SemiInfLoop <= 50 ; SemiInfLoop++)
				{
					//This just prevents infinite loops.
					StoreItems.GetArray(item.Section, ParentItem);
					if(ParentItem.NPCSeller_Discount == 0.0 || ParentItem.NPCSeller_Discount > item.NPCSeller_Discount)
						ParentItem.NPCSeller_Discount = item.NPCSeller_Discount;

					if(ParentItem.NPCSeller_WaveStart < item.NPCSeller_WaveStart)
						ParentItem.NPCSeller_WaveStart = item.NPCSeller_WaveStart;

					ParentItem.NPCSeller = true;
						
					StoreItems.SetArray(item.Section, ParentItem);
					if(ParentItem.Section != -1)
					{
						item = ParentItem;
					}
					else
						break;
				}
			}
		}
	}
	else if(unlock)
	{
		ArrayList sections = new ArrayList();

		SortIntegers(indexes, amount, Sort_Random);
		int SellsMax = addItem;
		if(SellsMax > 0 && amount > 0)
		{
			char buffer[256];
			if(override < 0.0 || override > 0.95)
			{
				strcopy(buffer, sizeof(buffer), "{green}Recovered Items:{palegreen}");
			}
			else
			{
				Format(buffer, sizeof(buffer), "{green}Recovered at -%d％ off:{palegreen}", RoundFloat((1.0 - override) * 100.0));
			}

			for(int i; i<SellsMax && i<amount; i++) //amount of items to sell
			{
				StoreItems.GetArray(indexes[i], item);

				if(amount > SellsMax)
				{
					// Skip some items to increase the rate of other sections
					if(sections.FindValue(item.Section) != -1)
					{
						SellsMax++;
						continue;
					}
				}

				// Blah: Item
				// Blash, Item
				Format(buffer, sizeof(buffer), "%s%s %s", buffer, i ? "," : "", item.Name);

				item.NPCSeller = true;
				float ApplySale = 1.0;

				if(override >= 0.0)
					ApplySale = override;
					
				item.NPCSeller_Discount = ApplySale;
				StoreItems.SetArray(indexes[i], item);
				sections.Push(item.Section);
			}

			CPrintToChatAll(buffer);
		}

		delete sections;
	}
}

bool Store_GetItemData(int index, Item item, ItemInfo info)
{
	if(index < 0 || index >= StoreItems.Length)
		return false;
	
	StoreItems.GetArray(index, item);
	item.GetItemInfo(0, info);
	return true;
}

public Action Access_StoreViaCommand(int client, int args)
{
	if (!IsClientInGame(client))
	{
		return Plugin_Handled;
	}
	
	if(!IsVoteInProgress() && !Waves_CallVote(client))
	{
		if(ClientTutorialStep(client) == 1)
		{
			SetClientTutorialStep(client, 2);
			DoTutorialStep(client, false);	
		}
		PrintToChat(client,"%t", "Opened store via command");
		NPCOnly[client] = 0;
		LastMenuPage[client] = 0;
		MenuPage(client, Store_RoleOpenSection(client));
	}
	return Plugin_Continue;
}

void Store_Menu(int client)
{
	if(CvarInfiniteCash.BoolValue || PapModeDo == PAP_MODE_BUILDING_ONLY)
	{
		StarterCashMode[client] = false;
	}
	Store_OnCached(client);
	if(LastStoreMenu[client] || AnyMenuOpen[client])
	{
		HideMenuInstantly(client);
		//show a blank page to instantly hide it
		CancelClientMenu(client);
		ClientCommand(client, "slot10");
		ResetStoreMenuLogic(client);
	}
	else if(StoreItems && !IsVoteInProgress() && !Waves_CallVote(client))
	{
		if(BetWar_Mode())
		{
			RTSCamera_ShowMenu(client, 0);
			return;
		}

		NPCOnly[client] = 0;
		
		if(ClientTutorialStep(client) == 1)
		{
			SetClientTutorialStep(client, 2);
			DoTutorialStep(client, false);	
		}
		
		LastMenuPage[client] = 0;
		MenuPage(client, Store_RoleOpenSection(client));
	}
}
void HideMenuInstantly(int client)
{
	Menu menu = new Menu(Store_BlankHide);
	menu.AddItem("", "", ITEMDRAW_SPACER);
	menu.Pagination = 0;
	menu.ExitButton = false;
	menu.Display(client, MENU_TIME_FOREVER);
}
static int Store_BlankHide(Menu menu, MenuAction action, int client, int choice)
{
	if(action == MenuAction_End)
	{
		delete menu;
	}
	return 0;
}
void Store_OpenNPCStore(int client)
{
	if(StoreItems && !IsVoteInProgress() && !Waves_CallVote(client))
	{
		RoleNpcReturn[client] = 0;
		NPCOnly[client] = 1;
		LastMenuPage[client] = 0;
		MenuPage(client, -1);
	}
}
/*
void Store_OpenGiftStore(int client, int entity, int price, bool barney)
{
	if(StoreItems && !IsVoteInProgress() && !Waves_CallVote(client))
	{
		NPCOnly[client] = barney ? 3 : 2;
		NPCTarget[client] = EntIndexToEntRef(entity);
		NPCCash[client] = price;
		LastMenuPage[client] = 0;
		MenuPage(client, -1);
	}
}*/


int PassClientBoughtLateGame(int client)
{

	if(PapModeDo == PAP_MODE_BUILDING_ONLY)
		return 0;
	//its too early in the wave, dont force clients to buy
	if(CurrentCash <= 5000)
		return 0;
	int CashUsedMust = RoundToNearest(float(CurrentCash) * 0.5);
	if(CashUsedMust >= 40000)
	{
		//if they spend atleast 40k, allow at all times, this is beacuse there are sometimes wavesets
		//or meme modes that give like a googleplex cash
		CashUsedMust = 40000;
	}

	//enough cash was thrown away.
	return (CashUsedMust - CashSpentTotal[client]);
}

void CheckClientLateJoin(int client, bool RespawnClient = true)
{
	if(b_AntiLateSpawn_Allow[client])
		return;
	//they joined late, make sure they buy something.

	if(PassClientBoughtLateGame(client) > 0)
		return;
	b_AntiLateSpawn_Allow[client] = true;
	//allow them to play.
	if(!RespawnClient)
		return;
		
	if(!Waves_Started())
		DHook_RespawnPlayer(client);
	else if(Waves_InSetup())
		DHook_RespawnPlayer(client);

}
static void MenuPage(int client, int section)
{
	if(dieingstate[client] > 0) //They shall not enter the store if they are downed.
		return;
	
	if(f_PreventMovementClient[client] > GetGameTime())
		return;
	
	Menu menu;
	
	bool starterPlayer = (Level[client] < STARTER_WEAPON_LEVEL && Database_IsCached(client));

	if(CvarInfiniteCash.BoolValue)
	{
		CurrentCash = 999999;
		Ammo_Count_Used[client] = -999999;
		starterPlayer = false;
	}
	CheckClientLateJoin(client);

	bool roleSystem = Store_RolesEnabled();
	bool roleFlow = Store_RoleStarterFlow(client);
	bool roleWide;
	if(roleSystem)
	{
		Store_RoleUpdate(client, -2, true);
		if(roleFlow)
		{
			Store_RoleStarterScan(client);
		}
		else if(!StarterCashMode[client] || b_ClassicStarterStore[client])
		{
			RoleSkipNode[client] = 0;
			RoleGearPhase[client] = false;
			RoleWeaponNode[client] = 0;
			RoleStepHold[client] = false;

			if(StarterCashMode[client] && Store_RoleOwnedDefiner(client) == -1)
				ClientRoleLock[client] = ROLE_NONE;
		}
		
		int roleSection = Store_RoleCheckSection(client, section, roleFlow);
		if(roleSection != section)
		{
			section = roleSection;
			LastMenuPage[client] = 0;
		}
	}
	else if(Store_RoleIsNode(section) || Store_RoleIsSubList(section))
	{
		section = -1;
		LastMenuPage[client] = 0;
	}
	
	if(CurrentMenuItem[client] != section)
	{
		CurrentMenuItem[client] = section;
		CurrentMenuPage[client] = LastMenuPage[client];
		LastMenuPage[client] = 0;
	}
	
	int cash = Store_GetPlayerCash(client, false);
	if(StarterCashMode[client] && cash <= 0 && !(cash == 0 && roleFlow && Store_RoleStarterStage() >= 1 && !AutoLoadouts_IsClientUsing(client) && Store_RoleFreeGearLeft(client)))
	{
		StarterCashMode[client] = false;
		MenuPage(client, section);
		return;
	}
	
	static Item item;
	static ItemInfo info;
	if(section > -1)
	{
		StoreItems.GetArray(section, item);
		
		if(item.ItemInfos)
		{
			menu = new Menu(Store_MenuItem);
			char buffer[512];
			
			int level = item.Owned[client] - 1;
			if(item.ParentKit || level < 0 || NPCOnly[client] == 2 || NPCOnly[client] == 3)
				level = 0;

			item.GetItemInfo(level, info);
			
			char buf[84];
			if(StarterCashMode[client])
				Format(buf, sizeof(buf), "%T", "Loadout Credits", client, cash);
			else
				Format(buf, sizeof(buf), "%T", "Credits", client, cash);

			TranslateItemName(client, item.Name, info.Custom_Name, info.Custom_Name, sizeof(info.Custom_Name));
			
			if(NPCOnly[client] == 1)
			{
				if(i_SpecialGrigoriReplace == 0)
				{
					if(Rogue_Mode())
					{
						Format(buffer, sizeof(buffer), "%T\n%T\n%T\n \n%s\n \n%s ", "TF2: Zombie Riot", client, "Father Grigori's Store", client,"All Items are 10％ off here!", client, buf, info.Custom_Name);
					}
					else
					{
						Format(buffer, sizeof(buffer), "%T\n%T\n%T\n \n%s\n \n%s ", "TF2: Zombie Riot", client, "Father Grigori's Store", client,"All Items are 20％ off here!", client, buf, info.Custom_Name);
					}
				}
				else
				{
					if(Rogue_Mode())
					{
						Format(buffer, sizeof(buffer), "%T\n%T\n%T\n \n%s\n \n%s ", "TF2: Zombie Riot", client, "The World Machine's Items", client,"All Items are 10％ off here!", client, buf, info.Custom_Name);
					}
					else
					{
						Format(buffer, sizeof(buffer), "%T\n%T\n%T\n \n%s\n \n%s ", "TF2: Zombie Riot", client, "The World Machine's Items", client,"All Items are 20％ off here!", client, buf, info.Custom_Name);
					}
				}
			}
			else if(CurrentRound[Rounds_Default] < 2 || Rogue_NoDiscount() || Construction_Mode() || Dungeon_Mode() || !Waves_InSetup())
			{
				Format(buffer, sizeof(buffer), "%T\n \n%s\n \n%s ", "TF2: Zombie Riot", client, buf, info.Custom_Name);
			}
			else
			{
				Format(buffer, sizeof(buffer), "%T\n \n%s\n%T\n%s ", "TF2: Zombie Riot", client, buf, "Store Discount", client, info.Custom_Name);
			}				
			
			Config_CreateDescription(ItemArchetype[info.WeaponArchetype], info.Classname, info.Attrib, info.Value, info.Attribs, buffer, sizeof(buffer));
			
			TranslateItemName(client, info.Desc, info.Rogue_Desc, info.Rogue_Desc, sizeof(info.Rogue_Desc));
			menu.SetTitle("%s\n%s\n ", buffer, info.Rogue_Desc);
			
			if(NPCOnly[client] == 2 || NPCOnly[client] == 3)
			{
				char buffer2[16];
				IntToString(section, buffer2, sizeof(buffer2));
				
				ItemCost(client, item, info.Cost);
				if(!item.NPCWeaponAlways)
					info.Cost -= NPCCash[client];
				
				Format(buffer, sizeof(buffer), "%T ($%d)", "Buy", client, info.Cost);
				menu.AddItem(buffer2, buffer, info.Cost > cash ? ITEMDRAW_DISABLED : ITEMDRAW_DEFAULT);
			}
			else
			{
				int style = ITEMDRAW_DEFAULT;
				if(info.ScrapCost > 0) //Make scrap cost preffered, dont bother with anything else.
				{
					if((info.ScrapCost > (Scrap[client])) && !CvarInfiniteCash.BoolValue)
					{
						style = ITEMDRAW_DISABLED;
					}
					Format(buffer, sizeof(buffer), "%T ($%d) [%d]", "Buy Scrap", client, info.ScrapCost , Scrap[client]);

					char buffer2[16];
					IntToString(section, buffer2, sizeof(buffer2));
					menu.AddItem(buffer2, buffer, style);

					//SCRAP LOGIC ABOVE!
					//BELOW IS NORMAL STORE STUFF!
				}
				else
				{
					int Repeat_Filler = 0;
					if(item.Equipped[client])
					{
						if(info.AmmoBuyMenuOnly && info.AmmoBuyMenuOnly < Ammo_MAX)	// Weapon with A2735mmo, buyable only
						{	
							int cost = AmmoData[info.AmmoBuyMenuOnly][0];
							Format(buffer, sizeof(buffer), "%T ($%d)", AmmoNames[info.AmmoBuyMenuOnly], client, cost);
							if(cost > cash)
								style = ITEMDRAW_DISABLED;
						}
						else if(info.Ammo && info.Ammo < Ammo_MAX)	// Weapon with Ammo
						{	
							int cost = AmmoData[info.Ammo][0];
							Format(buffer, sizeof(buffer), "%T ($%d)", AmmoNames[info.Ammo], client, cost);
							if(cost > cash)
								style = ITEMDRAW_DISABLED;
						}
						else	// No Ammo
						{
							Format(buffer, sizeof(buffer), "%s", "-");
							style = ITEMDRAW_DISABLED;
						}
					}
					else if(item.ChildKit || item.Owned[client] || (info.Cost <= 0 && (item.Scale*item.Scaled[client]) <= 0))	// Owned already or free
					{
						Format(buffer, sizeof(buffer), "%T", "Equip", client);
						if(info.VisualDescOnly)
						{
							style = ITEMDRAW_DISABLED;
						}
					}
					else	// Buy it
					{
						ItemCost(client, item, info.Cost);
						
						Format(buffer, sizeof(buffer), "%T ($%d)", "Buy", client, info.Cost);
						
						if (NextAutoBuy[client] == section)
							Format(buffer, sizeof(buffer), "%s [%T]", buffer, "Selected For Purchase", client);
					}
					
					char buffer2[16];
					IntToString(section, buffer2, sizeof(buffer2));
					menu.AddItem(buffer2, buffer, style);	// 0
					Repeat_Filler ++;
					
					bool fullSell = (item.BuyWave[client] == Waves_GetRoundScale());
					bool canSell = (!item.ChildKit && item.Owned[client] && ((info.Cost && fullSell) || item.Sell[client] > 0));
					if(item.GregOnlySell == 2)
					{
						canSell = false;
					}
					if(item.Equipped[client] && (info.AmmoBuyMenuOnly && info.AmmoBuyMenuOnly < Ammo_MAX) || (info.Ammo && info.Ammo < Ammo_MAX))	// Weapon with Ammo
					{
						if(info.AmmoBuyMenuOnly && info.AmmoBuyMenuOnly < Ammo_MAX)	// Weapon with A2735mmo, buyable only
						{
							int cost = AmmoData[info.AmmoBuyMenuOnly][0] * 10;
							Format(buffer, sizeof(buffer), "%T x10 ($%d)", AmmoNames[info.AmmoBuyMenuOnly], client, cost);
							if(cost > cash)
								style = ITEMDRAW_DISABLED;
							Repeat_Filler ++;
							menu.AddItem(buffer2, buffer, style);	// 1
						}
						else
						{
							int cost = AmmoData[info.Ammo][0] * 10;
							Format(buffer, sizeof(buffer), "%T x10 ($%d)", AmmoNames[info.Ammo], client, cost);
							if(cost > cash)
								style = ITEMDRAW_DISABLED;
							Repeat_Filler ++;
							menu.AddItem(buffer2, buffer, style);	// 1
						}
					}
					else if(item.Equipped[client] || canSell)
					{
						Repeat_Filler ++;
						menu.AddItem(buffer2, "-", ITEMDRAW_DISABLED);	// 1
					}

					//We shall allow unequipping again.
					if(item.Equipped[client] && item.GregOnlySell != 2)
					{
						Format(buffer, sizeof(buffer), "%T", "Unequip", client);
						menu.AddItem(buffer2, buffer, item.ChildKit ? ITEMDRAW_DISABLED : ITEMDRAW_DEFAULT);	// 2
						Repeat_Filler ++;
					}
					else if(canSell)
					{
						Repeat_Filler ++;
						menu.AddItem(buffer2, "-", ITEMDRAW_DISABLED);	// 2
					}

					if(canSell)
					{
						Repeat_Filler ++;
						Format(buffer, sizeof(buffer), "%T ($%d) | (%T: $%d)", "Sell", client, fullSell ? item.BuyPrice[client] : item.Sell[client], "Credits After Selling", client, (fullSell ? item.BuyPrice[client] : item.Sell[client]) + (cash));	// 3
						menu.AddItem(buffer2, buffer);
					}
					else
					{
						Repeat_Filler ++;
						menu.AddItem(buffer2, "-", ITEMDRAW_DISABLED);	// 2
					}
					
					level = item.Owned[client];
					if(level < 1 || NPCOnly[client] == 2 || NPCOnly[client] == 3)
						level = 1;

					bool CanBePapped = false;
					ItemInfo info2;

					//allow inspecting kit children
					if(item.ParentKit)
					{
						static Item subItem;
						int length = StoreItems.Length;
						for(int i; i < length; i++)
						{
							StoreItems.GetArray(i, subItem);
							if(subItem.Section == section /*this is also just item index?*/)
							{
								if(subItem.GetItemInfo(level, info2))
								{
									CanBePapped = true;
									break;
								}
							}
						}
					}
					else
					{
						if(item.GetItemInfo(level, info2))
							CanBePapped = true;
					}
					
					bool tinker = Blacksmith_HasTinker(client, section) || GemCrafter_HasEffect(section);
					
					if(CanBePapped)
					{
						for(int Repeatuntill; Repeatuntill < 10; Repeatuntill++)
						{
							if(Repeat_Filler < 4)
							{
								Repeat_Filler ++;
								menu.AddItem(buffer2, "-", ITEMDRAW_DISABLED);	// 2
							}
							else
							{
								Repeat_Filler ++;
								break;
							}
						}
						Format(buffer, sizeof(buffer), "[%T]\n ", "Weapon Enhancement", client);
						menu.AddItem(buffer2, buffer);
					}
					if(tinker || item.Tags[0] || info.ExtraDesc[0] || item.Author[0] || info.WeaponFaction1)
					{
						for(int Repeatuntill; Repeatuntill < 10; Repeatuntill++)
						{
							if(Repeat_Filler < 5)
							{
								Repeat_Filler ++;
								menu.AddItem(buffer2, "-", ITEMDRAW_DISABLED);	// 2
							}
							else
							{
								Repeat_Filler ++;
								break;
							}
						}
						Format(buffer, sizeof(buffer), "%T", tinker ? "View Modifiers" : (info.ExtraDesc[0] ? "Extra Description" : "Tags & Author"), client);

						menu.AddItem(buffer2, buffer);
					}
				}
			}
			
			menu.ExitBackButton = true;
			if(menu.Display(client, MENU_TIME_FOREVER))
			{
				SetStoreMenuLogic(client);
			}
			
			return;
		}
		
		char buf[255];
		if(StarterCashMode[client])
			Format(buf, sizeof(buf), "%T", "Loadout Credits", client, cash);
		else
			Format(buf, sizeof(buf), "%T", "Credits_Menu", client, cash, GlobalExtraCash + CashReceivedNonWave[client]);
		Format(buf, sizeof(buf), "%T", "Credits_Menu", client, cash, GlobalExtraCash + CashReceivedNonWave[client]);
		item.GetItemInfo(0, info);
		menu = new Menu(Store_MenuPage);
		if(NPCOnly[client] == 1)
		{
			menu.SetTitle("%T\n%T\n%T\n \n%ss\n \n%s", starterPlayer ? "Starter Mode" : "TF2: Zombie Riot", client, "Father Grigori's Store", client,"All Items are 20％ off here!", client, buf, info.Custom_Name);
		}
		else if(UsingChoosenTags[client])
		{
			if(CurrentRound[Rounds_Default] < 2 || Rogue_NoDiscount() || Construction_Mode() || Dungeon_Mode() || !Waves_InSetup())
			{
				menu.SetTitle("%T\n%T\n%s\n \n ", starterPlayer ? "Starter Mode" : "TF2: Zombie Riot", client, "Cherrypick Weapon", client, buf);
			}
			else
			{
				menu.SetTitle("%T\n%T\n%s\n%T\n ", starterPlayer ? "Starter Mode" : "TF2: Zombie Riot", client, "Cherrypick Weapon", client, buf, "Store Discount", client);
			}
		}
		else if(CurrentRound[Rounds_Default] < 2 || Rogue_NoDiscount() || Construction_Mode() || Dungeon_Mode() || !Waves_InSetup())
		{
			menu.SetTitle("%T\n \n%s\n \n%s", starterPlayer ? "Starter Mode" : "TF2: Zombie Riot", client, buf, info.Custom_Name);
		}
		else
		{
			menu.SetTitle("%T\n \n%s\n%T\n%s", starterPlayer ? "Starter Mode" : "TF2: Zombie Riot", client, buf, "Store Discount", client, info.Custom_Name);
		}
	}
	else
	{		
		int xpLevel = LevelToXp(Level[client]);
		int xpNext = LevelToXp(Level[client]+1);
		
		char buf[255];
		if(StarterCashMode[client])
			Format(buf, sizeof(buf), "%T", "Loadout Credits", client, cash);
		else
			Format(buf, sizeof(buf), "%T", "Credits_Menu", client, cash, GlobalExtraCash + CashReceivedNonWave[client]);
		if(AutoLoadouts_IsClientUsing(client))
		{
			Autoloadout_DisplayCurrentAuto(client, buf, sizeof(buf));
			AutoLoadouts_DisplayNextItem(client, buf, sizeof(buf));
		}
		if(WhatModifierSetting[0])
			Format(buf, sizeof(buf), "%s\n%T: [%T]\n ", buf, "Current Modifier", client,WhatModifierSetting,client);
		int nextAt = xpNext-xpLevel;
		char roleLine[96];
		if(roleSystem && section == -1 && !StarterCashMode[client])
			Store_RoleTitleLine(client, roleLine, sizeof(roleLine));
		
		menu = new Menu(Store_MenuPage);
		if(NPCOnly[client] == 1)
		{
			if(i_SpecialGrigoriReplace == 0)
				menu.SetTitle("%T\n%T\n%T\n \n%s\n \n ", starterPlayer ? "Starter Mode" : "TF2: Zombie Riot", client, "Father Grigori's Store", client,"All Items are 20％ off here!", client, buf);
			else
			{
				menu.SetTitle("%T\n%T\n%T\n \n%s\n \n ", starterPlayer ? "Starter Mode" : "TF2: Zombie Riot", client, "The World Machine's Items", client,"All Items are 20％ off here!", client, buf);
			}
		}
		else if(CurrentRound[Rounds_Default] < 2 || Rogue_NoDiscount() || Construction_Mode() || Dungeon_Mode() || !Waves_InSetup())
		{
			if(UsingChoosenTags[client])
			{
				menu.SetTitle("%T\n%T\n \n%s\n ", "TF2: Zombie Riot", client, "Cherrypick Weapon", client, buf);
			}
			else if(!CvarLeveling.BoolValue)
			{
				menu.SetTitle("%T\n \n%s\n ", "TF2: Zombie Riot", client, buf);
			}
			else if(Database_IsCached(client))
			{
				menu.SetTitle("%T\n \n%T%s\n%s\n ", starterPlayer ? "Starter Mode" : "TF2: Zombie Riot", client, "XP and Level", client, Level[client], XP[client] - xpLevel, nextAt, roleLine, buf);
			}
			else
			{
				menu.SetTitle("%T\n \n%T\n%s\n ", "TF2: Zombie Riot", client, "XP Loading", client, buf);
			}
		}
		else
		{
			if(UsingChoosenTags[client])
			{
				menu.SetTitle("%T\n%T\n \n%s\n%T\n ", "TF2: Zombie Riot", client, "Cherrypick Weapon", client, buf, "Store Discount", client);
			}
			else if(!CvarLeveling.BoolValue)
			{
				menu.SetTitle("%T\n \n%s\n%T\n ", "TF2: Zombie Riot", client, buf, "Store Discount", client);
			}
			else if(Database_IsCached(client))
			{
				menu.SetTitle("%T\n \n%T%s\n%s\n%T\n ", starterPlayer ? "Starter Mode" : "TF2: Zombie Riot", client, "XP and Level", client, Level[client], XP[client] - xpLevel, nextAt, roleLine, buf, "Store Discount", client);
			}
			else
			{
				menu.SetTitle("%T\n \n%T\n%s\n%T\n ", "TF2: Zombie Riot", client, "XP Loading", client, buf, "Store Discount", client);
			}
		}
		
		if(!UsingChoosenTags[client] && !NPCOnly[client] && (section == -1 || (roleFlow && Store_RoleIsNode(section))))
		{
			char buffer[32];
			if(StarterCashMode[client])
			{
				Format(buffer, sizeof(buffer), "%T\n ", "Confirm Loadout", client);
				int roleProgress = roleFlow ? Store_RoleProgressEntry(client, section) : 0;
				if(roleProgress == 1 || roleProgress == 2 || roleProgress == 9)
					Format(buffer, sizeof(buffer), "%T", "Confirm Loadout", client);
				
				int ConfirmAllow = ITEMDRAW_DISABLED;
				if(CvarInfiniteCash.BoolValue)
				{
					ConfirmAllow = ITEMDRAW_DEFAULT;
				}
				bool roleSteps = (roleFlow && !AutoLoadouts_IsClientUsing(client));
				if(roleSteps ? (Store_RoleStarterStage() >= 2) : (CashSpentTotal[client] > 1/*|| Level[client] >= 10*/))
				{
					ConfirmAllow = ITEMDRAW_DEFAULT;
				}
				if(Waves_Started())
				{
					ConfirmAllow = ITEMDRAW_DEFAULT;
				}
				if(!roleFlow)
				{
					menu.AddItem("-26", buffer, ConfirmAllow);
				}
				else
				{
					if(section == -1)
						roleWide = true;

					if(ConfirmAllow != ITEMDRAW_DISABLED)
					{
						Store_RoleAddExit(menu, client, section, buffer);
						if(section == -1)
							roleProgress = 0;
					}
				}
				if(roleProgress)
					Store_RoleAddProgress(menu, client, roleProgress);
			}
			else
			{
				if(roleSystem && Store_RoleCanReturn(client))
				{
					char roleReturn[64];
					Format(roleReturn, sizeof(roleReturn), "%T", "Return To Starter Store", client);
					menu.AddItem("-31", roleReturn);
					roleWide = true;
				}

				Format(buffer, sizeof(buffer), "%T", "Owned Items", client);
				if(Level[client] < 5 && (IsClientInBuyTutorial(client) || AutoLoadouts_IsClientUsing(client)))
					menu.AddItem("-2", buffer, ITEMDRAW_DISABLED);
				else
					menu.AddItem("-2", buffer);
			}
		}
	}
	
	bool found;
	char buffer[64];
	int length = StoreItems.Length;
	int ClientLevel = Level[client];
	bool hasKit = Store_HasWeaponKit(client);
	
	if(CvarInfiniteCash.BoolValue)
	{
		ClientLevel = 9999; //Set client lvl to 9999 for shop if infinite cash is enabled.
	}
	else if(!CvarLeveling.BoolValue)
	{
		ClientLevel = 999;
	}
	bool roleSales = (roleSystem && !roleFlow && !NPCOnly[client] && !UsingChoosenTags[client]);
	if(roleSystem)
	{
		Store_RoleBeginList(client, section, roleFlow);
		if(roleSales)
			Store_RoleSaleScan(client, ClientLevel);

		if(Store_RoleAddEntries(menu, client, section, roleFlow))
			found = true;
	}
	if(section == -2)
	{
		Format(buffer, sizeof(buffer), "%T", "Sell All Items", client);
		menu.AddItem("-999969", buffer);
	}
	if(section == -999969)
	{
		char buffer2[128];
		if(Waves_Started())
			Format(buffer2, sizeof(buffer2), "%T", "Sell Items Confirm", client);
		else
			Format(buffer2, sizeof(buffer2), "%T", "Sell Items Confirm Pref", client);

		menu.AddItem("-9999691", buffer2, ITEMDRAW_DISABLED);
		Format(buffer, sizeof(buffer), "%T", "No", client);
		menu.AddItem("-9999692", buffer);
		Format(buffer, sizeof(buffer), "%T", "Yes", client);
		menu.AddItem("-9999693", buffer);

	}
	else if(section == -9999693)
	{
		//Sell all items
		for(int i; i<length; i++)
		{
			StoreItems.GetArray(i, item);
			if(!item.Hidden) //dont sell hidden items!
				TryAndSellOrUnequipItem(i, item, client, false, false, true);
		}
		Store_ApplyAttribs(client);
		Store_GiveAll(client, GetClientHealth(client));
		ClientCommand(client, "playgamesound \"mvm/mvm_money_pickup.wav\"");
		MenuPage(client, 0);	
		if(!Waves_Started())
		{
			StarterCashMode[client] = true;
		}	
		if(CvarInfiniteCash.BoolValue || PapModeDo == PAP_MODE_BUILDING_ONLY)
		{
			StarterCashMode[client] = false;
		}
		return;
	}
	else
	{
		bool roleSorted = (roleFlow && RoleListNode == RNODE_STAGE && Store_RoleStarterStage() >= 1);
		if(roleSorted)
			Store_RoleSortUpgrades(client);
		
		bool roleSwap = (roleSystem && !roleFlow && !NPCOnly[client] && !UsingChoosenTags[client] && !Store_RoleClassic(client));
		int roleLater = -1;
		for(int roleWalk; roleWalk<=length; roleWalk++)
		{
			int i = roleWalk;
			if(roleWalk == length)
			{
				if(roleLater == -1)
					break;

				i = roleLater;
			}
			else if(roleSorted)
			{
				i = RoleOrder.Get(roleWalk);
			}
			
			StoreItems.GetArray(i, item);
			item.GetItemInfo(0, info);
			if(roleSwap && roleLater == -1 && roleWalk < length && item.RoleGrigori && !item.ItemInfos && item.Section == section)
			{
				Format(buffer, sizeof(buffer), "%T", "Grigori Sales", client);
				menu.AddItem("-35", buffer);
				RoleNpcFrom[client] = section;
				roleLater = i;
				found = true;
				continue;
			}

			if(roleSystem && section != -2 && !Store_RoleAllows(client, item, RoleListLocked, RoleListRole))
				continue;
			
			if(NPCOnly[client] == 1)	// Greg Store Menu
			{
				if(!item.ItemInfos)
					continue;
					//dont display categories here....
				if((!item.NPCSeller && item.NPCSeller_WaveStart == 0) || item.Level > ClientLevel)
					continue;
			}
			else if(NPCOnly[client] == 2 || NPCOnly[client] == 3)	// Rebel Store Menu
			{
				if(item.Level > ClientLevel)
					continue;
			}
			else if(UsingChoosenTags[client])	// Tag Search Menu
			{
				if(item.Hidden || item.Level > ClientLevel)
					continue;
				
				int a;
				int length2 = ChoosenTags[client].Length;
				for(; a < length2; a++)
				{
					ChoosenTags[client].GetString(a, buffer, sizeof(buffer));
					if(StrContains(item.Tags, buffer) == -1)
						break;	// Failed
				}

				if(a < length2)
					continue;
			}
			else if(section == -2)
			{
				// Bought Items
				if((!item.Starter && item.Hidden) || (!item.Owned[client] && !item.Scaled[client]))
					continue;
			}
			else if(!Store_RoleListsItem(client, section, i, item, info, roleFlow))
			{
				continue;
			}
			else if(starterPlayer && !roleSystem && !Rogue_UnlockStore())
			{
				if(!item.Starter)
					continue;
			}
			else if(item.Level > ClientLevel)
			{
				continue;
			}
			else if(item.NPCSeller || item.NPCSeller_WaveStart > 0)
			{
				//empty
			}
			else if(item.Hidden)
			{
				continue;
			}
			
			if(NPCOnly[client] == 3)
			{
				if(!item.NPCWeaponAlways)
					continue;
			}
			else if(NPCOnly[client] == 2)
			{
				if(item.NPCWeapon < 0)
					continue;
			}
			else if(item.NPCWeapon > 9)
			{
				continue;
			}

			if(NPCOnly[client] != 1 && item.GregOnlySell && !item.Owned[client])
			{
				// Block showing items if only sell
				continue;
			}

			//do not display pap in the menu if its building only.
			if(PapModeDo == PAP_MODE_BUILDING_ONLY && item.Internal_ClickEnhance)
				continue;
			
			if (item.ViewTeutonOnly == VIEW_TEUTON_ONLY && IsEntityAlive(client))
				continue;
			
			if (item.ViewTeutonOnly == VIEW_TEUTON_EXCEPTION && !IsEntityAlive(client))
				continue;
			
			if(item.GiftId != -1 && !Items_HasIdItem(client, item.GiftId))
				continue;

			if(NPCOnly[client] == 2 || NPCOnly[client] == 3)
			{
				if(item.ItemInfos)
				{
					int npcwallet = item.NPCWeaponAlways ? 0 : NPCCash[client];
					
					item.GetItemInfo(0, info);
					if((info.Cost < 1001 || info.Cost <= CurrentCash) && RoundToCeil(float(info.Cost) * SellAmount()) > npcwallet)
					{
						ItemCost(client, item, info.Cost);
						TranslateItemName(client, item.Name, info.Custom_Name, info.Custom_Name, sizeof(info.Custom_Name));
						Format(buffer, sizeof(buffer), "%s [$%d]", info.Custom_Name, info.Cost - npcwallet);
						
						if(!item.BoughtBefore[client])
						{
							if(Rogue_UnlockStore())
							{
								if(item.NPCSeller_WaveStart > 0)
								{
									Format(buffer, sizeof(buffer), "%s%s [Waves Left:%i]", buffer, "{$}", item.NPCSeller_WaveStart);
								}
								else if(item.NPCSeller && item.NPCSeller_Discount < 1.0)
								{
									Format(buffer, sizeof(buffer), "%s {$}", buffer);
								}
							}
							else if(item.NPCSeller_WaveStart > 0)
							{
								Format(buffer, sizeof(buffer), "%s {$$} [Waves Left:%i]", buffer, item.NPCSeller_WaveStart);
							}
							else if(item.NPCSeller)
							{
								Format(buffer, sizeof(buffer), "%s {$%s}", buffer, item.NPCSeller_Discount < 0.71 ? "$" : "");
							}
						}
						
						Store_EquipSlotSuffix(client, item.Slot, buffer, sizeof(buffer));
						IntToString(i, info.Classname, sizeof(info.Classname));
						menu.AddItem(info.Classname, buffer);
						found = true;
					}
				}
			}
			else if(!item.ItemInfos)
			{
				Store_EquipSlotSuffix(client, item.Slot, buffer, sizeof(buffer));
				IntToString(i, info.Classname, sizeof(info.Classname));
				//do not have custom name here, its in the menu and thus the custom names never apear. this isnt even for weapons.
				TranslateItemName(client, item.Name, info.Custom_Name, buffer, sizeof(buffer));
				if(roleSystem && (item.RoleMenu || item.RoleCountExtra) && !roleFlow && !RoleListLocked && !NPCOnly[client] && !UsingChoosenTags[client] && !Store_RoleClassic(client))
					Store_RoleAppendCount(client, item.RoleMenu ? Store_RoleMenuCount(item.RoleMenu) : RoleCountRole[item.RoleCountExtra], buffer, sizeof(buffer));
				
				if(roleSales)
				{
					Store_RoleAppendSale(Store_RoleSaleBelow(i), buffer, sizeof(buffer));
				}
				else if(item.NPCSeller_WaveStart > 0)
				{
					Format(buffer, sizeof(buffer), "%s {$$}", buffer);
				}
				else if(item.NPCSeller_Discount > 0.0 && item.NPCSeller_Discount < 1.0)
				{
					Format(buffer, sizeof(buffer), "%s {$%s}", buffer, item.NPCSeller_Discount < 0.71 ? "$" : "");
				}
				int style = ITEMDRAW_DEFAULT;
				if(Level[client] < 5 && item.WhiteOut == WHITEOUT_ONLYLOADOUTAUTO && (IsClientInBuyTutorial(client) || AutoLoadouts_IsClientUsing(client)))
				{
					style = ITEMDRAW_DISABLED;
				}
				else if(Level[client] < 5 && item.WhiteOut == WHITEOUT_ONLYLOADOUTAUTO_BLOCKBEFORE && IsClientInBuyTutorial(client) && !AutoLoadouts_IsClientUsing(client))
				{
					style = ITEMDRAW_DISABLED;
				}
				//category has some type of sale in it !
				menu.AddItem(info.Classname, buffer, style);
				found = true;
			}
			else
			{
				item.GetItemInfo(0, info);
	//			if(UsingChoosenTags[client] || item.ParentKit)
				{
					int style = ITEMDRAW_DEFAULT;
					IntToString(i, info.Classname, sizeof(info.Classname));
					TranslateItemName(client, item.Name, info.Custom_Name, info.Custom_Name, sizeof(info.Custom_Name));
					if(info.ScrapCost > 0)
					{
						Format(buffer, sizeof(buffer), "%s ($%d) [$%d]", info.Custom_Name, info.ScrapCost, Scrap[client]);
						if(Item_ClientHasAllRarity(client, info.UnboxRarity))
							style = ITEMDRAW_DISABLED;
					}
					else if(item.Equipped[client])
					{
						Format(buffer, sizeof(buffer), "%s [%T]", info.Custom_Name, "Equipped", client);
					}
					else if(item.Owned[client])
					{
						Format(buffer, sizeof(buffer), "%s [%T]", info.Custom_Name, "Purchased", client);
					}
					else if(!info.Cost && item.Level)
					{
						Format(buffer, sizeof(buffer), "%s [Lv %d]", info.Custom_Name, item.Level);
					}
					else if(info.Cost >= 999999 && !CvarInfiniteCash.BoolValue)
					{
						continue;
					}
					else if(info.Cost_Unlock > 1000 && StartCash < 750 && StarterCashMode[client])
					{
						continue;
					}
					else if(item.WhiteOut == WHITEOUT_DISABLE && Rogue_UnlockStore() && !item.NPCSeller && (item.Hidden || (!RogueAlwaysSell(item))) && !CvarInfiniteCash.BoolValue)
					{
						if(Rogue_UnlockStore() > 1)
							continue;
						
						Format(buffer, sizeof(buffer), "%s [↑]", info.Custom_Name);
					}
					else if(Level[client] < 5 && item.WhiteOut == WHITEOUT_ONLYLOADOUTAUTO && (IsClientInBuyTutorial(client) || AutoLoadouts_IsClientUsing(client)))
					{
						style = ITEMDRAW_DISABLED;
						Format(buffer, sizeof(buffer), "%s", info.Custom_Name);
					}
					else if(Level[client] < 5 && item.WhiteOut == WHITEOUT_ONLYLOADOUTAUTO_BLOCKBEFORE && IsClientInBuyTutorial(client) && !AutoLoadouts_IsClientUsing(client))
					{
						style = ITEMDRAW_DISABLED;
						Format(buffer, sizeof(buffer), "%s", info.Custom_Name);
					}
					else if(item.WhiteOut == WHITEOUT_DISABLE && !CvarUnlockStore.BoolValue && info.Cost_Unlock > 1000 && !Rogue_UnlockStore() && info.Cost_Unlock > CurrentCash)
					{
						Format(buffer, sizeof(buffer), "%s [%.0f％]", info.Custom_Name, float(CurrentCash) * 100.0 / float(info.Cost_Unlock));
						style = ITEMDRAW_DISABLED;
					}
					else
					{
						ItemCost(client, item, info.Cost);
						if(hasKit && item.NoKit)
						{
							Format(buffer, sizeof(buffer), "%s [WEAPON KIT EQUIPPED]", info.Custom_Name);
							style = ITEMDRAW_DISABLED;
						}
						else
						{
							if(item.WhiteOut == WHITEOUT_ENABLE)
							{
								Format(buffer, sizeof(buffer), "%s", info.Custom_Name);
								style = ITEMDRAW_DISABLED;
							}
							else if(!info.Cost)
							{
								Format(buffer, sizeof(buffer), "%s", info.Custom_Name);
							}
							else
							{
								Format(buffer, sizeof(buffer), "%s [$%d]", info.Custom_Name, info.Cost);
							}
						}

						if(item.RoleFree && !info.Cost && style == ITEMDRAW_DEFAULT)
							StrCat(buffer, sizeof(buffer), " [FREE]");

						if(roleFlow && style == ITEMDRAW_DEFAULT && Store_RoleSellFirst(client, i, item))
							style = ITEMDRAW_DISABLED;

						if(style == ITEMDRAW_DEFAULT && info.Cost <= cash)
						{
							RoleListCanBuy = true;
							if(item.RoleStage == ROLESTAGE_UPGRADE)
								RoleListUpgradeLeft = true;
						}
						else if(roleFlow && info.Cost > cash)
						{
							style = ITEMDRAW_DISABLED;
						}
					}
					
					if(Store_EquipSlotSuffix(client, item.Slot, buffer, sizeof(buffer)))
					{

					}
					//Dont show discount if bought before.
					else if(GemCrafter_HasEffect(i))
					{
						StrCat(buffer, sizeof(buffer), " {+}");
					}
					else if(!item.BoughtBefore[client])
					{
						if(Rogue_UnlockStore())
						{
							if(item.NPCSeller_WaveStart > 0)
							{
								Format(buffer, sizeof(buffer), "%s%s [Waves Left:%i]", buffer, "{$}", item.NPCSeller_WaveStart);
							}
							else if(item.NPCSeller && item.NPCSeller_Discount < 1.0)
							{
								Format(buffer, sizeof(buffer), "%s {$}", buffer);
							}
						}
						else if(item.NPCSeller_WaveStart > 0)
						{
							Format(buffer, sizeof(buffer), "%s {$$} [Waves Left:%i]", buffer, item.NPCSeller_WaveStart);
						}
						else if(item.NPCSeller)
						{
							Format(buffer, sizeof(buffer), "%s {$%s}", buffer, item.NPCSeller_Discount < 0.71 ? "$" : "");
						}
					}

					if(roleSystem && item.Internal_ClickEnhance && style == ITEMDRAW_DEFAULT && Level[client] < ROLE_UNLOCK_LEVEL && Store_RoleCanAffordEnhance(client, cash))
						StrCat(buffer, sizeof(buffer), " [!]");
					
					menu.AddItem(info.Classname, buffer, style);
					found = true;
				}
			}
		}
	}

	if(roleFlow && RoleListNode == RNODE_STAGE)
	{
		if(Store_RoleStarterStage() == 1)
		{
			if(!RoleListUpgradeLeft && !RoleStepHold[client])
			{
				delete menu;
				RoleGearPhase[client] = true;
				CurrentMenuPage[client] = 0;
				MenuPage(client, section);
				return;
			}
		}
		else if(!RoleListCanBuy)
		{
			delete menu;
			StarterCashMode[client] = false;
			MenuPage(client, -1);
			return;
		}
	}

	if(UsingChoosenTags[client])
	{
		if(!found)
		{
			Format(buffer, sizeof(buffer), "%T", "None", client);
			IntToString(CurrentMenuItem[client], info.Classname, sizeof(info.Classname));
			menu.AddItem(info.Classname, buffer, ITEMDRAW_DISABLED);
		}
		
		menu.ExitBackButton = true;
		if(DisplayMenuAtCustom(menu, client, CurrentMenuPage[client]))
		{
			SetStoreMenuLogic(client);
		}
		
		return;
	}
	else if(section == -1 && !NPCOnly[client])
	{
		if(roleSystem)
		{
			Format(buffer, sizeof(buffer), "%T", "Team Composition", client);
			menu.AddItem("-34", buffer);
		}
		else
		{
			Format(buffer, sizeof(buffer), "%T", "Loadouts", client);
			menu.AddItem("-22", buffer);
		}

		Format(buffer, sizeof(buffer), "%T", "Settings", client);
		menu.AddItem("-23", buffer);

		if(Rogue_ArtifactEnabled())
		{
			Format(buffer, sizeof(buffer), "%T", "Collected Artifacts", client);
			menu.AddItem("-24", buffer);
		}

		if(Level[client] > STARTER_WEAPON_LEVEL && CvarSkillPoints.BoolValue)
		{
			Format(buffer, sizeof(buffer), "%T", "Skill Tree", client);
			menu.AddItem("-25", buffer);
		}

		if(roleSystem && !roleFlow)
		{
			Format(buffer, sizeof(buffer), "%T", "Loadouts", client);
			menu.AddItem("-22", buffer);
		}

		if(Level[client] > STARTER_WEAPON_LEVEL)
		{
			Format(buffer, sizeof(buffer), "%T", "Cherrypick Weapon", client);
			menu.AddItem("-30", buffer);
		}
		
		Format(buffer, sizeof(buffer), "%T", "Help?", client);
		menu.AddItem("-3", buffer);
		
		if(starterPlayer)
		{
			menu.AddItem("-43", buffer, ITEMDRAW_SPACER);

			Format(buffer, sizeof(buffer), "%T", "Skip Starter", client);
			menu.AddItem("-43", buffer);
		}
		else
		{
			Format(buffer, sizeof(buffer), "%T", "Encyclopedia", client);
			menu.AddItem("-13", buffer);

			Format(buffer, sizeof(buffer), "%T", "Status Effect List", client);
			menu.AddItem("-100", buffer);
		}

		if(DisplayMenuAtCustom(menu, client, CurrentMenuPage[client], roleWide))
		{
			SetStoreMenuLogic(client);
		}
	}
	else
	{
		if(!found)
		{
			Format(buffer, sizeof(buffer), "%T", "None", client);
			menu.AddItem("0", buffer, ITEMDRAW_DISABLED);
		}

		menu.ExitBackButton = (section != -1 || (NPCOnly[client] == 1 && RoleNpcReturn[client] != 0));
		if(DisplayMenuAtCustom(menu, client, CurrentMenuPage[client]))
		{
			SetStoreMenuLogic(client);
		}
	}
}

public int Store_MenuPage(Menu menu, MenuAction action, int client, int choice)
{
	
	switch(action)
	{
		case MenuAction_End:
		{
			delete menu;
		}
		case MenuAction_Cancel:
		{
			ResetStoreMenuLogic(client);
		}
		case MenuAction_Select:
		{
			ResetStoreMenuLogic(client);
			
			char buffer[24];
			menu.GetItem(choice, buffer, sizeof(buffer));
			if(StrEqual(buffer, "_next"))
			{
				CurrentMenuPage[client] += 7;
				MenuPage(client, CurrentMenuItem[client]);
			}
			else if(StrEqual(buffer, "_previous"))
			{
				CurrentMenuPage[client] -= 7;
				MenuPage(client, CurrentMenuItem[client]);
			}
			else if(StrEqual(buffer, "_exit"))
			{
				
			}
			else if(StrEqual(buffer, "_back"))
			{
				if(UsingChoosenTags[client])
				{
					Store_CherrypickMenu(client);
					return 0;
				}
				
				if(NPCOnly[client] == 1 && RoleNpcReturn[client] != 0)
				{
					int npcBack = RoleNpcReturn[client] - 2;
					RoleNpcReturn[client] = 0;
					NPCOnly[client] = 0;
					LastMenuPage[client] = 0;
					MenuPage(client, npcBack);
					return 0;
				}

				int roleBack;
				if(Store_RoleBackSection(client, CurrentMenuItem[client], roleBack))
				{
					MenuPage(client, roleBack);
					return 0;
				}
				
				static Item item;
				menu.GetItem(0, item.Name, sizeof(item.Name));
				int index = StringToInt(item.Name);
				if(index < 0)
				{
					item.Section = -1;
				}
				else
				{
					StoreItems.GetArray(index, item);
					if(item.Section != -1)
						StoreItems.GetArray(item.Section, item);
				}

				MenuPage(client, item.Section);
			}
			else
			{
				LastMenuPage[client] = CurrentMenuPage[client];
				CurrentMenuPage[client] = 0;
				CurrentMenuItem[client] = StringToInt(buffer);
				switch(CurrentMenuItem[client])
				{
					case -26:
					{
						StarterCashMode[client] = false;
						CurrentMenuItem[client] = -1;
						MenuPage(client, CurrentMenuItem[client]);
					}
					case -27:
					{
						Store_RoleProgress(client, false);
					}
					case -28:
					{
						Store_RoleProgress(client, true);
					}
					case -25:
					{
						SkillTree_OpenMenu(client);
					}
					case -23:
					{
						ReShowSettingsHud(client);
					}
					case -21:
					{
						Menu menu2 = new Menu(Store_MenuPage);
						menu2.SetTitle("%T", "Credits Page", client);
						
						Format(buffer, sizeof(buffer), "%T", "Back", client);
						menu2.AddItem("-1", buffer);
						
						menu2.Display(client, MENU_TIME_FOREVER);
					}
					case -3:
					{
						Menu menu2 = new Menu(Store_MenuPage);
						menu2.SetTitle("%T", "Help Title?", client);

						Format(buffer, sizeof(buffer), "%T", "Gamemode Credits", client); //credits is whatever, put in back.
						menu2.AddItem("-21", buffer);

						if(CvarCustomModels.BoolValue)
						{
							if(IsFileInDownloads("models/sasamin/oneshot/zombie_riot_edit/niko_05.mdl"))
							{
								Format(buffer, sizeof(buffer), "%T", "Custom Models", client);
								menu2.AddItem("-45", buffer);
							}
							else
							{
								CvarCustomModels.BoolValue = false;
							}
						}

						Format(buffer, sizeof(buffer), "%T", "Buff/Debuff List", client);
						menu2.AddItem("-12", buffer);
						
						Format(buffer, sizeof(buffer), "%T", "Gamemode Help?", client);
						menu2.AddItem("-4", buffer);
						
						Format(buffer, sizeof(buffer), "%T", "Command Help?", client);
						menu2.AddItem("-5", buffer);
						
						Format(buffer, sizeof(buffer), "%T", "Difficulty Help?", client);
						menu2.AddItem("-6", buffer);
						
						Format(buffer, sizeof(buffer), "%T", "Level Help?", client);
						menu2.AddItem("-7", buffer);
						
						Format(buffer, sizeof(buffer), "%T", "Special Zombies Help?", client);
						menu2.AddItem("-8", buffer);
						
						Format(buffer, sizeof(buffer), "%T", "Revival Help?", client);
						menu2.AddItem("-9", buffer);
						
						Format(buffer, sizeof(buffer), "%T", "Building Help?", client);
						menu2.AddItem("-10", buffer);
						
						Format(buffer, sizeof(buffer), "%T", "Extra Buttons Help?", client);
						menu2.AddItem("-11", buffer);
						
						menu2.ExitBackButton = true;
						menu2.Display(client, MENU_TIME_FOREVER);
					}
					case -4:
					{
						Menu menu2 = new Menu(Store_MenuPage);
						menu2.SetTitle("%T", "Gamemode Help Explained", client);
						
						Format(buffer, sizeof(buffer), "%T", "Back", client);
						menu2.AddItem("-1", buffer);
						
						menu2.Display(client, MENU_TIME_FOREVER);
					}
					case -12:
					{
						Menu menu2 = new Menu(Store_MenuPage);
						menu2.SetTitle("%T", "Debuff/Buff Explain 1", client);

						
						Format(buffer, sizeof(buffer), "%T", "Show Debuffs", client);
						menu2.AddItem("-53", buffer);
						
						Format(buffer, sizeof(buffer), "%T", "Back", client);
						menu2.AddItem("-1", buffer);
						
						menu2.Display(client, MENU_TIME_FOREVER);
					}
					case -53:
					{
						Menu menu2 = new Menu(Store_MenuPage);
						menu2.SetTitle("%T", "Debuff/Buff Explain 2", client);

						
						Format(buffer, sizeof(buffer), "%T", "Show Buffs", client);
						menu2.AddItem("-12", buffer);
						
						Format(buffer, sizeof(buffer), "%T", "Back", client);
						menu2.AddItem("-1", buffer);
						
						menu2.Display(client, MENU_TIME_FOREVER);
					}
					case -5:
					{
						Menu menu2 = new Menu(Store_MenuPage);
						menu2.SetTitle("%T", "Command Help Explained", client);
						
						Format(buffer, sizeof(buffer), "%T", "Back", client);
						menu2.AddItem("-1", buffer);
						
						menu2.Display(client, MENU_TIME_FOREVER);
					}
					case -6:
					{
						Menu menu2 = new Menu(Store_MenuPage);
						menu2.SetTitle("%T", "Difficulty Help Explained", client);
						
						Format(buffer, sizeof(buffer), "%T", "Back", client);
						menu2.AddItem("-1", buffer);
						
						menu2.Display(client, MENU_TIME_FOREVER);
					}
					case -7:
					{
						Menu menu2 = new Menu(Store_MenuPage);
						menu2.SetTitle("%T", "Level Help Explained", client);
						
						Format(buffer, sizeof(buffer), "%T", "Back", client);
						menu2.AddItem("-1", buffer);
						
						menu2.Display(client, MENU_TIME_FOREVER);
					}
					case -8:
					{
						Menu menu2 = new Menu(Store_MenuPage);
						menu2.SetTitle("%T", "Special Zombies Explained", client);
						
						Format(buffer, sizeof(buffer), "%T", "Back", client);
						menu2.AddItem("-1", buffer);
						
						menu2.Display(client, MENU_TIME_FOREVER);
					}
					case -9:
					{
						Menu menu2 = new Menu(Store_MenuPage);
						menu2.SetTitle("%T", "Revival Zombies Explained", client);
						
						Format(buffer, sizeof(buffer), "%T", "Back", client);
						menu2.AddItem("-1", buffer);
						
						menu2.Display(client, MENU_TIME_FOREVER);
					}
					case -10:
					{
						Menu menu2 = new Menu(Store_MenuPage);
						menu2.SetTitle("%T", "Building Explained", client);
						
						Format(buffer, sizeof(buffer), "%T", "Back", client);
						menu2.AddItem("-1", buffer);
						
						menu2.Display(client, MENU_TIME_FOREVER);
					}
					case -11:
					{
						Menu menu2 = new Menu(Store_MenuPage);
						menu2.SetTitle("%T", "Extra Buttons Explained", client);
						
						Format(buffer, sizeof(buffer), "%T", "Back", client);
						menu2.AddItem("-1", buffer);
						
						menu2.Display(client, MENU_TIME_FOREVER);
					}
					case -13:
					{
						c_WeaponUseAbilitiesHud[client][0] = 0;
						Items_EncyclopediaMenu(client);
					}
					case -100:
					{
						Items_StatusEffectListMenu(client);
					}
					case -14:
					{
						Menu menu2 = new Menu(Store_MenuPage);
						menu2.SetTitle("%T", "Bored or Dead Minigame", client);
						
						Format(buffer, sizeof(buffer), "%T", "Idlemine", client);
						menu2.AddItem("-15", buffer);
						
						Format(buffer, sizeof(buffer), "%T", "Tetris", client);
						menu2.AddItem("-16", buffer);
						
						Format(buffer, sizeof(buffer), "%T", "Snake", client);
						menu2.AddItem("-17", buffer);
						
						Format(buffer, sizeof(buffer), "%T", "Solitaire", client);
						menu2.AddItem("-18", buffer);
						
						Format(buffer, sizeof(buffer), "%T", "Pong", client);
						menu2.AddItem("-19", buffer);
						
						Format(buffer, sizeof(buffer), "%T", "Connect 4", client);
						menu2.AddItem("-20", buffer);
						
						Format(buffer, sizeof(buffer), "%T", "Back", client);
						menu2.AddItem("-1", buffer);
						
						menu2.Display(client, MENU_TIME_FOREVER);
					}
					case -15:
					{
						FakeClientCommand(client, "sm_idlemine");
					}
					case -16:
					{
						FakeClientCommand(client, "sm_tetris");
					}
					case -17:
					{
						FakeClientCommand(client, "sm_snake");
					}
					case -18:
					{
						FakeClientCommand(client, "sm_solitaire");
					}
					case -19:
					{
						FakeClientCommand(client, "sm_pong");
					}
					case -20:
					{
						FakeClientCommand(client, "sm_connect4");
					}
					case -22:
					{
						LoadoutPage(client);
					}
					case -31:
					{
						Menu menu2 = new Menu(Store_MenuPage);
						menu2.SetTitle("%T\n ", "Return To Starter Store Confirm", client);
						
						Format(buffer, sizeof(buffer), "%T", "Yes", client);
						menu2.AddItem("-33", buffer);
						
						Format(buffer, sizeof(buffer), "%T", "No", client);
						menu2.AddItem("-1", buffer);
						
						menu2.Display(client, MENU_TIME_FOREVER);
					}
					case -33:
					{
						Store_RoleReturnToStarter(client);
					}
					case -34:
					{
						Store_TeamCompPage(client, TCOMP_NONE);
					}
					case -35:
					{
						Store_RoleOpenGrigori(client);
					}
					case -43:
					{
						Menu menu2 = new Menu(Store_MenuPage);
						menu2.SetTitle("%T", "Skip Starter Confirm", client);
						
						Format(buffer, sizeof(buffer), "%T", "Back", client);
						menu2.AddItem("-1", buffer);
						Format(buffer, sizeof(buffer), "%T", "Back", client);
						menu2.AddItem("-1", buffer);
						Format(buffer, sizeof(buffer), "%T", "Back", client);
						menu2.AddItem("-1", buffer);
						Format(buffer, sizeof(buffer), "%T", "Skip Starter Button", client);
						menu2.AddItem("-44", buffer);
						Format(buffer, sizeof(buffer), "%T", "Back", client);
						menu2.AddItem("-1", buffer);
						Format(buffer, sizeof(buffer), "%T", "Back", client);
						menu2.AddItem("-1", buffer);
						Format(buffer, sizeof(buffer), "%T", "Back", client);
						menu2.AddItem("-1", buffer);
						
						menu2.Display(client, MENU_TIME_FOREVER);
					}
					case -44:
					{
						XP[client] = LevelToXp(5);
						Level[client] = 0; //Just incase.
						Native_ZR_OnGetXP(client, XP[client], 1);
						GiveXP(client, 0);
						TutorialEndFully(client);
					}
					case -24:
					{
						Rogue_ArtifactMenu(client, 0);
					}
					case -30:
					{
						Store_CherrypickMenu(client);
					}
					case -45:
					{
						Menu menu2 = new Menu(Store_MenuPage);
						menu2.SetTitle("%T", "Custom Models", client);
						
						Format(buffer, sizeof(buffer), "%T", "TF2 Class", client);
						menu2.AddItem("-46", buffer);
						
						Format(buffer, sizeof(buffer), "%T", "Barney", client);
						menu2.AddItem("-47", buffer);

						Format(buffer, sizeof(buffer), "%T", "Niko Oneshot", client);
						menu2.AddItem("-48", buffer);

						Format(buffer, sizeof(buffer), "%T", "Claire Fpe", client);
						menu2.AddItem("-152", buffer);

						Format(buffer, sizeof(buffer), "%T", "Skeleboy", client);
						menu2.AddItem("-49", buffer);

						Format(buffer, sizeof(buffer), "%T", "Kleiner", client);
						menu2.AddItem("-50", buffer);

						Format(buffer, sizeof(buffer), "%T", "Fat HHH", client);
						menu2.AddItem("-151", buffer);

						Format(buffer, sizeof(buffer), "%T", "Back", client);
						menu2.AddItem("-1", buffer);
						
						menu2.Display(client, MENU_TIME_FOREVER);
					}
					case -46:
					{
						OverridePlayerModel(client);
						JoinClassInternal(client, CurrentClass[client]);
						MenuPage(client, -1);
					}
					case -47:
					{
						OverridePlayerModel(client, BARNEY, true);
						JoinClassInternal(client, CurrentClass[client]);
						MenuPage(client, -1);
					}
					case -48:
					{
						OverridePlayerModel(client, NIKO_2, true);
						JoinClassInternal(client, CurrentClass[client]);
						MenuPage(client, -1);
					}
					case -49:
					{
						OverridePlayerModel(client, SKELEBOY, false);
						JoinClassInternal(client, CurrentClass[client]);
						MenuPage(client, -1);
					}
					case -50:
					{
						OverridePlayerModel(client, KLEINER, true);
						JoinClassInternal(client, CurrentClass[client]);
						MenuPage(client, -1);
					}
					case -151:
					{
						OverridePlayerModel(client, HHH_SkeletonOverride, true);
						JoinClassInternal(client, CurrentClass[client]);
						MenuPage(client, -1);
					}
					case -152:
					{
						OverridePlayerModel(client, CLAIRE_FPE, true);
						JoinClassInternal(client, CurrentClass[client]);
						MenuPage(client, -1);
					}
					default:
					{
						int menuType = 1;
						static Item item;
						menu.GetItem(choice, item.Name, sizeof(item.Name));
						int index = StringToInt(item.Name);
						if(index >= 0)
						{
							StoreItems.GetArray(index, item);
							
							if(Store_RoleSellFirst(client, index, item))
							{
								SPrintToChat(client, "%t", "Store Role Sell First");
								MenuPage(client, RoleMenuReturn[client] ? RoleMenuReturn[client] : item.Section);
								return 0;
							}
							
							if(item.Internal_ClickEnhance)
							{
								int index1;
								static Item item1;
								
								bool alive = IsEntityAlive(client, _, true);
								if (!alive)
								{
									// We can't hold any weapon as a teuton, so we search for our last-purchased weapon instead
									Item itemLastBought;
									itemLastBought = LastBoughtWeapon[client];
									if (itemLastBought.Owned[client])
									{
										int length = StoreItems.Length;
										for(int i; i<length; i++)
										{
											StoreItems.GetArray(i, item1);
											if(StrEqual(itemLastBought.Name, item1.Name, false))
											{
												index1 = i;
												break;
											}
										}
									}
								}
								else
								{
									// We're not a teuton! Use our active weapon
									int weapon = GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon");
									if (IsValidEntity(weapon))
									{
										index1 = StoreWeapon[weapon];
										if (index1 > 0)
											StoreItems.GetArray(index, item1);
									}
								}
								
								if(index1 > 0)
								{
									int level = item1.Owned[client]-1;
									if(item1.ParentKit || level < 0)
										level = 0;

									bool CanBePapped = false;
									ItemInfo info2;

									//allow inspecting kit children
									if(item1.ParentKit)
									{
										static Item subItem;
										int length = StoreItems.Length;
										for(int i; i < length; i++)
										{
											StoreItems.GetArray(i, subItem);
											if(subItem.Section == CurrentMenuItem[client] /*this is also just item index?*/)
											{
												if(subItem.GetItemInfo(level, info2))
												{
													CanBePapped = true;
													break;
												}
											}
										}
									}
									else
									{
										if(item1.GetItemInfo(level, info2))
											CanBePapped = true;
									}
									if(CanBePapped)
									{
										menuType = 0; // do nothing at the end, we're menuing here
										Store_PackMenu(client, index1, level + 1, client);
									}
								}
								else
								{
									// Couldn't find a weapon...
									if (alive)
										menuType = 2;
									else
										menuType = 3;
								}
							}
						}
						
						switch (menuType)
						{
							case 1:
							{
								// go through
								MenuPage(client, CurrentMenuItem[client]);
							}
							
							case 2:
							{
								SPrintToChat(client,"%t", "Cant Display Active Enhance");
								MenuPage(client, -1);
							}
							
							case 3:
							{
								SPrintToChat(client,"%t", "Cant Display Last Bought Enhance");
								MenuPage(client, -1);
							}
						}
					}
				}
			}
		}
	}
	return 0;
}

public int Store_MenuItem(Menu menu, MenuAction action, int client, int choice)
{
	//Profiler profiler = new Profiler();
//	profiler.Start();
	int returndo = Store_MenuItemInt(menu, action, client, choice);
//	profiler.Stop();
//	PrintToChatAll("Profiler: %f", profiler.Time);
//	delete profiler;

	return returndo;
}
public int Store_MenuItemInt(Menu menu, MenuAction action, int client, int choice)
{
	switch(action)
	{
		case MenuAction_End:
		{
			delete menu;
		}
		case MenuAction_Cancel:
		{
			ResetStoreMenuLogic(client);

			if(choice == MenuCancel_ExitBack)
			{
				Item item;
				menu.GetItem(0, item.Name, sizeof(item.Name));
				StoreItems.GetArray(StringToInt(item.Name), item);
				MenuPage(client, RoleMenuReturn[client] ? RoleMenuReturn[client] : item.Section);
			}
			/*
			else if(choice != MenuCancel_Disconnected)
			{
				StopSound(client, SNDCHAN_STATIC, "#items/tf_music_upgrade_machine.wav");
			}
			*/
		}
		case MenuAction_Select:
		{
			ResetStoreMenuLogic(client);
			
			if(dieingstate[client] > 0) //They shall not enter the store if they are downed.
			{
				return 0;
			}
			if(f_PreventMovementClient[client] > GetGameTime())
			{
				//dont call anything.
				return 0;
			}
			
			static Item item;
			menu.GetItem(0, item.Name, sizeof(item.Name));
			int index = StringToInt(item.Name);
			StoreItems.GetArray(index, item);
			
			ItemInfo info;
			switch(choice)
			{
				case 0:
				{
					int buyResult = BUY_RESULT_FAILURE;
					
					int level = item.Owned[client] - 1;
					if(item.ParentKit || level < 0)
						level = 0;

					item.GetItemInfo(level, info);
					
					if(info.ScrapCost > 0) //Make scrap cost preffered, dont bother with anything else.
					{
						if((info.ScrapCost > (Scrap[client])) && !CvarInfiniteCash.BoolValue)
						{
							return 0; //HOW THEY DO THIS? FUCK U
						}
						//just spawn it inside them LOL
						float VecOrigin[3];
						GetEntPropVector(client, Prop_Data, "m_vecAbsOrigin", VecOrigin);
						VecOrigin[2] += 45.0;
						
						Stock_SpawnGift(VecOrigin, GIFT_MODEL, 45.0, view_as<ZRGiftRarity>(info.UnboxRarity -1)); //since they are one lower
						
						if(!CvarInfiniteCash.BoolValue)
						{
							Scrap[client] -= info.ScrapCost;
						}
						
						MenuPage(client, index);
						
						return 0;
					}
					
					if (item.Equipped[client])
					{
						int cash = Store_GetPlayerCash(client, false);
						if(info.AmmoBuyMenuOnly && info.AmmoBuyMenuOnly < Ammo_MAX)	// Weapon with A2735mmo, buyable only
						{
							Store_SpendPlayerCash(client, AmmoData[info.AmmoBuyMenuOnly][0]);
							ClientCommand(client, "playgamesound \"mvm/mvm_bought_upgrade.wav\"");
							
							int ammo = GetAmmo(client, info.AmmoBuyMenuOnly) + AmmoData[info.AmmoBuyMenuOnly][1];
							SetAmmo(client, info.AmmoBuyMenuOnly, ammo);
							CurrentAmmo[client][info.AmmoBuyMenuOnly] = ammo;
						}
						else if(info.Ammo && info.Ammo < Ammo_MAX && AmmoData[info.Ammo][0] <= cash)
						{
							Store_SpendPlayerCash(client, AmmoData[info.Ammo][0]);
							ClientCommand(client, "playgamesound \"mvm/mvm_bought_upgrade.wav\"");
							
							int ammo = GetAmmo(client, info.Ammo) + AmmoData[info.Ammo][1];
							SetAmmo(client, info.Ammo, ammo);
							CurrentAmmo[client][info.Ammo] = ammo;
						}
						
					}
					else if (!item.Owned[client])
					{
						if (NextAutoBuy[client] == index)
						{
							SPrintToChat(client, "%t", "Auto Purchase Deselected");
							NextAutoBuy[client] = 0;
						}
						else if ((buyResult = Store_TryToBuyItem(client, index, false)) == BUY_RESULT_CANT_AFFORD)
						{
							// Couldn't afford, queue instead
							if (NextAutoBuy[client] == 0)
								SPrintToChat(client, "%t", "Auto Purchase Selected");
							else
								SPrintToChat(client, "%t", "Auto Purchase Replaced");
							
							NextAutoBuy[client] = index;
						}
					}
					else
					{
						Store_EquipSlotCheck(client, item);
						
						item.Equipped[client] = true;
						StoreItems.SetArray(index, item);
						
						bool kit = item.ParentKit;
						if (kit)
							Store_EquipAllItemsFromKit(client, item, index);
						
						if(!TeutonType[client] && !i_ClientHasCustomGearEquipped[client])
						{
						//	Store_GiveItem(client, index, item.Equipped[client]);
						//	if(TF2_GetClassnameSlot(info.Classname) == TFWeaponSlot_Melee)
						//		Store_RemoveNullWeapons(client);
							
							CheckMultiSlots(client);
							Manual_Impulse_101(client, GetClientHealth(client));
							Store_ApplyAttribs(client);
							Store_GiveAll(client, GetClientHealth(client), _, !kit);
						}
					}

					if(buyResult == BUY_RESULT_SUCCESS && Store_RoleStarterFlow(client))
					{
						Store_RoleAfterBuy(client);
						return 0;
					}
				}
				case 1:	 // Ammo x10
				{
					if(item.Owned[client])
					{
						int cash = Store_GetPlayerCash(client, false);
						int level = item.Owned[client] - 1;
						if(item.ParentKit || level < 0)
							level = 0;
						
						item.GetItemInfo(level, info);
						if(info.AmmoBuyMenuOnly && info.AmmoBuyMenuOnly < Ammo_MAX)	// Weapon with A2735mmo, buyable only
						{
							int cost = AmmoData[info.AmmoBuyMenuOnly][0] * 10;
							if(cost <= cash)
							{
								Store_SpendPlayerCash(client, cost);
								ClientCommand(client, "playgamesound \"mvm/mvm_bought_upgrade.wav\"");
								int ammo = GetAmmo(client, info.AmmoBuyMenuOnly) + AmmoData[info.AmmoBuyMenuOnly][1]*10;
								SetAmmo(client, info.AmmoBuyMenuOnly, ammo);
								CurrentAmmo[client][info.AmmoBuyMenuOnly] = ammo;
							}
						}
						else if(info.Ammo && info.Ammo < Ammo_MAX)
						{
							int cost = AmmoData[info.Ammo][0] * 10;
							if(cost <= cash)
							{
								Store_SpendPlayerCash(client, cost);
								ClientCommand(client, "playgamesound \"mvm/mvm_bought_upgrade.wav\"");
								int ammo = GetAmmo(client, info.Ammo) + AmmoData[info.Ammo][1]*10;
								SetAmmo(client, info.Ammo, ammo);
								CurrentAmmo[client][info.Ammo] = ammo;
							}
						}
					}
				}
				case 2:	// Unequip
				{
					TryAndSellOrUnequipItem(index, item, client, true, true);
				}
				case 3:	// Sell
				{
					if(f_ConfirmSellDo[client] > GetGameTime())
						TryAndSellOrUnequipItem(index, item, client, false, true);
					else
					{
						SPrintToChat(client, "%T", "Press again to confirm selling.", client);
						f_ConfirmSellDo[client] = GetGameTime() + 2.0;
					}
				}
				case 4:	
				{

					item.GetItemInfo(0, info);
					int level = item.Owned[client];
					bool OwnedBefore = item.Owned[client] != 0;
					if(level < 1 || NPCOnly[client] == 2 || NPCOnly[client] == 3)
						level = 1;

					if(PapModeDo == PAP_MODE_BUILDING_ONLY)
						OwnedBefore = false;
					/*
					if(!Store_CanPapItem(client, index))
						OwnedBefore = false;
					*/

					//can be papped ? See if yes
					ItemInfo info2;
					

					//allow inspecting kit children
					if(item.ParentKit)
					{
						static Item subItem;
						int length = StoreItems.Length;
						for(int i; i < length; i++)
						{
							StoreItems.GetArray(i, subItem);
							if(subItem.Section == index)
							{
								if(subItem.GetItemInfo(level, info2))
								{
									if(OwnedBefore)
										Store_PackMenu(client, i, level, client, false);
									else
										Store_PackMenu(client, i, level, client, true);

									return 0;
								}
							}
						}
					}
					else if(item.GetItemInfo(level, info2))
					{
						if(OwnedBefore)
							Store_PackMenu(client, index, level, client, false);
						else
							Store_PackMenu(client, index, level, client, true);

						return 0;
					}
				}
				case 5:
				{
					item.GetItemInfo(0, info);

					char buffer[256], buffers[6][256];

					if(item.Tags[0])
					{
						int tags = ExplodeString(item.Tags, ";", buffers, sizeof(buffers), sizeof(buffers[]));
						if(tags)
						{
							TranslateItemName(client, buffers[0], _, buffer, sizeof(buffer));

							for(int i = 1; i < tags; i++)
							{
								TranslateItemName(client, buffers[i], _, buffers[0], sizeof(buffer));
								Format(buffer, sizeof(buffer), "%s, %s", buffer, buffers[0]);
							}

							PrintToChat(client, "%t", "Tags List", buffer);
						}
					}

					if(info.WeaponFaction1)
					{
						TranslateItemName(client, ItemFaction[info.WeaponFaction1], _, buffer, sizeof(buffer));
						if(info.WeaponFaction2)
						{
							TranslateItemName(client, ItemFaction[info.WeaponFaction2], _, buffers[0], sizeof(buffer));
							Format(buffer, sizeof(buffer), "%s, %s", buffer, buffers[0]);
						}

						PrintToChat(client, "%t", "Faction List", buffer);
					}

					if(info.ExtraDesc[0])
					{
						TranslateItemName(client, info.ExtraDesc, info.Rogue_Desc, buffer, sizeof(buffer));
						PrintToChat(client, buffer);
						char buffer2[256];
						TranslateItemName(client, info.ExtraDesc_1, info.Rogue_Desc, buffer2, sizeof(buffer2));
						PrintToChat(client, buffer2);
					}

					if(item.Author[0])
					{
						CPrintToChat(client, "%t", "Created By", item.Author);
					}

					Blacksmith_ExtraDesc(client, index);
					GemCrafter_ExtraDesc(client, index);
				}
			}
			MenuPage(client, index);
		}
	}
	return 0;
}

int Store_TryToBuyItem(int client, int index, bool autoLoadout)
{
	// Gotta dupe item and info in the menu. sorry.
	Item item;
	StoreItems.GetArray(index, item);
	
	if (item.Owned[client])
		return BUY_RESULT_ALREADY_HAS_ITEM;

	if(item.GregOnlySell && !item.NPCSeller) //cannot autobuy hidden items.
		return BUY_RESULT_FAILURE;
	
	if(!Store_RoleCanBuy(client, index, item))
		return BUY_RESULT_FAILURE;
	
	int cash = Store_GetPlayerCash(client, false);
	
	ItemInfo info;
	int level = item.Owned[client] - 1;
	if(item.ParentKit || level < 0)
		level = 0;
	
	item.GetItemInfo(level, info);

	if(item.ParentKit)	// Weapon Kit
	{
		if(!item.Owned[client])	// Buy All Items
		{
			int base = info.Cost;
			ItemCost(client, item, info.Cost);
			if(info.Cost > cash)
				return BUY_RESULT_CANT_AFFORD;
			
			Store_SpendPlayerCash(client, info.Cost);
			Store_BuyClientItem(client, index, item, info);
			item.BuyPrice[client] = info.Cost;
			item.RogueBoughtRecently[client] += 1;
			item.Sell[client] = ItemSell(base, info.Cost);
			if(item.GregOnlySell == 2)
			{
				item.BuyPrice[client] = 0;
				item.Sell[client] = 0;
			}
			item.BuyWave[client] = Waves_GetRoundScale();
			item.Equipped[client] = false;

			if(item.GregOnlySell == 2)
			{
				item.Sell[client] = 0;
			}
			if(!item.BoughtBefore[client])
			{
				item.BoughtBefore[client] = true;
			//	StoreBalanceLog.Rewind();
			//	StoreBalanceLog.SetNum(item.Name, StoreBalanceLog.GetNum(item.Name) + 1);
				
				ClientCommand(client, "playgamesound \"mvm/mvm_bought_upgrade.wav\"");
			}
		}
		
		if(item.Owned[client] && !item.Equipped[client])	// Equip All Items
		{
			Store_EquipSlotCheck(client, item);

			item.Equipped[client] = true;
			item.AutoBought[client] = autoLoadout;
			StoreItems.SetArray(index, item);
			
			Store_EquipAllItemsFromKit(client, item, index);
			
			if(!TeutonType[client] && !i_ClientHasCustomGearEquipped[client])
			{	
				Store_ApplyAttribs(client);								
				Store_GiveAll(client, GetClientHealth(client), _, false);
			}
		}
	}
	else if(info.Classname[0])	// Weapon
	{
		if(!item.Owned[client])	// Buy Weapon
		{
			int base = info.Cost;
			ItemCost(client, item, info.Cost);
			if(info.Cost > cash)
				return BUY_RESULT_CANT_AFFORD;
			
			Store_SpendPlayerCash(client, info.Cost);
			Store_BuyClientItem(client, index, item, info);
			item.BuyPrice[client] = info.Cost;
			item.RogueBoughtRecently[client] += 1;
			item.Sell[client] = ItemSell(base, info.Cost);
			item.BuyWave[client] = Waves_GetRoundScale();
			if(item.GregOnlySell == 2)
			{
				item.Sell[client] = 0;
			}
			if(info.NoRefundWanted)
			{
				item.BuyWave[client] = -1;
				item.Sell[client] = item.Sell[client] / 2;
			}
			item.Equipped[client] = false;

			if(!item.BoughtBefore[client])
			{
				item.BoughtBefore[client] = true;
			//	StoreBalanceLog.Rewind();
			//	StoreBalanceLog.SetNum(item.Name, StoreBalanceLog.GetNum(item.Name) + 1);
			}
			
			if (!autoLoadout && !RoleAutoEquipBuy && AutoLoadouts_IsClientUsing(client))
				AutoLoadouts_RemoveEnhancementsFromClientList(client);
			
			ClientCommand(client, "playgamesound \"mvm/mvm_bought_upgrade.wav\"");
			
			LastBoughtWeapon[client] = item;
		}
		
		if(item.Owned[client] && !item.Equipped[client])	// Equip Weapon
		{
			Store_EquipSlotCheck(client, item);

			item.Equipped[client] = true;
			item.AutoBought[client] = autoLoadout;
			
			StoreItems.SetArray(index, item);
			
			if(!TeutonType[client] && !i_ClientHasCustomGearEquipped[client])
			{
				Store_GiveItem(client, index, item.Equipped[client]);
				if(TF2_GetClassnameSlot(info.Classname) == TFWeaponSlot_Melee)
					Store_RemoveNullWeapons(client);
				
				CheckInvalidSlots(client);
				CheckMultiSlots(client);
				Manual_Impulse_101(client, GetClientHealth(client));
			}
		}
	}
	else if(!item.Owned[client])	// Buy Perk
	{
		int base = info.Cost;
		ItemCost(client, item, info.Cost);
		if(info.Cost > cash)
			return BUY_RESULT_CANT_AFFORD;
		
		Store_SpendPlayerCash(client, info.Cost);
		Store_BuyClientItem(client, index, item, info);
		item.BuyPrice[client] = info.Cost;
		item.RogueBoughtRecently[client] += 1;
		item.Sell[client] = ItemSell(base, info.Cost);
		item.BuyWave[client] = Waves_GetRoundScale();
		if(item.GregOnlySell == 2)
		{
			item.Sell[client] = 0;
		}
		else if(info.NoRefundWanted)
		{
			item.BuyWave[client] = -1;
			item.Sell[client] = item.Sell[client] / 2;
		}
		if(!item.BoughtBefore[client])
		{
			item.BoughtBefore[client] = true;
		//	StoreBalanceLog.Rewind();
		//	StoreBalanceLog.SetNum(item.Name, StoreBalanceLog.GetNum(item.Name) + 1);
		}
		
		item.AutoBought[client] = autoLoadout;
		
		StoreItems.SetArray(index, item);
		
		ClientCommand(client, "playgamesound \"mvm/mvm_bought_upgrade.wav\"");

		Store_ApplyAttribs(client);
		Store_GiveAll(client, GetClientHealth(client));
	}
	
	return BUY_RESULT_SUCCESS;
}

//anymore then 20 slots iss overkill.
#define MAX_LOADOUT_SLOTS 20
static void LoadoutPage(int client, bool last = false)
{
	
	Menu menu = new Menu(Store_LoadoutPage);
	
	char buffer[64];
	
	if(AutoLoadouts_IsEnabled())
	{
		Format(buffer, sizeof(buffer), "[%T]", "Autoloadout Page", client);
		menu.AddItem("-123", buffer, ITEMDRAW_DEFAULT);
	}
	else
	{
		Format(buffer, sizeof(buffer), "[%T]", "Autoloadout Disable", client);
		menu.AddItem("-0", buffer, ITEMDRAW_DISABLED);
	}
	int length;
	if(Loadouts[client])
	{
		length = Loadouts[client].Length;
		for(int i; i < length; i++)
		{
			Loadouts[client].GetString(i, buffer, sizeof(buffer));
			menu.AddItem(buffer, buffer);
		}
	}
	
	if(!length)
	{
		Format(buffer, sizeof(buffer), "%T", "None", client);
		menu.AddItem("", buffer, ITEMDRAW_DISABLED);
	}

	int slots = MAX_LOADOUT_SLOTS;
	if(slots > length)
	{
		menu.SetTitle("%T\n%T\n \n%T", "TF2: Zombie Riot", client, "Loadouts", client, "Save New", client);
	}
	else
	{
		menu.SetTitle("%T\n%T\n \n ", "TF2: Zombie Riot", client, "Loadouts", client);
	}
	
	menu.ExitBackButton = true;
	if(menu.DisplayAt(client, last ? (length / 7 * 7) : 0, MENU_TIME_FOREVER) && (MAX_LOADOUT_SLOTS) > length)
		InLoadoutMenu[client] = true;
}

public int Store_LoadoutPage(Menu menu, MenuAction action, int client, int choice)
{
	switch(action)
	{
		case MenuAction_End:
		{
			delete menu;
		}
		case MenuAction_Cancel:
		{
			InLoadoutMenu[client] = false;
			
			if(choice == MenuCancel_ExitBack)
				MenuPage(client, -1);
		}
		case MenuAction_Select:
		{
			InLoadoutMenu[client] = false;
			
			char buffer[32];
			menu.GetItem(choice, buffer, sizeof(buffer));
			int id = StringToInt(buffer);
			switch(id)
			{
				case -123:
				{
					AutoLoadouts_DisplayLoadouts(client);
					return 0;
				}
			}
			LoadoutItem(client, buffer);
		}
	}
	return 0;
}

static void LoadoutItem(int client, const char[] name)
{
	Menu menu = new Menu(Store_LoadoutItem);
	menu.SetTitle("%T\n%T\n \n%s", "TF2: Zombie Riot", client, "Loadouts", client, name);
	
	char buffer[64];
	
	//We will check for favorites the lazy way.
	
	Format(buffer, sizeof(buffer), "%T", "All Items", client);
	menu.AddItem(name, buffer);
	
	Format(buffer, sizeof(buffer), "%T", "Free Only", client);
	menu.AddItem(name, buffer);
	
	if(!StrContains(name, "[♥]"))
	{
		Format(buffer, sizeof(buffer), "%T", "Un Favorite", client);
		menu.AddItem(name, buffer);
	}
	else
	{
		Format(buffer, sizeof(buffer), "%T", "Favorite", client);
		menu.AddItem(name, buffer);
	}

	
	menu.AddItem(name, buffer, ITEMDRAW_SPACER);
	
	Format(buffer, sizeof(buffer), "%T", "Delete Loadout", client);
	menu.AddItem(name, buffer);
	
	menu.ExitBackButton = true;
	menu.Display(client, MENU_TIME_FOREVER);
}

public int Store_LoadoutItem(Menu menu, MenuAction action, int client, int choice)
{
	switch(action)
	{
		case MenuAction_End:
		{
			delete menu;
		}
		case MenuAction_Cancel:
		{
			if(choice == MenuCancel_ExitBack)
				LoadoutPage(client);
		}
		case MenuAction_Select:
		{
			char buffer[32];
			menu.GetItem(choice, buffer, sizeof(buffer));
			switch(choice)
			{
				case 0, 1:
				{
					
					
					Menu menu2 = new Menu(Store_MenuPage);
					menu2.SetTitle("%T", "Getting Your Items", client);
					
					menu2.AddItem(NULL_STRING, NULL_STRING, ITEMDRAW_SPACER);
					
					menu2.Display(client, 10);
					
					Database_LoadLoadout(client, buffer, choice == 1);
				}
				case 2:
				{
					char buffer2[256];
					if(!StrContains(buffer, "[♥]"))
					{
						//Remove favorite
						Format(buffer2, sizeof(buffer2), "%s", buffer[5]);
						int index = Loadouts[client].FindString(buffer);
						if(index != -1)
						{
							Database_EditName(client, buffer, buffer2);
							Loadouts[client].SetString(index, buffer2, sizeof(buffer2));
						}
						LoadoutPage(client);
					}
					else
					{
						//Add favorite
						Format(buffer2, sizeof(buffer2), "[♥]%s", buffer);
						int index = Loadouts[client].FindString(buffer);
						if(index != -1)
						{
							Database_EditName(client, buffer, buffer2);
							Loadouts[client].SetString(index, buffer2, sizeof(buffer2));
						}
						LoadoutPage(client);
					}
				}
				case 4:
				{
					int index = Loadouts[client].FindString(buffer);
					if(index != -1)
					{
						Loadouts[client].Erase(index);
						Database_DeleteLoadout(client, buffer);
					}
					
					LoadoutPage(client);
				}
			}
		}
	}
	return 0;
}

public bool Store_SayCommand(int client)
{

	if(!InLoadoutMenu[client])
		return false;
	
	char buffer[64];
	GetCmdArgString(buffer, sizeof(buffer));
	ReplaceString(buffer, sizeof(buffer), "\"", "");
	
	if(!StrContains(buffer, "[♥]"))
	{
		PrintToChat(client, "%T", "Invalid Name", client);
		return true;
	}
	int length = 33;
	if(Database_Escape(buffer, sizeof(buffer), length) && length < 31)
	{

		Database_SaveLoadout(client, buffer);
		
		if(!Loadouts[client])
			Loadouts[client] = new ArrayList(ByteCountToCells(32));
		
		Loadouts[client].PushString(buffer);
		LoadoutPage(client, true);
	}
	else
	{
		PrintToChat(client, "%T", "Invalid Name", client);
	}
	return true;
}

static void Store_CherrypickMenu(int client, int item = 0)
{
	UsingChoosenTags[client] = false;

	if(!ChoosenTags[client])
		ChoosenTags[client] = new ArrayList(ByteCountToCells(32));
	
	
	
	Menu menu = new Menu(Store_CherrypickMenuH);
	menu.SetTitle("%T\n%T\n \n", "TF2: Zombie Riot", client, "Cherrypick Weapon", client);
	
	char trans[32], buffer[256];

	Format(trans, sizeof(trans), "%T", "Search With Tags", client);
	menu.AddItem(buffer, trans, ChoosenTags[client].Length ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);

	Format(trans, sizeof(trans), "%T", "Clear Whitelist", client);
	menu.AddItem(buffer, trans, ChoosenTags[client].Length ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
	
	int length = StoreTags.Length;
	for(int i; i < length; i++)
	{
		StoreTags.GetString(i, buffer, sizeof(buffer));
		TranslateItemName(client, buffer, _, buffer, sizeof(buffer));
		Format(trans, sizeof(trans), "[%s] %s", ChoosenTags[client].FindString(buffer) == -1 ? " " : "X", buffer);
		menu.AddItem(buffer, trans);
	}
	
	menu.ExitBackButton = true;
	menu.DisplayAt(client, item / 7 * 7, MENU_TIME_FOREVER);
}

public int Store_CherrypickMenuH(Menu menu, MenuAction action, int client, int choice)
{
	switch(action)
	{
		case MenuAction_End:
		{
			delete menu;
		}
		case MenuAction_Cancel:
		{
			if(choice == MenuCancel_ExitBack)
				MenuPage(client, -1);
		}
		case MenuAction_Select:
		{
			switch(choice)
			{
				case 0:
				{
					UsingChoosenTags[client] = true;
					MenuPage(client, -1);
				}
				case 1:
				{
					delete ChoosenTags[client];
					Store_CherrypickMenu(client, choice);
				}
				default:
				{
					char buffer[32];
					menu.GetItem(choice, buffer, sizeof(buffer));
					int pos = ChoosenTags[client].FindString(buffer);
					if(pos == -1)
					{
						ChoosenTags[client].PushString(buffer);
					}
					else
					{
						ChoosenTags[client].Erase(pos);
					}

					Store_CherrypickMenu(client, choice);
				}
			}
		}
	}
	return 0;
}

void Store_ApplyAttribs(int client)
{
	if(TeutonType[client] || !StoreItems)
		return;

	//Each time we delete ALL attributes, we increase this amount by one.
	ClientAttribResetCount[client]++;
	Attributes_RemoveAll(client);
	
	TFClassType ClassForStats = WeaponClass[client];
	
	StringMap map = new StringMap();

	int Extra_Juggernog_Hp = 0;
	if(i_CurrentEquippedPerk[client] & PERK_OBSIDIAN)
	{
		Extra_Juggernog_Hp = 100;
	}

	if(i_HealthBeforeSuit[client] == 0)
	{
		float HealthDoLogic = RemoveExtraHealth(ClassForStats, 0.1);
		map.SetValue("125", HealthDoLogic);
		map.SetValue("26", (200.0 + Extra_Juggernog_Hp));		// Health
	}
	else
	{
		map.SetValue("125", RemoveExtraHealth(ClassForStats, 1.0));		// Health
	}

	map.SetValue("201", f_DelayAttackspeedPreivous[client]);
	map.SetValue("343", 1.0); //sentry attackspeed fix
	map.SetValue("526", 1.0);//
	map.SetValue("527", 1.0);// no tf2 afterburn
	map.SetValue("4049", 1.0);// Elemental Res
	map.SetValue("68", ClassForStats == TFClass_Scout ? -1.0 : 0.0);
	map.SetValue("405", 1.0);// max mana
	
	if(PapModeDo == PAP_MODE_BUILDING_ONLY)
	{
		map.SetValue("4056", 0.05);	// Out of battle regen
		map.SetValue("4061", 0.02);
	}

	map.SetValue("442", 1.0);	// Move Speed
	map.SetValue("49", 1);	// no doublejumps
	if(i_CurrentEquippedPerk[client] & PERK_SYMBIOSOS_SHOT) //living armor
	{
		map.SetValue("4058", 1.0);	// regen armor
	}

	if(b_IsAloneOnServer)
		map.SetValue("412", 0.75);	//if alone, gain 25% resistance

	map.SetValue("740", 0.0);	// No Healing from mediguns, allow healing from pickups
	map.SetValue("314", -2.0);	//Medigun uber duration, it has to be a body attribute
	map.SetValue("8", 2.0);	//give 50% more healing at the start.
	if(f_PreventMovementClient[client] > GetGameTime())
	{
		map.SetValue("819", 1.0);
		map.SetValue("820", 1.0);
		map.SetValue("821", 1.0);
		map.SetValue("107", 0.001);
		map.SetValue("698", 1.0);
		//try prevent.
	}
	else
	{
		
		float MovementSpeed = PapModeDo == PAP_MODE_BUILDING_ONLY ? 360.0 : 330.0;
		
		if(VIPBuilding_Active())
		{
			MovementSpeed = 419.0;
			map.SetValue("443", 1.25);
		}
	
		if(i_CurrentEquippedPerk[client] & PERK_MARATHON)
		{
			MovementSpeed += 20.0;
		}

		map.SetValue("107", RemoveExtraSpeed(ClassForStats, MovementSpeed));		// Move Speed
	}

	float KnockbackResistance;
	KnockbackResistance = float(CurrentCash) * 150000.0; //at wave 40, this will equal to 60* dmg

	if(KnockbackResistance > 1.0)
	{
		KnockbackResistance = 0.4;
	}
	else
	{
		KnockbackResistance -= 1.0;
		KnockbackResistance *= -1.0;
	}

	if(KnockbackResistance <= 0.40)
	{
		KnockbackResistance = 0.40;
	}
	if(KnockbackResistance > 1.0)
	{
		KnockbackResistance = 1.0;
	}

	map.SetValue("252", KnockbackResistance);
	map.SetValue("4039", 1.0);
//	Attrib_BlessingBuff
	if(Items_HasNamedItem(client, "Alaxios's Godly assistance"))
	{
		b_AlaxiosBuffItem[client] = true;
	}
	else
	{
		b_AlaxiosBuffItem[client] = false;
	}
	
	if(i_CurrentEquippedPerk[client] & PERK_HASTY_HOPS)
	{
		map.SetValue("178", 0.65); //Faster Weapon Switch
	}
	if(i_CurrentEquippedPerk[client] & PERK_HASTY_HOPS_X)
	{
		map.SetValue("178", (1.0 / 1.65)); //Faster Weapon Switch
	}

	float BuildingDmgSet = 2.0;
	if(i_CurrentEquippedPerk[client] & PERK_MORNING_COFFEE_X)
	{
		BuildingDmgSet *= 1.35;
	}
	if(i_CurrentEquippedPerk[client] & PERK_MORNING_COFFEE) //increase sentry damage! Not attack rate, could end ugly.
	{
		BuildingDmgSet *= 1.17;
	}

	map.SetValue("287", BuildingDmgSet);
	
	map.SetValue("95", 1.0);

	float value;
	char buffer1[12];
	if(i_ClientHasCustomGearEquipped[client] != CUSTOMGEAR_QUANTUM_SUIT)
	{
		static ItemInfo info;
		char buffer2[32];

		static Item item;
		int length = StoreItems.Length;
		for(int i; i < length; i++)
		{
			StoreItems.GetArray(i, item);
			if(item.Owned[client] && item.Equipped[client] && !item.ParentKit)
			{
				item.GetItemInfo(item.Owned[client]-1, info);
				if(!info.Classname[0])
				{	
					if((info.Index<0 || info.Index>2) && info.Index<6)
					{
						for(int a; a<info.Attribs; a++)
						{
							IntToString(info.Attrib[a], buffer1, sizeof(buffer1));
							if(!map.GetValue(buffer1, value))
							{
								map.SetValue(buffer1, info.Value[a]);
							}
							else if(info.Attrib[a] < 0 || info.Attrib[a]==26 || (Attribute_IntAttribute(info.Attrib[a]) || (TF2Econ_GetAttributeDefinitionString(info.Attrib[a], "description_format", buffer2, sizeof(buffer2)) && StrContains(buffer2, "additive")!=-1)))
							{
								map.SetValue(buffer1, value + info.Value[a]);
							}
							else
							{
								map.SetValue(buffer1, value * info.Value[a]);
							}
						}
					}

					if((info.Index2<0 || info.Index2>2) && info.Index2<6)
					{
						for(int a; a<info.Attribs2; a++)
						{
							IntToString(info.Attrib2[a], buffer1, sizeof(buffer1));
							if(!map.GetValue(buffer1, value))
							{
								map.SetValue(buffer1, info.Value2[a]);
							}
							else if(info.Attrib2[a] < 0 || info.Attrib2[a]==26 || (Attribute_IntAttribute(info.Attrib2[a]) || (TF2Econ_GetAttributeDefinitionString(info.Attrib2[a], "description_format", info.Classname, sizeof(info.Classname)) && StrContains(info.Classname, "additive")!=-1)))
							{
								map.SetValue(buffer1, value + info.Value2[a]);
							}
							else
							{
								map.SetValue(buffer1, value * info.Value2[a]);
							}
						}
					}

					if(info.FuncOnDeploy != INVALID_FUNCTION)
					{
						Call_StartFunction(null, info.FuncOnDeploy);
						Call_PushCell(client);
						Call_PushCell(-1);
						Call_PushCell(-1);
						Call_Finish();
					}
				}
			}
		}
	}
	
	Armor_Level[client] = 0;
	Grigori_Blessing[client] = 0;
	i_HeadshotAffinity[client] = 0;
	i_SoftShoes[client] = 0;

	SkillTree_ApplyAttribs(client, map);
	Rogue_ApplyAttribs(client, map);
	Waves_ApplyAttribs(client, map);
	FullMoonDoubleHp(client, map);

	StringMapSnapshot snapshot = map.Snapshot();
//	entity = client;
	int length = snapshot.Length;
	int attribs = 0;
//	int ClientsideAttribs = 0;
	for(int i; i < length; i++)
	{

		snapshot.GetKey(i, buffer1, sizeof(buffer1));
		if(map.GetValue(buffer1, value))
		{
			int index = StringToInt(buffer1);
			switch(index)
			{
				case 701:
				{
					Armor_Level[client] = RoundToNearest(value);
					continue;
				}
				case 777:
				{
					Grigori_Blessing[client] = RoundToNearest(value);
					continue;
				}
				case 785:
				{
					i_HeadshotAffinity[client] = RoundToNearest(value);
					continue;
				}
				case 527:
				{
					i_SoftShoes[client] = RoundToNearest(value);
					continue;
				}
			}

			if(Attributes_Set(client, index, value))
				attribs++;

		}
	}
	if(dieingstate[client] > 0)
	{
		ForcePlayerCrouch(client, true);
		if(Rogue_Rift_VialityThing())
			Attributes_SetMulti(client, 442, 0.85);
		else
			Attributes_SetMulti(client, 442, 0.65);
	}
	
	Mana_Regen_Level[client] = Attributes_GetOnPlayer(client, 405);
	
	delete snapshot;
	delete map;
	StatusEffect_StoreRefresh(client);
	TF2_AddCondition(client, TFCond_Dazed, 0.001);

	EnableSilvesterCosmetic(client);
	EnableMagiaCosmetic(client);
	Building_Check_ValidSupportcount(client);
	//give all revelant things back
	//Get the previous count to get back all their stats.
	int clientid = GetSteamAccountID(client);
	WeaponSpawn_Reapply(client, client, clientid);
	StatusEffect_ApplySpeedPlayer(client);
}

void Store_GiveAll(int client, int health, bool removeWeapons = false, bool switchToPreviousWeapon = true)
{
//	Profiler profiler = new Profiler();
//	profiler.Start();		
	Store_GiveAllInternal(client, health, removeWeapons, switchToPreviousWeapon);		
//	profiler.Stop();	
//	PrintToChatAll("Profiler testing: %f", profiler.Time);
//	delete profiler;
}

void Store_GiveAllInternal(int client, int health, bool removeWeapons = false, bool switchToPreviousWeapon = true)
{
	TF2_RemoveCondition(client, TFCond_Taunting);
	PreMedigunCheckAntiCrash(client);
	if(!StoreItems)
	{
		return; //STOP. BAD!
	}
	if(!IsPlayerAlive(client))
	{
		return; //STOP. BAD!
	}
	Clip_SaveAllWeaponsClipSizes(client);
	TF2_SetPlayerClass_ZR(client, CurrentClass[client], false, false);

	int entity = GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon");
	if(entity != -1 && GetEntProp(entity, Prop_Send, "m_iItemDefinitionIndex") == 28)
	{
		// Holding a building, prevent breakage
		return;
	}

	if(removeWeapons)
	{
		TF2_RegeneratePlayer(client);
		Manual_Impulse_101(client, health);
		return;
	}

	if(TeutonType[client] != TEUTON_NONE)
	{
		TF2_RegeneratePlayer(client);
		return;
	}
	else if(StoreItems)
	{
		Store_RemoveSpecificItem(client, "Teutonic Longsword", false);
		Store_RemoveSpecificItem(client, "Teutonic Longsword Shadow", false);
	}
	//OverridePlayerModel(client);
	//stickies can stay, we delete any non spike stickies.
	for( int i = 1; i <= MAXENTITIES; i++ ) 
	{
		if(IsValidEntity(i))
		{
			static char classname[36];
			GetEntityClassname(i, classname, sizeof(classname));
			if(StrEqual(classname, "tf_projectile_pipe_remote"))
			{
				if(!IsEntitySpike(i))
				{
					if(GetEntPropEnt(i, Prop_Send, "m_hThrower") == client)
					{
						DoGrenadeExplodeLogic(i);
						RemoveEntity(i);
					}
				}
			}
		}
	}
	
	//There is no easy way to preserve uber through with multiple mediguns
	//solution: save via index
	ClientSaveRageMeterStatus(client);
	ClientSaveUber(client);

	int previousActiveWeaponStoreIndex = Store_GetActiveWeaponStoreIndex(client);
	int previousLastWeaponStoreIndex = Store_GetLastWeaponStoreIndex(client);

	if(!i_ClientHasCustomGearEquipped[client])
	{
		TF2_RemoveAllWeapons(client);
	}	
	/*
	i_StickyAccessoryLogicItem[client] = EntIndexToEntRef(SpawnWeapon_Special(client, "tf_weapon_pda_engineer_destroy", 26, 100, 5, "671 ; 1"));
	*/
	int ViewmodelPlayerModel = EntRefToEntIndex(i_Viewmodel_PlayerModel[client]);
	if(IsValidEntity(ViewmodelPlayerModel))
	{
		Attributes_Set(ViewmodelPlayerModel, 221, -99.0);
		Attributes_Set(ViewmodelPlayerModel, 160, 1.0);
		Attributes_Set(ViewmodelPlayerModel, 35, 0.0);
		Attributes_Set(ViewmodelPlayerModel, 816, 1.0);
		Attributes_Set(ViewmodelPlayerModel, 671, 1.0);
		Attributes_Set(ViewmodelPlayerModel, 34, 999.0);
		TF2Attrib_SetByDefIndex(ViewmodelPlayerModel, 319, BANNER_DURATION_FIX_FLOAT);
		//do not save this.
		i_StickyAccessoryLogicItem[client] = EntIndexToEntRef(ViewmodelPlayerModel);
	}
	
	//RESET ALL CUSTOM VALUES! I DONT WANT TO KEEP USING ATTRIBS.
	SetAbilitySlotCount(client, 0);
	
	b_FaceStabber[client] = false;
	b_IsCannibal[client] = false;
	b_HasGlassBuilder[client] = false;
	b_LeftForDead[client] = false;
	b_StickyExtraGrenades[client] = false;
//	b_HasMechanic[client] = false;
	b_AggreviatedSilence[client] = false;
	b_ProximityAmmo[client] = false;
	b_ExpertTrapper[client] = false;
	b_RaptureZombie[client] = false;
	b_ArmorVisualiser[client] = false;
	b_CanSeeBuildingValues_Force[client] = false;
	b_Reinforce[client] = false;
	i_MaxSupportBuildingsLimit[client] = 0;
	b_PlayerWasAirbornKnockbackReduction[client] = 0;
	BannerOnEntityCreated(client);
	FullmoonEarlyReset(client);

	if(!i_ClientHasCustomGearEquipped[client])
	{
		int count;
		bool found = false;
		bool use = true;

		int length = StoreItems.Length;
		for(int i; i < length; i++)
		{
			static ItemInfo info;
			static Item item;
			StoreItems.GetArray(i, item);
			if(item.Owned[client] && item.Equipped[client] && !item.ParentKit)
			{
				item.GetItemInfo(item.Owned[client]-1, info);

				if(info.Classname[0])
				{
					Store_GiveItem(client, i, use, found);
					if(++count > 6)
					{
						PrintToChat(client, "%t", "At Weapon Limit");
						break;
					}
				}
			}
		}
		
		if (found)
		{
			if (switchToPreviousWeapon)
			{
				int weapon = Store_GetClientWeaponEntityFromStoreIndex(client, previousActiveWeaponStoreIndex);
				if (weapon > MaxClients && GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon") != weapon)
					SetPlayerActiveWeapon(client, weapon);
				
				weapon = Store_GetClientWeaponEntityFromStoreIndex(client, previousLastWeaponStoreIndex);
				if (weapon > MaxClients)
					SetEntPropEnt(client, Prop_Send, "m_hLastWeapon", weapon);
			}
		}
		else
		{
			Store_GiveItem(client, -1, use);
		}
	}
		
	CheckMultiSlots(client);
	CheckSummonerUpgrades(client);
	Barracks_UpdateAllEntityUpgrades(client);
	Manual_Impulse_101(client, health);
	BarracksCheckItems(client);
}

void CheckInvalidSlots(int client)
{
	int i, entity;
	while(TF2_GetItem(client, entity, i))
	{
		if(StoreWeapon[entity] > 0)
		{
			static Item item;
			StoreItems.GetArray(StoreWeapon[entity], item);
			if(!item.Equipped[client])
			{
				TF2_RemoveItem(client, entity);
			}
		}
	}
}

static void CheckMultiSlots(int client)
{
	ResetToZero(HasMultiInSlot[client], sizeof(HasMultiInSlot[]));

	bool exists[sizeof(HasMultiInSlot[])];
	char buffer[36];

	int i, entity;
	while(TF2_GetItem(client, entity, i))
	{
		GetEntityClassname(entity, buffer, sizeof(buffer));
		int slot = TF2_GetClassnameSlot(buffer, entity);
		if(slot >= 0 && slot < sizeof(exists))
		{
			if(exists[slot])
			{
				HasMultiInSlot[client][slot] = true;
			}
			else
			{
				exists[slot] = true;
			}
		}
	}
}

void Delete_Clip(int ref)
{
	int entity = EntRefToEntIndex(ref);
	if(IsValidEntity(entity))
	{
		RequestFrame(Delete_Clip_again, ref);
		int Owner = GetEntPropEnt(entity, Prop_Send, "m_hOwnerEntity");
		Clip_GiveWeaponClipBack(Owner, entity);
	}
}

void Delete_Clip_again(int ref)
{
	int entity = EntRefToEntIndex(ref);
	if(IsValidEntity(entity))
	{
		int Owner = GetEntPropEnt(entity, Prop_Send, "m_hOwnerEntity");
		Clip_GiveWeaponClipBack(Owner, entity);
	}
}

stock void Store_RemoveNullWeapons(int client)
{
	int i, entity;
	while(TF2_GetItem(client, entity, i))
	{
		if(StoreWeapon[entity] < 1)
		{
			TF2_RemoveItem(client, entity);
		}
	}
}

int Store_GiveItem(int client, int index, bool &use=false, bool &found=false, bool force = false)
{
	if(!StoreItems)
	{
		return -1;
	}
	if(!IsPlayerAlive(client))
	{
		return -1; //STOP. BAD!
	}
	//incase.
	TF2_RemoveCondition(client, TFCond_Taunting);
	int slot = -1;
	int entity = -1;
	static ItemInfo info;

	static Item item;
	int length = StoreItems.Length;

	if(index > 0 && index < length)
	{
		StoreItems.GetArray(index, item);
		if(force || (item.Owned[client] > 0 && !item.ParentKit))	
		{
			int ItemOwned = item.Owned[client]-1;
			if(force)
			{
				ItemOwned = 0;
			}
			item.GetItemInfo(ItemOwned, info);
			if(info.Classname[0])
			{
				int saveslot = TF2_GetClassnameSlot(info.Classname);
				slot = saveslot;
				if(info.Weapon_Override_Slot != -1)
				{
					slot = info.Weapon_Override_Slot;
				}
				if(slot == TFWeaponSlot_Melee)
					found = true;
				
				/*if(info.SniperBugged && CurrentClass[client] == TFClass_Sniper)
				{
					CurrentClass[client] = TFClass_Soldier;
					TF2_RegeneratePlayer(client);
					return -1;
				}*/
				
				if(slot == TFWeaponSlot_Grenade)
				{
					entity = GetPlayerWeaponSlot(client, TFWeaponSlot_Grenade);
					if(entity != -1)
						TF2_RemoveItem(client, entity);
				}

				int GiveWeaponIndex = info.Index;
				int class = info.WeaponForceClass;

				if(GiveWeaponIndex > 0)
				{
					if(info.CustomWeaponOnEquip == WEAPON_YAKUZA)
						Yakuz_SpawnWeaponPre(client, GiveWeaponIndex, view_as<TFClassType>(class));
					
					entity = SpawnWeapon(client, info.Classname, GiveWeaponIndex, 5, 6, info.Attrib, info.Value, info.Attribs, class);	
					
					i_SavedActualWeaponSlot[entity] = saveslot;
					
					if(!StrContains(info.Classname, "tf_weapon_crossbow"))
					{
						//Fix crossbow infinite reload issue
						//it messes up Zr balance heavily and causes other bugs.
						//Shouldnt apply to support ones.
						if(!info.IsSupport && !info.IsAlone)
						{
							CrossbowGiveDhook(entity, false);
						}
						else
							CrossbowGiveDhook(entity, true);
					}
					if(saveslot == TFWeaponSlot_Melee)
					{	
						//this melee weapon will deal 0 damage from tf2's view
						Attributes_Set(entity, 476, 0.0);
					}
					HidePlayerWeaponModel(client, entity, true);

				}
				else
				{
					PrintToChatAll("Somehow have an invalid GiveWeaponIndex!!!!! [%i] report to admin now!",GiveWeaponIndex);
					LogMessage("Weapon Spawned thats bad!");
					LogMessage("Name of client %N and index %i",client,client);
					LogMessage("info.Classname: %s",info.Classname);
					LogMessage("info.Attrib: %s",info.Attrib);
					LogMessage("info.Value: %s",info.Value);
					LogMessage("info.Attribs: %s",info.Attribs);
					ThrowError("Somehow have an invalid GiveWeaponIndex!!!!! [%i] info.Classname %s ",GiveWeaponIndex,info.Classname);
				}

				StoreWeapon[entity] = index;
				i_CustomWeaponEquipLogic[entity] = 0;
				i_SemiAutoWeapon[entity] = false;
				i_WeaponCannotHeadshot[entity] = false;
				i_WeaponDamageFalloff[entity] = 1.0;
				i_IsAloneWeapon[entity] = false;
				i_IsWandWeapon[entity] = false;
				i_IsWrench[entity] = false;
				b_CanSeeBuildingValues[entity] = false;
				i_IsSupportWeapon[entity] = false;
				i_IsKitWeapon[entity] = false;
				i_InternalMeleeTrace[entity] = true;
				i_WeaponAmmoAdjustable[entity] = 0;
				
				if(entity > MaxClients)
				{
					if(info.CustomWeaponOnEquip != 0)
					{
						i_CustomWeaponEquipLogic[entity] = info.CustomWeaponOnEquip;
					}
					i_OverrideWeaponSlot[entity] = info.Weapon_Override_Slot;
					i_MeleeAttackFrameDelay[entity] = info.Melee_AttackDelayFrame;
					b_MeleeCanHeadshot[entity] = info.Melee_Allows_Headshots;
					
					if(info.AmmoBuyMenuOnly)
					{
						i_WeaponAmmoAdjustable[entity] = info.AmmoBuyMenuOnly;
					}
					OriginalWeapon_AmmoType[entity] = -1;
					if(info.Ammo > 0 && !CvarRPGInfiniteLevelAndAmmo.BoolValue)
					{
						if(!StrEqual(info.Classname[0], "tf_weapon_medigun"))
						{
							if(!StrEqual(info.Classname[0], "tf_weapon_particle_cannon"))
							{
								if(info.Ammo == 30)
								{
									SetEntProp(entity, Prop_Send, "m_iPrimaryAmmoType", -1);
									OriginalWeapon_AmmoType[entity] = -1;
								}
								else
								{
									b_WeaponHasNoClip[entity] = false;
									if(!info.HasNoClip)
									{
										RequestFrame(Delete_Clip, EntIndexToEntRef(entity));
										Delete_Clip(EntIndexToEntRef(entity));
									}
									else
									{
										b_WeaponHasNoClip[entity] = true;
									}
									if(info.NoHeadshot)
									{
										i_WeaponCannotHeadshot[entity] = true;
									}
									if(info.SemiAuto)
									{
										i_SemiAutoWeapon[entity] = true;
										
										i_SemiAutoWeapon_AmmoCount[entity] = 0; //Set the ammo to 0 so they cant abuse it.
										
										f_SemiAutoStats_FireRate[entity] = info.SemiAutoStats_FireRate;
										i_SemiAutoStats_MaxAmmo[entity] = info.SemiAutoStats_MaxAmmo;
										f_SemiAutoStats_ReloadTime[entity] = info.SemiAutoStats_ReloadTime;
	
									}
									if(info.Ammo) //my man broke my shit.
									{
										SetEntProp(entity, Prop_Send, "m_iPrimaryAmmoType", info.Ammo);
										OriginalWeapon_AmmoType[entity] = info.Ammo;
									}
								}
							}
						}
						//CANT USE AMMO 1 or 2 or something,
						//Allows you to switch to the weapon even though it has no ammo, there is PROOOOOOOOOOOOOOOOOOOBAABLY no weapon in the game that actually uses this
						//IF IT DOES!!! then make an exception, but as far as i know, no need.	
						/*
						if(info.Ammo) //Excluding Grenades and other chargeable stuff so you cant switch to them if they arent even ready. cus it makes no sense to have it in your hand
						{
							//It varies between 29 and 30, its better to just test it after each update
							//my guess is that the compiler optimiser from valve changes it, since its client and serverside varies
							//This allows perma switching to all weapons, even if you have 0 ammo.
							SetAmmo(client, 30, 99999);
							SetEntProp(entity, Prop_Send, "m_iSecondaryAmmoType", 30);
						}
						*/
					}
					
					if(info.IsWand > 0)
					{
						i_IsWandWeapon[entity] = info.IsWand;
					}
					if(info.IsAlone)
					{
						i_IsAloneWeapon[entity] = info.IsAlone;
					}
					if(info.IsWrench)
					{
						i_IsWrench[entity] = true;
					}
					if(info.Visible_BuildingStats)
					{
						b_CanSeeBuildingValues[entity] = true;
					}
					if(info.IsSupport)
					{
						i_IsSupportWeapon[entity] = true;
					}
					if(item.ChildKit)
					{
						i_IsKitWeapon[entity] = true;
					}
				
					if(!info.InternalMeleeTrace)
					{
						i_InternalMeleeTrace[entity] = false;
					}

					i_Hex_WeaponUsesTheseAbilities[entity] = 0;
		
					if(info.FuncAttack != INVALID_FUNCTION)
					{
						i_Hex_WeaponUsesTheseAbilities[entity] |= ABILITY_M1; //m1 status to weapon
					}
					if(info.FuncAttackInstant != INVALID_FUNCTION)
					{
						i_Hex_WeaponUsesTheseAbilities[entity] |= ABILITY_M1; //m1 status to weapon
					}
					if(info.FuncAttack2 != INVALID_FUNCTION)
					{
						i_Hex_WeaponUsesTheseAbilities[entity] |= ABILITY_M2; //m2 status to weapon
					}
					if(info.FuncAttack3 != INVALID_FUNCTION)
					{
						i_Hex_WeaponUsesTheseAbilities[entity] |= ABILITY_R;  //R status to weapon
					}
					Format(c_WeaponUseAbilitiesHud[entity],sizeof(c_WeaponUseAbilitiesHud[]),"%s",info.WeaponHudExtra);	
					
					i_WeaponArchetype[entity] 				= info.WeaponArchetype;
					i_WeaponForceClass[entity] 				= class;
					i_WeaponSoundIndexOverride[entity] 		= info.WeaponSoundIndexOverride;
					i_WeaponModelIndexOverride[entity] 		= info.WeaponModelIndexOverride;
				//	Format(c_WeaponSoundOverrideString[entity],sizeof(c_WeaponSoundOverrideString[]),"%s",info.WeaponSoundOverrideString);	
					f_WeaponSizeOverride[entity]			= info.WeaponSizeOverride;
					f_WeaponSizeOverrideViewmodel[entity]	= info.WeaponSizeOverrideViewmodel;
					f_WeaponVolumeStiller[entity]				= info.WeaponVolumeStiller;
					f_WeaponVolumeSetRange[entity]				= info.WeaponVolumeRange;
					f_BackstabBossDmgPenalty[entity]		= info.BackstabDmgPentalty;
					f_ModifThirdPersonAttackspeed[entity]	= info.ThirdpersonAnimModif;
					
					i_WeaponVMTExtraSetting[entity] 			= info.WeaponVMTExtraSetting;
					i_WeaponBodygroup[entity] 				= info.Weapon_Bodygroup;
					i_WeaponFakeIndex[entity] 				= info.Weapon_FakeIndex;

					EntityFuncAttack[entity] = info.FuncAttack;
					EntityFuncAttackInstant[entity] = info.FuncAttackInstant;
					EntityFuncAttack2[entity] = info.FuncAttack2;
					EntityFuncAttack3[entity] = info.FuncAttack3;
					EntityFuncReload4[entity]  = info.FuncReload4;
					EntityFuncPlayerRunCmd[entity]  = info.Func_OnPlayerRunCmd;
					EntityFuncTakeDamage[entity][0]  = info.Func_TakeDamage_Deal;
					EntityFuncTakeDamage[entity][1]  = info.Func_TakeDamage_Take;
					EntityFuncTakeDamage[entity][2]  = info.Func_TakeDamage_Post;
					EntityFuncOnKill[entity]  		= info.Func_OnKill;
					EntityOnAllyInteract[entity]  		= info.Func_OnInteractAlly;
					EntityCustomTraceMelee[entity] = info.Func_CustomTraceMelee;
					EntityOnBuildObject[entity] = info.Func_OnEntityBuild;
					
					b_Do_Not_Compensate[entity] 				= info.NoLagComp;
					b_Only_Compensate_CollisionBox[entity] 		= info.OnlyLagCompCollision;
					b_Only_Compensate_AwayPlayers[entity]		= info.OnlyLagCompAwayEnemy;
					b_ExtendBoundingBox[entity]		 			= info.ExtendBoundingBox;
					b_Dont_Move_Building[entity] 				= info.DontMoveBuildingComp;
					
					b_Dont_Move_Allied_Npc[entity]				= info.DontMoveAlliedNpcs;
					
					b_BlockLagCompInternal[entity] 				= info.BlockLagCompInternal;
					
				//	EntityFuncReloadSingular5[entity]  = info.FuncReloadSingular5;
					if(info.DamageFallOffForWeapon != 0.0)
					{
						i_WeaponDamageFalloff[entity] 			= info.DamageFallOffForWeapon;
					}
					f_Weapon_BackwardsWalkPenalty[entity] 		= info.Backwards_Walk_Penalty;
					f_BackstabCooldown[entity] 					= info.BackstabCD;
					f_BackstabDmgMulti[entity] 					= info.BackstabDMGMulti;
					f_BackstabHealOverThisDuration[entity] 				= info.BackstabHealOverThisTime;
					f_BackstabHealTotal[entity] 				= info.BackstabHealTotal;
					b_BackstabLaugh[entity] 					= info.BackstabLaugh;



					if (info.Reload_ModeForce == 1)
					{
					//	SetWeaponViewPunch(entity, 100.0); unused.
						SetEntProp(entity, Prop_Data, "m_bReloadsSingly", 0);
					}
					else if (info.Reload_ModeForce == 2)
					{
						SetEntProp(entity, Prop_Data, "m_bReloadsSingly", 1);
					}

					if(use)
					{
						Store_SwapToItem(client, entity);
						use = false;
					}
					if(info.Func_WeaponCreated != INVALID_FUNCTION)
					{
						Call_StartFunction(null, info.Func_WeaponCreated);
						Call_PushCell(client);
						Call_PushCell(entity);
						Call_Finish();
					}
				}
			}
		}
	}
	else
	{
		static char Classnames[][32] = {"tf_weapon_shovel", "tf_weapon_bat", "tf_weapon_club", "tf_weapon_shovel",
		"tf_weapon_bottle", "tf_weapon_bonesaw", "tf_weapon_fists", "tf_weapon_fireaxe", "tf_weapon_knife", "tf_weapon_wrench" };
		entity = CreateEntityByName(Classnames[CurrentClass[client]]);

		if(entity > MaxClients)
		{
			static const int Indexes[] = { 196, 0, 3, 196, 1, 8, 5, 2, 194, 30758 };
			SetEntProp(entity, Prop_Send, "m_iItemDefinitionIndex", Indexes[CurrentClass[client]]);

			SetEntProp(entity, Prop_Send, "m_bInitialized", 1);
			
			SetEntProp(entity, Prop_Send, "m_iEntityQuality", 0);
			SetEntProp(entity, Prop_Send, "m_iEntityLevel", 1);
			
			GetEntityNetClass(entity, Classnames[0], sizeof(Classnames[]));
			int offset = FindSendPropInfo(Classnames[0], "m_iItemIDHigh");

			SetEntData(entity, offset - 8, 0);	// m_iItemID
			SetEntData(entity, offset - 4, 0);	// m_iItemID
			SetEntData(entity, offset, 0);		// m_iItemIDHigh
			SetEntData(entity, offset + 4, 0);	// m_iItemIDLow
			
			DispatchSpawn(entity);
			SetEntProp(entity, Prop_Send, "m_bValidatedAttachedEntity", true);
			SetEntProp(entity, Prop_Send, "m_iAccountID", GetSteamAccountID(client, false));
			i_InternalMeleeTrace[entity] = true;
			
			if(CurrentClass[client] != TFClass_Spy)
				Attributes_Set(entity, 15, 0.0);
			
			if(CurrentClass[client] == TFClass_Engineer)
			{
				Attributes_Set(entity, 93, 0.0);
				Attributes_Set(entity, 95, 0.0);
			}

			Attributes_Set(entity, 263, 0.0);
			Attributes_Set(entity, 264, 0.0);

			EquipPlayerWeapon(client, entity);

			if(use)
			{
				Store_SwapToItem(client, entity);
				use = false;
			}
		}
	}
	
	bool EntityIsAWeapon = false;
	if(entity > MaxClients)
	{
		EntityIsAWeapon = true;
	}
	if(EntityIsAWeapon)
	{
		Panic_Attack[entity] = 0.0;
		i_GlitchedGun[entity] = 0;
		i_SurvivalKnifeCount[client] = 0;
		i_AresenalTrap[entity] = 0;
		i_ArsenalBombImplanter[entity] = 0;
		i_NoBonusRange[entity] = 0;
		i_BuffBannerPassively[entity] = 0;
	}

	if(!TeutonType[client] && !i_ClientHasCustomGearEquipped[client])
	{
		i_MaxSupportBuildingsLimit[client] = 0;
		for(int i; i<length; i++)
		{
			StoreItems.GetArray(i, item);
			if(item.Owned[client] && item.Equipped[client] && !item.ParentKit)
			{
				item.GetItemInfo(item.Owned[client]-1, info);
				if(!info.Classname[0])
				{
					if(info.Attack3AbilitySlot != 0)
					{
						SetAbilitySlotCount(client, info.Attack3AbilitySlot);
					}
					if(info.SpecialAdditionViaNonAttribute == 2) //stabbb
					{
						b_FaceStabber[client] = true;
					}
					if(info.SpecialAdditionViaNonAttribute == 3) //eated it all
					{
						b_IsCannibal[client] = true;
					}
					if(info.SpecialAdditionViaNonAttribute == 4) //Glass Builder
					{
						b_HasGlassBuilder[client] = true;
					}
					if(info.SpecialAdditionViaNonAttribute == 5) //Left For Dead
					{
						b_LeftForDead[client] = true;
						//only give 1 revive at all costs.
						if(i_AmountDowned[client] < 1)
						{
							i_AmountDowned[client] = 1;
						}
					}
					if(info.SpecialAdditionViaNonAttribute == 6) //Sticky Support Grenades
					{
						b_StickyExtraGrenades[client] = true;
					}
				//	if(info.SpecialAdditionViaNonAttribute == 7) //Mechanic
				//	{
				//		b_HasMechanic[client] = true;
				//	}
					if(info.SpecialAdditionViaNonAttribute == 8)
					{
						i_MaxSupportBuildingsLimit[client] += info.SpecialAdditionViaNonAttributeInfo;
					}
					if(info.SpecialAdditionViaNonAttribute == 9)
					{
						b_AggreviatedSilence[client] = true;
					}
					if(info.SpecialAdditionViaNonAttribute == 10)
					{
						b_ProximityAmmo[client] = true;
					}
					if(info.SpecialAdditionViaNonAttribute == 11)
					{
						b_ExpertTrapper[client] = true;
					}
					if(info.SpecialAdditionViaNonAttribute == 12)
					{
						b_RaptureZombie[client] = true;
					}
					if(info.SpecialAdditionViaNonAttribute == 13)
					{
						b_ArmorVisualiser[client] = true;
					}
					if(info.SpecialAdditionViaNonAttribute == 14)
					{
						b_Reinforce[client] = true;
					}
					if(info.SpecialAdditionViaNonAttribute == 15)
					{
						b_CanSeeBuildingValues_Force[client] = true;
					}

					int CostDo;

					if(EntityIsAWeapon)
					{
						ItemCost(client, item, CostDo);
						bool apply = CheckEntitySlotIndex(info.Index, slot, entity, CostDo);
						
						if(apply)
						{
							for(int a; a<info.Attribs; a++)
							{
								bool ignore_rest = false;
								if(!Attributes_Has(entity, info.Attrib[a]))
								{
									if(info.SpecialAttribRules == 1)
									{
										ignore_rest = true;
									}
									else
									{
										//Giving kits everything makes sure it doesnt add it if you dont even own it.
										//This makes sure it doesnt break certain weapons, and doesnt break tinker.
										if(slot != 12)
											Attributes_Set(entity, info.Attrib[a], info.Value[a]);
									}
								}
								else if(!ignore_rest && (Attribute_IntAttribute(info.Attrib[a]) || (TF2Econ_GetAttributeDefinitionString(info.Attrib[a], "description_format", info.Classname, sizeof(info.Classname)) && StrContains(info.Classname, "additive")!=-1)))
								{
									Attributes_SetAdd(entity, info.Attrib[a], info.Value[a]);
								}
								else if(!ignore_rest)
								{
									Attributes_SetMulti(entity, info.Attrib[a], info.Value[a]);
								}
							}
						}

						apply = CheckEntitySlotIndex(info.Index2, slot, entity, CostDo);
						
						if(apply)
						{
							for(int a; a<info.Attribs2; a++)
							{
								bool ignore_rest = false;
								if(!Attributes_Has(entity, info.Attrib2[a]))
								{
									if(info.SpecialAttribRules_2 == 1)
									{
										ignore_rest = true;
									}
									else
									{
										//Giving kits everything makes sure it doesnt add it if you dont even own it.
										//This makes sure it doesnt break certain weapons, and doesnt break tinker.
										if(slot != 12)
											Attributes_Set(entity, info.Attrib2[a], info.Value2[a]);
									}
								}
								else if(!ignore_rest && (Attribute_IntAttribute(info.Attrib2[a]) || (TF2Econ_GetAttributeDefinitionString(info.Attrib2[a], "description_format", info.Classname, sizeof(info.Classname)) && StrContains(info.Classname, "additive")!=-1)))
								{
									Attributes_SetAdd(entity, info.Attrib2[a], info.Value2[a]);
								}
								else if(!ignore_rest)
								{
									Attributes_SetMulti(entity, info.Attrib2[a], info.Value2[a]);
								}
							}
						}
					}
				}
			}
		}
	}

	if(EntityIsAWeapon)
	{
		if(i_CurrentEquippedPerk[client] & PERK_HASTY_HOPS)
		{
			//dont give it if it doesnt have it.
			if(Attributes_Has(entity, 97))
				Attributes_SetMulti(entity, 97, 0.7);
		}
		if(i_CurrentEquippedPerk[client] & PERK_HASTY_HOPS_X)
		{
			//dont give it if it doesnt have it.
			if(Attributes_Has(entity, 97))
				Attributes_SetMulti(entity, 97, (1.0 / 1.65));
		}

		if(i_CurrentEquippedPerk[client] & PERK_MORNING_COFFEE)
		{
			if(Attributes_Has(entity, 6))
				Attributes_SetMulti(entity, 6, 0.85);
		}
		if(i_CurrentEquippedPerk[client] & PERK_MORNING_COFFEE_X)
		{
			if(Attributes_Has(entity, 6))
				Attributes_SetMulti(entity, 6, (1.0 / 1.35));
		}

		//DEADSHOT!
		if((i_CurrentEquippedPerk[client] & PERK_MARKSMAN_BEER) || (i_CurrentEquippedPerk[client] & PERK_MARKSMAN_BEER_X))
		{	
			//dont give it if it doesnt have it.
			if(Attributes_Has(entity, 103))
				Attributes_SetMulti(entity, 103, 1.4);
				
			if(Attributes_Has(entity, 106))
				Attributes_SetMulti(entity, 106, 0.8);
		}

		//Regene Berry!
		if(i_CurrentEquippedPerk[client] & PERK_REGENE)
		{
			//do not set it, if the weapon does not have this attribute, otherwise it doesnt do anything.
			if(Attributes_Has(entity, 8))
			{
				Attributes_SetMulti(entity, 8, 1.15);
			}
			
			if(Attributes_Has(client, 8)) //set it for client too if existant.
			{
				Attributes_SetMulti(client, 8, 1.15);
			}

			// Note: This can stack with multi weapons :|
			//double note: doesnt matter, it wont multiply, i coded specifically for that reason with mediguns!
		}

		SkillTree_GiveItem(client, entity);
		Rogue_GiveItem(client, entity);
		Waves_GiveItem(entity);

		/*
			Attributes to Arrays Here
		*/
		Panic_Attack[entity] = Attributes_Get(entity, 651, 0.0);
		i_SurvivalKnifeCount[entity] = RoundToNearest(Attributes_Get(entity, 33, 0.0));
		i_GlitchedGun[entity] = RoundToNearest(Attributes_Get(entity, 731, 0.0));
		i_AresenalTrap[entity] = RoundToNearest(Attributes_Get(entity, 719, 0.0));
		i_ArsenalBombImplanter[entity] = RoundToNearest(Attributes_Get(entity, 544, 0.0));
		i_NoBonusRange[entity] = RoundToNearest(Attributes_Get(entity, 410, 0.0));
		i_BuffBannerPassively[entity] = RoundToNearest(Attributes_Get(entity, 786, 0.0));
		
		i_LowTeslarStaff[entity] = RoundToNearest(Attributes_Get(entity, 3002, 0.0));
		i_HighTeslarStaff[entity] = RoundToNearest(Attributes_Get(entity, 3000, 0.0));

		if(Attributes_Get(entity, 4015, 0.0) >= 1.0)
		{
			SetEntPropFloat(entity, Prop_Send, "m_flNextPrimaryAttack", FAR_FUTURE);
		}
		if(Attributes_Get(entity, Attrib_SetSecondaryDelayInf, 0.0) >= 1.0)
		{
			SetEntPropFloat(entity, Prop_Send, "m_flNextSecondaryAttack", FAR_FUTURE);
		}
		
		Enable_Management_Knife(client, entity);
		Enable_Arsenal(client, entity);
		On_Glitched_Give(client, entity);
		Enable_Management_Banner(client, entity);		//Buffbanner
		Enable_Management_Banner_1(client, entity);		//Buffbanner PAP
		Enable_Management_Banner_2(client, entity); 	//Battilons
		Enable_Management_Banner_3(client, entity); 	//Ancient Banner
		
		Enable_StarShooter(client, entity);
		Enable_Passanger(client, entity);
		Enable_MG42(client, entity);
		Reset_stats_Amphi_Singular_Weapon(entity);
		Reset_stats_MG42_Singular_Weapon(entity);
		Activate_Beam_Wand_Pap(client, entity);
		Activate_Yamato(client, entity);
		Activate_Fantasy_Blade(client, entity);
		Activate_Quincy_Bow(client, entity);
		Enable_Amphi(client, entity);
		Enable_LappLand(client, entity);
		Enable_PHLOG(client, entity);
		Enable_OceanSong(client, entity);
		Enable_SpecterAlter(client, entity);
		Enable_SuperubersawAlter(client, entity);
		Enable_WeaponArk(client, entity);
		Saga_Enable(client, entity);
//		Enable_WeaponBoard(client, entity);
		Enable_Casino(client, entity);
		Enable_BuffPotion(client, entity);
		Enable_Ludo(client, entity);
		Enable_Rapier(client, entity);
		Enable_Mlynar(client, entity);
		Enable_Obuch(client, entity);
		Enable_Judge(client, entity);
		Enable_SpikeLayer(client, entity);
		Enable_SensalWeapon(client, entity);
		Enable_FusionWeapon(client, entity);
		Wkit_Soldin_Enable(client, entity);
//		Enable_Blemishine(client, entity);
		Gladiia_Enable(client, entity);
		Vampire_KnifesDmgMulti(client, entity);
		Activate_Neuvellete(client, entity);
		SeaMelee_Enable(client, entity);
		Enable_Leper(client, entity);
		Enable_Zealot(client, entity);
		Flagellant_Enable(client, entity);
		Enable_Impact_Lance(client, entity);
		Enable_Trash_Cannon(client, entity);
		Enable_Raigeki(client, entity);
		Enable_TornadoBlitz(client, entity);
		Enable_Rusty_Rifle(client, entity);
		Enable_Blitzkrieg_Kit(client, entity);
		Activate_Fractal_Kit(client, entity);
		Enable_Quibai(client, entity);
		AngelicShotgun_Enable(client, entity);
		FullMoon_Enable(client, entity);
		Enable_RedBladeWeapon(client, entity);
		Enable_Gravaton_Wand(client, entity);
		Enable_Reiuji_Wand(client, entity);
		Enable_Dimension_Wand(client, entity);
		Enable_Management_Hell_Hoe(client, entity);
		Enable_Management_GrenadeHud(client, entity);
		Enable_HHH_Axe_Ability(client, entity);
		Enable_Messenger_Launcher_Ability(client, entity);
		WeaponNailgun_Enable(client, entity);
		Blacksmith_Enable(client, entity);
		Enable_West_Weapon(client, entity);
		Enable_Vestan_Launcher(client, entity);
		Enable_Chainsaw(client, entity);
		//Activate_Cosmic_Weapons(client, entity);
		Merchant_Enable(client, entity);
		Flametail_Enable(client, entity);
		Ulpianus_Enable(client, entity);
		Enable_WrathfulBlade(client, entity);
		BlacksmithBrew_Enable(client, entity);
		Yakuza_Enable(client, entity);
		Enable_SkadiWeapon(client, entity);
		Enable_Hunting_Rifle(client, entity);
		Weapon_Anti_Material_Rifle_Deploy(client, entity);
		Walter_Enable(client, entity);
		Enable_CastleBreakerWeapon(client, entity);
		Purnell_Enable(client, entity);
		Medigun_SetModeDo(client, entity);
		Cheese_Enable(client, entity);
		Ritualist_Enable(client, entity);
		Enable_Sigil_Blade(client, entity);
		Enable_KitOmega(client, entity);
		Enable_PurgeKit(client, entity);
		GemCrafter_Enable(client, entity);
		VehicleFullAPC_WeaponEnable(client, entity);
		Enable_ExploARWeapon(client, entity);
		Gunsaw_Enable(client, entity);

		//give all revelant things back
		WeaponSpawn_Reapply(client, entity, StoreWeapon[entity]);
	}

	return entity;
}

void Store_GiveItemIndex(int client, int index, int owned = 1, bool equipped = true, int sell = 0)
{
	if(index < 0 || index >= StoreItems.Length)
		return;
	
	static Item item;
	StoreItems.GetArray(index, item);
	Store_EquipSlotCheck(client, item);

	int level = owned - 1;
	
	static ItemInfo info;
	for(; level >= 0; level--)
	{
		if(item.GetItemInfo(level, info))
			break;
	}
	
	item.Owned[client] = level + 1;
	item.Equipped[client] = equipped;
	item.BuyPrice[client] = sell;
	item.Sell[client] = sell;
	item.BuyWave[client] = -1;
	StoreItems.SetArray(index, item);

	if(!TeutonType[client] && !i_ClientHasCustomGearEquipped[client])
	{
		CheckMultiSlots(client);
		Manual_Impulse_101(client, GetClientHealth(client));
		Store_ApplyAttribs(client);
		Store_GiveAll(client, GetClientHealth(client));
	}
}

int Store_GiveSpecificItem(int client, const char[] name, bool UpdateSlots = true, int CompareWeaponArray = -1, int ownedLevel = 1, int buywave = -1)
{
	static Item item;
	int length = StoreItems.Length;
	for(int i; i<length; i++)
	{
		StoreItems.GetArray(i, item);
		if(StrEqual(name, item.Name, false) || CompareWeaponArray == i)
		{
			item.BuyWave[client] = buywave;
			Store_EquipSlotCheck(client, item);

			static ItemInfo info;
			item.GetItemInfo(0, info);
			
			item.Owned[client] = ownedLevel;
			item.Equipped[client] = true;
			item.Sell[client] = 0;
			StoreItems.SetArray(i, item);
			
			int entity = Store_GiveItem(client, i, item.Equipped[client]);
			if(UpdateSlots)
				CheckMultiSlots(client);
			
			return entity;
		}
	}
	
	ThrowError("Unknown item name %s", name);
	return -1;
}
int Store_SpawnSpecificItem(int client, const char[] name)
{
	static Item item;
	int length = StoreItems.Length;
	for(int i; i<length; i++)
	{
		StoreItems.GetArray(i, item);
		if(StrEqual(name, item.Name, false))
		{
			static ItemInfo info;
			item.GetItemInfo(0, info);
			
			int entity = Store_GiveItem(client, i,_,_, true);
			
			return entity;
		}
	}
	
	ThrowError("Unknown item name %s", name);
	return -1;
}

void Store_RemoveSpecificItem(int client, const char[] name, bool UpdateSlots = false, int CompareWeaponArray = -1)
{
	if(!StoreItems)
		return;
	
	static Item item;
	int length = StoreItems.Length;
	for(int i; i<length; i++)
	{
		StoreItems.GetArray(i, item);
		if(StrEqual(name, item.Name, false) || CompareWeaponArray == i)
		{
			static ItemInfo info;
			item.GetItemInfo(0, info);
			
			item.Owned[client] = 0;
			item.Equipped[client] = false;
			item.BuyWave[client] = -1;
			StoreItems.SetArray(i, item);
			
		//	int entity = Store_GiveItem(client, i, item.Equipped[client]);
			if(UpdateSlots)
				CheckMultiSlots(client);
			return;
		}
	}
}

stock void Store_ConsumeItem(int client, int index)
{
	static Item item;
	StoreItems.GetArray(index, item);
	item.Owned[client] = 0;
	item.Equipped[client] = false;
	StoreItems.SetArray(index, item);
	
	if(item.ParentKit)
	{
		int length = StoreItems.Length;
		for(int i; i < length; i++)
		{
			StoreItems.GetArray(i, item);
			if(item.Section == index)
			{
				item.Owned[client] = 0;
				item.Equipped[client] = false;
				StoreItems.SetArray(i, item);
			}
		}
	}
}

stock int Store_Equip(int client, int index, bool UpdateSlots = true, bool specialtempthing = false)
{
	static Item item;
	StoreItems.GetArray(index, item);
	if(specialtempthing)
		item.BuyWave[client] = -2;
	
	Store_EquipSlotCheck(client, item);
	item.Equipped[client] = true;
	StoreItems.SetArray(index, item);
	
	int entity = Store_GiveItem(client, index, item.Equipped[client]);
	if(UpdateSlots)
		CheckMultiSlots(client);
	
	if(item.ParentKit)
		Store_EquipAllItemsFromKit(client, item, index);
	
	return entity;
}

stock void Store_Unequip(int client, int index)
{
	static Item item;
	StoreItems.GetArray(index, item);
	
	ItemInfo info;
	if(item.GetItemInfo(0, info) && info.Cost <= 0)
		item.Owned[client] = 0;
		
	if(info.FuncOnUnequipOrSell != INVALID_FUNCTION)
	{
		Call_StartFunction(null, info.FuncOnUnequipOrSell);
		Call_PushCell(client);
		Call_Finish();
	}
	
	item.Equipped[client] = false;
	if(item.BuyWave[client] == -2)
		item.BuyWave[client] = -1;

	StoreItems.SetArray(index, item);

	if(item.ParentKit)
	{
		int length = StoreItems.Length;
		for(int i; i < length; i++)
		{
			StoreItems.GetArray(i, item);
			if(item.Section == index)
			{
				item.Owned[client] = 0;
				item.Equipped[client] = false;
				if(item.BuyWave[client] == -2)
					item.BuyWave[client] = -1;
				
				StoreItems.SetArray(i, item);
			}
		}
	}
}

bool Store_PrintLevelItems(int client, int level)
{
	bool found;
	Item item;
	int length = StoreItems.Length;
	for(int i; i<length; i++)
	{
		StoreItems.GetArray(i, item);
		if(item.Level == level)
		{
			static ItemInfo info;
			item.GetItemInfo(0, info);
			TranslateItemName(client, item.Name, info.Custom_Name, info.Custom_Name, sizeof(info.Custom_Name));
			PrintToChat(client, info.Custom_Name);
			found = true;
		}
	}
	return found;
}

int Store_GetItemIndex(const char[] name)
{
	return StoreItems.FindString(name, Item::Name);
}

int Store_GetItemName(int index, int client = 0, char[] buffer, int leng, bool translate = true, int forceLevel = -1)
{
	static Item item;
	StoreItems.GetArray(index, item);

	int level = item.Owned[client] - 1;
	if(level < 0)
		level = 0;
	
	if(forceLevel != -1)
		level = forceLevel;
	
	static ItemInfo info;
	item.GetItemInfo(level, info);

	if(translate)
		return TranslateItemName(client, item.Name, info.Custom_Name, buffer, leng);
	
	if(info.Custom_Name[0])
		return strcopy(buffer, leng, info.Custom_Name);
	
	return strcopy(buffer, leng, item.Name);
}

int TranslateItemName(int client, const char[] name, const char[] Custom_Name = "", char[] buffer, int length)
{
	if(Custom_Name[0])
	{
		if(TranslationPhraseExists(Custom_Name))
			return Format(buffer, length, "%T", Custom_Name, client);
		
		return strcopy(buffer, length, Custom_Name);
	}
	else if(TranslationPhraseExists(name))
	{
		return Format(buffer, length, "%T", name, client);
	}

	return strcopy(buffer, length, name);
}

/*
char[] TranslateItemName(int client, const char name[64], const char Custom_Name[64]) //Just make it 0 as a default so if its not used, fuck it
{
	//static int ServerLang = -1;
	//if(ServerLang == -1)
	//	ServerLang = GetServerLanguage();
	
	char buffer[64];

	//if(GetClientLanguage(client) != ServerLang)
	{
		if(Custom_Name[0])
		{
			if(TranslationPhraseExists(Custom_Name))
			{
				Format(buffer, sizeof(buffer), "%T", Custom_Name, client);
			}
			else
			{
				return Custom_Name;
			}
		}
		else
		{
			if(TranslationPhraseExists(name))
			{
				Format(buffer, sizeof(buffer), "%T", name, client);
			}
			else
			{
				return name;
			}
		}
	}
	return buffer;
}

char[] TranslateItemDescription(int client, const char Desc[256], const char Rogue_Desc[256])
{
	static int ServerLang = -1;
	if(ServerLang == -1)
		ServerLang = GetServerLanguage();
	
	char buffer[256]; 

	if(Rogue_Mode() && Rogue_Desc[0])
	{
		if(TranslationPhraseExists(Desc))
		{
			Format(buffer, sizeof(buffer), "%T", Rogue_Desc, client);
		}
		else
		{
			Format(buffer, sizeof(buffer), "%s", Rogue_Desc, client);
		}
	}
	else
	{
		if(TranslationPhraseExists(Desc))
		{
			Format(buffer, sizeof(buffer), "%T", Desc, client);
		}
		else
		{
			Format(buffer, sizeof(buffer), "%s", Desc, client);
		}
	}

	return buffer;
}

char[] TranslateItemDescription_Long(int client, const char Desc[256], const char Rogue_Desc[256])
{
	static int ServerLang = -1;
	if(ServerLang == -1)
		ServerLang = GetServerLanguage();
	
	char buffer[512]; 

	if(Rogue_Mode() && Rogue_Desc[0])
	{
		if(TranslationPhraseExists(Desc))
		{
			Format(buffer, sizeof(buffer), "%T", Rogue_Desc, client);
		}
		else
		{
			Format(buffer, sizeof(buffer), "%s", Rogue_Desc, client);
		}
	}
	else
	{
		if(TranslationPhraseExists(Desc))
		{
			Format(buffer, sizeof(buffer), "%T", Desc, client);
		}
		else
		{
			Format(buffer, sizeof(buffer), "%s", Desc, client);
		}
	}

	return buffer;
}
*/
void ItemCost(int client, Item item, int &cost)
{
	bool Setup = !Waves_Started() || (!Rogue_NoDiscount() && !Construction_Mode() && !Dungeon_Mode() && Waves_InSetup()) || Waves_FireSale();
	bool GregSale = false;

	//these should account for selling.
	int scaled = item.Scaled[client];
	if(scaled > item.MaxScaled)
		scaled = item.MaxScaled;
	
	cost += item.Scale * scaled; 
	cost += item.CostPerWave * Waves_GetRoundScale();

	if(Rogue_UnlockStore() && !item.NPCSeller && !RogueAlwaysSell(item) && !CvarInfiniteCash.BoolValue)
	{
		if(Rogue_UnlockStore() > 1)
			cost = 999999;
		
		cost = RoundToNearest(float(cost) * 1.2); 
	}
	static ItemInfo info;
	item.GetItemInfo(0, info);
	//NEVER GO ON SALE, ALWAYS SAME COST.
	if(StarterCashMode[client])
	{
		if(item.StarterCost > 0 && info.Cost > 0 && StartCash < 750)
		{
			if(cost == info.Cost)
			{
				cost = item.StarterCost;
			}
			else
			{
				cost = RoundToCeil(float(cost) * float(item.StarterCost) / float(info.Cost));
			}
			return;
		}

		if(!item.StaleCost)
		{
			if(StartCash < 750 && (cost <= 1000 || info.Cost_Unlock <= 1000)) //give super discount for normal waves
			{
				cost = RoundToCeil(float(cost) * 0.35);
			}
			else 
			{
				cost = RoundToCeil(float(cost) * 0.7);	//keep normal discount for waves that have other starting cash.
			}
		}
		else
		{
			cost = RoundToCeil(float(cost) * 0.7);
		}
		return;
	}
	if(!b_AntiLateSpawn_Allow[client])
	{
		//if they are joining late, give them no sales.
		return;
	}
		
	if(!item.StaleCost)
	{
		//int original_cost_With_Sell = RoundToCeil(float(cost) * SellAmount());
		
		//make sure anything thats additive is on the top, so sales actually help!!
		if(IsValidEntity(EntRefToEntIndex(SalesmanAlive)))
		{
			if(b_SpecialGrigoriStore && !item.BoughtBefore[client])
			{
				//during maps where he alaways sells, always sell!
				//If the client bought this weapon before, do not offer the discount anymore.
				if(item.NPCSeller_WaveStart > 0 || item.NPCSeller)
				{
					cost = RoundToCeil(float(cost) * item.NPCSeller_Discount);
				}
				
				if(item.NPCSeller)
					GregSale = true;
			}
		}
		
		//allow greg sales here.
		if(Setup && !GregSale)
		{
			cost = RoundToCeil(float(cost) * 0.9);
		}
			
	}
	
	//Keep this here, both of these make sure that the item doesnt go into infinite cost, and so it doesnt go below the sell value, no inf money bug!
	if(item.MaxCost > 0 && cost > item.MaxCost)
	{
		cost = item.MaxCost;
	}

	if(Rogue_Mode())
	{
		Rogue_Curse_StorePriceMulti(cost, (item.NPCSeller_WaveStart > 0 || item.NPCSeller));
	//	Rogue_Rift_StorePriceMulti(cost, (item.NPCSeller_WaveStart > 0 || item.NPCSeller));
	}
}

static int ItemSell(int base, int discount)
{
	float cost = float(base);
	float ratio = (float(discount) / cost);
	if(ratio > SellAmount())
	{
		ratio = SellAmount();
	}
	else if(ratio < 0.0)
	{
		return 0;
	}

	return RoundToCeil(cost * ratio);
}

void ItemCostPap(const Item item, int &cost)
{
	if(Dungeon_Mode())
	{
		if(item.NPCSeller)
			cost = RoundFloat(cost * item.NPCSeller_Discount);
	}
	else if(Rogue_Mode())
	{
		if(Rogue_UnlockStore() && item.NPCSeller)
			cost = RoundFloat(cost * item.NPCSeller_Discount);
		
		bool NotFoundCost = false;
		if(Rogue_UnlockStore())
		{
			if(item.ChildKit)
			{
				static Item parent;
				StoreItems.GetArray(item.Section, parent);

				if(!parent.NPCSeller && !RogueAlwaysSell(parent))
					NotFoundCost = true;
			}
			else if(!item.NPCSeller && !RogueAlwaysSell(item))
			{
				NotFoundCost = true;
			}
		}
		if(NotFoundCost)
		{
			cost = RoundToNearest(float(cost) * 1.2); 
		}
		Rogue_Curse_PackPriceMulti(cost);
	//	Rogue_Rift_PackPriceMulti(cost);
	}
}

bool Store_Girogi_Interact(int client, int entity, const char[] classname, bool Is_Reload_Button = false)
{
	if(Is_Reload_Button)
	{
		if(IsValidEntity(entity))
		{
			if(StrEqual(classname, "zr_base_npc"))
			{
				static char buffer[36];
				GetEntPropString(entity, Prop_Data, "m_iName", buffer, sizeof(buffer));
				if(StrEqual(buffer, "zr_grigori"))
				{
					if(Waves_InSetup() || b_SpecialGrigoriStore)
					{
						Store_OpenNPCStore(client);
					}
					else
					{
						PrintHintText(client,"%t", "Father Grigori No Talk");
					}
					return true;
				}
			}
		}
	}
	return false;
	
}



void GiveCredits(int client, int credits, bool building)
{
	Force_ExplainBuffToClient(client, "Explain Building Cash", true);
	if(building && GameRules_GetRoundState() == RoundState_BetweenRounds && StartCash < 750)
	{
		if(!CashSpentGivePostSetupWarning[client])
		{
			CPrintToChat(client,"{darkgrey}%T","Pre Setup Cash Gain Hint", client);
			CashSpentGivePostSetupWarning[client] = true;
		}
		int CreditsGive = credits / 2;
		CashSpentGivePostSetup[client] += CreditsGive;
		CashSpent[client] -= CreditsGive;
		CashReceivedNonWave[client] += CreditsGive;
	}
	else
	{
		CashSpent[client] -= credits;
		CashReceivedNonWave[client] += credits;
	}
}

void GrantCreditsBack(int client)
{
	CashReceivedNonWave[client] += CashSpentGivePostSetup[client];
	CashSpent[client] -= CashSpentGivePostSetup[client];
	CashSpentGivePostSetup[client] = 0;
	CashSpentGivePostSetupWarning[client] = false;
}

void Clip_SaveAllWeaponsClipSizes(int client)
{
	int iea, weapon;
	while(TF2_GetItem(client, weapon, iea))
	{
		ClipSaveSingle(client, weapon);
	}
}
void ClipSaveSingle(int client, int weapon)
{
	static Item item;
	if(StoreWeapon[weapon] < 1)
	{
		return;
	}

	StoreItems.GetArray(StoreWeapon[weapon], item);
	item.m_flNextPrimaryAttack[client] = GetEntPropFloat(weapon, Prop_Send, "m_flNextPrimaryAttack");
	if(item.CurrentClipSaved[client] == -5)
	{
		item.CurrentClipSaved[client] = 0;
	}
	else
	{
		int iAmmoTable = FindSendPropInfo("CBaseCombatWeapon", "m_iClip1");
		int GetClip = GetEntData(weapon, iAmmoTable, 4);
		item.CurrentClipSaved[client] = GetClip;
	}
	StoreItems.SetArray(StoreWeapon[weapon], item);
}

void Clip_GiveAllWeaponsClipSizes(int client)
{
	
	int iea, weapon;
	while(TF2_GetItem(client, weapon, iea))
	{
		Clip_GiveWeaponClipBack(client, weapon);
	}
}

void Clip_GiveWeaponClipBack(int client, int weapon)
{
	if(StoreWeapon[weapon] < 1)
		return;

	if(client < 1)
		return;
	
	static Item item;
	StoreItems.GetArray(StoreWeapon[weapon], item);
	
	if(!item.Owned[client])
		return;


	ItemInfo info;
	if(item.GetItemInfo(item.Owned[client]-1, info))
	{
		float PrimaryAttack = GetEntPropFloat(weapon, Prop_Send, "m_flNextPrimaryAttack");
		if(PrimaryAttack < item.m_flNextPrimaryAttack[client] && item.m_flNextPrimaryAttack[client] < FAR_FUTURE)
		{
			//prevent no attack fix
			SetEntPropFloat(weapon, Prop_Send, "m_flNextPrimaryAttack", item.m_flNextPrimaryAttack[client]);
		}
		if(info.HasNoClip)
		{
			return;
		}
		if(info.NoSafeClip)
		{
			return;
		}
	}
	int iAmmoTable = FindSendPropInfo("CBaseCombatWeapon", "m_iClip1");
	
	SetEntData(weapon, iAmmoTable, item.CurrentClipSaved[client]);

	SetEntProp(weapon, Prop_Send, "m_iClip1", item.CurrentClipSaved[client]); // weapon clip amount bullets
}

void Store_TryRefreshMenu(int client)
{
	if(LastStoreMenu[client] && LastStoreMenu_Store[client] && (LastStoreMenu[client] + 3.0) < GetGameTime())
	{
		MenuPage(client, CurrentMenuItem[client]);
	}
}

bool DisplayMenuAtCustom(Menu menu, int client, int item, bool wideFirst = false)
{
	int count = menu.ItemCount;
	int base = (item / 7 * 7);
	int last = 6;
	if(wideFirst)
	{
		if(base > 0)
		{
			base++;
		}
		else
		{
			last = 7;
		}
	}
	char data[16], buffer[64];
	bool next = count > (base + last + 1);
	int info;

	// Add a newline to the item before Back/Previous
	if(menu.GetItem(base + last, data, sizeof(data), info, buffer, sizeof(buffer)))
	{
		StrCat(buffer, sizeof(buffer), "\n ");
		if(menu.InsertItem(base + last, data, buffer, info))
			menu.RemoveItem(base + last + 1);
	}

	if(last == 7)
	{
	}
	else if(base > 0)
	{
		Format(buffer, sizeof(buffer), "%T", "Previous", client);

		int pos = base + 7;
		if(count > pos)
		{
			menu.InsertItem(pos, "_previous", buffer);
			count++;
		}
		else
		{
			while(count < pos)
			{
				menu.AddItem("_previous", buffer, ITEMDRAW_SPACER);
				count++;
			}

			menu.AddItem("_previous", buffer);
			count++;
		}
	}
	else if(menu.ExitBackButton)
	{
		Format(buffer, sizeof(buffer), "%T", "Back", client);

		int pos = base + 7;
		if(count > pos)
		{
			menu.InsertItem(pos, "_back", buffer);
			count++;
		}
		else
		{
			while(count < pos)
			{
				menu.AddItem("_back", buffer, ITEMDRAW_SPACER);
				count++;
			}

			menu.AddItem("_back", buffer);
			count++;
		}
	}
	else
	{
		int pos = base + 7;
		if(count > pos)
		{
			menu.InsertItem(pos, "_back", buffer, ITEMDRAW_SPACER);
			count++;
		}
		else
		{
			while(count < pos)
			{
				menu.AddItem("_back", buffer, ITEMDRAW_SPACER);
				count++;
			}

			menu.AddItem("_back", buffer, ITEMDRAW_SPACER);
			count++;
		}
	}

	if(next)
	{
		Format(buffer, sizeof(buffer), "%T", "Next", client);

		int pos = base + 8;
		if(count > pos)
		{
			menu.InsertItem(pos, "_next", buffer);
			count++;
		}
		else
		{
			while(count < pos)
			{
				menu.AddItem("_next", buffer, ITEMDRAW_SPACER);
				count++;
			}

			menu.AddItem("_next", buffer);
			count++;
		}
	}

	Format(buffer, sizeof(buffer), "%T", "Exit", client);

	int pos = base + 9;
	if(count > pos)
	{
		menu.InsertItem(pos, "_exit", buffer);
	}
	else
	{
		while(count < pos)
		{
			menu.AddItem("_exit", buffer, ITEMDRAW_SPACER);
			count++;
		}

		menu.AddItem("_exit", buffer);
	}

	// DisplayAt is bad :(
	for(int i; i < base; i++)
	{
		menu.RemoveItem(0);
	}

	menu.Pagination = 0;
	menu.ExitButton = false;
	menu.ExitBackButton = false;
	return menu.Display(client, MENU_TIME_FOREVER);
	//return menu.DisplayAt(client, base, MENU_TIME_FOREVER);
}

bool Store_CheckEntitySlotIndex(int index, int entity)
{
	char classname[64];
	GetEntityClassname(entity, classname, sizeof(classname));
	int slot = TF2_GetClassnameSlot(classname);
	return CheckEntitySlotIndex(index, slot, entity, 1);
}

static bool CheckEntitySlotIndex(int index, int slot, int entity, int costOfUpgrade)
{
	switch(index)
	{
		case 0, 1, 2:
		{
			if(i_IsAloneWeapon[entity] && costOfUpgrade != 0)
				return false;
			
			if(index == slot && !i_IsWandWeapon[entity] && !i_IsWrench[entity])
				return true;
		}
		case 6:
		{
			if(i_IsAloneWeapon[entity] && costOfUpgrade != 0)
				return false;
			
			if(slot == TFWeaponSlot_Secondary || (slot == TFWeaponSlot_Melee && !i_IsWandWeapon[entity] && !i_IsWrench[entity]))
				return true;
		}
		case 7:
		{
			if(i_IsAloneWeapon[entity] && costOfUpgrade != 0)
				return false;
			
			if(slot == TFWeaponSlot_Primary || slot == TFWeaponSlot_Secondary)
				return true;
		}
		case 8:
		{
			if(i_IsAloneWeapon[entity] && costOfUpgrade != 0)
				return false;
			
			if(i_IsWandWeapon[entity])
				return true;
		}
		case 9:
		{
			if(i_IsAloneWeapon[entity] && costOfUpgrade != 0)
				return false;
			
			if(slot == TFWeaponSlot_Secondary || (slot == TFWeaponSlot_Melee && !i_IsWandWeapon[entity]))
				return true;
		}
		case 10:
		{
			return true;
		}
		case 11:
		{
			if(i_IsAloneWeapon[entity] && costOfUpgrade != 0)
				return false;

			if(i_IsSupportWeapon[entity])
				return true;
		}
		case 12:
		{
			if(i_IsKitWeapon[entity])
				return true;
		}
	}

	return false;
}


void ResetStoreMenuLogic(int client)
{
	LastStoreMenu[client] = 0.0;
	AnyMenuOpen[client] = 0;
}

void SetStoreMenuLogic(int client, bool store = true)
{
	RequestFrame(SetStoreMenuLogicDelay, client);
	LastStoreMenu[client] = GetGameTime();
	LastStoreMenu_Store[client] = store;
}

void SetStoreMenuLogicDelay(int client)
{
	LastStoreMenu[client] = GetGameTime();
}


static ArrayList List_TempApplyWeaponPer[MAXPLAYERS];

/*
	Example:

	static TempAttribStore TempStoreAttrib;

	TempStoreAttrib.Attribute = 6;
	TempStoreAttrib.Value = 0.75;
	TempStoreAttrib.GameTimeRemoveAt = GetGameTime() + 5.0; //5 second duration
	TempStoreAttrib.Weapon_StoreIndex = StoreWeapon[weapon];
	TempStoreAttrib.Apply_TempAttrib(client, weapon);

	//gives attackspeed for 5 seconds with an increase of 25%!


*/
enum struct TempAttribStore
{
	int Attribute;
	float Value;
	float GameTimeRemoveAt;
	int Weapon_StoreIndex;
	int ClientOnly_ResetCountSave;
	/*
	Function FuncBeforeApply;
	Function FuncAfterApply;
	*/
	void Apply_TempAttrib(int client, int weapon)
	{
		ApplyTempAttrib_Internal(weapon, this.Attribute, this.Value, this.GameTimeRemoveAt - GetGameTime(), ClientAttribResetCount[client]);
		if(!List_TempApplyWeaponPer[client])
			List_TempApplyWeaponPer[client] = new ArrayList(sizeof(TempAttribStore));

		List_TempApplyWeaponPer[client].PushArray(this);
	}
}

//on map restart
void ClearAllTempAttributes()
{
	for(int c = 0; c < MAXPLAYERS; c++)
	{
		delete List_TempApplyWeaponPer[c];
	}
}

void WeaponSpawn_Reapply(int client, int weapon, int storeindex)
{
	if(!List_TempApplyWeaponPer[client])
	{
		return;
	}
	static TempAttribStore TempStoreAttrib;
	int length = List_TempApplyWeaponPer[client].Length;
	for(int i; i<length; i++)
	{
		List_TempApplyWeaponPer[client].GetArray(i, TempStoreAttrib);
		if(TempStoreAttrib.GameTimeRemoveAt < GetGameTime())
		{
			List_TempApplyWeaponPer[client].Erase(i);
			i--;
			length--;
			continue;
		}
		if(storeindex == TempStoreAttrib.Weapon_StoreIndex)
		{
			ApplyTempAttrib_Internal(weapon, TempStoreAttrib.Attribute, TempStoreAttrib.Value, TempStoreAttrib.GameTimeRemoveAt - GetGameTime(), ClientAttribResetCount[client]);
			//Give all the things needed to the weapon again.
		}
	}
	//????
}

//this is ONLY used for casino
void Store_WeaponUpgradeByOnePap(int client, int weapon)
{
	static Item item;
	StoreItems.GetArray(StoreWeapon[weapon], item);
	if(item.Owned[client])
	{
		item.Owned[client]++;
		StoreItems.SetArray(StoreWeapon[weapon], item);
		TF2_StunPlayer(client, 0.0, 0.0, TF_STUNFLAG_SOUND, 0);
		Store_ApplyAttribs(client);
		Store_GiveAll(client, GetClientHealth(client));
	}
}
int GetAmmoType_WeaponPrimary(int weapon)
{
	return OriginalWeapon_AmmoType[weapon];
}



void TryAndSellOrUnequipItem(int index, Item item, int client, bool ForceUneqip, bool PlaySound, bool IgnoreRestriction = false)
{
	if(!item.Owned[client])
		return;
		
	ItemInfo info;
	int level = item.Owned[client] - 1;
	if(item.ParentKit)
		level = 0;
	
	item.GetItemInfo(level, info);
	if((info.Cost <= 0 || ForceUneqip) && (item.Equipped[client] && item.GregOnlySell != 2))
	{
		int active_weapon = GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon");

		if(active_weapon > MaxClients)
		{
			char buffer[64];
			GetEntityClassname(active_weapon, buffer, sizeof(buffer));
			if(IgnoreRestriction || (GetEntPropFloat(active_weapon, Prop_Send, "m_flNextPrimaryAttack") < GetGameTime() || GetEntPropFloat(active_weapon, Prop_Send, "m_flNextPrimaryAttack") >= FAR_FUTURE) && TF2_GetClassnameSlot(buffer, active_weapon) != TFWeaponSlot_PDA)
			{
				
				if(info.FuncOnUnequipOrSell != INVALID_FUNCTION)
				{
					Call_StartFunction(null, info.FuncOnUnequipOrSell);
					Call_PushCell(client);
					Call_Finish();
				}
				Store_Unequip(client, index);
				Store_RemoveFromClientAutoPapList(client, index);
				
				Store_ApplyAttribs(client);
				Store_GiveAll(client, GetClientHealth(client));	
				Store_RoleUpdate(client, -2, true);
			}
			else
			{
				if(PlaySound)
					ClientCommand(client, "playgamesound items/medshotno1.wav");	
			}
		}
		return;
	}
	if(!ForceUneqip)
	{
		int active_weapon = GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon");

		if(active_weapon > MaxClients)
		{
			char buffer[64];
			GetEntityClassname(active_weapon, buffer, sizeof(buffer));
			if(IgnoreRestriction || (GetEntPropFloat(active_weapon, Prop_Send, "m_flNextPrimaryAttack") < GetGameTime() || GetEntPropFloat(active_weapon, Prop_Send, "m_flNextPrimaryAttack") >= FAR_FUTURE) && TF2_GetClassnameSlot(buffer, active_weapon) != TFWeaponSlot_PDA)
			{
				if(info.FuncOnUnequipOrSell != INVALID_FUNCTION)
				{
					Call_StartFunction(null, info.FuncOnUnequipOrSell);
					Call_PushCell(client);
					Call_Finish();
				}
				int sell = item.Sell[client];
				if(item.BuyWave[client] == Waves_GetRoundScale())
					sell = item.BuyPrice[client];
				
				if(sell) //make sure it even can be sold.
				{
					CashSpent[client] -= sell;
					CashSpentTotal[client] -= sell;
					CashSpentLoadout[client] -= sell;
					if(PlaySound)
						ClientCommand(client, "playgamesound \"mvm/mvm_money_pickup.wav\"");
				}
				item.RogueBoughtRecently[client] -= 1;
				
				item.Owned[client] = 0;
				item.AutoBought[client] = false;
				if(item.Scaled[client] > 0)
					item.Scaled[client]--;
				
				item.Equipped[client] = false;
				StoreItems.SetArray(index, item);
				
				Store_RemoveFromClientAutoPapList(client, index);
				
				if(item.ParentKit)
					Store_UnequipAllItemsFromKit(client, index, true);
					
				if(PlaySound)
				{
					Store_ApplyAttribs(client);
					Store_GiveAll(client, GetClientHealth(client));
				}
				Store_RoleUpdate(client, -2, true);
			}
			else
			{
				if(PlaySound)
					ClientCommand(client, "playgamesound items/medshotno1.wav");
			}
		}
	}
}

stock int Store_GetAmmoType(int index, int level)
{
	static Item item;
	StoreItems.GetArray(index, item);
	static ItemInfo info;
	item.GetItemInfo(level, info);
	return info.Ammo;
}

void ResetClipOfWeaponStore(int weapon, int client, int clipsizeSet)
{
	static Item item;
	StoreItems.GetArray(StoreWeapon[weapon], item);
	item.CurrentClipSaved[client] = clipsizeSet; //Reset clip to 8
	StoreItems.SetArray(StoreWeapon[weapon], item);

}

bool Store_IsWeaponFaction(int client, int weapon, int faction)
{
	if(client <= 0)
		return false;
	if(weapon <= 0)
		return false;
	if(StoreWeapon[weapon] <= 0)
		return false;
		
	static Item item;
	StoreItems.GetArray(StoreWeapon[weapon], item);
	if(!item.Owned[client])
		return false;

	static ItemInfo info;
	if(!item.GetItemInfo(item.Owned[client]-1, info))
		return false;
	
	if(info.WeaponFaction1 == faction)
		return true;
	
	if(info.WeaponFaction2 == faction)
		return true;
	
	return false;
}



public void OnBuyOrSell_LivingArmor(int client)
{
	if(Armor_Charge[client] >= 0)
		Armor_Charge[client] = 0;
	if(f_LivingArmorPenalty[client] < GetGameTime())
	{
		SPrintToChat(client, "%t", "Living Armor Chat");
		f_LivingArmorPenalty[client] = GetGameTime() + 0.1;
	}
	if(!Waves_InSetup())
		f_LivingArmorPenalty[client] = GetGameTime() + 20.0;
}

bool RogueAlwaysSell(const Item item)
{
	if(PapModeDo == PAP_MODE_BUILDING_ONLY)
		return false;

	return item.RogueAlwaysSell;
		
}

stock TFClassType Store_WeaponClass(int index, int level)
{
	static Item item;
	StoreItems.GetArray(index, item);

	static ItemInfo info;
	if(!item.GetItemInfo(level, info))
		return TFClass_Unknown;
	
	if(info.WeaponForceClass > 0 && info.WeaponForceClass < 11)
		return view_as<TFClassType>(info.WeaponForceClass);
	
	return TF2_GetWeaponClass(info.Index, _, TF2_GetClassnameSlot(info.Classname));
}

void Store_AddToClientAutoPapList(int client, int index, int level)
{
	Store_RemoveFromClientAutoPapList(client, index);
	
	if (!AutoPapList[client])
		AutoPapList[client] = new ArrayList(sizeof(AutoPapInfo));
	
	AutoPapInfo info;
	info.index = index;
	info.level = level;
	AutoPapList[client].PushArray(info);
}

void Store_RemoveFromClientAutoPapList(int client, int index)
{
	if (!AutoPapList[client])
		return;
	
	int arrayIndex = AutoPapList[client].FindValue(index, AutoPapInfo::index);
	if (arrayIndex != -1)
		AutoPapList[client].Erase(arrayIndex);
}

bool Store_IsItemInClientAutoPapList(int client, int index, int level)
{
	if (!AutoPapList[client])
		return false;
	
	if (level == -1)
		return AutoPapList[client].FindValue(index, AutoPapInfo::index) != -1;
	
	int length = AutoPapList[client].Length;
	for (int i = 0; i < length; i++)
	{
		AutoPapInfo info;
		AutoPapList[client].GetArray(i, info);
		if (info.index == index && info.level == level)
			return true;
	}
	
	return false;
}

void Store_HandleAutoPurchases()
{
	for (int client = 1; client <= MaxClients; client++)
	{
		if (!IsValidClient(client) || IsFakeClient(client))
		{
			if (AutoPapList[client])
				delete AutoPapList[client];
			
			NextAutoBuy[client] = 0;
			continue;
		}
		
		// Autobuying items
		
		if (NextAutoBuy[client] > 0)
		{
			int index = NextAutoBuy[client];
			int result = Store_TryToBuyItem(client, index, false);
			if (result != BUY_RESULT_CANT_AFFORD)
			{
				NextAutoBuy[client] = 0;
				
				if (result == BUY_RESULT_SUCCESS)
				{
					char name[128];
					Store_GetTranslatedItemNameByIndex(client, index, name, sizeof(name));
					SPrintToChat(client, "%t", "Generic Bought Item", name);
				}
			}
		}
		
		// Autobuying enhancements
		
		if (!AutoPapList[client])
			continue;
		
		if (AutoPapList[client].Length == 0)
		{
			delete AutoPapList[client];
			continue;
		}
		
		Item item;
		ItemInfo info;
		AutoPapInfo autoInfo;
		
		int kitIndex = -1;
		int kitArrayIndex = -1;
		
		for (int i = AutoPapList[client].Length - 1; i >= 0; i--)
		{
			AutoPapList[client].GetArray(i, autoInfo);
			StoreItems.GetArray(autoInfo.index, item);
			
			if (!item.Equipped[client])
			{
				Store_RemoveFromClientAutoPapList(client, autoInfo.index);
				continue;
			}
			
			if (Store_TryToPapWeapon(client, item, autoInfo.index, autoInfo.level, PAP_DESC_BOUGHT_AUTO, false) == BUY_RESULT_SUCCESS)
			{
				if (item.ChildKit)
				{
					kitIndex = autoInfo.index;
					kitArrayIndex = i;
				}	
				
				if (!Store_CanPapItem(client, autoInfo.index))
				{
					Store_RemoveFromClientAutoPapList(client, autoInfo.index);
					break;
				}
				
				item.GetItemInfo(autoInfo.level, info);
				if (info.PackBranches != 1)
				{
					SPrintToChat(client, "%t", "Pap Auto Enhancement Denied Multiple");
					Store_RemoveFromClientAutoPapList(client, autoInfo.index);
					break;
				}
				
				int next = info.PackSkip + 1;
				autoInfo.level += next;
				AutoPapList[client].SetArray(i, autoInfo);
				break; // Only allow 1 enhancement per timer tick
			}
		}
		
		if (AutoPapList[client].Length == 0)
		{
			delete AutoPapList[client];
			continue;
		}
		
		if (kitIndex != -1)
		{
			// If we upgraded a kit, remove dupe pending upgrades from the same kit
			AutoPapList[client].GetArray(kitArrayIndex, autoInfo);
			StoreItems.GetArray(kitIndex, item);
			
			Item item2;
			for (int i = AutoPapList[client].Length - 1; i >= 0; i--)
			{
				AutoPapInfo autoInfo2;
				AutoPapList[client].GetArray(i, autoInfo2);
				StoreItems.GetArray(autoInfo2.index, item2);
				
				if (item.Section == item2.Section && i != kitArrayIndex)
					AutoPapList[client].Erase(i);
			}
		}
		
		if (AutoPapList[client].Length == 0)
			delete AutoPapList[client];
	}
}

int Store_GetItemIndexByName(const char[] name)
{
	return StoreItems.FindString(name, Item::Name);
}

void Store_GetItemByIndex(int index, Item item)
{
	StoreItems.GetArray(index, item);
}

void Store_GetTranslatedItemNameByIndex(int client, int index, char[] buffer, int maxlen)
{
	Item item;
	StoreItems.GetArray(index, item);
	FormatEx(buffer, maxlen, "%T", item.Name, client);
}

void Store_SellAutoBoughtItems(int client)
{
	int length = StoreItems.Length;
	for (int i = 0; i < length; i++)
	{
		Item item;
		StoreItems.GetArray(i, item);
		
		if (item.Owned[client] && item.AutoBought[client] && !AutoLoadouts_IsItemInClientList(client, i))
			TryAndSellOrUnequipItem(i, item, client, false, false, true);
	}
}

void Store_EquipAllItemsFromKit(int client, Item item, int index)
{
	Item subItem;
	int length = StoreItems.Length;
	for(int i; i < length; i++)
	{
		StoreItems.GetArray(i, subItem);
		if(subItem.Section == index)
		{
			Store_EquipSlotCheck(client, subItem);
			subItem.Owned[client] = item.Owned[client];
			subItem.Equipped[client] = true;
			StoreItems.SetArray(i, subItem);
			
			LastBoughtWeapon[client] = subItem;
		}
	}
}

void Store_UnequipAllItemsFromKit(int client, int index, bool remove)
{
	Item subItem;
	int length = StoreItems.Length;
	for(int i; i < length; i++)
	{
		StoreItems.GetArray(i, subItem);
		if(subItem.Section == index)
		{
			if (remove)
				subItem.Owned[client] = 0;
			
			subItem.Equipped[client] = false;
			StoreItems.SetArray(i, subItem);
			
			Store_RemoveFromClientAutoPapList(client, i);
		}
	}
}

int Store_GetActiveWeaponStoreIndex(int client)
{
	int weapon = GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon");
	if (weapon == -1)
		return weapon;
	
	return StoreWeapon[weapon];
}

int Store_GetLastWeaponStoreIndex(int client)
{
	int weapon = GetEntPropEnt(client, Prop_Send, "m_hLastWeapon");
	if (weapon == -1)
		return weapon;
	
	return StoreWeapon[weapon];
}

int Store_GetClientWeaponEntityFromStoreIndex(int client, int index)
{
	int length = GetMaxWeapons(client);
	for(int i; i < length; i++)
	{
		int weapon = GetEntPropEnt(client, Prop_Send, "m_hMyWeapons", i);
		if (!IsValidEntity(weapon))
			continue;
		
		int otherIndex = StoreWeapon[weapon];
		if (index == otherIndex)
			return weapon;
	}
	
	return -1;
}

bool Store_HasBlacklistOrWhitelist()
{
	return HasBlacklistOrWhitelist;
}


static bool Store_RolesEnabled()
{
	return CvarStoreRoles.BoolValue;
}

static int Store_RoleFromName(const char[] name)
{
	if(!name[0])
		return ROLE_NONE;
	
	for(int i = 1; i < ROLE_MAX; i++)
	{
		if(StrEqual(name, RoleNames[i], false))
			return i;
	}

	LogMessage("Unknown store role '%s' in weapons.cfg", name);
	return ROLE_NONE;
}

static int Store_SubRoleFromName(const char[] name)
{
	if(StrEqual(name, "single", false))
		return SUBROLE_SINGLE;
	
	if(StrEqual(name, "aoe", false))
		return SUBROLE_AOE;
	
	return SUBROLE_NONE;
}

static int Store_RoleMaskFromList(const char[] list)
{
	int mask;
	char parts[ROLE_MAX][24];
	int count = ExplodeString(list, ";", parts, sizeof(parts), sizeof(parts[]));
	for(int i; i < count; i++)
	{
		TrimString(parts[i]);
		int role = Store_RoleFromName(parts[i]);
		if(role)
			mask |= (1 << role);
	}
	return mask;
}

static int Store_RoleEffectMask(const char[] list, bool debuff)
{
	int mask;
	char parts[4][24];
	int count = ExplodeString(list, ";", parts, sizeof(parts), sizeof(parts[]));
	for(int i; i < count; i++)
	{
		TrimString(parts[i]);
		if(!parts[i][0] || StrEqual(parts[i], "none", false))
			continue;
		
		if(debuff)
		{
			if(StrEqual(parts[i], "vulnerability", false))
			{
				mask |= ROLEDEBUFF_VULNERABILITY;
			}
			else if(StrEqual(parts[i], "mitigation", false))
			{
				mask |= ROLEDEBUFF_MITIGATION;
			}
			else if(StrEqual(parts[i], "crowd", false))
			{
				mask |= ROLEDEBUFF_CROWD;
			}
			else
			{
				LogMessage("Unknown store role_debuff '%s' in weapons.cfg", parts[i]);
			}
		}
		else if(StrEqual(parts[i], "dps", false))
		{
			mask |= ROLEBUFF_DPS;
		}
		else if(StrEqual(parts[i], "survivability", false))
		{
			mask |= ROLEBUFF_SURVIVABILITY;
		}
		else
		{
			LogMessage("Unknown store role_buff '%s' in weapons.cfg", parts[i]);
		}
	}
	return mask;
}

static void Store_RoleReadItemKeys(KeyValues kv, Item item)
{
	char buffer[128];

	kv.GetString("role_also", buffer, sizeof(buffer));
	item.RoleMask = Store_RoleMaskFromList(buffer);

	kv.GetString("role", buffer, sizeof(buffer));
	int role = Store_RoleFromName(buffer);
	if(role)
		item.RoleMask |= (1 << role);

	kv.GetString("role_count", buffer, sizeof(buffer));
	item.RoleCountExtra = Store_RoleFromName(buffer);

	kv.GetString("role_autoequip", buffer, sizeof(buffer));
	item.RoleAutoEquip = Store_RoleFromName(buffer);

	item.RoleAddon = view_as<bool>(kv.GetNum("role_addon"));
	item.RoleFree = view_as<bool>(kv.GetNum("role_free"));
	item.RoleReplaced = view_as<bool>(kv.GetNum("role_replace"));

	kv.GetString("role_name", item.RoleShowName, sizeof(item.RoleShowName));

	item.RoleGrigori = view_as<bool>(kv.GetNum("role_grigori"));

	kv.GetString("role_open_stage", buffer, sizeof(buffer));
	if(StrEqual(buffer, "upgrade", false))
	{
		item.RoleOpenStage = ROLESTAGE_UPGRADE;
	}
	else if(StrEqual(buffer, "gear", false))
	{
		item.RoleOpenStage = ROLESTAGE_GEAR;
	}
	else
	{
		item.RoleOpenStage = ROLESTAGE_NONE;
	}

	kv.GetString("role_stage", buffer, sizeof(buffer));
	if(StrEqual(buffer, "upgrade", false))
	{
		item.RoleStage = ROLESTAGE_UPGRADE;
	}
	else if(StrEqual(buffer, "gear", false))
	{
		item.RoleStage = ROLESTAGE_GEAR;
	}
	else
	{
		item.RoleStage = ROLESTAGE_NONE;
	}

	kv.GetString("role_menu", buffer, sizeof(buffer));
	if(StrEqual(buffer, "ranged", false))
	{
		item.RoleMenu = ROLEMENU_RANGED;
	}
	else if(StrEqual(buffer, "melee", false))
	{
		item.RoleMenu = ROLEMENU_MELEE;
	}
	else if(StrEqual(buffer, "mage", false))
	{
		item.RoleMenu = ROLEMENU_MAGE;
	}
	else
	{
		item.RoleMenu = ROLEMENU_NONE;
	}
}

static void Store_RoleResolveLevel(ItemInfo info, int baseRole, int baseSub, int baseDebuff, int baseBuff)
{
	if(info.Role == -1)
	{
		info.Role = baseRole;
		if(info.SubRole == -1)
			info.SubRole = baseSub;
	}
	else if(info.SubRole == -1)
	{
		info.SubRole = SUBROLE_NONE;
	}

	if(info.RoleDebuff == -1)
		info.RoleDebuff = baseDebuff;
	
	if(info.RoleBuff == -1)
		info.RoleBuff = baseBuff;
}

static void Store_RoleSetup()
{
	static Item item;
	static Item parent;
	static ItemInfo info;

	int length = StoreItems.Length;
	for(int i; i < length; i++)
	{
		StoreItems.GetArray(i, item);

		bool top = item.Section < 0;
		if(!top)
			StoreItems.GetArray(item.Section, parent);
		
		item.CatRoleMask = 0;
		item.RoleShow = i;
		if(!top)
		{
			if(!item.RoleStage)
				item.RoleStage = parent.RoleStage;
			
			if(parent.RoleReplaced)
				item.RoleReplaced = true;
		}

		if(item.ItemInfos)
		{
			int levels = item.ItemInfos.Length;
			int first;
			int effects;
			bool multi;
			for(int a; a < levels; a++)
			{
				item.ItemInfos.GetArray(a, info);
				effects |= (info.RoleDebuff | info.RoleBuff);
				if(!info.Role)
					continue;
				
				item.RoleMask |= (1 << info.Role);
				if(!first)
				{
					first = info.Role;
				}
				else if(info.Role != first)
				{
					multi = true;
				}
			}

			if(item.ChildKit && !top)
			{
				item.RoleShow = item.Section;
				if((!first || !effects) && parent.GetItemInfo(0, info) && (info.Role || info.RoleDebuff || info.RoleBuff))
				{
					int role = info.Role;
					int sub = info.SubRole;
					int debuff = info.RoleDebuff;
					int buff = info.RoleBuff;
					for(int a; a < levels; a++)
					{
						item.ItemInfos.GetArray(a, info);
						if(!first && role)
						{
							info.Role = role;
							info.SubRole = sub;
						}

						if(!effects)
						{
							info.RoleDebuff = debuff;
							info.RoleBuff = buff;
						}
						item.ItemInfos.SetArray(a, info);
					}

					if(!first && role)
						item.RoleMask |= (1 << role);
				}
			}
			else if(item.RoleShowName[0])
			{
				static Item other;
				bool named;
				for(int a; a < length; a++)
				{
					StoreItems.GetArray(a, other);
					if(StrEqual(other.Name, item.RoleShowName, false))
					{
						item.RoleShow = a;
						named = true;
						break;
					}
				}

				if(!named)
					LogMessage("Unknown store role_name '%s' on '%s' in weapons.cfg", item.RoleShowName, item.Name);
			}

			item.RoleMulti = multi;
		}

		if(!item.RoleMask && !top)
			item.RoleMask = parent.RoleMask;
		
		StoreItems.SetArray(i, item);
	}

	for(int i = length - 1; i >= 0; i--)
	{
		StoreItems.GetArray(i, item);
		if(item.Section < 0 || item.Hidden)
			continue;
		
		int add;
		if(item.ItemInfos)
		{
			if(item.ChildKit || item.WhiteOut == WHITEOUT_ENABLE)
				continue;
			
			if(item.GetItemInfo(0, info) && info.Cost >= 999999)
				continue;
			
			add = item.RoleMask ? item.RoleMask : 1;
		}
		else
		{
			add = item.CatRoleMask;
		}

		if(!add)
			continue;
		
		StoreItems.GetArray(item.Section, parent);
		parent.CatRoleMask |= add;
		StoreItems.SetArray(item.Section, parent);
	}

	for(int client; client < MAXPLAYERS; client++)
	{
		ClientRoleItem[client] = 0;
		RoleMenuReturn[client] = 0;
	}
}

static void Store_RoleResetClient(int client)
{
	ClientRole[client] = ROLE_NONE;
	ClientSubRole[client] = SUBROLE_NONE;
	ClientRoleExtra[client] = ROLE_NONE;
	ClientRoleItem[client] = 0;
	ClientRoleLock[client] = ROLE_NONE;
	RoleMenuReturn[client] = 0;
	RoleSkipNode[client] = 0;
	RoleGearPhase[client] = false;
	RoleWeaponNode[client] = 0;
	RoleStepHold[client] = false;
	RoleLoadoutPaid[client] = false;
	RoleNpcFrom[client] = 0;
	RoleNpcReturn[client] = 0;
	TeamCompPage[client] = TCOMP_NONE;
	TeamCompWeapon[client] = -1;
}

static bool Store_RoleStarterFlow(int client)
{
	return (StarterCashMode[client] && Store_RolesEnabled() && !NPCOnly[client] && !UsingChoosenTags[client] && !b_ClassicStarterStore[client]);
}

static bool Store_RoleClassic(int client)
{
	if(StarterCashMode[client])
		return b_ClassicStarterStore[client];
	
	return b_ClassicMainStore[client];
}

static bool Store_RoleCanReturn(int client)
{
	return (!StarterCashMode[client] && !CvarInfiniteCash.BoolValue && PapModeDo != PAP_MODE_BUILDING_ONLY);
}

static void Store_RoleReturnToStarter(int client)
{
	if(StoreItems && Store_RolesEnabled() && Store_RoleCanReturn(client))
	{
		static Item item;

		int length = StoreItems.Length;
		for(int i; i < length; i++)
		{
			StoreItems.GetArray(i, item);
			if(item.Hidden)
				continue;
			
			for(int tries; tries < 2 && item.Owned[client]; tries++)
			{
				TryAndSellOrUnequipItem(i, item, client, false, false, true);
				StoreItems.GetArray(i, item);
			}
		}

		Store_ApplyAttribs(client);
		Store_GiveAll(client, GetClientHealth(client));
		ClientCommand(client, "playgamesound \"mvm/mvm_money_pickup.wav\"");

		int spent = StartCash - Store_GetPlayerCash(client, true);
		if(spent < 0)
			spent = 0;

		if(CashSpentLoadout[client] > spent)
			CashSpentLoadout[client] = spent;

		StarterCashMode[client] = true;
	}

	LastMenuPage[client] = 0;
	MenuPage(client, -1);
}

static bool Store_RoleLocked(int client)
{
	if(!Store_RolesEnabled() || CvarInfiniteCash.BoolValue || !CvarLeveling.BoolValue || !Database_IsCached(client))
		return false;
	
	if(Level[client] >= ROLE_UNLOCK_LEVEL)
		return b_UseBeginnerStore[client];
	
	return true;
}

static bool Store_RoleIsNode(int section)
{
	return (section < ROLEMENU_FIRST && section > (ROLEMENU_FIRST - RNODE_MAX));
}

static bool Store_RoleIsSubList(int section)
{
	return (section < ROLESUB_FIRST && section > ROLESUB_LAST);
}

static int Store_RoleNodeParent(int node)
{
	switch(node)
	{
		case RNODE_DPS_RANGED_ST, RNODE_DPS_RANGED_AOE, RNODE_TANK_RANGED:
		{
			return RNODE_RANGED;
		}
		case RNODE_DPS_MELEE_ST, RNODE_DPS_MELEE_AOE, RNODE_TANK_MELEE:
		{
			return RNODE_MELEE;
		}
		case RNODE_MAGE_ST, RNODE_MAGE_AOE:
		{
			return RNODE_MAGE;
		}
		case RNODE_KITS_DPS, RNODE_KITS_TANK, RNODE_KITS_HEALER, RNODE_KITS_BUILDER, RNODE_KITS_MAGE:
		{
			return RNODE_KITS;
		}
	}
	return 0;
}

static bool Store_RoleNodeFilter(int node, int &mask, int &sub, bool &kits)
{
	mask = 0;
	sub = SUBROLE_NONE;
	kits = false;
	switch(node)
	{
		case RNODE_DPS_RANGED_ST:
		{
			mask = (1 << ROLE_RANGED_DPS);
			sub = SUBROLE_SINGLE;
		}
		case RNODE_DPS_RANGED_AOE:
		{
			mask = (1 << ROLE_RANGED_DPS);
			sub = SUBROLE_AOE;
		}
		case RNODE_DPS_MELEE_ST:
		{
			mask = (1 << ROLE_MELEE_DPS);
			sub = SUBROLE_SINGLE;
		}
		case RNODE_DPS_MELEE_AOE:
		{
			mask = (1 << ROLE_MELEE_DPS);
			sub = SUBROLE_AOE;
		}
		case RNODE_TANK_MELEE:
		{
			mask = (1 << ROLE_MELEE_TANK);
		}
		case RNODE_TANK_RANGED:
		{
			mask = (1 << ROLE_RANGED_TANK);
		}
		case RNODE_HEALER:
		{
			mask = (1 << ROLE_HEALER);
		}
		case RNODE_BUILDER:
		{
			mask = (1 << ROLE_BUILDER);
		}
		case RNODE_MAGE_ST:
		{
			mask = (1 << ROLE_MAGE);
			sub = SUBROLE_SINGLE;
		}
		case RNODE_MAGE_AOE:
		{
			mask = (1 << ROLE_MAGE);
			sub = SUBROLE_AOE;
		}
		case RNODE_KITS_DPS:
		{
			mask = (1 << ROLE_RANGED_DPS) | (1 << ROLE_MELEE_DPS);
			kits = true;
		}
		case RNODE_KITS_TANK:
		{
			mask = (1 << ROLE_MELEE_TANK) | (1 << ROLE_RANGED_TANK) | (1 << ROLE_MAGE_TANK);
			kits = true;
		}
		case RNODE_KITS_HEALER:
		{
			mask = (1 << ROLE_HEALER);
			kits = true;
		}
		case RNODE_KITS_BUILDER:
		{
			mask = (1 << ROLE_BUILDER);
			kits = true;
		}
		case RNODE_KITS_MAGE:
		{
			mask = (1 << ROLE_MAGE);
			kits = true;
		}
		default:
		{
			return false;
		}
	}
	return true;
}

static int Store_RoleNodeRole(int node)
{
	int mask, sub;
	bool kits;
	if(!Store_RoleNodeFilter(node, mask, sub, kits) || kits)
		return ROLE_NONE;
	
	for(int i = 1; i < ROLE_MAX; i++)
	{
		if(mask == (1 << i))
			return i;
	}
	return ROLE_NONE;
}

static void Store_RoleMenuRoles(int kind, int &dps, int &tank)
{
	switch(kind)
	{
		case ROLEMENU_RANGED:
		{
			dps = ROLE_RANGED_DPS;
			tank = ROLE_RANGED_TANK;
		}
		case ROLEMENU_MELEE:
		{
			dps = ROLE_MELEE_DPS;
			tank = ROLE_MELEE_TANK;
		}
		case ROLEMENU_MAGE:
		{
			dps = ROLE_MAGE;
			tank = ROLE_MAGE_TANK;
		}
		default:
		{
			dps = ROLE_NONE;
			tank = ROLE_NONE;
		}
	}
}

static bool Store_RoleDefines(Item item, ItemInfo info)
{
	return (item.ItemInfos && !item.ChildKit && !item.RoleAddon && info.Role != ROLE_NONE);
}

static int Store_RoleOfOwned(int client, int index, int &sub = 0, int &extra = 0, bool &addon = false)
{
	static Item item;
	static ItemInfo info;
	
	sub = SUBROLE_NONE;
	extra = ROLE_NONE;
	addon = false;
	if(index < 0 || index >= StoreItems.Length)
		return ROLE_NONE;
	
	StoreItems.GetArray(index, item);
	if(!item.ItemInfos)
		return ROLE_NONE;
	
	int level = item.Owned[client] - 1;
	if(level < 0)
		level = 0;
	
	if(!item.GetItemInfo(level, info) && !item.GetItemInfo(0, info))
		return ROLE_NONE;
	
	sub = info.SubRole;
	extra = item.RoleCountExtra;
	addon = item.RoleAddon;
	return info.Role;
}

static int Store_RoleOwnedDefiner(int client, int except = -1)
{
	static Item item;
	static ItemInfo info;

	int length = StoreItems.Length;
	for(int i; i < length; i++)
	{
		if(i == except)
			continue;
		
		StoreItems.GetArray(i, item);
		if(!item.ItemInfos || !item.Owned[client] || item.Hidden || item.ChildKit || item.RoleAddon)
			continue;
		
		item.GetItemInfo(0, info);
		if(info.Role)
			return i;
	}
	return -1;
}

static int Store_RoleFirstEquipped(int client)
{
	static Item item;
	static ItemInfo info;

	int length = StoreItems.Length;
	for(int i; i < length; i++)
	{
		StoreItems.GetArray(i, item);
		if(!item.ItemInfos || !item.Owned[client] || !item.Equipped[client] || item.RoleAddon)
			continue;
		
		if(item.Hidden || item.ChildKit)
			continue;
		
		item.GetItemInfo(0, info);
		if(info.Role)
			return i;
	}
	return 0;
}

static bool Store_RoleStillEquipped(int client, int index)
{
	static Item item;
	if(index <= 0 || index >= StoreItems.Length)
		return false;
	
	StoreItems.GetArray(index, item);
	return (item.ItemInfos && item.Owned[client] > 0 && item.Equipped[client]);
}

static void Store_RoleUpdate(int client, int weapon = -2, bool rescan = false)
{
	if(!StoreItems || !Store_RolesEnabled())
		return;
	
	if(weapon == -2)
		weapon = GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon");
	
	int role, sub, extra, source;
	bool addon;
	if(weapon > MaxClients && weapon < MAXENTITIES && StoreWeapon[weapon] > 0 && Store_RoleStillEquipped(client, StoreWeapon[weapon]))
	{
		source = StoreWeapon[weapon];
		role = Store_RoleOfOwned(client, source, sub, extra, addon);
		if(addon)
			role = ROLE_NONE;
	}

	if(!role && ClientRoleItem[client] > 0)
	{
		source = ClientRoleItem[client];
		if(Store_RoleStillEquipped(client, source))
		{
			role = Store_RoleOfOwned(client, source, sub, extra, addon);
			if(addon)
				role = ROLE_NONE;
		}
	}

	if(!role && (rescan || ClientRoleItem[client] > 0))
	{
		source = Store_RoleFirstEquipped(client);
		if(source > 0)
			role = Store_RoleOfOwned(client, source, sub, extra, addon);
	}

	if(role)
	{
		ClientRole[client] = role;
		ClientSubRole[client] = sub;
		ClientRoleExtra[client] = extra;
		ClientRoleItem[client] = source;

		if(!ClientRoleLock[client] || !Store_RoleLocked(client))
			ClientRoleLock[client] = role;
	}
	else
	{
		ClientRole[client] = ROLE_NONE;
		ClientSubRole[client] = SUBROLE_NONE;
		ClientRoleExtra[client] = ROLE_NONE;
		ClientRoleItem[client] = 0;
	}
}

static void Store_RoleCountAll()
{
	for(int i; i < ROLE_MAX; i++)
	{
		RoleCountRole[i] = 0;
	}

	for(int i; i < SUBROLE_MAX; i++)
	{
		RoleCountSub[i] = 0;
	}

	for(int client = 1; client <= MaxClients; client++)
	{
		if(!ClientRole[client] || !IsClientInGame(client) || GetClientTeam(client) != 2)
			continue;
		
		RoleCountRole[ClientRole[client]]++;
		if(ClientRoleExtra[client] && ClientRoleExtra[client] != ClientRole[client])
			RoleCountRole[ClientRoleExtra[client]]++;
		
		RoleCountSub[ClientSubRole[client]]++;
	}
}

static bool Store_RoleAllows(int client, Item item, bool locked, int role)
{
	if(!locked || item.Owned[client])
		return true;
	
	if(item.ItemInfos)
	{
		if(StarterCashMode[client] && Level[client] < ROLE_UNLOCK_LEVEL && item.RoleMask == (1 << ROLE_RANGED_TANK))
			return false;
		
		if(item.RoleOpenStage && StarterCashMode[client] && !Store_RoleBelowUnlock(client))
			return true;

		if(!role || !item.RoleMask)
			return true;
		
		return view_as<bool>(item.RoleMask & (1 << role));
	}

	if(!role)
		return true;
	
	return view_as<bool>(item.CatRoleMask & (1 | (1 << role)));
}

static bool Store_RoleBelowUnlock(int client)
{
	return (Level[client] < ROLE_UNLOCK_LEVEL && Store_RoleLocked(client));
}

static bool Store_RoleSellFirst(int client, int index, Item item)
{
	static ItemInfo info;

	if(!item.ItemInfos || item.Owned[client] || !Store_RoleLocked(client))
		return false;
	
	item.GetItemInfo(0, info);
	if(!Store_RoleDefines(item, info))
		return false;
	
	int other = Store_RoleOwnedDefiner(client, index);
	if(other == -1)
		return false;
	
	if(info.Role == ROLE_HEALER && Store_RoleOfOwned(client, other) == ROLE_HEALER)
		return false;
	
	return true;
}

static bool Store_RoleCanBuy(int client, int index, Item item)
{
	if(!Store_RolesEnabled())
		return true;
	
	if(!Store_RoleAllows(client, item, Store_RoleLocked(client), ClientRoleLock[client]) || Store_RoleSellFirst(client, index, item))
	{
		return false;
	}
	return true;
}

static void Store_RoleOnBuy(int client, int index, Item item, const ItemInfo info)
{
	if(!Store_RolesEnabled() || item.ChildKit || item.RoleAddon || info.Role == ROLE_NONE)
		return;
	
	ClientRole[client] = info.Role;
	ClientSubRole[client] = info.SubRole;
	ClientRoleExtra[client] = item.RoleCountExtra;
	ClientRoleItem[client] = index;

	RoleWeaponNode[client] = 0;

	if(!ClientRoleLock[client] || StarterCashMode[client] || !Store_RoleLocked(client))
		ClientRoleLock[client] = info.Role;
	
	RequestFrame(Store_RoleAutoEquip, GetClientUserId(client));
}

static void Store_RoleAutoEquip(int userid)
{
	int client = GetClientOfUserId(userid);
	if(!client || !StoreItems || !IsClientInGame(client) || !ClientRole[client])
		return;
	
	static Item item;
	static ItemInfo info;

	int role = ClientRole[client];
	int length = StoreItems.Length;
	for(int i; i < length; i++)
	{
		StoreItems.GetArray(i, item);
		if(item.RoleAutoEquip != role || !item.ItemInfos || item.Owned[client] || item.Hidden)
			continue;
		
		item.GetItemInfo(0, info);
		if(info.Cost > 0)
			continue;
		
		RoleAutoEquipBuy = true;
		Store_TryToBuyItem(client, i, false);
		RoleAutoEquipBuy = false;
	}
}

static void Store_RoleStarterScan(int client)
{
	static Item item;
	static ItemInfo info;

	RoleStarterDefiner = -1;
	RoleStarterKit = false;
	RoleStarterRole = ROLE_NONE;
	RoleStarterReopen = false;

	int length = StoreItems.Length;
	for(int i; i < length; i++)
	{
		StoreItems.GetArray(i, item);
		if(!item.ItemInfos || !item.Owned[client] || item.RoleStage == ROLESTAGE_UPGRADE)
			continue;
		
		if(item.Hidden || item.ChildKit || item.RoleAddon)
			continue;
		
		item.GetItemInfo(0, info);
		if(info.Role)
		{
			RoleStarterDefiner = i;
			RoleStarterKit = item.ParentKit;
			RoleStarterRole = info.Role;
			break;
		}
	}

	ClientRoleLock[client] = RoleStarterRole;

	if(RoleStarterDefiner != -1)
	{
		RoleSkipNode[client] = 0;

		if(RoleWeaponNode[client])
		{
			RoleStarterReopen = true;
			RoleGearPhase[client] = false;
		}
	}
	else
	{
		RoleWeaponNode[client] = 0;
		if(RoleSkipNode[client])
		{
			RoleStarterRole = Store_RoleNodeRole(RoleSkipNode[client]);
			if(!RoleStarterRole)
				RoleSkipNode[client] = 0;
		}
	}

	if(!RoleStarterRole || RoleStarterReopen)
	{
		RoleGearPhase[client] = false;
		RoleStepHold[client] = false;
	}
	
	RoleStarterGear = RoleGearPhase[client];
}

static int Store_RoleStarterStage()
{
	if(RoleStarterRole == ROLE_NONE || RoleStarterReopen)
		return 0;
	
	if(RoleStarterKit)
		return 3;
	
	return RoleStarterGear ? 2 : 1;
}

static int Store_RoleProgressEntry(int client, int section)
{
	if(section == -1)
		return 3;
	
	if(!Store_RoleIsNode(section))
		return 0;
	
	bool held = Store_RoleBelowUnlock(client);
	int node = ROLEMENU_FIRST - section;
	switch(node)
	{
		case RNODE_STAGE:
		{
			if(Store_RoleStarterStage() != 1)
				return 0;
			
			return (held && !RoleStepHold[client]) ? 8 : 2;
		}
		case RNODE_KITS:
		{
			return 4;
		}
		case RNODE_RANGED, RNODE_MELEE, RNODE_MAGE:
		{
			return 5;
		}
	}

	if(RoleStarterReopen && node == RoleWeaponNode[client])
		return Store_RoleNodeRole(node) ? 1 : 9;
	
	if(!Store_RoleNodeRole(node))
		return 0;
	
	return held ? 7 : 1;
}

static void Store_RoleAddProgress(Menu menu, int client, int kind)
{
	char buffer[128];
	switch(kind)
	{
		case 2:
		{
			Format(buffer, sizeof(buffer), "%T\n \n%T", "Store Role Progress Gear", client, "Store Role Pick Upgrades", client);
			menu.AddItem("-28", buffer);
		}
		case 3:
		{
			Format(buffer, sizeof(buffer), "%T", "Store Role Hint Role", client);
			menu.AddItem("-29", buffer, ITEMDRAW_DISABLED);
		}
		case 4:
		{
			Format(buffer, sizeof(buffer), "%T", "Store Role Hint Kit", client);
			menu.AddItem("-29", buffer, ITEMDRAW_DISABLED);
		}
		case 5:
		{
			Format(buffer, sizeof(buffer), "%T", "Store Role Hint Sub Role", client);
			menu.AddItem("-29", buffer, ITEMDRAW_DISABLED);
		}
		case 7:
		{
			Format(buffer, sizeof(buffer), "%T", "Store Role Pick Weapon", client);
			menu.AddItem("-29", buffer, ITEMDRAW_DISABLED);
		}
		case 8:
		{
			Format(buffer, sizeof(buffer), "%T", "Store Role Pick Upgrades", client);
			menu.AddItem("-29", buffer, ITEMDRAW_DISABLED);
		}
		case 9:
		{
			Format(buffer, sizeof(buffer), "%T\n ", "Store Role Progress Upgrades", client);
			menu.AddItem("-27", buffer);
		}
		default:
		{
			Format(buffer, sizeof(buffer), "%T\n \n%T", "Store Role Progress Upgrades", client, "Store Role Pick Weapon", client);
			menu.AddItem("-27", buffer);
		}
	}
}

static void Store_RoleAddExit(Menu menu, int client, int section, const char[] label)
{
	if(Store_RoleIsNode(section) && (ROLEMENU_FIRST - section) == RNODE_STAGE && Store_RoleStarterStage() == 2)
	{
		char buffer[128];
		Format(buffer, sizeof(buffer), "%T\n \n%T", "Confirm Loadout", client, "Store Role Pick Gear", client);
		menu.AddItem("-26", buffer);
		return;
	}

	if(section == -1)
	{
		char buffer[128];
		Format(buffer, sizeof(buffer), "%T\n \n%T", "Confirm Loadout", client, "Store Role Hint Role", client);
		menu.AddItem("-26", buffer);
		return;
	}

	menu.AddItem("-26", label);
}

static void Store_RoleProgress(int client, bool gear)
{
	if(Store_RoleStarterFlow(client))
	{
		bool held = Store_RoleBelowUnlock(client);
		if(gear)
		{
			if(!held || RoleStepHold[client])
				RoleGearPhase[client] = true;
		}
		else
		{
			RoleWeaponNode[client] = 0;

			int node = Store_RoleIsNode(RoleMenuReturn[client]) ? (ROLEMENU_FIRST - RoleMenuReturn[client]) : 0;
			if(node && Store_RoleNodeRole(node) && !held)
			{
				RoleSkipNode[client] = node;
				RoleGearPhase[client] = false;
			}
		}
		RoleStepHold[client] = false;
	}

	LastMenuPage[client] = 0;
	MenuPage(client, ROLEMENU_FIRST - RNODE_STAGE);
}

static void Store_RoleAfterBuy(int client)
{
	RoleStepHold[client] = false;

	Store_RoleStarterScan(client);

	int target = ROLEMENU_FIRST - RNODE_STAGE;
	if(!Store_RoleStarterStage() && Store_RoleIsNode(RoleMenuReturn[client]))
		target = RoleMenuReturn[client];
	
	if(RoleMenuReturn[client] != target)
		LastMenuPage[client] = 0;
	
	MenuPage(client, target);
}

static void Store_RoleSortUpgrades(int client)
{
	static Item item;
	static ItemInfo info;
	static int slot[ROLE_SORT_MAX];
	static int sorted[ROLE_SORT_MAX];
	static int price[ROLE_SORT_MAX];

	if(!RoleOrder)
		RoleOrder = new ArrayList();
	
	RoleOrder.Clear();

	int count;
	int length = StoreItems.Length;
	for(int i; i < length; i++)
	{
		RoleOrder.Push(i);
		if(count >= ROLE_SORT_MAX)
			continue;
		
		StoreItems.GetArray(i, item);
		if(!item.ItemInfos || item.RoleStage != ROLESTAGE_UPGRADE)
			continue;
		
		item.GetItemInfo(0, info);
		ItemCost(client, item, info.Cost);

		int pos = count;
		while(pos > 0 && price[pos - 1] > info.Cost)
		{
			price[pos] = price[pos - 1];
			sorted[pos] = sorted[pos - 1];
			pos--;
		}

		price[pos] = info.Cost;
		sorted[pos] = i;
		slot[count++] = i;
	}

	for(int i; i < count; i++)
	{
		RoleOrder.Set(slot[i], sorted[i]);
	}

	if(Store_RoleStarterStage() < 2)
		return;
	
	int front;
	for(int pos; pos < length; pos++)
	{
		int moved = RoleOrder.Get(pos);
		StoreItems.GetArray(moved, item);
		if(!item.ItemInfos)
			continue;

		if(item.RoleOpenStage != ROLESTAGE_GEAR && (item.RoleStage != ROLESTAGE_GEAR || item.WhiteOut != WHITEOUT_ENABLE))
			continue;
		
		if(pos != front)
		{
			RoleOrder.Erase(pos);
			RoleOrder.ShiftUp(front);
			RoleOrder.Set(front, moved);
		}
		front++;
	}
}

static bool Store_RoleCanAffordEnhance(int client, int cash)
{
	static Item item;
	static ItemInfo info;

	int weapon = GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon");
	if(weapon <= MaxClients || weapon >= MAXENTITIES)
		return false;
	
	int index = StoreWeapon[weapon];
	if(index <= 0 || index >= StoreItems.Length)
		return false;
	
	StoreItems.GetArray(index, item);
	int owned = item.Owned[client];
	if(owned < 1 || !item.GetItemInfo(owned - 1, info) || info.PackBranches < 1)
		return false;
	
	int skip = info.PackSkip;
	int count = info.PackBranches + skip;
	for(int i = skip; i < count; i++)
	{
		if(!item.GetItemInfo(owned + i, info) || !info.Cost)
			continue;
		
		int cost = info.Cost;
		ItemCostPap(item, cost);
		if(cost > 0 && cost <= 900000 && cost <= cash)
			return true;
	}
	return false;
}

static int Store_RoleCheckSection(int client, int section, bool roleFlow)
{
	if(section >= 0)
	{
		if(roleFlow && section < StoreItems.Length)
		{
			static Item item;
			StoreItems.GetArray(section, item);
			if(!item.ItemInfos && item.RoleReplaced)
				return -1;
		}
		return section;
	}

	if(Store_RoleIsNode(section))
	{
		if(!roleFlow)
			return -1;
		
		int stage = Store_RoleStarterStage();
		if(RoleStarterReopen)
			return (ROLEMENU_FIRST - RoleWeaponNode[client]);
		
		if((ROLEMENU_FIRST - section) == RNODE_STAGE)
			return stage ? section : -1;
		
		if(stage)
			return (ROLEMENU_FIRST - RNODE_STAGE);
		
		if((ROLEMENU_FIRST - section) == RNODE_TANK_RANGED && Store_RoleBelowUnlock(client))
			return (ROLEMENU_FIRST - RNODE_RANGED);
		
		return section;
	}

	if(Store_RoleIsSubList(section))
	{
		if(roleFlow || NPCOnly[client] || UsingChoosenTags[client])
			return -1;
		
		int cat = (ROLESUB_FIRST - section) / 4;
		if(cat >= StoreItems.Length)
			return -1;
		
		static Item category;
		StoreItems.GetArray(cat, category);
		if(category.ItemInfos || !category.RoleMenu)
			return -1;
		
		if(Store_RoleClassic(client) || b_SkipSubRoles[client] || (!((ROLESUB_FIRST - section) % 4) && Store_RoleLocked(client)))
			return cat;
	}
	return section;
}

static int Store_RoleOpenSection(int client)
{
	RoleMenuReturn[client] = 0;
	if(Store_RoleStarterFlow(client) && !AutoLoadouts_IsClientUsing(client) && (RoleSkipNode[client] || Store_RoleOwnedDefiner(client) != -1))
		return (ROLEMENU_FIRST - RNODE_STAGE);
	
	return -1;
}

static void Store_RoleBeginList(int client, int section, bool roleFlow)
{
	RoleListLocked = Store_RoleLocked(client);
	RoleListRole = ClientRoleLock[client];
	RoleListNode = 0;
	RoleListMenu = ROLEMENU_NONE;
	RoleListCat = -1;
	RoleListSub = 0;
	RoleListAll = false;
	RoleListCanBuy = false;
	RoleListUpgradeLeft = false;
	RoleSaleCount = 0;
	RoleMenuReturn[client] = 0;
	Store_RoleCountAll();

	if(NPCOnly[client] || UsingChoosenTags[client])
		return;
	
	if(roleFlow)
	{
		if(Store_RoleIsNode(section))
		{
			RoleListNode = ROLEMENU_FIRST - section;
			RoleMenuReturn[client] = section;
		}
		return;
	}

	if(Store_RoleClassic(client))
		return;

	if(b_SkipSubRoles[client])
		return;
	
	int cat = section;
	if(Store_RoleIsSubList(section))
	{
		cat = (ROLESUB_FIRST - section) / 4;
		RoleListSub = (ROLESUB_FIRST - section) % 4;
		RoleListAll = !RoleListSub;
		RoleMenuReturn[client] = section;
	}

	if(cat >= 0 && cat < StoreItems.Length)
	{
		static Item category;
		StoreItems.GetArray(cat, category);
		if(!category.ItemInfos && category.RoleMenu)
		{
			RoleListMenu = category.RoleMenu;
			RoleListCat = cat;
		}
	}
}

static int Store_RoleMenuEntries()
{
	if(!RoleListLocked || !RoleListRole)
		return 3;
	
	int dps, tank;
	Store_RoleMenuRoles(RoleListMenu, dps, tank);
	return (RoleListRole == dps) ? 1 : 0;
}

static void Store_RoleListKey(int client, Item item, ItemInfo info, int &role, int &sub)
{
	role = info.Role;
	sub = info.SubRole;
	if(item.Owned[client] > 1 && !item.ParentKit)
	{
		static ItemInfo owned;
		if(item.GetItemInfo(item.Owned[client] - 1, owned))
		{
			role = owned.Role;
			sub = owned.SubRole;
		}
	}
	else if(item.RoleMulti && !item.Owned[client] && RoleListLocked && RoleListRole && role != RoleListRole && (item.RoleMask & (1 << RoleListRole)))
	{
		static ItemInfo other;
		int levels = item.ItemInfos.Length;
		for(int a = 1; a < levels; a++)
		{
			item.ItemInfos.GetArray(a, other);
			if(other.Role == RoleListRole)
			{
				role = other.Role;
				sub = other.SubRole;
				break;
			}
		}
	}
}

static int Store_RoleSubOf(int client, Item item, ItemInfo info)
{
	int role, sub;
	Store_RoleListKey(client, item, info, role, sub);
	if(!role)
		return 0;
	
	int dps, tank;
	Store_RoleMenuRoles(RoleListMenu, dps, tank);
	if(role == tank)
		return 3;
	
	if(role == dps)
	{
		if(sub == SUBROLE_SINGLE)
			return 1;
		
		if(sub == SUBROLE_AOE)
			return 2;
	}
	return 0;
}

static int Store_RoleStageOf(int client, Item item, bool &opened)
{
	opened = false;
	if(item.RoleOpenStage && !Store_RoleBelowUnlock(client) && !AutoLoadouts_IsClientUsing(client) && (!item.RoleAutoEquip || item.RoleAutoEquip != RoleStarterRole))
	{
		opened = true;
		return item.RoleOpenStage;
	}
	return item.RoleStage;
}

static bool Store_RoleFreeGearLeft(int client)
{
	static Item item;
	static ItemInfo info;

	if(Store_RoleBelowUnlock(client))
		return false;
	
	int length = StoreItems.Length;
	for(int i; i < length; i++)
	{
		StoreItems.GetArray(i, item);
		if(item.RoleOpenStage != ROLESTAGE_GEAR || !item.ItemInfos || item.Owned[client] || item.Hidden)
			continue;
		
		bool opened;
		if(Store_RoleStageOf(client, item, opened) != ROLESTAGE_GEAR)
			continue;
		
		item.GetItemInfo(0, info);
		if(info.Cost <= 0)
			return true;
	}
	return false;
}

static bool Store_RoleNodeListsItem(int client, int index, Item item, ItemInfo info)
{
	if(!item.ItemInfos)
		return false;
	
	bool addon = (item.RoleAddon && !item.ParentKit && !item.ChildKit);

	if(RoleListNode == RNODE_STAGE)
	{
		bool opened;
		int stage = Store_RoleStageOf(client, item, opened);
		switch(Store_RoleStarterStage())
		{
			case 1:
			{
				if(stage == ROLESTAGE_UPGRADE)
					return (opened || item.Owned[client] > 0 || !item.RoleMask || (item.RoleMask & (1 << RoleStarterRole)));
			}
			case 2:
			{
				if(stage == ROLESTAGE_GEAR)
					return (opened || item.Owned[client] > 0 || !item.RoleMask || (item.RoleMask & (1 << RoleStarterRole)));
			}
			case 3:
			{
				if(stage == ROLESTAGE_GEAR)
					return (opened || item.Owned[client] > 0 || !item.RoleMask || (item.RoleMask & (1 << RoleStarterRole)));

				if(stage == ROLESTAGE_UPGRADE)
					return !item.RoleMask;
			}
		}
		return false;
	}

	int mask, sub;
	bool kits;
	if(!Store_RoleNodeFilter(RoleListNode, mask, sub, kits))
		return false;
	
	if(!item.RoleReplaced)
		return false;
	
	if(addon)
		return (!kits && (item.RoleMask & mask) != 0);
	
	if(item.ParentKit != kits || !Store_RoleDefines(item, info))
		return false;
	
	if(!(mask & (1 << info.Role)))
		return false;
	
	return (!sub || info.SubRole == sub);
}

static int Store_RoleAddonLists(Item item)
{
	if(!RoleListMenu || !item.RoleAddon || !item.ItemInfos || item.ParentKit || item.ChildKit)
		return 0;
	
	int dps, tank;
	Store_RoleMenuRoles(RoleListMenu, dps, tank);

	int lists;
	if(item.RoleMask & (1 << dps))
		lists |= 1;
	
	if(item.RoleMask & (1 << tank))
		lists |= 2;
	
	return lists;
}

static bool Store_RoleInSubList(int client, Item item, ItemInfo info, int list)
{
	int lists = Store_RoleAddonLists(item);
	if(lists)
		return view_as<bool>(lists & (list == 3 ? 2 : 1));

	return (Store_RoleSubOf(client, item, info) == list);
}

static bool Store_RoleListsItem(int client, int section, int index, Item item, ItemInfo info, bool roleFlow)
{
	if(!Store_RolesEnabled())
		return (item.Section == section);
	
	if(RoleListNode)
		return Store_RoleNodeListsItem(client, index, item, info);
	
	if(RoleListAll)
		return (RoleListCat >= 0 && item.Section == RoleListCat);
	
	if(RoleListSub)
	{
		if(item.Section != RoleListCat || !item.ItemInfos)
			return false;

		return Store_RoleInSubList(client, item, info, RoleListSub);
	}

	if(item.Section != section)
		return false;
	
	if(roleFlow)
		return !(section == -1 && item.RoleReplaced);
	
	if(RoleListMenu && item.ItemInfos)
	{
		int entries = Store_RoleMenuEntries();
		int sub = Store_RoleSubOf(client, item, info);
		if(sub && (entries & (sub == 3 ? 2 : 1)))
			return false;
		
		if(Store_RoleAddonLists(item) & entries)
			return false;
	}
	return true;
}

static void Store_RoleAddEntry(Menu menu, int client, int section, const char[] phrase, int count, int style = ITEMDRAW_DEFAULT, int sale = 0)
{
	char data[16], buffer[96];
	IntToString(section, data, sizeof(data));
	Format(buffer, sizeof(buffer), "%T", phrase, client);
	if(count >= 0)
		Store_RoleAppendCount(client, count, buffer, sizeof(buffer));

	Store_RoleAppendSale(sale, buffer, sizeof(buffer));
	menu.AddItem(data, buffer, style);
}

static void Store_RoleCountText(int client, int count, char[] buffer, int length)
{
	Format(buffer, length, "%T", count == 1 ? "Store Role Player Count One" : "Store Role Player Count", client, count);
}

static void Store_RoleAppendCount(int client, int count, char[] buffer, int length)
{
	char players[32];
	Store_RoleCountText(client, count, players, sizeof(players));
	Format(buffer, length, "%s %s", buffer, players);
}

static void Store_RoleAppendSale(int mark, char[] buffer, int length)
{
	if(mark > 1)
	{
		StrCat(buffer, length, " {$$}");
	}
	else if(mark == 1)
	{
		StrCat(buffer, length, " {$}");
	}
}

static void Store_RoleSaleScan(int client, int clientLevel)
{
	static Item item;
	static Item up;

	RoleSaleCount = 0;

	int unlock = Rogue_UnlockStore();
	bool alive = IsEntityAlive(client);
	int length = StoreItems.Length;
	for(int i; i < length && RoleSaleCount < ROLE_SALE_MAX; i++)
	{
		StoreItems.GetArray(i, item);
		if(!item.ItemInfos || (!item.NPCSeller && item.NPCSeller_WaveStart <= 0))
			continue;

		int mark = 1;
		if(unlock)
		{
			if(item.NPCSeller_WaveStart <= 0 && item.NPCSeller_Discount >= 1.0)
				continue;
		}
		else if(item.NPCSeller_WaveStart > 0 || item.NPCSeller_Discount < 0.71)
		{
			mark = 2;
		}

		if(item.BoughtBefore[client] || item.Level > clientLevel || item.NPCWeapon > 9)
			continue;

		if(item.GregOnlySell && !item.Owned[client])
			continue;

		if(item.ViewTeutonOnly == VIEW_TEUTON_ONLY && alive)
			continue;

		if(item.ViewTeutonOnly == VIEW_TEUTON_EXCEPTION && !alive)
			continue;

		if(item.GiftId != -1 && !Items_HasIdItem(client, item.GiftId))
			continue;

		if(!Store_RoleAllows(client, item, RoleListLocked, RoleListRole))
			continue;

		RoleSaleItem[RoleSaleCount] = i;
		RoleSaleMark[RoleSaleCount] = mark;

		int parent = item.Section;
		for(int a; a < ROLE_SALE_DEPTH; a++)
		{
			RoleSaleUp[RoleSaleCount][a] = parent;
			if(parent < 0)
				continue;

			StoreItems.GetArray(parent, up);
			parent = up.Section;
		}
		RoleSaleCount++;
	}
}

static int Store_RoleSaleBelow(int category)
{
	int mark;
	for(int n; n < RoleSaleCount; n++)
	{
		if(RoleSaleMark[n] <= mark)
			continue;

		for(int a; a < ROLE_SALE_DEPTH; a++)
		{
			if(RoleSaleUp[n][a] == category)
			{
				mark = RoleSaleMark[n];
				break;
			}
		}
	}
	return mark;
}

static int Store_RoleSaleInList(int client, int list)
{
	static Item item;
	static ItemInfo info;

	int mark;
	for(int n; n < RoleSaleCount; n++)
	{
		if(RoleSaleMark[n] <= mark || RoleSaleUp[n][0] != RoleListCat)
			continue;

		if(list)
		{
			StoreItems.GetArray(RoleSaleItem[n], item);
			item.GetItemInfo(0, info);
			if(!Store_RoleInSubList(client, item, info, list))
				continue;
		}
		mark = RoleSaleMark[n];
	}
	return mark;
}

static void Store_RoleOpenGrigori(int client)
{
	if(StoreItems && !IsVoteInProgress() && !Waves_CallVote(client))
	{
		RoleNpcReturn[client] = RoleNpcFrom[client] + 2;
		NPCOnly[client] = 1;
		LastMenuPage[client] = 0;
		MenuPage(client, -1);
	}
}

static int Store_RoleMenuCount(int kind)
{
	int dps, tank;
	Store_RoleMenuRoles(kind, dps, tank);
	return RoleCountRole[dps] + RoleCountRole[tank];
}

bool Store_RoleCountRefresh()
{
	if(!Store_RolesEnabled())
		return false;

	Store_RoleCountAll();
	return true;
}

int Store_RoleCountOf(int role)
{
	return RoleCountRole[role];
}

static bool Store_RoleAddEntries(Menu menu, int client, int section, bool roleFlow)
{
	if(NPCOnly[client] || UsingChoosenTags[client])
		return false;
	
	if(!roleFlow)
	{
		if(!RoleListMenu || RoleListSub || RoleListAll)
			return false;
		
		int entries = Store_RoleMenuEntries();
		if(!entries)
			return false;
		
		int base = ROLESUB_FIRST - (RoleListCat * 4);
		if(!RoleListLocked && RoleListCat > 0)
			Store_RoleAddEntry(menu, client, base, "Store Role All Weapons", -1, ITEMDRAW_DEFAULT, Store_RoleSaleInList(client, 0));
		
		if(entries & 1)
		{
			Store_RoleAddEntry(menu, client, base - 1, "Store Role Single Target DPS", RoleCountSub[SUBROLE_SINGLE], ITEMDRAW_DEFAULT, Store_RoleSaleInList(client, 1));
			Store_RoleAddEntry(menu, client, base - 2, "Store Role AOE DPS", RoleCountSub[SUBROLE_AOE], ITEMDRAW_DEFAULT, Store_RoleSaleInList(client, 2));
		}

		if(entries & 2)
		{
			switch(RoleListMenu)
			{
				case ROLEMENU_RANGED:
				{
					Store_RoleAddEntry(menu, client, base - 3, "Store Role Ranged Tank", RoleCountRole[ROLE_RANGED_TANK], ITEMDRAW_DEFAULT, Store_RoleSaleInList(client, 3));
				}
				case ROLEMENU_MELEE:
				{
					Store_RoleAddEntry(menu, client, base - 3, "Store Role Melee Tank", RoleCountRole[ROLE_MELEE_TANK], ITEMDRAW_DEFAULT, Store_RoleSaleInList(client, 3));
				}
				case ROLEMENU_MAGE:
				{
					Store_RoleAddEntry(menu, client, base - 3, "Store Role Mage Tank", RoleCountRole[ROLE_MAGE_TANK], ITEMDRAW_DEFAULT, Store_RoleSaleInList(client, 3));
				}
			}
		}
		return true;
	}

	int style = ITEMDRAW_DEFAULT;
	if(Level[client] < STARTER_WEAPON_LEVEL && (IsClientInBuyTutorial(client) || AutoLoadouts_IsClientUsing(client)))
		style = ITEMDRAW_DISABLED;
	
	int dps = RoleCountRole[ROLE_RANGED_DPS] + RoleCountRole[ROLE_MELEE_DPS];
	int tank = RoleCountRole[ROLE_MELEE_TANK] + RoleCountRole[ROLE_RANGED_TANK] + RoleCountRole[ROLE_MAGE_TANK];
	if(section == -1)
	{
		Store_RoleAddEntry(menu, client, ROLEMENU_FIRST - RNODE_RANGED, "Store Role Ranged", Store_RoleMenuCount(ROLEMENU_RANGED), style);
		Store_RoleAddEntry(menu, client, ROLEMENU_FIRST - RNODE_MELEE, "Store Role Melee", Store_RoleMenuCount(ROLEMENU_MELEE), style);
		Store_RoleAddEntry(menu, client, ROLEMENU_FIRST - RNODE_HEALER, "Store Role Healer", RoleCountRole[ROLE_HEALER], style);
		Store_RoleAddEntry(menu, client, ROLEMENU_FIRST - RNODE_BUILDER, "Store Role Builder", RoleCountRole[ROLE_BUILDER], style);
		Store_RoleAddEntry(menu, client, ROLEMENU_FIRST - RNODE_MAGE, "Store Role Mage", Store_RoleMenuCount(ROLEMENU_MAGE), style);
		Store_RoleAddEntry(menu, client, ROLEMENU_FIRST - RNODE_KITS, "Store Role Weapon Kits", -1, style);
		Store_RoleAddEntry(menu, client, -22, "Store Role Loadouts", -1);
		return true;
	}

	if(!Store_RoleIsNode(section))
		return false;
	
	switch(ROLEMENU_FIRST - section)
	{
		case RNODE_RANGED:
		{
			Store_RoleAddEntry(menu, client, ROLEMENU_FIRST - RNODE_DPS_RANGED_ST, "Store Role Single Target DPS", RoleCountSub[SUBROLE_SINGLE], style);
			Store_RoleAddEntry(menu, client, ROLEMENU_FIRST - RNODE_DPS_RANGED_AOE, "Store Role AOE DPS", RoleCountSub[SUBROLE_AOE], style);
			if(!Store_RoleBelowUnlock(client))
				Store_RoleAddEntry(menu, client, ROLEMENU_FIRST - RNODE_TANK_RANGED, "Store Role Ranged Tank", RoleCountRole[ROLE_RANGED_TANK], style);
		}
		case RNODE_MELEE:
		{
			Store_RoleAddEntry(menu, client, ROLEMENU_FIRST - RNODE_DPS_MELEE_ST, "Store Role Single Target DPS", RoleCountSub[SUBROLE_SINGLE], style);
			Store_RoleAddEntry(menu, client, ROLEMENU_FIRST - RNODE_DPS_MELEE_AOE, "Store Role AOE DPS", RoleCountSub[SUBROLE_AOE], style);
			Store_RoleAddEntry(menu, client, ROLEMENU_FIRST - RNODE_TANK_MELEE, "Store Role Melee Tank", RoleCountRole[ROLE_MELEE_TANK], style);
		}
		case RNODE_MAGE:
		{
			Store_RoleAddEntry(menu, client, ROLEMENU_FIRST - RNODE_MAGE_ST, "Store Role Single Target DPS", RoleCountSub[SUBROLE_SINGLE], style);
			Store_RoleAddEntry(menu, client, ROLEMENU_FIRST - RNODE_MAGE_AOE, "Store Role AOE DPS", RoleCountSub[SUBROLE_AOE], style);
		}
		case RNODE_KITS:
		{
			Store_RoleAddEntry(menu, client, ROLEMENU_FIRST - RNODE_KITS_DPS, "Store Role DPS", dps, style);
			Store_RoleAddEntry(menu, client, ROLEMENU_FIRST - RNODE_KITS_TANK, "Store Role Tank", tank, style);
			Store_RoleAddEntry(menu, client, ROLEMENU_FIRST - RNODE_KITS_HEALER, "Store Role Healer", RoleCountRole[ROLE_HEALER], style);
			Store_RoleAddEntry(menu, client, ROLEMENU_FIRST - RNODE_KITS_BUILDER, "Store Role Builder", RoleCountRole[ROLE_BUILDER], style);
			Store_RoleAddEntry(menu, client, ROLEMENU_FIRST - RNODE_KITS_MAGE, "Store Role Mage", RoleCountRole[ROLE_MAGE], style);
		}
		default:
		{
			return false;
		}
	}
	return true;
}

static int Store_RoleNodeOfItem(int index)
{
	static Item item;
	static ItemInfo info;

	if(index < 0 || index >= StoreItems.Length)
		return 0;
	
	StoreItems.GetArray(index, item);
	if(!item.ItemInfos || !item.GetItemInfo(0, info) || info.Role == ROLE_NONE)
		return 0;
	
	int mask, sub;
	bool kits;
	for(int node = 1; node < RNODE_MAX; node++)
	{
		if(!Store_RoleNodeFilter(node, mask, sub, kits))
			continue;
		
		if(kits == item.ParentKit && (mask & (1 << info.Role)) && (!sub || info.SubRole == sub))
			return node;
	}
	return 0;
}

static bool Store_RoleSellStep(int client, int step)
{
	static Item item;
	static ItemInfo info;

	int sold;
	bool left;
	int length = StoreItems.Length;
	for(int i; i < length; i++)
	{
		StoreItems.GetArray(i, item);
		if(!item.ItemInfos || !item.Owned[client] || item.Hidden || item.ChildKit)
			continue;
		
		bool opened;
		int stage = Store_RoleStageOf(client, item, opened);
		bool part = false;
		switch(step)
		{
			case 0:
			{
				item.GetItemInfo(0, info);
				part = (item.RoleStage != ROLESTAGE_UPGRADE && (item.RoleAddon || info.Role != ROLE_NONE));
			}
			case 1:
			{
				part = (stage == ROLESTAGE_UPGRADE);
			}
			case 2:
			{
				part = (stage == ROLESTAGE_GEAR);
			}
			case 3:
			{
				part = (stage == ROLESTAGE_UPGRADE || stage == ROLESTAGE_GEAR);
			}
		}

		if(!part)
			continue;
		
		for(int tries; tries < 2 && item.Owned[client]; tries++)
		{
			TryAndSellOrUnequipItem(i, item, client, false, false, true);
			StoreItems.GetArray(i, item);
		}

		if(item.Owned[client])
		{
			left = true;
		}
		else
		{
			sold++;
		}
	}

	if(sold)
	{
		Store_ApplyAttribs(client);
		Store_GiveAll(client, GetClientHealth(client));
		ClientCommand(client, "playgamesound \"mvm/mvm_money_pickup.wav\"");
	}

	if(left)
		ClientCommand(client, "playgamesound items/medshotno1.wav");
	
	return !left;
}

static bool Store_RoleStepBack(int client, int node, int &back)
{
	Store_RoleStarterScan(client);
	int stage = Store_RoleStarterStage();

	if(node == RNODE_STAGE)
	{
		if(!stage)
			return false;
		
		int weapon = RoleStarterDefiner;
		back = ROLEMENU_FIRST - RNODE_STAGE;
		if(!Store_RoleSellStep(client, stage))
			return true;
		
		CurrentMenuPage[client] = 0;
		LastMenuPage[client] = 0;
		if(stage == 2)
		{
			RoleGearPhase[client] = false;
			RoleStepHold[client] = true;
			return true;
		}

		RoleStepHold[client] = false;
		if(weapon == -1)
		{
			back = RoleSkipNode[client] ? (ROLEMENU_FIRST - RoleSkipNode[client]) : -1;
			RoleSkipNode[client] = 0;
			return true;
		}

		int page = Store_RoleNodeOfItem(weapon);
		if(page)
		{
			RoleWeaponNode[client] = page;
			back = ROLEMENU_FIRST - page;
			return true;
		}

		if(Store_RoleSellStep(client, 0))
			back = -1;
		
		return true;
	}

	int mask, sub;
	bool kits;
	if(!Store_RoleNodeFilter(node, mask, sub, kits))
		return false;
	
	if(!Store_RoleSellStep(client, 0))
	{
		back = ROLEMENU_FIRST - node;
		return true;
	}

	RoleWeaponNode[client] = 0;
	return false;
}

static bool Store_RoleBackSection(int client, int section, int &back)
{
	if(Store_RoleIsNode(section))
	{
		int node = ROLEMENU_FIRST - section;

		if(Store_RoleStarterFlow(client) && Store_RoleStepBack(client, node, back))
			return true;
		
		if(node == RNODE_STAGE && RoleSkipNode[client])
		{
			back = ROLEMENU_FIRST - RoleSkipNode[client];
			RoleSkipNode[client] = 0;
			return true;
		}

		int parent = Store_RoleNodeParent(node);
		back = parent ? (ROLEMENU_FIRST - parent) : -1;
		return true;
	}

	if(Store_RoleIsSubList(section))
	{
		back = (ROLESUB_FIRST - section) / 4;
		return true;
	}

	if(section >= 0 && section < StoreItems.Length && Store_RolesEnabled())
	{
		static Item item;
		StoreItems.GetArray(section, item);
		if(!item.ItemInfos && item.RoleMenu)
		{
			back = item.Section;
			return true;
		}
	}
	return false;
}

static void Store_RoleTitleLine(int client, char[] buffer, int length)
{
	buffer[0] = 0;

	char group[32], sub[48];
	switch(ClientRole[client])
	{
		case ROLE_RANGED_DPS:
		{
			Format(group, sizeof(group), "%T", "Store Role Name Ranged", client);
		}
		case ROLE_MELEE_DPS:
		{
			Format(group, sizeof(group), "%T", "Store Role Name Melee", client);
		}
		case ROLE_MAGE:
		{
			Format(group, sizeof(group), "%T", "Store Role Name Mage", client);
		}
		case ROLE_RANGED_TANK:
		{
			Format(buffer, length, "\n%T", "Store Role Ranged Tank", client);
			return;
		}
		case ROLE_MELEE_TANK:
		{
			Format(buffer, length, "\n%T", "Store Role Melee Tank", client);
			return;
		}
		case ROLE_MAGE_TANK:
		{
			Format(buffer, length, "\n%T", "Store Role Mage Tank", client);
			return;
		}
		case ROLE_HEALER:
		{
			Format(buffer, length, "\n%T", "Store Role Name Healer", client);
			return;
		}
		case ROLE_BUILDER:
		{
			Format(buffer, length, "\n%T", "Store Role Name Builder", client);
			return;
		}
		default:
		{
			return;
		}
	}

	switch(ClientSubRole[client])
	{
		case SUBROLE_SINGLE:
		{
			Format(sub, sizeof(sub), "%T", "Store Role Single Target DPS", client);
		}
		case SUBROLE_AOE:
		{
			Format(sub, sizeof(sub), "%T", "Store Role AOE DPS", client);
		}
		default:
		{
			Format(buffer, length, "\n%s", group);
			return;
		}
	}

	Format(buffer, length, "\n%T", "Store Role Line", client, group, sub);
}

void Store_LoadoutBegin(int client)
{
	RoleLoadoutPaid[client] = false;
}

void Store_LoadoutEnd(int client)
{
	if(RoleLoadoutPaid[client] && StarterCashMode[client] && Store_RolesEnabled())
	{
		StarterCashMode[client] = false;
	}

	RoleLoadoutPaid[client] = false;
}


static bool Store_RoleClientClass(int client, int &show, int &role, int &sub, int &extra, int &debuff, int &buff)
{
	static Item item;
	static ItemInfo info;

	if(!IsClientInGame(client) || GetClientTeam(client) != 2 || !ClientRole[client])
		return false;
	
	int index = ClientRoleItem[client];
	if(index <= 0 || index >= StoreItems.Length)
		return false;
	
	StoreItems.GetArray(index, item);
	if(!item.ItemInfos)
		return false;
	
	int level = item.Owned[client] - 1;
	if(level < 0)
		level = 0;
	
	if(!item.GetItemInfo(level, info) && !item.GetItemInfo(0, info))
		return false;
	
	show = item.RoleShow;
	role = ClientRole[client];
	sub = ClientSubRole[client];
	extra = ClientRoleExtra[client];
	debuff = info.RoleDebuff;
	buff = info.RoleBuff;
	return true;
}

static void Store_TeamCompScan()
{
	for(int target = 1; target <= MaxClients; target++)
	{
		if(!Store_RoleClientClass(target, TeamCompShow[target], TeamCompRole[target], TeamCompSub[target], TeamCompExtra[target], TeamCompDebuff[target], TeamCompBuff[target]))
			TeamCompShow[target] = -1;
	}
}

static int Store_TeamCompParent(int group)
{
	switch(group)
	{
		case TCOMP_RANGED_ST, TCOMP_RANGED_AOE:
		{
			return TCOMP_RANGED;
		}
		case TCOMP_MELEE_ST, TCOMP_MELEE_AOE:
		{
			return TCOMP_MELEE;
		}
		case TCOMP_TANK_RANGED, TCOMP_TANK_MELEE, TCOMP_TANK_MAGE:
		{
			return TCOMP_TANK;
		}
		case TCOMP_MAGE_ST, TCOMP_MAGE_AOE:
		{
			return TCOMP_MAGE;
		}
		case TCOMP_DEBUFF_VULNERABILITY, TCOMP_DEBUFF_MITIGATION, TCOMP_DEBUFF_CROWD:
		{
			return TCOMP_DEBUFF;
		}
		case TCOMP_BUFF_DPS, TCOMP_BUFF_SURVIVABILITY:
		{
			return TCOMP_BUFF;
		}
	}
	return TCOMP_NONE;
}

static bool Store_TeamCompIs(int target, int role)
{
	return (TeamCompRole[target] == role || TeamCompExtra[target] == role);
}

static bool Store_TeamCompMatch(int group, int target)
{
	switch(group)
	{
		case TCOMP_RANGED:
		{
			return Store_TeamCompIs(target, ROLE_RANGED_DPS);
		}
		case TCOMP_RANGED_ST:
		{
			return (Store_TeamCompIs(target, ROLE_RANGED_DPS) && TeamCompSub[target] == SUBROLE_SINGLE);
		}
		case TCOMP_RANGED_AOE:
		{
			return (Store_TeamCompIs(target, ROLE_RANGED_DPS) && TeamCompSub[target] == SUBROLE_AOE);
		}
		case TCOMP_MELEE:
		{
			return Store_TeamCompIs(target, ROLE_MELEE_DPS);
		}
		case TCOMP_MELEE_ST:
		{
			return (Store_TeamCompIs(target, ROLE_MELEE_DPS) && TeamCompSub[target] == SUBROLE_SINGLE);
		}
		case TCOMP_MELEE_AOE:
		{
			return (Store_TeamCompIs(target, ROLE_MELEE_DPS) && TeamCompSub[target] == SUBROLE_AOE);
		}
		case TCOMP_TANK:
		{
			return (Store_TeamCompIs(target, ROLE_RANGED_TANK) || Store_TeamCompIs(target, ROLE_MELEE_TANK) || Store_TeamCompIs(target, ROLE_MAGE_TANK));
		}
		case TCOMP_TANK_RANGED:
		{
			return Store_TeamCompIs(target, ROLE_RANGED_TANK);
		}
		case TCOMP_TANK_MELEE:
		{
			return Store_TeamCompIs(target, ROLE_MELEE_TANK);
		}
		case TCOMP_TANK_MAGE:
		{
			return Store_TeamCompIs(target, ROLE_MAGE_TANK);
		}
		case TCOMP_HEALER:
		{
			return Store_TeamCompIs(target, ROLE_HEALER);
		}
		case TCOMP_BUILDER:
		{
			return Store_TeamCompIs(target, ROLE_BUILDER);
		}
		case TCOMP_MAGE:
		{
			return Store_TeamCompIs(target, ROLE_MAGE);
		}
		case TCOMP_MAGE_ST:
		{
			return (Store_TeamCompIs(target, ROLE_MAGE) && TeamCompSub[target] == SUBROLE_SINGLE);
		}
		case TCOMP_MAGE_AOE:
		{
			return (Store_TeamCompIs(target, ROLE_MAGE) && TeamCompSub[target] == SUBROLE_AOE);
		}
		case TCOMP_DEBUFF:
		{
			return (TeamCompDebuff[target] != 0);
		}
		case TCOMP_DEBUFF_VULNERABILITY:
		{
			return ((TeamCompDebuff[target] & ROLEDEBUFF_VULNERABILITY) != 0);
		}
		case TCOMP_DEBUFF_MITIGATION:
		{
			return ((TeamCompDebuff[target] & ROLEDEBUFF_MITIGATION) != 0);
		}
		case TCOMP_DEBUFF_CROWD:
		{
			return ((TeamCompDebuff[target] & ROLEDEBUFF_CROWD) != 0);
		}
		case TCOMP_BUFF:
		{
			return (TeamCompBuff[target] != 0);
		}
		case TCOMP_BUFF_DPS:
		{
			return ((TeamCompBuff[target] & ROLEBUFF_DPS) != 0);
		}
		case TCOMP_BUFF_SURVIVABILITY:
		{
			return ((TeamCompBuff[target] & ROLEBUFF_SURVIVABILITY) != 0);
		}
		case TCOMP_ALL_ST:
		{
			return (TeamCompSub[target] == SUBROLE_SINGLE);
		}
		case TCOMP_ALL_AOE:
		{
			return (TeamCompSub[target] == SUBROLE_AOE);
		}
	}
	return false;
}

static int Store_TeamCompCount(int group)
{
	int count;
	for(int target = 1; target <= MaxClients; target++)
	{
		if(TeamCompShow[target] >= 0 && Store_TeamCompMatch(group, target))
			count++;
	}
	return count;
}

static void Store_TeamCompName(int client, int group, char[] buffer, int length)
{
	switch(group)
	{
		case TCOMP_RANGED:
		{
			Format(buffer, length, "%T", "Store Role Ranged", client);
		}
		case TCOMP_MELEE:
		{
			Format(buffer, length, "%T", "Store Role Melee", client);
		}
		case TCOMP_TANK:
		{
			Format(buffer, length, "%T", "Store Role Tank", client);
		}
		case TCOMP_HEALER:
		{
			Format(buffer, length, "%T", "Store Role Healer", client);
		}
		case TCOMP_BUILDER:
		{
			Format(buffer, length, "%T", "Store Role Builder", client);
		}
		case TCOMP_MAGE:
		{
			Format(buffer, length, "%T", "Store Role Mage", client);
		}
		case TCOMP_DEBUFF:
		{
			Format(buffer, length, "%T", "Store Role Debuffer", client);
		}
		case TCOMP_BUFF:
		{
			Format(buffer, length, "%T", "Store Role Buffer", client);
		}
		case TCOMP_RANGED_ST, TCOMP_MELEE_ST, TCOMP_MAGE_ST, TCOMP_ALL_ST:
		{
			Format(buffer, length, "%T", "Store Role Single Target", client);
		}
		case TCOMP_RANGED_AOE, TCOMP_MELEE_AOE, TCOMP_MAGE_AOE, TCOMP_ALL_AOE:
		{
			Format(buffer, length, "%T", "Store Role AOE", client);
		}
		case TCOMP_TANK_RANGED:
		{
			Format(buffer, length, "%T", "Store Role Ranged Tank", client);
		}
		case TCOMP_TANK_MELEE:
		{
			Format(buffer, length, "%T", "Store Role Melee Tank", client);
		}
		case TCOMP_TANK_MAGE:
		{
			Format(buffer, length, "%T", "Store Role Mage Tank", client);
		}
		case TCOMP_DEBUFF_VULNERABILITY:
		{
			Format(buffer, length, "%T", "Store Role Vulnerability", client);
		}
		case TCOMP_DEBUFF_MITIGATION:
		{
			Format(buffer, length, "%T", "Store Role Mitigation", client);
		}
		case TCOMP_DEBUFF_CROWD:
		{
			Format(buffer, length, "%T", "Store Role Crowd Control", client);
		}
		case TCOMP_BUFF_DPS:
		{
			Format(buffer, length, "%T", "Store Role DPS", client);
		}
		case TCOMP_BUFF_SURVIVABILITY:
		{
			Format(buffer, length, "%T", "Store Role Survivability", client);
		}
		default:
		{
			buffer[0] = 0;
		}
	}
}

static void Store_TeamCompWeaponName(int client, int index, char[] buffer, int length)
{
	static Item item;

	buffer[0] = 0;
	if(index < 0 || index >= StoreItems.Length)
		return;
	
	StoreItems.GetArray(index, item);
	TranslateItemName(client, item.Name, _, buffer, length);
}

static void Store_TeamCompTitle(int client, int group, int weapon, char[] buffer, int length)
{
	if(group == TCOMP_NONE)
	{
		Format(buffer, length, "%T\n ", "Team Composition", client);
		return;
	}

	char path[128], name[64];
	Store_TeamCompName(client, group, path, sizeof(path));

	int parent = Store_TeamCompParent(group);
	if(parent != TCOMP_NONE)
	{
		Store_TeamCompName(client, parent, name, sizeof(name));
		Format(path, sizeof(path), "%s > %s", name, path);
	}

	if(weapon >= 0)
	{
		Store_TeamCompWeaponName(client, weapon, name, sizeof(name));
		Format(path, sizeof(path), "%s > %s", path, name);
	}

	Format(buffer, length, "%T\n \n%s\n ", "Team Composition", client, path);
}

#define TCOMP_LIST_MAX	64

static void Store_TeamCompPage(int client, int group)
{
	if(!StoreItems)
		return;
	
	Store_TeamCompScan();
	TeamCompPage[client] = group;
	TeamCompWeapon[client] = -1;

	char title[192], buffer[128], data[16];
	Store_TeamCompTitle(client, group, -1, title, sizeof(title));

	Menu menu = new Menu(Store_TeamCompMenuH);
	menu.SetTitle("%s", title);

	bool leads;
	for(int i = 1; i < TCOMP_MAX; i++)
	{
		if(Store_TeamCompParent(i) != group)
			continue;
		
		leads = true;
		Store_TeamCompName(client, i, buffer, sizeof(buffer));
		Store_RoleAppendCount(client, Store_TeamCompCount(i), buffer, sizeof(buffer));
		IntToString(i, data, sizeof(data));
		menu.AddItem(data, buffer);
	}

	if(!leads)
	{
		int shown[TCOMP_LIST_MAX], amount[TCOMP_LIST_MAX], kinds;
		for(int target = 1; target <= MaxClients; target++)
		{
			if(TeamCompShow[target] < 0 || !Store_TeamCompMatch(group, target))
				continue;
			
			int pos;
			while(pos < kinds && shown[pos] != TeamCompShow[target])
			{
				pos++;
			}

			if(pos == kinds)
			{
				if(kinds >= TCOMP_LIST_MAX)
					continue;
				
				shown[kinds] = TeamCompShow[target];
				amount[kinds] = 0;
				kinds++;
			}
			amount[pos]++;
		}

		for(int a = 1; a < kinds; a++)
		{
			int movedItem = shown[a];
			int movedAmount = amount[a];
			int b = a;
			while(b > 0 && amount[b - 1] < movedAmount)
			{
				shown[b] = shown[b - 1];
				amount[b] = amount[b - 1];
				b--;
			}
			shown[b] = movedItem;
			amount[b] = movedAmount;
		}

		for(int a; a < kinds; a++)
		{
			Store_TeamCompWeaponName(client, shown[a], buffer, sizeof(buffer));
			Store_RoleAppendCount(client, amount[a], buffer, sizeof(buffer));
			Format(data, sizeof(data), "w%d", shown[a]);
			menu.AddItem(data, buffer);
		}

		if(!kinds)
		{
			Format(buffer, sizeof(buffer), "%T", "None", client);
			menu.AddItem("", buffer, ITEMDRAW_DISABLED);
		}
	}

	menu.ExitBackButton = true;
	menu.Display(client, MENU_TIME_FOREVER);
}

static void Store_TeamCompPlayers(int client, int group, int weapon)
{
	if(!StoreItems)
		return;
	
	Store_TeamCompScan();
	TeamCompPage[client] = group;
	TeamCompWeapon[client] = weapon;

	char title[192], buffer[64];
	Store_TeamCompTitle(client, group, weapon, title, sizeof(title));

	Menu menu = new Menu(Store_TeamCompMenuH);
	menu.SetTitle("%s", title);

	bool listed;
	for(int target = 1; target <= MaxClients; target++)
	{
		if(TeamCompShow[target] != weapon || !Store_TeamCompMatch(group, target))
			continue;
		
		GetClientName(target, buffer, sizeof(buffer));
		menu.AddItem("", buffer, ITEMDRAW_DISABLED);
		listed = true;
	}

	if(!listed)
	{
		Format(buffer, sizeof(buffer), "%T", "None", client);
		menu.AddItem("", buffer, ITEMDRAW_DISABLED);
	}

	menu.ExitBackButton = true;
	menu.Display(client, MENU_TIME_FOREVER);
}

public int Store_TeamCompMenuH(Menu menu, MenuAction action, int client, int choice)
{
	switch(action)
	{
		case MenuAction_End:
		{
			delete menu;
		}
		case MenuAction_Cancel:
		{
			if(choice == MenuCancel_ExitBack)
			{
				if(TeamCompWeapon[client] >= 0)
				{
					Store_TeamCompPage(client, TeamCompPage[client]);
				}
				else if(TeamCompPage[client] != TCOMP_NONE)
				{
					Store_TeamCompPage(client, Store_TeamCompParent(TeamCompPage[client]));
				}
				else
				{
					LastMenuPage[client] = 0;
					MenuPage(client, -1);
				}
			}
		}
		case MenuAction_Select:
		{
			char buffer[16];
			menu.GetItem(choice, buffer, sizeof(buffer));
			if(buffer[0] == 'w')
			{
				Store_TeamCompPlayers(client, TeamCompPage[client], StringToInt(buffer[1]));
			}
			else
			{
				int group = StringToInt(buffer);
				if(group > TCOMP_NONE && group < TCOMP_MAX)
					Store_TeamCompPage(client, group);
			}
		}
	}
	return 0;
}