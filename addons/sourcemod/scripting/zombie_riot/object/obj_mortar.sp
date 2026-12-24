#pragma semicolon 1
#pragma newdecls required

#define MORTAR_SHOT	"weapons/mortar/mortar_fire1.wav"
#define MORTAR_BOOM	"beams/beamstart5.wav"

#define MORTAR_SHOT_INCOMMING	"weapons/mortar/mortar_shell_incomming1.wav"
#define MORTAR_BOTTOM_PATH_ACTIVATE	"items/cart_explode_trigger.wav"

#define MORTAR_RELOAD	"vehicles/tank_readyfire1.wav"

static const char Mortar_ExplosionSounds[][] = {
	"ambient/explosions/explode_3.wav",
	"ambient/explosions/explode_4.wav",
	"ambient/explosions/explode_9.wav",
};

static const char g_ShootingSound[] = "weapons/sentry_shoot_mini.wav";
static float Mortar_ExplosionRange = 350.0;
static float Mortar_ExplosionDamage = 210.0;
static float Mortar_Cooldown = 10.0;
static float Mortar_Path1_FireDamage = 10.0;
static float Mortar_Path1_FireRange = 200.0;
static float Mortar_Path1_FireDuration = 6.0;
static int Mortar_MetalCost = 20;

static int Mortar_ChargesMax[MAXENTITIES];
static int Mortar_Charges[MAXENTITIES];
static bool Mortar_CanShoot[MAXENTITIES] = {true, ...};
static bool Mortar_ClosestTargetCheck[MAXPLAYERS] = {false, ...};
static float Mortar_IsOnUpgradeRange_ArtvinDontKillMe[MAXENTITIES] = {0.0, ...};

static int mortarid;
void ObjectMortar_MapStart()
{
	PrecacheSound(g_ShootingSound);
	PrecacheModel("models/zombie_riot/buildings/mortar_2.mdl");
	PrecacheModel("models/pickups/pickup_powerup_precision.mdl");
	PrecacheModel("models/pickups/pickup_powerup_supernova.mdl");
	PrecacheSound(MORTAR_SHOT);
	PrecacheSound(MORTAR_BOOM);
	PrecacheSound(MORTAR_SHOT_INCOMMING);
	PrecacheSound(MORTAR_RELOAD);
	PrecacheSound(MORTAR_BOTTOM_PATH_ACTIVATE);
	for (int i = 0; i < (sizeof(Mortar_ExplosionSounds));	   i++) { PrecacheSound(Mortar_ExplosionSounds[i]);	   }

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Mortar");
	strcopy(data.Plugin, sizeof(data.Plugin), "obj_mortar");
	strcopy(data.Icon, sizeof(data.Icon), "");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Hidden;
	data.Func = ClotSummon;
	mortarid = NPC_Add(data);
	
	BuildingInfo build;
	build.Section = 1;
	strcopy(build.Plugin, sizeof(build.Plugin), "obj_mortar");
	build.Cost = 1000;
	build.Health = 200;
	build.Cooldown = 30.0;
	build.Func = ObjectGeneric_CanBuildSentry;
	Building_Add(build);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3])
{
	return ObjectMortar(client, vecPos, vecAng);
}

methodmap ObjectMortar < ObjectGeneric
{
	public void PlayShootSound() 
	{
		EmitSoundToAll(g_ShootingSound, this.index, SNDCHAN_AUTO, 80, _, 0.8, 100);
	}
	public ObjectMortar(int client, const float vecPos[3], const float vecAng[3])
	{
		ObjectMortar npc = view_as<ObjectMortar>(ObjectGeneric(client, vecPos, vecAng, "models/zombie_riot/buildings/mortar_2.mdl", "0.7","50", {15.0, 15.0, 100.0},_,false));

		npc.SentryBuilding = true;
		npc.FuncCanBuild = ObjectGeneric_CanBuildSentry;
		func_NPCThink[npc.index] = ClotThink;
		func_NPCInteract[npc.index] = ClotInteract;
		func_NPCDeath[npc.index] = ObjectMortar_Destroyed;
		npc.SetActivity("MORTAR_IDLE");
		ExplainBuildingInChat(client, 3);

		SetRotateByDefaultReturn(npc.index, 180.0);
		i_PlayerToCustomBuilding[client] = EntIndexToEntRef(npc.index);

		CreateTimer(0.1, Timer_MortarThink, EntIndexToEntRef(npc.index), TIMER_FLAG_NO_MAPCHANGE|TIMER_REPEAT);
		Mortar_Charges[npc.index] = 0;
		Mortar_ChargesMax[npc.index] = Store_HasNamedItem(client, "Mortar Bottom Path");
		if(Mortar_ChargesMax[npc.index] > 3)
			Mortar_ChargesMax[npc.index] = 3;
		
		npc.m_flAbilityOrAttack1 = GetGameTime() + Mortar_Cooldown;
		return npc;
	}
}
void ObjectMortar_Destroyed(int entity)
{
	ObjectMortar npc = view_as<ObjectMortar>(entity);
	if(IsValidEntity(npc.m_iWearable1))
		RemoveEntity(npc.m_iWearable1);
}
public int IsMortarId()
{
	return mortarid;
}
public int Mortar_GetCharges(int entity)
{
	return Mortar_Charges[entity];
}
public int Mortar_GetMaxCharges(int entity)
{
	return Mortar_ChargesMax[entity];
}
public float Mortar_ReturnChargeCooldown(int entity)
{
	ObjectMortar mortar = view_as<ObjectMortar>(entity);
	return mortar.m_flAbilityOrAttack1;
}
public void Mortar_SetUpgradeStatus(int entity, int client)
{
	int Owner = GetEntPropEnt(entity, Prop_Send, "m_hOwnerEntity");
	if(!IsValidClient(Owner))
	{
		return;
	}

	if(Owner == client)
		Mortar_IsOnUpgradeRange_ArtvinDontKillMe[entity] = GetGameTime() + 0.6;
}

static void ClotThink(ObjectMortar npc)
{
	int Owner = GetEntPropEnt(npc.index, Prop_Send, "m_hOwnerEntity");
	if(!IsValidClient(Owner))
	{
		return;
	}
	float gameTime = GetGameTime(npc.index);

	if(npc.m_flAttackHappens)
	{
		if(npc.m_flAttackHappens < gameTime - 10.0)
		{
			if(npc.m_iChanged_WalkCycle != 1)
			{
				npc.m_iChanged_WalkCycle = 1;
				float pos_obj[3];
				GetEntPropVector(npc.index, Prop_Send, "m_vecOrigin", pos_obj);
				pos_obj[2] += 100.0;
				npc.SetActivity("MORTAR_RELOAD");		
				EmitSoundToAll(MORTAR_RELOAD, 0, SNDCHAN_AUTO, 90, SND_NOFLAGS, 0.8, SNDPITCH_NORMAL, -1, pos_obj);
				EmitSoundToAll(MORTAR_RELOAD, 0, SNDCHAN_AUTO, 90, SND_NOFLAGS, 0.8, SNDPITCH_NORMAL, -1, pos_obj);	
			}
		}
		else if(npc.m_flAttackHappens < gameTime)
		{
			npc.m_flAttackHappens = 0.0;
			npc.SetActivity("MORTAR_IDLE");
		}
	}

	if(npc.m_flAbilityOrAttack1 < gameTime)
	{
		if(Mortar_Charges[npc.index] < Mortar_ChargesMax[npc.index])
		{
			Mortar_Charges[npc.index]++;
			if(Mortar_Charges[npc.index] < Mortar_ChargesMax[npc.index])
			{
				npc.m_flAbilityOrAttack1 = GetGameTime() + Mortar_Cooldown;
			}
		}
	}
}

static bool ClotInteract(int client, int weapon, ObjectHealingStation npc)
{
	int Owner = GetEntPropEnt(npc.index, Prop_Send, "m_hOwnerEntity");
	if(!IsValidClient(Owner)) // players should be the only ones that can interact with the sentry
		return false;
    
    // Upgrade menu
	bool mounted = (Building_Mounted[Owner] == EntIndexToEntRef(npc.index));
	if(!mounted && Mortar_IsOnUpgradeRange_ArtvinDontKillMe[npc.index] > GetGameTime())
	{
		Mortar_UpgradeMenu(Owner, client);
		return true;
	}

	if(mounted)
	{
		float angles[3];
		GetClientEyeAngles(Owner, angles);
		if(angles[0] <= -85.0)
		{
			Mortar_UpgradeMenu(Owner, client);
			return true;
		}
	}

	// Mortar activation
	if(Owner != client)
		return false;
	
	if(Store_HasNamedItem(client, "Mortar Bottom Path") <= 1)
	{
		if(f_BuildingIsNotReady[client] > GetGameTime())
			return false;
	}
	else
	{
		if(Mortar_Charges[npc.index] <= 0)
			return false;
	}
	
	if(f_MedicCallIngore[client] < GetGameTime())
		return false;
		
	if(!IsPlayerAlive(client) || TeutonType[client] != TEUTON_NONE)
		return false;

	if(Mortar_CanShoot[npc.index])
	{
        bool canshoot = true;
        if(Store_HasNamedItem(client, "Mortar Top Path") >= 1 || Store_HasNamedItem(client, "Mortar Bottom Path") >= 1)
        {
            canshoot = ObjShared_BuildingCostUsage(npc.index, Mortar_MetalCost);
        }
        if(!canshoot)
            return false;

        BuildingMortarAction(client, npc.index);
	}
	else
    {
        return false;
    }
	
	return true;
}

//todo: When pressing E, Actives All Building stuff
public void BuildingMortarAction(int client, int mortar)
{
	float spawnLoc[3];
	float eyePos[3];
	float eyeAng[3];
			   
	GetClientEyePosition(client, eyePos);
	GetClientEyeAngles(client, eyeAng);
	
	b_LagCompNPC_No_Layers = true;
	StartLagCompensation_Base_Boss(client);
	
	Handle trace = TR_TraceRayFilterEx(eyePos, eyeAng, MASK_SHOT, RayType_Infinite, TraceEntityFilterPlayer);
	
	FinishLagCompensation_Base_boss(.client = client);
	if (TR_DidHit(trace))
	{
		TR_GetEndPosition(spawnLoc, trace);
	} 
	int color[4];
	color[0] = 255;
	color[1] = 255;
	color[2] = 0;
	color[3] = 255;
									
	if (GetTeam(client) == TFTeam_Blue)
	{
		color[2] = 255;
		color[0] = 0;
	}
	GetAttachment(client, "effect_hand_R", eyePos, eyeAng);
	float amp = 0.2;
	float life = 0.1;
	TE_SetupBeamPoints(eyePos, spawnLoc, g_Ruina_BEAM_Laser, 0, 0, 0, life, 2.0, 2.2, 1, amp, color, 0);
	TE_SendToAll();

	float delay = 1.0;
	if(Store_HasNamedItem(client, "Mortar Bottom Path") >= 1)
		delay = 0.5;

	// AoE indicator for the client
	spawnLoc[2] += 10.0;
	color[3] = 175;
	float sentry_range = 1.0;
	sentry_range *= Attributes_GetOnPlayer(client, 344, true, true);
	float AOE_range = Mortar_ExplosionRange * sentry_range;

	//PrintToChatAll("Damage: %.2f", damage);
	// Upgrade logic
	if(Store_HasNamedItem(client, "Mortar Top Path") >= 1)
	{
		AOE_range *= 1.15;
	}
	if(Store_HasNamedItem(client, "Mortar Top Path") >= 2)
	{
		AOE_range *= 1.15;
	}

	if(Store_HasNamedItem(client, "Mortar Bottom Path") >= 1)
	{
		AOE_range *= 0.82;
	}
	if(Store_HasNamedItem(client, "Mortar Bottom Path") >= 2)
	{
		AOE_range *= 0.82;
	}
	if(Store_HasNamedItem(client, "Mortar Bottom Path") >= 3)
	{
		AOE_range *= 0.82;
	}
	TE_SetupBeamRingPoint(spawnLoc, AOE_range * 2.0, (AOE_range * 2.0) - 5.0, g_Ruina_BEAM_Laser, g_Ruina_BEAM_Laser, 0, 10, 2.0 * delay, 10.0, 0.0, color, 10, 0);
	TE_SendToClient(client);
	TE_SetupBeamRingPoint(spawnLoc, AOE_range * 2.0, 1.0, g_Ruina_BEAM_Laser, g_Ruina_BEAM_Laser, 0, 10, 2.0 * delay, 5.0, 0.0, color, 10, 0);
	TE_SendToClient(client);
	spawnLoc[2] -= 10.0;
	color[3] = 255;

	delete trace;
	if(Store_HasNamedItem(client, "Mortar Bottom Path") >= 1)
	{
		EmitSoundToAll(MORTAR_SHOT_INCOMMING, 0, SNDCHAN_AUTO, 90, SND_NOFLAGS, 1.0, SNDPITCH_NORMAL, -1, spawnLoc);
		EmitSoundToAll(MORTAR_SHOT_INCOMMING, 0, SNDCHAN_AUTO, 90, SND_NOFLAGS, 1.0, SNDPITCH_NORMAL, -1, spawnLoc);
		EmitSoundToAll(MORTAR_BOTTOM_PATH_ACTIVATE, client, SNDCHAN_AUTO, 70);
	}
	else
	{
		EmitSoundToAll("weapons/drg_wrench_teleport.wav", client, SNDCHAN_AUTO, 70);
	}
	static float pos[3];
	
	DataPack pack;
	CreateDataTimer(delay, MortarFire_Anims, pack, TIMER_FLAG_NO_MAPCHANGE);
	pack.WriteCell(EntIndexToEntRef(mortar));
	pack.WriteCell(EntIndexToEntRef(client));
	pack.WriteFloat(spawnLoc[0]);
	pack.WriteFloat(spawnLoc[1]);
	pack.WriteFloat(spawnLoc[2]);
	float position[3];
	position[0] = spawnLoc[0];
	position[1] = spawnLoc[1];
	position[2] = spawnLoc[2];
	
	position[2] += 3000.0;

	int particle = ParticleEffectAt(position, "kartimpacttrail", 2.0 * delay);
	SetEdictFlags(particle, (GetEdictFlags(particle) | FL_EDICT_ALWAYS));
	float pos_obj[3];
	ParticleEffectAt(pos, "utaunt_portalswirl_purple_warp2", 2.0 * delay);
	float delay2 = 1.7;
	if(Store_HasNamedItem(client, "Mortar Bottom Path") >= 1)
		delay2 = 0.7;
	CreateTimer(delay2, MortarFire_Falling_Shot, EntIndexToEntRef(particle), TIMER_FLAG_NO_MAPCHANGE);	
	GetEntPropVector(mortar, Prop_Send, "m_vecOrigin", pos_obj);
	pos_obj[2] += 100.0;
	CClotBody npcstats = view_as<CClotBody>(mortar);
	float cooldown = Mortar_Cooldown;
	if(Store_HasNamedItem(client, "Mortar Bottom Path") <= 1)
	{
		if(Store_HasNamedItem(client, "Mortar Top Path") >= 1)
		{
			cooldown *= 1.35;
		}
		npcstats.m_flAttackHappens = GetGameTime() + cooldown;
		f_BuildingIsNotReady[client] = GetGameTime() + cooldown;
	}
	else
	{
		if(Mortar_Charges[mortar] > 0)
		{
			if(Mortar_Charges[mortar] == Mortar_ChargesMax[mortar])
				npcstats.m_flAbilityOrAttack1 = GetGameTime() + cooldown;

			Mortar_Charges[mortar]--;
		}
	}
	
	ParticleEffectAt(pos_obj, "skull_island_embers", 2.0 * delay);
}

public Action MortarFire_Falling_Shot(Handle timer, int ref)
{
	int particle = EntRefToEntIndex(ref);
	if(particle>MaxClients && IsValidEntity(particle))
	{
		float position[3];
		GetEntPropVector(particle, Prop_Send, "m_vecOrigin", position);
		position[2] -= 3700;
		TeleportEntity(particle, position, NULL_VECTOR, NULL_VECTOR);
	}
	return Plugin_Handled;
}

public Action MortarFire_Anims(Handle timer, DataPack pack)
{
	pack.Reset();
	int Building = EntRefToEntIndex(pack.ReadCell());
	int client = EntRefToEntIndex(pack.ReadCell());
	float ParticlePos[3];
	ParticlePos[0] = pack.ReadFloat();
	ParticlePos[1] = pack.ReadFloat();
	ParticlePos[2] = pack.ReadFloat();

	if(IsClientInGame(client) && IsPlayerAlive(client))
	{
		if(IsValidEntity(Building))
		{
			float delay = 1.0;
			if(Store_HasNamedItem(client, "Mortar Bottom Path") <= 0)
			{
				EmitSoundToAll(MORTAR_SHOT_INCOMMING, 0, SNDCHAN_AUTO, 90, SND_NOFLAGS, 1.0, SNDPITCH_NORMAL, -1, ParticlePos);
				EmitSoundToAll(MORTAR_SHOT_INCOMMING, 0, SNDCHAN_AUTO, 90, SND_NOFLAGS, 1.0, SNDPITCH_NORMAL, -1, ParticlePos);
			}
			else
			{
				delay = 0.5;
			}
				
			ParticleEffectAt(ParticlePos, "taunt_flip_land_ring", delay);
			DataPack pack2;
			CreateDataTimer(delay, MortarFire, pack2, TIMER_FLAG_NO_MAPCHANGE);
			pack2.WriteCell(EntIndexToEntRef(Building));
			pack2.WriteCell(EntIndexToEntRef(client));
			pack2.WriteFloat(ParticlePos[0]);
			pack2.WriteFloat(ParticlePos[1]);
			pack2.WriteFloat(ParticlePos[2]);
		}	
	}	
	return Plugin_Handled;
}
public Action MortarFire(Handle timer, DataPack pack)
{
	pack.Reset();
	int Building = EntRefToEntIndex(pack.ReadCell());
	int client = EntRefToEntIndex(pack.ReadCell());
	float ParticlePos[3];
	ParticlePos[0] = pack.ReadFloat();
	ParticlePos[1] = pack.ReadFloat();
	ParticlePos[2] = pack.ReadFloat();
	if(IsClientInGame(client) && IsPlayerAlive(client))
	{
		if(IsValidEntity(Building))
		{
			float damage = Mortar_ExplosionDamage;
			
			float attack_speed = 1.0;
			float sentry_range = 1.0;

			attack_speed = 1.0 / Attributes_GetOnPlayer(client, 343, true, true); //Sentry attack speed bonus
				
			damage = attack_speed * damage * Attributes_GetOnPlayer(client, 287, true);			//Sentry damage bonus
			
			sentry_range *= Attributes_GetOnPlayer(client, 344, true, true);			//Sentry Range bonus
			
			float AOE_range = Mortar_ExplosionRange * sentry_range;

			//PrintToChatAll("Damage: %.2f", damage);
			// Upgrade logic
			if(Store_HasNamedItem(client, "Mortar Top Path") >= 1)
			{
				AOE_range *= 1.15;
			}
			if(Store_HasNamedItem(client, "Mortar Top Path") >= 2)
			{
				AOE_range *= 1.15;
			}

			if(Store_HasNamedItem(client, "Mortar Bottom Path") >= 1)
			{
				AOE_range *= 0.82;
			}
			if(Store_HasNamedItem(client, "Mortar Bottom Path") >= 2)
			{
				AOE_range *= 0.82;
			}
			if(Store_HasNamedItem(client, "Mortar Bottom Path") >= 3)
			{
				AOE_range *= 0.82;
			}

			if(Store_HasNamedItem(client, "Mortar Bottom Path") >= 4)
			{
				Mortar_ClosestTargetCheck[client] = true;
			}
			Explode_Logic_Custom(damage, client, client, -1, ParticlePos, AOE_range, 0.75, _, _, _, _, _, Mortar_IgniteEnemy, Mortar_PrecisionStrike);
			//PrintToChatAll("Damage 2: %.2f", damage);
			CreateEarthquake(ParticlePos, 0.5, Mortar_ExplosionRange * 1.25, 16.0, 255.0);
			EmitSoundToAll(Mortar_ExplosionSounds[GetRandomInt(0, sizeof(Mortar_ExplosionSounds) - 1)], 0, SNDCHAN_AUTO, 90, SND_NOFLAGS, 1.0, 100, _, ParticlePos);
			EmitSoundToAll(MORTAR_BOOM, 0, SNDCHAN_AUTO, 90, SND_NOFLAGS, 0.8, SNDPITCH_NORMAL, -1, ParticlePos);
			EmitSoundToAll(MORTAR_BOOM, 0, SNDCHAN_AUTO, 90, SND_NOFLAGS, 0.8, SNDPITCH_NORMAL, -1, ParticlePos);
			SpawnSmallExplosion(ParticlePos);

			if(Store_HasNamedItem(client, "Mortar Top Path") >= 3)
			{
				int Projectile = Wand_Projectile_Spawn(client, 0.0, Mortar_Path1_FireDuration, 0.0, 0, -1, "", _, _, ParticlePos);
				if(Projectile > MaxClients)
				{
					WandProjectile_ApplyFunctionToEntity(Projectile, Mortar_OverrideTouch);
				}
				b_NoKnockbackFromSources[Projectile] = true;
				SetEntityMoveType(Projectile, MOVETYPE_NONE);

				float range = Mortar_Path1_FireRange;
				range *= Attributes_GetOnPlayer(client, 344, true, true);
				spawnRing(Projectile, range * 2.0, 0.0, 0.0, 7.5, "materials/sprites/laserbeam.vmt", 255, 135, 0, 160, 10, 0.2, 10.0, 2.5, 10);
				spawnRing(Projectile, 1.0, 0.0, 0.0, 7.5, "materials/sprites/laserbeam.vmt", 255, 135, 0, 80, 10, 0.35, 5.0, 0.0, 10, range * 2.0, true, client);
				
				DataPack pack2;
				CreateDataTimer(0.1, Mortar_AoEFlames, pack2, TIMER_FLAG_NO_MAPCHANGE|TIMER_REPEAT);
				pack2.WriteCell(Building);
				pack2.WriteCell(Projectile);
				//pack.WriteFloat(ParticlePos[0]);
				//pack.WriteFloat(ParticlePos[1]);
				//pack.WriteFloat(ParticlePos[2]);
			}
		}
	}
	return Plugin_Handled;
}

public void Mortar_PrecisionStrike(int attacker, int victim, float &damage, int weapon)
{
	if(IsValidEnemy(attacker, victim))
	{
		if(Mortar_ClosestTargetCheck[attacker])
		{
			damage *= (b_thisNpcIsARaid[victim] ? 1.15 : 1.35);
			//FreezeNpcInTime(victim, 10.0); // This is here only to check if it actually gets the closest target (post-testing: it does)
			Mortar_ClosestTargetCheck[attacker] = false;
		}
	}
}

public void Mortar_IgniteEnemy(int attacker, int victim, float damage)
{
	if(IsValidEnemy(attacker, victim))
	{
		if(Store_HasNamedItem(attacker, "Mortar Top Path") >= 2)
		{
			float dmg = Mortar_Path1_FireDamage;
			float attack_speed = 1.0;

			attack_speed = 1.0 / Attributes_GetOnPlayer(attacker, 343, true, true); //Sentry attack speed bonus
					
			dmg = attack_speed * dmg * Attributes_GetOnPlayer(attacker, 287, true); //Sentry damage bonus

			NPC_Ignite(victim, attacker, Mortar_Path1_FireDuration, -1, dmg);
		}

		if(Store_HasNamedItem(attacker, "Mortar Top Path") >= 4)
		{
			ApplyStatusEffect(attacker, victim, "Artillery Burns", Mortar_Path1_FireDuration);
		}
	}
}

public void Mortar_OverrideTouch(int entity, int target)
{
	// overriding the starttouch so the projectile that sustains the trap doesn't get deleted by anything, yeah
}

/// NEW STUFF
public Action Mortar_AoEFlames(Handle timer, DataPack pack)
{
	pack.Reset();
	int mortar = EntRefToEntIndex(pack.ReadCell());
	if(!IsValidEntity(mortar))
	{
		return Plugin_Stop;
	}

	int entity = EntRefToEntIndex(pack.ReadCell());
	if(!IsValidEntity(entity))
	{
		return Plugin_Stop;
	}

	int client = GetEntPropEnt(mortar, Prop_Send, "m_hOwnerEntity");
	if(!IsValidClient(client))
	{
		return Plugin_Stop;
	}
	
	float position[3]; WorldSpaceCenter(entity, position);
	//position[0] = pack.ReadFloat();
	//position[1] = pack.ReadFloat();	//position[2] = pack.ReadFloat();

	float range = Mortar_Path1_FireRange;
	range *= Attributes_GetOnPlayer(client, 344, true, true);
	Explode_Logic_Custom(0.0, client, client, -1, position, range, 1.0, _, _, _, _, _, Mortar_IgniteEnemy); // Mortar_PrecisionStrike
	spawnRing(entity, range * 2.0, 0.0, 0.0, 7.5, "materials/sprites/laserbeam.vmt", 255, 135, 0, 165, 10, 0.1, 10.0, 2.5, 10);
	spawnRing(entity, 1.0, 0.0, 0.0, 7.5, "materials/sprites/laserbeam.vmt", 255, 135, 0, 80, 10, 0.25, 5.0, 0.0, 10, range * 2.0, true, client);
	
	return Plugin_Continue;
}

static int Mortar_PointsLeft(int client)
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

	switch(Store_HasNamedItem(client, "Mortar Top Path"))
	{
		case 1: level -= 2;
		case 2: level -= 6;
		case 3: level -= 12;
		case 4: level -= 19;
	}

	switch(Store_HasNamedItem(client, "Mortar Bottom Path"))
	{
		case 1: level -= 3;
		case 2: level -= 7;
		case 3: level -= 13;
		case 4: level -= 20;
	}

	return level;
}

static void Mortar_UpgradeMenu(int client, int viewer)
{
	bool owner = client == viewer;
	
	Menu menu = new Menu(Mortar_UpgradeMenuH);
	
	SetGlobalTransTarget(viewer);
	int points = Mortar_PointsLeft(client);
	if(points >= 0)
	{
		menu.SetTitle("%t\n \nUpgrade Tokens: %d (%t)\n ", "Mortar", points, "Building Upgrades");
	}
	else
	{
		menu.SetTitle("%t\n \nYou're in Banana dept! Mortar wont shoot!: %d (%t)\n ", "Mortar", points, "Building Upgrades");	
	}
	
	char buffer[512];

	/// TOP PATH - Ignition Mortar ///
	/*
		1. +15% explosion radius, +15% cooldown
		2. explosion ignites enemies hit, +15% explosion radius
		3. explosion leaves a lingering aoe fire effect that ignites enemies
		4. enemies hit by the explosion/aoe take +12% more damage temporarily
	*/
	
	char path1_upgradename[64] = "";
	char tempbuffer[64] = "";
	char path1_desc1[128] = "";
	char path1_desc2[128] = "";
	int path1_upgradecost = 0;
	char path1_upgradeid[8] = "";
	switch(Store_HasNamedItem(client, "Mortar Top Path"))
	{
		case 1:
		{
			FormatEx(path1_upgradename, sizeof(path1_upgradename), "%s", "Flaming Bombs");
			FormatEx(tempbuffer, sizeof(tempbuffer), "%s Desc 1", path1_upgradename);
			FormatEx(path1_desc1, sizeof(path1_desc1), "%t", tempbuffer);
			FormatEx(tempbuffer, sizeof(tempbuffer), "%s Desc 2", path1_upgradename);
			FormatEx(path1_desc2, sizeof(path1_desc2), "%t\n ", tempbuffer);
			path1_upgradecost = 4;
			path1_upgradeid = "2";
		}
		case 2:
		{
			FormatEx(path1_upgradename, sizeof(path1_upgradename), "%s", "Napalm Bombs");
			FormatEx(tempbuffer, sizeof(tempbuffer), "%s Desc 1", path1_upgradename);
			FormatEx(path1_desc1, sizeof(path1_desc1), "%t", tempbuffer);
			FormatEx(tempbuffer, sizeof(tempbuffer), "%s Desc 2", path1_upgradename);
			FormatEx(path1_desc2, sizeof(path1_desc2), "%t\n ", tempbuffer);
			path1_upgradecost = 6;
			path1_upgradeid = "3";
		}
		case 3:
		{
			FormatEx(path1_upgradename, sizeof(path1_upgradename), "%s", "Infernal Bombs");
			FormatEx(tempbuffer, sizeof(tempbuffer), "%s Desc 1", path1_upgradename);
			FormatEx(path1_desc1, sizeof(path1_desc1), "%t", tempbuffer);
			FormatEx(tempbuffer, sizeof(tempbuffer), "%s Desc 2", path1_upgradename);
			FormatEx(path1_desc2, sizeof(path1_desc2), "%t\n ", tempbuffer);
			path1_upgradecost = 7;
			path1_upgradeid = "4";
		}
		case 4:
		{
			FormatEx(path1_upgradename, sizeof(path1_upgradename), "%s", "Infernal Bombs");
			FormatEx(tempbuffer, sizeof(tempbuffer), "%s Desc 1", path1_upgradename);
			FormatEx(path1_desc1, sizeof(path1_desc1), "%t", tempbuffer);
			FormatEx(tempbuffer, sizeof(tempbuffer), "%s Desc 2", path1_upgradename);
			FormatEx(path1_desc2, sizeof(path1_desc2), "%t\n ", tempbuffer);
		}
		default:
		{
			if(Store_HasNamedItem(client, "Mortar Bottom Path") >= 1)
			{
				FormatEx(path1_upgradename, sizeof(path1_upgradename), "%s", "/////////////");
				FormatEx(path1_desc1, sizeof(path1_desc1), "%t", "Path Blocked");
				FormatEx(path1_desc2, sizeof(path1_desc2), "%s", "/////////////\n ");
			}
			else
			{
				FormatEx(path1_upgradename, sizeof(path1_upgradename), "%s", "Bigger Bombs");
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
	if(Store_HasNamedItem(client, "Mortar Bottom Path") >= 1)
	{
		char textasd[64]; FormatEx(textasd, sizeof(textasd), "%t", path1_upgradename);
		menu.AddItem("", textasd, ITEMDRAW_DISABLED);
	}
	else
	{
		if(Store_HasNamedItem(client, "Mortar Top Path") >= 4)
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
	
	/// BOTTOM PATH - Multi-charge Mortar ///
	/*
		1. halves detonation timer, -8% explosion radius
		2. you can now hold 2 mortar charges, -8% explosion radius
		3. you can now hold 3 mortar charges, -8% explosion radius
		4. enemy closest to the center of the explosion recieves x1.5 extra damage, raids recieve x1.25 instead
	*/
	
	char path2_upgradename[64] = "";
	char tempbuffer2[64] = "";
	char path2_desc1[128] = "";
	char path2_desc2[128] = "";
	int path2_upgradecost = 0;
	char path2_upgradeid[8] = "";
	switch(Store_HasNamedItem(client, "Mortar Bottom Path"))
	{
		case 1:
		{
			FormatEx(path2_upgradename, sizeof(path2_upgradename), "%s", "Double Trouble");
			FormatEx(tempbuffer2, sizeof(tempbuffer2), "%s Desc 1", path2_upgradename);
			FormatEx(path2_desc1, sizeof(path2_desc1), "%t", tempbuffer2);
			FormatEx(tempbuffer2, sizeof(tempbuffer2), "%s Desc 2", path2_upgradename);
			FormatEx(path2_desc2, sizeof(path2_desc2), "%t\n ", tempbuffer2);
			path2_upgradecost = 5;
			path2_upgradeid = "6";
		}
		case 2:
		{
			FormatEx(path2_upgradename, sizeof(path2_upgradename), "%s", "Triple Trouble");
			FormatEx(tempbuffer2, sizeof(tempbuffer2), "%s Desc 1", path2_upgradename);
			FormatEx(path2_desc1, sizeof(path2_desc1), "%t", tempbuffer2);
			FormatEx(tempbuffer2, sizeof(tempbuffer2), "%s Desc 2", path2_upgradename);
			FormatEx(path2_desc2, sizeof(path2_desc2), "%t\n ", tempbuffer2);
			path2_upgradecost = 6;
			path2_upgradeid = "7";
		}
		case 3:
		{
			FormatEx(path2_upgradename, sizeof(path2_upgradename), "%s", "Precision Strike");
			FormatEx(tempbuffer2, sizeof(tempbuffer2), "%s Desc 1", path2_upgradename);
			FormatEx(path2_desc1, sizeof(path2_desc1), "%t", tempbuffer2);
			FormatEx(tempbuffer2, sizeof(tempbuffer2), "%s Desc 2", path2_upgradename);
			FormatEx(path2_desc2, sizeof(path2_desc2), "%t\n ", tempbuffer2);
			path2_upgradecost = 7;
			path2_upgradeid = "8";
		}
		case 4:
		{
			FormatEx(path2_upgradename, sizeof(path2_upgradename), "%s", "Precision Strike");
			FormatEx(tempbuffer2, sizeof(tempbuffer2), "%s Desc 1", path2_upgradename);
			FormatEx(path2_desc1, sizeof(path2_desc1), "%t", tempbuffer2);
			FormatEx(tempbuffer2, sizeof(tempbuffer2), "%s Desc 2", path2_upgradename);
			FormatEx(path2_desc2, sizeof(path2_desc2), "%t\n ", tempbuffer2);
		}
		default:
		{
			if(Store_HasNamedItem(client, "Mortar Top Path") >= 1)
			{
				FormatEx(path2_upgradename, sizeof(path2_upgradename), "%s", "/////////////");
				FormatEx(path2_desc1, sizeof(path2_desc1), "%t", "Path Blocked");
				FormatEx(path2_desc2, sizeof(path2_desc2), "%s", "/////////////\n ");
			}
			else
			{
				FormatEx(path2_upgradename, sizeof(path2_upgradename), "%s", "Quicker Bombs");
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
	if(Store_HasNamedItem(client, "Mortar Top Path") >= 1)
	{
		char textasd[64]; FormatEx(textasd, sizeof(textasd), "%t", path2_upgradename);
		menu.AddItem("", textasd, ITEMDRAW_DISABLED);
	}
	else
	{
		if(Store_HasNamedItem(client, "Mortar Bottom Path") >= 4)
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

public int Mortar_UpgradeMenuH(Menu menu, MenuAction action, int client, int choice)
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
					Mortar_UpgradeMenu(client, client);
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
					Store_SetNamedItem(client, "Mortar Top Path", number);
				}
				case 5, 6, 7, 8:
				{
					Store_SetNamedItem(client, "Mortar Bottom Path", number - 4);
					int mortar = EntRefToEntIndex(i_PlayerToCustomBuilding[client]);
					Mortar_Charges[mortar]++;
					if(Mortar_Charges[mortar] > 3)
						Mortar_Charges[mortar] = 3;
					Mortar_ChargesMax[mortar] = Store_HasNamedItem(client, "Mortar Bottom Path");
					if(Mortar_ChargesMax[mortar] > 3)
						Mortar_ChargesMax[mortar] = 3;
				}
			}

			ClientCommand(client, "playgamesound \"mvm/mvm_money_pickup.wav\"");
			Mortar_UpgradeMenu(client, client);
		}
	}
	return 0;
}

public Action Timer_MortarThink(Handle timer, int ref)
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

		if(Store_HasNamedItem(owner, "Mortar Bottom Path") >= 1 || Store_HasNamedItem(owner, "Mortar Top Path") >= 1)
		{
			ObjectMortar mortar = view_as<ObjectMortar>(entity);
			if(!IsValidEntity(mortar.m_iWearable1))
			{
				char model[128];
				if(Store_HasNamedItem(owner, "Mortar Bottom Path") >= 1)
				{
					FormatEx(model, sizeof(model), "models/pickups/pickup_powerup_precision.mdl");
				}
				else
				{
					FormatEx(model, sizeof(model), "models/pickups/pickup_powerup_supernova.mdl");
				}
				mortar.m_iWearable1 = mortar.EquipItemSeperate(model, "spin", _, 0.35, 100.0);
				SetVariantString("1.0");
				AcceptEntityInput(mortar.m_iWearable1, "SetModelScale");
			}
		}
	}

	//if(entity != INVALID_ENT_REFERENCE)
		//MortarChangeModel(owner, entity); // don't need it

	if(Mortar_PointsLeft(owner) < 0)
	{
		Mortar_CanShoot[entity] = false;
	}
	else
	{
		Mortar_CanShoot[entity] = true;
	}

	return entity == INVALID_ENT_REFERENCE ? Plugin_Stop : Plugin_Continue;
}