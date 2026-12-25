#pragma semicolon 1
#pragma newdecls required

#define RAILGUN_PREPARE_SHOOT	"vehicles/apc/apc_start_loop3.wav"
#define RAILGUN_SHOOT	"ambient/explosions/explode_7.wav"
#define RAILGUN_START_CHARGE	"vehicles/apc/apc_shutdown.wav"
#define RAILGUN_END	"vehicles/apc/apc_slowdown_fast_loop5.wav"
#define RAILGUN_READY	"vehicles/tank_turret_start1.wav"
#define RAILGUN_READY_ALARM	"ambient/alarms/klaxon1.wav"
#define RAILGUN_ACTIVATED	"buttons/button1.wav"
#define RAILGUN_FIRE "weapons/sentry_shoot_mini.wav"

static float Railgun_MaxDistance = 1500.0;
static float Railgun_BaseDamage = 221.0;
static float Railgun_LaserRadius = 40.0;
static float Railgun_Cooldown = 10.0;
static float Railgun_Teslar_Duration = 6.0;
static float Railgun_Teslar_InflictRange = 300.0;
static float Railgun_Teslar_InflictDamageMult = 0.5;
static int Railgun_MetalCost = 30;
static int Railgun_WeakerShot_MetalCost = 200;
static int Railgun_Colors[4] = {255, 165, 0, 100};
static float Railgun_CooldownAddMax = 12.5;
static float Railgun_CooldownAdd[MAXPLAYERS] = {0.0, ...};
static int Railgun_ShotsPerformed[MAXPLAYERS] = {1, ...};
static bool Railgun_IsWeakerShot[MAXPLAYERS] = {false, ...};
static bool Railgun_CanShoot[MAXENTITIES] = {true, ...};
static bool Railgun_CanShootWeakerShot[MAXENTITIES] = {true, ...};
static float Railgun_IsOnUpgradeRange_ArtvinDontKillMe[MAXENTITIES] = {0.0, ...};

static bool Railgun_EntityHitByLightning[MAXENTITIES];

public void Railgun_SetUpgradeStatus(int entity, int client)
{
	int Owner = GetEntPropEnt(entity, Prop_Send, "m_hOwnerEntity");
	if(!IsValidClient(Owner))
	{
		return;
	}

	if(Owner == client)
		Railgun_IsOnUpgradeRange_ArtvinDontKillMe[entity] = GetGameTime() + 0.6;
}

void ObjectRailgun_MapStart()
{
	PrecacheModel("models/zombie_riot/buildings/mortar_2.mdl");
	PrecacheSound(RAILGUN_PREPARE_SHOOT);
	PrecacheSound(RAILGUN_SHOOT);
	PrecacheSound(RAILGUN_START_CHARGE);
	PrecacheSound(RAILGUN_END);
	PrecacheSound(RAILGUN_READY);
	PrecacheSound(RAILGUN_ACTIVATED);
	PrecacheSound(RAILGUN_READY_ALARM);
	PrecacheSound(RAILGUN_FIRE);

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Railgun");
	strcopy(data.Plugin, sizeof(data.Plugin), "obj_railgun");
	strcopy(data.Icon, sizeof(data.Icon), "");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Hidden;
	data.Func = ClotSummon;
	NPC_Add(data);

	BuildingInfo build;
	build.Section = 1;
	strcopy(build.Plugin, sizeof(build.Plugin), "obj_railgun");
	build.Cost = 1000;
	build.Health = 200;
	build.Cooldown = 30.0;
	build.Func = ObjectGeneric_CanBuildSentry;
	Building_Add(build);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3])
{
	return ObjectRailgun(client, vecPos, vecAng);
}

methodmap ObjectRailgun < ObjectGeneric
{
	public void PlayShootSound() 
	{
		EmitSoundToAll(RAILGUN_FIRE, this.index, SNDCHAN_AUTO, 80, _, 0.8, 100);
	}
	public ObjectRailgun(int client, const float vecPos[3], const float vecAng[3])
	{
		ObjectRailgun npc = view_as<ObjectRailgun>(ObjectGeneric(client, vecPos, vecAng, "models/zombie_riot/buildings/mortar_2.mdl", "0.7","50", {15.0, 15.0, 60.0},_,false));

		npc.SentryBuilding = true;
		npc.FuncCanBuild = ObjectGeneric_CanBuildSentry;
	//	func_NPCThink[npc.index] = ClotThink;
		func_NPCInteract[npc.index] = ClotInteract;
		func_NPCDeath[npc.index] = ObjectRailgun_Destroyed;
		ExplainBuildingInChat(client, 3);

		SetRotateByDefaultReturn(npc.index, 180.0);
		npc.SetActivity("RAIL_IDLE");		

		i_PlayerToCustomBuilding[client] = EntIndexToEntRef(npc.index);

		CreateTimer(0.1, Timer_RailgunThink, EntIndexToEntRef(npc.index), TIMER_FLAG_NO_MAPCHANGE|TIMER_REPEAT);

		return npc;
	}
}
void ObjectRailgun_Destroyed(int entity)
{
	ObjectRailgun npc = view_as<ObjectRailgun>(entity);
	if(IsValidEntity(npc.m_iWearable1))
		RemoveEntity(npc.m_iWearable1);
}
/*
static void ClotThink(ObjectRailgun npc)
{
	int Owner = GetEntPropEnt(npc.index, Prop_Send, "m_hOwnerEntity");
	if(!IsValidClient(Owner))
	{
		return;
	}
	float gameTime = GetGameTime(npc.index);
}
*/

static bool ClotInteract(int client, int weapon, ObjectHealingStation npc)
{
	int Owner = GetEntPropEnt(npc.index, Prop_Send, "m_hOwnerEntity");
	// Upgrade menu
	bool mounted = (Building_Mounted[Owner] == EntIndexToEntRef(npc.index));
	if(!mounted && Railgun_IsOnUpgradeRange_ArtvinDontKillMe[npc.index] > GetGameTime())
	{
		Railgun_UpgradeMenu(Owner, client);
		return true;
	}

	if(mounted)
	{
		float angles[3];
		GetClientEyeAngles(Owner, angles);
		if(angles[0] <= -85.0)
		{
			Railgun_UpgradeMenu(Owner, client);
			return true;
		}
	}

	// Railgun activation
	if(Owner != client)
		return false;
	
	if(f_MedicCallIngore[client] < GetGameTime())
		return false;
		
	if(!IsPlayerAlive(client) || TeutonType[client] != TEUTON_NONE)
		return false;

	if(Railgun_CanShoot[npc.index])
	{
		if(Store_HasNamedItem(client, "Railgun Bottom Path") >= 3)
		{
			if(f_BuildingIsNotReady[client] > GetGameTime())
			{
				if(Railgun_CanShootWeakerShot[client])
				{
					if(!ObjShared_BuildingCostUsage(npc.index, Railgun_WeakerShot_MetalCost * Railgun_ShotsPerformed[client]))
						return false;
						
					Railgun_ShotsPerformed[client]++;
					Railgun_IsWeakerShot[client] = true;
					Railgun_CooldownAdd[client] += 1.5;
					if(Railgun_CooldownAdd[client] > Railgun_CooldownAddMax)
						Railgun_CooldownAdd[client] = Railgun_CooldownAddMax;
				}
				else
				{
					return false;
				}
			}
			else
			{
				bool canshoot = true;
				if(Store_HasNamedItem(client, "Railgun Top Path") >= 1 || Store_HasNamedItem(client, "Railgun Bottom Path") >= 1)
				{
					canshoot = ObjShared_BuildingCostUsage(npc.index, Railgun_MetalCost);
				}
				if(!canshoot)
					return false;

				Railgun_ShotsPerformed[client] = 1;
				Railgun_CooldownAdd[client] = 0.0;
				Railgun_IsWeakerShot[client] = false;
			}

			BuildingRailgunShot(client, npc.index);
		}
		else
		{
			bool canshoot = true;
			if(Store_HasNamedItem(client, "Railgun Top Path") >= 1 || Store_HasNamedItem(client, "Railgun Bottom Path") >= 1)
			{
				canshoot = ObjShared_BuildingCostUsage(npc.index, Railgun_MetalCost);
			}
			if(!canshoot)
				return false;

			Railgun_IsWeakerShot[client] = false;
			Railgun_CooldownAdd[client] = 0.0;
			if(f_BuildingIsNotReady[client] > GetGameTime())
				return false;
			
			BuildingRailgunShot(client, npc.index);
		}
	}
	else
	{
		return false;
	}
	
	return true;
}

public void BuildingRailgunShot(int client, int Railgun)
{
	CClotBody npc = view_as<CClotBody>(Railgun);
	npc.SetActivity("RAIL_FIRE");		
	float pos[3];
	GetEntPropVector(Railgun, Prop_Data, "m_vecAbsOrigin", pos);
	EmitSoundToAll(RAILGUN_ACTIVATED, Railgun, _, 90, _, 0.8);
	EmitSoundToAll(RAILGUN_ACTIVATED, Railgun, _, 90, _, 0.8);
	EmitSoundToAll(RAILGUN_PREPARE_SHOOT, Railgun, _, 90, _, 0.8);
	EmitSoundToAll(RAILGUN_PREPARE_SHOOT, Railgun, _, 90, _, 0.8);
	Railgun_CanShootWeakerShot[client] = false;
	DataPack pack;
	CreateDataTimer(0.75, RailgunFire, pack, TIMER_FLAG_NO_MAPCHANGE);
	pack.WriteCell(EntIndexToEntRef(Railgun));
	pack.WriteCell(EntIndexToEntRef(client));
	CreateTimer(Railgun_Cooldown - 0.5, RailgunFire_DeleteSound, Railgun, TIMER_FLAG_NO_MAPCHANGE);
	float cooldown = Railgun_Cooldown;
	if(Store_HasNamedItem(client, "Railgun Bottom Path") >= 1)
	{
		cooldown *= 1.30;
	} 
	f_BuildingIsNotReady[client] = GetGameTime() + (cooldown + Railgun_CooldownAdd[client]);
}
public Action RailgunFire(Handle timer, DataPack pack)
{
	pack.Reset();
	int obj = EntRefToEntIndex(pack.ReadCell());
	int client = EntRefToEntIndex(pack.ReadCell());

	if(IsValidClient(client) && IsPlayerAlive(client) && IsValidEntity(obj))
	{
		float pos[3];
		GetEntPropVector(obj, Prop_Data, "m_vecAbsOrigin", pos);
		CreateEarthquake(pos, 0.5, 200.0, 8.0, 255.0);
		StopSound(obj, SNDCHAN_AUTO, RAILGUN_PREPARE_SHOOT);
		StopSound(obj, SNDCHAN_AUTO, RAILGUN_PREPARE_SHOOT);
		EmitSoundToAll(RAILGUN_SHOOT, obj, _, 90, _, 0.8);
		EmitSoundToAll(RAILGUN_SHOOT, obj, _, 90, _, 0.8);
		Railgun_Boom(client, obj);
		float flPos[3]; // original
		GetEntPropVector(obj, Prop_Data, "m_vecAbsOrigin", flPos);
		flPos[2] += 50.0;
	//	flAng[1] += 33.0;
		TE_Particle("halloween_boss_axe_hit_sparks", flPos, NULL_VECTOR, NULL_VECTOR, -1, _, _, _, _, _, _, _, _, _, 0.0);
		ParticleEffectAt(flPos, "eotl_pyro_pool_explosion_streaks", 1.0);
		if(!Railgun_IsWeakerShot[client])
		{
			DataPack pack2;
			CreateDataTimer(1.5, RailgunFire_ReloadStart, pack2, TIMER_FLAG_NO_MAPCHANGE);
			pack2.WriteCell(EntIndexToEntRef(obj));
			pack2.WriteCell(EntIndexToEntRef(client));
			CreateTimer(0.5, Railgun_AllowRefire, EntIndexToEntRef(client), TIMER_FLAG_NO_MAPCHANGE);
		}
		else
		{
			CreateTimer(0.5, Railgun_AllowRefire, EntIndexToEntRef(client), TIMER_FLAG_NO_MAPCHANGE);
		}
	}		
	return Plugin_Stop;
}
static void Railgun_Boom(int client, int obj)
{
	bool IsBuildingCarried = IsPlayerCarringOrMounted(client, obj);
	
	float Strength = Railgun_BaseDamage;
	if(IsBuildingCarried)
	{
		if(Store_HasNamedItem(client, "Railgun Bottom Path") >= 1 || Store_HasNamedItem(client, "Railgun Top Path") >= 1)
		{
			Strength *= 0.75;
		}
		else
		{
			Strength *= 0.9;
		}
	}

	if(Arena_Mode())
		Strength *= 0.75;

	float attack_speed;
	attack_speed = 1.0 / Attributes_GetOnPlayer(client, 343, true, true); //Sentry attack speed bonus
	Strength = attack_speed * Strength * Attributes_GetOnPlayer(client, 287, true);			//Sentry damage bonus
	
	float range = Railgun_MaxDistance;
	range *= Attributes_GetOnPlayer(client, 344, true, true);			//Sentry Range bonus

	float laser_radius = Railgun_LaserRadius;

	static float angles[3];
	static float startPoint[3];

	if(!IsBuildingCarried)
	{
		GetEntPropVector(obj, Prop_Data, "m_angRotation", angles);
		GetEntPropVector(obj, Prop_Data, "m_vecAbsOrigin", startPoint);
		startPoint[2] += 50.0;
	}
	else
	{
		GetClientEyePosition(client, startPoint);
		GetClientEyeAngles(client, angles);
	}

	// Upgrade Logic
	if(Store_HasNamedItem(client, "Railgun Top Path") >= 1)
	{
		laser_radius *= 1.15;
		Strength *= 0.9;
	}

	if(Store_HasNamedItem(client, "Railgun Bottom Path") >= 1)
	{
		Strength *= 1.25;
	}

	if(Railgun_IsWeakerShot[client])
	{
		Strength *= 0.35;
		laser_radius *= 0.5;
		range *= 0.5;
	}
	
	Player_Laser_Logic Laser;
	Laser.client = client;
	Laser.Radius = laser_radius;
	Laser.damagetype = DMG_PLASMA;
	if(Store_HasNamedItem(client, "Railgun Bottom Path") >= 2)
	{
		Laser.max_targets = 6;
	} 
	Laser.DoForwardTrace_Custom(angles, startPoint, range);
	Railgun_Damage(Laser, Strength);
	DoPlayerLaserEffectsBigger(Laser, Railgun_Colors);

	ParticleEffectAt(Laser.End_Point, "ExplosionCore_MidAir_Flare", 0.25);
	CreateExplosion(client, Laser.End_Point, 0.0, 0, 0);
}
static void Railgun_Damage(Player_Laser_Logic Laser, float damage)
{
	float TargetsHitFallOff = 1.0;
	Laser.Enumerate_Simple();

	float Falloff = LASER_AOE_DAMAGE_FALLOFF;

	if(Laser.target_hitfalloff)
		Falloff = Laser.target_hitfalloff;
	
	// first make it so every target is hit by the laser
	for (int loop1 = 0; loop1 < sizeof(i_Ruina_Laser_BEAM_HitDetected); loop1++)
	{
		//get victims from the "Enumerate_Simple"
		int victim = i_Ruina_Laser_BEAM_HitDetected[loop1];
		if(!victim)
			break;	//no more targets are left, break the loop!

		Railgun_EntityHitByLightning[victim] = true;
	}

	bool First_Target_Hit = true;
	for (int loop = 0; loop < sizeof(i_Ruina_Laser_BEAM_HitDetected); loop++)
	{
		//get victims from the "Enumerate_Simple"
		int victim = i_Ruina_Laser_BEAM_HitDetected[loop];
		if(!victim)
			break;	//no more targets are left, break the loop!

		float playerPos[3];
		GetEntPropVector(victim, Prop_Send, "m_vecOrigin", playerPos, 0);
		//float Dist = GetVectorDistance(Laser.Start_Point, playerPos);

		//somehow negative damage. invert.
		if (damage < 0)
			damage *= -1.0;

		if(damage > 0.0)
		{
			if(First_Target_Hit)
			{
				if(Store_HasNamedItem(Laser.client, "Railgun Bottom Path") >= 2)
				{
					damage *= 1.25;
				}
				damage *= 1.55;
				First_Target_Hit = false;
			}

			if(Store_HasNamedItem(Laser.client, "Railgun Bottom Path") >= 2)
			{
				if(b_thisNpcIsARaid[victim])
				{
					damage *= 1.25;
				}
			}

			float vecForward[3];
			GetAngleVectors(Laser.Angles, vecForward, NULL_VECTOR, NULL_VECTOR);
			float CalcDamageForceVec[3]; CalculateDamageForce(vecForward, 10000.0, CalcDamageForceVec);
			Laser.DoDamage(victim, damage*TargetsHitFallOff, -1, CalcDamageForceVec);
			
			TargetsHitFallOff *= Falloff;
		}
		
		if(Store_HasNamedItem(Laser.client, "Railgun Top Path") >= 2)
		{
			ApplyStatusEffect(Laser.client, victim, "Teslar Shock", (b_thisNpcIsARaid[victim] ? Railgun_Teslar_Duration * 0.5 : Railgun_Teslar_Duration));

			if(Store_HasNamedItem(Laser.client, "Railgun Top Path") >= 3)
			{
				float range = Railgun_Teslar_InflictRange;
				range *= Attributes_GetOnPlayer(Laser.client, 344, true, true);
				float victimPos[3]; WorldSpaceCenter(victim, victimPos);
				victimPos[2] += 40.0;

				float og_damage = damage * Railgun_Teslar_InflictDamageMult;
				for (int loop2 = 6; loop2 > 0; loop2--)
				{
					int enemy = GetClosestTargetNotAffectedByTeslar(Laser.client, victimPos, range);
					if(IsValidEntity(enemy))
					{
						damage = (og_damage * (0.15 * loop2));
						ApplyStatusEffect(Laser.client, enemy, "Teslar Shock", (b_thisNpcIsARaid[victim] ? Railgun_Teslar_Duration * 0.5 : Railgun_Teslar_Duration));
						if(Store_HasNamedItem(Laser.client, "Railgun Top Path") >= 4)
						{
							SDKHooks_TakeDamage(enemy, Laser.client, Laser.client, damage, DMG_PLASMA, -1, {0.0, 0.0, -50000.0}, victimPos);
						}
						float EnemyVecPos[3]; WorldSpaceCenter(enemy, EnemyVecPos);
						Railgun_BeamEffects(victimPos, EnemyVecPos, Railgun_Colors, 10.0);
						GetEntPropVector(enemy, Prop_Data, "m_vecAbsOrigin", victimPos);
						victimPos[2] += 40.0;
					}
					else
					{
						break;
					}
				}
			}
		}
	}
	Zero(Railgun_EntityHitByLightning); //delete this logic.
}

// NEW STUFF
public Action Railgun_AllowRefire(Handle timer, int ref)
{
	int client = EntRefToEntIndex(ref);
	if(IsValidClient(client))
	{
		Railgun_CanShootWeakerShot[client] = true;	
	}
	return Plugin_Stop;
}
static void Railgun_BeamEffects(float startPoint[3], float endPoint[3], int color[4], float diameter)
{
	int colorLayer4[4];
	SetColorRGBA(colorLayer4, color[0], color[1], color[2], color[3]);
	int colorLayer3[4];
	SetColorRGBA(colorLayer3, colorLayer4[0] * 7 + 255 / 8, colorLayer4[1] * 7 + 255 / 8, colorLayer4[2] * 7 + 255 / 8, color[3]);
	int colorLayer2[4];
	SetColorRGBA(colorLayer2, colorLayer4[0] * 6 + 510 / 8, colorLayer4[1] * 6 + 510 / 8, colorLayer4[2] * 6 + 510 / 8, color[3]);
	int colorLayer1[4];
	SetColorRGBA(colorLayer1, colorLayer4[0] * 5 + 765 / 8, colorLayer4[1] * 5 + 765 / 8, colorLayer4[2] * 5 + 765 / 8, color[3]);
	TE_SetupBeamPoints(startPoint, endPoint, g_Ruina_BEAM_Laser, 0, 0, 0, 0.3, ClampBeamWidth(diameter * 0.3 * 1.28), ClampBeamWidth(diameter * 0.3 * 1.28), 0, 1.0, colorLayer1, 3);
	TE_SendToAll(0.0);
	TE_SetupBeamPoints(startPoint, endPoint, g_Ruina_BEAM_Laser, 0, 0, 0, 0.3, ClampBeamWidth(diameter * 0.5 * 1.28), ClampBeamWidth(diameter * 0.5 * 1.28), 0, 1.0, colorLayer2, 3);
	TE_SendToAll(0.0);
//	TE_SetupBeamPoints(startPoint, endPoint, g_Ruina_BEAM_Laser, 0, 0, 0, 0.11, ClampBeamWidth(diameter * 0.8 * 1.28), ClampBeamWidth(diameter * 0.8 * 1.28), 0, 1.0, colorLayer3, 3);
//	TE_SendToAll(0.0);
// I have removed one TE as its way too many te's at once.
	TE_SetupBeamPoints(startPoint, endPoint, g_Ruina_BEAM_Laser, 0, 0, 0, 0.3, ClampBeamWidth(diameter * 1.28), ClampBeamWidth(diameter * 1.28), 0, 1.0, colorLayer4, 3);
	TE_SendToAll(0.0);
	int glowColor[4];
	SetColorRGBA(glowColor, color[0], color[1], color[2], color[3]);
	TE_SetupBeamPoints(startPoint, endPoint, g_Ruina_BEAM_Glow, 0, 0, 0, 0.3, ClampBeamWidth(diameter * 1.28), ClampBeamWidth(diameter * 1.28), 0, 5.0, glowColor, 0);
	TE_SendToAll(0.0);
}
stock int GetClosestTargetNotAffectedByTeslar(int client, float EntityLocation[3], float range)
{
	float TargetDistance = 0.0; 
	int ClosestTarget = 0; 

	for(int targ; targ<MAXENTITIES; targ++)
	{
		int baseboss_index = targ;
		if (IsValidEnemy(client, baseboss_index) && !Railgun_EntityHitByLightning[baseboss_index] && GetTeam(baseboss_index) != GetTeam(client))
		{
			float TargetLocation[3]; 
			GetEntPropVector( baseboss_index, Prop_Data, "m_vecAbsOrigin", TargetLocation ); 
			float distance = GetVectorDistance( EntityLocation, TargetLocation, true );  
				
			if(distance <= (range * range))
			{
				if( TargetDistance ) 
				{
					if( distance < TargetDistance ) 
					{
						ClosestTarget = baseboss_index; 
						TargetDistance = distance;          
					}
				} 
				else 
				{
					ClosestTarget = baseboss_index; 
					TargetDistance = distance;
				}
			}
		}
	}
	if(IsValidEntity(ClosestTarget))
	{
		Railgun_EntityHitByLightning[ClosestTarget] = true;
	}
	return ClosestTarget; 
}

static int Railgun_PointsLeft(int client)
{
	int level = Object_MaxSupportBuildings(client, true);	// 1 - 16

	/*
	if(Store_HasNamedItem(client, "Construction Novice"))
		level++;
	
	if(Store_HasNamedItem(client, "Construction Apprentice"))
		level++;
	
	if(Store_HasNamedItem(client, "Construction Worker"))
		level++;
	
	if(Store_HasNamedItem(client, "Construction Expert"))
		level++;
	*/
	
	if(Store_HasNamedItem(client, "Construction Master"))
		level++;
	
	if(Store_HasNamedItem(client, "Construction Killer"))
		level += 5;

	if(Store_HasNamedItem(client, "Wildingen's Elite Building Components"))	// lol
		level += 10;

	if(Store_HasNamedItem(client, "Engineering Repair Handling book"))
		level++;
	
	if(Store_HasNamedItem(client, "Alien Repair Handling book"))
		level++;
	
	if(Store_HasNamedItem(client, "Cosmic Repair Handling book"))
		level++;

	switch(Store_HasNamedItem(client, "Railgun Top Path"))
	{
		case 1: level -= 2;
		case 2: level -= 6;
		case 3: level -= 12;
		case 4: level -= 19;
	}

	switch(Store_HasNamedItem(client, "Railgun Bottom Path"))
	{
		case 1: level -= 3;
		case 2: level -= 7;
		case 3: level -= 13;
		case 4: level -= 20;
	}

	return level;
}

static void Railgun_UpgradeMenu(int client, int viewer)
{
	bool owner = client == viewer;
	
	Menu menu = new Menu(Railgun_UpgradeMenuH);
	
	SetGlobalTransTarget(viewer);
	int points = Railgun_PointsLeft(client);
	if(points >= 0)
	{
		menu.SetTitle("%t\n \nUpgrade Tokens: %d (%t)\n ", "Railgun", points, "Building Upgrades");
	}
	else
	{
		menu.SetTitle("%t\n \nYou're in Banana dept! Railgun wont shoot!: %d (%t)\n ", "Railgun", points, "Building Upgrades");	
	}
	
	char buffer[512];
	
	char path1_upgradename[64] = "";
	char tempbuffer[64] = "";
	char path1_desc1[128] = "";
	char path1_desc2[128] = "";
	int path1_upgradecost = 0;
	char path1_upgradeid[8] = "";
	switch(Store_HasNamedItem(client, "Railgun Top Path"))
	{
		case 1:
		{
			FormatEx(path1_upgradename, sizeof(path1_upgradename), "%s", "Electric Shock");
			FormatEx(tempbuffer, sizeof(tempbuffer), "%s Desc 1", path1_upgradename);
			FormatEx(path1_desc1, sizeof(path1_desc1), "%t", tempbuffer);
			FormatEx(tempbuffer, sizeof(tempbuffer), "%s Desc 2", path1_upgradename);
			FormatEx(path1_desc2, sizeof(path1_desc2), "%t\n ", tempbuffer);
			path1_upgradecost = 4;
			path1_upgradeid = "2";
		}
		case 2:
		{
			FormatEx(path1_upgradename, sizeof(path1_upgradename), "%s", "Shockwave Infliction");
			FormatEx(tempbuffer, sizeof(tempbuffer), "%s Desc 1", path1_upgradename);
			FormatEx(path1_desc1, sizeof(path1_desc1), "%t", tempbuffer);
			FormatEx(tempbuffer, sizeof(tempbuffer), "%s Desc 2", path1_upgradename);
			FormatEx(path1_desc2, sizeof(path1_desc2), "%t\n ", tempbuffer);
			path1_upgradecost = 6;
			path1_upgradeid = "3";
		}
		case 3:
		{
			FormatEx(path1_upgradename, sizeof(path1_upgradename), "%s", "Electrical Rampage");
			FormatEx(tempbuffer, sizeof(tempbuffer), "%s Desc 1", path1_upgradename);
			FormatEx(path1_desc1, sizeof(path1_desc1), "%t", tempbuffer);
			FormatEx(tempbuffer, sizeof(tempbuffer), "%s Desc 2", path1_upgradename);
			FormatEx(path1_desc2, sizeof(path1_desc2), "%t\n ", tempbuffer);
			path1_upgradecost = 7;
			path1_upgradeid = "4";
		}
		case 4:
		{
			FormatEx(path1_upgradename, sizeof(path1_upgradename), "%s", "Electrical Rampage");
			FormatEx(tempbuffer, sizeof(tempbuffer), "%s Desc 1", path1_upgradename);
			FormatEx(path1_desc1, sizeof(path1_desc1), "%t", tempbuffer);
			FormatEx(tempbuffer, sizeof(tempbuffer), "%s Desc 2", path1_upgradename);
			FormatEx(path1_desc2, sizeof(path1_desc2), "%t\n ", tempbuffer);
		}
		default:
		{
			if(Store_HasNamedItem(client, "Railgun Bottom Path") >= 1)
			{
				FormatEx(path1_upgradename, sizeof(path1_upgradename), "%s", "/////////////");
				FormatEx(path1_desc1, sizeof(path1_desc1), "%t", "Path Blocked");
				FormatEx(path1_desc2, sizeof(path1_desc2), "%s", "/////////////\n ");
			}
			else
			{
				FormatEx(path1_upgradename, sizeof(path1_upgradename), "%s", "Wider Cannon");
				FormatEx(tempbuffer, sizeof(tempbuffer), "%s Desc 1", path1_upgradename);
				FormatEx(path1_desc1, sizeof(path1_desc1), "%t", tempbuffer);
				FormatEx(tempbuffer, sizeof(tempbuffer), "%s Desc 2", path1_upgradename);
				FormatEx(path1_desc2, sizeof(path1_desc2), "%t\n ", tempbuffer);
				path1_upgradecost = 2;
				path1_upgradeid = "1";
			}
		}
	}
	FormatEx(buffer, sizeof(buffer), "%t [%d Upgrade Tokens]", path1_upgradename, path1_upgradecost);
	if(Store_HasNamedItem(client, "Railgun Bottom Path") >= 1)
	{
		char textasd[64]; FormatEx(textasd, sizeof(textasd), "%t", path1_upgradename);
		menu.AddItem("", textasd, ITEMDRAW_DISABLED);
	}
	else
	{
		if(Store_HasNamedItem(client, "Railgun Top Path") >= 4)
		{
			char textasd[64]; FormatEx(textasd, sizeof(textasd), "%t", path1_upgradename);
			menu.AddItem("", textasd, ITEMDRAW_DISABLED);
		}
		else
		{
			menu.AddItem(path1_upgradeid, buffer, (!owner || points < path1_upgradecost) ? ITEMDRAW_DISABLED : ITEMDRAW_DEFAULT);
		}
	}
	menu.AddItem("", path1_desc1, ITEMDRAW_DISABLED);
	menu.AddItem("", path1_desc2, ITEMDRAW_DISABLED);
	
	char path2_upgradename[64] = "";
	char tempbuffer2[64] = "";
	char path2_desc1[128] = "";
	char path2_desc2[128] = "";
	int path2_upgradecost = 0;
	char path2_upgradeid[8] = "";
	switch(Store_HasNamedItem(client, "Railgun Bottom Path"))
	{
		case 1:
		{
			FormatEx(path2_upgradename, sizeof(path2_upgradename), "%s", "Concentrated Shot");
			FormatEx(tempbuffer2, sizeof(tempbuffer2), "%s Desc 1", path2_upgradename);
			FormatEx(path2_desc1, sizeof(path2_desc1), "%t", tempbuffer2);
			FormatEx(tempbuffer2, sizeof(tempbuffer2), "%s Desc 2", path2_upgradename);
			FormatEx(path2_desc2, sizeof(path2_desc2), "%t\n ", tempbuffer2);
			path2_upgradecost = 5;
			path2_upgradeid = "6";
		}
		case 2:
		{
			FormatEx(path2_upgradename, sizeof(path2_upgradename), "%s", "Metal Powered Railgun");
			FormatEx(tempbuffer2, sizeof(tempbuffer2), "%s Desc 1", path2_upgradename);
			FormatEx(path2_desc1, sizeof(path2_desc1), "%t", tempbuffer2);
			FormatEx(tempbuffer2, sizeof(tempbuffer2), "%s Desc 2", path2_upgradename);
			FormatEx(path2_desc2, sizeof(path2_desc2), "%t\n ", tempbuffer2);
			path2_upgradecost = 6;
			path2_upgradeid = "7";
		}
		case 3:
		{
			FormatEx(path2_upgradename, sizeof(path2_upgradename), "%s", "Anti-Raid Railgun");
			FormatEx(tempbuffer2, sizeof(tempbuffer2), "%s Desc 1", path2_upgradename);
			FormatEx(path2_desc1, sizeof(path2_desc1), "%t", tempbuffer2);
			FormatEx(tempbuffer2, sizeof(tempbuffer2), "%s Desc 2", path2_upgradename);
			FormatEx(path2_desc2, sizeof(path2_desc2), "%t\n ", tempbuffer2);
			path2_upgradecost = 7;
			path2_upgradeid = "8";
		}
		case 4:
		{
			FormatEx(path2_upgradename, sizeof(path2_upgradename), "%s", "Anti-Raid Railgun");
			FormatEx(tempbuffer2, sizeof(tempbuffer2), "%s Desc 1", path2_upgradename);
			FormatEx(path2_desc1, sizeof(path2_desc1), "%t", tempbuffer2);
			FormatEx(tempbuffer2, sizeof(tempbuffer2), "%s Desc 2", path2_upgradename);
			FormatEx(path2_desc2, sizeof(path2_desc2), "%t\n ", tempbuffer2);
		}
		default:
		{
			if(Store_HasNamedItem(client, "Railgun Top Path") >= 1)
			{
				FormatEx(path2_upgradename, sizeof(path2_upgradename), "%s", "/////////////");
				FormatEx(path2_desc1, sizeof(path2_desc1), "%t", "Path Blocked");
				FormatEx(path2_desc2, sizeof(path2_desc2), "%s", "/////////////\n ");
			}
			else
			{
				FormatEx(path2_upgradename, sizeof(path2_upgradename), "%s", "Extra Energy");
				FormatEx(tempbuffer2, sizeof(tempbuffer2), "%s Desc 1", path2_upgradename);
				FormatEx(path2_desc1, sizeof(path2_desc1), "%t", tempbuffer2);
				FormatEx(tempbuffer2, sizeof(tempbuffer2), "%s Desc 2", path2_upgradename);
				FormatEx(path2_desc2, sizeof(path2_desc2), "%t\n ", tempbuffer2);
				path2_upgradecost = 3;
				path2_upgradeid = "5";
			}
		}
	}
				
	FormatEx(buffer, sizeof(buffer), "%t [%d Upgrade Tokens]", path2_upgradename, path2_upgradecost);
	if(Store_HasNamedItem(client, "Railgun Top Path") >= 1)
	{
		char textasd[64]; FormatEx(textasd, sizeof(textasd), "%t", path2_upgradename);
		menu.AddItem("", textasd, ITEMDRAW_DISABLED);
	}
	else
	{
		if(Store_HasNamedItem(client, "Railgun Bottom Path") >= 4)
		{
			char textasd[64]; FormatEx(textasd, sizeof(textasd), "%t", path2_upgradename);
			menu.AddItem("", textasd, ITEMDRAW_DISABLED);
		}
		else
		{
			menu.AddItem(path2_upgradeid, buffer, (!owner || points < path2_upgradecost) ? ITEMDRAW_DISABLED : ITEMDRAW_DEFAULT);
		}
	}
	menu.AddItem("", path2_desc1, ITEMDRAW_DISABLED);
	menu.AddItem("", path2_desc2, ITEMDRAW_DISABLED);
	
	menu.Pagination = 0;
	menu.ExitButton = true;
	menu.Display(viewer, MENU_TIME_FOREVER);
	AnyMenuOpen[viewer] = 1;
}

public int Railgun_UpgradeMenuH(Menu menu, MenuAction action, int client, int choice)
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
					Railgun_UpgradeMenu(client, client);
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
					Store_SetNamedItem(client, "Railgun Top Path", number);
				}
				case 5, 6, 7, 8:
				{
					Store_SetNamedItem(client, "Railgun Bottom Path", number - 4);
				}
			}

			ClientCommand(client, "playgamesound \"mvm/mvm_money_pickup.wav\"");
			Railgun_UpgradeMenu(client, client);
		}
	}
	return 0;
}

public Action Timer_RailgunThink(Handle timer, int ref)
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

		if(Store_HasNamedItem(owner, "Railgun Bottom Path") >= 1 || Store_HasNamedItem(owner, "Railgun Top Path") >= 1)
		{
			ObjectRailgun railgun = view_as<ObjectRailgun>(entity);
			if(!IsValidEntity(railgun.m_iWearable1))
			{
				char model[128];
				if(Store_HasNamedItem(owner, "Railgun Bottom Path") >= 1)
				{
					FormatEx(model, sizeof(model), "models/pickups/pickup_powerup_strength.mdl");
				}
				else
				{
					FormatEx(model, sizeof(model), "models/pickups/pickup_powerup_crit.mdl");
				}
				railgun.m_iWearable1 = railgun.EquipItemSeperate(model, "spin", _, 0.35, 60.0);
				SetVariantString("1.0");
				AcceptEntityInput(railgun.m_iWearable1, "SetModelScale");
			}
		}
	}

	//if(entity != INVALID_ENT_REFERENCE)
		//RailgunChangeModel(owner, entity); // don't need it

	if(Railgun_PointsLeft(owner) < 0)
	{
		Railgun_CanShoot[entity] = false;
	}
	else
	{
		Railgun_CanShoot[entity] = true;
	}

	return entity == INVALID_ENT_REFERENCE ? Plugin_Stop : Plugin_Continue;
}

// Miscelaneous	
public Action RailgunFire_ReloadStart(Handle timer, DataPack pack)
{
	pack.Reset();
	int obj = EntRefToEntIndex(pack.ReadCell());
	int client = EntRefToEntIndex(pack.ReadCell());
	if(IsValidClient(client) && IsPlayerAlive(client) && IsValidEntity(obj))
	{
		EmitSoundToAll(RAILGUN_START_CHARGE, obj, _, 90, _, 0.8);
		EmitSoundToAll(RAILGUN_START_CHARGE, obj, _, 90, _, 0.8);

		CClotBody npc = view_as<CClotBody>(obj);
		DataPack pack2;
		CreateDataTimer((Railgun_Cooldown * 0.5) - 1.5, RailgunFire_ReloadMiddle, pack2, TIMER_FLAG_NO_MAPCHANGE);
		pack2.WriteCell(EntIndexToEntRef(obj));
		pack2.WriteCell(EntIndexToEntRef(client));
		npc.SetActivity("RAIL_IDLE");		
	}
	return Plugin_Stop;
}
public Action RailgunFire_ReloadMiddle(Handle timer, DataPack pack)
{
	pack.Reset();
	int obj = EntRefToEntIndex(pack.ReadCell());
	int client = EntRefToEntIndex(pack.ReadCell());
	if(IsValidClient(client) && IsPlayerAlive(client) && IsValidEntity(obj))
	{
		EmitSoundToAll(RAILGUN_READY, obj, _, 90, _, 0.8);
		EmitSoundToAll(RAILGUN_READY, obj, _, 90, _, 0.8);
		
		DataPack pack2;
		CreateDataTimer((Railgun_Cooldown * 0.5) - 1.0, RailgunFire_ReloadEnd, pack2, TIMER_FLAG_NO_MAPCHANGE);
		pack2.WriteCell(EntIndexToEntRef(obj));
		pack2.WriteCell(EntIndexToEntRef(client));
	}
	return Plugin_Stop;
}
public Action RailgunFire_ReloadEnd(Handle timer, DataPack pack)
{
	pack.Reset();
	int obj = EntRefToEntIndex(pack.ReadCell());
	int client = EntRefToEntIndex(pack.ReadCell());
	if(IsValidClient(client) && IsPlayerAlive(client) && IsValidEntity(obj))
	{
		EmitSoundToAll(RAILGUN_READY_ALARM, obj, _, 90, _, 0.8);
		EmitSoundToAll(RAILGUN_READY_ALARM, obj, _, 90, _, 0.8);
	}
	return Plugin_Stop;
}
public Action RailgunFire_DeleteSound(Handle timer, int obj)
{
	if(IsValidEntity(obj))
	{
		StopSound(obj, SNDCHAN_AUTO, RAILGUN_READY);
		StopSound(obj, SNDCHAN_AUTO, RAILGUN_END);
		StopSound(obj, SNDCHAN_AUTO, RAILGUN_START_CHARGE);
		StopSound(obj, SNDCHAN_AUTO, RAILGUN_ACTIVATED);
	}
	return Plugin_Stop;
}