#pragma semicolon 1
#pragma newdecls required

static char g_ShootingSound[][] = {
	"weapons/sentry_shoot_mini.wav",
};

void ObjectSentrygun_MapStart()
{
	PrecacheSoundArray(g_ShootingSound);
	PrecacheModel("models/buildables/sentry1.mdl");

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
	build.Cost = 600;
	build.Health = 30;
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
		EmitSoundToAll(g_ShootingSound[GetRandomInt(0, sizeof(g_ShootingSound) - 1)], this.index, SNDCHAN_AUTO, 80, _, 0.8, 100);
	}
	public ObjectSentrygun(int client, const float vecPos[3], const float vecAng[3])
	{
		ObjectSentrygun npc = view_as<ObjectSentrygun>(ObjectGeneric(client, vecPos, vecAng, "models/buildables/sentry1.mdl", "0.75","50", {15.0, 15.0, 34.0},_,false));

		npc.SentryBuilding = true;
		npc.FuncCanBuild = ObjectGeneric_CanBuildSentry;
		func_NPCThink[npc.index] = ObjectSentrygun_ClotThink;
		SetRotateByDefaultReturn(npc.index, 180.0);
		SDKUnhook(npc.index, SDKHook_ThinkPost, ObjBaseThinkPost);
		SDKHook(npc.index, SDKHook_ThinkPost, ObjBaseThinkPostSentry);
		i_PlayerToCustomBuilding[client] = EntIndexToEntRef(npc.index);

		return npc;
	}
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
	if(npc.m_flGetClosestTargetTime < gameTime)
	{
		float DistanceLimit = 1000.0;
		if(Owner > MaxClients)
		{
			DistanceLimit *= view_as<Citizen>(Owner).m_fGunRangeBonus;
		}
		else
		{
			DistanceLimit *= Attributes_GetOnPlayer(Owner, 344, true, true);
		}
		
		npc.m_iTarget = GetClosestTarget(npc.index,_,DistanceLimit,.CanSee = true, .UseVectorDistance = true);
		npc.m_flGetClosestTargetTime = gameTime + GetRandomRetargetTime();
	}
	
	if(!IsValidEnemy(npc.index, npc.m_iTarget))
	{
		npc.m_iTarget = -1;
		npc.m_flGetClosestTargetTime = 0.0;
		return;
	}
	if(!Can_I_See_Enemy_Only(npc.index, npc.m_iTarget))
	{
		npc.m_iTarget = -1;
		npc.m_flGetClosestTargetTime = 0.0;
		return;
	}
<<<<<<< Updated upstream
=======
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
							float ratio = targetdist / DistanceLimit * (Store_HasNamedItem(Owner, "Sentry Bottom Path") >= 4 ? 0.5 : 0.7);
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
>>>>>>> Stashed changes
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
		view_as<CClotBody>(npc.index).GetAttachment("muzzle", origin, angles);
		ShootLaser(npc.index, "bullet_tracer01_red", origin, vecHit, false );
		npc.m_flNextMeleeAttack = gameTime + (0.25 * ReduceTime);
	//	npc.AddGesture("ACT_RANGE_ATTACK1", false);
		npc.PlayShootSound();
		if(IsValidEnemy(npc.index, target))
		{
<<<<<<< Updated upstream
			float damageDealt = 10.0;
			if(Owner <= MaxClients)
			{
				damageDealt *= Attributes_GetOnPlayer(Owner, 287, true);
=======
			canshoot = ObjShared_BuildingCostUsage(npc.index, Sentry_Path1_Rocket_MetalCost);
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

				bool IsBuildingCarried = IsPlayerCarringOrMounted(Owner, npc.index);
				if(IsBuildingCarried)
					damageDealt *= 0.85;

				// Sentry upgrades
				float upgrade_dmg = 1.0;
				float vecTarget2[3]; WorldSpaceCenter(target, vecTarget2);
				if(IsValidClient(Owner))
				{
					if(Store_HasNamedItem(Owner, "Sentry Bottom Path") >= 2) // Speedy Bullets
					{
						float targetdist = GetVectorDistance(vecSentry, vecTarget2);
						float ratio = targetdist / DistanceLimit * (Store_HasNamedItem(Owner, "Sentry Bottom Path") >= 4 ? 0.5 : 0.7);
						if(ratio > 1.0)
							ratio = 1.0;
						float totalmult = (Store_HasNamedItem(Owner, "Sentry Bottom Path") >= 4 ? (Sentry_Path3_MaximumDistMultUpgrade * ratio) : (Sentry_Path3_MinimumDistMult + ((Sentry_Path3_MaximumDistMult - Sentry_Path3_MinimumDistMult) * ratio)));
						upgrade_dmg *= totalmult;
					}

					if(Store_HasNamedItem(Owner, "Sentry Middle Path") >= 4) // Overheater
					{
						float maxmult = 1.0 + (Sentry_Path2_Overheat_MaxDamageMult * (Sentry_Path2_Overheat_Amount[npc.index] / Sentry_Path2_Overheat_Max));
						upgrade_dmg *= maxmult;
					}

					if(Store_HasNamedItem(Owner, "Sentry Top Path") >= 1) // High caliber
					{
						upgrade_dmg *= 1.25;
					}
					if(Store_HasNamedItem(Owner, "Sentry Bottom Path") >= 3) // Sniper Sentry
					{
						upgrade_dmg *= 2.25;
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
				}
				
				if(Store_HasNamedItem(Owner, "Sentry Bottom Path") < 2)
				{
					float falloff1[3]; WorldSpaceCenter(target, falloff1);
					float falloff2[3]; WorldSpaceCenter(npc.index, falloff2);
					float targetdist2 = GetVectorDistance(falloff1, falloff2);
					float ratio2 = targetdist2 / DistanceLimit * 0.3;
					if(ratio2 > 1.0)
						ratio2 = 1.0;
					float totalmult2 = Sentry_MaxFalloff - ((1.0 - Sentry_MaxFalloff) * ratio2);
					upgrade_dmg *= totalmult2;
					
				}
				

				damageDealt *= upgrade_dmg;
				SDKHooks_TakeDamage(target, npc.index, Owner, damageDealt, DMG_BULLET, -1, _, vecHit);
>>>>>>> Stashed changes
			}
			else
			{
				damageDealt = view_as<Citizen>(Owner).GetDamage();
			}

			if(ShouldNpcDealBonusDamage(target))
				damageDealt *= 3.0;
				
			SDKHooks_TakeDamage(target, npc.index, Owner, damageDealt, DMG_BULLET, -1, _, vecHit);
		}
	}
	delete swingTrace;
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
