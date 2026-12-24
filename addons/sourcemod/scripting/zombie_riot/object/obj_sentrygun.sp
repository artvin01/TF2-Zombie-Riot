#pragma semicolon 1
#pragma newdecls required

static char g_ShootingSound[][] = {
	"weapons/sentry_shoot.wav",
};

static char g_ShootingEmptySound[][] = {
	"weapons/sentry_empty.wav",
};

static char g_ShootRocketSound[][] = {
	"weapons/sentry_rocket.wav",
};

static char g_ExplodeSound[][] = {
	"weapons/flare_detonator_explode.wav",
};

static char g_ExtraDamageShotSound[][] = {
	"ui/hitsound_retro1.wav",
	"ui/hitsound_retro2.wav",
	"ui/hitsound_retro3.wav",
	"ui/hitsound_retro4.wav",
	"ui/hitsound_retro5.wav",
};

static char g_OverheatSound[][] = {
	"items/powerup_pickup_haste.wav",
};

static char g_OverheatLostSound[][] = {
	"misc/hologram_stop.wav",
};

#define SENTRY_MODEL_LEVEL3 "models/buildables/sentry3.mdl"
#define SENTRY_MODEL_LEVEL2 "models/buildables/sentry2.mdl"
#define SENTRY_MODEL_LEVEL1 "models/buildables/sentry1.mdl"
#define SENTRY_ROCKETS "models/buildables/sentry3_rockets.mdl"

static float Sentry_MaxFalloff = 0.85;
static float Sentry_BaseDamage = 10.0;
static float Sentry_BaseRange = 1000.0;
static float Sentry_Firerate = 0.25;
static int Sentry_Path1_RequiredShots = 16;
static float Sentry_Path1_BulletExplode_Damage = 35.0;
static float Sentry_Path1_BulletExplode_Range = 150.0;
static int Sentry_Path1_BulletExplode_MaxEnemies = 5;
static float Sentry_Path1_RocketCooldown = 6.0;
static float Sentry_Path1_RocketSpeed = 1100.0;
static float Sentry_Path1_RocketDamage = 120.0;
static float Sentry_Path1_RocketUpgradeSpeed = 1400.0;
static float Sentry_Path1_RocketUpgradeCooldown = 4.0;
static float Sentry_Path1_RocketUpgrade_HomingStrength = 15.0;
static int Sentry_Shoot_MetalCost = 1;
static int Sentry_Path1_Rocket_MetalCost = 10;
static float Sentry_Path2_Overheat_PerHit = 1.0;
static float Sentry_Path2_Overheat_Decay = 2.0;
static float Sentry_Path2_Overheat_Decay_Delay = 5.0;
static float Sentry_Path2_Overheat_Max = 150.0;
static float Sentry_Path2_Overheat_MaxDamageMult = 0.35;
static float Sentry_Path2_ShotDamageBonus = 2.0;
static int Sentry_Path2_RequiredShots = 12;
static float Sentry_Path3_MinimumDistMult = 0.85;
static float Sentry_Path3_MaximumDistMult = 1.45;
static float Sentry_Path3_MaximumDistMultUpgrade = 1.85;
static float Sentry_Path3_HighestHP[MAXENTITIES] = {0.0, ...};
static float Sentry_Path3_DistanceInternal[MAXENTITIES] = {0.0, ...};
static bool Sentry_Path2_OverheatDecayInternal[MAXENTITIES] = {true, ...};
static float Sentry_Path2_Overheat_TimeLeft[MAXENTITIES] = {0.0, ...};
static float Sentry_Path2_Overheat_Amount[MAXENTITIES] = {0.0, ...};
static int Sentry_Path2_CurrentShots[MAXENTITIES] = {0, ...};
static bool Sentry_CanShoot[MAXENTITIES] = {true, ...};
static int Sentry_ShootRocket_Status[MAXENTITIES] = {0, ...};
static int Sentry_Path1_CurrentShots[MAXENTITIES];
static float Sentry_Path1_CurrentRocketCooldown[MAXENTITIES];
static int Sentry_ModelAppliance[MAXENTITIES];
static int Sentry_CurrentBarrel[MAXENTITIES]; // used for lv3/lv2 sentry
static int Sentry_ModelApplianceCollisionBox[MAXENTITIES];

void ObjectSentrygun_MapStart()
{
	PrecacheSoundArray(g_ShootingSound);
	PrecacheSoundArray(g_ShootRocketSound);
	PrecacheSoundArray(g_ExplodeSound);
	PrecacheSoundArray(g_ExtraDamageShotSound);
	PrecacheSoundArray(g_OverheatSound);
	PrecacheSoundArray(g_OverheatLostSound);
	PrecacheModel(SENTRY_MODEL_LEVEL1);
	PrecacheModel(SENTRY_MODEL_LEVEL2);
	PrecacheModel(SENTRY_MODEL_LEVEL3);
	PrecacheModel(SENTRY_ROCKETS);

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Sentrygun");
	strcopy(data.Plugin, sizeof(data.Plugin), "obj_sentrygun");
	strcopy(data.Icon, sizeof(data.Icon), "");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Hidden;
	data.Func = ClotSummon;
	NPC_Add(data);

	BuildingInfo build;
	build.Section = 1;
	strcopy(build.Plugin, sizeof(build.Plugin), "obj_sentrygun");
	build.Cost = 1000;
	build.Health = 200;
	build.Cooldown = 30.0;
	build.Func = ObjectGeneric_CanBuildSentry;
	Building_Add(build);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3])
{
	return ObjectSentrygun(client, vecPos, vecAng);
}

methodmap ObjectSentrygun < ObjectGeneric
{
	public void PlayShootSound() 
	{
		EmitSoundToAll(g_ShootingSound[GetRandomInt(0, sizeof(g_ShootingSound) - 1)], this.index, SNDCHAN_AUTO, 70, _, 0.6, 100);
	}
	public void PlayEmptySound() 
	{
		EmitSoundToAll(g_ShootingEmptySound[GetRandomInt(0, sizeof(g_ShootingEmptySound) - 1)], this.index, SNDCHAN_AUTO, 70, _, 0.6, 100);
	}
	public void PlayRocketSound() 
	{
		EmitSoundToAll(g_ShootRocketSound[GetRandomInt(0, sizeof(g_ShootingSound) - 1)], this.index, SNDCHAN_AUTO, 70, _, 0.6, 100);
	}
	public void PlayOverheatSound() 
	{
		EmitSoundToAll(g_OverheatSound[GetRandomInt(0, sizeof(g_OverheatSound) - 1)], this.index, SNDCHAN_AUTO, 70, _, 0.7, 100);
	}
	public void PlayOverheatLostSound() 
	{
		EmitSoundToAll(g_OverheatLostSound[GetRandomInt(0, sizeof(g_OverheatLostSound) - 1)], this.index, SNDCHAN_AUTO, 70, _, 0.7, 100);
	}
	public ObjectSentrygun(int client, const float vecPos[3], const float vecAng[3])
	{
		ObjectSentrygun npc = view_as<ObjectSentrygun>(ObjectGeneric(client, vecPos, vecAng, "models/buildables/sentry1.mdl", "1.0","50", {20.0, 20.0, 45.0}, _, false));

		npc.SentryBuilding = true;
		npc.FuncCanBuild = ObjectGeneric_CanBuildSentry;
		func_NPCThink[npc.index] = ObjectSentrygun_ClotThink;
		func_NPCInteract[npc.index] = ObjectSentrygun_Interact;
		func_NPCDeath[npc.index] = ObjectSentrygun_Destroyed;
		ExplainBuildingInChat(client, 3);

		SetRotateByDefaultReturn(npc.index, 180.0);
		SDKUnhook(npc.index, SDKHook_ThinkPost, ObjBaseThinkPost);
		SDKHook(npc.index, SDKHook_ThinkPost, ObjBaseThinkPostSentry);
		i_PlayerToCustomBuilding[client] = EntIndexToEntRef(npc.index);

		CreateTimer(0.3, Timer_SentryThink, EntIndexToEntRef(npc.index), TIMER_FLAG_NO_MAPCHANGE|TIMER_REPEAT);
		Sentry_ModelAppliance[npc.index] = 0;
		Sentry_ModelApplianceCollisionBox[npc.index] = 0;

		if(IsValidClient(client))
		{
			CreateTimer(0.1, Timer_SentryOverheat, i_PlayerToCustomBuilding[client], TIMER_FLAG_NO_MAPCHANGE|TIMER_REPEAT);
		}

		return npc;
	}
}

void ObjectSentrygun_Destroyed(int entity)
{
	ObjectSentrygun npc = view_as<ObjectSentrygun>(entity);
	if(IsValidEntity(npc.m_iWearable1))
		RemoveEntity(npc.m_iWearable1);
}

bool IsEntitySentrygun(int sentry)
{
	return func_NPCThink[sentry] == ObjectSentrygun_ClotThink;
}
//think every tick.
public void ObjBaseThinkPostSentry(int building)
{
	CBaseCombatCharacter(building).SetNextThink(GetGameTime());
}

void ObjectSentrygun_ClotThink(ObjectSentrygun npc)
{
	int Owner = GetEntPropEnt(npc.index, Prop_Send, "m_hOwnerEntity");
	if(!IsValidEntity(Owner))
	{
		return;
	}

	float gameTime = GetGameTime(npc.index);
	float ReduceTime = Owner > MaxClients ? (view_as<Citizen>(Owner).m_fGunFirerate * 4.0) : Attributes_GetOnPlayer(Owner, 343, true, true);
	npc.m_flNextDelayTime = gameTime + (0.1 * ReduceTime);
//	CBaseCombatCharacter(npc.index).SetNextThink(GetGameTime() + (0.1 * ReduceTime)); //this needs to be set, otherwise it doesnt think fast enough to shoot
	
	// Retrieves target
	float DistanceLimit = Sentry_BaseRange;
	if(npc.m_flGetClosestTargetTime < gameTime)
	{
		if(Owner > MaxClients)
		{
			DistanceLimit *= view_as<Citizen>(Owner).m_fGunRangeBonus;
		}
		else
		{
			DistanceLimit *= Attributes_GetOnPlayer(Owner, 344, true, true);
			float distance_bonus = 1.0;
			if(Store_HasNamedItem(Owner, "Sentry Top Path") >= 3) // Rocket Shooter
			{
				distance_bonus *= 1.35;
			}
			if(Store_HasNamedItem(Owner, "Sentry Middle Path") >= 1) // Faster Machinery
			{
				distance_bonus *= 0.82;
			}
			if(Store_HasNamedItem(Owner, "Sentry Middle Path") >= 2) // Strong Shot
			{
				distance_bonus *= 0.82;
			}
			if(Store_HasNamedItem(Owner, "Sentry Middle Path") >= 3) // Minigun Sentry
			{
				distance_bonus *= 0.82;
			}
			if(Store_HasNamedItem(Owner, "Sentry Bottom Path") >= 1) // Better Sensors
			{
				distance_bonus *= 1.35;
			}
			if(Store_HasNamedItem(Owner, "Sentry Bottom Path") >= 3) // Sniper Sentry
			{
				distance_bonus *= 2.25;
			}
			DistanceLimit *= distance_bonus;
			Sentry_Path3_DistanceInternal[npc.index] = DistanceLimit;
		}
		
		npc.m_iTarget = GetClosestTarget(npc.index, _, DistanceLimit, _, _, _, _, true, _, _, true, _, Sentry_Target);
		npc.m_flGetClosestTargetTime = gameTime + GetRandomRetargetTime();
	}
	
	if(!IsValidEnemy(npc.index, npc.m_iTarget))
	{
		npc.m_iTarget = -1;
		npc.m_flGetClosestTargetTime = 0.0;
		Sentry_Path3_HighestHP[npc.index] = 0.0;
		return;
	}
	if(!Can_I_See_Enemy_Only(npc.index, npc.m_iTarget))
	{
		npc.m_iTarget = -1;
		npc.m_flGetClosestTargetTime = 0.0;
		Sentry_Path3_HighestHP[npc.index] = 0.0;
		return;
	}
	if(!Sentry_CanShoot[npc.index])
	{
		return;
	}  

	// Rocket
	float vecSentry[3]; WorldSpaceCenter(npc.index, vecSentry);
	if(Sentry_ShootRocket_Status[npc.index] >= 1)
	{
		if(Sentry_Path1_CurrentRocketCooldown[npc.index] < gameTime)
		{
			if(IsValidEnemy(npc.index, npc.m_iTarget))
			{
				if(ObjShared_BuildingCostUsage(npc.index, Sentry_Path1_Rocket_MetalCost))
				{
					float vecTarget[3]; WorldSpaceCenter(npc.m_iTarget, vecTarget);
					Sentrygun_FaceEnemy(npc.index, npc.m_iTarget);
					float totaldamage = Sentry_Path1_RocketDamage;
					float totalspeed = (Sentry_ShootRocket_Status[npc.index] >= 2 ? Sentry_Path1_RocketUpgradeSpeed : Sentry_Path1_RocketSpeed);
					if(Store_HasNamedItem(Owner, "Sentry Top Path") >= 1) // High caliber, just in case
					{
						totaldamage *= 1.25;
					}
					if(Owner <= MaxClients)
					{
						totaldamage *= Attributes_GetOnPlayer(Owner, 287, true);
						if(Store_HasNamedItem(Owner, "Sentry Bottom Path") >= 2) // Speedy Bullets
						{
							float targetdist = GetVectorDistance(vecSentry, vecTarget);
							float ratio = targetdist / DistanceLimit * (Store_HasNamedItem(Owner, "Sentry Bottom Path") >= 4 ? 0.2 : 0.25);
							if(ratio > 1.0)
								ratio = 1.0;
							float totalmult = (Store_HasNamedItem(Owner, "Sentry Bottom Path") >= 4 ? (Sentry_Path3_MaximumDistMultUpgrade * ratio) : (Sentry_Path3_MinimumDistMult + ((Sentry_Path3_MaximumDistMult - Sentry_Path3_MinimumDistMult) * ratio)));
							totaldamage *= totalmult;
						}

						totalspeed *= Attributes_GetOnPlayer(Owner, 103, true);
						totalspeed *= Attributes_GetOnPlayer(Owner, 104, true);
						totalspeed *= Attributes_GetOnPlayer(Owner, 475, true);
					}
					npc.PlayRocketSound();
					int rocket = npc.FireRocket(vecTarget, totaldamage, totalspeed, SENTRY_ROCKETS, _, _, _, Owner);
					float attach[3];
					float ang[3];
					view_as<CClotBody>(npc.index).GetAttachment("rocket", attach, ang);
					TeleportEntity(rocket, attach, NULL_VECTOR, NULL_VECTOR);
					GetEntPropVector(rocket, Prop_Data, "m_angRotation", ang);
					float cooldown = Sentry_Path1_RocketCooldown;
					float strength = Sentry_Path1_RocketUpgrade_HomingStrength;
					if(Owner <= MaxClients)
					{
						strength *= Attributes_GetOnPlayer(Owner, 103, true);
						strength *= Attributes_GetOnPlayer(Owner, 104, true);
						strength *= Attributes_GetOnPlayer(Owner, 475, true);
					}
					
					if(Sentry_ShootRocket_Status[npc.index] >= 2)
					{
						Initiate_HomingProjectile(rocket,
										Owner,
										90.0,			 // float lockonAngleMax,
										strength,			 // float homingaSec,
										false,	 // bool LockOnlyOnce,
										true,			 // bool changeAngles,
										ang,
										npc.m_iTarget);	  // float AnglesInitiate[3]);
						cooldown = Sentry_Path1_RocketUpgradeCooldown;
					}
					Sentry_Path1_CurrentRocketCooldown[npc.index] = gameTime + cooldown;
				}
			}
		}
	}
	

	// Bullet
	if(npc.m_flNextMeleeAttack > gameTime)
	{
		return;
	}

	Handle swingTrace;
	int target;
	Sentrygun_FaceEnemy(npc.index, npc.m_iTarget);
	if(npc.DoSwingTrace(swingTrace, npc.m_iTarget, { 9999.0, 9999.0, 9999.0 }))
	{
		target = TR_GetEntityIndex(swingTrace);	
			
		float vecHit[3];
		TR_GetEndPosition(vecHit, swingTrace);
		float origin[3];
		float angles[3];
		char attachment_point[32] = "muzzle";
		if(IsValidClient(Owner))
		{
			if(Store_HasNamedItem(Owner, "Sentry Top Path") >= 3 || Store_HasNamedItem(Owner, "Sentry Middle Path") >= 3)
			{
				if(Sentry_CurrentBarrel[npc.index] != 1)
				{
					Sentry_CurrentBarrel[npc.index] = 1;
					FormatEx(attachment_point, sizeof(attachment_point), "muzzle_l");
				}
				else
				{
					Sentry_CurrentBarrel[npc.index] = 0;
					FormatEx(attachment_point, sizeof(attachment_point), "muzzle_r");
				}
			}
		}
		
		view_as<CClotBody>(npc.index).GetAttachment(attachment_point, origin, angles);
		ShootLaser(npc.index, "bullet_tracer01_red", origin, vecHit, false );

		float TotalTime = Sentry_Firerate;
		if(IsValidClient(Owner))
		{
			if(Store_HasNamedItem(Owner, "Sentry Top Path") >= 3) // Rocket Shooter
			{
				TotalTime *= (1.0 / 1.4);
			}
			if(Store_HasNamedItem(Owner, "Sentry Middle Path") >= 1) // Faster Machinery
			{
				TotalTime *= (1.0 / 1.3);
			}
			if(Store_HasNamedItem(Owner, "Sentry Middle Path") >= 3) // Minigun Sentry
			{
				TotalTime *= (1.0 / 2.25);
			}
			if(Store_HasNamedItem(Owner, "Sentry Bottom Path") >= 1) // Better Sensors
			{
				TotalTime *= 1.35;
			}
			if(Store_HasNamedItem(Owner, "Sentry Bottom Path") >= 3) // Sniper Sentry
			{
				TotalTime *= 2.0;
			}
		}
		
		npc.m_flNextMeleeAttack = gameTime + (TotalTime * ReduceTime);
	//	npc.AddGesture("ACT_RANGE_ATTACK1", false);
		bool canshoot = true;
		if(IsValidClient(Owner))
        {
            if(Store_HasNamedItem(Owner, "Sentry Top Path") >= 1 || Store_HasNamedItem(Owner, "Sentry Middle Path") >= 1 || Store_HasNamedItem(Owner, "Sentry Bottom Path") >= 1)
            {
                canshoot = ObjShared_BuildingCostUsage(npc.index, Sentry_Shoot_MetalCost);
            }
        }
		if(canshoot)
		{
			npc.PlayShootSound();
			if(IsValidEnemy(npc.index, target))
			{
				float damageDealt = Sentry_BaseDamage;
				if(Owner <= MaxClients)
				{
					damageDealt *= Attributes_GetOnPlayer(Owner, 287, true);
				}
				else
				{
					damageDealt = view_as<Citizen>(Owner).GetDamage();
				}

				if(ShouldNpcDealBonusDamage(target))
					damageDealt *= 3.0;

				if(IsValidClient(Owner))
				{
					bool IsBuildingCarried = IsPlayerCarringOrMounted(Owner, npc.index);
					if(IsBuildingCarried)
						damageDealt *= 0.85;
				}

				// Sentry upgrades
				float upgrade_dmg = 1.0;
				float vecTarget2[3]; WorldSpaceCenter(target, vecTarget2);
				if(IsValidClient(Owner))
				{
					if(Store_HasNamedItem(Owner, "Sentry Bottom Path") >= 2) // Speedy Bullets
					{
						float targetdist = GetVectorDistance(vecSentry, vecTarget2);
						float ratio = targetdist / DistanceLimit * (Store_HasNamedItem(Owner, "Sentry Bottom Path") >= 4 ? 0.2 : 0.25);
						if(ratio > 1.0)
							ratio = 1.0;
						float totalmult = (Store_HasNamedItem(Owner, "Sentry Bottom Path") >= 4 ? (Sentry_Path3_MaximumDistMultUpgrade * ratio) : (Sentry_Path3_MinimumDistMult + ((Sentry_Path3_MaximumDistMult - Sentry_Path3_MinimumDistMult) * ratio)));
						upgrade_dmg *= totalmult;
					}

					if(Store_HasNamedItem(Owner, "Sentry Middle Path") >= 4) // Overheater
					{
						if(Sentry_Path2_Overheat_Amount[npc.index] < Sentry_Path2_Overheat_Max)
						{
							Sentry_Path2_Overheat_Amount[npc.index] += Sentry_Path2_Overheat_PerHit;
							if(Sentry_Path2_Overheat_Amount[npc.index] > Sentry_Path2_Overheat_Max)
							{
								Sentry_Path2_Overheat_Amount[npc.index] = Sentry_Path2_Overheat_Max;
								npc.PlayOverheatSound();
							}
						}
						
						Sentry_Path2_Overheat_TimeLeft[npc.index] = gameTime + Sentry_Path2_Overheat_Decay_Delay;
					
						float maxmult = 1.0 + (Sentry_Path2_Overheat_MaxDamageMult * (Sentry_Path2_Overheat_Amount[npc.index] / Sentry_Path2_Overheat_Max));
						upgrade_dmg *= maxmult;
					}
					
					if(Store_HasNamedItem(Owner, "Sentry Middle Path") >= 2) // Strong Shot
					{
						Sentry_Path2_CurrentShots[npc.index] -= 1;
						if(Sentry_Path2_CurrentShots[npc.index] <= 0)
						{
							upgrade_dmg *= Sentry_Path2_ShotDamageBonus;
							
							EmitSoundToAll(g_ExtraDamageShotSound[GetRandomInt(0, sizeof(g_ExtraDamageShotSound) - 1)], target, _, _, _, _, _, _, vecTarget2);
							Sentry_Path2_CurrentShots[npc.index] = Sentry_Path2_RequiredShots;
						}
					}

					if(Store_HasNamedItem(Owner, "Sentry Middle Path") >= 3) // Minigun sentry
					{
						upgrade_dmg *= 0.7;
					}
					if(Store_HasNamedItem(Owner, "Sentry Top Path") >= 1) // High caliber
					{
						upgrade_dmg *= 1.25;
					}
					if(Store_HasNamedItem(Owner, "Sentry Bottom Path") >= 3) // Sniper Sentry
					{
						upgrade_dmg *= 4.0;
					}

					if(Store_HasNamedItem(Owner, "Sentry Top Path") >= 2) // Explosive Bullets
					{
						Sentry_Path1_CurrentShots[npc.index] -= 1;
						if(Sentry_Path1_CurrentShots[npc.index] <= 0)
						{
							float bulletdmg = Sentry_Path1_BulletExplode_Damage;
							if(Owner <= MaxClients)
							{
								bulletdmg *= Attributes_GetOnPlayer(Owner, 287, true);
							}
							bulletdmg *= upgrade_dmg;
							
							EmitSoundToAll(g_ExplodeSound[0], npc.index, _, _, _, _, _, _, vecTarget2);
							Explode_Logic_Custom(bulletdmg, Owner, npc.index, -1, vecTarget2, Sentry_Path1_BulletExplode_Range, _, _, _, Sentry_Path1_BulletExplode_MaxEnemies);
							SpawnSmallExplosion(vecTarget2);
							Sentry_Path1_CurrentShots[npc.index] = Sentry_Path1_RequiredShots;
						}
					}

					// Sentry falloff
					if(Store_HasNamedItem(Owner, "Sentry Bottom Path") < 2)
					{
						float falloff1[3]; WorldSpaceCenter(target, falloff1);
						float falloff2[3]; WorldSpaceCenter(npc.index, falloff2);
						float targetdist2 = GetVectorDistance(falloff1, falloff2);
						float ratio = targetdist2 / DistanceLimit * 0.3;
						if(ratio > 1.0)
							ratio = 1.0;
						float totalmult = Sentry_MaxFalloff - ((1.0 - Sentry_MaxFalloff) * ratio);
						upgrade_dmg *= totalmult;
					}
				}

				damageDealt *= upgrade_dmg;
				SDKHooks_TakeDamage(target, npc.index, Owner, damageDealt, DMG_BULLET, -1, _, vecHit);
			}
		}
		else
		{
			npc.PlayEmptySound();
		}
	}
	delete swingTrace;
}

public bool Sentry_Target(int target, int building)
{
	int client = GetEntPropEnt(building, Prop_Send, "m_hOwnerEntity");
	if(!IsValidClient(client)) // players should be the only ones that can interact with the sentry
		return true;

	if(Store_HasNamedItem(client, "Sentry Bottom Path") >= 3)
	{
		float health = float(GetEntProp(target, Prop_Data, "m_iHealth"));
		if(health > Sentry_Path3_HighestHP[EntRefToEntIndex(i_PlayerToCustomBuilding[client])])
		{
			Sentry_Path3_HighestHP[EntRefToEntIndex(i_PlayerToCustomBuilding[client])] = health;
			return true;
		}
		else
		{
			return false;
		}
	}
	else
	{
		return true;
	}
}

void Sentrygun_FaceEnemy(int sentry, int Target, int turnthis = 0)
{
	static float rocketAngle[3];
	GetEntPropVector(sentry, Prop_Data, "m_angRotation", rocketAngle);

	static float tmpAngles[3];
	static float rocketOrigin[3];
	GetEntPropVector(sentry, Prop_Data, "m_vecAbsOrigin", rocketOrigin);

	float pos1[3];
	WorldSpaceCenter(Target, pos1);
	GetRayAngles(rocketOrigin, pos1, tmpAngles);
	
	// Thanks to mikusch for pointing out this function to use instead
	// we had a simular function but i forgot that it existed before
	// https://github.com/Mikusch/ChaosModTF2/pull/4/files
	rocketAngle[0] = 0.0;
	rocketAngle[1] = ApproachAngle(tmpAngles[1], rocketAngle[1], 500.0);

	if(turnthis)
		TeleportEntity(turnthis, NULL_VECTOR, rocketAngle, NULL_VECTOR);
	else
		TeleportEntity(sentry, NULL_VECTOR, rocketAngle, NULL_VECTOR);
}

/// NEW STUFF
static int Sentry_PointsLeft(int client)
{
	int level = Object_MaxSupportBuildings(client, true);	// 1 - 16

	if(Store_HasNamedItem(client, "Construction Novice"))
		level += 2;
	
	if(Store_HasNamedItem(client, "Construction Apprentice"))
		level += 3;

	if(Store_HasNamedItem(client, "Construction Worker"))
		level += 3;
	
	if(Store_HasNamedItem(client, "Construction Expert"))
		level += 4;

	if(Store_HasNamedItem(client, "Construction Master"))
		level += 5;
	
	if(Store_HasNamedItem(client, "Construction Killer"))
		level += 15;

	if(Store_HasNamedItem(client, "Wildingen's Elite Building Components"))	// lol
		level += 30;

	if(Store_HasNamedItem(client, "Engineering Repair Handling book"))
		level++;
	
	if(Store_HasNamedItem(client, "Alien Repair Handling book"))
		level += 2;
	
	if(Store_HasNamedItem(client, "Cosmic Repair Handling book"))
		level += 2;

	switch(Store_HasNamedItem(client, "Sentry Top Path"))
	{
		case 1: level -= 2;
		case 2: level -= 5;
		case 3: level -= 11;
		case 4: level -= 20;
	}

	switch(Store_HasNamedItem(client, "Sentry Middle Path"))
	{
		case 1: level -= 3;
		case 2: level -= 7;
		case 3: level -= 13;
		case 4: level -= 21;
	}

	switch(Store_HasNamedItem(client, "Sentry Bottom Path"))
	{
		case 1: level -= 2;
		case 2: level -= 6;
		case 3: level -= 12;
		case 4: level -= 21;
	}

	return level;	// 1 - 25/44
}

static bool ObjectSentrygun_Interact(int client, int weapon, ObjectHealingStation npc)
{
	int Owner = GetEntPropEnt(npc.index, Prop_Send, "m_hOwnerEntity");
	if(!IsValidClient(Owner)) // players should be the only ones that can interact with the sentry
		return false;
	
	float gameTime = GetGameTime();
	if(f_BuildingIsNotReady[Owner] > gameTime)
		return false;
	
	if(Owner == client && f_MedicCallIngore[Owner] > gameTime)
	{
		
	}
	else
	{
		Sentry_UpgradeMenu(Owner, client);
	}

	return true;
}

static void Sentry_UpgradeMenu(int client, int viewer)
{
	bool owner = client == viewer;
	
	Menu menu = new Menu(Sentry_UpgradeMenuH);
	
	SetGlobalTransTarget(viewer);
	int points = Sentry_PointsLeft(client);
	if(points >= 0)
	{
		menu.SetTitle("%t\n \nUpgrade Tokens: %d (%t)\n ", "Sentrygun", points, "Building Upgrades");
	}
	else
	{
		menu.SetTitle("%t\n \nYou're in Banana dept! Sentry wont shoot!: %d (%t)\n ", "Sentrygun", points, "Building Upgrades");	
	}
	
	char buffer[512];

	/// TOP PATH - Normal Sentry ///
	/*
		1 - +damage
		2 - explosive bullet every X shots
		3 - lv3 sentry rockets, +firerate and +range
		4 - sentry rockets home slightly onto their target, rocket cooldown reduced
	*/
	
	char path1_upgradename[64] = "";
	char tempbuffer[64] = "";
	char path1_desc1[128] = "";
	char path1_desc2[128] = "";
	int path1_upgradecost = 0;
	char path1_upgradeid[8] = "";
	switch(Store_HasNamedItem(client, "Sentry Top Path"))
	{
		case 1:
		{
			FormatEx(path1_upgradename, sizeof(path1_upgradename), "%s", "Explosive Bullets");
			FormatEx(tempbuffer, sizeof(tempbuffer), "%s Desc 1", path1_upgradename);
			FormatEx(path1_desc1, sizeof(path1_desc1), "%t", tempbuffer);
			FormatEx(tempbuffer, sizeof(tempbuffer), "%s Desc 2", path1_upgradename);
			FormatEx(path1_desc2, sizeof(path1_desc2), "%t\n ", tempbuffer);
			path1_upgradecost = 3;
			path1_upgradeid = "2";
		}
		case 2:
		{
			FormatEx(path1_upgradename, sizeof(path1_upgradename), "%s", "Rocket Shooter");
			FormatEx(tempbuffer, sizeof(tempbuffer), "%s Desc 1", path1_upgradename);
			FormatEx(path1_desc1, sizeof(path1_desc1), "%t", tempbuffer);
			FormatEx(tempbuffer, sizeof(tempbuffer), "%s Desc 2", path1_upgradename);
			FormatEx(path1_desc2, sizeof(path1_desc2), "%t\n ", tempbuffer);
			path1_upgradecost = 6;
			path1_upgradeid = "3";
		}
		case 3:
		{
			FormatEx(path1_upgradename, sizeof(path1_upgradename), "%s", "Super Rockets");
			FormatEx(tempbuffer, sizeof(tempbuffer), "%s Desc 1", path1_upgradename);
			FormatEx(path1_desc1, sizeof(path1_desc1), "%t", tempbuffer);
			FormatEx(tempbuffer, sizeof(tempbuffer), "%s Desc 2", path1_upgradename);
			FormatEx(path1_desc2, sizeof(path1_desc2), "%t\n ", tempbuffer);
			path1_upgradecost = 9;
			path1_upgradeid = "4";
		}
		case 4:
		{
			FormatEx(path1_upgradename, sizeof(path1_upgradename), "%s", "Super Rockets");
			FormatEx(tempbuffer, sizeof(tempbuffer), "%s Desc 1", path1_upgradename);
			FormatEx(path1_desc1, sizeof(path1_desc1), "%t", tempbuffer);
			FormatEx(tempbuffer, sizeof(tempbuffer), "%s Desc 2", path1_upgradename);
			FormatEx(path1_desc2, sizeof(path1_desc2), "%t\n ", tempbuffer);
		}
		default:
		{
			FormatEx(path1_upgradename, sizeof(path1_upgradename), "%s", "High Caliber");
			FormatEx(tempbuffer, sizeof(tempbuffer), "%s Desc 1", path1_upgradename);
			FormatEx(path1_desc1, sizeof(path1_desc1), "%t", tempbuffer);
			FormatEx(tempbuffer, sizeof(tempbuffer), "%s Desc 2", path1_upgradename);
			FormatEx(path1_desc2, sizeof(path1_desc2), "%t\n ", tempbuffer);
			path1_upgradecost = 2;
			path1_upgradeid = "1";
		}
	}
	if(Store_HasNamedItem(client, "Sentry Top Path") <= 0)
	{
		if(Store_HasNamedItem(client, "Sentry Middle Path") >= 1 && Store_HasNamedItem(client, "Sentry Bottom Path") >= 1)
		{
			FormatEx(path1_upgradename, sizeof(path1_upgradename), "%s", "/////////////");
			FormatEx(path1_desc1, sizeof(path1_desc1), "%t", "Path Blocked");
			FormatEx(path1_desc2, sizeof(path1_desc2), "%s", "/////////////\n ");
			menu.AddItem("", path1_upgradename, ITEMDRAW_DISABLED);
			menu.AddItem("", path1_desc1, ITEMDRAW_DISABLED);
			menu.AddItem("", path1_desc2, ITEMDRAW_DISABLED);
		}
		else
		{
			FormatEx(buffer, sizeof(buffer), "%t [%d Upgrade Tokens]", path1_upgradename, path1_upgradecost);
			menu.AddItem(path1_upgradeid, buffer, (!owner || points < path1_upgradecost) ? ITEMDRAW_DISABLED : ITEMDRAW_DEFAULT);
			menu.AddItem("", path1_desc1, ITEMDRAW_DISABLED);
			menu.AddItem("", path1_desc2, ITEMDRAW_DISABLED);
		}
	}
	else
	{
		if(Store_HasNamedItem(client, "Sentry Top Path") < 4)
		{
			if((Store_HasNamedItem(client, "Sentry Middle Path") >= 3 || Store_HasNamedItem(client, "Sentry Bottom Path") >= 3) && Store_HasNamedItem(client, "Sentry Top Path") >= 2)
			{
				FormatEx(buffer, sizeof(buffer), "%t [BLOCKED]", path1_upgradename);
				menu.AddItem("", buffer, ITEMDRAW_DISABLED);
				menu.AddItem("", path1_desc1, ITEMDRAW_DISABLED);
				menu.AddItem("", path1_desc2, ITEMDRAW_DISABLED);
			}
			else
			{
				FormatEx(buffer, sizeof(buffer), "%t [%d Upgrade Tokens]", path1_upgradename, path1_upgradecost);
				menu.AddItem(path1_upgradeid, buffer, (!owner || points < path1_upgradecost) ? ITEMDRAW_DISABLED : ITEMDRAW_DEFAULT);
				menu.AddItem("", path1_desc1, ITEMDRAW_DISABLED);
				menu.AddItem("", path1_desc2, ITEMDRAW_DISABLED);
			}
		}
		else
		{
			FormatEx(buffer, sizeof(buffer), "%t", path1_upgradename);
			menu.AddItem("", buffer, ITEMDRAW_DISABLED);
			menu.AddItem("", path1_desc1, ITEMDRAW_DISABLED);
			menu.AddItem("", path1_desc2, ITEMDRAW_DISABLED);
		}
	}
	
	/// MIDDLE PATH - Minigun Sentry ///
	/*
		1 - +attackspeed, -range
		2 - every X shots the sentry deals extrs damage
		3 - x2 firerate, -damage and --range
		4 - sentry deals more damage the more it hits the same enemy
	*/
	
	char path2_upgradename[64] = "";
	char tempbuffer2[64] = "";
	char path2_desc1[128] = "";
	char path2_desc2[128] = "";
	int path2_upgradecost = 0;
	char path2_upgradeid[8] = "";
	switch(Store_HasNamedItem(client, "Sentry Middle Path"))
	{
		case 1:
		{
			FormatEx(path2_upgradename, sizeof(path2_upgradename), "%s", "Strong Shot");
			FormatEx(tempbuffer2, sizeof(tempbuffer2), "%s Desc 1", path2_upgradename);
			FormatEx(path2_desc1, sizeof(path2_desc1), "%t", tempbuffer2);
			FormatEx(tempbuffer2, sizeof(tempbuffer2), "%s Desc 2", path2_upgradename);
			FormatEx(path2_desc2, sizeof(path2_desc2), "%t\n ", tempbuffer2);
			path2_upgradecost = 4;
			path2_upgradeid = "6";
		}
		case 2:
		{
			FormatEx(path2_upgradename, sizeof(path2_upgradename), "%s", "Minigun Sentry");
			FormatEx(tempbuffer2, sizeof(tempbuffer2), "%s Desc 1", path2_upgradename);
			FormatEx(path2_desc1, sizeof(path2_desc1), "%t", tempbuffer2);
			FormatEx(tempbuffer2, sizeof(tempbuffer2), "%s Desc 2", path2_upgradename);
			FormatEx(path2_desc2, sizeof(path2_desc2), "%t\n ", tempbuffer2);
			path2_upgradecost = 6;
			path2_upgradeid = "7";
		}
		case 3:
		{
			FormatEx(path2_upgradename, sizeof(path2_upgradename), "%s", "Overheater");
			FormatEx(tempbuffer2, sizeof(tempbuffer2), "%s Desc 1", path2_upgradename);
			FormatEx(path2_desc1, sizeof(path2_desc1), "%t", tempbuffer2);
			FormatEx(tempbuffer2, sizeof(tempbuffer2), "%s Desc 2", path2_upgradename);
			FormatEx(path2_desc2, sizeof(path2_desc2), "%t\n ", tempbuffer2);
			path2_upgradecost = 8;
			path2_upgradeid = "8";
		}
		case 4:
		{
			FormatEx(path2_upgradename, sizeof(path2_upgradename), "%s", "Overheater");
			FormatEx(tempbuffer2, sizeof(tempbuffer2), "%s Desc 1", path2_upgradename);
			FormatEx(path2_desc1, sizeof(path2_desc1), "%t", tempbuffer2);
			FormatEx(tempbuffer2, sizeof(tempbuffer2), "%s Desc 2", path2_upgradename);
			FormatEx(path2_desc2, sizeof(path2_desc2), "%t\n ", tempbuffer2);
		}
		default:
		{
			FormatEx(path2_upgradename, sizeof(path2_upgradename), "%s", "Faster Machinery");
			FormatEx(tempbuffer2, sizeof(tempbuffer2), "%s Desc 1", path2_upgradename);
			FormatEx(path2_desc1, sizeof(path2_desc1), "%t", tempbuffer2);
			FormatEx(tempbuffer2, sizeof(tempbuffer2), "%s Desc 2", path2_upgradename);
			FormatEx(path2_desc2, sizeof(path2_desc2), "%t\n ", tempbuffer2);
			path2_upgradecost = 3;
			path2_upgradeid = "5";
		}
	}
	if(Store_HasNamedItem(client, "Sentry Middle Path") <= 0)
	{
		if(Store_HasNamedItem(client, "Sentry Top Path") >= 1 && Store_HasNamedItem(client, "Sentry Bottom Path") >= 1)
		{
			FormatEx(path2_upgradename, sizeof(path2_upgradename), "%s", "/////////////");
			FormatEx(path2_desc1, sizeof(path2_desc1), "%t", "Path Blocked");
			FormatEx(path2_desc2, sizeof(path2_desc2), "%s", "/////////////\n ");
			menu.AddItem("", path2_upgradename, ITEMDRAW_DISABLED);
			menu.AddItem("", path2_desc1, ITEMDRAW_DISABLED);
			menu.AddItem("", path2_desc2, ITEMDRAW_DISABLED);
		}
		else
		{
			FormatEx(buffer, sizeof(buffer), "%t [%d Upgrade Tokens]", path2_upgradename, path2_upgradecost);
			menu.AddItem(path2_upgradeid, buffer, (!owner || points < path2_upgradecost) ? ITEMDRAW_DISABLED : ITEMDRAW_DEFAULT);
			menu.AddItem("", path2_desc1, ITEMDRAW_DISABLED);
			menu.AddItem("", path2_desc2, ITEMDRAW_DISABLED);
		}
	}
	else
	{
		if(Store_HasNamedItem(client, "Sentry Middle Path") < 4)
		{
			if((Store_HasNamedItem(client, "Sentry Top Path") >= 3 || Store_HasNamedItem(client, "Sentry Bottom Path") >= 3) && Store_HasNamedItem(client, "Sentry Middle Path") >= 2)
			{
				FormatEx(buffer, sizeof(buffer), "%t [BLOCKED]", path2_upgradename);
				menu.AddItem("", buffer, ITEMDRAW_DISABLED);
				menu.AddItem("", path2_desc1, ITEMDRAW_DISABLED);
				menu.AddItem("", path2_desc2, ITEMDRAW_DISABLED);
			}
			else
			{
				FormatEx(buffer, sizeof(buffer), "%t [%d Upgrade Tokens]", path2_upgradename, path2_upgradecost);
				menu.AddItem(path2_upgradeid, buffer, (!owner || points < path2_upgradecost) ? ITEMDRAW_DISABLED : ITEMDRAW_DEFAULT);
				menu.AddItem("", path2_desc1, ITEMDRAW_DISABLED);
				menu.AddItem("", path2_desc2, ITEMDRAW_DISABLED);
			}
		}
		else
		{
			FormatEx(buffer, sizeof(buffer), "%t", path2_upgradename);
			menu.AddItem("", buffer, ITEMDRAW_DISABLED);
			menu.AddItem("", path2_desc1, ITEMDRAW_DISABLED);
			menu.AddItem("", path2_desc2, ITEMDRAW_DISABLED);
		}
	}
	
	/// BOTTOM PATH - Sniper Sentry ///
	/*
		1 - +range, -attackspeed
		2 - sentry deals up to +X% damage the further its target is, and -X% the closer it is
		3 - x2.5 damage and range, --firerate, sentry targets highest hp enemy
		4 - removes distance damage penalty and increases distance damage bonus
	*/
	
	char path3_upgradename[64] = "";
	char tempbuffer3[64] = "";
	char path3_desc1[128] = "";
	char path3_desc2[128] = "";
	int path3_upgradecost = 0;
	char path3_upgradeid[8] = "";
	switch(Store_HasNamedItem(client, "Sentry Bottom Path"))
	{
		case 1:
		{
			FormatEx(path3_upgradename, sizeof(path3_upgradename), "%s", "Speedy Bullets");
			FormatEx(tempbuffer3, sizeof(tempbuffer3), "%s Desc 1", path3_upgradename);
			FormatEx(path3_desc1, sizeof(path3_desc1), "%t", tempbuffer3);
			FormatEx(tempbuffer3, sizeof(tempbuffer3), "%s Desc 2", path3_upgradename);
			FormatEx(path3_desc2, sizeof(path3_desc2), "%t\n ", tempbuffer3);
			path3_upgradecost = 4;
			path3_upgradeid = "10";
		}
		case 2:
		{
			FormatEx(path3_upgradename, sizeof(path3_upgradename), "%s", "Sniper Sentry");
			FormatEx(tempbuffer3, sizeof(tempbuffer3), "%s Desc 1", path3_upgradename);
			FormatEx(path3_desc1, sizeof(path3_desc1), "%t", tempbuffer3);
			FormatEx(tempbuffer3, sizeof(tempbuffer3), "%s Desc 2", path3_upgradename);
			FormatEx(path3_desc2, sizeof(path3_desc2), "%t\n ", tempbuffer3);
			path3_upgradecost = 6;
			path3_upgradeid = "11";
		}
		case 3:
		{
			FormatEx(path3_upgradename, sizeof(path3_upgradename), "%s", "Mega Bullets");
			FormatEx(tempbuffer3, sizeof(tempbuffer3), "%s Desc 1", path3_upgradename);
			FormatEx(path3_desc1, sizeof(path3_desc1), "%t", tempbuffer3);
			FormatEx(tempbuffer3, sizeof(tempbuffer3), "%s Desc 2", path3_upgradename);
			FormatEx(path3_desc2, sizeof(path3_desc2), "%t\n ", tempbuffer3);
			path3_upgradecost = 9;
			path3_upgradeid = "12";
		}
		case 4:
		{
			FormatEx(path3_upgradename, sizeof(path3_upgradename), "%s", "Mega Bullets");
			FormatEx(tempbuffer3, sizeof(tempbuffer3), "%s Desc 1", path3_upgradename);
			FormatEx(path3_desc1, sizeof(path3_desc1), "%t", tempbuffer3);
			FormatEx(tempbuffer3, sizeof(tempbuffer3), "%s Desc 2", path3_upgradename);
			FormatEx(path3_desc2, sizeof(path3_desc2), "%t\n ", tempbuffer3);
		}
		default:
		{
			FormatEx(path3_upgradename, sizeof(path3_upgradename), "%s", "Better Sensors");
			FormatEx(tempbuffer3, sizeof(tempbuffer3), "%s Desc 1", path3_upgradename);
			FormatEx(path3_desc1, sizeof(path3_desc1), "%t", tempbuffer3);
			FormatEx(tempbuffer3, sizeof(tempbuffer3), "%s Desc 2", path3_upgradename);
			FormatEx(path3_desc2, sizeof(path3_desc2), "%t\n ", tempbuffer3);
			path3_upgradecost = 2;
			path3_upgradeid = "9";
		}
	}
	if(Store_HasNamedItem(client, "Sentry Bottom Path") <= 0)
	{
		if(Store_HasNamedItem(client, "Sentry Top Path") >= 1 && Store_HasNamedItem(client, "Sentry Middle Path") >= 1)
		{
			FormatEx(path3_upgradename, sizeof(path3_upgradename), "%s", "/////////////");
			FormatEx(path3_desc1, sizeof(path3_desc1), "%t", "Path Blocked");
			FormatEx(path3_desc2, sizeof(path3_desc2), "%s", "/////////////\n ");
			menu.AddItem("", path3_upgradename, ITEMDRAW_DISABLED);
			menu.AddItem("", path3_desc1, ITEMDRAW_DISABLED);
			menu.AddItem("", path3_desc2, ITEMDRAW_DISABLED);
		}
		else
		{
			FormatEx(buffer, sizeof(buffer), "%t [%d Upgrade Tokens]", path3_upgradename, path3_upgradecost);
			menu.AddItem(path3_upgradeid, buffer, (!owner || points < path3_upgradecost) ? ITEMDRAW_DISABLED : ITEMDRAW_DEFAULT);
			menu.AddItem("", path3_desc1, ITEMDRAW_DISABLED);
			menu.AddItem("", path3_desc2, ITEMDRAW_DISABLED);
		}
	}
	else
	{
		if(Store_HasNamedItem(client, "Sentry Bottom Path") < 4)
		{		
			if((Store_HasNamedItem(client, "Sentry Middle Path") >= 3 || Store_HasNamedItem(client, "Sentry Top Path") >= 3) && Store_HasNamedItem(client, "Sentry Bottom Path") >= 2)
			{
				FormatEx(buffer, sizeof(buffer), "%t [BLOCKED]", path3_upgradename);
				menu.AddItem("", buffer, ITEMDRAW_DISABLED);
				menu.AddItem("", path3_desc1, ITEMDRAW_DISABLED);
				menu.AddItem("", path3_desc2, ITEMDRAW_DISABLED);
			}
			else
			{
				FormatEx(buffer, sizeof(buffer), "%t [%d Upgrade Tokens]", path3_upgradename, path3_upgradecost);
				menu.AddItem(path3_upgradeid, buffer, (!owner || points < path3_upgradecost) ? ITEMDRAW_DISABLED : ITEMDRAW_DEFAULT);
				menu.AddItem("", path3_desc1, ITEMDRAW_DISABLED);
				menu.AddItem("", path3_desc2, ITEMDRAW_DISABLED);
			}
		}
		else
		{
			FormatEx(buffer, sizeof(buffer), "%t", path3_upgradename);
			menu.AddItem("", buffer, ITEMDRAW_DISABLED);
			menu.AddItem("", path3_desc1, ITEMDRAW_DISABLED);
			menu.AddItem("", path3_desc2, ITEMDRAW_DISABLED);
		}
	}

	int entity = Object_GetSentryBuilding(client);
	if(!IsValidEntity(entity))
		return;
		
	float pos[3];
	bool mounted = (Building_Mounted[client] == EntIndexToEntRef(entity));
	if(mounted)
	{
		GetClientEyePosition(client, pos);
	}
	else
	{
		if(IsValidEntity(entity))
		{
			GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", pos);
			pos[2] += 15.0;
		}
	}
	
	menu.Pagination = 0;
	menu.ExitButton = true;
	menu.Display(viewer, MENU_TIME_FOREVER);
	AnyMenuOpen[viewer] = 1;
}

public int Sentry_UpgradeMenuH(Menu menu, MenuAction action, int client, int choice)
{
	switch(action)
	{
		case MenuAction_End:
		{
			delete menu;
			if(IsValidClient(client))
				AnyMenuOpen[client] = 0;
		}
		case MenuAction_Cancel:
		{
			if(IsValidClient(client))
				AnyMenuOpen[client] = 0;
		}
		case MenuAction_Select:
		{
			int SentryBuilding = EntRefToEntIndex(i_PlayerToCustomBuilding[client]);
			if(IsValidEntity(SentryBuilding))
			{
				if(IsPlayerCarringOrMounted(client, SentryBuilding))
				{
					SPrintToChat(client, "%t", "Unmount To Upgrade");
					ClientCommand(client, "playgamesound items/medshotno1.wav");
					Sentry_UpgradeMenu(client, client);
					return 0;
				}
			}
			char num[16];
			menu.GetItem(choice, num, sizeof(num));
			int number = StringToInt(num);
			switch(number)
			{
				case 1, 2, 3, 4:
				{
					Store_SetNamedItem(client, "Sentry Top Path", number);
				}
				case 5, 6, 7, 8:
				{
					Store_SetNamedItem(client, "Sentry Middle Path", number - 4);
				}
				case 9, 10, 11, 12:
				{
					Store_SetNamedItem(client, "Sentry Bottom Path", number - 8);
				}
			}

			ClientCommand(client, "playgamesound \"mvm/mvm_money_pickup.wav\"");
			Sentry_UpgradeMenu(client, client);
		}
	}
	return 0;
}

public Action Timer_SentryOverheat(Handle timer, int ref)
{
	int entity = EntRefToEntIndex(ref);
	if(!IsValidEntity(entity))
	{
		return Plugin_Stop;
	}	
	int owner = GetEntPropEnt(entity, Prop_Send, "m_hOwnerEntity");
	if(!IsValidClient(owner))
	{
		return Plugin_Stop;
	}

	ObjectSentrygun npc = view_as<ObjectSentrygun>(entity);
	float gameTime = GetGameTime(npc.index);
	if(Sentry_Path2_Overheat_TimeLeft[entity] < gameTime)
	{
		if(!Sentry_Path2_OverheatDecayInternal[entity])
		{
			npc.PlayOverheatLostSound();
			Sentry_Path2_OverheatDecayInternal[entity] = true;
		}
		Sentry_Path2_Overheat_Amount[entity] -= Sentry_Path2_Overheat_Decay;
		if(Sentry_Path2_Overheat_Amount[entity] < 0.0)
		{
			Sentry_Path2_Overheat_Amount[entity] = 0.0;
		}
	}
	else
	{
		Sentry_Path2_OverheatDecayInternal[entity] = false;
	}
		
	return Plugin_Continue;
}

public Action Timer_SentryThink(Handle timer, int ref)
{
	float pos1[3] = {999999999.9, 999999999.9, 999999999.9};
	int owner;
	int entity = EntRefToEntIndex(ref);
	if(!IsValidEntity(entity))
	{
		return Plugin_Stop;
	}
	if(entity != INVALID_ENT_REFERENCE)
	{
		owner = GetEntPropEnt(entity, Prop_Send, "m_hOwnerEntity");
		if(owner < 1 || owner > MaxClients)
		{
			SDKHooks_TakeDamage(entity, entity, entity, 999999.9);
			entity = INVALID_ENT_REFERENCE;
			owner = 0;
		}
		else if(Building_Mounted[owner] == ref)
		{
			GetClientEyePosition(owner, pos1);
		}
		else
		{
			GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", pos1);
		}
	}

	if(entity != INVALID_ENT_REFERENCE)
		SentryChangeModel(owner, entity);

	if(Sentry_PointsLeft(owner) < 0)
	{
		Sentry_CanShoot[entity] = false;
	}
	else
	{
		Sentry_CanShoot[entity] = true;
	}

	if(Store_HasNamedItem(owner, "Sentry Top Path") >= 3)
	{
		if(Store_HasNamedItem(owner, "Sentry Top Path") >= 4)
		{
			Sentry_ShootRocket_Status[entity] = 2;
		}
		else
		{
			Sentry_ShootRocket_Status[entity] = 1;
		}
	}
	else
	{
		Sentry_ShootRocket_Status[entity] = 0;
	}

	if(Store_HasNamedItem(owner, "Sentry Bottom Path") >= 2)
	{
		if(Store_HasNamedItem(owner, "Sentry Bottom Path") >= 4)
		{
			spawnRing(entity, (Sentry_Path3_DistanceInternal[entity] * 2.0) * 0.3, 0.0, 0.0, 10.0, "materials/sprites/laserbeam.vmt", 255, 100, 100, 75, 10, 0.3, 4.0, 0.0, 10, _, true, owner); // ring "suck" effect
		}
		else
		{
			spawnRing(entity, (Sentry_Path3_DistanceInternal[entity] * 2.0) * 0.4, 0.0, 0.0, 10.0, "materials/sprites/laserbeam.vmt", 255, 100, 100, 75, 10, 0.3, 4.0, 0.0, 10, _, true, owner); // ring "suck" effect
		}
	}

	return entity == INVALID_ENT_REFERENCE ? Plugin_Stop : Plugin_Continue;
}

static void SentryChangeModel(int owner, int entity)
{
	int ModelTypeApplied = Sentry_ModelAppliance[entity];

	//This is the same as the villager collision function, but idk if its
	//necessary for the sentry so it just stays unused
	int collisionboxapplied = Sentry_ModelApplianceCollisionBox[entity];
	if(ModelTypeApplied == 1 && collisionboxapplied != 1)
	{
		Sentry_ModelApplianceCollisionBox[entity] = 1;
		float minbounds[3] = {-20.0, -20.0, 0.0};
		float maxbounds[3] = {20.0, 20.0, 30.0};
		SetEntPropVector(entity, Prop_Send, "m_vecMins", minbounds);
		SetEntPropVector(entity, Prop_Send, "m_vecMaxs", maxbounds);
//		SetEntPropVector(entity, Prop_Send, "m_vecMinsPreScaled", minbounds);
//		SetEntPropVector(entity, Prop_Send, "m_vecMaxsPreScaled", maxbounds);

//		view_as<CClotBody>(entity).UpdateCollisionBox();
	}
	else if(ModelTypeApplied == 2 && collisionboxapplied != 2)
	{
		Sentry_ModelApplianceCollisionBox[entity] = 2;
		float minbounds[3] = {-25.0, -25.0, 0.0};
		float maxbounds[3] = {25.0, 25.0, 35.0};
		SetEntPropVector(entity, Prop_Send, "m_vecMins", minbounds);
		SetEntPropVector(entity, Prop_Send, "m_vecMaxs", maxbounds);
//		SetEntPropVector(entity, Prop_Send, "m_vecMinsPreScaled", minbounds);
//		SetEntPropVector(entity, Prop_Send, "m_vecMaxsPreScaled", maxbounds);

//		view_as<CClotBody>(entity).UpdateCollisionBox();
	}
	else if(ModelTypeApplied == 3 && collisionboxapplied != 3)
	{
		Sentry_ModelApplianceCollisionBox[entity] = 3;
		float minbounds[3] = {-25.0, -25.0, 0.0};
		float maxbounds[3] = {25.0, 25.0, 40.0};
		SetEntPropVector(entity, Prop_Send, "m_vecMins", minbounds);
		SetEntPropVector(entity, Prop_Send, "m_vecMaxs", maxbounds);
//		SetEntPropVector(entity, Prop_Send, "m_vecMinsPreScaled", minbounds);
//		SetEntPropVector(entity, Prop_Send, "m_vecMaxsPreScaled", maxbounds);

//		view_as<CClotBody>(entity).UpdateCollisionBox();
	}
	

	// this however is important
	//ObjectSentrygun npc = view_as<ObjectSentrygun>(entity);
	if(IsValidClient(owner))
	{
		if(Store_HasNamedItem(owner, "Sentry Top Path") >= 3 && ModelTypeApplied != 1)
		{
			Sentry_ModelAppliance[entity] = 1;
			SetEntPropFloat(entity, Prop_Send, "m_flModelScale", 1.0);
			SetEntityModel(entity, SENTRY_MODEL_LEVEL3);

			/*
			npc.m_iWearable1 = npc.EquipItem("build_point_0", "models/pickups/pickup_powerup_supernova.mdl");
			SetVariantString("1.0");
			AcceptEntityInput(npc.m_iWearable1, "SetModelScale");
			*/
			return;
		}

		if(Store_HasNamedItem(owner, "Sentry Middle Path") >= 3 && ModelTypeApplied != 2)
		{
			Sentry_ModelAppliance[entity] = 2;
			SetEntPropFloat(entity, Prop_Send, "m_flModelScale", 1.0);
			SetEntityModel(entity, SENTRY_MODEL_LEVEL2);
			/*
			npc.m_iWearable1 = npc.EquipItem("build_point_0", "models/pickups/pickup_powerup_haste.mdl");
			SetVariantString("1.0");
			AcceptEntityInput(npc.m_iWearable1, "SetModelScale");
			*/
			return;
		}

		if(Store_HasNamedItem(owner, "Sentry Bottom Path") >= 3 && ModelTypeApplied != 3)
		{
			Sentry_ModelAppliance[entity] = 3;
			SetEntPropFloat(entity, Prop_Send, "m_flModelScale", 1.0);
			SetEntityModel(entity, SENTRY_MODEL_LEVEL1);
			SetVariantInt(1);
			AcceptEntityInput(entity, "SetBodyGroup");
			SetEntProp(entity, Prop_Send, "m_nSkin", 0);
			
			/*
			npc.m_iWearable1 = npc.EquipItem("siren", "models/pickups/pickup_powerup_precision.mdl");
			SetVariantString("1.0");
			AcceptEntityInput(npc.m_iWearable1, "SetModelScale");
			*/
			return;
		}
	}
}