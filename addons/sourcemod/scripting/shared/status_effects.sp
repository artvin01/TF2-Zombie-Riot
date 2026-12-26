


static ArrayList AL_StatusEffects;

#define BUFF_ATTACKSPEED_BUFF_DISABLE (1 << 1)
#define BUFF_PROJECTILE_SPEED (1 << 2)
#define BUFF_PROJECTILE_RANGE (1 << 3)

enum struct StatusEffect
{
	char BuffName[64];			 //Used to identify
	//Desc is just, the name + desc
	/*
	Example:
	Teslar Electric
	Desc will be:
	Texlar Electric Desc
	*/

	char HudDisplay[8]; //what it should say in the damage or hurt hud
	char AboveEnemyDisplay[8]; //Should it display above their head, like silence X
	char PrefixEnemyName[24]; //displays in their actual name
	float DamageTakenMulti; //Resistance or vuln
	float DamageDealMulti;	//damage buff or nerf
	float MovementspeedModif;	//damage buff or nerf
	float MovementspeedModifPlayer;	//damage buff or nerf
	float JumpBoostModifPlayer;	//damage buff or nerf
	bool Positive;//Is it a good buff, if yes, do true
	bool ElementalLogic;
	bool FullEffectivenessOnBosses; // Some debuffs are made less effective on bosses, this skips that

	int LinkedStatusEffect; //Which status effect is used for below
	int LinkedStatusEffectNPC; //Which status effect is used for below
	float AttackspeedBuff;	//damage buff or nerf
	int FlagAttackspeedLogic;	//Extra Things

	//IS it elemental? If yes, dont get blocked or removed.
	bool ShouldScaleWithPlayerCount; 
	int Slot; 
	int SlotPriority; 
	//If its a buff like the medigun buff where it only affects 1 more person, then it shouldnt do anything.

	//Incase more complex stuff is needed.
	//See Enfeeble
	Function OnTakeDamage_TakenFunc;
	Function OnTakeDamage_DealFunc;
	Function Status_SpeedFunc;
	Function HudDisplay_Func;
	Function TimerRepeatCall_Func; //for things such as regen. calls at a fixed 0.4.
	Function OnTakeDamage_PostVictim;
	Function OnTakeDamage_PostAttacker;
	Function OnBuffStarted;
	Function OnBuffStoreRefresh;
	Function OnBuffEndOrDeleted;

	void Blank()
	{
		
		this.OnTakeDamage_TakenFunc		= INVALID_FUNCTION;
		this.OnTakeDamage_DealFunc		= INVALID_FUNCTION;
		this.Status_SpeedFunc			= INVALID_FUNCTION;
		this.HudDisplay_Func			= INVALID_FUNCTION;
		this.TimerRepeatCall_Func		= INVALID_FUNCTION;
		this.OnTakeDamage_PostVictim	= INVALID_FUNCTION;
		this.OnTakeDamage_PostAttacker	= INVALID_FUNCTION;
		this.OnBuffStarted				= INVALID_FUNCTION;
		this.OnBuffStoreRefresh			= INVALID_FUNCTION;
		this.OnBuffEndOrDeleted			= INVALID_FUNCTION;
		this.DamageTakenMulti 			= -1.0;
		this.DamageDealMulti 			= -1.0;
		this.MovementspeedModif 		= -1.0;
		this.MovementspeedModifPlayer 	= -1.0;
		this.JumpBoostModifPlayer		= -1.0;
		this.AttackspeedBuff			= -1.0;
		this.ElementalLogic 			= false;
		this.FullEffectivenessOnBosses	= false;
		this.FlagAttackspeedLogic		= 0;
		this.Slot 						= 0;
		this.SlotPriority 				= 0;

	}
}


static const char Categories[][] =
{
	"Positive",
	"Negative",
	"Prefixes",
};
#define MAXBUFFSEXPLAIN 750
bool DisplayBuffHintToClient[MAXPLAYERS][MAXBUFFSEXPLAIN];
float DisplayChatBuffCD[MAXPLAYERS];


enum struct E_StatusEffect
{
	bool TotalOwners[MAXENTITIES];
	/*
		Example: Teslar stick gives 25% more damage
		on a full server it would nerf that bonus to 8%
		however the user would outright get less from it and their DPS drops
		This would solve the issue where, if the owner actually applied it, they'd get the max benifit (or only more)
	*/
	float TimeUntillOver;
	int BuffIndex;

	//This is used for function things
	float DataForUse;
	int WearableUse;
	int WearableUse2;
	int VictimSave;
	bool MarkedForDeletion;

	void ApplyStatusEffect_Internal(int owner, int victim, bool HadBuff, int ArrayPosition)
	{
		if(!E_AL_StatusEffects[victim])
			E_AL_StatusEffects[victim] = new ArrayList(sizeof(E_StatusEffect));
		
		this.VictimSave = victim;

		if(owner > 0)
			this.TotalOwners[owner] = true;

		if(!HadBuff)
			E_AL_StatusEffects[victim].PushArray(this);
		else
			E_AL_StatusEffects[victim].SetArray(ArrayPosition, this);
	}

	void RemoveStatus(bool OnlyCastLogic = false)
	{
		static StatusEffect Apply_MasterStatusEffect;
		AL_StatusEffects.GetArray(this.BuffIndex, Apply_MasterStatusEffect);
		if(Apply_MasterStatusEffect.OnBuffEndOrDeleted != INVALID_FUNCTION && Apply_MasterStatusEffect.OnBuffEndOrDeleted)
		{
			Call_StartFunction(null, Apply_MasterStatusEffect.OnBuffEndOrDeleted);
			Call_PushCell(this.VictimSave);
			Call_PushArray(Apply_MasterStatusEffect, sizeof(Apply_MasterStatusEffect));
			Call_PushArray(this, sizeof(this));
			Call_Finish();
		}
		bool UpdateClient = false;
		if((Apply_MasterStatusEffect.MovementspeedModifPlayer != -1.0 && Apply_MasterStatusEffect.MovementspeedModifPlayer) ||
		((Apply_MasterStatusEffect.JumpBoostModifPlayer != -1.0 && Apply_MasterStatusEffect.JumpBoostModifPlayer)))
		{
			UpdateClient = true;
		}
		if(!OnlyCastLogic)
		{
			int ArrayPosition = E_AL_StatusEffects[this.VictimSave].FindValue(this.BuffIndex, E_StatusEffect::BuffIndex);
			E_AL_StatusEffects[this.VictimSave].Erase(ArrayPosition);
		}
		
		if(this.VictimSave > 0 && this.VictimSave <= MaxClients && UpdateClient)
			if(IsValidClient(this.VictimSave))
				Store_ApplyAttribs(this.VictimSave);
	}
}

static const char MissSound[][] =
{
	"weapons/fx/nearmiss/bulletltor08.wav",
	"weapons/fx/nearmiss/bulletltor09.wav",
	"weapons/fx/nearmiss/bulletltor10.wav",
	"weapons/fx/nearmiss/bulletltor11.wav",
	"weapons/fx/nearmiss/bulletltor13.wav",
	"weapons/fx/nearmiss/bulletltor14.wav",
};
static const char XenoInfect[][] =
{
	"items/powerup_pickup_plague_infected.wav",
};
static const char BoingSound[][] =
{
	"player/taunt_springrider_squeak1.wav",
	"player/taunt_springrider_squeak2.wav",
	"player/taunt_springrider_squeak3.wav",
	"player/taunt_springrider_squeak4.wav",
	"player/taunt_springrider_squeak5.wav",
};
static const char HeartBroken_Dissapear[][] =
{
	"ui/quest_decode_halloween.wav",
};

void ResetExplainBuffStatus(int client)
{
	DisplayChatBuffCD[client] = 0.0;
	for(int c = 0; c < MAXBUFFSEXPLAIN; c++)
	{
		DisplayBuffHintToClient[client][c] = false;
	}
}
void DeleteStatusEffectsFromAll()
{
	for(int c = 0; c < MAXENTITIES; c++)
	{
		StatusEffectReset(c, true);
	}
}
void InitStatusEffects()
{
	//First delete everything
	delete AL_StatusEffects;
	AL_StatusEffects = new ArrayList(sizeof(StatusEffect));
	PrecacheSoundArray(MissSound);
	PrecacheSoundArray(XenoInfect);
	PrecacheSoundArray(BoingSound);
	PrecacheSoundArray(HeartBroken_Dissapear);

	DeleteStatusEffectsFromAll();
	//clear all existing ones
	StatusEffects_TeslarStick();
	StatusEffects_Ludo();
	StatusEffects_Cryo();
	StatusEffects_PotionWand();
	StatusEffects_Enfeeble();
	StatusEffects_BuildingAntiRaid();
	StatusEffects_WidowsWine();
	StatusEffects_CrippleDebuff();
#if defined ZR
	StatusEffects_MagnesisStrangle();
#endif
	StatusEffects_Cudgel();
	StatusEffects_MaimDebuff();
	StatusEffects_Prosperity();
	StatusEffects_CombineCommander();
	StatusEffects_VoidLogic();
	StatusEffects_DebuffMarked();
	StatusEffects_Silence();
	StatusEffects_LogosDebuff();
	StatusEffects_Vesta();
	StatusEffects_Pernell();
	StatusEffects_Medieval();
	StatusEffects_MERLT0N_BUFF();
	StatusEffects_SevenHeavySouls();
	StatusEffects_SupportWeapons();
	StatusEffects_BobDuck();
	StatusEffects_ElementalWand();
	StatusEffects_FallenWarrior();
	StatusEffects_CasinoDebuff();
#if defined ZR
	StatusEffects_Aperture();
	StatusEffects_Ruiania();
	StatusEffects_BrickWeapon();
#endif
	StatusEffects_WeaponSpecific_VisualiseOnly();
	StatusEffects_StatusEffectListOnly();
	StatusEffects_PurnellKitDeBuffs();
	StatusEffects_PurnellKitBuffs();
	StatusEffects_Construction();
	StatusEffects_BubbleWand1();
	StatusEffects_BubbleWand2();
	StatusEffects_Plasm();
	StatusEffects_Challenger();

	//freeplay last.
	StatusEffects_Freeplay1();
	StatusEffects_Freeplay2();
	StatusEffects_Freeplay3();
	StatusEffects_Modifiers();
	StatusEffects_Explainelemental();
	StatusEffects_Purge();
	StatusEffects_XenoLab();

#if defined ZR
	StatusEffects_Ritualist();
	StatusEffects_Rogue3();
	StatusEffects_SkullServants();
	StatusEffects_GamemodeMadnessSZF();
	StatusEffects_Raigeki();
	StatusEffects_Fridge();
	StatusEffects_IndexNurseFather();
	StatusEffects_Gunsaw();
	StatusEffects_Red_Mist();
#endif
	StatusEffects_Construction2();
	StatusEffects_AllyInvulnDebuffs();
	StatusEffects_Construct2_EnemyModifs();
	StatusEffects_HeartBroken();
	StatusEffects_ShieldLogic();
	StatusEffects_Barracks();
	StatusEffects_ManaRecharge();
	StatusEffects_NothingThere();

	StatusEffects_NailgunTrap();
	StatusEffects_MortarDebuff();
}

static int CategoryPage[MAXPLAYERS];
void Items_StatusEffectListMenu(int client, int page = -1, bool inPage = false)
{
	Menu menu = new Menu(Items_StatusEffectListMenuH);
	SetGlobalTransTarget(client);

	if(inPage)
	{
		StatusEffect data;
		AL_StatusEffects.GetArray(page, data);
		

		char buffer[400];
		char buffer2[400];
		char buffer3[400];
		FormatEx(buffer, sizeof(buffer), "%s Desc", data.BuffName);
		if(data.BuffName[0])
		{
			if(TranslationPhraseExists(buffer))
			{
				Format(buffer, sizeof(buffer), "%t", buffer);
				if(data.ElementalLogic)
					Format(buffer3, sizeof(buffer3), "%t", "Is Elemental");

				menu.SetTitle("%s\n%t\n \n%s\n%s\n", data.HudDisplay, data.BuffName, buffer, buffer3);
			}
			else
			{
				menu.SetTitle("%s\n%s\n ", data.HudDisplay, data.BuffName);
			}
		}
		
		IntToString(page, buffer2, sizeof(buffer2));
		FormatEx(buffer, sizeof(buffer), "%t", "Back");
		menu.AddItem(buffer2, buffer);

		menu.Display(client, MENU_TIME_FOREVER);
	}
	else if(page != -1)
	{
		//int kills;
		int pos;

		StatusEffect data;
		int length = AL_StatusEffects.Length;
		char buffer2[400];
		for(int i; i < length; i++)
		{
			AL_StatusEffects.GetArray(i, data);
			int category = -1;
			
			if(data.BuffName[0])
			{
				if (data.PrefixEnemyName[0])
					category = 2;
				else if (!data.Positive)
					category = 1;
				else
					category = 0;
			}
			
			if (category == CategoryPage[client])
			{
				IntToString(i, buffer2, sizeof(buffer2));
				Format(data.BuffName, sizeof(data.BuffName), "%s\n%s", data.HudDisplay, data.BuffName);

				if(i == page)
					pos = menu.ItemCount;
				
				menu.AddItem(buffer2, data.BuffName);
			}
		}

		menu.SetTitle("%t\n%t\n \n%t\n ", "TF2: Zombie Riot", "StatusEffectList", Categories[CategoryPage[client]]);

		menu.ExitBackButton = true;
		menu.DisplayAt(client, (pos / 7 * 7), MENU_TIME_FOREVER);
	}
	else
	{
		if(CategoryPage[client] < 0)
			CategoryPage[client] = 0;
		//menu.SetTitle("%t\n%t\n \n%t\n ", "TF2: Zombie Riot", "StatusEffectList", "Zombie Kills", kills);
		menu.SetTitle("%t\n%t\n ", "TF2: Zombie Riot", "StatusEffectList");

		char data[16], buffer[64];
		for(int i; i < sizeof(Categories); i++)
		{
			IntToString(i, data, sizeof(data));
			FormatEx(buffer, sizeof(buffer), "%s", Categories[i]);
			menu.AddItem(data, buffer);
		}

		menu.ExitBackButton = true;
		menu.DisplayAt(client, (CategoryPage[client] / 7 * 7), MENU_TIME_FOREVER);
		CategoryPage[client] = -1;
	}
}

public int Items_StatusEffectListMenuH(Menu menu, MenuAction action, int client, int choice)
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
				if(CategoryPage[client] == -1)
				{
#if defined ZR
					Store_Menu(client);
#endif
				}
				else
				{
					//char data[16];
					//if(menu.GetItem(1, data, sizeof(data)))	// Category -> Main
					{
						Items_StatusEffectListMenu(client, -1, false);
					}
					//else if(menu.GetItem(0, data, sizeof(data)))	// Item -> Category
					//{
					//	Items_StatusEffectListMenu(client, StringToInt(data), false);
					//}
				}
			}
			else
			{
				CategoryPage[client] = -1;
			}
		}
		case MenuAction_Select:
		{
			char buffer[16], data[16];
			menu.GetItem(choice, buffer, sizeof(buffer));
			int id = StringToInt(buffer);

			if(CategoryPage[client] == -1)	// Main -> Category
			{
				CategoryPage[client] = id;
				Items_StatusEffectListMenu(client, 0, false);
			}
			else if(choice || menu.GetItem(1, data, sizeof(data)))	// Category -> Item
			{
				Items_StatusEffectListMenu(client, StringToInt(buffer), true);
			}
			else	// Item -> Category
			{
				Items_StatusEffectListMenu(client, StringToInt(buffer), false);
			}
		}
	}
	return 0;
}

int StatusEffect_AddBlank()
{
	StatusEffect data;
	data.Blank();
	return AL_StatusEffects.PushArray(data);
}

int StatusEffect_AddGlobal(StatusEffect data)
{
	if(data.AttackspeedBuff > 0.0)
	{
		/*
		//check for linked.
		if(!data.LinkedStatusEffect)
		{
			LogError("%s | NO LINKED BUFF FOR ATTACKSPEED.", data.BuffName);
		}
		if(!data.LinkedStatusEffectNPC)
		{
			LogError("%s | NO LINKED BUFF FOR ATTACKSPEED.", data.BuffName);
		}
		*/
		data.LinkedStatusEffect 		= StatusEffect_AddBlank();
		data.LinkedStatusEffectNPC 		= StatusEffect_AddBlank();
	}
	else
	{
		data.LinkedStatusEffect 		= 0;
		data.LinkedStatusEffectNPC 		= 0;
	}
	int ReturnIndex = AL_StatusEffects.PushArray(data);
	data.Blank();
	return ReturnIndex;
}

stock void RemoveSpecificBuff(int victim, const char[] name, int IndexID = -1, bool UpdateAttackspeed = true)
{
	int index;
	if(IndexID != -1)
		index = IndexID;
	else
		index = AL_StatusEffects.FindString(name, StatusEffect::BuffName);

	if(index == -1)
	{
		LogError("ApplyStatusEffect , invalid buff name: ''%s''",name);
		return;
	}
	E_StatusEffect Apply_StatusEffect;
	StatusEffect Apply_MasterStatusEffect;

	int ArrayPosition;
	if(E_AL_StatusEffects[victim])
	{
		ArrayPosition = E_AL_StatusEffects[victim].FindValue(index, E_StatusEffect::BuffIndex);
		if(ArrayPosition != -1)
		{
			E_AL_StatusEffects[victim].GetArray(ArrayPosition, Apply_StatusEffect);
			AL_StatusEffects.GetArray(Apply_StatusEffect.BuffIndex, Apply_MasterStatusEffect);
			if(UpdateAttackspeed)
				StatusEffect_UpdateAttackspeedAsap(victim, Apply_MasterStatusEffect, Apply_StatusEffect, false);
			Apply_StatusEffect.RemoveStatus();
		}
	}
}

//Got lazy, tired of doing so many indexs.

int HasSpecificBuff(int victim, const char[] name, int IndexID = -1, int attacker = 0, float &duration = 0.0)
{
	//doesnt even have abuff...
	if(!E_AL_StatusEffects[victim])
		return 0;

	int index;
	if(IndexID != -1)
		index = IndexID;
	else
		index = AL_StatusEffects.FindString(name, StatusEffect::BuffName);

	if(index == -1)
	{
		CPrintToChatAll("{crimson} A DEV FUCKED UP!!!!!!!!! Name %s GET AN ADMIN RIGHT NOWWWWWWWWWWWWWW!^!!!!!!!!!!!!!!!!!!one111 (more then 0)",name);
		LogError("ApplyStatusEffect A DEV FUCKED UP!!!!!!!!! Name %s",name);
		return 0;
	}
	E_StatusEffect Apply_StatusEffect;
	int ArrayPosition;
	int Return = false;
	ArrayPosition = E_AL_StatusEffects[victim].FindValue(index, E_StatusEffect::BuffIndex);
	if(ArrayPosition != -1)
	{
		E_AL_StatusEffects[victim].GetArray(ArrayPosition, Apply_StatusEffect);
		if(Apply_StatusEffect.TimeUntillOver >= GetGameTime())
		{
			duration = Apply_StatusEffect.TimeUntillOver - GetGameTime();

			if(Apply_StatusEffect.TotalOwners[attacker])
				Return = 3;
			else if(Apply_StatusEffect.TotalOwners[victim])
				Return = 2;
			else
				Return = 1;
		}
	}
	

	return Return;
}
stock void RemoveAllBuffs(int victim, bool RemoveGood, bool Everything = false)
{
	if(!E_AL_StatusEffects[victim])
		return;
		
	if(Everything)
	{
		delete E_AL_StatusEffects[victim];
		return;
	}
	static StatusEffect Apply_MasterStatusEffect;
	static E_StatusEffect Apply_StatusEffect;
	//No debuffs or status effects, skip.
	for(int i; i<E_AL_StatusEffects[victim].Length; i++)
	{
		E_AL_StatusEffects[victim].GetArray(i, Apply_StatusEffect);
		AL_StatusEffects.GetArray(Apply_StatusEffect.BuffIndex, Apply_MasterStatusEffect);
		if(Apply_StatusEffect.TimeUntillOver < GetGameTime() || Apply_StatusEffect.MarkedForDeletion)
		{
			StatusEffect_UpdateAttackspeedAsap(victim, Apply_MasterStatusEffect, Apply_StatusEffect, false);
			Apply_StatusEffect.RemoveStatus();
			i = 0;
			//reloop
			continue;
		}
		//They do not have a buffname, this means that it can break other things depending on this!
		if(!Apply_MasterStatusEffect.BuffName[0])
		{
			continue;
		}
		if(!Apply_MasterStatusEffect.Positive && !RemoveGood && !Apply_MasterStatusEffect.ElementalLogic)
		{
			StatusEffect_UpdateAttackspeedAsap(victim, Apply_MasterStatusEffect, Apply_StatusEffect, false);
			Apply_StatusEffect.RemoveStatus();
			i = 0;
			//reloop
			continue;
		}
		else if(Apply_MasterStatusEffect.Positive && RemoveGood && !Apply_MasterStatusEffect.ElementalLogic)
		{
			StatusEffect_UpdateAttackspeedAsap(victim, Apply_MasterStatusEffect, Apply_StatusEffect, false);
			Apply_StatusEffect.RemoveStatus();
			i = 0;
			//reloop
			continue;
		}
	}
	
}
void ApplyStatusEffect(int owner, int victim, const char[] name, float Duration, int IndexID = -1)
{
	int index;
	if(IndexID != -1)
		index = IndexID;
	else
		index = AL_StatusEffects.FindString(name, StatusEffect::BuffName);

	if(index == -1)
	{
		CPrintToChatAll("{crimson} A DEV FUCKED UP!!!!!!!!! Name %s GET AN ADMIN RIGHT NOWWWWWWWWWWWWWW!^!!!!!!!!!!!!!!!!!!one111 (more then 0)",name);
		LogError("ApplyStatusEffect A DEV FUCKED UP!!!!!!!!! Name %s",name);
		return;
	}
	StatusEffect Apply_MasterStatusEffect;
	E_StatusEffect Apply_StatusEffect;
	AL_StatusEffects.GetArray(index, Apply_MasterStatusEffect);
	if(HasSpecificBuff(victim, "Hardened Aura"))
	{
		if(!Apply_MasterStatusEffect.Positive && !Apply_MasterStatusEffect.ElementalLogic)
		{
			//Immunity to all debuffs except elementals, dont ignore buffs with no name, this is due to them having internal logic.
			if(Apply_MasterStatusEffect.BuffName[0])
				return;
		}
	}

#if defined ZR
	if(!Apply_MasterStatusEffect.Positive)
		Rogue_ParadoxDLC_DebuffTime(victim, Duration);
#endif

	int CurrentSlotSaved = Apply_MasterStatusEffect.Slot;
	int CurrentPriority = Apply_MasterStatusEffect.SlotPriority;
	float CurrentData = 0.0;
	if(CurrentSlotSaved > 0 && E_AL_StatusEffects[victim])
	{ 
		//We need to see if they have a currently prioritised buff/debuff already
		//loop through the existing debuffs?
		int length = E_AL_StatusEffects[victim].Length;
		for(int i; i<length; i++)
		{
			static StatusEffect Local_Apply_MasterStatusEffect;
			static E_StatusEffect Local_Apply_StatusEffect;
			E_AL_StatusEffects[victim].GetArray(i, Local_Apply_StatusEffect);
			AL_StatusEffects.GetArray(Local_Apply_StatusEffect.BuffIndex, Local_Apply_MasterStatusEffect);
			if(Local_Apply_StatusEffect.TimeUntillOver < GetGameTime())
			{
				continue;
			}
			if(index == Local_Apply_StatusEffect.BuffIndex)
				continue;
			if(Local_Apply_MasterStatusEffect.Slot <= 0)
				continue;
			if(CurrentSlotSaved == Local_Apply_MasterStatusEffect.Slot)
			{
				if(CurrentPriority > Local_Apply_MasterStatusEffect.SlotPriority)
				{
					// New buff is high priority, remove this one, stop the loop
					CurrentData = Local_Apply_StatusEffect.DataForUse;
					
					float CurrentTime = Local_Apply_StatusEffect.TimeUntillOver - GetGameTime();
					if(Duration < CurrentTime)
						Duration = CurrentTime;
					
					StatusEffect_UpdateAttackspeedAsap(victim, Local_Apply_MasterStatusEffect, Local_Apply_StatusEffect, false);
					Local_Apply_StatusEffect.RemoveStatus();
					i = 0;
					//reloop
					length = E_AL_StatusEffects[victim].Length;
					break;
				}
				else if(CurrentPriority < Local_Apply_MasterStatusEffect.SlotPriority)
				{
					// New buff is low priority, Extend the stronger one if this one is longer
					index = Local_Apply_StatusEffect.BuffIndex;
					break;
				}
			}
		}
	}


	//go back to our original......
	bool HadBuffBefore = false;
	int ArrayPosition;
	if(E_AL_StatusEffects[victim])
	{
		ArrayPosition = E_AL_StatusEffects[victim].FindValue(index, E_StatusEffect::BuffIndex);
		if(ArrayPosition != -1)
		{
			HadBuffBefore = true;
			E_AL_StatusEffects[victim].GetArray(ArrayPosition, Apply_StatusEffect);
			float CurrentTime = Apply_StatusEffect.TimeUntillOver - GetGameTime();
			if(Duration > CurrentTime)
			{
				//longer duration was found, override.
				Apply_StatusEffect.TimeUntillOver = GetGameTime() + Duration;
			}
		}
	}
	Apply_StatusEffect.BuffIndex = index;
	
	if(!HadBuffBefore)
	{
		Apply_StatusEffect.TimeUntillOver = GetGameTime() + Duration;
		Apply_StatusEffect.DataForUse = CurrentData;
	}
	bool UpdateClient = false;
	Apply_StatusEffect.ApplyStatusEffect_Internal(owner, victim, HadBuffBefore, ArrayPosition);
	if(!HadBuffBefore)
	{
		AL_StatusEffects.GetArray(index, Apply_MasterStatusEffect);
		if(Apply_MasterStatusEffect.OnBuffStarted != INVALID_FUNCTION && Apply_MasterStatusEffect.OnBuffStarted)
		{
			Call_StartFunction(null, Apply_MasterStatusEffect.OnBuffStarted);
			Call_PushCell(victim);
			Call_PushArray(Apply_MasterStatusEffect, sizeof(Apply_MasterStatusEffect));
			Call_PushArray(Apply_StatusEffect, sizeof(Apply_StatusEffect));
			Call_Finish();
		}
		if((Apply_MasterStatusEffect.MovementspeedModifPlayer != -1.0 && Apply_MasterStatusEffect.MovementspeedModifPlayer) ||
		((Apply_MasterStatusEffect.JumpBoostModifPlayer != -1.0 && Apply_MasterStatusEffect.JumpBoostModifPlayer)))
		{
			UpdateClient = true;
		}
	}

	if(victim > 0 && victim <= MaxClients && UpdateClient)
		Store_ApplyAttribs(victim);

	if(owner > 0 && owner <= MaxClients)
	{
	 	if(owner != victim)
			ExplainBuffToClient(owner, Apply_MasterStatusEffect, true);
	}
	
	int linked = Apply_MasterStatusEffect.LinkedStatusEffect;
	if(linked > 0)
	{
		ApplyStatusEffect(owner, victim, "", 9999999.9, linked);
	}
	
}

void StatusEffect_UpdateAttackspeedAsap(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, bool HasBuff = true)
{
	if(Apply_MasterStatusEffect.AttackspeedBuff > 0.0)
	{
		//Instatly remove the sub,par buffs they had
		//do twice due to npc buffs and such.
		Status_Effects_AttackspeedBuffChange(victim, Apply_MasterStatusEffect, Apply_StatusEffect, HasBuff);
		RemoveSpecificBuff(victim, "", Apply_MasterStatusEffect.LinkedStatusEffectNPC, false);
		
		Status_Effects_AttackspeedBuffChange(victim, Apply_MasterStatusEffect, Apply_StatusEffect, HasBuff);
		RemoveSpecificBuff(victim, "", Apply_MasterStatusEffect.LinkedStatusEffect, false);
	}
}

void StatusEffectReset(int victim, bool force)
{
	if(!E_AL_StatusEffects[victim])
		return;
	
	static E_StatusEffect Apply_StatusEffect;
	int length = E_AL_StatusEffects[victim].Length;
	for(int i = length - 1; i >= 0; i--)
	{
		E_AL_StatusEffects[victim].GetArray(i, Apply_StatusEffect);
		Apply_StatusEffect.RemoveStatus(true);
		//only remove effects.
	}

	if(force)
	{
		delete E_AL_StatusEffects[victim];
		return;
	}

}

/*
bool StatusEffects_HasDebuffOrBuff(int victim)
{
	if(!E_AL_StatusEffects[victim])
		return false;
	
	return true;
}
*/
//any buff that gives you resistances
/*
	Meaning the VICTIM gets LESS damage!!
*/
void StatusEffect_OnTakeDamage_TakenPositive(int victim, int attacker, float &damage, int damagetype)
{
	if(!E_AL_StatusEffects[victim])
		return;

	//nope!! no resistances!!
	if(damagetype & DMG_TRUEDAMAGE)
		return;

	float DamageRes = 1.0;
	
	static StatusEffect Apply_MasterStatusEffect;
	static E_StatusEffect Apply_StatusEffect;
	//No debuffs or status effects, skip.
	int length = E_AL_StatusEffects[victim].Length;
	for(int i; i<length; i++)
	{
		E_AL_StatusEffects[victim].GetArray(i, Apply_StatusEffect);
		AL_StatusEffects.GetArray(Apply_StatusEffect.BuffIndex, Apply_MasterStatusEffect);
		if(Apply_StatusEffect.TimeUntillOver < GetGameTime())
		{
			continue;
		}
		if(Apply_MasterStatusEffect.DamageTakenMulti == -1.0)
		{
			//Skip.
			continue;
		}
		if(!Apply_MasterStatusEffect.Positive)
		{
			//Not positive. skip.
			continue;
		}
		
		float DamageToNegate = Apply_MasterStatusEffect.DamageTakenMulti;
		if(Apply_MasterStatusEffect.OnTakeDamage_TakenFunc != INVALID_FUNCTION && Apply_MasterStatusEffect.OnTakeDamage_TakenFunc)
		{
			//We have a valid function ignore the original value.
			Call_StartFunction(null, Apply_MasterStatusEffect.OnTakeDamage_TakenFunc);
			Call_PushCell(attacker);
			Call_PushCell(victim);
			Call_PushArray(Apply_MasterStatusEffect, sizeof(Apply_MasterStatusEffect));
			Call_PushArray(Apply_StatusEffect, sizeof(Apply_StatusEffect));
			Call_PushCell(damagetype);
			Call_PushFloatRef(damage);
			Call_Finish(DamageToNegate);
		}

		if(!Apply_MasterStatusEffect.ShouldScaleWithPlayerCount || Apply_StatusEffect.TotalOwners[victim])
		{
			damage *= DamageToNegate;
		}
		else
		{
			DamageRes *= DamageToNegate;
		}
	}
#if defined ZR
	if(RaidbossIgnoreBuildingsLogic(1) && GetTeam(victim) == TFTeam_Red && !Arena_Mode())
	{
		//invert, then convert!
		float NewRes = 1.0 + ((DamageRes - 1.0) * PlayerCountResBuffScaling);
		DamageRes = NewRes;
	}
#endif
	
	damage *= DamageRes;	
}

/*
	Me, as the attacker, will deal less damage towards other targets.
*/
void StatusEffect_OnTakeDamage_DealNegative(int victim, int attacker, float &damage, int damagetype)
{
	if(!E_AL_StatusEffects[attacker])
		return;
	//Nope, damage nef doesnt work on true damage!
	if(damagetype & DMG_TRUEDAMAGE)
		return;
		
	float DamageRes = 1.0;
	
	static StatusEffect Apply_MasterStatusEffect;
	static E_StatusEffect Apply_StatusEffect;
	//No debuffs or status effects, skip.
	int length = E_AL_StatusEffects[attacker].Length;
	for(int i; i<length; i++)
	{
		E_AL_StatusEffects[attacker].GetArray(i, Apply_StatusEffect);
		AL_StatusEffects.GetArray(Apply_StatusEffect.BuffIndex, Apply_MasterStatusEffect);
		if(Apply_StatusEffect.TimeUntillOver < GetGameTime())
		{
			continue;
		}
		if(Apply_MasterStatusEffect.DamageDealMulti == -1.0)
		{
			//Skip.
			continue;
		}
		if(Apply_MasterStatusEffect.Positive)
		{
			//Positive, skip
			continue;
		}
		float DamageToNegate = Apply_MasterStatusEffect.DamageDealMulti;
		if(Apply_MasterStatusEffect.OnTakeDamage_DealFunc != INVALID_FUNCTION && Apply_MasterStatusEffect.OnTakeDamage_DealFunc)
		{
			//We have a valid function ignore the original value.
			Call_StartFunction(null, Apply_MasterStatusEffect.OnTakeDamage_DealFunc);
			Call_PushCell(attacker);
			Call_PushCell(victim);
			Call_PushArray(Apply_MasterStatusEffect, sizeof(Apply_MasterStatusEffect));
			Call_PushArray(Apply_StatusEffect, sizeof(Apply_StatusEffect));
			Call_PushCell(damagetype);
			Call_Finish(DamageToNegate);
		}
		if(!Apply_MasterStatusEffect.ShouldScaleWithPlayerCount || Apply_StatusEffect.TotalOwners[attacker])
		{
			damage *= DamageToNegate;
		}
		else
		{
			DamageRes *= DamageToNegate;
		}
	}
#if defined ZR
	if(RaidbossIgnoreBuildingsLogic(1) && GetTeam(victim) == TFTeam_Red && !Arena_Mode())
	{
		//invert, then convert!
		float NewRes = 1.0 + ((DamageRes - 1.0) * PlayerCountResBuffScaling);
		DamageRes = NewRes;
	}
#endif
	
	damage *= DamageRes;	
}

//Damage vulnerabilities, when i get HURT, this means i TAKE more damage
#if defined ZR
float StatusEffect_OnTakeDamage_TakenNegative(int victim, int attacker, int inflictor, float &basedamage, int damagetype)
#else
float StatusEffect_OnTakeDamage_TakenNegative(int victim, int attacker, float &basedamage, int damagetype)
#endif
{
	if(!E_AL_StatusEffects[victim])
		return 0.0;
	
	float ExtraDamageAdd;
	float DamageBuffExtraScaling = 1.0;

#if defined ZR
	if(attacker <= MaxClients || inflictor <= MaxClients)
	{
		//only scale if its a player, and if the attacking npc is red too
		if((GetTeam(attacker) == TFTeam_Red || GetTeam(inflictor) == TFTeam_Red) && !Arena_Mode())
			DamageBuffExtraScaling = PlayerCountBuffScaling;
	}
#endif

	static StatusEffect Apply_MasterStatusEffect;
	static E_StatusEffect Apply_StatusEffect;
	//No debuffs or status effects, skip.
	int length = E_AL_StatusEffects[victim].Length;
	for(int i; i<length; i++)
	{
		E_AL_StatusEffects[victim].GetArray(i, Apply_StatusEffect);
		AL_StatusEffects.GetArray(Apply_StatusEffect.BuffIndex, Apply_MasterStatusEffect);
		if(Apply_StatusEffect.TimeUntillOver < GetGameTime())
		{
			continue;
		}
		if(Apply_MasterStatusEffect.DamageTakenMulti == -1.0)
		{
			//Skip.
			continue;
		}
		if(Apply_MasterStatusEffect.Positive)
		{
			//positive. skip.
			continue;
		}
		static float DamageBuffScalingDo;
		DamageBuffScalingDo = DamageBuffExtraScaling;

		if(!Apply_MasterStatusEffect.ShouldScaleWithPlayerCount || Apply_StatusEffect.TotalOwners[attacker])
		{
			//It does NOT Scale, OR the user is the owner, give full buff/boosted buff
			if(DamageBuffScalingDo <= 1.0)
			{
				DamageBuffScalingDo = 1.0;
			}
		}
		bool Ignore_NormalValue = false;
		if(Apply_MasterStatusEffect.OnTakeDamage_TakenFunc != INVALID_FUNCTION && Apply_MasterStatusEffect.OnTakeDamage_TakenFunc)
		{
			float DamageAdded;
			//We have a valid function ignore the original value.
			Call_StartFunction(null, Apply_MasterStatusEffect.OnTakeDamage_TakenFunc);
			Call_PushCell(attacker);
			Call_PushCell(victim);
			Call_PushArray(Apply_MasterStatusEffect, sizeof(Apply_MasterStatusEffect));
			Call_PushArray(Apply_StatusEffect, sizeof(Apply_StatusEffect));
			Call_PushCell(damagetype);
			Call_PushCell(basedamage);
			Call_PushFloat(DamageBuffScalingDo);
			Call_Finish(DamageAdded);
			ExtraDamageAdd += DamageAdded;
			Ignore_NormalValue = true;
		}
		if(!Ignore_NormalValue)
		{
			ExtraDamageAdd += basedamage * (Apply_MasterStatusEffect.DamageTakenMulti * DamageBuffScalingDo);
		}
	}

	return ExtraDamageAdd;
}
//Damage Buffs, when i attack!
#if defined ZR
float StatusEffect_OnTakeDamage_DealPositive(int victim, int attacker, int inflictor, float &basedamage, int damagetype)
#else
float StatusEffect_OnTakeDamage_DealPositive(int victim, int attacker, float &basedamage, int damagetype)
#endif
{
	if(!E_AL_StatusEffects[attacker])
		return 0.0;

	float ExtraDamageAdd;
	float DamageBuffExtraScaling = 1.0;

#if defined ZR
	if(attacker <= MaxClients || inflictor <= MaxClients)
	{
		//only scale if its a player, and if the attacking npc is red too
		if((GetTeam(attacker) == TFTeam_Red || GetTeam(inflictor) == TFTeam_Red) && !Arena_Mode())
			DamageBuffExtraScaling = PlayerCountBuffScaling;
	}
#endif
	static StatusEffect Apply_MasterStatusEffect;
	static E_StatusEffect Apply_StatusEffect;
	//No debuffs or status effects, skip.
	int length = E_AL_StatusEffects[attacker].Length;
	for(int i; i<length; i++)
	{
		E_AL_StatusEffects[attacker].GetArray(i, Apply_StatusEffect);
		AL_StatusEffects.GetArray(Apply_StatusEffect.BuffIndex, Apply_MasterStatusEffect);
		if(Apply_StatusEffect.TimeUntillOver < GetGameTime())
		{
			continue;
		}
		if(Apply_MasterStatusEffect.DamageDealMulti == -1.0)
		{
			//Skip.
			continue;
		}
		if(!Apply_MasterStatusEffect.Positive)
		{
			//Not positive. skip.
			continue;
		}
		static float DamageBuffScalingDo;
		DamageBuffScalingDo = DamageBuffExtraScaling;
		bool Ignore_NormalValue = false;
		
		if(!Apply_MasterStatusEffect.ShouldScaleWithPlayerCount || Apply_StatusEffect.TotalOwners[attacker])
		{
			//It does NOT Scale, OR the user is the owner, give full buff/boosted buff
			if(DamageBuffScalingDo <= 1.0)
			{
				DamageBuffScalingDo = 1.0;
			}
		}
		if(Apply_MasterStatusEffect.OnTakeDamage_DealFunc != INVALID_FUNCTION && Apply_MasterStatusEffect.OnTakeDamage_DealFunc)
		{
			float DamageAdded;
			//We have a valid function ignore the original value.
			Call_StartFunction(null, Apply_MasterStatusEffect.OnTakeDamage_DealFunc);
			Call_PushCell(attacker);
			Call_PushCell(victim);
			Call_PushArray(Apply_MasterStatusEffect, sizeof(Apply_MasterStatusEffect));
			Call_PushArray(Apply_StatusEffect, sizeof(Apply_StatusEffect));
			Call_PushCell(damagetype);
			Call_PushCell(basedamage);
			Call_PushFloat(DamageBuffScalingDo);
			Call_Finish(DamageAdded);
			ExtraDamageAdd += DamageAdded;
			Ignore_NormalValue = true;
		}
		if(!Ignore_NormalValue)
		{
			ExtraDamageAdd += basedamage * (Apply_MasterStatusEffect.DamageDealMulti * DamageBuffScalingDo);
		}
	}

	return ExtraDamageAdd;
}


//strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty

void Force_ExplainBuffToClient(int client, const char[] name, bool IgnoreCooldown = false)
{
	int index;
	index = AL_StatusEffects.FindString(name, StatusEffect::BuffName);
	if(index == -1)
	{
		CPrintToChatAll("{crimson} A DEV FUCKED UP!!!!!!!!! Name %s GET AN ADMIN RIGHT NOWWWWWWWWWWWWWW!^!!!!!!!!!!!!!!!!!!one111 (more then 0)",name);
		LogError("Force_ExplainBuffToClient A DEV FUCKED UP!!!!!!!!! Name %s",name);
		return;
	}
	StatusEffect Apply_MasterStatusEffect;
	AL_StatusEffects.GetArray(index, Apply_MasterStatusEffect);
	ExplainBuffToClient(client, Apply_MasterStatusEffect, false, index, IgnoreCooldown);
}

stock bool WasAlreadyExplainedToClient(int client, const char[] name)
{
	int index;
	index = AL_StatusEffects.FindString(name, StatusEffect::BuffName);
	if(index == -1)
	{
		CPrintToChatAll("{crimson} A DEV FUCKED UP!!!!!!!!! Name %s GET AN ADMIN RIGHT NOWWWWWWWWWWWWWW!^!!!!!!!!!!!!!!!!!!one111 (more then 0)",name);
		LogError("WasAlreadyExplainedToClient A DEV FUCKED UP!!!!!!!!! Name %s",name);
		return false;
	}
	StatusEffect Apply_MasterStatusEffect;
	AL_StatusEffects.GetArray(index, Apply_MasterStatusEffect);
	if(index == -1)
	{
		index = AL_StatusEffects.FindString(Apply_MasterStatusEffect.BuffName, StatusEffect::BuffName);
		return DisplayBuffHintToClient[client][index];
	}
	return false;
}
void ExplainBuffToClient(int client, StatusEffect Apply_MasterStatusEffect, bool AppliedOntoOthers = false, int index = -1, bool IgnoreCooldown = false)
{
	//Bad client
	if(client <= 0 && client > MaxClients)
		return;
	//Debuff has no icon, so we dont care.
	if(!Apply_MasterStatusEffect.HudDisplay[0])
		return;

	if(!Apply_MasterStatusEffect.BuffName[0])
		return;
	if(index == -1)
	{
		index = AL_StatusEffects.FindString(Apply_MasterStatusEffect.BuffName, StatusEffect::BuffName);
	}
	if(DisplayBuffHintToClient[client][index])
		return;

	if(b_DisableStatusEffectHints[client])
		return;
		
	if(DisplayChatBuffCD[client] > GetGameTime() && !IgnoreCooldown)
		return;

	DisplayChatBuffCD[client] = GetGameTime() + 5.0;
	
	SetGlobalTransTarget(client);
 	char buffer[400];
	DisplayBuffHintToClient[client][index] = true;
	FormatEx(buffer, sizeof(buffer), "%s Desc", Apply_MasterStatusEffect.BuffName);
	if(!TranslationPhraseExists(buffer))
		return;
	char DisplayToChat[255];

	Format(DisplayToChat, sizeof(DisplayToChat), "%s%s - ", DisplayToChat, Apply_MasterStatusEffect.HudDisplay);
	Format(DisplayToChat, sizeof(DisplayToChat), "%s%t\n", DisplayToChat, Apply_MasterStatusEffect.BuffName);
	if(AppliedOntoOthers)
		Format(DisplayToChat, sizeof(DisplayToChat), "%s%t\n", DisplayToChat, "Applied Onto Others");
	if(!Apply_MasterStatusEffect.Positive)
		Format(DisplayToChat, sizeof(DisplayToChat), "%s%s", DisplayToChat, "{crimson}");
	else
		Format(DisplayToChat, sizeof(DisplayToChat), "%s%s", DisplayToChat, "{green}");
		
	Format(DisplayToChat, sizeof(DisplayToChat), "%s%t", DisplayToChat, buffer);
	CPrintToChat(client,"%s",DisplayToChat);
	if(Apply_MasterStatusEffect.ShouldScaleWithPlayerCount)
	{
		CPrintToChat(client,"%t","Scale With Player");
	}
}
void StatusEffects_PrefixName(int victim, int attacker, char[] NamePrefix, int CharSize)
{
	if(!E_AL_StatusEffects[victim])
		return;
	static StatusEffect Apply_MasterStatusEffect;
	static E_StatusEffect Apply_StatusEffect;
	//No debuffs or status effects, skip.
	int length = E_AL_StatusEffects[victim].Length;
	for(int i; i<length; i++)
	{
		E_AL_StatusEffects[victim].GetArray(i, Apply_StatusEffect);
		AL_StatusEffects.GetArray(Apply_StatusEffect.BuffIndex, Apply_MasterStatusEffect);
		if(Apply_StatusEffect.TimeUntillOver < GetGameTime())
		{
			continue;
		}
		
		if(attacker > 0 && attacker <= MaxClients)
		{
			//translate to players.
			if(Apply_MasterStatusEffect.PrefixEnemyName[0])
				Format(NamePrefix, CharSize, "%T %s", Apply_MasterStatusEffect.PrefixEnemyName, attacker, NamePrefix);
		}
		else
		{
			if(Apply_MasterStatusEffect.PrefixEnemyName[0])
				Format(NamePrefix, CharSize, "%s %s", Apply_MasterStatusEffect.PrefixEnemyName, NamePrefix);
		}
	}

}
void StatusEffects_HudHurt(int victim, int attacker, char[] Debuff_Adder_left, char[] Debuff_Adder_right, int SizeOfChar, int DisplayWeapon = -1)
{
	if(DisplayWeapon > 0)
	{
		//already checking weapon, so dont repeat!
		StatusEffects_HudHurt(DisplayWeapon, attacker, Debuff_Adder_left, Debuff_Adder_right, SizeOfChar, -1);
	}
	if(!E_AL_StatusEffects[victim])
		return;

	static StatusEffect Apply_MasterStatusEffect;
	static E_StatusEffect Apply_StatusEffect;
	//No debuffs or status effects, skip.
	int length = E_AL_StatusEffects[victim].Length;
	for(int i; i<length; i++)
	{
		if(length != E_AL_StatusEffects[victim].Length)
		{
			// Something was changed
			i -= (length - E_AL_StatusEffects[victim].Length);
			length = E_AL_StatusEffects[victim].Length;
			if(i < 0)
			{
				i = -1;
				continue;
			}
		}

		E_AL_StatusEffects[victim].GetArray(i, Apply_StatusEffect);
		AL_StatusEffects.GetArray(Apply_StatusEffect.BuffIndex, Apply_MasterStatusEffect);
		//left are debuffs
		//Right are buffs
		if(Apply_StatusEffect.TimeUntillOver < GetGameTime())
		{
			continue;
		}
		/*
			We want to give attackspeed buffs here
			Reason being: Its a timer basically.
		*/

		//We only give this to the client, as itll loop through all their weapaons.
		//0 means npcs
		if(DisplayWeapon >= 0 && Apply_MasterStatusEffect.AttackspeedBuff > 0.0)
		{
			if(Status_Effects_AttackspeedBuffChange(victim, Apply_MasterStatusEffect, Apply_StatusEffect))
			{
				i = 0;
				//reloop
				length = E_AL_StatusEffects[victim].Length;
				continue;
			}
		}
		if(!Apply_MasterStatusEffect.HudDisplay[0])
			continue;

		//only show to players.
		int ShowToClient = 0;
		if(victim > 0 && victim <= MaxClients)
			ShowToClient = victim;

		int owner = GetEntPropEnt(victim, Prop_Data, "m_hOwnerEntity");
		if(!b_ThisWasAnNpc[victim] && owner > 0 && owner <= MaxClients) //Dont display to owner if the victimn was an npc
			ShowToClient = owner;


		if(ShowToClient > 0 && ShowToClient <= MaxClients)
		{
			ExplainBuffToClient(ShowToClient, Apply_MasterStatusEffect);
		}

			
		if(Apply_MasterStatusEffect.HudDisplay_Func != INVALID_FUNCTION && Apply_MasterStatusEffect.HudDisplay_Func)
		{
			char HudDisplayCustom[16];
			//We have a valid function ignore the original value.
			Call_StartFunction(null, Apply_MasterStatusEffect.HudDisplay_Func);
			Call_PushCell(attacker);
			Call_PushCell(victim);
			Call_PushArray(Apply_MasterStatusEffect, sizeof(Apply_MasterStatusEffect));
			Call_PushArray(Apply_StatusEffect, sizeof(Apply_StatusEffect));
			Call_PushCell(sizeof(HudDisplayCustom));
			Call_PushStringEx(HudDisplayCustom, sizeof(HudDisplayCustom), SM_PARAM_STRING_COPY, SM_PARAM_COPYBACK);
			Call_Finish();

			if(!Apply_MasterStatusEffect.Positive)
			{
				//is owner to see debuff
				if((attacker > 0 && Apply_StatusEffect.TotalOwners[attacker]) || victim == attacker || GetTeam(victim) == TFTeam_Red || victim <= MaxClients)
					Format(Debuff_Adder_left, SizeOfChar, "%s%s", HudDisplayCustom, Debuff_Adder_left);
			}
			else
			{
				Format(Debuff_Adder_right, SizeOfChar, "%s%s", HudDisplayCustom, Debuff_Adder_right);
			}
		}
		else
		{
			if(!Apply_MasterStatusEffect.Positive)
			{
				if((attacker > 0 && Apply_StatusEffect.TotalOwners[attacker]) || victim == attacker || GetTeam(victim) == TFTeam_Red || victim <= MaxClients)
					Format(Debuff_Adder_left, SizeOfChar, "%s%s", Apply_MasterStatusEffect.HudDisplay, Debuff_Adder_left);
			}
			else
			{
				Format(Debuff_Adder_right, SizeOfChar, "%s%s", Apply_MasterStatusEffect.HudDisplay, Debuff_Adder_right);
			}
		}
	}
}

bool Status_Effects_AttackspeedBuffChange(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, bool HasBuff = true)
{
	bool returnDo = false;
	float BuffAmount = 1.0;
	//LinkedStatusEffect
	int FlagAttackspeedLogicInternal = Apply_MasterStatusEffect.FlagAttackspeedLogic;

	if(Apply_MasterStatusEffect.Positive)
	{	
		if(!Apply_MasterStatusEffect.ShouldScaleWithPlayerCount || Apply_StatusEffect.TotalOwners[victim])
		{
			BuffAmount = Apply_MasterStatusEffect.AttackspeedBuff;
			//We are the owner, get full buff instead.
		}
		else
		{
			bool ScaleWithCount = false;
#if defined ZR
			BarrackBody npc = view_as<BarrackBody>(victim);
			if(victim <= MaxClients || Citizen_IsIt(victim) || npc.OwnerUserId)
			{
				if(GetTeam(victim) == TFTeam_Red)
					ScaleWithCount = true;
			}
			if(Arena_Mode())
				ScaleWithCount = false;
			if(ScaleWithCount)
			{
				BuffAmount = MaxNumBuffValue(Apply_MasterStatusEffect.AttackspeedBuff, 1.0, PlayerCountBuffAttackspeedScaling);
			}
			else
#endif
				BuffAmount = Apply_MasterStatusEffect.AttackspeedBuff;
		}
	}
	else
	{
		//For now, attackspeed debuffs dont do anythingfor scaling.
		//usually above 1.0 tho
		BuffAmount = Apply_MasterStatusEffect.AttackspeedBuff;
	}
	
	
	Status_Effects_GrantAttackspeedBonus(victim, HasBuff, BuffAmount, Apply_MasterStatusEffect.LinkedStatusEffect, Apply_MasterStatusEffect.LinkedStatusEffectNPC, FlagAttackspeedLogicInternal);
	return returnDo;
}

bool Status_Effects_GrantAttackspeedBonus(int entity, bool HasBuff, float BuffAmount, int BuffCheckerID, int BuffCheckerIDNPC, int FlagAttackspeedLogicInternal)
{
	//They still have the test buff
	if(IsValidClient(entity))
		Status_effects_DoAttackspeedLogic(entity, 1, HasBuff, BuffAmount, BuffCheckerID, BuffCheckerIDNPC, FlagAttackspeedLogicInternal);
	else 
		Status_effects_DoAttackspeedLogic(entity, 2, HasBuff, BuffAmount, BuffCheckerID, BuffCheckerIDNPC, FlagAttackspeedLogicInternal);

	return true;
}

/*

#define BUFF_ATTACKSPEED_BUFF_DISABLE (1 << 1)
#define BUFF_PROJECTILE_SPEED (1 << 2)
#define BUFF_PROJECTILE_RANGE (1 << 3)

*/

static float BuffToASPD(float buff)
{
	if(buff >= 1.0)	// Slower
		return 1.0 - buff;
	
	return (1.0 / buff) - 1.0;
}

static float ASPDToBuff(float aspd)
{
	if(aspd <= 0.0)	// Slower
		return 1.0 - aspd;

	return (1.0 / (aspd + 1.0));
}

static void Status_effects_DoAttackspeedLogic(int entity, int type, bool GrantBuff, float BuffOriginal, int BuffCheckerID, int BuffCheckerIDNPC, int FlagAttackspeedLogicInternal)
{
	if(type == 1)
	{
		float ASPDOriginal = BuffToASPD(BuffOriginal);

		int i, weapon;
		while(TF2_GetItem(entity, weapon, i))
		{
			//They dont even have the buff.
			if(!HasSpecificBuff(weapon, "", BuffCheckerID))
			{
				//We want to give the buff
				if(GrantBuff)
				{
					//No extra logic needed
					ApplyStatusEffect(entity, weapon, "", 9999999.9, BuffCheckerID);
					StatusEffects_SetCustomValue(weapon, BuffOriginal, BuffCheckerID);
					//inf
					if(!(FlagAttackspeedLogicInternal & BUFF_ATTACKSPEED_BUFF_DISABLE))
					{
						float currentASPD = Attributes_Get(weapon, Attrib_ASPD_StatusCalc, 0.0);
						float newAPSD = currentASPD + ASPDOriginal;
						Attributes_Set(weapon, Attrib_ASPD_StatusCalc, newAPSD);

						float currentBuff = ASPDToBuff(currentASPD);
						float newBuff = ASPDToBuff(newAPSD);

						float changedBuff = newBuff / currentBuff;

						if(Attributes_Has(weapon, 6))
							Attributes_SetMulti(weapon, 6, changedBuff);	// Fire Rate
						
						if(Attributes_Has(weapon, 97))
							Attributes_SetMulti(weapon, 97, changedBuff);	// Reload Time

						if(Attributes_Has(weapon, 733))
							Attributes_SetMulti(weapon, 733, changedBuff);	// mana cost
						
						if(Attributes_Has(weapon, 8))
							Attributes_SetMulti(weapon, 8, 1.0 / changedBuff);	// Heal Rate
					}
					if((FlagAttackspeedLogicInternal & BUFF_PROJECTILE_SPEED))
					{
						if(Attributes_Has(weapon, 103))
							Attributes_SetMulti(weapon, 103, BuffOriginal);	// Projectile Speed
					}
					if((FlagAttackspeedLogicInternal & BUFF_PROJECTILE_RANGE))
					{
						if(Attributes_Has(weapon, 101))
							Attributes_SetMulti(weapon, 101, 1.0 / BuffOriginal);	// Projectile Range
					}
				}
			}
			else
			{
				float BuffRevert = Status_Effects_GetCustomValue(weapon, BuffCheckerID);
				//Is the buff still the same as before?
				//if it changed, we need to update it.

				//dont be null either.
				if((BuffRevert != BuffOriginal || !GrantBuff) && BuffRevert != 0.0)
				{
					//Just remove the buff it had.
					if(!(FlagAttackspeedLogicInternal & BUFF_ATTACKSPEED_BUFF_DISABLE))
					{
						float ASPDRevert = BuffToASPD(BuffRevert);

						float currentASPD = Attributes_Get(weapon, Attrib_ASPD_StatusCalc, 0.0);
						float newAPSD = currentASPD - ASPDRevert;
						Attributes_Set(weapon, Attrib_ASPD_StatusCalc, newAPSD);

						float currentBuff = ASPDToBuff(currentASPD);
						float newBuff = ASPDToBuff(newAPSD);

						float changedBuff = newBuff / currentBuff;

						if(Attributes_Has(weapon, 6))
							Attributes_SetMulti(weapon, 6, changedBuff);	// Fire Rate
						
						if(Attributes_Has(weapon, 97))
							Attributes_SetMulti(weapon, 97, changedBuff);	// Reload Time
							
						if(Attributes_Has(weapon, 733))
							Attributes_SetMulti(weapon, 733, changedBuff);	// mana cost

						if(Attributes_Has(weapon, 8))
							Attributes_SetMulti(weapon, 8, 1.0 / changedBuff);	// Heal Rate
					}
					if((FlagAttackspeedLogicInternal & BUFF_PROJECTILE_SPEED))
					{
						if(Attributes_Has(weapon, 103))
							Attributes_SetMulti(weapon, 103, 1.0 / (BuffRevert));	// Projectile Speed
					}
					if((FlagAttackspeedLogicInternal & BUFF_PROJECTILE_RANGE))
					{
						if(Attributes_Has(weapon, 101))
							Attributes_SetMulti(weapon, 101, BuffOriginal);	// Projectile Range
					}
				
					RemoveSpecificBuff(weapon, "", BuffCheckerID, false);
				}
				if(GrantBuff && BuffRevert != BuffOriginal)
				{
					//No extra logic needed
					ApplyStatusEffect(entity, weapon, "", 9999999.9, BuffCheckerID);
					StatusEffects_SetCustomValue(weapon, BuffOriginal, BuffCheckerID);
					//inf
					if(!(FlagAttackspeedLogicInternal & BUFF_ATTACKSPEED_BUFF_DISABLE))
					{
						float currentASPD = Attributes_Get(weapon, Attrib_ASPD_StatusCalc, 0.0);
						float newAPSD = currentASPD + ASPDOriginal;
						Attributes_Set(weapon, Attrib_ASPD_StatusCalc, newAPSD);

						float currentBuff = ASPDToBuff(currentASPD);
						float newBuff = ASPDToBuff(newAPSD);

						float changedBuff = newBuff / currentBuff;

						if(Attributes_Has(weapon, 6))
							Attributes_SetMulti(weapon, 6, changedBuff);	// Fire Rate
						
						if(Attributes_Has(weapon, 97))
							Attributes_SetMulti(weapon, 97, changedBuff);	// Reload Time

						if(Attributes_Has(weapon, 733))
							Attributes_SetMulti(weapon, 733, changedBuff);	// mana cost

						if(Attributes_Has(weapon, 8))
							Attributes_SetMulti(weapon, 8, 1.0 / changedBuff);	// Heal Rate
					}
					if((FlagAttackspeedLogicInternal & BUFF_PROJECTILE_SPEED))
					{
						if(Attributes_Has(weapon, 103))
							Attributes_SetMulti(weapon, 103, BuffOriginal);	// Projectile Speed
					}
					if((FlagAttackspeedLogicInternal & BUFF_PROJECTILE_RANGE))
					{
						if(Attributes_Has(weapon, 101))
							Attributes_SetMulti(weapon, 101, 1.0 / BuffOriginal);	// Projectile Range
					}
				}
			}
		}
	}
	else if(type == 3)
	{
		int i, weapon;
		while(TF2_GetItem(entity, weapon, i))
		{
			//They dont even have the buff.
			if(!HasSpecificBuff(weapon, "", BuffCheckerID))
			{
				//We want to give the buff
				if(GrantBuff)
				{
					//No extra logic needed
					ApplyStatusEffect(entity, weapon, "", 9999999.9, BuffCheckerID);
					StatusEffects_SetCustomValue(weapon, BuffOriginal, BuffCheckerID);
					//inf
					if(!(FlagAttackspeedLogicInternal & BUFF_ATTACKSPEED_BUFF_DISABLE))
					{
						if(Attributes_Has(weapon, 6))
							Attributes_SetMulti(weapon, 6, BuffOriginal);	// Fire Rate
						
						if(Attributes_Has(weapon, 97))
							Attributes_SetMulti(weapon, 97, BuffOriginal);	// Reload Time

						if(Attributes_Has(weapon, 733))
							Attributes_SetMulti(weapon, 733, BuffOriginal);	// mana cost
						
						if(Attributes_Has(weapon, 8))
							Attributes_SetMulti(weapon, 8, 1.0 / BuffOriginal);	// Heal Rate
					}
					if((FlagAttackspeedLogicInternal & BUFF_PROJECTILE_SPEED))
					{
						if(Attributes_Has(weapon, 103))
							Attributes_SetMulti(weapon, 103, BuffOriginal);	// Projectile Speed
					}
					if((FlagAttackspeedLogicInternal & BUFF_PROJECTILE_RANGE))
					{
						if(Attributes_Has(weapon, 101))
							Attributes_SetMulti(weapon, 101, 1.0 / BuffOriginal);	// Projectile Range
					}
				}
			}
			else
			{
				float BuffRevert = Status_Effects_GetCustomValue(weapon, BuffCheckerID);
				//Is the buff still the same as before?
				//if it changed, we need to update it.

				//dont be null either.
				if((BuffRevert != BuffOriginal || !GrantBuff) && BuffRevert != 0.0)
				{
					//Just remove the buff it had.
					if(!(FlagAttackspeedLogicInternal & BUFF_ATTACKSPEED_BUFF_DISABLE))
					{
						if(Attributes_Has(weapon, 6))
							Attributes_SetMulti(weapon, 6, 1.0 / (BuffRevert));	// Fire Rate
						
						if(Attributes_Has(weapon, 97))
							Attributes_SetMulti(weapon, 97, 1.0 / (BuffRevert));	// Reload Time
							
						if(Attributes_Has(weapon, 733))
							Attributes_SetMulti(weapon, 733, 1.0 / (BuffRevert));	// mana cost

						if(Attributes_Has(weapon, 8))
							Attributes_SetMulti(weapon, 8, BuffRevert);	// Heal Rate
					}
					if((FlagAttackspeedLogicInternal & BUFF_PROJECTILE_SPEED))
					{
						if(Attributes_Has(weapon, 103))
							Attributes_SetMulti(weapon, 103, 1.0 / (BuffRevert));	// Projectile Speed
					}
					if((FlagAttackspeedLogicInternal & BUFF_PROJECTILE_RANGE))
					{
						if(Attributes_Has(weapon, 101))
							Attributes_SetMulti(weapon, 101, BuffOriginal);	// Projectile Range
					}
				
					RemoveSpecificBuff(weapon, "", BuffCheckerID, false);
				}
				if(GrantBuff && BuffRevert != BuffOriginal)
				{
					//No extra logic needed
					ApplyStatusEffect(entity, weapon, "", 9999999.9, BuffCheckerID);
					StatusEffects_SetCustomValue(weapon, BuffOriginal, BuffCheckerID);
					//inf
					if(!(FlagAttackspeedLogicInternal & BUFF_ATTACKSPEED_BUFF_DISABLE))
					{
						if(Attributes_Has(weapon, 6))
							Attributes_SetMulti(weapon, 6, BuffOriginal);	// Fire Rate
						
						if(Attributes_Has(weapon, 97))
							Attributes_SetMulti(weapon, 97, BuffOriginal);	// Reload Time

						if(Attributes_Has(weapon, 733))
							Attributes_SetMulti(weapon, 733, BuffOriginal);	// mana cost

						if(Attributes_Has(weapon, 8))
							Attributes_SetMulti(weapon, 8, 1.0 / BuffOriginal);	// Heal Rate
					}
					if((FlagAttackspeedLogicInternal & BUFF_PROJECTILE_SPEED))
					{
						if(Attributes_Has(weapon, 103))
							Attributes_SetMulti(weapon, 103, BuffOriginal);	// Projectile Speed
					}
					if((FlagAttackspeedLogicInternal & BUFF_PROJECTILE_RANGE))
					{
						if(Attributes_Has(weapon, 101))
							Attributes_SetMulti(weapon, 101, 1.0 / BuffOriginal);	// Projectile Range
					}
				}
			}
		}
	}
	else if(type == 2)
	{
		//They dont even have the buff.
		if(!HasSpecificBuff(entity, "", BuffCheckerIDNPC))
		{	
			//We want to give the buff
			if(GrantBuff)
			{
				//No extra logic needed
				ApplyStatusEffect(entity, entity, "", 9999999.9, BuffCheckerIDNPC);
				StatusEffects_SetCustomValue(entity, BuffOriginal, BuffCheckerIDNPC);
				
				if(!(FlagAttackspeedLogicInternal & BUFF_ATTACKSPEED_BUFF_DISABLE))
				{
#if defined ZR
					//They have never received a buff yet.
					if(Citizen_IsIt(entity) || view_as<BarrackBody>(entity).OwnerUserId)
					{
						view_as<Citizen>(entity).m_fGunFirerate *= BuffOriginal;
						view_as<Citizen>(entity).m_fGunReload *= BuffOriginal;
						view_as<BarrackBody>(entity).BonusFireRate *= BuffOriginal;
					}
					else
#endif
					{
						f_AttackSpeedNpcIncrease[entity] *= BuffOriginal;
					}
				}
				ApplyStatusEffect(entity, entity, "", 9999999.9, BuffCheckerIDNPC);
				StatusEffects_SetCustomValue(entity, BuffOriginal, BuffCheckerIDNPC);
			}
		}
		else
		{
			float BuffRevert = Status_Effects_GetCustomValue(entity, BuffCheckerIDNPC);
			//Is the buff still the same as before?
			//if it changed, we need to update it.
			if((BuffRevert != BuffOriginal || !GrantBuff) && BuffRevert != 0.0)
			{
				if(!(FlagAttackspeedLogicInternal & BUFF_ATTACKSPEED_BUFF_DISABLE))
				{
#if defined ZR				
					//They have never received a buff yet.
					if(Citizen_IsIt(entity) || view_as<BarrackBody>(entity).OwnerUserId)
					{
						view_as<Citizen>(entity).m_fGunFirerate *= 1.0 / (BuffRevert);
						view_as<Citizen>(entity).m_fGunReload *= 1.0 / (BuffRevert);
						view_as<BarrackBody>(entity).BonusFireRate *= 1.0 / (BuffRevert);
					}
					else
#endif
					{
						f_AttackSpeedNpcIncrease[entity] *= 1.0 / (BuffRevert);
					}
				}
				RemoveSpecificBuff(entity, "", BuffCheckerIDNPC, false);
			}
			if(GrantBuff && BuffRevert != BuffOriginal)
			{
				//No extra logic needed
				ApplyStatusEffect(entity, entity, "", 9999999.9, BuffCheckerIDNPC);
				StatusEffects_SetCustomValue(entity, BuffOriginal, BuffCheckerIDNPC);
				
				if(!(FlagAttackspeedLogicInternal & BUFF_ATTACKSPEED_BUFF_DISABLE))
				{
#if defined ZR
					//They have never received a buff yet.
					if(Citizen_IsIt(entity) || view_as<BarrackBody>(entity).OwnerUserId)
					{
						view_as<Citizen>(entity).m_fGunFirerate *= BuffOriginal;
						view_as<Citizen>(entity).m_fGunReload *= BuffOriginal;
						view_as<BarrackBody>(entity).BonusFireRate *= BuffOriginal;
					}
					else
#endif
					{
						f_AttackSpeedNpcIncrease[entity] *= BuffOriginal;
					}
				}
			}
		}
	}
}

void StatusEffects_HudAbove(int victim, char[] HudAbove, int SizeOfChar)
{
	if(!E_AL_StatusEffects[victim])
		return;
		
	static StatusEffect Apply_MasterStatusEffect;
	static E_StatusEffect Apply_StatusEffect;
	//No debuffs or status effects, skip.
	int length = E_AL_StatusEffects[victim].Length;
	for(int i; i<length; i++)
	{
		E_AL_StatusEffects[victim].GetArray(i, Apply_StatusEffect);
		AL_StatusEffects.GetArray(Apply_StatusEffect.BuffIndex, Apply_MasterStatusEffect);
		if(Apply_StatusEffect.TimeUntillOver < GetGameTime())
		{
			continue;
		}
		if(!Apply_MasterStatusEffect.AboveEnemyDisplay[0])
			continue;

		Format(HudAbove, SizeOfChar, "%s%s", Apply_MasterStatusEffect.AboveEnemyDisplay, HudAbove);
	}
	
}

void StatusEffect_ApplySpeedPlayer(int victim)
{
	float Speed = 1.0;
	StatusEffect_SpeedModifierPlayer(victim, Speed);
//	Store_ApplyAttribs(victim);
	Attributes_SetMulti(victim, 442, Speed);
	Speed = 1.0;
	StatusEffect_JumpModifierPlayer(victim, Speed);
	Attributes_SetMulti(victim, 326, Speed);
}
void StatusEffect_SpeedModifierPlayer(int victim, float &SpeedModifPercentage)
{
	if(!E_AL_StatusEffects[victim])
		return;

	//No change
	static StatusEffect Apply_MasterStatusEffect;
	static E_StatusEffect Apply_StatusEffect;

	int length = E_AL_StatusEffects[victim].Length;
	for(int i; i<length; i++)
	{
		E_AL_StatusEffects[victim].GetArray(i, Apply_StatusEffect);
		AL_StatusEffects.GetArray(Apply_StatusEffect.BuffIndex, Apply_MasterStatusEffect);
		if(Apply_StatusEffect.TimeUntillOver < GetGameTime())
		{
			continue;
		}
		if(Apply_MasterStatusEffect.MovementspeedModifPlayer == -1.0 || Apply_MasterStatusEffect.MovementspeedModifPlayer == 0.0)
		{
			//Skip.
			continue;
		}
		float SpeedModif = Apply_MasterStatusEffect.MovementspeedModifPlayer;
		if(Apply_MasterStatusEffect.Status_SpeedFunc != INVALID_FUNCTION && Apply_MasterStatusEffect.Status_SpeedFunc)
		{
			//We have a valid function ignore the original value.
			Call_StartFunction(null, Apply_MasterStatusEffect.Status_SpeedFunc);
			Call_PushCell(victim);
			Call_PushArray(Apply_MasterStatusEffect, sizeof(Apply_MasterStatusEffect));
			Call_PushArray(Apply_StatusEffect, sizeof(Apply_StatusEffect));
			Call_Finish(SpeedModif);
		}
		if(Apply_MasterStatusEffect.Positive)
		{
			//If its a positive buff, do No penalty
			SpeedModifPercentage *= SpeedModif;
		}
		else
		{
			if(!HasSpecificBuff(victim, "Fluid Movement"))
			{
				SpeedModifPercentage *= SpeedModif;
			}
		}
	}
	//No magical backwards shit
	if(SpeedModifPercentage <= 0.0)
	{
		SpeedModifPercentage = 0.0;
	}
	
}
void StatusEffect_JumpModifierPlayer(int victim, float &SpeedModifPercentage)
{
	if(!E_AL_StatusEffects[victim])
		return;

	//No change
	static StatusEffect Apply_MasterStatusEffect;
	static E_StatusEffect Apply_StatusEffect;

	int length = E_AL_StatusEffects[victim].Length;
	for(int i; i<length; i++)
	{
		E_AL_StatusEffects[victim].GetArray(i, Apply_StatusEffect);
		AL_StatusEffects.GetArray(Apply_StatusEffect.BuffIndex, Apply_MasterStatusEffect);
		if(Apply_StatusEffect.TimeUntillOver < GetGameTime())
		{
			continue;
		}
		if(Apply_MasterStatusEffect.JumpBoostModifPlayer == -1.0|| Apply_MasterStatusEffect.JumpBoostModifPlayer == 0.0)
		{
			//Skip.
			continue;
		}
		float SpeedModif = Apply_MasterStatusEffect.JumpBoostModifPlayer;
		if(Apply_MasterStatusEffect.Positive)
		{
			//If its a positive buff, do No penalty
			SpeedModifPercentage *= SpeedModif;
		}
		else
		{
			if(!HasSpecificBuff(victim, "Fluid Movement"))
			{
				SpeedModifPercentage *= SpeedModif;
			}
		}
	}
	//No magical backwards shit
	if(SpeedModifPercentage <= 0.0)
	{
		SpeedModifPercentage = 0.0;
	}
	
}
//Speed Buff modif!
void StatusEffect_SpeedModifier(int victim, float &SpeedModifPercentage)
{
	if(!E_AL_StatusEffects[victim])
		return;

	//No change
	static StatusEffect Apply_MasterStatusEffect;
	static E_StatusEffect Apply_StatusEffect;

	static float TotalSlowdown;
	TotalSlowdown = SpeedModifPercentage;

	static float Effectiveness;
	Effectiveness = 1.0;

	if(b_thisNpcIsARaid[victim]) 		//Only 25% as effective
		Effectiveness = 0.25;
	else if(b_thisNpcIsABoss[victim]) 	//only 40% as effective
		Effectiveness = 0.4;

	bool SpeedWasNerfed = false;
	int length = E_AL_StatusEffects[victim].Length;
	for(int i; i<length; i++)
	{
		E_AL_StatusEffects[victim].GetArray(i, Apply_StatusEffect);
		AL_StatusEffects.GetArray(Apply_StatusEffect.BuffIndex, Apply_MasterStatusEffect);
		if(Apply_StatusEffect.TimeUntillOver < GetGameTime())
		{
			continue;
		}
		if(Apply_MasterStatusEffect.MovementspeedModif == -1.0)
		{
			//Skip.
			continue;
		}
		float SpeedModif = Apply_MasterStatusEffect.MovementspeedModif;
		if(Apply_MasterStatusEffect.Status_SpeedFunc != INVALID_FUNCTION && Apply_MasterStatusEffect.Status_SpeedFunc)
		{
			//We have a valid function ignore the original value.
			Call_StartFunction(null, Apply_MasterStatusEffect.Status_SpeedFunc);
			Call_PushCell(victim);
			Call_PushArray(Apply_MasterStatusEffect, sizeof(Apply_MasterStatusEffect));
			Call_PushArray(Apply_StatusEffect, sizeof(Apply_StatusEffect));
			Call_Finish(SpeedModif);
		}
		if(Apply_MasterStatusEffect.Positive)
		{
			//If its a positive buff, do No penalty
			SpeedModifPercentage *= SpeedModif;
		}
		else
		{
			if(!HasSpecificBuff(victim, "Fluid Movement"))
			{
				float finalEffectiveness = Apply_MasterStatusEffect.FullEffectivenessOnBosses ? 1.0 : Effectiveness;
				
				SpeedWasNerfed = true;
				TotalSlowdown *= ((-(SpeedModif * finalEffectiveness) + 1.0));
			}
		}
	}
	//speed debuffs will now behave the excat same as damage buffs
	if(SpeedWasNerfed)
		SpeedModifPercentage *= (TotalSlowdown);

	//No magical backwards shit
	if(SpeedModifPercentage <= 0.0)
	{
		SpeedModifPercentage = 0.0;
	}
	
}

int LowTeslarIndex;
int HighTeslarIndex;
void StatusEffects_TeslarStick()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Teslar Shock");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⌁");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.2;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 0.25;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 1; //0 means ignored
	data.SlotPriority				= 1; //if its higher, then the lower version is entirely ignored.
	LowTeslarIndex = StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Teslar Electricution");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⏧");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	data.DamageTakenMulti 			= 0.25;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 0.35;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 1;
	data.SlotPriority				= 2;
	HighTeslarIndex = StatusEffect_AddGlobal(data);


	strcopy(data.BuffName, sizeof(data.BuffName), "Specter's Aura");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "₪");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 0.6;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Electric Impairability");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "ꝿ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 0.8;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	
	strcopy(data.BuffName, sizeof(data.BuffName), "Backstab SpeedBonus");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//Make sure it isnt ignored, set it to 0.0, on need for extra func checks either.
	data.MovementspeedModif			= 1.2;
	data.MovementspeedModifPlayer	= 1.2;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
}

stock bool NpcStats_IsEnemyTeslar(int victim, bool High)
{
	if(!E_AL_StatusEffects[victim])
		return false;

	int IndexCheck = LowTeslarIndex;
	if(High)
		IndexCheck = HighTeslarIndex;

	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(IndexCheck, E_StatusEffect::BuffIndex);
	if(ArrayPosition != -1)
	{
		E_StatusEffect Apply_StatusEffect;
		E_AL_StatusEffects[victim].GetArray(ArrayPosition, Apply_StatusEffect);
		if(Apply_StatusEffect.TimeUntillOver >= GetGameTime())
			return true;
	}
	

	return false;
}

void StatusEffects_Ludo()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Ludo-Maniancy");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "L");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.10;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 0.2;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Spade Ludo-Maniancy");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "Ḻ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	data.DamageTakenMulti 			= 0.12;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 0.22;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);
}

int Cryo1Index;
int Cryo2Index;
int Cryo3Index;
int Cryo4Index;
void StatusEffects_Cryo()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Freeze");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "❉");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.1;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 0.1;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 2; //0 means ignored
	data.SlotPriority				= 1; //if its higher, then the lower version is entirely ignored.
	Cryo1Index = StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Cryo");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "❆");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	data.DamageTakenMulti 			= 0.15;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 0.15;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 2;
	data.SlotPriority				= 2;
	Cryo2Index = StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Near Zero");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "❈");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	data.DamageTakenMulti 			= 0.20;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 0.20;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 2;
	data.SlotPriority				= 3;
	Cryo3Index = StatusEffect_AddGlobal(data);

	//elemental, shouldnt show here.
	strcopy(data.BuffName, sizeof(data.BuffName), "Frozen");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "ẝ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	data.DamageTakenMulti 			= 0.20;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 0.20;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	data.ElementalLogic				= true;
	Cryo4Index = StatusEffect_AddGlobal(data);
}

stock bool NpcStats_IsEnemyFrozen(int victim, int TierDo)
{
	if(!E_AL_StatusEffects[victim])
		return false;

	int IndexCheck = Cryo1Index;
	
	switch(TierDo)
	{
		case 1:
			IndexCheck = Cryo1Index;
		case 2:
			IndexCheck = Cryo2Index;
		case 3:
			IndexCheck = Cryo3Index;
		case 4:
			IndexCheck = Cryo4Index;
	}

	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(IndexCheck, E_StatusEffect::BuffIndex);
	if(ArrayPosition != -1)
	{
		E_StatusEffect Apply_StatusEffect;
		E_AL_StatusEffects[victim].GetArray(ArrayPosition, Apply_StatusEffect);
		if(Apply_StatusEffect.TimeUntillOver >= GetGameTime())
			return true;
	}
	

	return false;
}

int ShrinkingStatusEffectIndex;
void StatusEffects_PotionWand()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Weakening Compound");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "▼");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "\\/");
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.35;
	data.DamageDealMulti			= 0.75;
	data.MovementspeedModif			= 0.35;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.OnBuffStarted				= WeakeningCompoundStart;
	data.OnBuffEndOrDeleted			= WeakeningCompoundEnd;
	ShrinkingStatusEffectIndex = StatusEffect_AddGlobal(data);

	data.OnBuffStarted				= INVALID_FUNCTION;
	data.OnBuffEndOrDeleted			= INVALID_FUNCTION;
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Golden Curse");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⯏");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.2;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
}

stock bool NpcStats_IsEnemyShank(int victim)
{
	return CheckBuffIndex(victim, ShrinkingStatusEffectIndex);
}

void StatusEffects_Enfeeble()
{
	//dont display as its a direct cause of elemental
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Enfeeble");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "ệ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= 0.0;
	//Make sure it isnt ignored, set it to 0.0, on need for extra func checks either.
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.ElementalLogic				= true;
	data.OnTakeDamage_DealFunc 		= Enfeeble_Internal_DamageDealFunc;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Paralysis");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⚡︎");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	data.DamageTakenMulti			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 0.5;	// -50% speed
	data.AttackspeedBuff			= 1.5;	// -50% attack speed
	data.Positive					= false;
	data.ShouldScaleWithPlayerCount	= true;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	data.ElementalLogic				= true;
	data.OnTakeDamage_DealFunc		= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);
}

float Enfeeble_Internal_DamageDealFunc(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype)
{
	// Enfeeble fades out with time
	float resist = (Apply_StatusEffect.TimeUntillOver - GetGameTime()) / 30.0;
	if(resist < 0.75)
		resist = 0.75;
	
	return resist;
}

void StatusEffects_BuildingAntiRaid()
{
	//dont display as its a direct cause of elemental
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Almina's Anti Raid");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "R");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.1;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
}
void StatusEffects_WidowsWine()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Teslar Mule");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "४");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.30;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 0.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.Status_SpeedFunc			= WidowsWine_SlowdownFunc;
	StatusEffect_AddGlobal(data);
}
float WidowsWine_SlowdownFunc(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	float slowdown_amount = Apply_StatusEffect.TimeUntillOver - GetGameTime();
	float max_amount = FL_WIDOWS_WINE_DURATION;
	slowdown_amount = slowdown_amount / max_amount;

	if(slowdown_amount > 0.8)
	{
		slowdown_amount = 0.8;
	}
	else if(slowdown_amount < 0.0)
	{
		slowdown_amount = 0.0;
	}
	
	return slowdown_amount;
}

void StatusEffects_CrippleDebuff()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Cripple");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⯯");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.3;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
}

#if defined ZR
void StatusEffects_MagnesisStrangle()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Stranglation I");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "☼");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= MagnesisDamageBuff(0);
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 3; //0 means ignored
	data.SlotPriority				= 1; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Stranglation II");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "☼");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= MagnesisDamageBuff(1);
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 3; //0 means ignored
	data.SlotPriority				= 2; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	strcopy(data.BuffName, sizeof(data.BuffName), "Stranglation III");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "☼");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= MagnesisDamageBuff(2);
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 3; //0 means ignored
	data.SlotPriority				= 3; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	
	strcopy(data.BuffName, sizeof(data.BuffName), "Raid Strangle Protection");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
}
#endif
void StatusEffects_Freeplay1()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Cheesy Presence");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "c");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.85;
	data.DamageDealMulti			= 0.15;
	data.MovementspeedModif			= 1.25;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	
	data.AttackspeedBuff			= (1.0 / 1.15);
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Freeplay Eloquence I");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "Σ1");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= 0.1;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 7; //0 means ignored
	data.SlotPriority				= 1; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Freeplay Eloquence II");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "Σ2");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= 0.2;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 7; //0 means ignored
	data.SlotPriority				= 2; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Freeplay Eloquence III");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "Σ3");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= 0.3;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 7; //0 means ignored
	data.SlotPriority				= 3; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
}

void StatusEffects_Freeplay2()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Freeplay Rampart I");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "Ξ1");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.9;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 8; //0 means ignored
	data.SlotPriority				= 1; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Freeplay Rampart II");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "Ξ2");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.8;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 8; //0 means ignored
	data.SlotPriority				= 2; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Freeplay Rampart III");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "Ξ3");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.7;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 8; //0 means ignored
	data.SlotPriority				= 3; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
}

void StatusEffects_Freeplay3()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Freeplay Hurtle I");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), ">1");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 8; //0 means ignored
	data.SlotPriority				= 1; //if its higher, then the lower version is entirely ignored.
	
	data.AttackspeedBuff			= (1.0 / 1.06);
	StatusEffect_AddGlobal(data);


	data.AttackspeedBuff = 0.0;

	strcopy(data.BuffName, sizeof(data.BuffName), "Freeplay Hurtle II");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), ">2");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 8; //0 means ignored
	data.SlotPriority				= 2; //if its higher, then the lower version is entirely ignored.
	
	data.AttackspeedBuff			= (1.0 / 1.14);
	StatusEffect_AddGlobal(data);


	data.AttackspeedBuff = 0.0;

	strcopy(data.BuffName, sizeof(data.BuffName), "Freeplay Hurtle III");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), ">3");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 8; //0 means ignored
	data.SlotPriority				= 3; //if its higher, then the lower version is entirely ignored.
	
	data.AttackspeedBuff			= (1.0 / 1.21);
	StatusEffect_AddGlobal(data);


	data.AttackspeedBuff = 0.0;
}

void StatusEffects_Cudgel()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Cudgelled");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "‼");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.3;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
}

void StatusEffects_MaimDebuff()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Maimed");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "↓");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 0.5;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
}
void StatusEffects_Prosperity()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Prosperity I");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "☯");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= 1.035;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	
	data.Slot						= 4;
	data.SlotPriority				= 1;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Prosperity II");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "☯");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= 1.07;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	
	data.Slot						= 4;
	data.SlotPriority				= 2;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Prosperity III");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "☯");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= 1.14;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	
	data.Slot						= 4;
	data.SlotPriority				= 3;
	StatusEffect_AddGlobal(data);
}

void StatusEffects_LogosDebuff()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Aeternam");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "#");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.OnTakeDamage_TakenFunc = Aeternam_Internal_DamageTakenFunc;
	StatusEffect_AddGlobal(data);
}

float Aeternam_Internal_DamageTakenFunc(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype, float basedamage, float DamageBuffExtraScaling)
{
	float damagereturn = 0.0;
	if((damagetype & DMG_PLASMA) || (damagetype & DMG_SHOCK) || (i_HexCustomDamageTypes[victim] & ZR_DAMAGE_LASER_NO_BLAST))
	{
		damagereturn += basedamage * (0.1 * DamageBuffExtraScaling);
		damagereturn += 1500.0;
	}
	return damagereturn;
}

int SilenceIndex;
int RapidSuturingIndex;
void StatusEffects_Silence()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Silenced");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "X");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.AttackspeedBuff			= 1.1;
	
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	SilenceIndex = StatusEffect_AddGlobal(data);

	data.AttackspeedBuff			= 0.0;
	//Immunity to all Negative debuffs.
	strcopy(data.BuffName, sizeof(data.BuffName), "Hardened Aura");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "֏");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ElementalLogic 			= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	/*
	This buff itself doesnt do anything, its visualiser only
	use 
	f_AntiStuckPhaseThrough[client] = GetGameTime() + 3.0 + 0.5;
	f_AntiStuckPhaseThroughFirstCheck[client] = GetGameTime() + 3.0 + 0.5;
	*/
	strcopy(data.BuffName, sizeof(data.BuffName), "Intangible");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "ᶅ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Touch Ingored");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	
	strcopy(data.BuffName, sizeof(data.BuffName), "Infinite Will");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "ł");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Blessing of Stars");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "S");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Death is comming.");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "Ɖ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	//Immunity To Bleed
	strcopy(data.BuffName, sizeof(data.BuffName), "Thick Blood");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "₰");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	//Cleanses all Bleeding that happend before this time.
	strcopy(data.BuffName, sizeof(data.BuffName), "Rapid Suturing");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	RapidSuturingIndex = StatusEffect_AddGlobal(data);

	//Stunned
	strcopy(data.BuffName, sizeof(data.BuffName), "Stunned");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "?");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "?"); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ElementalLogic				= true; //dont get removed.
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.HudDisplay_Func 			= Func_StunnedHud;
	StatusEffect_AddGlobal(data);

	data.HudDisplay_Func 			= INVALID_FUNCTION;
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Ragdolled");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ElementalLogic				= true; //dont get removed.
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.OnBuffStarted				= Ragdolled_Start;
	data.OnBuffEndOrDeleted			= Ragdolled_End;
	
	StatusEffect_AddGlobal(data);
	
	data.OnBuffStarted				= INVALID_FUNCTION;
	data.OnBuffEndOrDeleted			= INVALID_FUNCTION;
	//Immunity to stun effects
	strcopy(data.BuffName, sizeof(data.BuffName), "Clear Head");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "ֆ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	//Immunity to stun effects
	strcopy(data.BuffName, sizeof(data.BuffName), "Shook Head");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "s");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	//Immunity to displacing
	strcopy(data.BuffName, sizeof(data.BuffName), "Solid Stance");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "Ѯ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	//Immunity to slows
	strcopy(data.BuffName, sizeof(data.BuffName), "Fluid Movement");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "ѷ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
}
void Func_StunnedHud(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int SizeOfChar, char[] HudToDisplay)
{
	Format(HudToDisplay, SizeOfChar, "?(%.1f)", Apply_StatusEffect.TimeUntillOver - GetGameTime());
}
stock void ExtinguishTargetDebuff(int victim)
{
	IgniteFor[victim] = 0;
	RemoveSpecificBuff(victim, "Black Flames");
}
stock void ApplyRapidSuturing(int victim)
{
	ApplyStatusEffect(victim, victim, "Rapid Suturing", 1.0);
	BleedAmountCountStack[victim] = 0;
	//Instantly clean all bleed.
	static StatusEffect Apply_MasterStatusEffect;
	static E_StatusEffect Apply_StatusEffect;
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(RapidSuturingIndex , E_StatusEffect::BuffIndex);
	if(ArrayPosition != -1)
	{
		E_AL_StatusEffects[victim].GetArray(ArrayPosition, Apply_StatusEffect);
		AL_StatusEffects.GetArray(Apply_StatusEffect.BuffIndex, Apply_MasterStatusEffect);
		if(Apply_StatusEffect.TimeUntillOver >= GetGameTime())
		{
			Apply_StatusEffect.DataForUse = GetGameTime();
			E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
		}
	}
	
}
stock bool StatusEffects_RapidSuturingCheck(int victim, float BleedTimeActive)
{
	if(!E_AL_StatusEffects[victim])
		return false;
	
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(RapidSuturingIndex, E_StatusEffect::BuffIndex);
	if(ArrayPosition != -1)
	{
		E_StatusEffect Apply_StatusEffect;
		E_AL_StatusEffects[victim].GetArray(ArrayPosition, Apply_StatusEffect);
		if(Apply_StatusEffect.TimeUntillOver >= GetGameTime())
		{
			if(BleedTimeActive <= Apply_StatusEffect.DataForUse)
			{
				return true;
				//This current bleedstack was already calculated to be invalid, remove.
			}
		}
	}
	

	return false;
}

stock bool NpcStats_IsEnemySilenced(int victim)
{
#if defined ZR
	if(!b_thisNpcIsARaid[victim])
		return false;
#endif

	return CheckBuffIndex(victim, SilenceIndex);
}

int DebuffMarkedIndex;
void StatusEffects_DebuffMarked()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Marked");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "M");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	DebuffMarkedIndex = StatusEffect_AddGlobal(data);
}

stock bool NpcStats_AlminaIsEnemyMarked(int victim)
{
	return CheckBuffIndex(victim, DebuffMarkedIndex);
}

int VoidStrengthIndex1;
int VoidStrengthIndex2;
void StatusEffects_VoidLogic()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Void Presence");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⌄");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 5; //0 means ignored
	data.SlotPriority				= 1; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Sea Presence");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "ṣ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 12; //0 means ignored
	data.SlotPriority				= 1; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Sea Strength");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "Ṣ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.9;
	data.DamageDealMulti			= 0.1;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 12; //0 means ignored
	data.SlotPriority				= 1; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Void Strength I");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "v");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "v"); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.0;
	data.DamageDealMulti			= 0.0;
	data.MovementspeedModif			= 1.05;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 5; //0 means ignored
	data.SlotPriority				= 2; //if its higher, then the lower version is entirely ignored.
	data.OnTakeDamage_TakenFunc 	= Void_Internal_1_DamageTakenFunc;
	data.OnTakeDamage_DealFunc 		= Void_Internal_1_DamageDealFunc;
	VoidStrengthIndex1 = StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Void Strength II");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "vV");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "vV"); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.0;
	data.DamageDealMulti			= 0.0;
	data.MovementspeedModif			= 1.15;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 5; //0 means ignored
	data.SlotPriority				= 3; //if its higher, then the lower version is entirely ignored.
	data.OnTakeDamage_TakenFunc 	= Void_Internal_2_DamageTakenFunc;
	data.OnTakeDamage_DealFunc 		= Void_Internal_2_DamageDealFunc;
	VoidStrengthIndex2 = StatusEffect_AddGlobal(data);
}
float Void_Internal_1_DamageDealFunc(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype, float basedamage, float DamageBuffExtraScaling)
{
	float damagereturn = 0.0;
	if(NpcStats_IsEnemySilenced(victim))
		damagereturn += basedamage * (0.2 * DamageBuffExtraScaling);
	else
		damagereturn += basedamage * (0.1 * DamageBuffExtraScaling);
	return damagereturn;
}

float Void_Internal_2_DamageDealFunc(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype, float basedamage, float DamageBuffExtraScaling)
{
	float damagereturn = 0.0;
	if(NpcStats_IsEnemySilenced(victim))
		damagereturn += basedamage * (0.3 * DamageBuffExtraScaling);
	else
		damagereturn += basedamage * (0.15 * DamageBuffExtraScaling);
	return damagereturn;
}

float Void_Internal_1_DamageTakenFunc(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype)
{
	if((damagetype & DMG_TRUEDAMAGE)) //dont block true damage lol
		return 1.0;
	// Enfeeble fades out with time
	if(NpcStats_IsEnemySilenced(victim))
		return ((victim <= MaxClients) ? 0.95 : 0.9);
	else
		return ((victim <= MaxClients) ? 0.9 : 0.85);
}

float Void_Internal_2_DamageTakenFunc(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype)
{
	if((damagetype & DMG_TRUEDAMAGE)) //dont block true damage lol
		return 1.0;

	// Enfeeble fades out with time
	if(NpcStats_IsEnemySilenced(victim))
		return ((victim <= MaxClients) ? 0.9 : 0.85);
	else
		return ((victim <= MaxClients) ? 0.85 : 0.8);
}


stock bool NpcStats_WeakVoidBuff(int victim)
{
	return CheckBuffIndex(victim, VoidStrengthIndex1);
}
stock bool NpcStats_StrongVoidBuff(int victim)
{
	return CheckBuffIndex(victim, VoidStrengthIndex2);
}

static bool CheckBuffIndex(int victim, int buffIndex)
{
	if(!IsValidEntity(victim))
		return true; //they dont exist, pretend as if they are silenced.
	
	if(!E_AL_StatusEffects[victim])
		return false;
	
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(buffIndex, E_StatusEffect::BuffIndex);
	if(ArrayPosition != -1)
	{
		E_StatusEffect Apply_StatusEffect;
		E_AL_StatusEffects[victim].GetArray(ArrayPosition, Apply_StatusEffect);
		if(Apply_StatusEffect.TimeUntillOver >= GetGameTime())
			return true;
	}
	

	return false;
}

void StatusEffects_CombineCommander()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Mazeat Command");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⛠");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.8;
	data.DamageDealMulti			= 0.25;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
}

int VestaCallToArmsIndex;
void StatusEffects_Vesta()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Squad Leader");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "∏");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.9;
	data.DamageDealMulti			= 0.1;
	data.MovementspeedModif			= 1.33;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	//This buff is unique, so we need 2 buffs at once.
	strcopy(data.BuffName, sizeof(data.BuffName), "Caffinated");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "♨");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= 0.33; //Deal 33% more damage
	data.AttackspeedBuff			= 0.67;
	data.MovementspeedModif			= 1.5;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Caffinated Drain");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageTakenMulti 			= 0.25; //take 25% more damage
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Call To Vesta");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "@");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "@"); //dont display above head, so empty
	//Takes 20% less damage, and deals 20% more damage
	//while being 15% faster
	data.DamageTakenMulti 			= 0.8;
	data.DamageDealMulti			= 0.2;
	data.MovementspeedModif			= 1.15;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	VestaCallToArmsIndex = StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Taurine");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "T");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= 0.2;
	data.AttackspeedBuff			= 0.8;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Vestan Launcher Overdrive");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= 0.5;
	
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	data.OnTakeDamage_TakenFunc 	= INVALID_FUNCTION;
	data.OnTakeDamage_DealFunc 	= INVALID_FUNCTION;
	data.OnTakeDamage_PostVictim	= INVALID_FUNCTION;
	data.OnTakeDamage_PostAttacker	= INVALID_FUNCTION;
	data.Status_SpeedFunc 		= INVALID_FUNCTION;
	data.HudDisplay_Func 			= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Battery_TM Charge");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "B™");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	data.HudDisplay_Func			= Charge_BatteryTM_Hud_Func;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Ammo_TM Visualization");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "A™");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	data.HudDisplay_Func			= AmmoTM_Visual_Hud_Func;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Buffweiser");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "BEER");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "BEER"); //BEEEEEERRRRR
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.5; //50% less damage taken
	data.DamageDealMulti			= 1.0; //x2 dmg
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.ElementalLogic				= false;
	data.HudDisplay_Func 			= INVALID_FUNCTION;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Armor Melt");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "½");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	data.DamageTakenMulti 			= 0.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	data.OnTakeDamage_TakenFunc 	= Armor_Melt_ResistanceFunc;
	data.OnTakeDamage_DealFunc 	= INVALID_FUNCTION;
	data.OnTakeDamage_PostVictim	= INVALID_FUNCTION;
	data.OnTakeDamage_PostAttacker	= INVALID_FUNCTION;
	data.Status_SpeedFunc 		= INVALID_FUNCTION;
	data.HudDisplay_Func 			= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);
}

stock bool NpcStats_VestanCallToArms(int victim)
{
	return CheckBuffIndex(victim, VestaCallToArmsIndex);
}

void AmmoTM_Visual_Hud_Func(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int SizeOfChar, char[] HudToDisplay)
{
	if(!i_GunAmmoMAX[victim])
		RemoveSpecificBuff(victim, "Ammo_TM Visualization");
	/* is old Version */
	/*if(i_GunAmmo[victim])
	{
		Format(HudToDisplay, SizeOfChar, "|");
		for(int i = 1; i < i_OverlordComboAttack[victim]; i++)
		{
			if(i>10)
			{
				Format(HudToDisplay, SizeOfChar, "%s+%i", HudToDisplay, i_OverlordComboAttack[victim]-i);
				break;
			}
			else
				Format(HudToDisplay, SizeOfChar, "%s|", HudToDisplay);
		}
		Format(HudToDisplay, SizeOfChar, "[A™ %s]", HudToDisplay);
	}*/
	Format(HudToDisplay, SizeOfChar, "[A™ %i/%i]", i_GunAmmo[victim], i_GunAmmoMAX[victim]);
}

void Charge_BatteryTM_Hud_Func(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int SizeOfChar, char[] HudToDisplay)
{
	//Original code is RuinaBatteryHud_Func
	//It's just to change the symbol.
	if(fl_ruina_battery_max[victim] == 0.0)
	{
		RemoveSpecificBuff(victim, "Battery_TM Charge");
		return;
	}
	#if defined ZR
	if(fl_ruina_battery_timeout[victim] != FAR_FUTURE && fl_ruina_battery_timeout[victim] > GetGameTime(victim))
	{
		Format(HudToDisplay, SizeOfChar, "[B™ %.1fs]", fl_ruina_battery_timeout[victim] - GetGameTime(victim));
		return;
	}

	float Ratio = fl_ruina_battery[victim] / fl_ruina_battery_max[victim] * 100.0;

	if(Ratio >= 101.0)
	{
		Format(HudToDisplay, SizeOfChar, "[B™ MAX]", Ratio);
	}
	else
	{
		Format(HudToDisplay, SizeOfChar, "[B™ %.0f％]", Ratio);
	}
	#endif
}

static float Armor_Melt_ResistanceFunc(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype, int basedamage)
{
#if defined ZR
	int Armor=0;
	if(IsValidClient(victim))
	{
		Armor = Armor_Charge[victim];
		if(Armor<1)
			return 1.0;
		int MaxArmor = MaxArmorCalculation(Armor_Level[victim], victim, 0.5);
		if(Armor>MaxArmor)
			Armor=MaxArmor;
	}
	else
		Armor = RoundToNearest(view_as<CClotBody>(victim).m_flArmorCount);
	Armor-RoundFloat(basedamage*0.33);
	if(Armor<0)Armor=0;
	if(IsValidClient(victim))
		Armor_Charge[victim]=Armor;
	else
		view_as<CClotBody>(victim).m_flArmorCount = float(Armor);
#endif
	return 1.0;
}

void StatusEffects_Pernell()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "False Therapy");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "P");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.6;
	data.DamageDealMulti			= 0.5;
	data.MovementspeedModif			= 1.25;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Expert's Mind");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "м");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
}

int PikemanDebuffIndex;
void StatusEffects_Medieval()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Godly Motivation");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "ß");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.75;
	data.DamageDealMulti			= 0.125;
	data.MovementspeedModif			= 1.5;
	data.AttackspeedBuff			= (1.0 / 1.25);
	
	data.OnBuffStarted				= GodlyMotivaitonGive;
	data.OnBuffEndOrDeleted			= GodlyMotivaitonEnd;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	data.OnBuffStarted				= INVALID_FUNCTION;
	data.OnBuffEndOrDeleted			= INVALID_FUNCTION;

	
	data.AttackspeedBuff			= -1.0;
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Pikeman's Stabs");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "PI");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.HudDisplay_Func 			= Func_PikemanMaxStacks;
	PikemanDebuffIndex = StatusEffect_AddGlobal(data);

	data.HudDisplay_Func 			= INVALID_FUNCTION;

	strcopy(data.BuffName, sizeof(data.BuffName), "Hussar's Warscream");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "ᐩ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= 0.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.OnTakeDamage_DealFunc 		= Hussar_Warscream_DamageDealFunc;
	StatusEffect_AddGlobal(data);

	
	strcopy(data.BuffName, sizeof(data.BuffName), "Flagellants Punishment");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "₾");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.8;
	data.DamageDealMulti			= 0.35;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.AttackspeedBuff			= (1.0 / 1.1);
	
	data.OnTakeDamage_DealFunc 		= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "King's Dying Breath");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "Ʞ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.8;
	data.DamageDealMulti			= 0.35;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.AttackspeedBuff			= (1.0 / 1.1);
	
	data.OnTakeDamage_DealFunc 		= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);
}
#define MAXPIKEMAN_STACKS 10

stock void StatusEffects_PikemanDebuffAdd(int victim, int valuetoadd)
{
	if(!E_AL_StatusEffects[victim])
		return;

	static StatusEffect Apply_MasterStatusEffect;
	static E_StatusEffect Apply_StatusEffect;
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(PikemanDebuffIndex , E_StatusEffect::BuffIndex);
	if(ArrayPosition != -1)
	{
		E_AL_StatusEffects[victim].GetArray(ArrayPosition, Apply_StatusEffect);
		AL_StatusEffects.GetArray(Apply_StatusEffect.BuffIndex, Apply_MasterStatusEffect);
		if(Apply_StatusEffect.TimeUntillOver >= GetGameTime())
		{
			if(RoundToNearest(Apply_StatusEffect.DataForUse) >= MAXPIKEMAN_STACKS)
			{
				//we at max.
				return;
			}
			Apply_StatusEffect.DataForUse += float(valuetoadd);
			E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
		}
	}
	

}

void Func_PikemanMaxStacks(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int SizeOfChar, char[] HudToDisplay)
{
	Format(HudToDisplay, SizeOfChar, "PI(%i/%i)", RoundToNearest(Apply_StatusEffect.DataForUse), MAXPIKEMAN_STACKS);
}

stock bool StatusEffects_PikemanDebuffMaxStacks(int victim)
{
	if(!E_AL_StatusEffects[victim])
		return false;
	
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(PikemanDebuffIndex, E_StatusEffect::BuffIndex);
	if(ArrayPosition != -1)
	{
		E_StatusEffect Apply_StatusEffect;
		E_AL_StatusEffects[victim].GetArray(ArrayPosition, Apply_StatusEffect);
		if(Apply_StatusEffect.TimeUntillOver >= GetGameTime())
		{
			if(RoundToNearest(Apply_StatusEffect.DataForUse) >= 10)
			{
				//we at max.
				return true;
			}
		}
	}
	

	return false;
}
void GodlyMotivaitonGive(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(!(b_ThisWasAnNpc[victim] || victim <= MaxClients))
		return;
	
	if(IsValidEntity(Apply_StatusEffect.WearableUse))
		return;

	float flPos[3];
	GetEntPropVector(victim, Prop_Data, "m_vecAbsOrigin", flPos);
	int ParticleEffect = ParticleEffectAt_Parent(flPos, "utaunt_wispy_parent_g", victim, "", {0.0,0.0,0.0});
	
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	Apply_StatusEffect.WearableUse = EntIndexToEntRef(ParticleEffect);
	E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
}
void GodlyMotivaitonEnd(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(!IsValidEntity(Apply_StatusEffect.WearableUse))
		return;
	RemoveEntity(Apply_StatusEffect.WearableUse);
}

void StatusEffects_MERLT0N_BUFF()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "MERLT0N-BUFF");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "Μ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.5;
	data.DamageDealMulti			= 0.5;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	
	strcopy(data.BuffName, sizeof(data.BuffName), "Extreme Anxiety");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "È");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= (1.0 / 1.25);
	
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
}

void StatusEffects_SevenHeavySouls()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Nightmare Terror");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "...");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false; //lol why was it on yes
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "7 Heavy Souls");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "♥");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.25;
	data.DamageDealMulti			= 1.0;
	data.MovementspeedModif			= 1.5;
	data.AttackspeedBuff			= 0.25;
	
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false; //lol why was it on yes
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
}

float Hussar_Warscream_DamageDealFunc(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype, float basedamage, float DamageBuffExtraScaling)
{
	float damagereturn = 0.0;
	if(!NpcStats_IsEnemySilenced(victim))
		damagereturn += basedamage * (0.1 * DamageBuffExtraScaling);

	return damagereturn;
}

#if defined ZR

#define TIMEWARP_BUFF_MULTIPLIER 1.5

void StatusEffects_Aperture()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Hypodermic Toxin Injection");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⊙");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.2;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Cellular Breakdown");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⊚");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.2;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= 1.2;
	
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Molecular Collapse");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⊛");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.2;
	data.DamageDealMulti			= 0.8;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= 1.2;
	
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Quantum Entanglement");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⛣");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.75;
	data.DamageDealMulti			= 0.25;
	data.MovementspeedModif			= 1.25;
	data.AttackspeedBuff			= 0.75;
	
	data.OnBuffStarted				= QuantumEntanglementStart;
	data.OnBuffEndOrDeleted			= QuantumEntanglementEnd;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	data.OnBuffStarted				= INVALID_FUNCTION;
	data.OnBuffEndOrDeleted			= INVALID_FUNCTION;
	data.AttackspeedBuff			= 0.0;

	strcopy(data.BuffName, sizeof(data.BuffName), "Energizing Gel");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "❁");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 1.5;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Vigorous Gel");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "❂");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.5;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;

	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Hastening Gel");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "❃");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= 0.5;
	
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Kinetic Surge");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "∰");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti			= -1.0;
	data.DamageDealMulti			= 1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;

	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Envenomed");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "փ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.OnBuffStarted				= Envenomed_Start;
	data.OnBuffEndOrDeleted			= Envenomed_End;
	data.TimerRepeatCall_Func 		= Envenomed_Think;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Self-Degradation");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti			= -1.0;
	data.DamageDealMulti			= 1.0;
	data.MovementspeedModif			= 1.25;
	data.AttackspeedBuff			= -1.0;

	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Self-Degradation (Debuff)");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti			= 0.25;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;

	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Mind Warp");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⭮");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= (1.0 / TIMEWARP_BUFF_MULTIPLIER);
	data.AttackspeedBuff			= TIMEWARP_BUFF_MULTIPLIER;
	data.MovementspeedModifPlayer	= (1.0 / TIMEWARP_BUFF_MULTIPLIER);
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Last Stand");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti			= 0.6;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;

	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "A.R.I.S. ARMOR MODE");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti			= 0.50;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;

	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "A.R.I.S. DAMAGE MODE");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti			= -1.0;
	data.DamageDealMulti			= 0.3;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;

	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "A.R.I.S. SPEED MODE");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 1.15;
	data.AttackspeedBuff			= -1.0;

	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
}


static void QuantumEntanglementStart(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(!(b_ThisWasAnNpc[victim] || victim <= MaxClients))
		return;
	
	if(IsValidEntity(Apply_StatusEffect.WearableUse))
		return;

	float flPos[3];
	GetEntPropVector(victim, Prop_Data, "m_vecAbsOrigin", flPos);
	int ParticleEffect = ParticleEffectAt_Parent(flPos, "player_recent_teleport_blue", victim, "", {0.0,0.0,0.0});
	
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	Apply_StatusEffect.WearableUse = EntIndexToEntRef(ParticleEffect);
	E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
}

static void QuantumEntanglementEnd(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(!IsValidEntity(Apply_StatusEffect.WearableUse))
		return;
	RemoveEntity(Apply_StatusEffect.WearableUse);
}

static void Envenomed_Start(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	// If the target is overhealed, only count up to max hp
	int health = GetEntProp(victim, Prop_Data, "m_iHealth");
	int maxHealth = ReturnEntityMaxHealth(victim);
	if (health > maxHealth)
		health = maxHealth;
	
	SetEntProp(victim, Prop_Data, "m_iHealth", 1);
	
	float heal = health * 0.75;
	HealEntityGlobal(victim, victim, heal, 1.0, 20.0, HEAL_SELFHEAL);
	
	if (IsValidClient(victim))
	{
		DoOverlay(victim, "debug/yuv", 0);
		TF2_AddCondition(victim, TFCond_LostFooting, 1.0);
		TF2_AddCondition(victim, TFCond_MarkedForDeathSilent, 1.0);
	}
}

static void Envenomed_End(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if (IsValidClient(victim))
	{
		DoOverlay(victim, "");
		TF2_RemoveCondition(victim, TFCond_LostFooting);
		TF2_RemoveCondition(victim, TFCond_MarkedForDeathSilent);
	}
}

static void Envenomed_Think(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if (IsValidClient(victim))
	{
		DoOverlay(victim, "debug/yuv", 0);
		TF2_AddCondition(victim, TFCond_LostFooting, 1.0);
		TF2_AddCondition(victim, TFCond_MarkedForDeathSilent, 1.0);
	}
}

void TimeWarp_ApplyAll(int inflictor, float duration = 99999.0)
{
	for (int i = 1; i <= MaxClients; i++)
	{
		if (IsClientInGame(i) && GetTeam(i) >= TFTeam_Red)
		{
			if (!IsFakeClient(i))
			{
				SendConVarValue(i, sv_cheats, "1");
				Convars_FixClientsideIssues(i);
			}
			
			ApplyStatusEffect(inflictor, i, "Mind Warp", duration);
		}
	}
	
	for (int i = 0; i < i_MaxcountNpcTotal; i++)
    {
		int entity = EntRefToEntIndexFast(i_ObjectsNpcsTotal[i]);
		if (entity != INVALID_ENT_REFERENCE)
		{
			ApplyStatusEffect(inflictor, entity, "Mind Warp", duration);
		}
	}
	
	ResetReplications();
	cvarTimeScale.SetFloat(TIMEWARP_BUFF_MULTIPLIER);
}

void TimeWarp_RemoveAll()
{
	for (int i = 1; i <= MaxClients; i++)
	{
		if (IsClientInGame(i))
		{
			if (!IsFakeClient(i))
			{
				SendConVarValue(i, sv_cheats, "0");
				Convars_FixClientsideIssues(i);
			}
			
			RemoveSpecificBuff(i, "Mind Warp");
		}
	}
	
	for (int i = 0; i < i_MaxcountNpcTotal; i++)
    {
		int entity = EntRefToEntIndexFast(i_ObjectsNpcsTotal[i]);
		if (entity != INVALID_ENT_REFERENCE)
		{
			RemoveSpecificBuff(entity, "Mind Warp");
		}
	}
	
	ResetReplications();
	cvarTimeScale.SetFloat(1.0);
}

#endif // ZR

void StatusEffects_SupportWeapons()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Oceanic Singing");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⌾");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= 0.1;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 6; //0 means ignored
	data.SlotPriority				= 1; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	
	strcopy(data.BuffName, sizeof(data.BuffName), "Oceanic Scream");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⍟");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= 0.25;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 6; //0 means ignored
	data.SlotPriority				= 2; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "War Cry");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "↖");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= 0.25;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Expidonsan War Cry");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "↖↖");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= 0.5;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Defensive Backup");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⛨");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.85;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Very Defensive Backup");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⛨⛨");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.5;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Extreamly Defensive Backup");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⛨⛨⛨");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.1;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Healing Resolve");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⌅");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.95;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	
	//This is hidden.
	strcopy(data.BuffName, sizeof(data.BuffName), "Healing Resolve Damage");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= 0.25;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "UBERCHARGED");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "Ü");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.OnTakeDamage_TakenFunc 	= UberTakeDamageLogic;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	StatusEffect_AddGlobal(data);

	data.OnTakeDamage_TakenFunc = INVALID_FUNCTION;

	strcopy(data.BuffName, sizeof(data.BuffName), "Unstoppable Force");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "שׁ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	
	strcopy(data.BuffName, sizeof(data.BuffName), "Archo's Posion");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "ꜻ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Healing Adaptiveness All");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⍫");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.95;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Healing Adaptiveness Melee");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⍬");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.OnTakeDamage_TakenFunc 	= AdaptiveMedigun_MeleeFunc;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Healing Adaptiveness Ranged");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⍭");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.OnTakeDamage_TakenFunc 	= AdaptiveMedigun_RangedFunc;
	StatusEffect_AddGlobal(data);


	strcopy(data.BuffName, sizeof(data.BuffName), "Self Empowerment");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⍋");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.9;
	data.DamageDealMulti			= 0.15;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.OnTakeDamage_TakenFunc 	= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Ally Empowerment");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⍋");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.93;
	data.DamageDealMulti			= 0.1;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.OnTakeDamage_TakenFunc 	= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Ancient Melodies");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "➤");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.OnTakeDamage_TakenFunc 	= INVALID_FUNCTION;
	
	data.AttackspeedBuff			= (1.0 / 1.2);
	StatusEffect_AddGlobal(data);


	data.AttackspeedBuff			= 0.0;

	strcopy(data.BuffName, sizeof(data.BuffName), "Zealot's Random Drinks");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "Z");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.OnTakeDamage_TakenFunc 	= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Zealot's Rush");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "Ź");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.OnTakeDamage_TakenFunc 	= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Weapon Overclock");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "Ω");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= 0.1;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	
	data.AttackspeedBuff			= 0.7;
	data.OnTakeDamage_TakenFunc 	= INVALID_FUNCTION;
	data.OnTakeDamage_DealFunc 		= INVALID_FUNCTION;
	data.OnTakeDamage_PostVictim	= INVALID_FUNCTION;
	data.OnTakeDamage_PostAttacker	= INVALID_FUNCTION;
	data.Status_SpeedFunc 			= INVALID_FUNCTION;
	data.HudDisplay_Func 			= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Weapon Clocking");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "o");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	
	data.AttackspeedBuff			= 0.952;
	data.OnTakeDamage_TakenFunc 	= INVALID_FUNCTION;
	data.OnTakeDamage_DealFunc 		= INVALID_FUNCTION;
	data.OnTakeDamage_PostVictim	= INVALID_FUNCTION;
	data.OnTakeDamage_PostAttacker	= INVALID_FUNCTION;
	data.Status_SpeedFunc 			= INVALID_FUNCTION;
	data.HudDisplay_Func 			= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);


	data.AttackspeedBuff			= 0.0;
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Empowering Domain Hidden");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.2;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Empowering Domain");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⨭");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= 0.15;
	data.MovementspeedModif			= -1.0;
	
	data.AttackspeedBuff			= (1.0 / 1.25);
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.OnTakeDamage_TakenFunc 	= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);
}

	
float UberTakeDamageLogic(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype)
{
	return (UberLogicInternal());
}

float UberLogicInternal()
{
	if(RaidbossIgnoreBuildingsLogic(1))
	{
		return 0.5;
	}
	else
	{
		return 0.1;
	}
}
float AdaptiveMedigun_MeleeFunc(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype)
{
	if(damagetype & (DMG_CLUB)) // if its melee
	{
		if(!(damagetype & DMG_TRUEDAMAGE)) //dont block true damage lol
			return 0.85;
	}
	
	return 1.0;
}
float AdaptiveMedigun_RangedFunc(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype)
{
	if(!(damagetype & (DMG_CLUB))) // if not NOT melee
	{
		if(!(damagetype & DMG_TRUEDAMAGE)) //dont block true damage lol
			return 0.85;
	}
	
	return 1.0;
}



void StatusEffects_BobDuck()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Bobs Duck Dubby");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "≝");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.9;
	data.DamageDealMulti			= 0.25;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
}

int ElementalWandIndex;
void StatusEffects_ElementalWand()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Elemental Amplification");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⋔");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	ElementalWandIndex = StatusEffect_AddGlobal(data);
}

stock bool NpcStats_ElementalAmp(int victim)
{
	return CheckBuffIndex(victim, ElementalWandIndex);
}


void StatusEffects_FallenWarrior()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Heavy Presence");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⋡");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	
	data.AttackspeedBuff			= 1.5;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Terrified");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "҂");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 0.5;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.MovementspeedModifPlayer	= 0.5;
	
	data.AttackspeedBuff			= 1.5;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Main Center Death");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic 			= true;
	data.MovementspeedModifPlayer	= 0.9;
	
	data.AttackspeedBuff			= -1.0;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	data.ElementalLogic 			= false;

	
	strcopy(data.BuffName, sizeof(data.BuffName), "Unstable Umbral Rift");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "UR");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= UnstableUmbralRift_StartOnce;
	data.OnBuffEndOrDeleted			= UnstableUmbralRift_End;
	data.MovementspeedModifPlayer	= 0.85;
	data.JumpBoostModifPlayer		= 1.5;
	
	data.AttackspeedBuff			= 0.0;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	data.Blank();


	strcopy(data.BuffName, sizeof(data.BuffName), "Altered Functions");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "ϡ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	
	data.OnTakeDamage_PostAttacker	= Altered_FunctionsBuffSpread;
	data.AttackspeedBuff			= (1.0 / 1.5);
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "John's Presence");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "J");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 0.5;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	
	data.OnTakeDamage_PostAttacker	= INVALID_FUNCTION;
	data.AttackspeedBuff			= 1.5;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
}
void Altered_FunctionsBuffSpread(int attacker, int victim, float damage, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype)
{
	ApplyStatusEffect(attacker, victim, "Altered Functions", 2.5);
}
int CasinoDebuffIndex;
void StatusEffects_CasinoDebuff()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Gambler's Ruin Total");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "$");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.OnTakeDamage_TakenFunc 	= GamblersRuin_DamageTakenFunc;
	CasinoDebuffIndex = StatusEffect_AddGlobal(data);
}
stock void NpcStats_CasinoDebuffStengthen(int victim, float NewBuffValue)
{
	if(!E_AL_StatusEffects[victim])
		return;

	static StatusEffect Apply_MasterStatusEffect;
	static E_StatusEffect Apply_StatusEffect;
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(CasinoDebuffIndex , E_StatusEffect::BuffIndex);
	if(ArrayPosition != -1)
	{
		E_AL_StatusEffects[victim].GetArray(ArrayPosition, Apply_StatusEffect);
		AL_StatusEffects.GetArray(Apply_StatusEffect.BuffIndex, Apply_MasterStatusEffect);
		if(Apply_StatusEffect.TimeUntillOver >= GetGameTime())
		{
			//Buffs the damgae for casino, and saves it, as its random somewhat
			if(NewBuffValue >= Apply_StatusEffect.DataForUse)
			{
				Apply_StatusEffect.DataForUse = NewBuffValue;
				E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
			}
		}
	}
	

}

float GamblersRuin_DamageTakenFunc(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype, float basedamage, float DamageBuffExtraScaling)
{
	return (basedamage * (Apply_StatusEffect.DataForUse * DamageBuffExtraScaling));
}

#if defined ZR
int RuinaBuffSpeed;
int RuinaBuffDefense;
int RuinaBuffDamage;
void StatusEffects_Ruiania()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Ruina's Agility");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "♝");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 0.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.Status_SpeedFunc 			= RuinasAgility_Func;
	data.OnTakeDamage_TakenFunc 	= INVALID_FUNCTION;
	RuinaBuffSpeed = StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Ruina's Defense");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "♜");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.OnTakeDamage_TakenFunc 	= RuinasDefense_Func;
	data.Status_SpeedFunc 			= INVALID_FUNCTION;
	RuinaBuffDefense = StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Ruina's Damage");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "♟");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= 0.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.OnTakeDamage_TakenFunc 	= INVALID_FUNCTION;
	data.Status_SpeedFunc 			= INVALID_FUNCTION;
	data.OnTakeDamage_DealFunc 		= Ruinas_DamageFunc;
	RuinaBuffDamage = StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Ruina Battery Charge");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "۞");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.HudDisplay_Func			= RuinaBatteryHud_Func;
	StatusEffect_AddGlobal(data);
}

void RuinaBatteryHud_Func(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int SizeOfChar, char[] HudToDisplay)
{
	//they do not have a valid battery, abort.
	if(fl_ruina_battery_max[victim] == 0.0)
	{
		RemoveSpecificBuff(victim, "Ruina Battery Charge");
		return;
	}

	//so, the npc has a battery timeout, this means that they cannot use their battery ability until its over. so we can show this on the hud!
	if(fl_ruina_battery_timeout[victim] != FAR_FUTURE && fl_ruina_battery_timeout[victim] > GetGameTime(victim))
	{
		Format(HudToDisplay, SizeOfChar, "[۞ %.1fs]", fl_ruina_battery_timeout[victim] - GetGameTime(victim));
		return;
	}

	//get the % of how much battery the npc has
	float Ratio = fl_ruina_battery[victim] / fl_ruina_battery_max[victim] * 100.0;

	if(Ratio >= 101.0)
	{
		Format(HudToDisplay, SizeOfChar, "[۞ MAX]", Ratio);
	}
	else
	{
		Format(HudToDisplay, SizeOfChar, "[۞ %.0f％]", Ratio);
	}
}


void VintulumBombHud_Func(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int SizeOfChar, char[] HudToDisplay)
{
	float TimeDisplay = Apply_StatusEffect.TimeUntillOver - GetGameTime();
	if(TimeDisplay <= 0.0)
	{
		Format(HudToDisplay, SizeOfChar, "");
		return;
	}
	Format(HudToDisplay, SizeOfChar, "[V %.1fs]", Apply_StatusEffect.TimeUntillOver - GetGameTime());
}

stock void NpcStats_RuinaAgilityStengthen(int victim, float NewBuffValue, bool AddMode = false)
{
	if(!E_AL_StatusEffects[victim])
		return;

	static StatusEffect Apply_MasterStatusEffect;
	static E_StatusEffect Apply_StatusEffect;
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(RuinaBuffSpeed , E_StatusEffect::BuffIndex);
	if(ArrayPosition != -1)
	{
		E_AL_StatusEffects[victim].GetArray(ArrayPosition, Apply_StatusEffect);
		AL_StatusEffects.GetArray(Apply_StatusEffect.BuffIndex, Apply_MasterStatusEffect);
		if(Apply_StatusEffect.TimeUntillOver >= GetGameTime())
		{
			//Buffs the damgae for casino, and saves it, as its random somewhat
			if(Apply_StatusEffect.DataForUse == 0.0 || NewBuffValue >= Apply_StatusEffect.DataForUse || AddMode)
			{
				if(!AddMode)
					Apply_StatusEffect.DataForUse = NewBuffValue;
				else
					Apply_StatusEffect.DataForUse += NewBuffValue;
				E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
			}
		}
	}
	
}

float RuinasAgility_Func(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	return Apply_StatusEffect.DataForUse;
}

stock void NpcStats_RuinaDefenseStengthen(int victim, float NewBuffValue, bool AddMode = false)
{
	if(!E_AL_StatusEffects[victim])
		return;

	static StatusEffect Apply_MasterStatusEffect;
	static E_StatusEffect Apply_StatusEffect;
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(RuinaBuffDefense , E_StatusEffect::BuffIndex);
	if(ArrayPosition != -1)
	{
		E_AL_StatusEffects[victim].GetArray(ArrayPosition, Apply_StatusEffect);
		AL_StatusEffects.GetArray(Apply_StatusEffect.BuffIndex, Apply_MasterStatusEffect);
		if(Apply_StatusEffect.TimeUntillOver >= GetGameTime())
		{
			//Buffs the damgae for casino, and saves it, as its random somewhat
			if(Apply_StatusEffect.DataForUse == 0.0 || NewBuffValue >= Apply_StatusEffect.DataForUse || AddMode)
			{
				if(!AddMode)
					Apply_StatusEffect.DataForUse = NewBuffValue;
				else
					Apply_StatusEffect.DataForUse += NewBuffValue;
				E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
			}
		}
	}
	
}

float RuinasDefense_Func(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype)
{
	if((damagetype & DMG_TRUEDAMAGE)) //dont block true damage lol
		return 1.0;
	return Apply_StatusEffect.DataForUse;
}

stock void NpcStats_RuinaDamageStengthen(int victim, float NewBuffValue, bool AddMode = false)
{
	if(!E_AL_StatusEffects[victim])
		return;

	static StatusEffect Apply_MasterStatusEffect;
	static E_StatusEffect Apply_StatusEffect;
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(RuinaBuffDamage , E_StatusEffect::BuffIndex);
	if(ArrayPosition != -1)
	{
		E_AL_StatusEffects[victim].GetArray(ArrayPosition, Apply_StatusEffect);
		AL_StatusEffects.GetArray(Apply_StatusEffect.BuffIndex, Apply_MasterStatusEffect);
		if(Apply_StatusEffect.TimeUntillOver >= GetGameTime())
		{
			//Buffs the damgae for casino, and saves it, as its random somewhat
			if(Apply_StatusEffect.DataForUse == 0.0 || NewBuffValue >= Apply_StatusEffect.DataForUse || AddMode)
			{
				if(!AddMode)
					Apply_StatusEffect.DataForUse = NewBuffValue;
				else
					Apply_StatusEffect.DataForUse += NewBuffValue;
				E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
			}
		}
	}
	
}
float Ruinas_DamageFunc(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype, float basedamage, float DamageBuffExtraScaling)
{
	return (basedamage * (Apply_StatusEffect.DataForUse * DamageBuffExtraScaling));
}
#endif	// ZR


int GrunwaldDodgeIndex;
int OsmosisDebuffIndex;
void StatusEffects_WeaponSpecific_VisualiseOnly()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Waterless Training");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "G");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "King's Wrath");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "Ʞ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Ulpianus' Seriousness");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "U");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Specter's Resolve");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "S");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Abyssal Skills");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "✣");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Castle Breaking Power");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "㎽");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Vestan Launcher's Call");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "㎾");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Explosault Rifle Buff");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "㎼");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Tinkering Curiosity");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⍡");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	
	strcopy(data.BuffName, sizeof(data.BuffName), "Nightmareish Sawing");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "N");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Crafted Potion");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⅋");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.HudDisplay_Func			= PotionHudDisplay_Func;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Flaming Agility");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "F");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.HudDisplay_Func			= INVALID_FUNCTION;
	GrunwaldDodgeIndex = StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Tonic Affliction Hide");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= 0.85;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true; //dont get removed.
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	data.ElementalLogic				= false;
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Tonic Affliction");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⌇");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "T"); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	
	data.AttackspeedBuff			= (1.0 / 1.60);
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);


	data.AttackspeedBuff			= 0.0;

	strcopy(data.BuffName, sizeof(data.BuffName), "Mystery Beer");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "b");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "b"); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.AttackspeedBuff			= (1.0 / 1.2);
	data.Slot						= 11; //0 means ignored
	data.SlotPriority				= 1; //if its higher, then the lower version is entirely ignored.
	data.HudDisplay_Func			= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);
	

	strcopy(data.BuffName, sizeof(data.BuffName), "Mystery Brew");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "B");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "B"); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.AttackspeedBuff			= (1.0 / 1.25);
	data.Slot						= 11; //0 means ignored
	data.SlotPriority				= 2; //if its higher, then the lower version is entirely ignored.
	data.TimerRepeatCall_Func 		= MysteryBrew_Timer;
	data.HudDisplay_Func			= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);


	data.AttackspeedBuff			= 0.0;
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Osmosis'ity");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⟁");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.HudDisplay_Func			= OsmosisHud_Func;
	OsmosisDebuffIndex = StatusEffect_AddGlobal(data);

	
#if defined ZR
	strcopy(data.BuffName, sizeof(data.BuffName), "Vuntulum Bomb EMP");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "V");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.HudDisplay_Func			= VintulumBombHud_Func;
	StatusEffect_AddGlobal(data);
#endif
	data.HudDisplay_Func			= INVALID_FUNCTION;
	strcopy(data.BuffName, sizeof(data.BuffName), "Vuntulum Bomb EMP Death");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "DEAD");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Hand of Spark");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "HS");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.HudDisplay_Func			= HandOfSparkHud_Func;
	StatusEffect_AddGlobal(data);
}

static void MysteryBrew_Timer(int entity, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(Apply_StatusEffect.DataForUse > GetGameTime())
	{
		return;
	}
	bool Found = false;
	for (int client = 1; client <= MaxClients; client++)
	{
		if(Found)
			break;
		if(!Apply_StatusEffect.TotalOwners[client])
			continue;
		if (!IsValidClient(client))
			continue;

		if (IsEntityAlive(client))
		{
			int i, weapon1;
			while(TF2_GetItem(client, weapon1, i))
			{
				if(i_CustomWeaponEquipLogic[weapon1] == /*WEAPON_BUFFPOTION*/ 144)
				{
					Found = true;
					break;
				}
			}
			
		}
			
	}
	if(!Found)
	{
		for (int i = 0; i < i_MaxcountNpcTotal; i++)
		{
			int iNpc = EntRefToEntIndexFast(i_ObjectsNpcsTotal[i]);
			if (iNpc != INVALID_ENT_REFERENCE)
			{
				if(Apply_StatusEffect.TotalOwners[iNpc])
				{
					Found = true;
					break;
				}
			}
		}
	}
	int ArrayPosition = E_AL_StatusEffects[entity].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	if(!Found)
	{
		Apply_StatusEffect.TimeUntillOver = 0.0;
	}
	Apply_StatusEffect.DataForUse = GetGameTime() + 2.0;
	E_AL_StatusEffects[entity].SetArray(ArrayPosition, Apply_StatusEffect);

	//spray particles
}
void HandOfSparkHud_Func(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int SizeOfChar, char[] HudToDisplay)
{
	int owner = GetEntPropEnt(victim, Prop_Data, "m_hOwnerEntity");
	if(owner <= 0)
		return;
#if defined ZR
	float TimeDisplay = GetGameTime() - Hand2HunterLastTime_Return(owner);
	if(TimeDisplay >= 25.0)
	{
		Format(HudToDisplay, SizeOfChar, "[HS]");
		return;
	}
	Format(HudToDisplay, SizeOfChar, "[HS %.0f％]", TimeDisplay * 4.0)
#endif
}

stock bool NpcStats_GrunwaldDodge(int victim)
{
	return CheckBuffIndex(victim, GrunwaldDodgeIndex);
}
stock bool NpcStats_InOsmosis(int victim)
{
	return CheckBuffIndex(victim, OsmosisDebuffIndex);
}
void PotionHudDisplay_Func(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int SizeOfChar, char[] HudToDisplay)
{
	Format(HudToDisplay, SizeOfChar, "⅋(%.0fs)", Apply_StatusEffect.TimeUntillOver - GetGameTime());
}
void OsmosisHud_Func(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int SizeOfChar, char[] HudToDisplay)
{
	if(attacker < 0 || attacker > MaxClients)
		return;

#if defined ZR
	if(!IsIn_HitDetectionCooldown(victim,attacker, Osmosisdebuff))
		Format(HudToDisplay, SizeOfChar, "⟁");
#endif
}



void StatusEffects_StatusEffectListOnly()
{
	StatusEffect data;
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.ShouldScaleWithPlayerCount = false; //none scale here!
	data.Slot						= 0;
	data.SlotPriority				= 0;
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Revealed");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "r");
	data.Positive 					= false;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Growth Blocker");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "g");
	data.Positive 					= false;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Elemental Curing");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "ϓ");
	data.Positive 					= true;
	data.Slot						= 17;
	data.SlotPriority				= 1;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Armor Curing");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "ϔ");
	data.Positive 					= true;
	data.Slot						= 17;
	data.SlotPriority				= 2;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Abyss Antidote");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "Ξ");
	data.Positive 					= true;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);
	
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Village Radar");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⌒");
	data.Positive 					= true;
	data.AttackspeedBuff			= (1.0 / 1.1);
	data.FlagAttackspeedLogic 		= (BUFF_ATTACKSPEED_BUFF_DISABLE | BUFF_PROJECTILE_SPEED | BUFF_PROJECTILE_RANGE);
	StatusEffect_AddGlobal(data);

	data.FlagAttackspeedLogic		= 0;

	data.AttackspeedBuff			= 0.0;

	strcopy(data.BuffName, sizeof(data.BuffName), "Jungle Drums");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⌭");
	data.Positive 					= true;
	data.AttackspeedBuff			= (1.0 / 1.025);
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Intelligence");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⌬");
	data.Positive 					= true;
	data.DamageDealMulti			= 0.05;
	StatusEffect_AddGlobal(data);

	data.DamageDealMulti			= -1.0;

	strcopy(data.BuffName, sizeof(data.BuffName), "Homeland Defense");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⍣");
	data.Positive 					= true;
	data.Slot						= 16;
	data.SlotPriority				= 2;
	data.AttackspeedBuff			= (1.0 / 1.24);
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Call To Arms");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⍤");
	data.Positive 					= true;
	data.Slot						= 16; //0 means ignored
	data.SlotPriority				= 1; //if its higher, then the lower version is entirely ignored.
	data.AttackspeedBuff			= (1.0 / 1.12);
	StatusEffect_AddGlobal(data);

	data.Slot						= 0;
	data.SlotPriority				= 0;

	strcopy(data.BuffName, sizeof(data.BuffName), "Almina Light");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "i");
	data.Positive 					= true;
	data.AttackspeedBuff			= (1.0 / 1.1);
	StatusEffect_AddGlobal(data);
	
	data.FlagAttackspeedLogic		= 0;

	data.AttackspeedBuff			= 0.0;

	strcopy(data.BuffName, sizeof(data.BuffName), "Vesta Nuke");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "◈");
	data.Positive 					= false;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Locked On");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "LOCK");
	data.Positive 					= false;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Shield");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "S");
	data.Positive 					= true;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Chaos Infliction");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⛡");
	data.Positive 					= false;
	data.ElementalLogic				= true;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Bleed");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "❣");
	data.Positive 					= false;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Burn");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "~");
	data.Positive 					= false;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Almina Morale Boost");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "W");
	data.Positive 					= true;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Heavy Laccerations");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⸗");
	data.Positive 					= false;
	StatusEffect_AddGlobal(data);
}

void StatusEffect_StoreRefresh(int victim)
{
	if(!E_AL_StatusEffects[victim])
		return;
	
	static StatusEffect Apply_MasterStatusEffect;
	static E_StatusEffect Apply_StatusEffect;
	//No debuffs or status effects, skip.
	for(int i; i<E_AL_StatusEffects[victim].Length; i++)
	{
		E_AL_StatusEffects[victim].GetArray(i, Apply_StatusEffect);
		AL_StatusEffects.GetArray(Apply_StatusEffect.BuffIndex, Apply_MasterStatusEffect);
		if(Apply_StatusEffect.TimeUntillOver < GetGameTime())
		{
			StatusEffect_UpdateAttackspeedAsap(victim, Apply_MasterStatusEffect, Apply_StatusEffect, false);
			Apply_StatusEffect.RemoveStatus();
			i--;
			continue;
		}
		if(Apply_MasterStatusEffect.OnBuffStoreRefresh != INVALID_FUNCTION && Apply_MasterStatusEffect.OnBuffStoreRefresh)
		{
			Call_StartFunction(null, Apply_MasterStatusEffect.OnBuffStoreRefresh);
			Call_PushCell(victim);
			Call_PushArray(Apply_MasterStatusEffect, sizeof(Apply_MasterStatusEffect));
			Call_PushArray(Apply_StatusEffect, sizeof(Apply_StatusEffect));
			Call_Finish();
		}
	}

}
void StatusEffect_TimerCallDo(int victim)
{
	if(!E_AL_StatusEffects[victim])
		return;
	
	static StatusEffect Apply_MasterStatusEffect;
	static E_StatusEffect Apply_StatusEffect;
	//No debuffs or status effects, skip.
	for(int i; i<E_AL_StatusEffects[victim].Length; i++)
	{
		E_AL_StatusEffects[victim].GetArray(i, Apply_StatusEffect);
		AL_StatusEffects.GetArray(Apply_StatusEffect.BuffIndex, Apply_MasterStatusEffect);
		if(Apply_StatusEffect.TimeUntillOver < GetGameTime())
		{
			StatusEffect_UpdateAttackspeedAsap(victim, Apply_MasterStatusEffect, Apply_StatusEffect, false);
			Apply_StatusEffect.RemoveStatus();
			i--;
			continue;
		}
		if(Apply_MasterStatusEffect.TimerRepeatCall_Func != INVALID_FUNCTION && Apply_MasterStatusEffect.TimerRepeatCall_Func)
		{
			Call_StartFunction(null, Apply_MasterStatusEffect.TimerRepeatCall_Func);
			Call_PushCell(victim);
			Call_PushArray(Apply_MasterStatusEffect, sizeof(Apply_MasterStatusEffect));
			Call_PushArray(Apply_StatusEffect, sizeof(Apply_StatusEffect));
			Call_Finish();
		}
	}

	
}
void StatusEffect_OnTakeDamagePostVictim(int victim, int attacker, float damage, int damagetype)
{
	if(!E_AL_StatusEffects[victim])
		return;
	
	static StatusEffect Apply_MasterStatusEffect;
	static E_StatusEffect Apply_StatusEffect;
	//No debuffs or status effects, skip.
	int length = E_AL_StatusEffects[victim].Length;
	for(int i; i<length; i++)
	{
		E_AL_StatusEffects[victim].GetArray(i, Apply_StatusEffect);
		AL_StatusEffects.GetArray(Apply_StatusEffect.BuffIndex, Apply_MasterStatusEffect);
		if(Apply_StatusEffect.TimeUntillOver < GetGameTime())
		{
			continue;
		}
		if(Apply_MasterStatusEffect.OnTakeDamage_PostVictim != INVALID_FUNCTION && Apply_MasterStatusEffect.OnTakeDamage_PostVictim)
		{
			//We have a valid function ignore the original value.
			Call_StartFunction(null, Apply_MasterStatusEffect.OnTakeDamage_PostVictim);
			Call_PushCell(attacker);
			Call_PushCell(victim);
			Call_PushFloat(damage);
			Call_PushArray(Apply_MasterStatusEffect, sizeof(Apply_MasterStatusEffect));
			Call_PushArray(Apply_StatusEffect, sizeof(Apply_StatusEffect));
			Call_PushCell(damagetype);
			Call_Finish();
		}
	}

}
void StatusEffect_OnTakeDamagePostAttacker(int victim, int attacker, float damage, int damagetype)
{
	if(!E_AL_StatusEffects[attacker])
		return;
	
	static StatusEffect Apply_MasterStatusEffect;
	static E_StatusEffect Apply_StatusEffect;
	//No debuffs or status effects, skip.
	int length = E_AL_StatusEffects[attacker].Length;
	for(int i; i<length; i++)
	{
		E_AL_StatusEffects[attacker].GetArray(i, Apply_StatusEffect);
		AL_StatusEffects.GetArray(Apply_StatusEffect.BuffIndex, Apply_MasterStatusEffect);
		if(Apply_StatusEffect.TimeUntillOver < GetGameTime())
		{
			continue;
		}
		if(Apply_MasterStatusEffect.OnTakeDamage_PostAttacker != INVALID_FUNCTION && Apply_MasterStatusEffect.OnTakeDamage_PostAttacker)
		{
			//We have a valid function ignore the original value.
			Call_StartFunction(null, Apply_MasterStatusEffect.OnTakeDamage_PostAttacker);
			Call_PushCell(attacker);
			Call_PushCell(victim);
			Call_PushFloat(damage);
			Call_PushArray(Apply_MasterStatusEffect, sizeof(Apply_MasterStatusEffect));
			Call_PushArray(Apply_StatusEffect, sizeof(Apply_StatusEffect));
			Call_PushCell(damagetype);
			Call_Finish();
		}
	}

}

void StatusEffects_PurnellKitBuffs()
{
	//20% Faster attackspeed.
	StatusEffect data;

	strcopy(data.BuffName, sizeof(data.BuffName), "Hectic Therapy");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "Ᵽ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.AttackspeedBuff			= (1 / 1.2);
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);


	data.AttackspeedBuff			= 0.0;

	//20% more Damage
	strcopy(data.BuffName, sizeof(data.BuffName), "Physical Therapy");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "₱");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= 0.2;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	//15% Resistance
	strcopy(data.BuffName, sizeof(data.BuffName), "Ensuring Therapy");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "℘");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.85;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	//10% damage and resistance, and 20% speed for npcs
	strcopy(data.BuffName, sizeof(data.BuffName), "Overall Therapy");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⅌");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.9;
	data.DamageDealMulti			= 0.1;
	data.MovementspeedModif			= 1.2;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	//5% resistance, 15% damage
	strcopy(data.BuffName, sizeof(data.BuffName), "Powering Therapy");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "♇");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.95;
	data.DamageDealMulti			= 0.15;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	
	//15% resistance, 5% damage , and 10% speed for npcs
	strcopy(data.BuffName, sizeof(data.BuffName), "Calling Therapy");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "ꟼ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.85;
	data.DamageDealMulti			= 0.05;
	data.MovementspeedModif			= 1.1;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	//25% resistance, 25% damage , and 20% speed for npcs
	strcopy(data.BuffName, sizeof(data.BuffName), "Caffeinated Therapy");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "ꟼ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.75;
	data.DamageDealMulti			= 0.25;
	data.MovementspeedModif			= 1.2;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	//10% resistance, 10% damage , and slow hp regen
	strcopy(data.BuffName, sizeof(data.BuffName), "Regenerating Therapy");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "ꟼ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.9;
	data.DamageDealMulti			= 0.1;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
}





void StatusEffects_PurnellKitDeBuffs()
{
	//Same as Cryo
	StatusEffect data;

	strcopy(data.BuffName, sizeof(data.BuffName), "Therapy Duration");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "Ḟ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Icy Dereliction");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.10;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 0.10;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	
	//Same as ant raid
	strcopy(data.BuffName, sizeof(data.BuffName), "Raiding Dereliction");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.1;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	//Same as ant raid
	strcopy(data.BuffName, sizeof(data.BuffName), "Degrading Dereliction");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= 0.9;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	//Same as Near Zero
	strcopy(data.BuffName, sizeof(data.BuffName), "Zero Therapy");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.15;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 0.15;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	//Same as Golden Curse
	strcopy(data.BuffName, sizeof(data.BuffName), "Debt-Causing Dereliction");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.2;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	//Same as cudgelled
	strcopy(data.BuffName, sizeof(data.BuffName), "Headache-Inducing Dereliction");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.3;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	//Same as TEslar
	strcopy(data.BuffName, sizeof(data.BuffName), "Shocking Dereliction");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.2;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 0.25;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	//Same as Specter Aura
	strcopy(data.BuffName, sizeof(data.BuffName), "Therapist's Aura");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 0.6;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	//Same as Teslar Electricution
	strcopy(data.BuffName, sizeof(data.BuffName), "Electric Dereliction");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.25;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 0.35;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	//Same as Caffinated Drain
	strcopy(data.BuffName, sizeof(data.BuffName), "Caffeinated Dereliction");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.25; //take 25% more damage
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
}


void StatusEffects_Construction()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Lighthouse Enlightment");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "l");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	//-0.5
	data.AttackspeedBuff			= (1.0 / 1.3);
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Ziberian Flagship Weaponry");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "վ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.75;
	data.DamageDealMulti			= 0.1;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	//-0.5
	data.AttackspeedBuff			= (1.0 / 1.1);
	StatusEffect_AddGlobal(data);

	
	strcopy(data.BuffName, sizeof(data.BuffName), "Expidonsan Anger");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "á");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 1.15;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	//-0.5
	data.AttackspeedBuff			= (1.0 / 1.3);
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Rejuvinator's Medizine");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "Ʀ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	//-0.5
	data.AttackspeedBuff			= (1.0 / 1.3);
	StatusEffect_AddGlobal(data);
	

	data.AttackspeedBuff			= 0.0;
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Starting Grace");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "G");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.85;
	data.DamageDealMulti			= 0.25;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Homebase Momentum");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "HM");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.MovementspeedModifPlayer	= 1.45;
	data.JumpBoostModifPlayer		= 1.25;
	data.TimerRepeatCall_Func 		= HomebaseMoenmtum_Timer;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);
	data.OnBuffStarted				= INVALID_FUNCTION;
	data.OnBuffStoreRefresh			= INVALID_FUNCTION;
	data.OnBuffEndOrDeleted			= INVALID_FUNCTION;
	data.TimerRepeatCall_Func		= INVALID_FUNCTION;

	
	strcopy(data.BuffName, sizeof(data.BuffName), "Anti-Waves");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "ם");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Wound Fatigue");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "W");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Cut Hair");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "H");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 14;
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "We gotta go bald");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "H");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 14;
	data.SlotPriority				= 1;
	StatusEffect_AddGlobal(data);


	strcopy(data.BuffName, sizeof(data.BuffName), "Zeinas Protection");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "ẕ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.85;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	
	strcopy(data.BuffName, sizeof(data.BuffName), "Medusa's Teslar");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "Ṯ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	data.DamageTakenMulti 			= 0.25;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 0.35;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0;
	data.SlotPriority				= 20;
	HighTeslarIndex = StatusEffect_AddGlobal(data);

	
	strcopy(data.BuffName, sizeof(data.BuffName), "Zilius Prime Technology");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "ö");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.AttackspeedBuff			= (1.0 / 1.2);
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	data.Blank();
	strcopy(data.BuffName, sizeof(data.BuffName), "Const2 Scaling For Enemy Base Nerf");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	data.Positive 					= false;
	data.DamageTakenMulti 			= 0.1;
	data.DamageDealMulti			= 0.1;
	data.OnTakeDamage_TakenFunc 	= Const2_Nerf_DamageScalingtaken;
	data.OnTakeDamage_DealFunc 		= Const2_Nerf_DamageScalingdeal;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.ElementalLogic				= true;
	StatusEffect_AddGlobal(data);
}

float Const2_Nerf_DamageScalingtaken(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype, float basedamage, float DamageBuffExtraScaling)
{
	//look at how many enemies are left alive, and then scale off that
	float ValueDo;
	int AliveAssume = CountPlayersOnRed(0, true);
	if(AliveAssume > 14)
		AliveAssume = 14;

	ValueDo = float(AliveAssume) / 14.0;

	float resist = ValueDo;
	if(resist >= 1.0)
	{
		resist = 1.0;
	}
	resist -= 1.0;
	resist *= -1.0;
	resist *= 3.0;
	return (basedamage * resist);
}

float Const2_Nerf_DamageScalingdeal(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype)
{
	float ValueDo;
	int AliveAssume = CountPlayersOnRed(0, true);
	if(AliveAssume > 8)
		AliveAssume = 8;

	ValueDo = float(AliveAssume) / 8.0;

	if(ValueDo <= 0.35)
		ValueDo = 0.35;

	float resist = ValueDo;
	return resist;
}

static void HomebaseMoenmtum_Timer(int entity, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	float maxhealth = float(ReturnEntityMaxHealth(entity));
	HealEntityGlobal(entity, entity, maxhealth / 10.0, 1.0, 0.0, HEAL_ABSOLUTE);
}

void StatusEffects_BubbleWand1()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Soggy");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "Ԅ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= 0.95;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 10; //0 means ignored
	data.SlotPriority				= 1; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Soggiest");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "Ԇ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= 0.93;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 10; //0 means ignored
	data.SlotPriority				= 2; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
}

int StatusIdDepthPerceptionOwner;

int StatusIdDepthPerceptionOwnerFunc()
{
	return StatusIdDepthPerceptionOwner;
}
int StatusIdDepthPerception;
void StatusEffects_BubbleWand2()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Bubble Frenzy");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "Ꞗ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	data.ElementalLogic				= true;
	//-0.5
//	data.LinkedStatusEffect 		= StatusEffect_AddBlank();
//	data.LinkedStatusEffectNPC 		= StatusEffect_AddBlank();
//	data.AttackspeedBuff			= 0.5;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Trigger Finger");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "ḟ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	data.ElementalLogic				= true;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Trigger Finger Hidden");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= 0.85;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	data.ElementalLogic				= true;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Depth Percieve");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	data.ElementalLogic				= true; //shouldnt be removed.
	StatusIdDepthPerceptionOwner = StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Depth Percepted");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	data.ElementalLogic				= true; //shouldnt be removed.
	data.OnBuffEndOrDeleted			= DepthPerceptionOnRemove;
	StatusIdDepthPerception = StatusEffect_AddGlobal(data);
	
}


stock void StatusEffects_AddDepthPerception_Glow(int victim)
{
	if(!E_AL_StatusEffects[victim])
		return;

	static StatusEffect Apply_MasterStatusEffect;
	static E_StatusEffect Apply_StatusEffect;
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(StatusIdDepthPerception , E_StatusEffect::BuffIndex);
	if(ArrayPosition == -1) //we dont have this buff.
		return;

	E_AL_StatusEffects[victim].GetArray(ArrayPosition, Apply_StatusEffect);
	AL_StatusEffects.GetArray(Apply_StatusEffect.BuffIndex, Apply_MasterStatusEffect);
	if(Apply_StatusEffect.TimeUntillOver < GetGameTime())
	{
		return;
	}
	//Add a new glow if we dont have one.
	if(IsValidEntity(Apply_StatusEffect.WearableUse))
		return;

	int GlowEffectAm;
//	GlowEffectAm = TF2_CreateGlow(victim, true);
	int ModelIndex = GetEntProp(victim, Prop_Send, "m_nModelIndex");
	char model[PLATFORM_MAX_PATH];
	ModelIndexToString(ModelIndex, model, PLATFORM_MAX_PATH);
	GlowEffectAm = TF2_CreateGlow_White(model, victim, GetEntPropFloat(victim, Prop_Send, "m_flModelScale"));
	SetVariantColor(view_as<int>({255, 255, 255, 200}));
	AcceptEntityInput(GlowEffectAm, "SetGlowColor");
	i_OwnerEntityEnvLaser[GlowEffectAm] = EntIndexToEntRef(victim); //needed as we cannot get owner.
	SDKHook(GlowEffectAm, SDKHook_SetTransmit, DepthPerceptionGlowDo_Transmit);
	Apply_StatusEffect.WearableUse = EntIndexToEntRef(GlowEffectAm);
	E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
}

stock bool StatusEffects_AddDepthPerception_Glow_IsaOwner(int victim, int owner)
{
	if(!E_AL_StatusEffects[victim])
		return false;

//	static StatusEffect Apply_MasterStatusEffect;
	static E_StatusEffect Apply_StatusEffect;
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(StatusIdDepthPerception , E_StatusEffect::BuffIndex);
	if(ArrayPosition == -1) //we dont have this buff.
		return false;

	E_AL_StatusEffects[victim].GetArray(ArrayPosition, Apply_StatusEffect);
	return Apply_StatusEffect.TotalOwners[owner];
}
stock void StatusEffects_AddDepthPerception_UseUpMark(int victim, int owner)
{
	if(!E_AL_StatusEffects[victim])
		return;

//	static StatusEffect Apply_MasterStatusEffect;
	static E_StatusEffect Apply_StatusEffect;
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(StatusIdDepthPerception , E_StatusEffect::BuffIndex);
	if(ArrayPosition == -1) //we dont have this buff.
		return;

	E_AL_StatusEffects[victim].GetArray(ArrayPosition, Apply_StatusEffect);
	Apply_StatusEffect.TotalOwners[owner] = false;
	E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
	//gone.
}
public Action DepthPerceptionGlowDo_Transmit(int entity, int client)
{
	if(client <= 0 || client > MaxClients)
		return Plugin_Continue; //dont do anything.

	if(!HasSpecificBuff(client, "", StatusIdDepthPerceptionOwner))
		return Plugin_Stop;
	//the owner itself does not have this buff, do not render.
	int OwnerAm = EntRefToEntIndex(i_OwnerEntityEnvLaser[entity]);
	if(OwnerAm < 0)
	{
		RemoveEntity(entity);
		//bye bye, our owner does not exist no more.
		return Plugin_Stop;
	}
	if(!StatusEffects_AddDepthPerception_Glow_IsaOwner(OwnerAm, client))
		return Plugin_Stop;
	//we are not the owner.

	return Plugin_Continue;
	//Render for client if possible.
}

void DepthPerceptionOnRemove(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(!IsValidEntity(Apply_StatusEffect.WearableUse))
		return;

	RemoveEntity(Apply_StatusEffect.WearableUse);
}
void StatusEffects_Plasm()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Plasmatized Lethalitation");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "Ի");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	
	strcopy(data.BuffName, sizeof(data.BuffName), "Plasma Heal Prevent");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Plasmatic Rampage");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "Ϙ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.70;
	data.DamageDealMulti			= 0.30;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.AttackspeedBuff			= (1.0 / 1.3);
	StatusEffect_AddGlobal(data);


	data.AttackspeedBuff = 0.0;

	strcopy(data.BuffName, sizeof(data.BuffName), "Plasmic Layering I");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "ϥ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.90;
	data.DamageDealMulti			= 0.15;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 15; //0 means ignored
	data.SlotPriority				= 1; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	strcopy(data.BuffName, sizeof(data.BuffName), "Plasmic Layering II");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "Ϥ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.85;
	data.DamageDealMulti			= 0.25;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 15; //0 means ignored
	data.SlotPriority				= 2; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
}

void StatusEffects_Challenger()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Challenger");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⸸");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
}

stock void StatusEffects_SetCustomValue(int victim, float NewBuffValue, int Index)
{
	if(!E_AL_StatusEffects[victim])
		return;

	static StatusEffect Apply_MasterStatusEffect;
	static E_StatusEffect Apply_StatusEffect;
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(Index , E_StatusEffect::BuffIndex);
	if(ArrayPosition != -1)
	{
		E_AL_StatusEffects[victim].GetArray(ArrayPosition, Apply_StatusEffect);
		AL_StatusEffects.GetArray(Apply_StatusEffect.BuffIndex, Apply_MasterStatusEffect);
		if(Apply_StatusEffect.TimeUntillOver >= GetGameTime())
		{
			//We always set it instantly.
			Apply_StatusEffect.DataForUse = NewBuffValue;
			E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
		}
	}
	
}

stock float Status_Effects_GetCustomValue(int victim, int Index)
{
	float BuffValuereturn = 1.0;
	if(!E_AL_StatusEffects[victim])
		return BuffValuereturn;

	static StatusEffect Apply_MasterStatusEffect;
	static E_StatusEffect Apply_StatusEffect;
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(Index , E_StatusEffect::BuffIndex);
	if(ArrayPosition != -1)
	{
		E_AL_StatusEffects[victim].GetArray(ArrayPosition, Apply_StatusEffect);
		AL_StatusEffects.GetArray(Apply_StatusEffect.BuffIndex, Apply_MasterStatusEffect);
		if(Apply_StatusEffect.TimeUntillOver >= GetGameTime())
		{
			BuffValuereturn = Apply_StatusEffect.DataForUse;
			//add scaling?
			if(Apply_StatusEffect.TotalOwners[victim])
			{
				BuffValuereturn = Apply_StatusEffect.DataForUse;
				//We are the owner, get full buff instead.
			}
			E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
		}
	}
	

	return BuffValuereturn;
}


void StatusEffects_Modifiers()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Dimensional Turbulence");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "DT");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 1.2;
	data.AttackspeedBuff			= (1.0 / 2.0);
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false; //lol why was it on yes
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
}

void StatusEffects_Explainelemental()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Elemental Damage");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⛛");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Void Elemental Damage");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), " ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Chaos Elemental Damage");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), " ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Chaos Elemental Damage High");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), " ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Necrosis Elemental Damage");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), " ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Corruption Elemental Damage");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), " ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Nervous Impairment Elemental Damage");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), " ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Plasmic Elemental Damage");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), " ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Overmana Overload");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), " ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Mana Overflow");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), " ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Wrench Building");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), " ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Barracks Building Explain");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), " ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Upgradeable Building Explain");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), " ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Explain Building Cash");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), " ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);

	
	strcopy(data.BuffName, sizeof(data.BuffName), "Explain Dungeon Do");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), " ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Warped Elemental Damage");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "ʬ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Warped");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= 0.0;
	data.MovementspeedModif			= -1.0;
	data.ElementalLogic				= true;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	data.OnBuffStarted				= Warped_Start;
	data.OnBuffEndOrDeleted			= Warped_End;
	data.OnTakeDamage_DealFunc 		= Warped_DamageFunc;
	data.TimerRepeatCall_Func 		= Warped_FuncTimer;
	StatusEffect_AddGlobal(data);

	
	strcopy(data.BuffName, sizeof(data.BuffName), "Warped Elemental End");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.ElementalLogic				= true;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	data.OnBuffStarted			= INVALID_FUNCTION;
	data.OnBuffEndOrDeleted			= Warped_End_Death;
	data.OnTakeDamage_DealFunc 		= INVALID_FUNCTION;
	data.TimerRepeatCall_Func 		= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);
}

static const char g_IdleCreepSound[][] = {
	"vo/mvm/norm/pyro_mvm_jeers01.mp3",
	"vo/mvm/norm/pyro_mvm_jeers02.mp3",
};
static const char g_MarkSoundUmbral[][] = {
	"ui/hitsound_vortex1.wav",
};
static void Warped_FuncTimer(int entity, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
#if defined ZR
	float ratio = Elemental_DamageRatio(entity, Element_Warped);
	if(ratio < 0.0)
		ratio = 0.0;
	
	if(ratio >= 1.0)
		ratio = 1.0;
	//Extreamly creepy sound
	//prevent passive talk, mostly.
	CClotBody npc = view_as<CClotBody>(entity);
	npc.m_flNextIdleSound = FAR_FUTURE;
	float SoundLoudness = ratio;
	if(entity <= MaxClients)
	{
		if(SoundLoudness > 0.3)
			SoundLoudness = 0.3;
	}
	else
	{

		if(SoundLoudness < 0.7)
			SoundLoudness = 0.7;
	}
		
	EmitSoundToAll(g_IdleCreepSound[GetRandomInt(0, sizeof(g_IdleCreepSound) - 1)], entity, SNDCHAN_ITEM, NORMAL_ZOMBIE_SOUNDLEVEL, _, SoundLoudness, GetRandomInt(40, 45));
	if(entity <= MaxClients)
	{
		float sub = RemoveExtraHealth(WeaponClass[entity], 0.1);
		float nerfHealth = (Attributes_Get(entity, 125) - sub);

		float baseHealth = ReturnEntityMaxHealth(entity) - nerfHealth;
		nerfHealth = -baseHealth * 0.8 * ratio;

		Attributes_Set(entity, 125, (nerfHealth + sub));
	}
	else if(ratio > 0.0/* && GetTeam(entity) != TFTeam_Red*/)
	{
		int attacker = entity;
		
		for(int i; i < sizeof(Apply_StatusEffect.TotalOwners); i++)
		{
			if(i != entity && Apply_StatusEffect.TotalOwners[i])
			{
				attacker = i;
				break;
			}
		}

		Elemental_AddWarpedDamage(entity, attacker, RoundFloat(ReturnEntityMaxHealth(entity) * 0.027), false, _, true);
		if(!Citizen_IsIt(entity) && !IsBarrackTroop(entity))
			if(f_AttackSpeedNpcIncrease[entity] > 0.2)
				f_AttackSpeedNpcIncrease[entity] *= 0.979;
	}

	if(!ratio)
	{
		Apply_StatusEffect.TimeUntillOver = 0.0;
		int ArrayPosition = E_AL_StatusEffects[entity].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
		E_AL_StatusEffects[entity].SetArray(ArrayPosition, Apply_StatusEffect);
	}
#endif
}
static float Warped_DamageFunc(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype, float basedamage, float DamageBuffExtraScaling)
{
#if defined ZR
	if(attacker <= MaxClients)
		return (basedamage * Elemental_DamageRatio(attacker, Element_Warped));
	
#endif
	return 0.0;
}
static void Warped_Start(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(!b_ThisWasAnNpc[victim])
		return;
	
	if(IsValidEntity(Apply_StatusEffect.WearableUse))
		return;

	float flPos[3];
	GetEntPropVector(victim, Prop_Data, "m_vecAbsOrigin", flPos);
	int ParticleEffect = ParticleEffectAt_Parent(flPos, "utaunt_constellations_blue_cloud", victim, "", {0.0,0.0,0.0});
	
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	Apply_StatusEffect.WearableUse = EntIndexToEntRef(ParticleEffect);
	E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
}
static void Warped_End_Death(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(Apply_StatusEffect.DataForUse != 0.0)
		return;

	float WorldSpaceVec[3]; WorldSpaceCenter(victim, WorldSpaceVec);
	TE_Particle("spell_batball_impact_blue", WorldSpaceVec, NULL_VECTOR, {0.0,0.0,0.0}, -1, _, _, _, _, _, _, _, _, _, 0.0);
	EmitSoundToAll("weapons/bottle_break.wav", victim, SNDCHAN_STATIC, 80, _, 1.0, 100);
	
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	Apply_StatusEffect.DataForUse = 1.0;
	E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
}
static void Warped_End(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(!IsValidEntity(Apply_StatusEffect.WearableUse))
		return;
	RemoveEntity(Apply_StatusEffect.WearableUse);
}

int PrimalFearIndex;
void StatusEffects_Purge()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Purging Intention");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "☠");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.ElementalLogic				= true;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Aimbot");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "A");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.ElementalLogic				= true;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Primal Fear");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⚠");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.ElementalLogic				= true;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.OnTakeDamage_TakenFunc 	= PrimalFear_Func;
	data.TimerRepeatCall_Func 		= PrimalFear_FuncTimer;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	PrimalFearIndex = StatusEffect_AddGlobal(data);

	//This is used to determine when it allows to cool down primal fear!
	strcopy(data.BuffName, sizeof(data.BuffName), "Primal Fear Hide");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.ElementalLogic				= true;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.OnTakeDamage_TakenFunc 	= INVALID_FUNCTION;
	data.TimerRepeatCall_Func 		= INVALID_FUNCTION;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);
}


void PrimalFear_FuncTimer(int entity, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(HasSpecificBuff(entity, "Primal Fear Hide"))
		return;
	NpcStats_PrimalFearChange(entity, -0.05);
}

float PrimalFear_Func(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype, float basedamage, float DamageBuffExtraScaling)
{
	return (basedamage * (Apply_StatusEffect.DataForUse));
}

stock void NpcStats_PrimalFearChange(int victim, float AddBuff)
{
	if(!E_AL_StatusEffects[victim])
		return;

	static StatusEffect Apply_MasterStatusEffect;
	static E_StatusEffect Apply_StatusEffect;
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(PrimalFearIndex , E_StatusEffect::BuffIndex);
	if(ArrayPosition != -1)
	{
		E_AL_StatusEffects[victim].GetArray(ArrayPosition, Apply_StatusEffect);
		AL_StatusEffects.GetArray(Apply_StatusEffect.BuffIndex, Apply_MasterStatusEffect);
		if(Apply_StatusEffect.TimeUntillOver >= GetGameTime())
		{
			float NewBuffValue = Apply_StatusEffect.DataForUse;
			NewBuffValue += AddBuff;

			if(NewBuffValue >= 1.0)
				NewBuffValue = 1.0;
			else if(NewBuffValue <= 0.0)
			{
				//if its 0, or less
				RemoveSpecificBuff(victim, "Primal Fear");
				return;
			}
			
			Apply_StatusEffect.DataForUse = NewBuffValue;
			E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
		}
	}
	
}

void StatusEffects_XenoLab()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Xeno's Territory");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "Ӂ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.75;
	data.DamageDealMulti			= 0.25;
	data.MovementspeedModif			= 1.15;
	data.AttackspeedBuff			= (1.0 / 1.25);
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Corrupted Godly Power");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "¶");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.85;
	data.DamageDealMulti			= 0.1;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= (1.0 / 1.05);
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
}

void WeakeningCompoundStart(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	//not an npc, ignore.
	if(!b_ThisWasAnNpc[victim])
		return;
	
	SetEntityRenderColor_NpcAll(victim, 2.0, 2.0, 0.25);
}
void WeakeningCompoundEnd(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	//not an npc, ignore.
	if(!b_ThisWasAnNpc[victim])
		return;

	SetEntityRenderColor_NpcAll(victim, 0.5, 0.5, 4.0);
}


#if defined ZR
void StatusEffects_Rogue3()
{
	StatusEffect data;
	data.Blank();
	strcopy(data.BuffName, sizeof(data.BuffName), "Fisticuffs");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	data.Positive 					= false;
	data.Slot					= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	
	data.Blank();
	strcopy(data.BuffName, sizeof(data.BuffName), "Kolum's View");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "ꝃ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	data.Positive 					= false;
	data.ElementalLogic				= true;
	data.OnBuffStarted				= KolumView_Start;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	data.Blank();
	strcopy(data.BuffName, sizeof(data.BuffName), "Umbral Grace");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "₲");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	data.Positive 					= true;
	data.DamageTakenMulti 			= 0.75;
	data.DamageDealMulti			= 0.85;
	data.TimerRepeatCall_Func 		= UmbralGrace_Timer;
	data.OnBuffStarted				= UmbralGrace_Start;
	data.OnBuffEndOrDeleted			= UmbralGrace_End;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);


	data.Blank();
	strcopy(data.BuffName, sizeof(data.BuffName), "Brightening Light");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "Br");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	data.Positive 					= true;
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.AttackspeedBuff			= (1.0 / 1.35);
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	data.Blank();
	strcopy(data.BuffName, sizeof(data.BuffName), "Revival Stim");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "RS");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	data.Positive 					= true;
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 1.15;
	data.MovementspeedModifPlayer	= 1.15;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	
	data.Blank();
	strcopy(data.BuffName, sizeof(data.BuffName), "Umbral Grace Debuff");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	data.Positive 					= false;
	data.AttackspeedBuff			= 1.15;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	data.Blank();
	strcopy(data.BuffName, sizeof(data.BuffName), "Void Afflicted");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "Ɣ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Void");
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.75;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.OnBuffStarted				= VoidAffliction_Start;
	data.OnBuffEndOrDeleted			= VoidAffliction_End;
	data.OnTakeDamage_PostAttacker	= VoidAffliction_TakeDamageAttackerPost;
	ShrinkingStatusEffectIndex = StatusEffect_AddGlobal(data);
	
	data.Blank();
	strcopy(data.BuffName, sizeof(data.BuffName), "Ultra Rapid Fire");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "URF");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 1.25;
	data.AttackspeedBuff			= (1.0 / 1.4);
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
}


void UmbralGrace_Timer(int entity, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(entity <= MaxClients)
	{
		if(Armor_Charge[entity] >= 0)
			return;

		GiveArmorViaPercentage(entity, 0.025, 1.0, _, true);
	}
	else
	{
		if(!b_ThisWasAnNpc[entity])
			return;
		
		
		for(int i; i < Element_MAX; i++) // Remove all elementals except Plasma 
		{
			Elemental_RemoveDamage(entity, i, RoundToNearest(float(Elemental_TriggerDamage(entity, i)) * 0.025));
		}
	}
}
static void UmbralGrace_Start(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(!(b_ThisWasAnNpc[victim] || victim <= MaxClients))
		return;
	
	if(IsValidEntity(Apply_StatusEffect.WearableUse))
		return;

	float flPos[3];
	GetEntPropVector(victim, Prop_Data, "m_vecAbsOrigin", flPos);
	int ParticleEffect = ParticleEffectAt_Parent(flPos, "utaunt_treespiral_blue_glow", victim, "", {0.0,0.0,0.0});
	
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	Apply_StatusEffect.WearableUse = EntIndexToEntRef(ParticleEffect);
	E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
}

static void KolumView_Start(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(victim > MaxClients)
		return;

	EmitSoundToClient(victim, g_MarkSoundUmbral[GetRandomInt(0, sizeof(g_MarkSoundUmbral) - 1)], victim, SNDCHAN_STATIC, _, _, 1.0, 20);
	EmitSoundToClient(victim, g_MarkSoundUmbral[GetRandomInt(0, sizeof(g_MarkSoundUmbral) - 1)], victim, SNDCHAN_STATIC, _, _, 1.0, 20);
}
static void UmbralGrace_End(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(!IsValidEntity(Apply_StatusEffect.WearableUse))
		return;
	RemoveEntity(Apply_StatusEffect.WearableUse);
}

#endif



void StatusEffects_GamemodeMadnessSZF()
{
	StatusEffect data;
	data.Blank();
	strcopy(data.BuffName, sizeof(data.BuffName), "Damage Scaling");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	data.Positive 					= false;
	data.DamageTakenMulti 			= 0.1;
	data.DamageDealMulti			= 0.1;
	data.OnTakeDamage_TakenFunc 	= SZF_DamageScalingtaken;
	data.OnTakeDamage_DealFunc 		= SZF_DamageScalingdeal;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
}

float SZF_DamageScalingtaken(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype, float basedamage, float DamageBuffExtraScaling)
{
	//look at how many enemies are left alive, and then scale off tha
	float ValueDo;
	int AliveAssume = CountPlayersOnRed(2);
	if(AliveAssume > 14)
		AliveAssume = 14;
	ValueDo = float(AliveAssume) / float(CountPlayersOnRed(0));
	float resist = ValueDo;
	if(resist >= 1.0)
	{
		resist = 1.0;
	}
	resist -= 1.0;
	resist *= -1.0;
	resist *= 10.0;
	return (basedamage * resist);
}

float SZF_DamageScalingdeal(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype)
{
	float ValueDo;
	int AliveAssume = CountPlayersOnRed(2);
	if(AliveAssume > 14)
		AliveAssume = 14;
	ValueDo = float(AliveAssume) / float(CountPlayersOnRed(0));
	float resist = ValueDo;
	return resist;
}


void VoidAffliction_Start(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	//not an npc, ignore.
	if(!b_ThisWasAnNpc[victim])
		return;
	
	CClotBody npc = view_as<CClotBody>(victim);
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	Apply_StatusEffect.DataForUse = float(npc.m_iBleedType);
	E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
	npc.m_iBleedType = BLEEDTYPE_VOID;
	SetEntityRenderColor_NpcAll(victim, 1.25, 0.25, 1.25);
}
void VoidAffliction_End(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	//not an npc, ignore.
	if(!IsValidEntity(victim))
		return;
		
	if(!b_ThisWasAnNpc[victim])
		return;

	CClotBody npc = view_as<CClotBody>(victim);
	npc.m_iBleedType = RoundToNearest(Apply_StatusEffect.DataForUse);
	SetEntityRenderColor_NpcAll(victim, (1.0 / 1.25), (1.0 / 0.25), (1.0 / 1.25));
}


void VoidAffliction_TakeDamageAttackerPost(int attacker, int victim, float damage, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype)
{
#if defined ZR
	if(attacker == victim)
		return;
		
	Elemental_AddVoidDamage(victim, attacker, RoundToNearest(damage * 3.0), true, true);
#endif
}





static void UnstableUmbralRift_StartOnce(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(victim <= MaxClients)
		i_Client_Gravity[victim] /= 2;
}

static void UnstableUmbralRift_End(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(victim <= MaxClients)
		i_Client_Gravity[victim] *= 2;
}




void StatusEffects_Construction2()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Chaos Demon Possession");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "CD");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.35;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 1.15;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	//-0.5
	data.OnBuffStarted				= ChaosDemonInfultration_StartOnce;
	data.OnBuffEndOrDeleted			= ChaosDemonInfultration_End;
	data.AttackspeedBuff			= (1.0 / 1.5);
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Hitman On you");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	data.ElementalLogic				= true;
	//-0.5
	data.OnBuffStarted				= INVALID_FUNCTION;
	data.OnBuffEndOrDeleted			= INVALID_FUNCTION;
	data.AttackspeedBuff			= -1.0;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Recently Healed Supplies");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	data.ElementalLogic				= true;
	//-0.5
	data.OnBuffStarted				= INVALID_FUNCTION;
	data.OnBuffEndOrDeleted			= INVALID_FUNCTION;
	data.AttackspeedBuff			= -1.0;
	StatusEffect_AddGlobal(data);
}

static void ChaosDemonInfultration_StartOnce(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(IsValidEntity(Apply_StatusEffect.WearableUse))
		return;
	if(IsValidEntity(Apply_StatusEffect.WearableUse2))
		return;

	CClotBody npc = view_as<CClotBody>(victim);

	float maxhealth = float(ReturnEntityMaxHealth(victim));
	HealEntityGlobal(victim, victim, maxhealth, 1.0, 0.0, HEAL_SELFHEAL);
	float flPos[3];
	float flAng[3];
	npc.GetAttachment("head", flPos, flAng);
	int ParticleEffect_1 = ParticleEffectAt_Parent(flPos, "unusual_smoking", victim, "head", {10.0,0.0,-10.0});
	int ParticleEffect_2 = ParticleEffectAt_Parent(flPos, "unusual_psychic_eye_white_glow", victim, "head", {10.0,0.0,-25.0});

	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	Apply_StatusEffect.WearableUse = EntIndexToEntRef(ParticleEffect_1);
	Apply_StatusEffect.WearableUse2 = EntIndexToEntRef(ParticleEffect_2);
	E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
}

static void ChaosDemonInfultration_End(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(IsValidEntity(Apply_StatusEffect.WearableUse))
	{
		RemoveEntity(Apply_StatusEffect.WearableUse);
	}
	if(IsValidEntity(Apply_StatusEffect.WearableUse2))
	{
		RemoveEntity(Apply_StatusEffect.WearableUse2);
	}
}



void StatusEffects_AllyInvulnDebuffs()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Bob Debuff");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⸗");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.15;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Bob Debuff Enrage");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⸗⸗");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.25;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
}


static const char g_SuckEnemiesIn[][] = {
	"weapons/cow_mangler_explosion_normal_04.wav",
	"weapons/cow_mangler_explosion_normal_05.wav",
	"weapons/cow_mangler_explosion_normal_06.wav",
};

void StatusEffects_Construct2_EnemyModifs()
{
	PrecacheSoundArray(g_SuckEnemiesIn);
	PrecacheModel("models/player/items/pyro/pyro_hat.mdl");
	PrecacheModel("models/weapons/c_models/c_lollichop/c_lollichop.mdl");
	PrecacheModel("models/props_medical/street_sign002.mdl");
	
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "The Haste");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Haste");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 1.1;
	data.AttackspeedBuff			= (1.0 / 2.0);
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= Const2Modifs_Haste_Start;
	data.OnBuffEndOrDeleted			= Const2Modifs_Haste_End;
	StatusEffect_AddGlobal(data);

	
	strcopy(data.BuffName, sizeof(data.BuffName), "The Big");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Big");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= Const2Modifs_Big_Start;
	data.OnBuffEndOrDeleted			= Const2Modifs_Big_End;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "The Strong");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Strong");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= 1.75;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= Const2Modifs_Strong_Start;
	data.OnBuffEndOrDeleted			= Const2Modifs_Strong_End;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "The Tiny");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Tiny");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 0.5;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= Const2Modifs_Tiny_Start;
	data.OnBuffEndOrDeleted			= Const2Modifs_Tiny_End;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "The Bleeder");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Bleeder");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= Const2Modifs_Bleeder_Start;
	data.OnBuffEndOrDeleted			= Const2Modifs_Bleeder_End;
	data.OnTakeDamage_PostAttacker	= Const2Modifs_Bleeder_TakeDamageAttackerPost;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "The Vampire");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Vampire");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= Const2Modifs_Vampire_Start;
	data.OnBuffEndOrDeleted			= Const2Modifs_Vampire_End;
	data.OnTakeDamage_PostAttacker	= Const2Modifs_Vampire_TakeDamageAttackerPost;
	StatusEffect_AddGlobal(data);
	
	data.OnTakeDamage_PostAttacker	= INVALID_FUNCTION;

	strcopy(data.BuffName, sizeof(data.BuffName), "The Anti Sea");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Anti Sea");
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= Const2Modifs_AntiSea_Start;
	data.OnBuffEndOrDeleted			= Const2Modifs_AntiSea_End;
	data.OnTakeDamage_TakenFunc 	= AntiSea_DamageTakenFunc;
	StatusEffect_AddGlobal(data);

	data.OnTakeDamage_TakenFunc 	= INVALID_FUNCTION;

	strcopy(data.BuffName, sizeof(data.BuffName), "The Sprayer");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Sprayer");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= INVALID_FUNCTION;
	data.OnBuffEndOrDeleted			= INVALID_FUNCTION;
	data.TimerRepeatCall_Func 		= Const2_Sprayer_Timer;
	StatusEffect_AddGlobal(data);

	
	strcopy(data.BuffName, sizeof(data.BuffName), "The Gravitational");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Gravitational");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0; 
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= INVALID_FUNCTION;
	data.OnBuffEndOrDeleted			= INVALID_FUNCTION;
	data.TimerRepeatCall_Func 		= Const2_Gravitational_Timer;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "1 UP");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "1 UP");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= Const2_1UpStart;
	data.OnBuffEndOrDeleted			= Const2_1UpEnd;
	data.TimerRepeatCall_Func 		= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Regenerating");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Regenerating");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= INVALID_FUNCTION;
	data.OnBuffEndOrDeleted			= INVALID_FUNCTION;
	data.TimerRepeatCall_Func 		= Const2_SefHeal_Timer;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Armoring Prefix");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Armoring");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= INVALID_FUNCTION;
	data.OnBuffEndOrDeleted			= INVALID_FUNCTION;
	data.TimerRepeatCall_Func 		= Const2_Armoring_Timer;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Laggy");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Laggy");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= INVALID_FUNCTION;
	data.OnBuffEndOrDeleted			= INVALID_FUNCTION;
	data.TimerRepeatCall_Func 		= Const2_Laggy_Timer;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Laggy Debuff 1");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 0.99;
	data.AttackspeedBuff			= 1.35;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= INVALID_FUNCTION;
	data.OnBuffEndOrDeleted			= INVALID_FUNCTION;
	data.TimerRepeatCall_Func 		= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Laggy Debuff 2");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= INVALID_FUNCTION;
	data.OnBuffEndOrDeleted			= INVALID_FUNCTION;
	data.TimerRepeatCall_Func 		= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Laggy Buff");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 1.5;
	data.AttackspeedBuff			= (1.0 / 4.0);
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= INVALID_FUNCTION;
	data.OnBuffEndOrDeleted			= INVALID_FUNCTION;
	data.TimerRepeatCall_Func 		= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Verde");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Verde");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= Const2Modifs_Verde_Start;
	data.OnBuffEndOrDeleted			= Const2Modifs_Verde_End;
	data.TimerRepeatCall_Func 		= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "The First");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "TF"); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "The First");
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.6;
	data.DamageDealMulti			= 0.7;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= (1.0 / 1.5);
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= INVALID_FUNCTION;
	data.OnBuffEndOrDeleted			= INVALID_FUNCTION;
	data.TimerRepeatCall_Func 		= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);

	
	strcopy(data.BuffName, sizeof(data.BuffName), "Xeno Infection Buff");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Xeno");
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.65;
	data.DamageDealMulti			= 0.4;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= (1.0 / 0.9);
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= Const2Modifs_Xeno_Start;
	data.OnBuffEndOrDeleted			= Const2Modifs_Xeno_End;
	data.TimerRepeatCall_Func 		= Const2_XenoHeal;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Xeno Infection Buff Only");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.65;
	data.DamageDealMulti			= 0.4;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= (1.0 / 0.9);
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= Const2Modifs_Xeno_Start_Already;
	data.OnBuffEndOrDeleted			= INVALID_FUNCTION;
	data.TimerRepeatCall_Func 		= Const2_XenoHeal;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Perfected Instinct");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Perfected Instinct");
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.75;
	data.DamageDealMulti			= 0.4;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= (1.0 / 1.5);
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnTakeDamage_TakenFunc 	= Perfected_Instinct_Dodge;
	data.OnBuffStarted				= Perfected_Instinct_Give;
	data.OnBuffEndOrDeleted			= Perfected_InstinctEnd;
	data.TimerRepeatCall_Func 		= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Perfected Instinct Speed");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 3.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnTakeDamage_TakenFunc 	= INVALID_FUNCTION;
	data.OnBuffStarted				= INVALID_FUNCTION;
	data.OnBuffEndOrDeleted			= INVALID_FUNCTION;
	data.TimerRepeatCall_Func 		= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);

	
	strcopy(data.BuffName, sizeof(data.BuffName), "Motivating Prefix");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Motivating");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnTakeDamage_TakenFunc 	= INVALID_FUNCTION;
	data.OnBuffStarted				= INVALID_FUNCTION;
	data.OnBuffEndOrDeleted			= INVALID_FUNCTION;
	data.TimerRepeatCall_Func 		= Const2_Motivation_Do;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Invisible Prefix");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Invisible");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= Const2Modifs_Paranormal_Start;
	data.OnBuffEndOrDeleted			= INVALID_FUNCTION;
	data.TimerRepeatCall_Func 		= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Asexual Prefix");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Asexual");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= INVALID_FUNCTION;
	data.OnBuffEndOrDeleted			= Const2Modifs_Asexual_End;
	data.TimerRepeatCall_Func 		= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Glug Infested Prefix");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Glug Infested");
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= Const2Modifs_Glug_Start;
	data.OnBuffEndOrDeleted			= Const2Modifs_Glug_End;
	data.OnTakeDamage_TakenFunc 	= Glug_TakeDamage_Spread;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Explosive Prefix");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Explosive");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= Const2Modifs_Explosive_Start;
	data.OnBuffEndOrDeleted			= Const2Modifs_Explosive_End;
	data.OnTakeDamage_TakenFunc 	= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Stalker Prefix");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Stalker");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= 5.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= Const2Modifs_Stalker_Start;
	data.OnBuffEndOrDeleted			= Const2Modifs_Stalker_End;
	data.TimerRepeatCall_Func 		= Const2Modifs_Stalker_Think;
	data.OnTakeDamage_TakenFunc 	= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Stalker Prefix Nerf");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 0.85;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= false;
	data.ElementalLogic				= true;
	data.ShouldScaleWithPlayerCount = false;
	data.FullEffectivenessOnBosses	= true;
	data.OnBuffStarted				= INVALID_FUNCTION;
	data.OnBuffEndOrDeleted			= INVALID_FUNCTION;
	data.OnTakeDamage_TakenFunc 	= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);
	data.ElementalLogic				= false;

	
	strcopy(data.BuffName, sizeof(data.BuffName), "Disco Prefix");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Disco");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= Disco_Start;
	data.OnBuffEndOrDeleted			= Perfected_InstinctEnd;
	data.TimerRepeatCall_Func 		= Disco_Timer;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Disco Prefix 2");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= Disco_Start;
	data.OnBuffEndOrDeleted			= Perfected_InstinctEnd;
	data.TimerRepeatCall_Func 		= Disco_Timer;
	StatusEffect_AddGlobal(data);
	
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Toxic Prefix");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Toxic");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= Toxic_Start;
	data.OnBuffEndOrDeleted			= Perfected_InstinctEnd;
	data.TimerRepeatCall_Func 		= Toxic_Think_Do;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Boing Prefix");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Boing");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= INVALID_FUNCTION;
	data.OnBuffEndOrDeleted			= INVALID_FUNCTION;
	data.TimerRepeatCall_Func 		= Boing_Think_Do;
	StatusEffect_AddGlobal(data);
	data.TimerRepeatCall_Func 		= INVALID_FUNCTION;

	
	strcopy(data.BuffName, sizeof(data.BuffName), "Knockback Prefix");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Knockback");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= INVALID_FUNCTION;
	data.OnBuffEndOrDeleted			= INVALID_FUNCTION;
	data.OnTakeDamage_PostAttacker	= Knocback_Prefix_TakeDamageAttackerPost;
	StatusEffect_AddGlobal(data);
	
	data.OnTakeDamage_PostAttacker	= INVALID_FUNCTION;
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Loud Prefix");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Loud");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= INVALID_FUNCTION;
	data.OnBuffEndOrDeleted			= INVALID_FUNCTION;
	data.TimerRepeatCall_Func 		= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Legendary Prefix");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Legendary");
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.0;
	data.DamageDealMulti			= 0.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= Legendary_Prefix_Start;
	data.OnBuffEndOrDeleted			= Perfected_InstinctEnd;
	data.OnTakeDamage_TakenFunc 	= Legendary_Prefix_DamageTakenFunc;
	data.OnTakeDamage_DealFunc 		= Legendary_Prefix_DamageDealFunc;
	StatusEffect_AddGlobal(data);

	data.OnTakeDamage_TakenFunc 	= INVALID_FUNCTION;
	data.OnTakeDamage_DealFunc 		= INVALID_FUNCTION;

	strcopy(data.BuffName, sizeof(data.BuffName), "Ragebaiter Prefix");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Ragebaiter");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= INVALID_FUNCTION;
	data.OnBuffEndOrDeleted			= INVALID_FUNCTION;
	data.TimerRepeatCall_Func 		= Ragebaiter_Think_Do;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Semi Healthy Prefix");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Semi Healthy");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= SemiHealthy_Start;
	data.OnBuffEndOrDeleted			= SemiHealthy_End;
	data.TimerRepeatCall_Func 		= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Fat Prefix");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Fat");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 0.35;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true;
	data.OnBuffStarted				= Const2Modifs_Fat_Start;
	data.OnBuffEndOrDeleted			= Const2Modifs_Fat_End;
	data.TimerRepeatCall_Func 		= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);
	data.ElementalLogic				= false;

	strcopy(data.BuffName, sizeof(data.BuffName), "Modifier+ Prefix");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Modifier+");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= Const2Modifs_Modifier_Start;
	data.OnBuffEndOrDeleted			= INVALID_FUNCTION;
	data.TimerRepeatCall_Func 		= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Steam Happy Prefix");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Steam Happy");
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.35;
	data.DamageDealMulti			= 1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= (1.0 / 2.0);
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= SteamHappy_Prefix_Start;
	data.OnBuffEndOrDeleted			= Perfected_InstinctEnd;
	data.TimerRepeatCall_Func 		= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Quiet Prefix");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Quiet");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= INVALID_FUNCTION;
	data.OnBuffEndOrDeleted			= INVALID_FUNCTION;
	data.TimerRepeatCall_Func 		= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Trampling Prefix");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Trampling");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= INVALID_FUNCTION;
	data.OnBuffEndOrDeleted			= INVALID_FUNCTION;
	data.TimerRepeatCall_Func 		= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Scrambled Prefix");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Scrambled");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= INVALID_FUNCTION;
	data.OnBuffEndOrDeleted			= INVALID_FUNCTION;
	data.TimerRepeatCall_Func 		= ScrambledPrefix_Think;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Indecisive Prefix");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Indecisive");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= IndecisivePrefix_Start;
	data.OnBuffEndOrDeleted			= IndecisivePrefix_End;
	data.TimerRepeatCall_Func 		= IndecisivePrefix_Think;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Depressing Prefix");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ":("); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Depressing");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= DepressingPrefix_Start;
	data.OnBuffEndOrDeleted			= Perfected_InstinctEnd;
	data.TimerRepeatCall_Func 		= DepressingPrefix_Think;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Depressed");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), ":(");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 0.2;
	data.AttackspeedBuff			= 1.3;
	data.MovementspeedModifPlayer	= 0.8;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= INVALID_FUNCTION;
	data.OnBuffEndOrDeleted			= INVALID_FUNCTION;
	data.TimerRepeatCall_Func 		= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Whimsical Prefix");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Whimsical");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.MovementspeedModifPlayer	= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= WhimsicalPrefix_Start;
	data.OnBuffEndOrDeleted			= Perfected_InstinctEnd;
	data.TimerRepeatCall_Func 		= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Party Popper Prefix");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "POP");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "POP"); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Party Popper");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true;
	data.OnBuffStarted				= PartyPopperPrefix_Start;
	data.OnBuffEndOrDeleted			= PartyPopperPrefix_End;
	data.TimerRepeatCall_Func 		= PartyPopperPrefix_Think;
	StatusEffect_AddGlobal(data);
	data.ElementalLogic				= false;

	strcopy(data.BuffName, sizeof(data.BuffName), "Gory Prefix");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Gory");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true;
	data.OnBuffStarted				= INVALID_FUNCTION;
	data.OnBuffEndOrDeleted			= Gore_Prefix_End;
	data.TimerRepeatCall_Func 		= INVALID_FUNCTION
	data.OnTakeDamage_PostVictim	= Gore_TakeDamageAttackerPost;
	StatusEffect_AddGlobal(data);
	data.ElementalLogic				= false;
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Aleph Prefix");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Aleph");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= INVALID_FUNCTION;
	data.OnBuffEndOrDeleted			= AlephPrefix_End;
	data.TimerRepeatCall_Func 		= INVALID_FUNCTION;
	data.OnTakeDamage_PostVictim	= Aleph_TakeDamageAttackerPost;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Aleph All Prefix");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "Red Mist Shin");
	data.DamageTakenMulti 			= 0.6;
	data.DamageDealMulti			= 2.2;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= (1.0 / 1.5);
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Warning Prefix");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "⚠");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnBuffStarted				= WarningPrefix_Start;
	data.OnBuffEndOrDeleted			= Perfected_InstinctEnd;
	data.TimerRepeatCall_Func 		= INVALID_FUNCTION;
	StatusEffect_AddGlobal(data);
}


void Const2Modifs_Haste_Start(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	//not an npc, ignore.
	if(!b_ThisWasAnNpc[victim])
		return;

	SetEntityRenderColor_NpcAll(victim, 1.5, 1.5, 0.25);
}
void Const2Modifs_Haste_End(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	//not an npc, ignore.
	if(!IsValidEntity(victim) || !b_ThisWasAnNpc[victim])
		return;

	SetEntityRenderColor_NpcAll(victim, (1.0 / 1.5), (1.0 / 1.5), (1.0 / 0.25));
}


void Const2Modifs_Big_Start(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	//not an npc, ignore.
	if(!b_ThisWasAnNpc[victim])
		return;

	int maxhealth = ReturnEntityMaxHealth(victim);
	maxhealth *= 2;
	SetEntProp(victim, Prop_Data, "m_iMaxHealth", maxhealth);
	SetEntPropFloat(victim, Prop_Send, "m_flModelScale", GetEntPropFloat(victim, Prop_Send, "m_flModelScale") * 1.25);
}
void Const2Modifs_Big_End(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	//not an npc, ignore.
	if(!IsValidEntity(victim) || !b_ThisWasAnNpc[victim])
		return;

	int maxhealth = ReturnEntityMaxHealth(victim);
	maxhealth /= 2;
	SetEntProp(victim, Prop_Data, "m_iMaxHealth", maxhealth);
	SetEntPropFloat(victim, Prop_Send, "m_flModelScale", GetEntPropFloat(victim, Prop_Send, "m_flModelScale") * (1.0 / 1.25));
}

void Const2Modifs_Strong_Start(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	//not an npc, ignore.
	if(!b_ThisWasAnNpc[victim])
		return;

	SetEntityRenderColor_NpcAll(victim, 1.5, 0.25, 0.25);
}
void Const2Modifs_Strong_End(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	//not an npc, ignore.
	if(!IsValidEntity(victim) || !b_ThisWasAnNpc[victim])
		return;

	SetEntityRenderColor_NpcAll(victim, (1.0 / 1.5), (1.0 / 0.25), (1.0 / 0.25));
}
void Const2Modifs_Tiny_Start(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	//not an npc, ignore.
	if(!b_ThisWasAnNpc[victim])
		return;

	SetEntPropFloat(victim, Prop_Send, "m_flModelScale", GetEntPropFloat(victim, Prop_Send, "m_flModelScale") * 0.25);
}
void Const2Modifs_Tiny_End(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	//not an npc, ignore.
	if(!IsValidEntity(victim) || !b_ThisWasAnNpc[victim])
		return;

	SetEntPropFloat(victim, Prop_Send, "m_flModelScale", GetEntPropFloat(victim, Prop_Send, "m_flModelScale") * (1.0 / 0.25));
}

void Const2Modifs_Bleeder_Start(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	//not an npc, ignore.
	if(!b_ThisWasAnNpc[victim])
		return;

	SetEntityRenderColor_NpcAll(victim, 1.25, 0.5, 0.5);
}
void Const2Modifs_Bleeder_End(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	//not an npc, ignore.
	if(!IsValidEntity(victim) || !b_ThisWasAnNpc[victim])
		return;

	SetEntityRenderColor_NpcAll(victim, (1.0 / 1.25), (1.0 / 0.5), (1.0 / 0.5));
}


void Const2Modifs_Bleeder_TakeDamageAttackerPost(int attacker, int victim, float damage, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype)
{
	if(attacker == victim)
		return;
		
	if(damagetype & DMG_TRUEDAMAGE)
		return;
		
	StartBleedingTimer(victim, attacker,damage * 0.125, 8, -1, DMG_TRUEDAMAGE, 0);
}



void Const2Modifs_Vampire_Start(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	//not an npc, ignore.
	if(!b_ThisWasAnNpc[victim])
		return;

	SetEntityRenderColor_NpcAll(victim, 1.35, 0.75, 0.75);
}
void Const2Modifs_Vampire_End(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	//not an npc, ignore.
	if(!IsValidEntity(victim) || !b_ThisWasAnNpc[victim])
		return;

	SetEntityRenderColor_NpcAll(victim, (1.0 / 1.25), (1.0 / 0.75), (1.0 / 0.75));
}


void Const2Modifs_Vampire_TakeDamageAttackerPost(int attacker, int victim, float damage, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype)
{
	if(attacker == victim)
		return;
	float HealBy = damage * 10.0;
	float maxhealth = float(ReturnEntityMaxHealth(attacker));
	maxhealth *= 0.25;
	if(HealBy >= maxhealth)
		HealBy = maxhealth;

	HealEntityGlobal(attacker, attacker, HealBy, 2.0, 0.0, HEAL_SELFHEAL);
}




void Const2Modifs_AntiSea_Start(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	//not an npc, ignore.
	if(!b_ThisWasAnNpc[victim])
		return;
	
	if(IsValidEntity(Apply_StatusEffect.WearableUse))
		return;

	CClotBody npc = view_as<CClotBody>(victim);
	float flPos[3];
	GetEntPropVector(victim, Prop_Data, "m_vecAbsOrigin", flPos);
	int ParticleEffect = npc.EquipItemSeperate("models/buildables/sentry_shield.mdl");
	SetVariantString("2.5");
	AcceptEntityInput(ParticleEffect, "SetModelScale");
	//parent with differences
	SDKCall_SetLocalOrigin(ParticleEffect, {0.0,0.0,-120.0});
	
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	Apply_StatusEffect.WearableUse = EntIndexToEntRef(ParticleEffect);
	E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
}
void Const2Modifs_AntiSea_End(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(!IsValidEntity(Apply_StatusEffect.WearableUse))
		return;
	RemoveEntity(Apply_StatusEffect.WearableUse);
}


float AntiSea_DamageTakenFunc(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype)
{
	float vecTarget[3]; WorldSpaceCenter(attacker, vecTarget );

	float VecSelfNpc[3]; WorldSpaceCenter(victim, VecSelfNpc);
	float flDistanceToTarget = GetVectorDistance(vecTarget, VecSelfNpc, true);
	if(flDistanceToTarget > (275.0 * 275.0))
	{
		return 0.0;
	}
	return 1.0;
}


static void Const2_Sprayer_Timer(int entity, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(Apply_StatusEffect.DataForUse > GetGameTime())
	{
		return;
	}
	int ArrayPosition = E_AL_StatusEffects[entity].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	Apply_StatusEffect.DataForUse = GetGameTime() + 4.0;
	E_AL_StatusEffects[entity].SetArray(ArrayPosition, Apply_StatusEffect);
	float DamageDeal = 250.0;
#if defined ZR
	DamageDeal = float(CurrentCash);
#endif
	DamageDeal *= 0.0015;
	if(DamageDeal <= 25.0)
		DamageDeal = 25.0;

	if(DamageDeal > 500.0)
		DamageDeal = 500.0;

	CClotBody npc = view_as<CClotBody>(entity);
	float WorldSpaceVec[3]; WorldSpaceCenter(entity, WorldSpaceVec);
	for(int loop; loop < 10; loop++)
	{
		float FireRandomParticle[3];
		FireRandomParticle = WorldSpaceVec;
		FireRandomParticle [0] += GetRandomFloat(-70.0, 70.0);
		FireRandomParticle [1] += GetRandomFloat(-70.0, 70.0);
		FireRandomParticle [2] += GetRandomFloat(10.0, 20.0);

		int projectile = npc.FireParticleRocket(FireRandomParticle, DamageDeal, 500.0, 150.0, "raygun_projectile_blue_crit", false);
		static float angles[3];
		GetEntPropVector(projectile, Prop_Send, "m_angRotation", angles);
		WandProjectile_ApplyFunctionToEntity(entity, Rocket_Sprayer_StartTouch);
		
		Initiate_HomingProjectile(projectile,
		projectile,
			70.0,			// float lockonAngleMax,
			8.0,				//float homingaSec,
			false,				// bool LockOnlyOnce,
			true,				// bool changeAngles,
			angles);			// float AnglesInitiate[3]);
	}

	//spray particles
}

public void Rocket_Sprayer_StartTouch(int entity, int target)
{
	if(target > 0 && target < MAXENTITIES)	//did we hit something???
	{
		
		int owner = GetEntPropEnt(entity, Prop_Send, "m_hOwnerEntity");
		if(!IsValidEntity(owner))
		{
			owner = 0;
		}
		
		int inflictor = h_ArrowInflictorRef[entity];
		if(inflictor != -1)
			inflictor = EntRefToEntIndex(h_ArrowInflictorRef[entity]);

		if(inflictor == -1)
			inflictor = owner;
			
		float ProjectileLoc[3];
		GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", ProjectileLoc);
		float DamageDeal = fl_rocket_particle_dmg[entity];
		if(ShouldNpcDealBonusDamage(target))
			DamageDeal *= h_BonusDmgToSpecialArrow[entity];

		int DamageTypes;
		DamageTypes |= DMG_PREVENT_PHYSICS_FORCE;

		if((i_ExplosiveProjectileHexArray[entity] & EP_DEALS_CLUB_DAMAGE))
		{
			DamageTypes |= DMG_CLUB;
		}
		else
		{
			DamageTypes |= DMG_BULLET;
		}


		if(b_should_explode[entity])	//should we "explode" or do "kinetic" damage
		{
			i_ExplosiveProjectileHexArray[owner] = i_ExplosiveProjectileHexArray[entity];
			Explode_Logic_Custom(fl_rocket_particle_dmg[entity] , inflictor , owner , -1 , ProjectileLoc , fl_rocket_particle_radius[entity] , _ , _ , b_rocket_particle_from_blue_npc[entity]);	//acts like a rocket
		}
		else
		{
			SDKHooks_TakeDamage(target, owner, inflictor, DamageDeal, DamageTypes, -1, .Zr_damage_custom = ZR_DAMAGE_NOAPPLYBUFFS_OR_DEBUFFS);	//acts like a kinetic rocket
		}
		
		int particle = EntRefToEntIndex(i_WandParticle[entity]);
		if(IsValidEntity(particle))
		{
			RemoveEntity(particle);
		}
	}
	else
	{
		int particle = EntRefToEntIndex(i_WandParticle[entity]);
		//we uhh, missed?
		if(IsValidEntity(particle))
		{
			RemoveEntity(particle);
		}
	}
	RemoveEntity(entity);
}

static void Const2_Gravitational_Timer(int entity, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(Apply_StatusEffect.DataForUse > GetGameTime())
	{
		return;
	}
	int ArrayPosition = E_AL_StatusEffects[entity].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	Apply_StatusEffect.DataForUse = GetGameTime() + 5.0;
	E_AL_StatusEffects[entity].SetArray(ArrayPosition, Apply_StatusEffect);
	static float victimPos[3];
	static float partnerPos[3];
	GetEntPropVector(entity, Prop_Send, "m_vecOrigin", partnerPos);
	spawnRing_Vectors(partnerPos, /*RANGE*/ 250 * 2.0, 0.0, 0.0, 0.0, "materials/sprites/laserbeam.vmt", 255, 50, 50, 200, 1, /*DURATION*/ 0.4, 6.0, 0.1, 1, 1.0);
	EmitSoundToAll(g_SuckEnemiesIn[GetRandomInt(0, sizeof(g_SuckEnemiesIn) - 1)], entity, SNDCHAN_AUTO, NORMAL_ZOMBIE_SOUNDLEVEL, _, BOSS_ZOMBIE_VOLUME, 70);
	
		
	for(int client = 1; client <= MaxClients; client++)
	{
		if (IsClientInGame(client) && GetTeam(client) == TFTeam_Red)
		{				
			if(!Can_I_See_Enemy_Only(entity, client))
			{
				return;
			}
			GetEntPropVector(client, Prop_Data, "m_vecAbsOrigin", victimPos); 

			float Distance = GetVectorDistance(victimPos, partnerPos);
			if(Distance < 500.0)
			{
				static float angles[3];
				GetVectorAnglesTwoPoints(victimPos, partnerPos, angles);

				if (GetEntityFlags(client) & FL_ONGROUND)
					angles[0] = 0.0; // toss out pitch if on ground

				static float velocity[3];
				GetAngleVectors(angles, velocity, NULL_VECTOR, NULL_VECTOR);
				float attraction_intencity = 2.0;
				ScaleVector(velocity, Distance * attraction_intencity);
								
								
				// min Z if on ground
				if (GetEntityFlags(client) & FL_ONGROUND)
					velocity[2] = fmax(325.0, velocity[2]);
							
				// apply velocity
				TeleportEntity(client, NULL_VECTOR, NULL_VECTOR, velocity);       
			}
		}
	}	

	//spray particles
}


void Const2_1UpStart(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	//not an npc, ignore.
	if(!b_ThisWasAnNpc[victim])
		return;

	CClotBody npc = view_as<CClotBody>(victim);
	npc.m_iHealthBar++
#if defined ZR
	if(b_thisNpcIsARaid[victim])
		WaveStart_SubWaveStart(GetGameTime() + 700.0);	//due to lots and lots of time
#endif
}

void Const2_1UpEnd(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	//not an npc, ignore.
	if(!b_ThisWasAnNpc[victim])
		return;

	CClotBody npc = view_as<CClotBody>(victim);
	if (npc.m_iHealthBar > 0)
		npc.m_iHealthBar--;
}

static void Const2_SefHeal_Timer(int entity, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(Apply_StatusEffect.DataForUse > GetGameTime())
	{
		return;
	}
	int ArrayPosition = E_AL_StatusEffects[entity].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	Apply_StatusEffect.DataForUse = GetGameTime() + 3.0;
	E_AL_StatusEffects[entity].SetArray(ArrayPosition, Apply_StatusEffect);

	float maxhealth = float(ReturnEntityMaxHealth(entity));
	if(b_thisNpcIsARaid[entity] || b_thisNpcIsABoss[entity])
		maxhealth *= 0.01;
	else if (b_IsGiant[entity])
		maxhealth *= 0.5;
	
	HealEntityGlobal(entity, entity, maxhealth / 5.0, 1.0, 0.0, HEAL_SELFHEAL);
}
static void Const2_Armoring_Timer(int entity, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(Apply_StatusEffect.DataForUse > GetGameTime())
	{
		return;
	}
	int ArrayPosition = E_AL_StatusEffects[entity].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	Apply_StatusEffect.DataForUse = GetGameTime() + 3.0;
	E_AL_StatusEffects[entity].SetArray(ArrayPosition, Apply_StatusEffect);

	float maxhealth = float(ReturnEntityMaxHealth(entity));
	if(b_thisNpcIsARaid[entity] || b_thisNpcIsABoss[entity])
		maxhealth *= 0.025;
	else if (b_IsGiant[entity])
		maxhealth *= 0.5;
	
	GrantEntityArmor(entity, false, 1.0, 0.25, 0, maxhealth / 4.0);
}

static void Const2_Laggy_Timer(int entity, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(Apply_StatusEffect.DataForUse > GetGameTime())
	{
		return;
	}
	int ArrayPosition = E_AL_StatusEffects[entity].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	Apply_StatusEffect.DataForUse = GetGameTime() + GetRandomFloat(2.0 , 3.5);
	E_AL_StatusEffects[entity].SetArray(ArrayPosition, Apply_StatusEffect);


#if defined ZR
	float pos[3];
	GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", pos);
	Dungeon_TeleportCratesRewards(entity, pos, GetRandomFloat(50.0, 100.0));
#endif
	if(GetRandomInt(0,2) == 0)
	{
		b_isWalking[entity] = false;
		float RandTime = GetRandomFloat(0.1, 1.0);
		if(GetRandomInt(0,1))
			CreateTimer(RandTime, Timer_LaggyDo1, EntIndexToEntRef(entity), TIMER_FLAG_NO_MAPCHANGE);
		if(GetRandomInt(0,1))
			CreateTimer(RandTime, Timer_LaggyDo2, EntIndexToEntRef(entity), TIMER_FLAG_NO_MAPCHANGE);

		CreateTimer(1.0, Timer_LaggyDoRevert, EntIndexToEntRef(entity), TIMER_FLAG_NO_MAPCHANGE);

	}
	if(GetRandomInt(0,2) == 0)
		CreateTimer(GetRandomFloat(0.5, 1.5), Timer_LaggyDoBuff, EntIndexToEntRef(entity), TIMER_FLAG_NO_MAPCHANGE);


}

public Action Timer_LaggyDo1(Handle timer, int ref)
{
	int entity = EntRefToEntIndex(ref);
	if(!IsValidEntity(entity))
		return Plugin_Handled;

	ApplyStatusEffect(entity, entity, "Laggy Debuff 1", GetRandomFloat(0.35, 1.0));
	return Plugin_Handled;
}
public Action Timer_LaggyDo2(Handle timer, int ref)
{
	int entity = EntRefToEntIndex(ref);
	if(!IsValidEntity(entity))
		return Plugin_Handled;

	ApplyStatusEffect(entity, entity, "Laggy Debuff 2", GetRandomFloat(0.1, 0.25));
	return Plugin_Handled;
}
public Action Timer_LaggyDoRevert(Handle timer, int ref)
{
	int entity = EntRefToEntIndex(ref);
	if(!IsValidEntity(entity))
		return Plugin_Handled;
	b_isWalking[entity] = true;
	return Plugin_Handled;
}
public Action Timer_LaggyDoBuff(Handle timer, int ref)
{
	int entity = EntRefToEntIndex(ref);
	if(!IsValidEntity(entity))
		return Plugin_Handled;

	ApplyStatusEffect(entity, entity, "Laggy Buff", GetRandomFloat(0.45, 0.75));
	return Plugin_Handled;

}

void Const2Modifs_Verde_Start(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	//not an npc, ignore.
	if(!b_ThisWasAnNpc[victim])
		return;

	SetEntityRenderColor_NpcAll(victim, 0.15, 1.5, 0.15);
}
void Const2Modifs_Verde_End(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	//not an npc, ignore.
	if(!IsValidEntity(victim) || !b_ThisWasAnNpc[victim])
		return;

	SetEntityRenderColor_NpcAll(victim, (1.0 / 0.15), (1.0 / 0.15), (1.0 / 0.15));
}



static void Const2_XenoHeal(int entity, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(Apply_StatusEffect.DataForUse > GetGameTime())
	{
		return;
	}
	int ArrayPosition = E_AL_StatusEffects[entity].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	Apply_StatusEffect.DataForUse = GetGameTime() + 1.0;
	E_AL_StatusEffects[entity].SetArray(ArrayPosition, Apply_StatusEffect);

	float maxhealth = float(ReturnEntityMaxHealth(entity));
	float RegenPenalty = 1.0;
	RegenPenalty *= NpcDoHealthRegenScaling(entity);
	if(b_thisNpcIsARaid[entity] || b_thisNpcIsABoss[entity])
		RegenPenalty *= 0.01;
	HealEntityGlobal(entity, entity, (maxhealth / 50.0) * RegenPenalty, 1.35, 0.0, HEAL_SELFHEAL);
	if(float(GetEntProp(entity, Prop_Data, "m_iHealth")) >= maxhealth * 1.25)
		ApplyStatusEffect(entity, entity, "Xeno's Territory", 1.5);

	//infect
	ExpidonsaGroupHeal(entity,
	 120.0,
	  99,
	   0.0,
	   1.0,
	    false,
		 Const2_XenoInfect ,
  		  _,
   		  true);

}

void Const2_XenoInfect(int entity, int victim, float &healingammount)
{
	if(i_NpcIsABuilding[victim])
		return;

	if(GetTeam(victim) != TFTeam_Red)
	{
		if(HasSpecificBuff(victim, "Xeno Infection Buff") || HasSpecificBuff(victim, "Xeno Infection Buff Only"))
			return;
		//infects all teams except red
		float maxhealth = float(ReturnEntityMaxHealth(victim));
		if(float(GetEntProp(victim, Prop_Data, "m_iHealth")) >= maxhealth * 0.5)
			return;
#if defined ZR
		Xeno_Resurgance_Enemy(victim);
#endif
	}
	
}


void Perfected_Instinct_Give(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(!(b_ThisWasAnNpc[victim] || victim <= MaxClients))
		return;
	
	if(IsValidEntity(Apply_StatusEffect.WearableUse))
		return;

	float flPos[3];
	GetEntPropVector(victim, Prop_Data, "m_vecAbsOrigin", flPos);
	int ParticleEffect = ParticleEffectAt_Parent(flPos, "utaunt_aestheticlogo_blue_lines", victim, "", {0.0,0.0,0.0});
	
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);

	
	int ModelIndex = GetEntProp(victim, Prop_Send, "m_nModelIndex");
	char model[PLATFORM_MAX_PATH];
	ModelIndexToString(ModelIndex, model, PLATFORM_MAX_PATH);
	int WearableDo = TF2_CreateGlow_White(model, victim, GetEntPropFloat(victim, Prop_Send, "m_flModelScale"));
	if(IsValidEntity(WearableDo))
	{
		SetEntProp(WearableDo, Prop_Send, "m_bGlowEnabled", false);
		SetEntityRenderMode(WearableDo, RENDER_ENVIRONMENTAL);
		TE_SetupParticleEffect("utaunt_auroraglow_purple_parent", PATTACH_ABSORIGIN_FOLLOW, WearableDo);
		TE_WriteNum("m_bControlPoint1", WearableDo);	
		TE_SendToAll();
	}
	Apply_StatusEffect.WearableUse = EntIndexToEntRef(ParticleEffect);
	Apply_StatusEffect.WearableUse2 = EntIndexToEntRef(WearableDo);

	E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
}
void Perfected_InstinctEnd(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(IsValidEntity(Apply_StatusEffect.WearableUse))
		RemoveEntity(Apply_StatusEffect.WearableUse);

	if(IsValidEntity(Apply_StatusEffect.WearableUse2))
		RemoveEntity(Apply_StatusEffect.WearableUse2);
}



float Perfected_Instinct_Dodge(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype)
{
	if(CheckInHud())
		return 0.7;
	if(f_TimeFrozenStill[victim] > GetGameTime(victim))
		return 0.7;
#if defined ZR
	if(b_thisNpcIsARaid[victim] || EntRefToEntIndex(RaidBossActive) == victim)
	{
		if(GetRandomFloat(0.0, 1.0) < 0.9)
			return 0.7;
	}
#endif
	float HitChance = 0.8;
	int MaxHealth = ReturnEntityMaxHealth(victim);
	int Health = GetEntProp(victim, Prop_Data, "m_iHealth");
	Health *= 0.65;

	HitChance *= float(Health) / float(MaxHealth);

	if(HitChance <= 0.1)
		HitChance = 0.1;

	if(HitChance >= 0.75)
		HitChance = 0.75;

	if(GetRandomFloat(0.0, 1.0) < HitChance)
		return 0.7;

	float chargerPos[3];
	GetEntPropVector(victim, Prop_Data, "m_vecAbsOrigin", chargerPos);
	chargerPos[2] += 90.0;
	TE_ParticleInt(g_particleMissText, chargerPos);
	TE_SendToAll();
	int Rand = GetRandomInt(0, sizeof(MissSound) - 1);
	EmitSoundToAll(MissSound[Rand], victim, _, 80);
	if(Apply_StatusEffect.DataForUse > GetGameTime())
		return 0.0;
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
#if defined ZR
	if(i_NpcInternalId[victim] == BlackHeavySoulIDReturn())
	{
		ApplyStatusEffect(victim, victim, "Perfected Instinct Speed", 0.35);
	}
	else
#endif
	{
		if(!b_thisNpcIsARaid[victim])
			ApplyStatusEffect(victim, victim, "Perfected Instinct Speed", 0.35);
		if(b_thisNpcIsABoss[victim])
			Apply_StatusEffect.DataForUse = GetGameTime() + 3.0;
	}

	E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
	return 0.0;
}


void Const2Modifs_Xeno_Start_Already(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	//not an npc, ignore.
	if(!b_ThisWasAnNpc[victim])
		return;

//	CClotBody npc = view_as<CClotBody>(victim);

	int Rand = GetRandomInt(0, sizeof(XenoInfect) - 1);
	EmitSoundToAll(XenoInfect[Rand], victim, SNDCHAN_AUTO, 80,_,0.65);
	float WorldSpaceVec[3]; WorldSpaceCenter(victim, WorldSpaceVec);
	TE_Particle("breadjar_impact_cloud", WorldSpaceVec, NULL_VECTOR, {0.0,0.0,0.0}, -1, _, _, _, _, _, _, _, _, _, 0.0);
}
void Const2Modifs_Xeno_Start(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	//not an npc, ignore.
	if(!b_ThisWasAnNpc[victim])
		return;

	CClotBody npc = view_as<CClotBody>(victim);
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	Apply_StatusEffect.DataForUse = float(npc.m_iBleedType);
	E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
	npc.m_iBleedType = BLEEDTYPE_XENO;
	
	int Rand = GetRandomInt(0, sizeof(XenoInfect) - 1);
	EmitSoundToAll(XenoInfect[Rand], victim, SNDCHAN_AUTO, 80,_,0.65);
	float WorldSpaceVec[3]; WorldSpaceCenter(victim, WorldSpaceVec);
	TE_Particle("breadjar_impact_cloud", WorldSpaceVec, NULL_VECTOR, {0.0,0.0,0.0}, -1, _, _, _, _, _, _, _, _, _, 0.0);

	SetEntityRenderColor_NpcAll(victim, 0.15, 1.5, 0.15);
}
void Const2Modifs_Xeno_End(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	//not an npc, ignore.
	if(!IsValidEntity(victim) || !b_ThisWasAnNpc[victim])
		return;

	CClotBody npc = view_as<CClotBody>(victim);
	npc.m_iBleedType = RoundToNearest(Apply_StatusEffect.DataForUse);
	SetEntityRenderColor_NpcAll(victim, (1.0 / 0.15), (1.0 / 0.15), (1.0 / 0.15));
}


static void Const2_Motivation_Do(int entity, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(Apply_StatusEffect.DataForUse > GetGameTime())
	{
		return;
	}
	int ArrayPosition = E_AL_StatusEffects[entity].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	Apply_StatusEffect.DataForUse = GetGameTime() + 0.5;
	E_AL_StatusEffects[entity].SetArray(ArrayPosition, Apply_StatusEffect);

	//infect
	ContractedMotivatorEffect2(entity, 300.0);
	ExpidonsaGroupHeal(entity,
	 300.0,
	  99,
	   0.0,
	   1.0,
	    false,
		 ConstractedMotivatorBuffs ,
  		  _,
   		  true);
}

void ContractedMotivatorEffect2(int entity, float range)
{
	float ProjectileLoc[3];
	GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", ProjectileLoc);
	spawnRing_Vectors(ProjectileLoc, 0.1, 0.0, 0.0, 10.0, "materials/sprites/laserbeam.vmt", 200, 200, 65, 100, 1, 0.5, 5.0, 0.1, 3, range * 2.0);	
}
void ConstractedMotivatorBuffs(int entity, int victim, float &healingammount)
{
	if(i_NpcIsABuilding[victim])
		return;

	if(GetTeam(entity) == GetTeam(victim))
	{
		ApplyStatusEffect(entity, victim, "War Cry", 3.0);
	}
	
}



void Const2Modifs_Paranormal_Start(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	//not an npc, ignore.
	if(!b_ThisWasAnNpc[victim])
		return;
	ZRModifs_ParanormalActivityNPC(victim);
}
void Const2Modifs_Asexual_End(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	//not an npc, ignore.
	if(!IsValidEntity(victim) || !b_ThisWasAnNpc[victim])
		return;
	
	if (IsEntityAlive(victim, true))
		return;
	
	float maxhealth = float(ReturnEntityMaxHealth(victim));
	maxhealth *= 0.5;
	float pos[3]; GetEntPropVector(victim, Prop_Data, "m_vecAbsOrigin", pos);
	pos[2] += 50.0;
	float ang[3]; GetEntPropVector(victim, Prop_Data, "m_angRotation", ang);
	int team = GetTeam(victim);
	if(b_thisNpcIsARaid[victim])
	{
		team = 3;
	}
	for(int i; i<2; i++)
	{
		int summon = NPC_CreateById(i_NpcInternalId[victim], -1, pos, ang, team);
		if(summon > MaxClients)
		{
	#if defined ZR
			if(b_thisNpcIsARaid[summon])
				WaveStart_SubWaveStart(GetGameTime());	//due to lots and lots of time
	#endif
			fl_Extra_Damage[summon] = fl_Extra_Damage[victim];
			fl_Extra_Speed[summon] = fl_Extra_Speed[victim];
			fl_Extra_RangedArmor[summon] = fl_Extra_RangedArmor[victim];
			fl_Extra_MeleeArmor[summon] = fl_Extra_MeleeArmor[victim];
			SetEntProp(summon, Prop_Data, "m_iHealth", RoundToNearest(maxhealth));
			SetEntProp(summon, Prop_Data, "m_iMaxHealth", RoundToNearest(maxhealth));
			float flPos[3];
			flPos = pos;
			flPos[2] += 300.0;
			flPos[0] += GetRandomInt(0,1) ? GetRandomFloat(-200.0, -100.0) : GetRandomFloat(100.0, 200.0);
			flPos[1] += GetRandomInt(0,1) ? GetRandomFloat(-200.0, -100.0) : GetRandomFloat(200.0, 200.0);
			CClotBody npc = view_as<CClotBody>(summon);
			npc.SetVelocity({0.0,0.0,0.0});
			PluginBot_Jump(summon, flPos);
			ApplyStatusEffect(summon, summon, "Unstoppable Force", 2.0);
	#if defined ZR
			ZRModifs_GiveRandomPrefix(summon);
	#endif
		}
	}
}


void Const2Modifs_Glug_Start(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	//not an npc, ignore.
	if(!b_ThisWasAnNpc[victim])
		return;

	SetEntityRenderColor_NpcAll(victim, 1.5, 1.5, 0.15);
}
void Const2Modifs_Glug_End(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	//not an npc, ignore.
	if(!IsValidEntity(victim) || !b_ThisWasAnNpc[victim])
		return;

	SetEntityRenderColor_NpcAll(victim, (1.0 / 1.5), (1.0 / 0.15), (1.0 / 0.15));
}
	

float Glug_TakeDamage_Spread(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype)
{
	if(CheckInHud())
		return 1.0;

	if(Apply_StatusEffect.DataForUse > GetGameTime())
	{
		return 1.0;
	}
	
	if (!b_thisNpcIsARaid[victim])
	{
		if (attacker == 0 || attacker > MaxClients)
			return 1.0;
		
		if (GetEntProp(victim, Prop_Data, "m_iHealth") > GetEntProp(victim, Prop_Data, "m_iMaxHealth") * 0.9)
			return 1.0;
	}
	
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	Apply_StatusEffect.DataForUse = GetGameTime() + 10.0;
	E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
		
	float pos[3]; GetEntPropVector(victim, Prop_Data, "m_vecAbsOrigin", pos);
	float ang[3]; GetEntPropVector(victim, Prop_Data, "m_angRotation", ang);
	int summon = NPC_CreateByName("npc_glug", -1, pos, ang, GetTeam(victim), "");
	if(summon > MaxClients)
	{
		float wave = 10.0
		int Health = 10000;
#if defined ZR
		wave = float(Waves_GetRoundScale()+1);
		wave *= 0.133333;
		wave *= MinibossScalingReturn();
		wave *= 0.75;

		Health = StringToInt(MinibossHealthScaling(70.0, true));
#endif

		fl_Extra_Damage[summon] *= wave;
		fl_Extra_Speed[summon] = fl_Extra_Speed[victim];
		fl_Extra_RangedArmor[summon] = fl_Extra_RangedArmor[victim];
		fl_Extra_MeleeArmor[summon] = fl_Extra_MeleeArmor[victim];
		SetEntProp(summon, Prop_Data, "m_iHealth", Health);
		SetEntProp(summon, Prop_Data, "m_iMaxHealth", Health);
		float flPos[3];
		flPos = pos;
		flPos[2] += 300.0;
		flPos[0] += GetRandomInt(0,1) ? GetRandomFloat(-200.0, -100.0) : GetRandomFloat(100.0, 200.0);
		flPos[1] += GetRandomInt(0,1) ? GetRandomFloat(-200.0, -100.0) : GetRandomFloat(200.0, 200.0);
		CClotBody npc = view_as<CClotBody>(summon);
		npc.SetVelocity({0.0,0.0,0.0});
		PluginBot_Jump(summon, flPos);
	}
	return 1.0;
}

void Const2Modifs_Explosive_Start(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	//not an npc, ignore.
	if(!b_ThisWasAnNpc[victim])
		return;

	SetEntityRenderColor_NpcAll(victim, 2.5, 0.15, 0.15);
}
void Const2Modifs_Explosive_End(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	//not an npc, ignore.
	if(!IsValidEntity(victim))
		return;

	if (IsEntityAlive(victim, true))
		return;
	
	float DamageDeal = 10.0;
#if defined ZR
	DamageDeal = float(CurrentCash);
	DamageDeal *= 0.25;
	if(DamageDeal <= 100.0)
		DamageDeal = 100.0;
	if(DamageDeal >= 500.0)
		DamageDeal = 500.0;

	b_NpcIsTeamkiller[victim] = true;
	Explode_Logic_Custom(DamageDeal,
	victim,
	victim,
	-1,
	_,
	350.0,
	_,
	_,
	true,
	99,
	false,
	0.01,
	_,
	InsaneKnockbackDoExplode);
	b_NpcIsTeamkiller[victim] = true;
	ObjectVintulumBomb npc = view_as<ObjectVintulumBomb>(victim);
	npc.PlayExplodeDo(true, true);
#endif
}

float InsaneKnockbackDoExplode(int entity, int victim, float damage, int weapon)
{
	if(entity == victim)
		return 0.0;

	ApplyStatusEffect(entity, victim, "Ragdolled", 2.5);	
	FreezeNpcInTime(victim, 2.5);
	ApplyStatusEffect(entity, victim, "Anti-Waves", 5.0);
	float VecMe[3]; WorldSpaceCenter(entity, VecMe);
	float VecEnemy[3]; WorldSpaceCenter(victim, VecEnemy);

	float AngleVec[3];
	MakeVectorFromPoints(VecMe, VecEnemy, AngleVec);
	GetVectorAngles(AngleVec, AngleVec);

	AngleVec[0] = -45.0;
	Custom_Knockback(entity, victim, 1500.0, true, true, true, .OverrideLookAng = AngleVec);
  
	return damage;
}

void Const2Modifs_Stalker_Start(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	//not an npc, ignore.
	if(!b_ThisWasAnNpc[victim])
		return;
	
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	Apply_StatusEffect.WearableUse = b_StaticNPC[victim]; // Using this to check if the NPC was static or not before the buff was given
	E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);

	float maxhealth = float(ReturnEntityMaxHealth(victim));
	maxhealth *= 100.0;
	SetEntProp(victim, Prop_Data, "m_iHealth", RoundToNearest(maxhealth));
	//dont set max health
//	SetEntProp(victim, Prop_Data, "m_iMaxHealth", RoundToNearest(maxhealth));
	SetEntityRenderColor_NpcAll(victim, 0.0, 0.0, 0.0);
	b_StaticNPC[victim] = true;
	AddNpcToAliveList(victim, b_StaticNPC[victim] ? 1 : 0);
	RequestFrame(RemoveAllNonStalkerPrefix, EntIndexToEntRef(victim));
}

void Const2Modifs_Stalker_End(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	//not an npc, ignore.
	if(!b_ThisWasAnNpc[victim] || !IsEntityAlive(victim))
		return;
	
	b_StaticNPC[victim] = Apply_StatusEffect.WearableUse != 0;
	
	SetEntityRenderColor_NpcAll(victim, 1.0, 1.0, 1.0);
	int health = GetEntProp(victim, Prop_Data, "m_iHealth");
	int maxhealth = ReturnEntityMaxHealth(victim);
	if (health > maxhealth)
		SetEntProp(victim, Prop_Data, "m_iHealth", maxhealth);
	
	RemoveSpecificBuff(victim, "Stalker Prefix Nerf");
	RemoveSpecificBuff(victim, "Anti-Waves");
}

void Const2Modifs_Stalker_Think(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	//not an npc, ignore.
	if(!b_ThisWasAnNpc[victim])
		return;
	
	ApplyStatusEffect(victim, victim, "Stalker Prefix Nerf", 10.0);
	ApplyStatusEffect(victim, victim, "Anti-Waves", 10.0);
	
	RequestFrame(RemoveAllNonStalkerPrefix, EntIndexToEntRef(victim));
}

void RemoveAllNonStalkerPrefix(int ref)
{
	int entity = EntRefToEntIndex(ref);
	if(!IsValidEntity(entity))
		return;
	if(!E_AL_StatusEffects[entity])
		return;
	
	static E_StatusEffect Apply_StatusEffect;
	int length = E_AL_StatusEffects[entity].Length;
	for(int i; i<length; i++)
	{
		E_AL_StatusEffects[entity].GetArray(i, Apply_StatusEffect);
		StatusEffect Apply_MasterStatusEffect;
		AL_StatusEffects.GetArray(Apply_StatusEffect.BuffIndex, Apply_MasterStatusEffect);
		if(Apply_MasterStatusEffect.PrefixEnemyName[0])
			if(StrContains(Apply_MasterStatusEffect.PrefixEnemyName, "Stalker") == -1)
			{
				Apply_StatusEffect.TimeUntillOver = 0.0;
				E_AL_StatusEffects[entity].SetArray(i, Apply_StatusEffect);
			}
			
		//only remove effects.
	}

}
void Disco_Start(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(IsValidEntity(Apply_StatusEffect.WearableUse))
		return;

	float flPos[3];
	GetEntPropVector(victim, Prop_Data, "m_vecAbsOrigin", flPos);
	
	int entity = CreateEntityByName("light_dynamic");
	if(entity != -1)
	{
		TeleportEntity(entity, flPos, {0.0,0.0,0.0}, NULL_VECTOR);
		
		DispatchKeyValue(entity, "brightness", "6");
		DispatchKeyValue(entity, "spotlight_radius", "300");
		DispatchKeyValue(entity, "distance", "300");
		DispatchKeyValue(entity, "_light", "255 255 0 255");
		DispatchSpawn(entity);
		ActivateEntity(entity);
		AcceptEntityInput(entity, "LightOn");
		b_EntityCantBeColoured[entity] = true;
		SetParent(victim, entity);
		SDKCall_SetLocalOrigin(entity, {0.0,0.0,80.0});
		int ArrayPosition = E_AL_StatusEffects[victim].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
		Apply_StatusEffect.WearableUse = EntIndexToEntRef(entity);
		E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
	}


}




static void Disco_Timer(int entity, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(Apply_StatusEffect.DataForUse > GetGameTime())
	{
		return;
	}
	if(!IsValidEntity(Apply_StatusEffect.WearableUse))
		return;	
	
	int ArrayPosition = E_AL_StatusEffects[entity].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	Apply_StatusEffect.DataForUse = GetGameTime() + 0.0;
	E_AL_StatusEffects[entity].SetArray(ArrayPosition, Apply_StatusEffect);
	int color[4];
	color[0] = GetRandomInt(0,255);
	color[1] = GetRandomInt(0,255);
	color[2] = GetRandomInt(0,255);
	color[3] = 255;
	
	SetEntityRenderColor(entity, color[0], color[1], color[2], color[3]);
	for(int WearableSlot=0; WearableSlot<sizeof(i_Wearable[]); WearableSlot++)
	{
		int WearableEntityIndex = EntRefToEntIndex(i_Wearable[entity][WearableSlot]);
		if(IsValidEntity(WearableEntityIndex) && !b_EntityCantBeColoured[WearableEntityIndex])
		{	
			SetEntityRenderColor(WearableEntityIndex, color[0], color[1], color[2], color[3]);
		}
	}

	SetVariantColor(color);
	AcceptEntityInput(Apply_StatusEffect.WearableUse, "Color");

}



void Toxic_Start(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(IsValidEntity(Apply_StatusEffect.WearableUse))
		return;

	float flPos[3];
	GetEntPropVector(victim, Prop_Data, "m_vecAbsOrigin", flPos);
	int ParticleEffect = ParticleEffectAt_Parent(flPos, "eyeboss_aura_angry", victim, "", {0.0,0.0,70.0});
	
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	Apply_StatusEffect.WearableUse = EntIndexToEntRef(ParticleEffect);
	E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);


}


static void Toxic_Think_Do(int entity, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(Apply_StatusEffect.DataForUse > GetGameTime())
	{
		return;
	}
	int ArrayPosition = E_AL_StatusEffects[entity].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	Apply_StatusEffect.DataForUse = GetGameTime() + 0.5;
	E_AL_StatusEffects[entity].SetArray(ArrayPosition, Apply_StatusEffect);

	float DamageDeal = 10000.0;
#if defined ZR
	DamageDeal = float(CurrentCash);
#endif
	DamageDeal *= 0.005;
	Explode_Logic_Custom(DamageDeal,
	entity,
	entity,
	-1,
	_,
	200.0,
	_,
	_,
	true,
	99,
	false,
	0.01,
	_);
}


static void Boing_Think_Do(int entity, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(Apply_StatusEffect.DataForUse > GetGameTime())
	{
		return;
	}
	int ArrayPosition = E_AL_StatusEffects[entity].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	Apply_StatusEffect.DataForUse = GetGameTime() + 3.0;
	E_AL_StatusEffects[entity].SetArray(ArrayPosition, Apply_StatusEffect);

	float pos[3]; GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", pos);
	float flPos[3];
	flPos = pos;
	flPos[2] += 400.0;
	flPos[0] += GetRandomInt(0,1) ? GetRandomFloat(-200.0, -100.0) : GetRandomFloat(100.0, 200.0);
	flPos[1] += GetRandomInt(0,1) ? GetRandomFloat(-200.0, -100.0) : GetRandomFloat(200.0, 200.0);
	CClotBody npc = view_as<CClotBody>(entity);
	npc.SetVelocity({0.0,0.0,0.0})
	PluginBot_Jump(entity, flPos);
	fl_GravityMulti[entity] = 3.0;
	int Rand = GetRandomInt(0, sizeof(BoingSound) - 1);
	EmitSoundToAll(BoingSound[Rand], entity, SNDCHAN_AUTO, 80,_,0.85);
}


void Knocback_Prefix_TakeDamageAttackerPost(int attacker, int victim, float damage, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype)
{
	if(attacker == victim)
		return;
		
	Custom_Knockback(attacker, victim, 800.0, true);
}


#define LEGENDARY_MAXTIME 30.0
void Legendary_Prefix_Start(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(IsValidEntity(Apply_StatusEffect.WearableUse))
		return;

	float flPos[3];
	GetEntPropVector(victim, Prop_Data, "m_vecAbsOrigin", flPos);
	int ParticleEffect = ParticleEffectAt_Parent(flPos, "utaunt_poweraura_green_parent", victim, "", {0.0,0.0,0.0})
	if(b_thisNpcIsABoss[victim] || b_thisNpcIsARaid[victim])
		Apply_StatusEffect.DataForUse = GetGameTime() + (LEGENDARY_MAXTIME * 2.0); //Time passed since, after 30 seconds , max power
	else
		Apply_StatusEffect.DataForUse = GetGameTime() + LEGENDARY_MAXTIME; //Time passed since, after 30 seconds , max power
	
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	Apply_StatusEffect.WearableUse = EntIndexToEntRef(ParticleEffect);
	E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);


}


float Legendary_Prefix_DamageTakenFunc(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype)
{
	float CurrentTime = Apply_StatusEffect.DataForUse;
	CurrentTime -= GetGameTime();
	if(CurrentTime <= 0.1)
		CurrentTime = 0.1;

	static float MinBuff = 0.5;
	static float MaxBuff = 0.85;
	float MaxTime = LEGENDARY_MAXTIME;
	if(b_thisNpcIsABoss[victim] || b_thisNpcIsARaid[victim])
		MaxTime *= 2.0;
	float buffreturn = MinBuff + ((MaxBuff - MinBuff) / (MaxTime / CurrentTime));
	return buffreturn;
}	

float Legendary_Prefix_DamageDealFunc(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype, float basedamage, float DamageBuffExtraScaling)
{
	float CurrentTime = Apply_StatusEffect.DataForUse;
	CurrentTime -= GetGameTime();
	if(CurrentTime <= 1.0)
		CurrentTime = 1.0;

	static float MinBuff = 2.0;
	static float MaxBuff = 0.1;
	float MaxTime = LEGENDARY_MAXTIME;
	if(b_thisNpcIsABoss[attacker] || b_thisNpcIsARaid[attacker])
		MaxTime *= 2.0;
	float buffreturn = MinBuff + ((MaxBuff - MinBuff) / (MaxTime / CurrentTime));
	
	float damagereturn = 0.0;

	damagereturn += basedamage * buffreturn;
	return damagereturn;
}

static void Ragebaiter_Think_Do(int entity, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(Apply_StatusEffect.DataForUse > GetGameTime())
	{
		return;
	}
	int ArrayPosition = E_AL_StatusEffects[entity].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	Apply_StatusEffect.DataForUse = GetGameTime() + GetRandomFloat(10.0, 30.0);
	E_AL_StatusEffects[entity].SetArray(ArrayPosition, Apply_StatusEffect);

	
	char RageText[255];
	static int MaxEntries;
	if(!MaxEntries)
	{
		MaxEntries++;
		Format(RageText, sizeof(RageText), "Rage Prefix Text %i", MaxEntries);
		while(TranslationPhraseExists(RageText))
		{
			MaxEntries++;
			Format(RageText, sizeof(RageText), "Rage Prefix Text %i", MaxEntries);
		}
	}
	Format(RageText, sizeof(RageText), "Rage Prefix Text %i", GetRandomInt(1,MaxEntries- 1));

#if defined ZR
	PrintNPCMessageWithPrefixes(entity, "crimson", RageText, true);
#endif
}



void SemiHealthy_Start(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	float maxhealth = float(ReturnEntityMaxHealth(victim));
	maxhealth *= 1.5;
	SetEntProp(victim, Prop_Data, "m_iMaxHealth", RoundToNearest(maxhealth));
}
void SemiHealthy_End(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	float maxhealth = float(ReturnEntityMaxHealth(victim));
	maxhealth /= 1.5;
	SetEntProp(victim, Prop_Data, "m_iMaxHealth", RoundToNearest(maxhealth));
}


void Const2Modifs_Fat_Start(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	//not an npc, ignore.
	if(!b_ThisWasAnNpc[victim])
		return;

	int health = GetEntProp(victim, Prop_Data, "m_iHealth");
	int maxhealth = ReturnEntityMaxHealth(victim);
	health *= 2;
	maxhealth *= 2;
	SetEntProp(victim, Prop_Data, "m_iHealth", health);
	SetEntProp(victim, Prop_Data, "m_iMaxHealth", maxhealth);
	SetEntPropFloat(victim, Prop_Send, "m_flModelScale", GetEntPropFloat(victim, Prop_Send, "m_flModelScale") * 1.35);
}
void Const2Modifs_Fat_End(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	//not an npc, ignore.
	if(!IsValidEntity(victim) || !b_ThisWasAnNpc[victim])
		return;

	int health = GetEntProp(victim, Prop_Data, "m_iHealth");
	int maxhealth = ReturnEntityMaxHealth(victim);
	health /= 2;
	maxhealth /= 2;
	SetEntProp(victim, Prop_Data, "m_iHealth", health);
	SetEntProp(victim, Prop_Data, "m_iMaxHealth", maxhealth);
	SetEntPropFloat(victim, Prop_Send, "m_flModelScale", GetEntPropFloat(victim, Prop_Send, "m_flModelScale") * (1.0 / 1.35));
}

void Const2Modifs_Modifier_Start(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	//not an npc, ignore.
	if(!b_ThisWasAnNpc[victim])
		return;
#if defined ZR
	ZRModifs_GiveRandomPrefix(victim);
	ZRModifs_GiveRandomPrefix(victim);
#endif
}



public void ZRModifs_ParanormalActivityNPC(int iNpc)
{
	CClotBody ZNPC = view_as<CClotBody>(iNpc);

	if(IsValidEntity(ZNPC.m_iWearable1) && !b_EntityCantBeColoured[ZNPC.m_iWearable1])
	{
		SetEntityRenderMode(ZNPC.m_iWearable1, RENDER_TRANSCOLOR);
		SetEntityRenderColor(ZNPC.m_iWearable1, 0, 0, 0, 150);
		SetEntPropFloat(ZNPC.m_iWearable1, Prop_Send, "m_fadeMinDist", 600.0);
		SetEntPropFloat(ZNPC.m_iWearable1, Prop_Send, "m_fadeMaxDist", 700.0);
	}
	if(IsValidEntity(ZNPC.m_iWearable2) && !b_EntityCantBeColoured[ZNPC.m_iWearable2])
	{
		SetEntityRenderMode(ZNPC.m_iWearable2, RENDER_TRANSCOLOR);
		SetEntityRenderColor(ZNPC.m_iWearable2, 0, 0, 0, 150);
		SetEntPropFloat(ZNPC.m_iWearable2, Prop_Send, "m_fadeMinDist", 600.0);
		SetEntPropFloat(ZNPC.m_iWearable2, Prop_Send, "m_fadeMaxDist", 700.0);
	}
	if(IsValidEntity(ZNPC.m_iWearable3) && !b_EntityCantBeColoured[ZNPC.m_iWearable3])
	{
		SetEntityRenderMode(ZNPC.m_iWearable3, RENDER_TRANSCOLOR);
		SetEntityRenderColor(ZNPC.m_iWearable3, 0, 0, 0, 150);
		SetEntPropFloat(ZNPC.m_iWearable3, Prop_Send, "m_fadeMinDist", 600.0);
		SetEntPropFloat(ZNPC.m_iWearable3, Prop_Send, "m_fadeMaxDist", 700.0);
	}
	if(IsValidEntity(ZNPC.m_iWearable4) && !b_EntityCantBeColoured[ZNPC.m_iWearable4])
	{
		SetEntityRenderMode(ZNPC.m_iWearable4, RENDER_TRANSCOLOR);
		SetEntityRenderColor(ZNPC.m_iWearable4, 0, 0, 0, 150);
		SetEntPropFloat(ZNPC.m_iWearable4, Prop_Send, "m_fadeMinDist", 600.0);
		SetEntPropFloat(ZNPC.m_iWearable4, Prop_Send, "m_fadeMaxDist", 700.0);
	}
	if(IsValidEntity(ZNPC.m_iWearable5) && !b_EntityCantBeColoured[ZNPC.m_iWearable5])
	{
		SetEntityRenderMode(ZNPC.m_iWearable5, RENDER_TRANSCOLOR);
		SetEntityRenderColor(ZNPC.m_iWearable5, 0, 0, 0, 150);
		SetEntPropFloat(ZNPC.m_iWearable5, Prop_Send, "m_fadeMinDist", 600.0);
		SetEntPropFloat(ZNPC.m_iWearable5, Prop_Send, "m_fadeMaxDist", 700.0);
	}
	if(IsValidEntity(ZNPC.m_iWearable6) && !b_EntityCantBeColoured[ZNPC.m_iWearable6])
	{
		SetEntityRenderMode(ZNPC.m_iWearable6, RENDER_TRANSCOLOR);
		SetEntityRenderColor(ZNPC.m_iWearable6, 0, 0, 0, 150);
		SetEntPropFloat(ZNPC.m_iWearable6, Prop_Send, "m_fadeMinDist", 600.0);
		SetEntPropFloat(ZNPC.m_iWearable6, Prop_Send, "m_fadeMaxDist", 700.0);
	}
	if(IsValidEntity(ZNPC.m_iWearable7) && !b_EntityCantBeColoured[ZNPC.m_iWearable7])
	{
		SetEntityRenderMode(ZNPC.m_iWearable7, RENDER_TRANSCOLOR);
		SetEntityRenderColor(ZNPC.m_iWearable7, 0, 0, 0, 150);
		SetEntPropFloat(ZNPC.m_iWearable7, Prop_Send, "m_fadeMinDist", 600.0);
		SetEntPropFloat(ZNPC.m_iWearable7, Prop_Send, "m_fadeMaxDist", 700.0);
	}
	if(IsValidEntity(ZNPC.m_iWearable8) && !b_EntityCantBeColoured[ZNPC.m_iWearable8])
	{
		SetEntityRenderMode(ZNPC.m_iWearable8, RENDER_TRANSCOLOR);
		SetEntityRenderColor(ZNPC.m_iWearable8, 0, 0, 0, 150);
		SetEntPropFloat(ZNPC.m_iWearable8, Prop_Send, "m_fadeMinDist", 600.0);
		SetEntPropFloat(ZNPC.m_iWearable8, Prop_Send, "m_fadeMaxDist", 700.0);
	}
	if(IsEntityAlive(ZNPC.m_iWearable1) && !b_EntityCantBeColoured[ZNPC.m_iWearable1])
	{
		SetEntityRenderMode(ZNPC.m_iWearable1, RENDER_TRANSCOLOR);
		SetEntityRenderColor(ZNPC.m_iWearable1, 0, 0, 0, 150);
		SetEntPropFloat(ZNPC.m_iWearable1, Prop_Send, "m_fadeMinDist", 600.0);
		SetEntPropFloat(ZNPC.m_iWearable1, Prop_Send, "m_fadeMaxDist", 700.0);
	}
	if(IsEntityAlive(ZNPC.m_iWearable2) && !b_EntityCantBeColoured[ZNPC.m_iWearable2])
	{
		SetEntityRenderMode(ZNPC.m_iWearable2, RENDER_TRANSCOLOR);
		SetEntityRenderColor(ZNPC.m_iWearable2, 0, 0, 0, 150);
		SetEntPropFloat(ZNPC.m_iWearable2, Prop_Send, "m_fadeMinDist", 600.0);
		SetEntPropFloat(ZNPC.m_iWearable2, Prop_Send, "m_fadeMaxDist", 700.0);
	}
	if(IsEntityAlive(ZNPC.m_iWearable3) && !b_EntityCantBeColoured[ZNPC.m_iWearable3])
	{
		SetEntityRenderMode(ZNPC.m_iWearable3, RENDER_TRANSCOLOR);
		SetEntityRenderColor(ZNPC.m_iWearable3, 0, 0, 0, 150);
		SetEntPropFloat(ZNPC.m_iWearable3, Prop_Send, "m_fadeMinDist", 600.0);
		SetEntPropFloat(ZNPC.m_iWearable3, Prop_Send, "m_fadeMaxDist", 700.0);
	}
	if(IsEntityAlive(ZNPC.m_iWearable4) && !b_EntityCantBeColoured[ZNPC.m_iWearable4])
	{
		SetEntityRenderMode(ZNPC.m_iWearable4, RENDER_TRANSCOLOR);
		SetEntityRenderColor(ZNPC.m_iWearable4, 0, 0, 0, 150);
		SetEntPropFloat(ZNPC.m_iWearable4, Prop_Send, "m_fadeMinDist", 600.0);
		SetEntPropFloat(ZNPC.m_iWearable4, Prop_Send, "m_fadeMaxDist", 700.0);
	}
	if(IsEntityAlive(ZNPC.m_iWearable5) && !b_EntityCantBeColoured[ZNPC.m_iWearable5])
	{
		SetEntityRenderMode(ZNPC.m_iWearable5, RENDER_TRANSCOLOR);
		SetEntityRenderColor(ZNPC.m_iWearable5, 0, 0, 0, 150);
		SetEntPropFloat(ZNPC.m_iWearable5, Prop_Send, "m_fadeMinDist", 600.0);
		SetEntPropFloat(ZNPC.m_iWearable5, Prop_Send, "m_fadeMaxDist", 700.0);
	}
	if(IsEntityAlive(ZNPC.m_iWearable6) && !b_EntityCantBeColoured[ZNPC.m_iWearable6])
	{
		SetEntityRenderMode(ZNPC.m_iWearable6, RENDER_TRANSCOLOR);
		SetEntityRenderColor(ZNPC.m_iWearable6, 0, 0, 0, 150);
		SetEntPropFloat(ZNPC.m_iWearable6, Prop_Send, "m_fadeMinDist", 600.0);
		SetEntPropFloat(ZNPC.m_iWearable6, Prop_Send, "m_fadeMaxDist", 700.0);
	}
	if(IsEntityAlive(ZNPC.m_iWearable7) && !b_EntityCantBeColoured[ZNPC.m_iWearable7])
	{
		SetEntityRenderMode(ZNPC.m_iWearable7, RENDER_TRANSCOLOR);
		SetEntityRenderColor(ZNPC.m_iWearable7, 0, 0, 0, 150);
		SetEntPropFloat(ZNPC.m_iWearable7, Prop_Send, "m_fadeMinDist", 600.0);
		SetEntPropFloat(ZNPC.m_iWearable7, Prop_Send, "m_fadeMaxDist", 700.0);
	}
	if(IsEntityAlive(ZNPC.m_iWearable8) && !b_EntityCantBeColoured[ZNPC.m_iWearable8])
	{
		SetEntityRenderMode(ZNPC.m_iWearable8, RENDER_TRANSCOLOR);
		SetEntityRenderColor(ZNPC.m_iWearable8, 0, 0, 0, 150);
		SetEntPropFloat(ZNPC.m_iWearable8, Prop_Send, "m_fadeMinDist", 600.0);
		SetEntPropFloat(ZNPC.m_iWearable8, Prop_Send, "m_fadeMaxDist", 700.0);
	}

	fl_Extra_Damage[iNpc] *= 1.05;
	SetEntityRenderMode(iNpc, RENDER_TRANSCOLOR);
	SetEntityRenderColor(iNpc, 0, 0, 0, 150);
	SetEntPropFloat(iNpc, Prop_Send, "m_fadeMinDist", 600.0);
	SetEntPropFloat(iNpc, Prop_Send, "m_fadeMaxDist", 700.0);
	b_NoHealthbar[iNpc] = 1;
#if defined ZR
	GiveNpcOutLineLastOrBoss(iNpc, false);
	b_thisNpcHasAnOutline[iNpc] = true;
#endif

	/*
	float SelfPosParanormal[3];
	float AllyPosParanormal[3];
	float flDistanceToTargetParanormal = GetVectorDistance(SelfPosParanormal, AllyPosParanormal, true);
	if(flDistanceToTargetParanormal < (100.0 * 100.0))
	{
		fl_Extra_Speed[iNpc] *= 2.0;
	}
	if(flDistanceToTargetParanormal > (100.0 * 100.0))
	{
		fl_Extra_Speed[iNpc] *= 0.5;
	}
	*/

}

void Ragdolled_Start(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(!IsValidClient(victim))
		return;
	
	if(IsValidEntity(Apply_StatusEffect.WearableUse))
		return;
	int entity, i;
	while(TF2U_GetWearable(victim, entity, i))
	{
		SetEntProp(entity, Prop_Send, "m_fEffects", GetEntProp(entity, Prop_Send, "m_fEffects") | EF_NODRAW);
	}

	int ragdoll = CreateEntityByName("prop_ragdoll");
	if(!IsValidEntity(ragdoll))
		return;
	
	
	char modelName[256];
	GetClientModel(victim, modelName, 256);
	
	DispatchKeyValue(ragdoll, "model", modelName);
	DispatchKeyValue(ragdoll, "spawnflags", "4");

	//no collisions
	SetEntProp(ragdoll, Prop_Data, "m_nSolidType", 2);
	SetEntityCollisionGroup(ragdoll, 0);

	float flPos[3];
	GetEntPropVector(victim, Prop_Data, "m_vecAbsOrigin", flPos);
	float angles[3];
	GetEntPropVector(victim, Prop_Send, "m_angRotation", angles);
	flPos[2] += 40.0;
	DispatchSpawn(ragdoll);
	SetEntPropEnt(ragdoll, Prop_Data, "m_hOwnerEntity", victim);
	float SubjectAbsVelocity[3];
	GetEntPropVector(victim, Prop_Data, "m_vecAbsVelocity", SubjectAbsVelocity);
	ScaleVector(SubjectAbsVelocity, 100.0);
	TeleportEntity(ragdoll, flPos, angles, SubjectAbsVelocity);    
	CBaseCombatCharacter(ragdoll).SetNextThink(GetGameTime());
	SDKHook(ragdoll, SDKHook_ThinkPost, ThinkRagdoll_Post);

	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	Apply_StatusEffect.WearableUse = EntIndexToEntRef(ragdoll);
	E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
}
static void ThinkRagdoll_Post(int entity)
{
	int owner = GetEntPropEnt(entity, Prop_Send, "m_hOwnerEntity");
	if(!IsValidEntity(owner))
		return;

	CBaseCombatCharacter(entity).SetNextThink(GetGameTime());

	CClotBody npc = view_as<CClotBody>(entity);
	

	/*
	if(npc.m_flNextRunTime < GetGameTime(npc.index))
	{
		return;
	}
	*/
	

	if(npc.m_flNextThinkTime > GetGameTime(npc.index))
	{
		return;
	}
	npc.m_flNextThinkTime = GetGameTime(npc.index) + 0.25;
		//code wont work, speed is capped
	float flPosRagdoll[3];
	GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", flPosRagdoll);
	
	float flPosPlayer[3];
	GetEntPropVector(owner, Prop_Data, "m_vecAbsOrigin", flPosPlayer);
	float flSetOrigin[3];
	flSetOrigin = flPosPlayer;
	flSetOrigin[2] = flPosRagdoll[2];

	float flDistanceToTarget = GetVectorDistance(flPosPlayer, flPosRagdoll);
	

	// apply velocity 
	if(flDistanceToTarget < 40.0)
		return;
	static float angles[3];
	GetVectorAnglesTwoPoints(flPosRagdoll, flPosPlayer, angles);

	static float velocity[3];
	GetAngleVectors(angles, velocity, NULL_VECTOR, NULL_VECTOR);
	ScaleVector(velocity, (flDistanceToTarget * 100.0));
	if(flDistanceToTarget < 80.0)
	{
		TeleportEntity(entity, NULL_VECTOR, NULL_VECTOR, velocity);
	}
	else
	{
		TeleportEntity(entity, flSetOrigin, NULL_VECTOR, velocity);    
	}
	//teleport them 0.25 seconds into future.

}
stock void SetLocalRagdollDelay(DataPack pack)
{
	pack.Reset();
	int entity = EntRefToEntIndex(pack.ReadCell());
	if(!IsValidEntity(entity))
	{
		delete pack;
		return;
	}
	float vel[3];
	vel[0] = pack.ReadFloat();
	vel[1] = pack.ReadFloat();
	vel[2] = pack.ReadFloat();
	delete pack;   
	TeleportEntity(entity, vel, NULL_VECTOR, NULL_VECTOR);     
}
void Ragdolled_End(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(!IsValidEntity(Apply_StatusEffect.WearableUse))
		return;

	if(!IsValidClient(victim))
		return;
	
	RemoveEntity(Apply_StatusEffect.WearableUse);
	if(!b_HideCosmeticsPlayer[victim])
	{
		int entity, i;
		while(TF2U_GetWearable(victim, entity, i))
		{
			SetEntProp(entity, Prop_Send, "m_fEffects", GetEntProp(entity, Prop_Send, "m_fEffects") &~ EF_NODRAW);
		}
	}
	else
	{
		int entity, i;
		while(TF2U_GetWearable(victim, entity, i))
		{
			if(Viewchanges_NotAWearable(victim, entity))
				SetEntProp(entity, Prop_Send, "m_fEffects", GetEntProp(entity, Prop_Send, "m_fEffects") &~ EF_NODRAW);
		}
	}
}
void SteamHappy_Prefix_Start(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(IsValidEntity(Apply_StatusEffect.WearableUse))
		return;

	CClotBody npc = view_as<CClotBody>(victim);
	int Wearable = npc.EquipItem("head", "models/zombie_riot/steamhappy_hat_8.mdl");
	
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	Apply_StatusEffect.WearableUse = EntIndexToEntRef(Wearable);
	E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
}

static const char ScrambledBlacklist[][] =
{
	"Stalker Prefix",
	"Stalker Prefix Nerf",
	"7 Heavy Souls",
	"Aleph Prefix",
	"Asexual Prefix",
	"Modifier+ Prefix",
	"Decapitate",
	"Red Mist",
	"Call of the Heartbroken",
	"Nothing There Internal",
};

ArrayList ScrambledBuffList;
ArrayList ScrambledDebuffList;

static void ScrambledPrefix_Think(int entity, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(Apply_StatusEffect.DataForUse > GetGameTime())
		return;
	
	if (!ScrambledBuffList)
	{
		ScrambledBuffList = new ArrayList(sizeof(StatusEffect));
		
		StatusEffect effect;
		int length = AL_StatusEffects.Length;
		
		for (int i = 0; i < length; i++)
		{
			AL_StatusEffects.GetArray(i, effect);
			
			// only buffs
			if (!effect.Positive)
				continue;
			
			// skip effects with hud changes to avoid errors
			if (effect.HudDisplay_Func != INVALID_FUNCTION)
				continue;
			
			// skip blacklisted effects
			bool blacklisted;
			for (int j = 0; j < sizeof(ScrambledBlacklist); j++)
			{
				if (StrContains(effect.BuffName, ScrambledBlacklist[j]) == 0)
				{
					blacklisted = true;
					break;
				}
			}
			
			if (blacklisted)
				continue;
			
			ScrambledBuffList.PushArray(effect);
		}
	}
	
	if (!ScrambledDebuffList)
	{
		ScrambledDebuffList = new ArrayList(sizeof(StatusEffect));
		
		StatusEffect effect;
		int length = AL_StatusEffects.Length;
		
		for (int i = 0; i < length; i++)
		{
			AL_StatusEffects.GetArray(i, effect);
			
			// only debuffs
			if (effect.Positive)
				continue;
			
			// skip effects with hud changes to avoid errors
			if (effect.HudDisplay_Func != INVALID_FUNCTION)
				continue;
			
			// skip blacklisted effects
			bool blacklisted;
			for (int j = 0; j < sizeof(ScrambledBlacklist); j++)
			{
				if (StrContains(effect.BuffName, ScrambledBlacklist[j]) == 0)
				{
					blacklisted = true;
					break;
				}
			}
			
			if (blacklisted)
				continue;
			
			ScrambledDebuffList.PushArray(effect);
		}
	}
	
	int ArrayPosition = E_AL_StatusEffects[entity].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	Apply_StatusEffect.DataForUse = GetGameTime() + 10.1;
	E_AL_StatusEffects[entity].SetArray(ArrayPosition, Apply_StatusEffect);
	
	int effects, tries;
	
	StatusEffect effect;
	int length = ScrambledBuffList.Length;
	
	// set buffs
	while (effects < 3 && tries < 15)
	{
		tries++;
		
		ScrambledBuffList.GetArray(GetURandomInt() % length, effect);
		char buffName[64];
		strcopy(buffName, sizeof(buffName), effect.BuffName);
		if (HasSpecificBuff(entity, buffName))
			continue;
		
		ApplyStatusEffect(entity, entity, buffName, 10.0);
		effects++;
	}
	
	length = ScrambledDebuffList.Length;
	effects = 0;
	tries = 0;
	
	// set debuffs
	while (effects < 3 && tries < 15)
	{
		tries++;
		
		ScrambledDebuffList.GetArray(GetURandomInt() % length, effect);
		char buffName[64];
		strcopy(buffName, sizeof(buffName), effect.BuffName);
		if (HasSpecificBuff(entity, buffName))
			continue;
		
		ApplyStatusEffect(entity, entity, buffName, 10.0);
		effects++;
	}
}

static void IndecisivePrefix_Start(int entity, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	int ArrayPosition = E_AL_StatusEffects[entity].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	Apply_StatusEffect.WearableUse = GetTeam(entity); // using this variable to store the original team
	E_AL_StatusEffects[entity].SetArray(ArrayPosition, Apply_StatusEffect);
}

static void IndecisivePrefix_End(int entity, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	int team = Apply_StatusEffect.WearableUse;
	if (GetTeam(entity) == team)
		return;
	
	SetTeam(entity, team);
}

static void IndecisivePrefix_Think(int entity, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(Apply_StatusEffect.DataForUse > GetGameTime())
		return;
	
	// This entity was born neutral??? We have nothing to do!
	if (Apply_StatusEffect.WearableUse <= 1)
		return;
	
	if (GetTeam(entity) == 1)
	{
		// Resetting their team
		Apply_StatusEffect.DataForUse = GetGameTime() + 10.0;
		SetTeam(entity, Apply_StatusEffect.WearableUse);
	}
	else
	{
		// Setting them to neutral
		Apply_StatusEffect.DataForUse = GetGameTime() + 5.0;
		SetTeam(entity, 1);
	}
	
	int ArrayPosition = E_AL_StatusEffects[entity].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	E_AL_StatusEffects[entity].SetArray(ArrayPosition, Apply_StatusEffect);
}

static void DepressingPrefix_Start(int entity, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(IsValidEntity(Apply_StatusEffect.WearableUse))
		return;

	float flPos[3];
	GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", flPos);
	int ParticleEffect = ParticleEffectAt_Parent(flPos, "env_rain_002_256", entity, "", {0.0,0.0,368.0})
	
	int ArrayPosition = E_AL_StatusEffects[entity].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	Apply_StatusEffect.WearableUse = EntIndexToEntRef(ParticleEffect);
	E_AL_StatusEffects[entity].SetArray(ArrayPosition, Apply_StatusEffect);
}

static void DepressingPrefix_Think(int entity, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(Apply_StatusEffect.DataForUse > GetGameTime())
		return;
	
	int ArrayPosition = E_AL_StatusEffects[entity].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	Apply_StatusEffect.DataForUse = GetGameTime() + 1.0;
	E_AL_StatusEffects[entity].SetArray(ArrayPosition, Apply_StatusEffect);
	
	const float distance = 768.0;
	
	float entityPos[3], targetPos[3];
	WorldSpaceCenter(entity, entityPos);
#if defined ZR
	for (int client = 1; client <= MaxClients; client++)
	{
		if (IsClientInGame(client) && IsEntityAlive(client) && dieingstate[client] == 0)
		{
			WorldSpaceCenter(client, targetPos);
			if (GetVectorDistance(entityPos, targetPos) < distance)
				ApplyStatusEffect(entity, client, "Depressed", 1.5);
		}
	}
#endif
	
	for (int i = 0; i < i_MaxcountNpcTotal; i++)
    {
		int target = EntRefToEntIndexFast(i_ObjectsNpcsTotal[i]);
		if (target != INVALID_ENT_REFERENCE)
		{
			WorldSpaceCenter(target, targetPos);
			if (GetVectorDistance(entityPos, targetPos) < distance)
				ApplyStatusEffect(entity, target, "Depressed", 1.5);
		}
	}
}

void WhimsicalPrefix_Start(int entity, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(IsValidEntity(Apply_StatusEffect.WearableUse))
		return;
	
	if(IsValidEntity(Apply_StatusEffect.WearableUse2))
		return;
	
	CClotBody npc = view_as<CClotBody>(entity);
	int Wearable = npc.EquipItem("head", "models/player/items/pyro/pyro_hat.mdl");
	int Wearable2 = npc.EquipItem("head", "models/weapons/c_models/c_lollichop/c_lollichop.mdl");
	
	NpcColourCosmetic_ViaPaint(Wearable, GetURandomInt() % (16777215 + 1));
	NpcColourCosmetic_ViaPaint(Wearable2, GetURandomInt() % (16777215 + 1)); // The lollichop is paintable!
	
	SetEntPropFloat(Wearable, Prop_Send, "m_flModelScale", 1.5);
	
	int ArrayPosition = E_AL_StatusEffects[entity].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	Apply_StatusEffect.WearableUse = EntIndexToEntRef(Wearable);
	Apply_StatusEffect.WearableUse2 = EntIndexToEntRef(Wearable2);
	E_AL_StatusEffects[entity].SetArray(ArrayPosition, Apply_StatusEffect);
}

static void PartyPopperPrefix_Start(int entity, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if (entity > MaxClients || !IsClientInGame(entity))
		return;
	
	UTIL_ScreenFade(entity, 33, 800, FFADE_OUT, 255, 156, 233, 10);
}

static void PartyPopperPrefix_End(int entity, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if (!IsValidEntity(entity) || (entity > MaxClients && !b_ThisWasAnNpc[entity]))
		return;
	
	if (entity <= MaxClients)
	{
		UTIL_ScreenFade(entity, 0, 0, FFADE_PURGE, 255, 156, 233, 10);
		UTIL_ScreenFade(entity, 66, 1, FFADE_IN, 255, 156, 233, 10);
		return;
	}

#if defined ZR
	if (!IsEntityAlive(entity, true))
		RequestFrames(PartyPopperPrefix_DelayExplosion, 2, entity);
#endif
}

static void PartyPopperPrefix_Think(int entity, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if (entity > MaxClients || !IsClientInGame(entity))
		return;
	
	UTIL_ScreenFade(entity, 0, 0, FFADE_PURGE, 255, 156, 233, 10);
	UTIL_ScreenFade(entity, 800, 800, FFADE_IN, 255, 156, 233, 10);
	
	if (!IsEntityAlive(entity))
	{
		PartyPopperPrefix_DelayExplosion(entity);
		int ArrayPosition = E_AL_StatusEffects[entity].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
		Apply_StatusEffect.TimeUntillOver = 0.0;
		E_AL_StatusEffects[entity].SetArray(ArrayPosition, Apply_StatusEffect);
	}
}

static void PartyPopperPrefix_DelayExplosion(int entity)
{
	if(!IsValidEntity(entity))
		return;
	
	float DamageDeal = 10.0;
#if defined ZR
	DamageDeal = float(CurrentCash);
	DamageDeal *= 0.5;
	if(DamageDeal <= 100.0)
		DamageDeal = 100.0;
#endif
	
	CClotBody npc = view_as<CClotBody>(entity);
	bool shouldGib = npc.m_bGib;
	bool wasTeamkiller = b_NpcIsTeamkiller[entity];
	
	npc.m_bGib = true;
	b_NpcIsTeamkiller[entity] = true;
	Explode_Logic_Custom(DamageDeal,
	entity,
	entity,
	-1,
	_,
	200.0,
	_,
	_,
	true,
	99,
	false,
	0.01,
	_,
	PartyPopperPrefix_BeforeExplosionHit);
	
	npc.m_bGib = shouldGib;
	b_NpcIsTeamkiller[entity] = wasTeamkiller;
	
	float pos[3];
	GetAbsOrigin(entity, pos);
	ParticleEffectAt(pos, "bday_confetti");
	EmitGameSoundToAll("Game.HappyBirthdayNoiseMaker", entity, .origin = pos);
	
	int lighty = CreateEntityByName("light_dynamic");
	if(lighty != -1)
	{
		TeleportEntity(lighty, pos, {0.0,0.0,0.0}, NULL_VECTOR);
		
		DispatchKeyValue(lighty, "brightness", "5");
		DispatchKeyValue(lighty, "spotlight_radius", "500");
		DispatchKeyValue(lighty, "distance", "500");
		DispatchKeyValue(lighty, "_light", "255 192 203 200");
		DispatchSpawn(lighty);
		ActivateEntity(lighty);
		AcceptEntityInput(lighty, "LightOn");
		b_EntityCantBeColoured[lighty] = true;
		CreateTimer(2.0, Timer_RemoveEntity, EntIndexToEntRef(lighty), TIMER_FLAG_NO_MAPCHANGE);
		CreateTimer(0.1, Timer_ReduceLighting, EntIndexToEntRef(lighty), TIMER_FLAG_NO_MAPCHANGE|TIMER_REPEAT);
	}
}

public Action Timer_ReduceLighting(Handle timer, any entid)
{
	int entity = EntRefToEntIndex(entid);
	if(IsValidEntity(entity))
	{
		float brightness = GetEntPropFloat(entity, Prop_Send, "m_Radius");
		brightness -= 50.0;
		if(brightness <= 0.0)
			brightness = 0.0;
		SetEntPropFloat(entity, Prop_Send, "m_Radius", brightness);
		SetEntPropFloat(entity, Prop_Send, "m_SpotRadius", brightness);
		return Plugin_Continue;
	}
	else
		return Plugin_Stop;
}

static void PartyPopperPrefix_BeforeExplosionHit(int entity, int victim, float &damage, int weapon)
{
	if (entity == victim)
		return;
	
	const float buffDuration = 15.0;
	
	if (victim <= MaxClients)
	{
		damage = 0.0;
		
		if (!VIPBuilding_Active())
		{
			ApplyStatusEffect(entity, victim, "Party Popper Prefix", buffDuration);
			ApplyStatusEffect(entity, victim, "Nightmare Terror", buffDuration);
			Client_Shake(victim, _, 8.0, 20.0, 1.5, false);
		}
	}
	else if (GetTeam(victim) == 2)
	{
		// Friendly npcs
		ApplyStatusEffect(entity, victim, "Party Popper Prefix", buffDuration);
	}
	else
	{
		// Enemy npcs
		ApplyStatusEffect(entity, victim, "Party Popper Prefix", 9999.0);
	}
}

#define WARNING_VERTICALOFFSET 60.0

static void WarningPrefix_Start(int entity, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(IsValidEntity(Apply_StatusEffect.WearableUse))
		return;
	
	float pos[3], ang[3], maxs[3];
	float originalPos[3];
	GetAbsOrigin(entity, pos);
	GetEntPropVector(entity, Prop_Data, "m_vecMaxs", maxs);
	
	pos[2] += WARNING_VERTICALOFFSET + maxs[2];
	originalPos = pos;
	
	int wearable = CreateEntityByName("func_rotating");
	if (wearable != -1)
	{
		SetEntPropEnt(wearable, Prop_Send, "m_hOwnerEntity", entity);
		DispatchKeyValue(wearable, "spawnflags", "81"); // Start ON / Client-side Rotation / Not Solid
		DispatchKeyValue(wearable, "maxspeed", "150");
		DispatchSpawn(wearable);
		
		TeleportEntity(wearable, pos);
		
		SetVariantString("!activator");
		AcceptEntityInput(wearable, "SetParent", entity);
		
		MakeObjectIntangeable(wearable);
	}
	
	int model = CreateEntityByName("prop_dynamic");
	if (model != -1)
	{
		DispatchKeyValue(model, "solid", "0");
		SetEntPropEnt(model, Prop_Send, "m_hOwnerEntity", entity);
		SetEntityModel(model, "models/props_medical/street_sign002.mdl");
		DispatchKeyValue(model, "disableshadows", "1");
		DispatchKeyValue(model, "disablereceivingshadows", "1");
		DispatchSpawn(model);
		
		TeleportEntity(model, pos);
		
		SetVariantString("!activator");
		AcceptEntityInput(model, "SetParent", wearable);
		
		SetEntityRenderColor(model, 255, 210, 0, 255);
		MakeObjectIntangeable(model);
	}
	
	int model2 = CreateEntityByName("prop_dynamic");
	if (model2 != -1)
	{
		DispatchKeyValue(model2, "solid", "0");
		SetEntPropEnt(model2, Prop_Send, "m_hOwnerEntity", entity);
		SetEntityModel(model2, "models/props_medical/street_sign002.mdl");
		DispatchKeyValue(model, "disableshadows", "1");
		DispatchKeyValue(model, "disablereceivingshadows", "1");
		DispatchSpawn(model2);
		
		ang[1] -= 180.0;
		TeleportEntity(model2, pos, ang);
		
		SetVariantString("!activator");
		AcceptEntityInput(model2, "SetParent", wearable);
		
		SetEntityRenderColor(model2, 255, 210, 0, 255);
		MakeObjectIntangeable(model2);
	}
	
	int light = CreateEntityByName("light_dynamic");
	if(light != -1)
	{
		DispatchKeyValue(light, "brightness", "10");
		DispatchKeyValue(light, "spotlight_radius", "50");
		DispatchKeyValue(light, "distance", "50");
		DispatchKeyValue(light, "_light", "255 255 255 255");
		DispatchKeyValue(light, "pitch", "-180");
		DispatchKeyValue(light, "angles", "-180 0 0");
		DispatchKeyValue(light, "spawnflags", "1"); // Do not light world
		DispatchSpawn(light);
		ActivateEntity(light);
		AcceptEntityInput(light, "LightOn");
		b_EntityCantBeColoured[light] = true;
		
		pos = originalPos;
		pos[0] += 32.0;
		
		TeleportEntity(light, pos, NULL_VECTOR, NULL_VECTOR);
		SetVariantString("!activator");
		AcceptEntityInput(light, "SetParent", wearable);
	}
	
	int light2 = CreateEntityByName("light_dynamic");
	if(light2 != -1)
	{
		DispatchKeyValue(light2, "brightness", "10");
		DispatchKeyValue(light2, "spotlight_radius", "50");
		DispatchKeyValue(light2, "distance", "50");
		DispatchKeyValue(light2, "_light", "255 255 255 255");
		DispatchKeyValue(light2, "pitch", "180");
		DispatchKeyValue(light2, "angles", "180 0 0");
		DispatchKeyValue(light2, "spawnflags", "1"); // Do not light world
		DispatchSpawn(light2);
		ActivateEntity(light2);
		AcceptEntityInput(light2, "LightOn");
		b_EntityCantBeColoured[light2] = true;
		
		pos = originalPos;
		pos[0] -= 32.0;
		
		TeleportEntity(light2, pos, NULL_VECTOR, NULL_VECTOR);
		SetVariantString("!activator");
		AcceptEntityInput(light2, "SetParent", wearable);
	}
	
	int ArrayPosition = E_AL_StatusEffects[entity].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	Apply_StatusEffect.WearableUse = EntIndexToEntRef(wearable);
	E_AL_StatusEffects[entity].SetArray(ArrayPosition, Apply_StatusEffect);
}

#define MAXSINKING_STACKS 5
int SinkingDebuffIndex;
int MemorialDebuffIndex;
void StatusEffects_HeartBroken()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Sinking");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "Si");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= 0.0;
	//Make sure it isnt ignored, set it to 0.0, on need for extra func checks either.
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.OnTakeDamage_PostVictim	= Sinking_TakeDamageAttackerPost;
	data.OnTakeDamage_DealFunc 		= Sinking_DamageDealFunc;
	data.HudDisplay_Func 			= Func_SinkingMaxStacks;
	SinkingDebuffIndex = StatusEffect_AddGlobal(data);

	
	strcopy(data.BuffName, sizeof(data.BuffName), "Decapitate");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "DE");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	//Make sure it isnt ignored, set it to 0.0, on need for extra func checks either.
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.OnBuffStarted				= Decapitate_Start;
	data.OnBuffEndOrDeleted			= Decapitate_End;
	StatusEffect_AddGlobal(data);

	
	strcopy(data.BuffName, sizeof(data.BuffName), "Memorial Possession");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "MP");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	//Make sure it isnt ignored, set it to 0.0, on need for extra func checks either.
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.AttackspeedBuff			= (1.0 / 1.5);
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.OnBuffStarted				= Memorial_Possession_Start;
	data.OnBuffEndOrDeleted			= Memorial_Possession_End;
	data.HudDisplay_Func 			= Func_MemorialMaxStacks;
	MemorialDebuffIndex = StatusEffect_AddGlobal(data);

	
	strcopy(data.BuffName, sizeof(data.BuffName), "HB In Parry");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	//Make sure it isnt ignored, set it to 0.0, on need for extra func checks either.
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "HB Parried");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	//Make sure it isnt ignored, set it to 0.0, on need for extra func checks either.
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Coffin Target");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	//Make sure it isnt ignored, set it to 0.0, on need for extra func checks either.
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	
	strcopy(data.BuffName, sizeof(data.BuffName), "Call of the Heartbroken Internal");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	//Make sure it isnt ignored, set it to 0.0, on need for extra func checks either.
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Coffin's Return");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "CR");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	//Make sure it isnt ignored, set it to 0.0, on need for extra func checks either.
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.OnTakeDamage_PostAttacker	= TakeDamagePostAtttacker_CoffinsReturn;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Call of the Heartbroken Weakened");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "WEAK");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageTakenMulti 			= 0.6;
	data.DamageDealMulti			= 0.6;
	//Make sure it isnt ignored, set it to 0.0, on need for extra func checks either.
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true;
	data.MovementspeedModifPlayer	= 0.9;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Call of the Heartbroken");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "H");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.75;
	data.DamageDealMulti			= 0.25;
	//Make sure it isnt ignored, set it to 0.0, on need for extra func checks either.
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true;
	data.MovementspeedModifPlayer	= 1.1;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.OnBuffStarted				= CallOfHeartBroken_Start;
	data.OnBuffStoreRefresh			= CallOfHeartBroken_Start;
	data.OnBuffEndOrDeleted			= CallOfHeartBroken_End;
	data.HudDisplay_Func 			= Func_HeartBrokenHud;
	data.TimerRepeatCall_Func 		= CallOfHeartBroken_Timer;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Tremor");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "T");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 18; //0 means ignored
	data.SlotPriority				= 1; //if its higher, then the lower version is entirely ignored.
	data.HudDisplay_Func 			= Func_TremorDisplay;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Tremor - Scorch");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "TS");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 18; //0 means ignored
	data.SlotPriority				= 2; //if its higher, then the lower version is entirely ignored.
	data.HudDisplay_Func 			= Func_TremorScorchDisplay;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Stagger");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "∮");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageTakenMulti 			= 0.3;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 19; //0 means ignored
	data.SlotPriority				= 1;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Stagger+");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "∯");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageTakenMulti 			= 0.45;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 19; //0 means ignored
	data.SlotPriority				= 2;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Stagger++");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "∰");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageTakenMulti 			= 0.6;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 19; //0 means ignored
	data.SlotPriority				= 3;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Tiantui Star");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "★");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageDealMulti			= 0.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true;
	data.Slot						= 20; //0 means ignored
	data.SlotPriority				= 1;
	data.OnTakeDamage_DealFunc		= TiantuiDamageDealFunc;
	data.OnBuffStarted				= TiantuiStart;
	data.OnBuffStoreRefresh			= TiantuiStart;
	data.OnBuffEndOrDeleted			= TiantuiEnd;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Shin - Tiantui Star");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "心");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageDealMulti			= 0.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true;
	data.Slot						= 20; //0 means ignored
	data.SlotPriority				= 2;
	data.OnTakeDamage_DealFunc		= TiantuiShinDamageDealFunc;
	data.OnBuffStarted				= TiantuiStart;
	data.OnBuffStoreRefresh			= TiantuiStart;
	data.OnBuffEndOrDeleted			= TiantuiEnd;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Overheat");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "♨");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageTakenMulti 			= 0.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0;
	data.OnTakeDamage_TakenFunc		= OverheatDamageTakenFunc;
	StatusEffect_AddGlobal(data);
}
void TakeDamagePostAtttacker_CoffinsReturn(int attacker, int victim, float damage, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype)
{
	
	int OwnerAttach = -1;
	for (int i = 1; i <= MaxClients; i++)
	{
		if(!Apply_StatusEffect.TotalOwners[i])
			continue;
		if(!IsValidClient(i))
			continue;

		OwnerAttach = i;
		break;
	}
	if(OwnerAttach == -1)
		return;
		
	if(HasSpecificBuff(attacker, "Call of the Heartbroken Weakened"))
		return;
#if defined ZR
	GiveCoffinOnDamage(OwnerAttach,victim, damage * 0.75);
#endif
}
static float TiantuiDamageDeal(int attacker, int victim, float basedamage, float bonus, float multi)
{
	if(i_HexCustomDamageTypes[victim] & ZR_DAMAGE_DO_NOT_APPLY_BURN_OR_BLEED)
		return 0.0;
	
	float vel[3];
	GetEntPropVector(attacker, Prop_Data, "m_vecVelocity", vel);
	float speed1 = GetVectorLength(vel) + bonus;
	if(HasSpecificBuff(attacker, "Overheat"))
		bonus += 200.0;

	GetEntPropVector(victim, Prop_Data, "m_vecVelocity", vel);
	float speed2 = GetVectorLength(vel);

	float diff = (speed1 - speed2) / 4000.0;
	if(diff > 0.2)
	{
		diff = 0.2;
	}
	else if(diff < 0.075)
	{
		diff = 0.0;
	}

	return (basedamage * diff * multi) - (basedamage * 0.5);
}
static float TiantuiDamageDealFunc(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype, float basedamage, float DamageBuffExtraScaling)
{
	return TiantuiDamageDeal(attacker, victim, basedamage, 100.0, 0.5);
}
static float TiantuiShinDamageDealFunc(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype, float basedamage, float DamageBuffExtraScaling)
{
	return TiantuiDamageDeal(attacker, victim, basedamage, 300.0, 1.0);
}
static void TiantuiStart(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	if(IsValidEntity(Apply_StatusEffect.WearableUse))
		return;

	float flPos[3];
	GetEntPropVector(victim, Prop_Data, "m_vecAbsOrigin", flPos);
	int ParticleEffect = ParticleEffectAt_Parent(flPos, "utaunt_arcane_yellow_glow", victim, "", {0.0,0.0,0.0});
	if(victim <= MaxClients)
		AddEntityToThirdPersonTransitMode(victim, ParticleEffect);
	
	Apply_StatusEffect.WearableUse = EntIndexToEntRef(ParticleEffect);
	E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
}
static void TiantuiEnd(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{

	if(!IsValidEntity(Apply_StatusEffect.WearableUse))
		return;
	RemoveEntity(Apply_StatusEffect.WearableUse);
}
static float OverheatDamageTakenFunc(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype)
{
	float ratio = GetEntProp(victim, Prop_Data, "m_iHealth") / float(ReturnEntityMaxHealth(victim));
	
	if(ratio > 1.0)
		ratio = 1.0;
	
	return 0.5 + (ratio * 0.5);
}

int StaggerTypeTarget(int victim)
{
	if(HasSpecificBuff(victim, "Stagger++"))
		return 3;
	
	if(HasSpecificBuff(victim, "Stagger+"))
		return 2;
	
	if(HasSpecificBuff(victim, "Stagger"))
		return 1;
		
	return 0;
}
#define MAX_RANGE_HEARTBROKEN 900.0
static void CallOfHeartBroken_Timer(int entity, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
#if defined ZR
	int OwnerAttach = -1;
	for (int i = 1; i <= MaxClients; i++)
	{
		if(!Apply_StatusEffect.TotalOwners[i])
			continue;
		if(!IsValidClient(i))
			continue;

		OwnerAttach = i;
		break;
	}

	int ArrayPosition = E_AL_StatusEffects[entity].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);

	bool KillVictim = false;
	if(OwnerAttach == -1)
		KillVictim = true;
	else
	{
		if(!IsEntityAlive(OwnerAttach, _, true))
			KillVictim = true;

		if(!IsHeartBroken(OwnerAttach))
			KillVictim = true;
	}


	if(KillVictim)
	{
		Apply_StatusEffect.TimeUntillOver = 0.0;
		SDKHooks_TakeDamage(entity, entity, entity, 99999.0, DMG_TRUEDAMAGE, _, _, _, true);
		E_AL_StatusEffects[entity].SetArray(ArrayPosition, Apply_StatusEffect);
		ForcePlayerSuicide(entity);
		return;
	}
	
	if(dieingstate[entity] == 0 && !IsEntityAlive(entity))
	{
		Apply_StatusEffect.TimeUntillOver = 0.0;
		E_AL_StatusEffects[entity].SetArray(ArrayPosition, Apply_StatusEffect);
		return;
	}
	float flPos[3];
	GetEntPropVector(OwnerAttach, Prop_Data, "m_vecAbsOrigin", flPos);
	float flMe[3];
	GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", flMe);
	float flDistanceToTarget = GetVectorDistance(flMe, flPos, true);
	if(flDistanceToTarget > (MAX_RANGE_HEARTBROKEN * MAX_RANGE_HEARTBROKEN))
	{
		ApplyStatusEffect(entity, entity, "Call of the Heartbroken Weakened", 0.5);
		if(IsValidEntity(Apply_StatusEffect.WearableUse))
		{
			SetEntityRenderColor(EntRefToEntIndex(Apply_StatusEffect.WearableUse), 125, 0, 0, 255);
		}
	}
	else
	{
		if(IsValidEntity(Apply_StatusEffect.WearableUse))
		{
			SetEntityRenderColor(EntRefToEntIndex(Apply_StatusEffect.WearableUse), 65, 0, 125, 255);
		}
	}
	ApplyLastmanOrDyingOverlay(entity);
	
	E_AL_StatusEffects[entity].SetArray(ArrayPosition, Apply_StatusEffect);

	spawnRing_Vectors(flPos, MAX_RANGE_HEARTBROKEN * 2.0, 0.0, 0.0, 5.0, "materials/sprites/laserbeam.vmt", 125, 0, 255, 200, 1, 0.45, 10.0, 0.0, 1, _, entity);
#endif
}

#define MAXMEMORIAL_HITS 2
void CallOfHeartBroken_Start(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
#if defined ZR
	if(!IsValidEntity(victim))
		return;
		
	int OwnerAttach = -1;
	for (int i = 1; i <= MaxClients; i++)
	{
		if(!Apply_StatusEffect.TotalOwners[i])
			continue;
		if(!IsValidClient(i))
			continue;

		OwnerAttach = i;
		break;
	}

	//
	//no downs
	i_AmountDowned[victim] = 55;
	if(OwnerAttach == -1 || !IsEntityAlive(OwnerAttach, _, true))
	{
		SDKHooks_TakeDamage(victim, victim, victim, 99999.0, DMG_TRUEDAMAGE, _, _, _, true);
		ForcePlayerSuicide(victim);
		return;
	}
	int i,entity;
	while(TF2U_GetWearable(victim, entity, i))
	{
		if(i_WeaponVMTExtraSetting[entity] != -1)
			continue;

		SetEntityRenderMode(entity, RENDER_TRANSCOLOR);
		SetEntityRenderColor(entity, 125, 0, 255, 125);
	}
	SetEntityRenderMode(victim, RENDER_TRANSCOLOR);
	SetEntityRenderColor(victim, 125, 0, 255, 125);
	
	if(IsValidEntity(Apply_StatusEffect.WearableUse))
		return;
	f_OneShotProtectionTimer[victim] = GetGameTime() + Apply_StatusEffect.TimeUntillOver + 1; // 60 second cooldown
	int laser = ConnectWithBeam(OwnerAttach, victim, 65, 0, 125, 4.0, 4.0, 0.0, CHAIN_BEAM);
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	Apply_StatusEffect.WearableUse = EntIndexToEntRef(laser);
	E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
#endif	
}


void Func_HeartBrokenHud(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int SizeOfChar, char[] HudToDisplay)
{
	//only display to client
	Format(HudToDisplay, SizeOfChar, "H(%.1f)", Apply_StatusEffect.TimeUntillOver - GetGameTime());
}

void CallOfHeartBroken_End(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
#if defined ZR
	if(!IsValidEntity(Apply_StatusEffect.WearableUse))
		return;


	RemoveEntity(Apply_StatusEffect.WearableUse);

	if(!IsEntityAlive(victim))
		return;
	if(HasSpecificBuff(victim, "Call of the Heartbroken Internal"))
	{
		float PosMe[3];
		GetEntPropVector(victim, Prop_Data, "m_vecAbsOrigin", PosMe);
		PosMe[2] += 45.0;
		TE_Particle("halloween_boss_death_cloud", PosMe, NULL_VECTOR, NULL_VECTOR, victim, _, _, _, _, _, _, _, _, _, 0.0);

		EmitAmbientSound(HeartBroken_Dissapear[GetRandomInt(0, sizeof(HeartBroken_Dissapear) - 1)], PosMe, _, 80, _ , 1.0);
		RemoveRagdollDo = true;
		SDKHooks_TakeDamage(victim, victim, victim, 99999.0, DMG_TRUEDAMAGE, _, _, _, true);
		ForcePlayerSuicide(victim);
		return;
	}
	
	float PosMe[3];
	GetEntPropVector(victim, Prop_Data, "m_vecAbsOrigin", PosMe);
	DHook_RespawnPlayer(victim);
	ForcePlayerCrouch(victim, false);
	DataPack pack;
	CreateDataTimer(0.1, Timer_DelayTele, pack, TIMER_FLAG_NO_MAPCHANGE);
	pack.WriteCell(GetClientUserId(victim));
	pack.WriteFloat(PosMe[0]);
	pack.WriteFloat(PosMe[1]);
	pack.WriteFloat(PosMe[2]);
#endif
}


void Decapitate_Start(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(!IsValidEntity(victim))
		return;

	Attributes_SetMulti(victim, 2, 2.0);

}
void Decapitate_End(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(!IsValidEntity(victim))
		return;

	Attributes_SetMulti(victim, 2, 1.0 / (2.0));
}
float Sinking_DamageDealFunc(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype)
{
	if(!HasSpecificBuff(victim, "Call of the Heartbroken"))
	{
		if(!Apply_StatusEffect.TotalOwners[victim])
			return 1.0;
		if(RoundToNearest(Apply_StatusEffect.DataForUse) < MAXSINKING_STACKS)
			return 1.0;
	}
	
	return 0.9;
}
void Func_SinkingMaxStacks(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int SizeOfChar, char[] HudToDisplay)
{
	//only display to client
	if(attacker == -1)
	{
		Format(HudToDisplay, SizeOfChar, "Si");
	}
	else
	{
		if(HasSpecificBuff(attacker, "Call of the Heartbroken") || Apply_StatusEffect.TotalOwners[attacker])
		{
			if(RoundToNearest(Apply_StatusEffect.DataForUse) >= MAXSINKING_STACKS)
				Format(HudToDisplay, SizeOfChar, "Si");
			else
				Format(HudToDisplay, SizeOfChar, "Si(%i/%i)", RoundToNearest(Apply_StatusEffect.DataForUse), MAXSINKING_STACKS);
		}
		else
			Format(HudToDisplay, SizeOfChar, "");
	}
}

void Sinking_TakeDamageAttackerPost(int attacker, int victim, float damage, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype)
{
	if(attacker == victim)
		return;
	if(!Apply_StatusEffect.TotalOwners[attacker] && !HasSpecificBuff(attacker, "Call of the Heartbroken"))
		return;
		
	if(i_HexCustomDamageTypes[victim] & ZR_DAMAGE_DO_NOT_APPLY_BURN_OR_BLEED)
		return;
	if(!StatusEffects_SinkingDebuffMaxStacks(victim))
		return;
	StartBleedingTimer(victim, attacker, damage * 0.025, 5, -1, damagetype, 0);
}
stock void StatusEffects_SinkingDebuffAdd(int victim, int valuetoadd)
{
	if(!E_AL_StatusEffects[victim])
		return;

	static StatusEffect Apply_MasterStatusEffect;
	static E_StatusEffect Apply_StatusEffect;
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(SinkingDebuffIndex , E_StatusEffect::BuffIndex);
	if(ArrayPosition != -1)
	{
		E_AL_StatusEffects[victim].GetArray(ArrayPosition, Apply_StatusEffect);
		AL_StatusEffects.GetArray(Apply_StatusEffect.BuffIndex, Apply_MasterStatusEffect);
		if(Apply_StatusEffect.TimeUntillOver >= GetGameTime())
		{
			if(RoundToNearest(Apply_StatusEffect.DataForUse) >= MAXSINKING_STACKS)
			{
				//we at max.
				return;
			}
			Apply_StatusEffect.DataForUse += float(valuetoadd);
			E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
		}
	}
	

}
stock bool StatusEffects_SinkingDebuffMaxStacks(int victim)
{
	if(!E_AL_StatusEffects[victim])
		return false;
	
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(SinkingDebuffIndex, E_StatusEffect::BuffIndex);
	if(ArrayPosition != -1)
	{
		E_StatusEffect Apply_StatusEffect;
		E_AL_StatusEffects[victim].GetArray(ArrayPosition, Apply_StatusEffect);
		if(Apply_StatusEffect.TimeUntillOver >= GetGameTime())
		{
			if(RoundToNearest(Apply_StatusEffect.DataForUse) >= 5)
			{
				//we at max.
				return true;
			}
		}
	}
	

	return false;
}
static void Func_TremorDisplay(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int SizeOfChar, char[] HudToDisplay)
{
	Format(HudToDisplay, SizeOfChar, "T(%d)", RoundToNearest(Apply_StatusEffect.DataForUse));
}
static void Func_TremorScorchDisplay(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int SizeOfChar, char[] HudToDisplay)
{
	Format(HudToDisplay, SizeOfChar, "TS(%d)", RoundToNearest(Apply_StatusEffect.DataForUse));
}
stock void StatusEffects_TremorDebuffAdd(int victim, int valuetoadd, float time)
{
	if(!E_AL_StatusEffects[victim])
		return;

	static StatusEffect Apply_MasterStatusEffect;
	static E_StatusEffect Apply_StatusEffect;

	int length = E_AL_StatusEffects[victim].Length;
	for(int i; i < length; i++)
	{
		E_AL_StatusEffects[victim].GetArray(i, Apply_StatusEffect);
		AL_StatusEffects.GetArray(Apply_StatusEffect.BuffIndex, Apply_MasterStatusEffect);
		if(Apply_MasterStatusEffect.Slot == 18)
		{
			Apply_StatusEffect.DataForUse += float(valuetoadd);
			if(Apply_StatusEffect.DataForUse > 99.0)
			{
				Apply_StatusEffect.DataForUse = 99.0;
			}
			else if(Apply_StatusEffect.DataForUse < 1.0)
			{
				Apply_StatusEffect.DataForUse = 1.0;
			}

			Apply_StatusEffect.TimeUntillOver += time;
			E_AL_StatusEffects[victim].SetArray(i, Apply_StatusEffect);

			break;
		}
	}
}
stock int StatusEffects_TremorDebuffGet(int victim, float &timeleft = 0.0, char name[64] = "")
{
	if(!E_AL_StatusEffects[victim])
		return 0;

	static StatusEffect Apply_MasterStatusEffect;
	static E_StatusEffect Apply_StatusEffect;

	int length = E_AL_StatusEffects[victim].Length;
	for(int i; i < length; i++)
	{
		E_AL_StatusEffects[victim].GetArray(i, Apply_StatusEffect);
		AL_StatusEffects.GetArray(Apply_StatusEffect.BuffIndex, Apply_MasterStatusEffect);
		if(Apply_MasterStatusEffect.Slot == 18)
		{
			timeleft = Apply_StatusEffect.TimeUntillOver - GetGameTime();
			if(timeleft > 0.0)
			{
				strcopy(name, sizeof(name), Apply_MasterStatusEffect.BuffName);
				return RoundFloat(Apply_StatusEffect.DataForUse);
			}
		}
	}

	return 0;
}

void Memorial_Possession_Start(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(!IsValidEntity(victim) || victim > MaxClients)
		return;

	/*
	int ModelIndex = GetEntProp(owner, Prop_Send, "m_nModelIndex");
	char model[PLATFORM_MAX_PATH];
	ModelIndexToString(ModelIndex, model, PLATFORM_MAX_PATH);
	int WearableDo = TF2_CreateGlow_White(model, owner, GetEntPropFloat(owner, Prop_Send, "m_flModelScale"));
	if(IsValidEntity(WearableDo))
	{
		SetEntProp(WearableDo, Prop_Send, "m_bGlowEnabled", false);
		SetEntityRenderMode(WearableDo, RENDER_ENVIRONMENTAL);
		TE_SetupParticleEffect("utaunt_elebound_purple_glow", PATTACH_ABSORIGIN_FOLLOW, WearableDo);
		TE_WriteNum("m_bControlPoint1", WearableDo);	
		TE_SendToAll();
	}
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	Apply_StatusEffect.WearableUse = EntIndexToEntRef(WearableDo);

	E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
	*/
}
void Memorial_Possession_End(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(!IsValidEntity(victim) || victim > MaxClients)
		return;

	if(!IsValidEntity(Apply_StatusEffect.WearableUse))
		return;
	
	RemoveEntity(Apply_StatusEffect.WearableUse);
	
}

void Func_MemorialMaxStacks(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int SizeOfChar, char[] HudToDisplay)
{
	//only display to client
	if(RoundToNearest(Apply_StatusEffect.DataForUse) >= MAXMEMORIAL_HITS)
		Format(HudToDisplay, SizeOfChar, "MP", RoundToNearest(Apply_StatusEffect.DataForUse), MAXMEMORIAL_HITS);
	else
		Format(HudToDisplay, SizeOfChar, "MP(%i/%i)", RoundToNearest(Apply_StatusEffect.DataForUse), MAXMEMORIAL_HITS);

}

stock void StatusEffects_MemorialDebuffAdd(int victim, int valuetoadd)
{
	if(!E_AL_StatusEffects[victim])
		return;

	static StatusEffect Apply_MasterStatusEffect;
	static E_StatusEffect Apply_StatusEffect;
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(MemorialDebuffIndex , E_StatusEffect::BuffIndex);
	if(ArrayPosition != -1)
	{
		E_AL_StatusEffects[victim].GetArray(ArrayPosition, Apply_StatusEffect);
		AL_StatusEffects.GetArray(Apply_StatusEffect.BuffIndex, Apply_MasterStatusEffect);
		if(Apply_StatusEffect.TimeUntillOver >= GetGameTime())
		{
			if(RoundToNearest(Apply_StatusEffect.DataForUse) >= MAXMEMORIAL_HITS)
			{
				//we at max.
				return;
			}
			Apply_StatusEffect.DataForUse += float(valuetoadd);
			E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
		}
	}
	

}
stock bool StatusEffects_MemorialDebuffMaxStacks(int victim)
{
	if(!E_AL_StatusEffects[victim])
		return false;
	
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(MemorialDebuffIndex, E_StatusEffect::BuffIndex);
	if(ArrayPosition != -1)
	{
		E_StatusEffect Apply_StatusEffect;
		E_AL_StatusEffects[victim].GetArray(ArrayPosition, Apply_StatusEffect);
		if(Apply_StatusEffect.TimeUntillOver >= GetGameTime())
		{
			if(RoundToNearest(Apply_StatusEffect.DataForUse) >= MAXMEMORIAL_HITS)
			{
				//we at max.
				return true;
			}
		}
	}
	

	return false;
}

int ShieldBuffindex;
void StatusEffects_ShieldLogic()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Shielding");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "SH");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.0;
	data.DamageDealMulti			= -1.0;
	//Make sure it isnt ignored, set it to 0.0, on need for extra func checks either.
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.OnTakeDamage_TakenFunc 	= Shielding_DamageTakenFunc;
	data.HudDisplay_Func 			= Func_ShieldingHud;
	data.OnBuffEndOrDeleted			= Shielding_End;
	ShieldBuffindex = StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Shielding Cooldown");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.Positive 					= false;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Shielding Reduce");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "sr");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.Positive 					= false;
	StatusEffect_AddGlobal(data);
}

void Shielding_End(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(victim <= MaxClients)
		TF2_RemoveCondition(victim, TFCond_RuneResist);
}
stock void Shielding_Add(int victim, int valuetoadd)
{
	if(!E_AL_StatusEffects[victim])
		return;

	static StatusEffect Apply_MasterStatusEffect;
	static E_StatusEffect Apply_StatusEffect;
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(ShieldBuffindex , E_StatusEffect::BuffIndex);
	if(ArrayPosition != -1)
	{
		E_AL_StatusEffects[victim].GetArray(ArrayPosition, Apply_StatusEffect);
		AL_StatusEffects.GetArray(Apply_StatusEffect.BuffIndex, Apply_MasterStatusEffect);
		if(Apply_StatusEffect.TimeUntillOver >= GetGameTime())
		{
#if defined ZR
			if(!(HasSpecificBuff(victim, "Shielding Cooldown") && OperaMute_WeaponHas(victim)))
				if(victim <= MaxClients)
					TF2_AddCondition(victim, TFCond_RuneResist, 999999.9);
#endif
			Apply_StatusEffect.DataForUse += float(valuetoadd);
			E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
		}
	}
}


stock void Shielding_CapAt(int victim, int ValueCap)
{
	if(!E_AL_StatusEffects[victim])
		return;

	static StatusEffect Apply_MasterStatusEffect;
	static E_StatusEffect Apply_StatusEffect;
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(ShieldBuffindex , E_StatusEffect::BuffIndex);
	if(ArrayPosition != -1)
	{
		E_AL_StatusEffects[victim].GetArray(ArrayPosition, Apply_StatusEffect);
		AL_StatusEffects.GetArray(Apply_StatusEffect.BuffIndex, Apply_MasterStatusEffect);
		if(Apply_StatusEffect.TimeUntillOver >= GetGameTime())
		{
			if(Apply_StatusEffect.DataForUse >= float(ValueCap))
				Apply_StatusEffect.DataForUse = float(ValueCap);

			E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
		}
	}
}
float Shielding_DamageTakenFunc(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype, float &damage)
{
	if(CheckInHud())
		return 1.0;
#if defined ZR
	if(HasSpecificBuff(victim, "Shielding Cooldown") && OperaMute_WeaponHas(victim))
	{
		return 1.0;
	}
#endif
	float CurrentShield = Apply_StatusEffect.DataForUse;
	
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	float ArmorDmgRes = 1.0;
	int dmg_through_armour = RoundToCeil(damage * (1.0 - ArmorDmgRes));

	if(RoundToCeil(damage * ArmorDmgRes) >= CurrentShield)
	{
		int damage_received_after_calc;
		damage_received_after_calc = RoundToCeil(damage - CurrentShield);
		CurrentShield = 0.0;
		damage = float(damage_received_after_calc);
		if(victim <= MaxClients)
			TF2_RemoveCondition(victim, TFCond_RuneResist);
	}
	else
	{
		CurrentShield -= damage * ArmorDmgRes;
		damage = 0.0;
		damage += float(dmg_through_armour);
	}
	
	if(f_AniSoundSpam[victim] < GetGameTime())
	{
		f_AniSoundSpam[victim] = GetGameTime() + 0.2;
		switch(GetRandomInt(1,4))
		{
			case 1:
			{
				EmitSoundToAll("player/resistance_heavy1.wav", victim,_,70);
				EmitSoundToAll("player/resistance_heavy1.wav", victim,_,70);
			}
			case 2:
			{
				EmitSoundToAll("player/resistance_heavy2.wav", victim,_,70);
				EmitSoundToAll("player/resistance_heavy2.wav", victim,_,70);
			}
			case 3:
			{
				EmitSoundToAll("player/resistance_heavy3.wav", victim,_,70);
				EmitSoundToAll("player/resistance_heavy3.wav", victim,_,70);
			}
			case 4:
			{
				EmitSoundToAll("player/resistance_heavy4.wav", victim,_,70);
				EmitSoundToAll("player/resistance_heavy4.wav", victim,_,70);
			}
		}
		
		float WorldSpaceVec[3]; WorldSpaceCenter(victim, WorldSpaceVec);
		
		TE_Particle("spell_batball_impact_red", WorldSpaceVec, NULL_VECTOR, NULL_VECTOR, -1, _, _, _, _, _, _, _, _, _, 0.0);
	}
	Apply_StatusEffect.DataForUse = CurrentShield;
	if(CurrentShield <= 0.0)
	{
		//EmitSoundToClient(victim, "npc/assassin/ball_zap1.wav", victim, SNDCHAN_STATIC, 60, _, 1.0, GetRandomInt(95,105));
		Apply_StatusEffect.TimeUntillOver = 0.0;

		//used for opera
		ApplyStatusEffect(victim, victim, "Shielding Cooldown", 3.0);
	}
	E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
	return 1.0;
}	
void Func_ShieldingHud(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int SizeOfChar, char[] HudToDisplay)
{
#if defined ZR
	//only display to client
	if(OperaMute_WeaponHas(victim))
	{
		float debuff_duration = 0.0;
		if(HasSpecificBuff(victim, "Shielding Cooldown", .duration = debuff_duration))
		{
			Format(HudToDisplay, SizeOfChar, "SH[%i / %.1f]", RoundToNearest(Apply_StatusEffect.DataForUse), debuff_duration);
			return;	
		}
		else
		{
			TF2_AddCondition(victim, TFCond_RuneResist, 999999.9);
		}
	}
#endif
	Format(HudToDisplay, SizeOfChar, "SH[%i]", RoundToNearest(Apply_StatusEffect.DataForUse));
}
#if defined ZR
void StatusEffects_Red_Mist()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Mark Of Prey");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "✫");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	//Make sure it isnt ignored, set it to 0.0, on need for extra func checks either.
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Ego Manifestation");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "ↂ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageTakenMulti 			= 0.90; //15% less dmg taken
	data.DamageDealMulti			= 0.30; //35% more dmg dealt
	//Make sure it isnt ignored, set it to 0.0, on need for extra func checks either.
	data.MovementspeedModif			= -1.0;
	data.MovementspeedModifPlayer	= 1.1;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true;
	data.OnTakeDamage_TakenFunc 	= EgoLastman_DamageTakenFunc;
	data.OnTakeDamage_DealFunc 		= EgoLastman_DamageDealFunc;
	data.OnBuffStarted				= EgoManifest_Start;
	data.OnBuffStoreRefresh			= EgoManifest_Refresh;
	data.OnBuffEndOrDeleted			= EgoManifest_End;
	data.Status_SpeedFunc 			= EgoManifestation_SpeedVunc;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Ego Grace");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	//Make sure it isnt ignored, set it to 0.0, on need for extra func checks either.
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Red Mist Onrush");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⋙");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageTakenMulti 			= 0.75; //25% less dmg taken
	data.DamageDealMulti			= 0.0; //25% more dmg dealt
	//Make sure it isnt ignored, set it to 0.0, on need for extra func checks either.
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Savagery Buff");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "✚");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageTakenMulti 			= 0.25; //75% less dmg taken
	data.DamageDealMulti			= -1.0;
	//Make sure it isnt ignored, set it to 0.0, on need for extra func checks either.
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Influence of the bodies");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "ॐ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageTakenMulti 			= 0.50; //50% less dmg taken
	data.DamageDealMulti			= -1.0;
	//Make sure it isnt ignored, set it to 0.0, on need for extra func checks either.
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Red_Mist_Strength");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⬆");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= 0.0;
	//Make sure it isnt ignored, set it to 0.0, on need for extra func checks either.
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.HudDisplay_Func 			= Func_RM_StrengthDisplay;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Red Mist Counter");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⚔");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	//Make sure it isnt ignored, set it to 0.0, on need for extra func checks either.
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.HudDisplay_Func 			= Func_RM_CounterAmount_Display;
	StatusEffect_AddGlobal(data);

	
	//no translations
	strcopy(data.BuffName, sizeof(data.BuffName), "Red Mist Horrizontal");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "RD");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	//Make sure it isnt ignored, set it to 0.0, on need for extra func checks either.
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.HudDisplay_Func 			= Func_HorrizontalSlashCD;
	StatusEffect_AddGlobal(data);
	
	
	//no translations
	strcopy(data.BuffName, sizeof(data.BuffName), "Red Mist Vertical");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "RD");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	//Make sure it isnt ignored, set it to 0.0, on need for extra func checks either.
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.HudDisplay_Func 			= Func_Ego_VerticalSlashCD;
	StatusEffect_AddGlobal(data);
}
#endif
void StatusEffects_Barracks()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Barrack Defense Overclock 1");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "[+]");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageTakenMulti 			= 0.9;
	data.DamageDealMulti			= 0.0;
	//Make sure it isnt ignored, set it to 0.0, on need for extra func checks either.
	data.MovementspeedModif			= 0.95;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Barrack Defense Overclock 2");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "[++]");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageTakenMulti 			= 0.85;
	data.DamageDealMulti			= -1.0;
	//Make sure it isnt ignored, set it to 0.0, on need for extra func checks either.
	data.MovementspeedModif			= 0.9;
	data.MovementspeedModifPlayer	= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Barrack Defense Overclock 3");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "[+++]");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageTakenMulti 			= 0.8;
	data.DamageDealMulti			= -1.0;
	//Make sure it isnt ignored, set it to 0.0, on need for extra func checks either.
	data.MovementspeedModif			= 0.85;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Barrack Defense Overclock 4");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "[++++]");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageTakenMulti 			= 0.75;
	data.DamageDealMulti			= -1.0;
	//Make sure it isnt ignored, set it to 0.0, on need for extra func checks either.
	data.MovementspeedModif			= 0.8;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Barrack Offense Overclock 1");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "[*]");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= 0.1;
	//Make sure it isnt ignored, set it to 0.0, on need for extra func checks either.
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.AttackspeedBuff			= 0.95;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Barrack Offense Overclock 2");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "[**]");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= 0.15;
	//Make sure it isnt ignored, set it to 0.0, on need for extra func checks either.
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.AttackspeedBuff			= 0.90;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Barrack Offense Overclock 3");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "[***]");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= 0.2;
	//Make sure it isnt ignored, set it to 0.0, on need for extra func checks either.
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.AttackspeedBuff			= 0.85;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Barrack Offense Overclock 4");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "[****]");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= 0.25;
	//Make sure it isnt ignored, set it to 0.0, on need for extra func checks either.
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.AttackspeedBuff			= 0.8;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Healing Decay");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "[!]");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	//Make sure it isnt ignored, set it to 0.0, on need for extra func checks either.
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Desperation");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "DP");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= 0.15;
	//Make sure it isnt ignored, set it to 0.0, on need for extra func checks either.
	data.MovementspeedModif			= 1.5;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = true;
	data.AttackspeedBuff			= 0.85;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Vulnerability Hex");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "VH");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageTakenMulti 			= 0.15;
	data.DamageDealMulti			= -1.0;
	//Make sure it isnt ignored, set it to 0.0, on need for extra func checks either.
	data.MovementspeedModif			= 0.15;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Weakening Hex");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "WH");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= 0.85;
	//Make sure it isnt ignored, set it to 0.0, on need for extra func checks either.
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.AttackspeedBuff			= 1.15;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Small Hex");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "SH");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageTakenMulti 			= 0.05;
	data.DamageDealMulti			= 0.95;
	//Make sure it isnt ignored, set it to 0.0, on need for extra func checks either.
	data.MovementspeedModif			= 0.05;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.AttackspeedBuff			= 1.05;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
}

#if defined ZR
static void EgoManifest_Start(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	float flPos[3];
	GetEntPropVector(victim, Prop_Data, "m_vecAbsOrigin", flPos);
	int ParticleEffect = ParticleEffectAt_Parent(flPos, "dragons_fury_effect", victim, "", {0.0,0.0,0.0});
	CreateTimer(1.0, Timer_RemoveEntity, EntIndexToEntRef(ParticleEffect), TIMER_FLAG_NO_MAPCHANGE);
	Ego_RedMistInitMusicTemp(victim);
	
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	if(!IsValidEntity(Apply_StatusEffect.WearableUse))
	{
		ParticleEffect = ParticleEffectAt_Parent(flPos, "utaunt_aestheticlogo_red_mist", victim, "", {0.0,0.0,0.0});
		Apply_StatusEffect.WearableUse = EntIndexToEntRef(ParticleEffect);
	}
	if(!IsValidEntity(Apply_StatusEffect.WearableUse2) && IsValidClient(victim))
	{
		int viewmodelModel;
		viewmodelModel = EntRefToEntIndex(i_Viewmodel_PlayerModel[victim]);
		if(IsValidEntity(viewmodelModel))
		{
			GetAttachment(viewmodelModel, "eyeglow_L", flPos, NULL_VECTOR);
			int particle = ParticleEffectAt(flPos, "raygun_projectile_red_crit_trail", 0.0);
			AddEntityToThirdPersonTransitMode(victim, particle);
			SetParent(viewmodelModel, particle, "eyeglow_L");
			Apply_StatusEffect.WearableUse2 = EntIndexToEntRef(particle);
		}
	}

	E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
}
static void EgoManifest_Refresh(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	int ParticleEffect;
	float flPos[3];
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	if(!IsValidEntity(Apply_StatusEffect.WearableUse))
	{
		ParticleEffect = ParticleEffectAt_Parent(flPos, "utaunt_aestheticlogo_red_mist", victim, "", {0.0,0.0,0.0});
		Apply_StatusEffect.WearableUse = EntIndexToEntRef(ParticleEffect);
	}
	if(!IsValidEntity(Apply_StatusEffect.WearableUse2) && IsValidClient(victim))
	{
		int viewmodelModel;
		viewmodelModel = EntRefToEntIndex(i_Viewmodel_PlayerModel[victim]);
		if(IsValidEntity(viewmodelModel))
		{
			GetAttachment(viewmodelModel, "eyeglow_L", flPos, NULL_VECTOR);
			int particle = ParticleEffectAt(flPos, "raygun_projectile_red_crit_trail", 0.0);
			AddEntityToThirdPersonTransitMode(victim, particle);
			SetParent(viewmodelModel, particle, "eyeglow_L");
			Apply_StatusEffect.WearableUse2 = EntIndexToEntRef(particle);
		}
	}
	
	E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
}
static void EgoManifest_End(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(IsValidEntity(Apply_StatusEffect.WearableUse))
		RemoveEntity(Apply_StatusEffect.WearableUse);
	if(IsValidEntity(Apply_StatusEffect.WearableUse2))
		RemoveEntity(Apply_StatusEffect.WearableUse2);
	EmitCustomToAll("#zombiesurvival/red_mist_lastman.mp3", victim, SNDCHAN_STATIC, 80, SND_STOP, 1.0);
}


void Ego_RedMistInitMusicTemp(int client)
{
	float MusicExtend = 2.0;
	EmitCustomToAll("#zombiesurvival/red_mist_lastman.mp3", client, SNDCHAN_STATIC, 80, SND_CHANGEVOL, 1.0);
	if(b_ThisWasAnNpc[client])
	{
		MusicExtend = 15.0;
	}
	DataPack pack;
	CreateDataTimer(0.25, Ego_RedMistMusicDo, pack, TIMER_FLAG_NO_MAPCHANGE|TIMER_REPEAT);
	pack.WriteCell(EntIndexToEntRef(client));
	pack.WriteFloat(GetGameTime() + MusicExtend);
}


public Action Ego_RedMistMusicDo(Handle timer, DataPack pack)
{
	pack.Reset();
	int client = EntRefToEntIndex(pack.ReadCell());
	if(!IsValidEntity(client))
		return Plugin_Stop;
	float TimeUntillEnd = pack.ReadFloat();
	float TimeUntillSnap = TimeUntillEnd - GetGameTime();
	TimeUntillSnap *= 0.5;

	EmitCustomToAll("#zombiesurvival/red_mist_lastman.mp3", client, SNDCHAN_STATIC, 80, SND_CHANGEVOL, TimeUntillSnap);
	if(GetGameTime() >= TimeUntillEnd)
	{
		EmitCustomToAll("#zombiesurvival/red_mist_lastman.mp3", client, SNDCHAN_STATIC, 80, SND_STOP, 1.0);
		return Plugin_Stop;
	}
	return Plugin_Continue;
}

float EgoManifestation_SpeedVunc(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(LastMann)
		return 1.0;
	else
		return 1.25;
}


float EgoLastman_DamageTakenFunc(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype)
{
	if(LastMann)
		return 0.95;

	return 0.9;
}	

float EgoLastman_DamageDealFunc(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype, float basedamage, float DamageBuffExtraScaling)
{
	if(LastMann)
		return 0.2;

	return 0.3;
}
#endif
void Gore_Prefix_End(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if (!b_ThisWasAnNpc[victim] || IsEntityAlive(victim))
		return;
	
	for(int i; i < 20; i++)
		Npc_DoGibLogic(victim, 1.0, true);
}

void Gore_TakeDamageAttackerPost(int attacker, int victim, float damage, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype)
{
	if(Apply_StatusEffect.DataForUse > GetGameTime())
	{
		return;
	}
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	Apply_StatusEffect.DataForUse = GetGameTime() + 0.35;
	E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
	Npc_DoGibLogic(victim, 1.0, true);
}

void AlephPrefix_End(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if (!b_ThisWasAnNpc[victim] || !IsEntityAlive(victim))
		return;
	
	RemoveSpecificBuff(victim, "Infinite Will");
}

void Aleph_TakeDamageAttackerPost(int attacker, int victim, float damage, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype)
{
	if(Apply_StatusEffect.DataForUse > GetGameTime())
	{
		return;
	}
	ApplyStatusEffect(victim, victim, "Infinite Will", 99999.9);
	float maxhealth = float(ReturnEntityMaxHealth(victim));
	if(float(GetEntProp(victim, Prop_Data, "m_iHealth")) >= maxhealth * 0.5)
		return;
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	Apply_StatusEffect.DataForUse = FAR_FUTURE;
	E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
	ApplyStatusEffect(victim, victim, "Ego Manifestation", 99999.0);
	ApplyStatusEffect(victim, victim, "Shin - Tiantui Star", 99999.9);
	ApplyStatusEffect(victim, victim, "Aleph All Prefix", 99999.9);
	RemoveSpecificBuff(victim, "Infinite Will");
	ApplyStatusEffect(victim, victim, "Infinite Will", 10.0);
}
void StatusEffects_Fridge()
{
	StatusEffect data;

	strcopy(data.BuffName, sizeof(data.BuffName), "Fridge Food");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "+");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.TimerRepeatCall_Func 		= FridgeFoodTimer;
	StatusEffect_AddGlobal(data);
}

static void FridgeFoodTimer(int entity, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	//make it not as aggressive
	if(f_TimeUntillNormalHeal[entity] > (GetGameTime() + 1.0))
	{
		int ArrayPosition = E_AL_StatusEffects[entity].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
		Apply_StatusEffect.TimeUntillOver = 0.0;
		E_AL_StatusEffects[entity].SetArray(ArrayPosition, Apply_StatusEffect);
		return;
	}
#if defined ZR
	if(dieingstate[entity] != 0)
		return;
#endif
	float MaxHealthPerc = float(ReturnEntityMaxHealth(entity));
	MaxHealthPerc *= 0.015;
	HealEntityGlobal(entity, entity, MaxHealthPerc, _, 0.0, _);
}
#if defined ZR
int PoiseIndex;
int FragileIndex;
void StatusEffects_IndexNurseFather()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Poise");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "℘");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.HudDisplay_Func 			= Func_PoiseShow;
	PoiseIndex = StatusEffect_AddGlobal(data);

	
	strcopy(data.BuffName, sizeof(data.BuffName), "Fragile");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⭙");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.OnTakeDamage_TakenFunc 	= Fragile_DamageTakenFunc;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.HudDisplay_Func 			= Func_FragileAddStuff;
	FragileIndex = StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Index Father Dodge");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⮌");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.OnTakeDamage_TakenFunc 	= Func_Dodge_TakeDamage;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.HudDisplay_Func 			= Func_DodgesHud;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Shin - Rien");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "心");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageDealMulti			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0;
	data.OnBuffStarted				= TiantuiStart;
	data.OnBuffStoreRefresh			= TiantuiStart;
	data.OnBuffEndOrDeleted			= TiantuiEnd;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Grace Of Prescript");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "ℬ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageDealMulti			= 0.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0;
	data.HudDisplay_Func 			= Func_GraceOfPrescript;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Grace Of Prescript Fancy");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageDealMulti			= 0.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0;
	data.OnBuffStarted				= GraceStart;
	data.OnBuffStoreRefresh			= GraceStart;
	data.OnBuffEndOrDeleted			= GraceEnd;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Sizzling Wound");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "๏");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageDealMulti			= 0.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0;
	data.TimerRepeatCall_Func 		= SizzlingWound_Timer;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Indulgence in Prescripts");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "[ℬ]");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageDealMulti			= 0.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Furioso Charges");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "ℱ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageDealMulti			= 0.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0;
	data.HudDisplay_Func 			= Func_FuriosoHud;
	StatusEffect_AddGlobal(data);
	
	strcopy(data.BuffName, sizeof(data.BuffName), "Furioso Ability");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageDealMulti			= 0.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0;
	data.OnBuffStarted				= FuriosoAbilityStart;
	data.OnBuffStoreRefresh			= FuriosoAbilityStart;
	data.OnBuffEndOrDeleted			= FuriosoAbilityEnd;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Karmic Consequence");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⋁");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageDealMulti			= 0.9;
	data.DamageTakenMulti			= 0.25;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Comfort in Hard Times");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "^^");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageDealMulti			= 0.05;
	data.DamageTakenMulti			= 0.95;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);
}

static void SizzlingWound_Timer(int entity, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(Apply_StatusEffect.DataForUse > GetGameTime())
	{
		return;
	}
	Apply_StatusEffect.DataForUse = GetGameTime() + 25.0;
	StartBleedingTimer(entity, 0,2.0, 3, -1, DMG_TRUEDAMAGE, 0);
	NPC_Ignite(entity, 0,2.0, -1, 5.0);
	int ArrayPosition = E_AL_StatusEffects[entity].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	E_AL_StatusEffects[entity].SetArray(ArrayPosition, Apply_StatusEffect);

	//spray particles
}

float Fragile_DamageTakenFunc(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype, float basedamage, float DamageBuffExtraScaling)
{
	return (basedamage * ((Apply_StatusEffect.DataForUse * 0.025) * DamageBuffExtraScaling));
}	
#define MAXPOISE_COUNT 100
#define MAXFRAGILITY_COUNT 25

stock void StatusEffects_PoiseAddStuff(int victim, int value, float time)
{
	if(HasSpecificBuff(victim, "Shin - Rien"))
		StatusEffects_PoiseAddStuff_Internal(victim, 1, 0.5);

	StatusEffects_PoiseAddStuff_Internal(victim, value, time);
}
stock int StatusEffects_PoiseReturnCount(int victim)
{
	if(!E_AL_StatusEffects[victim])
		return 0;
	static StatusEffect Apply_MasterStatusEffect;
	static E_StatusEffect Apply_StatusEffect;
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(PoiseIndex , E_StatusEffect::BuffIndex);
	if(ArrayPosition != -1)
	{
		E_AL_StatusEffects[victim].GetArray(ArrayPosition, Apply_StatusEffect);
		AL_StatusEffects.GetArray(Apply_StatusEffect.BuffIndex, Apply_MasterStatusEffect);
		if(Apply_StatusEffect.TimeUntillOver >= GetGameTime())
		{
			return RoundFloat(Apply_StatusEffect.DataForUse);
		}
	}
	return 0;

}
stock void StatusEffects_PoiseAddStuff_Internal(int victim, int value, float time)
{
	ApplyStatusEffect(victim, victim, "Poise", 0.5);
	if(!E_AL_StatusEffects[victim])
		return;

	static StatusEffect Apply_MasterStatusEffect;
	static E_StatusEffect Apply_StatusEffect;
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(PoiseIndex , E_StatusEffect::BuffIndex);
	if(ArrayPosition != -1)
	{
		E_AL_StatusEffects[victim].GetArray(ArrayPosition, Apply_StatusEffect);
		AL_StatusEffects.GetArray(Apply_StatusEffect.BuffIndex, Apply_MasterStatusEffect);
		if(Apply_StatusEffect.TimeUntillOver >= GetGameTime())
		{
			Apply_StatusEffect.DataForUse += float(value);
			if(RoundToNearest(Apply_StatusEffect.DataForUse) >= MAXPOISE_COUNT)
			{
				Apply_StatusEffect.DataForUse = float(MAXPOISE_COUNT);
			}
			Apply_StatusEffect.TimeUntillOver += time;
			if(Apply_StatusEffect.TimeUntillOver - GetGameTime() >= 25.0)
			{
				Apply_StatusEffect.TimeUntillOver = GetGameTime() + 25.0;
			}
			E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
		}
	}
}

void Func_PoiseShow(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int SizeOfChar, char[] HudToDisplay)
{
	Format(HudToDisplay, SizeOfChar, "℘(%i/%.1f)", RoundFloat(Apply_StatusEffect.DataForUse) , Apply_StatusEffect.TimeUntillOver - GetGameTime());
}


stock void StatusEffects_FragileAddStuff(int applier, int victim, int value, float time)
{
	ApplyStatusEffect(applier, victim, "Fragile", 0.5);
	if(!E_AL_StatusEffects[victim])
		return;

	static StatusEffect Apply_MasterStatusEffect;
	static E_StatusEffect Apply_StatusEffect;
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(FragileIndex , E_StatusEffect::BuffIndex);
	if(ArrayPosition != -1)
	{
		E_AL_StatusEffects[victim].GetArray(ArrayPosition, Apply_StatusEffect);
		AL_StatusEffects.GetArray(Apply_StatusEffect.BuffIndex, Apply_MasterStatusEffect);
		if(Apply_StatusEffect.TimeUntillOver >= GetGameTime())
		{
			Apply_StatusEffect.DataForUse += float(value);
			if(RoundToNearest(Apply_StatusEffect.DataForUse) >= MAXFRAGILITY_COUNT)
			{
				Apply_StatusEffect.DataForUse = float(MAXFRAGILITY_COUNT);
			}
			Apply_StatusEffect.TimeUntillOver += time;
			if(Apply_StatusEffect.TimeUntillOver - GetGameTime() >= 30.0)
			{
				Apply_StatusEffect.TimeUntillOver = GetGameTime() + 30.0;
			}
			E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
		}
	}
}

void Func_FragileAddStuff(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int SizeOfChar, char[] HudToDisplay)
{
	if(attacker == -1)
	{
		Format(HudToDisplay, SizeOfChar, "⭙");
	}
	else
	{
		if(!Apply_StatusEffect.TotalOwners[attacker])
			Format(HudToDisplay, SizeOfChar, "⭙");
		else
			Format(HudToDisplay, SizeOfChar, "⭙(%i/%.1f)", RoundFloat(Apply_StatusEffect.DataForUse) , Apply_StatusEffect.TimeUntillOver - GetGameTime());
	}
}

void DoDodgeEffect(int victim)
{
	float chargerPos[3];
	GetEntPropVector(victim, Prop_Data, "m_vecAbsOrigin", chargerPos);
	chargerPos[2] += 90.0;
	TE_ParticleInt(g_particleMissText, chargerPos);
	TE_SendToAll();
	int Rand = GetRandomInt(0, sizeof(MissSound) - 1);
	EmitSoundToAll(MissSound[Rand], victim, _, 80);
}


static void GraceStart(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	if(IsValidEntity(Apply_StatusEffect.WearableUse))
		return;

	float flPos[3];
	GetEntPropVector(victim, Prop_Data, "m_vecAbsOrigin", flPos);
	int ParticleEffect = ParticleEffectAt_Parent(flPos, "utaunt_roses_blue_003", victim, "", {0.0,0.0,0.0});
	if(victim <= MaxClients)
		AddEntityToThirdPersonTransitMode(victim, ParticleEffect);
	
	Apply_StatusEffect.WearableUse = EntIndexToEntRef(ParticleEffect);
	E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);
}
static void GraceEnd(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{

	if(!IsValidEntity(Apply_StatusEffect.WearableUse))
		return;
	RemoveEntity(Apply_StatusEffect.WearableUse);
}

void StatusEffects_Gunsaw()
{
	StatusEffect data;
	data.Blank();

	strcopy(data.BuffName, sizeof(data.BuffName), "Shrapnel");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "*");
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = false;
	data.OnTakeDamage_PostVictim	= ShrapnelDamageTaken;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Desired Host");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "X");
	data.Positive 					= false;
	data.ElementalLogic				= true;
	data.OnTakeDamage_PostVictim	= INVALID_FUNCTION;
	data.TimerRepeatCall_Func 		= HostMarkedTimer;
	StatusEffect_AddGlobal(data);
}
static void ShrapnelDamageTaken(int attacker, int victim, float damage, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype)
{
	if(i_HexCustomDamageTypes[victim] & ZR_DAMAGE_DO_NOT_APPLY_BURN_OR_BLEED)
		return;
	
	if(Apply_StatusEffect.TotalOwners[attacker])
		StartBleedingTimer(victim, attacker, damage * 0.15, 6, -1, damagetype);
}
static void HostMarkedTimer(int entity, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(Apply_StatusEffect.DataForUse > GetGameTime())
		return;
	
	bool Found;
	for (int client = 1; client <= MaxClients; client++)
	{
		int victim = Gunsaw_MarkedVictim(client);
		if(victim == -1 || victim != EntIndexToEntRef(entity))
			continue;
		
		if(IsEntityAlive(client, _, true))
		{
			Found = true;
			break;
		}
	}

	int ArrayPosition = E_AL_StatusEffects[entity].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	if(!Found)
	{
		Apply_StatusEffect.TimeUntillOver = 0.0;
	}
	Apply_StatusEffect.DataForUse = GetGameTime() + 0.3;
	E_AL_StatusEffects[entity].SetArray(ArrayPosition, Apply_StatusEffect);
}

static void FuriosoAbilityStart(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	IgniteTargetEffect(victim, FIRSTPERSON, victim, 2);
}
static void FuriosoAbilityEnd(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	ExtinguishTarget(victim);

}
#endif
void StatusEffects_ManaRecharge()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Mana Recharge");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "✫");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	//Make sure it isnt ignored, set it to 0.0, on need for extra func checks either.
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.ElementalLogic				= false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Black Flames");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "~~");
	data.Positive 					= false;
	data.ElementalLogic				= true;
	data.TimerRepeatCall_Func 		= BlackFlames_Timer;
	StatusEffect_AddGlobal(data);
}
static void BlackFlames_Timer(int entity, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(Apply_StatusEffect.DataForUse > GetGameTime())
	{
		return;
	}
	bool Found = false;
	for (int client = 1; client <= MaxClients; client++)
	{
		if(Found)
			break;
		if(!Apply_StatusEffect.TotalOwners[client])
			continue;
		if (!IsValidClient(client))
			continue;

		if (IsEntityAlive(client))
		{
			int i, weapon1;
			while(TF2_GetItem(client, weapon1, i))
			{
				if(i_CustomWeaponEquipLogic[weapon1] == /*WEAPON_FIRE_WAND*/ 54)
				{
					Found = true;
					break;
				}
			}
		}
			
	}
	if(!Found)
	{
		for (int i = 0; i < i_MaxcountNpcTotal; i++)
		{
			int iNpc = EntRefToEntIndexFast(i_ObjectsNpcsTotal[i]);
			if (iNpc != INVALID_ENT_REFERENCE)
			{
				if(Apply_StatusEffect.TotalOwners[iNpc])
				{
					Found = true;
					break;
				}
			}
		}
	}
	int ArrayPosition = E_AL_StatusEffects[entity].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	if(!Found)
	{
		Apply_StatusEffect.TimeUntillOver = 0.0;
	}
	Apply_StatusEffect.DataForUse = GetGameTime() + 2.0;
	E_AL_StatusEffects[entity].SetArray(ArrayPosition, Apply_StatusEffect);

	//spray particles
}



void StatusEffects_NothingThere()
{
	StatusEffect data;
	//No translations
	strcopy(data.BuffName, sizeof(data.BuffName), "Nothing There Internal");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= true;
	data.ElementalLogic 			= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	data.OnBuffEndOrDeleted			= NothingThereSpawn;
	data.TimerRepeatCall_Func 		= NTTimerSpawnWarn;
	StatusEffect_AddGlobal(data);
}
static void NTTimerSpawnWarn(int entity, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
	if(Apply_StatusEffect.DataForUse != 0.0)
	{
		return;
	}
	if(!NTCheckValidNpc(entity))
		return;
	int ArrayPosition = E_AL_StatusEffects[entity].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	if(Apply_StatusEffect.TimeUntillOver - 5.0 > GetGameTime())
		return;

	
	FreezeNpcInTime(entity, 5.0);
	Apply_StatusEffect.DataForUse = 1.0;
	E_AL_StatusEffects[entity].SetArray(ArrayPosition, Apply_StatusEffect);

	//spray particles
}

void StatusEffects_NailgunTrap()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Suction Slowdown");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= 0.18;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
}

void StatusEffects_MortarDebuff()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Artillery Burns");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "⩕");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), ""); //dont display above head, so empty
	//-1.0 means unused
	data.DamageTakenMulti 			= 0.12;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.Positive 					= false;
	data.ShouldScaleWithPlayerCount = true;
	data.Slot						= 0; //0 means ignored
	data.SlotPriority				= 0; //if its higher, then the lower version is entirely ignored.
	StatusEffect_AddGlobal(data);
}

bool GurannteedForce;
void ApplyNothingThereBuff(int victim)
{
#if defined ZR
	if(!HasNTOnServer())
		return;
	if(CurrentRound[Rounds_Default] <= 20)
		return;
	int AverageLevel = Waves_AverageLevelGet(120);
	if(AverageLevel <= 75) //dontn spawn if too many noobs
		return;
	if(GurannteedForce || GetRandomFloat(0.0,1.0) < (0.015))
	{
		GurannteedForce = false;
		ApplyStatusEffect(victim, victim, "Nothing There Internal", GetRandomFloat(30.0,60.0));
	}
#endif
}
bool NTCheckValidNpc(int victim)
{
	//Prevent specific things from getting it
	char npc_classname[60];
	NPC_GetPluginById(i_NpcInternalId[victim], npc_classname, sizeof(npc_classname));
	if(StrEqual(npc_classname, "npc_stalker_goggles") || 
	StrEqual(npc_classname, "npc_drdam_special_delivery"))
	{
		GurannteedForce = true;
		return false;
	}
	return true;
}
static void NothingThereSpawn(int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect)
{
#if defined ZR
	if(!NTCheckValidNpc(victim))
		return;
	if(Apply_StatusEffect.DataForUse == 2.0)
		return;
	
	int ArrayPosition = E_AL_StatusEffects[victim].FindValue(Apply_StatusEffect.BuffIndex, E_StatusEffect::BuffIndex);
	Apply_StatusEffect.DataForUse = 2.0;
	E_AL_StatusEffects[victim].SetArray(ArrayPosition, Apply_StatusEffect);

	RequestFrame(KillNpc, EntIndexToEntRef(victim));
	for(int i; i < 20; i++)
		Npc_DoGibLogic(victim, 1.0, true);
	float pos[3], ang[3];
	GetEntPropVector(victim, Prop_Data, "m_vecOrigin", pos);
	GetEntPropVector(victim, Prop_Data, "m_angRotation", ang);
	
	NPC_CreateByName("npc_nothing_there", -1, pos, ang, TFTeam_Red);
#endif
}