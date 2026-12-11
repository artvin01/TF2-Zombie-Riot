#pragma semicolon 1
#pragma newdecls required
#define SOUND_TRAP_DEPLOY  "weapons/sentry_finish.wav"
#define SOUND_TRAP_THROW "player/taunt_yeti_standee_demo_swing.wav"
#define SOUND_TRAP_SUCK "weapons/medi_shield_deploy.wav"
#define SYRINGE_MODEL	"models/weapons/w_models/w_nail.mdl"
static int Nailgun_Trap_Entity[MAXPLAYERS];
static float Nailgun_Trap_Damage = 3.0;
static float Nailgun_Trap_Duration = 7.5;
static float Nailgun_Trap_Threshold = 0.12;
static float Nailgun_Trap_Range = 250.0;
static float Nailgun_Trap_SuctionStrengthBase = 300.0;

void Nailgun_Map_Precache()
{
	PrecacheSound(SOUND_TRAP_THROW);
	PrecacheSound(SOUND_TRAP_DEPLOY);
	PrecacheSound(SOUND_TRAP_SUCK);
	
	PrecacheSound(SOUND_AUTOAIM_IMPACT_FLESH_1);
	PrecacheSound(SOUND_AUTOAIM_IMPACT_FLESH_2);
	PrecacheSound(SOUND_AUTOAIM_IMPACT_FLESH_3);
	PrecacheSound(SOUND_AUTOAIM_IMPACT_FLESH_4);
	PrecacheSound(SOUND_AUTOAIM_IMPACT_FLESH_5);
	
	PrecacheSound(SOUND_AUTOAIM_IMPACT_CONCRETE_1);
	PrecacheSound(SOUND_AUTOAIM_IMPACT_CONCRETE_2);
	PrecacheSound(SOUND_AUTOAIM_IMPACT_CONCRETE_3);
	PrecacheSound(SOUND_AUTOAIM_IMPACT_CONCRETE_4);
	PrecacheModel(SYRINGE_MODEL);
}

public void Weapon_Nailgun(int client, int weapon, bool crit)
{
	float damage = 7.5;
	float attack_speed;
	attack_speed = 1.0 / Attributes_GetOnPlayer(client, 343, true, true); //Sentry attack speed bonus
				
	damage = attack_speed * damage * Attributes_GetOnPlayer(client, 287, true);			//Sentry damage bonus
	float sentry_range;	
	sentry_range = Attributes_GetOnPlayer(client, 344, true, true);			//Sentry Range bonus
			
	float speed = 1100.0;
	speed *= Attributes_Get(weapon, 103, 1.0);
	
	speed *= Attributes_Get(weapon, 104, 1.0);
	
	speed *= Attributes_Get(weapon, 475, 1.0);
	
	speed *= sentry_range;
		
	float time = 10.0; //Pretty much inf.
	
	int projectile = Wand_Projectile_Spawn(client, speed, time, damage, 7/*Default wand*/, weapon, "furious_flyer_activated",_,false);

	SetEntityMoveType(projectile, MOVETYPE_FLYGRAVITY);
}

void WeaponNailgun_Enable(int client, int weapon)
{
	if(i_CustomWeaponEquipLogic[weapon] == WEAPON_NAILGUN_SMG)
	{
		DataPack pack = new DataPack();
		RequestFrame(Weapon_Nailgun_SMG, pack);
		pack.WriteCell(EntIndexToEntRef(client));
		pack.WriteCell(EntIndexToEntRef(weapon));
	}
	else if(i_CustomWeaponEquipLogic[weapon] == WEAPON_NAILGUN_SHOTGUN)
	{
		DataPack pack = new DataPack();
		RequestFrame(Weapon_Nailgun_Shotgun, pack);
		pack.WriteCell(EntIndexToEntRef(client));
		pack.WriteCell(EntIndexToEntRef(weapon));
	}
	else if(i_CustomWeaponEquipLogic[weapon] == WEAPON_NAILGUN_TRAP)
	{
		DataPack pack = new DataPack();
		RequestFrame(Weapon_Nailgun_TrapVersion, pack);
		pack.WriteCell(EntIndexToEntRef(client));
		pack.WriteCell(EntIndexToEntRef(weapon));
	}
}
public void Weapon_Nailgun_SMG(DataPack pack)
{
	pack.Reset();
	int client = EntRefToEntIndex(pack.ReadCell());
	int weapon = EntRefToEntIndex(pack.ReadCell());
	if(IsValidClient(client) && IsValidEntity(weapon))
	{
		//when the weapon is created.
		float attack_speed;
			
		attack_speed = Attributes_GetOnPlayer(client, 343, true); //Sentry attack speed bonus
		Attributes_Set(weapon, 6, attack_speed);
		float Extra_Clip;
			
		Extra_Clip = 1.0 / Attributes_GetOnPlayer(client, 343, true); 
		Extra_Clip *= 2.0;
		Attributes_Set(weapon, 4, Extra_Clip);

		float damage = Attributes_GetOnPlayer(client, 287, true);			//Sentry damage bonus
		damage * 1.75;
		//reduce
		Attributes_Set(weapon, 2, damage);
	}
	delete pack;
}

public void Weapon_Nailgun_Shotgun(DataPack pack)
{
	pack.Reset();
	int client = EntRefToEntIndex(pack.ReadCell());
	int weapon = EntRefToEntIndex(pack.ReadCell());
	if(IsValidClient(client) && IsValidEntity(weapon))
	{
		//when the weapon is created.
		float attack_speed;
			
		attack_speed = Attributes_GetOnPlayer(client, 343, true); //Sentry attack speed bonus
		Attributes_Set(weapon, 6, attack_speed);
		Attributes_Set(weapon, 97, attack_speed);//reload speed too for shotgun
		float Extra_Clip;
		
		Extra_Clip = 1.0 / Attributes_GetOnPlayer(client, 343, true); 
		Attributes_Set(weapon, 4, Extra_Clip);

		float damage = Attributes_GetOnPlayer(client, 287, true);			//Sentry damage bonus
		damage *= 0.85;
		//reduce
		Attributes_Set(weapon, 2, damage);

		float Accuracy = Attributes_GetOnPlayer(client, 344, true);			//Sentry range bonus
		
		Accuracy = 1.0 / Accuracy;
		Attributes_Set(weapon, 106, Accuracy);
			
	}
	delete pack;
}

public void Weapon_Nailgun_TrapVersion(DataPack pack)
{
	pack.Reset();
	int client = EntRefToEntIndex(pack.ReadCell());
	int weapon = EntRefToEntIndex(pack.ReadCell());
	if(IsValidClient(client) && IsValidEntity(weapon))
	{
		//when the weapon is created.
		float attack_speed;
			
		attack_speed = Attributes_GetOnPlayer(client, 343, true); //Sentry attack speed bonus
		Attributes_Set(weapon, 6, attack_speed);
		float Extra_Clip;
		
		Extra_Clip = 2.25 / Attributes_GetOnPlayer(client, 343, true); 
		Attributes_Set(weapon, 4, Extra_Clip);
	}
	delete pack;
}

public void Weapon_Nailgun_CreateTrap(int client, int weapon, bool &result, int slot)
{
	if(weapon >= MaxClients)
	{
		if (Ability_Check_Cooldown(client, slot) < 0.0)
		{
			if(!IsValidEntity(Nailgun_Trap_Entity[client]))
			{
				float speed = 500.0;
				speed *= Attributes_Get(weapon, 103, 1.0);
				
				float ang[3];
				GetClientEyeAngles(client, ang);
				ang[0] -= 10.0;
				
				char particle[32];
				Format(particle, sizeof(particle), "%s", "raygun_projectile_red");
				int entity = Wand_Projectile_Spawn(client, speed, 20.0, 0.0, 0, weapon, particle, ang, false);
				if(entity > MaxClients)
				{
					SetEntityGravity(entity, 1.3);
					SetEntityMoveType(entity, MOVETYPE_FLYGRAVITY);

					int model = ApplyCustomModelToWandProjectile(entity, "models/weapons/c_models/c_toolbox/c_toolbox.mdl", 1.35, "");
					int team = 0;
					if(GetTeam(client) != 2)
						team = 1;
					SetEntProp(model, Prop_Send, "m_nSkin", team); // 0 = red, 1 = blue (for m_nSkin)

					model = i_WeaponModelIndexOverride[weapon];
					SetEntProp(entity, Prop_Send, "m_nBody", i_WeaponBodygroup[weapon]);
					for(int i; i < 4; i++)
					{

						SetEntProp(entity, Prop_Send, "m_nModelIndexOverrides", model, _, i);
					}

					WandProjectile_ApplyFunctionToEntity(entity, Weapon_Nailgun_TrapOnTouch);
				}
				EmitSoundToClient(client, SOUND_TRAP_THROW);
				Ability_Apply_Cooldown(client, slot, 30.0);
			}
			else
			{
				ClientCommand(client, "playgamesound items/medshotno1.wav");
				return;
			}
		}
		else
		{
			float Ability_CD = Ability_Check_Cooldown(client, slot);
			if(Ability_CD <= 0.0)
				Ability_CD = 0.0;
					
			ClientCommand(client, "playgamesound items/medshotno1.wav");
			SetDefaultHudPosition(client);
			SetGlobalTransTarget(client);
			ShowSyncHudText(client,  SyncHud_Notifaction, "%t", "Ability has cooldown", Ability_CD);
			return;
		}
	}
}

public void Weapon_Nailgun_TrapOnTouch(int entity, int target)
{
	int owner = EntRefToEntIndex(i_WandOwner[entity]);
	int weapon = EntRefToEntIndex(i_WandWeapon[entity]);
	int particle = EntRefToEntIndex(i_WandParticle[entity]);

	if(target)
	{
		if(GetTeam(target) == GetTeam(owner))
			return;

		if(i_IsABuilding[target])
			return;
	}

	WandProjectile_ApplyFunctionToEntity(entity,INVALID_FUNCTION);
	//stand still.

	float pos1[3];
	GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", pos1);
	pos1[2] += 15.0;

	float duration = Nailgun_Trap_Duration + 1.0; // +1 extra second for arm time
	int bubble1 = Wand_Projectile_Spawn(owner, 0.0, duration, 0.0, 0, weapon, "", _, _, pos1);
	if(bubble1 > MaxClients)
	{
		int model = ApplyCustomModelToWandProjectile(bubble1, "models/weapons/c_models/c_toolbox/c_toolbox.mdl", 1.35, "");
		int team = 0;
		if(GetTeam(owner) != 2)
			team = 1;
		SetEntProp(model, Prop_Send, "m_nSkin", team); // 0 = red, 1 = blue (for m_nSkin)
		model = i_WeaponModelIndexOverride[weapon];
		SetEntProp(bubble1, Prop_Send, "m_nBody", i_WeaponBodygroup[weapon]);
		for(int i; i < 4; i++)
		{
			SetEntProp(bubble1, Prop_Send, "m_nModelIndexOverrides", model, _, i);
		}
		WandProjectile_ApplyFunctionToEntity(bubble1, Weapon_Nailgun_TrapOverrideTouch);
	}
	Nailgun_Trap_Entity[owner] = EntIndexToEntRef(bubble1);
	CreateTimer(1.0, Weapon_Nailgun_TrapFirstCheck, EntIndexToEntRef(bubble1), TIMER_FLAG_NO_MAPCHANGE);
	b_NoKnockbackFromSources[bubble1] = true;
	SetEntityMoveType(bubble1, MOVETYPE_NONE);

	GetEntPropVector(bubble1, Prop_Data, "m_vecAbsOrigin", pos1);
	EmitSoundToAll(SOUND_TRAP_DEPLOY, bubble1, _, _, _, 2.0, _, _, pos1);
	float actualrange = Nailgun_Trap_Range * 2.0;
	spawnRing(bubble1, 1.0, 0.0, 0.0, 0.0, "materials/sprites/laserbeam.vmt", 255, 100, 100, 185, 10, 1.0, 10.0, 0.0, 10, actualrange);
	
	if(IsValidEntity(particle))
	{
		RemoveEntity(particle);
	}
	RemoveEntity(entity);
}

static Action Weapon_Nailgun_TrapFirstCheck(Handle timer, int ref)
{
	int entity = EntRefToEntIndex(ref);
	if(!IsValidEntity(entity))
	{
		return Plugin_Stop;
	}

	int owner = EntRefToEntIndex(i_WandOwner[entity]);
	int weapon = EntRefToEntIndex(i_WandWeapon[entity]);
	if(!IsValidEntity(weapon))
	{
		RemoveEntity(EntRefToEntIndex(Nailgun_Trap_Entity[owner]));
		Nailgun_Trap_Entity[owner] = -1;
		return Plugin_Stop;
	}
	if(!IsValidEntity(owner))
	{
		return Plugin_Stop;
	}

	float damage = Nailgun_Trap_Damage;
	float attack_speed;
	attack_speed = 1.0 / Attributes_GetOnPlayer(owner, 343, true, true); //Sentry attack speed bonus
	damage = attack_speed * damage * Attributes_GetOnPlayer(owner, 287, true);			//Sentry damage bonus

	float position[3];
	GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", position);
	EmitSoundToAll(SOUND_TRAP_SUCK, entity, _, _, _, _, _, _, position);
	Explode_Logic_Custom(damage, owner, owner, weapon, position, Nailgun_Trap_Range, 1.0, 1.0, _, 8, _, _, Nailgun_Trap_Logic);

	float actualrange = Nailgun_Trap_Range * 2.0;
	spawnRing(entity, actualrange, 0.0, 0.0, 0.0, "materials/sprites/laserbeam.vmt", 255, 100, 100, 130, 10, 0.1, 8.0, 2.5, 10); // ring effect
	spawnRing(entity, actualrange, 0.0, 0.0, 0.0, "materials/sprites/laserbeam.vmt", 255, 100, 100, 50, 10, 0.25, 2.5, 0.0, 10, 1.0, true, owner); // ring "suck" effect

	float tickrateSend = 0.1;
	DataPack pack;
	CreateDataTimer(0.1, Weapon_Nailgun_TrapCheckLoop, pack, TIMER_FLAG_NO_MAPCHANGE|TIMER_REPEAT);
	pack.WriteCell(EntIndexToEntRef(entity));
	pack.WriteFloat(tickrateSend);

	return Plugin_Continue;
}

static Action Weapon_Nailgun_TrapCheckLoop(Handle timer, DataPack pack)
{
	pack.Reset();
	int entity = EntRefToEntIndex(pack.ReadCell());
	if(!IsValidEntity(entity))
	{
		return Plugin_Stop;
	}

	int owner = EntRefToEntIndex(i_WandOwner[entity]);
	int weapon = EntRefToEntIndex(i_WandWeapon[entity]);
	if(!IsValidEntity(weapon))
	{
		RemoveEntity(EntRefToEntIndex(Nailgun_Trap_Entity[owner]));
		Nailgun_Trap_Entity[owner] = -1;
		return Plugin_Stop;
	}
	if(!IsValidEntity(owner))
	{
		return Plugin_Stop;
	}

	float tickrate = pack.ReadFloat();

	float damage = Nailgun_Trap_Damage;
	float attack_speed;
	attack_speed = 1.0 / Attributes_GetOnPlayer(owner, 343, true, true); //Sentry attack speed bonus
	damage = attack_speed * damage * Attributes_GetOnPlayer(owner, 287, true);			//Sentry damage bonus

	float position[3];
	GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", position);
	Explode_Logic_Custom(damage, owner, owner, weapon, position, Nailgun_Trap_Range, 1.0, 1.0, _, 8, _, _, Nailgun_Trap_Logic);

	float actualrange = Nailgun_Trap_Range * 2.0;
	spawnRing(entity, actualrange, 0.0, 0.0, 0.0, "materials/sprites/laserbeam.vmt", 255, 100, 100, 130, 10, tickrate, 8.0, 2.5, 10);
	spawnRing(entity, actualrange, 0.0, 0.0, 0.0, "materials/sprites/laserbeam.vmt", 255, 100, 100, 50, 10, tickrate+0.15, 2.5, 0.0, 10, 1.0, true, owner);

	return Plugin_Continue;
}

public void Nailgun_Trap_Logic(int entity, int enemy, float damage, int weapon)
{
	if(!IsValidEntity(enemy) || !IsValidEntity(entity))
		return;

	if(enemy)
	{
		if(enemy <= MaxClients)
			return;
		
		if(GetTeam(enemy) == GetTeam(entity))
			return;
	}

	float vecTarget[3]; WorldSpaceCenter(enemy, vecTarget );
	float VecSelfNpc[3]; WorldSpaceCenter(EntRefToEntIndex(Nailgun_Trap_Entity[entity]), VecSelfNpc);
	float flDistanceToTarget = GetVectorDistance(vecTarget, VecSelfNpc, true);

	if(Can_I_See_Enemy_Only(EntRefToEntIndex(Nailgun_Trap_Entity[entity]), enemy) && IsEntityAlive(enemy) && flDistanceToTarget < (Nailgun_Trap_Range * Nailgun_Trap_Range))
	{
		if(!HasSpecificBuff(enemy, "Solid Stance"))
		{
			if(!b_thisNpcIsARaid[enemy])
			{
				float cpos[3];
				float velocity[3];
				GetEntPropVector(enemy, Prop_Data, "m_vecAbsOrigin", cpos);
								
				MakeVectorFromPoints(VecSelfNpc, cpos, velocity);
				NormalizeVector(velocity, velocity);

				float totalstrength = Nailgun_Trap_SuctionStrengthBase;
				float strength_construct_add = 50.0;
				float strength_repair_add = 35.0;
				if(Store_HasNamedItem(entity, "Construction Novice"))
					totalstrength += strength_construct_add;
				if(Store_HasNamedItem(entity, "Construction Apprentice"))
					totalstrength += strength_construct_add;
				if(Store_HasNamedItem(entity, "Construction Worker"))
					totalstrength += strength_construct_add;
				if(Store_HasNamedItem(entity, "Construction Expert"))
					totalstrength += strength_construct_add;
				if(Store_HasNamedItem(entity, "Construction Master"))
					totalstrength += strength_construct_add;
				if(Store_HasNamedItem(entity, "Construction Killer"))
					totalstrength += strength_construct_add;
				if(Store_HasNamedItem(entity, "Wildingen's Elite Building Components"))
					totalstrength += strength_construct_add;
				if(Store_HasNamedItem(entity, "Building Dummies"))
					totalstrength += strength_construct_add;
				if(Store_HasNamedItem(entity, "Dubious Cheesy Ideas"))
					totalstrength += strength_construct_add;
				if(Store_HasNamedItem(entity, "Messed Up Cheesy Brain"))
					totalstrength += strength_construct_add;
				if(Store_HasNamedItem(entity, "Engineering Repair Handling book"))
					totalstrength += strength_repair_add;
				if(Store_HasNamedItem(entity, "Alien Repair Handling book"))
					totalstrength += strength_repair_add;
				if(Store_HasNamedItem(entity, "Cosmic Repair Handling book"))
					totalstrength += strength_repair_add;

				if(i_NpcWeight[enemy] > 1)
				{
					/*
						Weight 1 npcs should get fully sucked,
						so the weight 2 npcs (most normal units) only get a bit less suck,
						weight 3 (most giants and some bosses) npcs get even less suck and
						so on. weight 4+ npcs are mostly raids or special enemies.
					*/
					float weightscale = 125.0 * float(i_NpcWeight[enemy] - 1);
					totalstrength -= weightscale;
					if(totalstrength < 0.0)
					{
						totalstrength = 0.0;
					}
				}

				ScaleVector(velocity, -totalstrength);
				if(b_ThisWasAnNpc[enemy])
				{
					CClotBody npc1 = view_as<CClotBody>(enemy);
					npc1.SetVelocity(velocity);
				}
				else			
				{
					TeleportEntity(enemy, NULL_VECTOR, NULL_VECTOR, velocity);
				}
			}
			else
			{
				ApplyStatusEffect(entity, enemy, "Suction Slowdown", 0.2);
			}
		}
		if(!b_thisNpcIsARaid[enemy] && !b_thisNpcIsABoss[enemy])
		{
			float health = float(GetEntProp(enemy, Prop_Data, "m_iHealth"));
			float maxhealth = float(GetEntProp(enemy, Prop_Data, "m_iMaxHealth"));
			if(health <= maxhealth * Nailgun_Trap_Threshold)
			{
				SDKHooks_TakeDamage(enemy, entity, entity, health, DMG_TRUEDAMAGE, weapon, _, _, _, ZR_DAMAGE_LASER_NO_BLAST);
			}
		}
	}
}

public void Weapon_Nailgun_TrapOverrideTouch(int entity, int target)
{
	// overriding the starttouch so the projectile that sustains the trap doesn't get deleted by anything, yeah
}

public void Gun_NailgunTouch(int entity, int target)
{
	int particle = EntRefToEntIndex(i_WandParticle[entity]);
	if (target > 0)	
	{
		//Code to do damage position and ragdolls
		static float angles[3];
		GetEntPropVector(entity, Prop_Send, "m_angRotation", angles);
		float vecForward[3];
		GetAngleVectors(angles, vecForward, NULL_VECTOR, NULL_VECTOR);
		static float Entity_Position[3];
		WorldSpaceCenter(target, Entity_Position);

		int owner = EntRefToEntIndex(i_WandOwner[entity]);
		int weapon = EntRefToEntIndex(i_WandWeapon[entity]);

		float Dmg_Force[3]; CalculateDamageForce(vecForward, 10000.0, Dmg_Force);
		SDKHooks_TakeDamage(target, owner, owner, f_WandDamage[entity], DMG_BULLET, weapon, Dmg_Force, Entity_Position);	// 2048 is DMG_NOGIB?
		switch(GetRandomInt(1,5)) 
		{
			case 1:EmitSoundToAll(SOUND_AUTOAIM_IMPACT_FLESH_1, entity, SNDCHAN_STATIC, 80, _, 0.9);
				
			case 2:EmitSoundToAll(SOUND_AUTOAIM_IMPACT_FLESH_2, entity, SNDCHAN_STATIC, 80, _, 0.9);
				
			case 3:EmitSoundToAll(SOUND_AUTOAIM_IMPACT_FLESH_3, entity, SNDCHAN_STATIC, 80, _, 0.9);
			
			case 4:EmitSoundToAll(SOUND_AUTOAIM_IMPACT_FLESH_4, entity, SNDCHAN_STATIC, 80, _, 0.9);
			
			case 5:EmitSoundToAll(SOUND_AUTOAIM_IMPACT_FLESH_5, entity, SNDCHAN_STATIC, 80, _, 0.9);
				
	   	}
		if(IsValidEntity(particle))
		{
			RemoveEntity(particle);
		}
		RemoveEntity(entity);
	}
	else if(target == 0)
	{
		switch(GetRandomInt(1,4)) 
		{
			case 1:EmitSoundToAll(SOUND_AUTOAIM_IMPACT_CONCRETE_1, entity, SNDCHAN_STATIC, 80, _, 0.9);
				
			case 2:EmitSoundToAll(SOUND_AUTOAIM_IMPACT_CONCRETE_2, entity, SNDCHAN_STATIC, 80, _, 0.9);
				
			case 3:EmitSoundToAll(SOUND_AUTOAIM_IMPACT_CONCRETE_3, entity, SNDCHAN_STATIC, 80, _, 0.9);
			
			case 4:EmitSoundToAll(SOUND_AUTOAIM_IMPACT_CONCRETE_4, entity, SNDCHAN_STATIC, 80, _, 0.9);
		}
		if(IsValidEntity(particle))
		{
			RemoveEntity(particle);
		}
		RemoveEntity(entity);
	}
}