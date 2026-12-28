#pragma semicolon 1
#pragma newdecls required

static bool MaxMiniBoss;
static int CurrentModifActive = 0;

static int BadBalanceSeed = 0;

//only tested with nostalgia.
//results may varry on other diffs.
//however if modifier flags is set to none. all previous logic will work
enum ModifierFlags {
	ModifierFlag_None = 0,
	ModifierFlag_LessDowns 		= (1 << 1),	//removes 1 down.
	ModifierFlag_CrippledLegs 	= (1 << 2),	//makes fall damage hurt a fuckload
	ModifierFlag_LoweredAOE 	= (1 << 3),	//makes AOE falloff harsher for reds
	ModifierFlag_NerfedMana 	= (1 << 4),	//lowers red mana regen
	ModifierFlag_NerfedHealing 	= (1 << 5),	//lowers red healing.
	ModifierFlag_NerfedArmor 	= (1 << 6),	//lowers red armor
	ModifierFlag_NerfedBuildings= (1 << 7)	//buildings take more damage
}
static ModifierFlags ModifierSelectionFlags = ModifierFlag_None;
void Modifier_MiniBossSpawn(bool &spawns)
{
	if(MaxMiniBoss)
		spawns = true;
}

public void Modifier_Collect_MaxMiniBoss()
{
	MaxMiniBoss = true;
}

public void Modifier_Remove_MaxMiniBoss()
{
	MaxMiniBoss = false;
}

public void Modifier_Collect_ChaosIntrusion()
{
	CurrentModifActive = CHAOS_INTRUSION;
}

char SkynameSave[32];
public void Modifier_Collect_ChaosIntrusion_LvL3_Const2()
{
	CvarSkyName.GetString(SkynameSave, sizeof(SkynameSave));
	Waves_SetSkyName("space_5");
	ToggleEntityByName("color_correct_entity_hard", true);
}

public void Modifier_Remove_ChaosIntrusion_LvL3_Const2()
{
	Waves_SetSkyName(SkynameSave);
	ToggleEntityByName("color_correct_entity_hard", false);
}

public void Modifier_Remove_ChaosIntrusion()
{
	CurrentModifActive = 0;
	ModifierSelectionFlags = ModifierFlag_None;
}

public void Modifier_Collect_SecondaryMercs()
{
	CurrentModifActive = SECONDARY_MERCS;
}
public void Modifier_Collect_Prefix_Galore()
{
	CurrentModifActive = PREFIX_GALORE;
}
public void Modifier_Collect_OneStand()
{
	CurrentModifActive = PREFIX_ONESTAND;
}

public void Modifier_Remove_SecondaryMercs()
{
	CurrentModifActive = 0;
	ModifierSelectionFlags = ModifierFlag_None;
}

public void Modifier_Collect_OldTimes()
{
	CurrentModifActive = OLD_TIMES;
}
public void Modifier_Collect_Nostalica()
{
	CurrentModifActive = NOSTALGICA;
}
public void Modifier_Collect_KitersDream()
{
	CurrentModifActive = KITERS_DREAM;
}
public void Modifier_Collect_BadBalance()
{
	BadBalanceSeed = GetURandomInt();
	CurrentModifActive = BAD_BALANCE;
}

public void Modifier_Collect_Turbolences()
{
	CurrentModifActive = TURBOLENCES;
}

public void Modifier_Remove_OldTimes()
{
	CurrentModifActive = 0;
	ModifierSelectionFlags = ModifierFlag_None;
}

public void Modifier_Collect_ParanormalActivity()
{
	CurrentModifActive = PARANORMAL_ACTIVITY;
}

public void Modifier_Remove_ParanormalActivity()
{
	CurrentModifActive = 0;
	ModifierSelectionFlags = ModifierFlag_None;
}
public int ZR_Get_Modifier()
{
	return CurrentModifActive;
}
public bool ZR_IsModifierFlagActive(ModifierFlags flag)
{
	if(ModifierSelectionFlags == ModifierFlag_None)
		return true;	//assume all is active. don't override any pre existing logic.

	return (ModifierSelectionFlags & flag) != ModifierFlag_None;
}
public ModifierFlags ZR_Get_Modifier_Flags()
{
	return ModifierSelectionFlags;
}
public void ZR_Set_Modifier_Flags(ModifierFlags flags)
{
	ModifierSelectionFlags = flags;
}
public void Modifier_RecolourAlly_SecondaryMercs(int client, StringMap map)
{
	Modifier_RecolourAlly_SecondaryMercsInternal(client);
}
public void Modifier_RecolourAlly_SecondaryMercsInternal(int client)
{
	if(client > MaxClients)
		return;
	int entity, i;
	while(TF2U_GetWearable(client, entity, i))
	{
		SetTeam(entity, 3);
		SetEntProp(entity, Prop_Send, "m_nSkin", 1);
	}	
	RequestFrame(OvverideTeamcolour, GetClientUserId(client));
}

static void OvverideTeamcolour(int userid)
{
	int client = GetClientOfUserId(userid);
	if(!client)
		return;
		
	int entity, i;
	while(TF2U_GetWearable(client, entity, i))
	{
		SetTeam(entity, 3);
		SetEntProp(entity, Prop_Send, "m_nSkin", 1);
	}	
}
public void ZRModifs_ChaosIntrusionNPC(int iNpc)
{
	fl_Extra_Damage[iNpc] *= 1.12;
	int Health = GetEntProp(iNpc, Prop_Data, "m_iMaxHealth");
	SetEntProp(iNpc, Prop_Data, "m_iHealth", RoundToCeil(float(Health) * 1.30));
	SetEntProp(iNpc, Prop_Data, "m_iMaxHealth", RoundToCeil(float(Health) * 1.30));
	fl_GibVulnerablity[iNpc] *= 1.30;
	fl_Extra_Speed[iNpc] *= 1.03;
	ExtendRaidTimer(iNpc, 1.25);
}

public void ZRModifs_SecondaryMercsNPC(int iNpc)
{
	fl_Extra_Damage[iNpc] *= 1.15;
	int Health = GetEntProp(iNpc, Prop_Data, "m_iMaxHealth");
	SetEntProp(iNpc, Prop_Data, "m_iHealth", RoundToCeil(float(Health) * 1.50));
	SetEntProp(iNpc, Prop_Data, "m_iMaxHealth", RoundToCeil(float(Health) * 1.50));
	fl_GibVulnerablity[iNpc] *= 1.50;
	fl_Extra_Speed[iNpc] *= 1.04;
	ExtendRaidTimer(iNpc, 1.35);
}

public void ZRModifs_OldTimesNPC(int iNpc)
{
	fl_Extra_Damage[iNpc] *= 1.25;
	int Health = GetEntProp(iNpc, Prop_Data, "m_iMaxHealth");
	SetEntProp(iNpc, Prop_Data, "m_iHealth", RoundToCeil(float(Health) * 1.6));
	SetEntProp(iNpc, Prop_Data, "m_iMaxHealth", RoundToCeil(float(Health) * 1.6));
	fl_GibVulnerablity[iNpc] *= 1.6;
	fl_Extra_Speed[iNpc] *= 1.06;
	f_AttackSpeedNpcIncrease[iNpc] *= 0.75;
	ExtendRaidTimer(iNpc, 1.5);
}
public void ZRModifs_NostalicaNPC(int iNpc)
{
	fl_Extra_Damage[iNpc] *= 1.50;
	int Health = GetEntProp(iNpc, Prop_Data, "m_iMaxHealth");
	SetEntProp(iNpc, Prop_Data, "m_iHealth", RoundToCeil(float(Health) * 1.6));
	SetEntProp(iNpc, Prop_Data, "m_iMaxHealth", RoundToCeil(float(Health) * 1.6));
	fl_GibVulnerablity[iNpc] *= 1.6;
	f_AttackSpeedNpcIncrease[iNpc] *= 0.75;
	fl_Extra_RangedArmor[iNpc] *= 0.75;
	if(b_thisNpcIsARaid[iNpc])
	{
		SetEntProp(iNpc, Prop_Data, "m_iHealth", RoundToCeil(float(ReturnEntityMaxHealth(iNpc)) * 1.25));
		SetEntProp(iNpc, Prop_Data, "m_iMaxHealth", RoundToCeil(float(ReturnEntityMaxHealth(iNpc)) * 1.25));
		fl_Extra_Damage[iNpc] *= 1.25;
	}
	else if(b_thisNpcIsABoss[iNpc])
	{
		SetEntProp(iNpc, Prop_Data, "m_iHealth", RoundToCeil(float(ReturnEntityMaxHealth(iNpc)) * 1.25));
		SetEntProp(iNpc, Prop_Data, "m_iMaxHealth", RoundToCeil(float(ReturnEntityMaxHealth(iNpc)) * 1.25));
		fl_Extra_Damage[iNpc] *= 1.35;
	}
	ExtendRaidTimer(iNpc, 1.25);
}

public void ZRModifsPlayer_Nostalica(int entity, StringMap map)
{
	if(map)	// Player
	{
		// +25% less hp
		float value = 1.0;
		map.GetValue("26", value);
		map.SetValue("26", value * 0.75);
		// +10% less speed
		value = 1.0;
		map.GetValue("107", value);
		map.SetValue("107", value * 0.9);
	}
	else
	{
		if(b_ThisWasAnNpc[entity] || i_NpcIsABuilding[entity] || i_IsABuilding[entity])
			return;
		// +15% damage bonus for melee's
		
		char classname[36];
		GetEntityClassname(entity, classname, sizeof(classname));
		int WeaponSlot = TF2_GetClassnameSlot(classname, entity);
		if(i_OverrideWeaponSlot[entity] != -1)
		{
			WeaponSlot = i_OverrideWeaponSlot[entity];
		}
		//melee or mage weapons that are melee
		if(WeaponSlot == TFWeaponSlot_Melee || i_IsWandWeapon[entity] == 2)
		{
			Attributes_SetMulti(entity, 54, (1.0 / 0.9));
		}
	}
}
float ZRModifs_MaxSpawnsAlive()
{
	float Return = 1.0;
	switch(CurrentModifActive)
	{
		case CHAOS_INTRUSION:
		{
			Return *= 1.10;
		}
		case SECONDARY_MERCS, OLD_TIMES, NOSTALGICA:
		{
			Return *= 1.20;
		}
	}
	if(PapModeDo == PAP_MODE_BUILDING_ONLY)
		Return *= 1.5;

	return Return;
}

float ZRModifs_SpawnSpeedModif()
{
	float value = Classic_Mode() ? 3.0 : 1.0;

	if(!Classic_Mode())
	{
		value *= ((float(EnemyNpcAlive - EnemyNpcAliveStatic) / float(MaxEnemiesAllowedSpawnNext())) * 2.25);
		if(!VIPBuilding_Active())
		{
			value *= 0.75;
		}
		if(Construction_Mode())
		{
			value *= 0.65;
			//spawn much faster in construction.
		}
		//just spawn much faster.
	}

	switch(CurrentModifActive)
	{
		case CHAOS_INTRUSION:
		{
			value *= 0.85;
		}
		case SECONDARY_MERCS, OLD_TIMES:
		{
			value *= 0.75;
		}
	}
	if(PapModeDo == PAP_MODE_BUILDING_ONLY)
		value *= 0.85;

	return value;
}

float ZRModifs_MaxSpawnWaveModif()
{
	float Return = 1.0;
	switch(CurrentModifActive)
	{
		case CHAOS_INTRUSION:
		{
			Return *= 1.25;
		}
		case SECONDARY_MERCS, OLD_TIMES, NOSTALGICA:
		{
			Return *= 1.35;
		}
	}
	return Return;
}

void ZRModifs_CharBuffToAdd(char[] data)
{
	switch(CurrentModifActive)
	{
		case CHAOS_INTRUSION:
		{
			FormatEx(data, 12, "C");
		}
		case SECONDARY_MERCS:
		{
			FormatEx(data, 12, "S");
		}
		case OLD_TIMES:
		{
			FormatEx(data, 12, "O");
		}
		case PARANORMAL_ACTIVITY:
		{
			FormatEx(data, 12, "P");
		}
		case PREFIX_GALORE:
		{
			FormatEx(data, 12, "G");
		}
		case PREFIX_ONESTAND:
		{
			FormatEx(data, 12, "OS");
		}
		case NOSTALGICA:
		{
			FormatEx(data, 12, "NO");
		}
		case KITERS_DREAM:
		{
			FormatEx(data, 12, "KI");
		}
	}
}
public void ZRModifs_ModifEnemy_OneStand(int iNpc)
{
	//if alone on server, this modifier wont do anything.....

	if(b_IsAloneOnServer)
		return;
		
	if(b_thisNpcIsABoss[iNpc] || b_thisNpcIsARaid[iNpc])
	{
		SetEntProp(iNpc, Prop_Data, "m_iHealth", RoundToCeil(float(ReturnEntityMaxHealth(iNpc)) * 0.9));
		SetEntProp(iNpc, Prop_Data, "m_iMaxHealth", RoundToCeil(float(ReturnEntityMaxHealth(iNpc)) * 0.9));
		fl_Extra_Damage[iNpc] *= 0.9;
	}
}


#define MAX_BAD_BALANCE 10

public void ZRModifs_BadBalance(int iNpc)
{
	int ResultChange = 0;
	ResultChange = ((i_NpcInternalId[iNpc] ^ BadBalanceSeed) % (MAX_BAD_BALANCE));
	if(b_thisNpcIsARaid[iNpc])
	{
		ResultChange = GetRandomInt(0, MAX_BAD_BALANCE);
	}
	Modifiers_Change_BadBalance(iNpc, ResultChange);
}


void Modifiers_Change_BadBalance(int iNpc, int ResultChange)
{
	switch(ResultChange)
	{
		case 1:
		{
			//tiny overall buff
			SetEntProp(iNpc, Prop_Data, "m_iHealth", 	RoundToCeil(float(ReturnEntityMaxHealth(iNpc)) * 1.25));
			SetEntProp(iNpc, Prop_Data, "m_iMaxHealth", RoundToCeil(float(ReturnEntityMaxHealth(iNpc)) * 1.25));
			fl_Extra_Damage[iNpc] 			*= 1.25;
			fl_Extra_RangedArmor[iNpc] 		*= 0.9;
			fl_Extra_MeleeArmor[iNpc] 		*= 0.9;
			ExtendRaidTimer(iNpc, 1.35);
		}
		case 2:
		{
			//Massive overall buff
			SetEntProp(iNpc, Prop_Data, "m_iHealth", 	RoundToCeil(float(ReturnEntityMaxHealth(iNpc)) * 2.5));
			SetEntProp(iNpc, Prop_Data, "m_iMaxHealth", RoundToCeil(float(ReturnEntityMaxHealth(iNpc)) * 2.5));
			fl_Extra_Damage[iNpc] 			*= 2.5;
			fl_Extra_RangedArmor[iNpc] 		*= 0.65;
			fl_Extra_MeleeArmor[iNpc] 		*= 0.85;
			ExtendRaidTimer(iNpc, 2.0);
		}
		case 3:
		{
			//very fast thinking
			f_AttackSpeedNpcIncrease[iNpc] 	*= 0.5;
			fl_Extra_Speed[iNpc] *= 1.15;
			//no change is done
		}
		case 4:
		{
			//Nerf overall
			SetEntProp(iNpc, Prop_Data, "m_iHealth", 	RoundToCeil(float(ReturnEntityMaxHealth(iNpc)) * 0.8));
			SetEntProp(iNpc, Prop_Data, "m_iMaxHealth", RoundToCeil(float(ReturnEntityMaxHealth(iNpc)) * 0.8));
			fl_Extra_Damage[iNpc] 			*= 0.8;
		}
		case 5:
		{
			//Very Tanky
			SetEntProp(iNpc, Prop_Data, "m_iHealth", 	RoundToCeil(float(ReturnEntityMaxHealth(iNpc)) * 5.0));
			SetEntProp(iNpc, Prop_Data, "m_iMaxHealth", RoundToCeil(float(ReturnEntityMaxHealth(iNpc)) * 5.0));
			ExtendRaidTimer(iNpc, 3.0);
		}
		case 6:
		{
			//Melee Immunity
			fl_Extra_MeleeArmor[iNpc] 		*= 0.1;
		}
		case 7:
		{
			//Ranged Immunity
			fl_Extra_RangedArmor[iNpc] 		*= 0.1;
		}
		case 8:
		{
			//massive damage
			fl_Extra_Damage[iNpc] 			*= 4.0;
		}
		case 9:
		{
			//very fast thinking
			f_AttackSpeedNpcIncrease[iNpc] 	*= 2.0;
			fl_Extra_Damage[iNpc] 			*= 3.0;
			//no change is done
		}
		case MAX_BAD_BALANCE:
		{
			//Massive overall Nerf
			SetEntProp(iNpc, Prop_Data, "m_iHealth", 	RoundToCeil(float(ReturnEntityMaxHealth(iNpc)) * 0.7));
			SetEntProp(iNpc, Prop_Data, "m_iMaxHealth", RoundToCeil(float(ReturnEntityMaxHealth(iNpc)) * 0.7));
			fl_Extra_Damage[iNpc] 			*= 0.5;
			fl_Extra_RangedArmor[iNpc] 		*= 1.25;
			fl_Extra_MeleeArmor[iNpc] 		*= 1.35;
		}
	}
}


void ExtendRaidTimer(int iNpc , float MultiplyTime)
{
	//prevent duos somehow?
	if(b_thisNpcIsARaid[iNpc] && EntRefToEntIndex(RaidBossActive) == iNpc)
	{
		float Timer_Show = RaidModeTime - GetGameTime();
	
		if(Timer_Show < 0.0)
			Timer_Show = 0.0;

		Timer_Show *= MultiplyTime;
		RaidModeTime = GetGameTime() + Timer_Show;
	}
}