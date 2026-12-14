#pragma semicolon 1 //aura range is bigger than signalled range. instead of burn it does alot of void afflliction
#pragma newdecls required
 
static const char g_DeathSounds[][] = {
	"npc/combine_soldier/die1.wav",
	"npc/combine_soldier/die2.wav",
	"npc/combine_soldier/die3.wav"
};

static const char g_HurtSounds[][] = {
	"npc/combine_soldier/pain1.wav",
	"npc/combine_soldier/pain2.wav",
	"npc/combine_soldier/pain3.wav"
};

static const char g_IdleAlertedSounds[][] =
{
	"npc/combine_soldier/vo/alert1.wav",
	"npc/combine_soldier/vo/bouncerbouncer.wav",
	"npc/combine_soldier/vo/boomer.wav",
	"npc/combine_soldier/vo/contactconfim.wav"
};

static const char g_ExplosionSounds[] = "weapons/explode1.wav";

void VoidedDestructor_Precache()
{
	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Voided Destructor");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_voided_destructor");
	strcopy(data.Icon, sizeof(data.Icon), "victoria_destructor");
	data.IconCustom = true;
	data.Flags = 0;
	data.Category = Type_Void;
	data.Precache = ClotPrecache;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static void ClotPrecache()
{
	PrecacheSoundArray(g_DeathSounds);
	PrecacheSoundArray(g_HurtSounds);
	PrecacheSoundArray(g_IdleAlertedSounds);
	PrecacheSound(g_ExplosionSounds);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3], int team)
{
	return VoidedDestructor(vecPos, vecAng, team);
}

methodmap VoidedDestructor < CSeaBody
{
	public void PlayIdleSound()
	{
		if(this.m_flNextIdleSound > GetGameTime(this.index))
			return;
		
		EmitSoundToAll(g_IdleAlertedSounds[GetRandomInt(0, sizeof(g_IdleAlertedSounds) - 1)], this.index, SNDCHAN_VOICE, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME, 100);
		this.m_flNextIdleSound = GetGameTime(this.index) + GetRandomFloat(12.0, 24.0);
	}
	public void PlayHurtSound()
	{
		EmitSoundToAll(g_HurtSounds[GetRandomInt(0, sizeof(g_HurtSounds) - 1)], this.index, SNDCHAN_VOICE, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME, 100);
	}
	public void PlayDeathSound() 
	{
		EmitSoundToAll(g_DeathSounds[GetRandomInt(0, sizeof(g_DeathSounds) - 1)], this.index, SNDCHAN_VOICE, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME, 100);
	}
	public void PlayExplosionSound() 
	{
		EmitSoundToAll(g_ExplosionSounds, this.index, SNDCHAN_VOICE, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME, GetRandomInt(80,125));
	}
	
	public VoidedDestructor(float vecPos[3], float vecAng[3], int ally)
	{
		VoidedDestructor npc = view_as<VoidedDestructor>(CClotBody(vecPos, vecAng, COMBINE_CUSTOM_MODEL, "1.4", "5000", ally, false, .isGiant = true));

		SetVariantInt(16);
		AcceptEntityInput(npc.index, "SetBodyGroup");

		i_NpcWeight[npc.index] = 3;
		npc.SetActivity("ACT_SEABORN_WALK_TOOL_3");
		
		npc.m_iBleedType = BLEEDTYPE_VOID;
		npc.m_iStepNoiseType = STEPSOUND_NORMAL;
		npc.m_iNpcStepVariation = STEPTYPE_COMBINE;
		
		func_NPCDeath[npc.index] = VoidedDestructor_NPCDeath;
		func_NPCOnTakeDamage[npc.index] = VoidedDestructor_OnTakeDamage;
		func_NPCThink[npc.index] = VoidedDestructor_ClotThink;
		
		KillFeed_SetKillIcon(npc.index, "firedeath");
		npc.m_flSpeed = 220.0;
		npc.m_flGetClosestTargetTime = 0.0;
		npc.m_flNextMeleeAttack = 0.0;
		ApplyStatusEffect(npc.index, npc.index, "Fluid Movement", FAR_FUTURE);	
		
		SetEntityRenderColor(npc.index, 200, 0, 200, 255);

		npc.m_iWearable1 = npc.EquipItem("weapon_bone", "models/workshop/weapons/c_models/C_Crossing_Guard/C_Crossing_Guard.mdl");
		SetVariantString("0.8");
		AcceptEntityInput(npc.m_iWearable1, "SetModelScale");
	    SetEntityRenderColor(npc.m_iWearable1, 200, 50, 255, 255);

		npc.m_iWearable2 = npc.EquipItem("head", "models/workshop/player/items/medic/robo_medic_physician_mask/robo_medic_physician_mask.mdl");
		SetVariantString("1.5");
		AcceptEntityInput(npc.m_iWearable2, "SetModelScale");
	    SetEntityRenderColor(npc.m_iWearable2, 100, 0, 100, 255);

		npc.m_iWearable3 = npc.EquipItem("partyhat", "models/workshop/player/items/soldier/thief_soldier_helmet/thief_soldier_helmet.mdl");
		SetVariantString("1.25");
		AcceptEntityInput(npc.m_iWearable3, "SetModelScale");
	    SetEntityRenderColor(npc.m_iWearable3, 200, 0, 200, 255);

		npc.m_iWearable4 = npc.EquipItem("head", "models/workshop/player/items/demo/sbox2014_juggernaut_jacket/sbox2014_juggernaut_jacket.mdl");
		SetVariantString("1.0");
		AcceptEntityInput(npc.m_iWearable4, "SetModelScale");
	    SetEntityRenderColor(npc.m_iWearable4, 150, 0, 150, 255);

		npc.m_flMeleeArmor = 1.0;
		npc.m_flRangedArmor = 0.65;
		return npc;
	}
}

static void VoidedDestructor_ClotThink(int iNPC)
{
	VoidedDestructor npc = view_as<VoidedDestructor>(iNPC);

	float gameTime = GetGameTime(npc.index);
	if(npc.m_flNextDelayTime > gameTime)
		return;
	
	npc.m_flNextDelayTime = gameTime + DEFAULT_UPDATE_DELAY_FLOAT;
	npc.Update();

	if(npc.m_blPlayHurtAnimation)
	{
		npc.AddGesture("ACT_GESTURE_FLINCH_HEAD", false);
		npc.PlayHurtSound();
		npc.m_blPlayHurtAnimation = false;
	}
	
	if(npc.m_flNextThinkTime > gameTime)
		return;
	
	npc.m_flNextThinkTime = gameTime + 0.1;

	if(npc.m_flGetClosestTargetTime < gameTime)
	{
		npc.m_iTarget = GetClosestTarget(npc.index);
		npc.m_flGetClosestTargetTime = gameTime + 1.0;
	}
	
	if(IsValidEnemy(npc.index, npc.m_iTarget))
	{
		float vecMe[3]; WorldSpaceCenter(npc.index, vecMe);
		float vecTarget[3]; WorldSpaceCenter(npc.m_iTarget, vecTarget );
		float distance = GetVectorDistance(vecTarget, vecMe, true);		
		
		if(distance < npc.GetLeadRadius())
		{
			float vPredictedPos[3]; PredictSubjectPosition(npc, npc.m_iTarget,_,_, vPredictedPos);
			npc.SetGoalVector(vPredictedPos);
		}
		else 
		{
			npc.SetGoalEntity(npc.m_iTarget);
		}

		npc.StartPathing();

		if(npc.m_flNextMeleeAttack < gameTime)
		{
			npc.m_flNextMeleeAttack = gameTime + 3.0;

			float radius = 400.0;
			float speed = 0.6;
			if(NpcStats_VestanCallToArms(npc.index))
				speed *= 0.6;
				radius = 500.0;

			npc.PlayExplosionSound();
			spawnRing_Vectors(vecMe, radius, 0.0, 0.0, 100.0, "materials/sprites/laserbeam.vmt", 200, 50, 255, 175, 1, speed, 10.0, 0.1, 1, 640.0);
			Explode_Logic_Custom(25.0, -1, npc.index, -1, vecMe, radius, _, 0.75, true, _, false, _, VoidedDestructor_ExplodePost);
		}
	}
	else
	{
		npc.StopPathing();
		npc.m_flGetClosestTargetTime=0.0;
	}
	npc.PlayIdleSound();
}

static void VoidedDestructor_ExplodePost(int attacker, int victim, float damage, int weapon)
{
	Elemental_AddVoidDamage(victim, attacker, 10);
}

static Action VoidedDestructor_OnTakeDamage(int victim, int &attacker, int &inflictor, float &damage, int &damagetype, int &weapon, float damageForce[3], float damagePosition[3], int damagecustom)
{
	if(attacker < 1)
		return Plugin_Continue;
	
	VoidedDestructor npc = view_as<VoidedDestructor>(victim);
	float gameTime = GetGameTime(npc.index);
	if(npc.m_flHeadshotCooldown < gameTime)
	{
		npc.m_flHeadshotCooldown = gameTime + DEFAULT_HURTDELAY;
		npc.m_blPlayHurtAnimation = true;
	}
	return Plugin_Changed;
}

static void VoidedDestructor_NPCDeath(int entity)
{
	VoidedDestructor npc = view_as<VoidedDestructor>(entity);
	if(!npc.m_bGib)
		npc.PlayDeathSound();
	
	if(IsValidEntity(npc.m_iWearable1))
		RemoveEntity(npc.m_iWearable1);

	if(IsValidEntity(npc.m_iWearable2))
		RemoveEntity(npc.m_iWearable2);

	if(IsValidEntity(npc.m_iWearable3))
		RemoveEntity(npc.m_iWearable3);

	if(IsValidEntity(npc.m_iWearable4))
		RemoveEntity(npc.m_iWearable4);
}
