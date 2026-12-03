#pragma semicolon 1
#pragma newdecls required

enum struct AutoLoadout
{
	char name[128];
	ArrayList itemList;
	int role;
}

enum struct AutoLoadoutItem
{
	char name[128];
	char desc[255];
	int index;
	int level;
}

static ArrayList AutoLoadoutList;
static AutoLoadout ClientAutoLoadout[MAXPLAYERS + 1];

enum
{
	AUTOROLE_NONE = -1,
	AUTOROLE_RANGED_DPS,
	AUTOROLE_MELEE_DPS,
	AUTOROLE_TANK,
	AUTOROLE_HEALER,
	AUTOROLE_BUILDER,
	AUTOROLE_MAGE,
	AUTOROLE_MAX
}

static const char AutoRoleNames[][] =
{
	"ranged_dps",
	"melee_dps",
	"tank",
	"healer",
	"builder",
	"mage"
};

static const char AutoRolePhrases[][] =
{
	"Autoloadout Role Ranged DPS",
	"Autoloadout Role Melee DPS",
	"Autoloadout Role Tank",
	"Autoloadout Role Healer",
	"Autoloadout Role Builder",
	"Autoloadout Role Mage"
};

static int AutoLoadouts_RoleFromName(const char[] name)
{
	for(int i; i < sizeof(AutoRoleNames); i++)
	{
		if(StrEqual(name, AutoRoleNames[i], false))
			return i;
	}

	return AUTOROLE_NONE;
}

static int AutoLoadouts_RoleCount(int autoRole)
{
	switch(autoRole)
	{
		case AUTOROLE_RANGED_DPS:
			return Store_RoleCountOf(ROLE_RANGED_DPS);

		case AUTOROLE_MELEE_DPS:
			return Store_RoleCountOf(ROLE_MELEE_DPS);

		case AUTOROLE_TANK:
			return Store_RoleCountOf(ROLE_MELEE_TANK) + Store_RoleCountOf(ROLE_RANGED_TANK) + Store_RoleCountOf(ROLE_MAGE_TANK);

		case AUTOROLE_HEALER:
			return Store_RoleCountOf(ROLE_HEALER);

		case AUTOROLE_BUILDER:
			return Store_RoleCountOf(ROLE_BUILDER);

		case AUTOROLE_MAGE:
			return Store_RoleCountOf(ROLE_MAGE);
	}

	return 0;
}

void AutoLoadouts_ConfigSetup()
{
	LoadTranslations("zombieriot.phrases.autoloadout");
	AutoLoadoutList = new ArrayList(sizeof(AutoLoadout));
	
	char buffer[PLATFORM_MAX_PATH];
	BuildPath(Path_SM, buffer, sizeof(buffer), CONFIG_CFG, "autoloadouts");
	KeyValues kv = new KeyValues("AutoLoadouts");
	kv.ImportFromFile(buffer);
	
	kv.GotoFirstSubKey();
	
	do
	{
		AutoLoadout loadout;
		if(kv.GetSectionName(loadout.name, sizeof(loadout.name)))
		{
			loadout.itemList = new ArrayList(sizeof(AutoLoadoutItem));
			char autoRole[32];
			kv.GetString("role", autoRole, sizeof(autoRole));
			loadout.role = AutoLoadouts_RoleFromName(autoRole);
			if(loadout.role == AUTOROLE_NONE)
			{
				LogError("The Auto Loadout entry %s has no valid \"role\" (\"%s\") and will not be listed!", loadout.name, autoRole);
			}
			else if(!TranslationPhraseExists(loadout.name))
			{
				LogError("The Auto Loadout entry %s has no translation for its name and will not be listed!", loadout.name);
				loadout.role = AUTOROLE_NONE;
			}
			kv.GotoFirstSubKey();
			
			do
			{
				AutoLoadoutItem item;
				if(kv.GetSectionName(item.name, sizeof(item.name)))
				{
					item.level = kv.GetNum("level", 0);
					
					kv.GetString("desc", item.desc, sizeof(item.desc));
					if (!item.desc[0])
					{
						// Try to automatically load translations based on name if they exist, if we didn't specify one
						char phrase[255];
						FormatEx(phrase, sizeof(phrase), "%s Mini Desc", item.name);
						if (TranslationPhraseExists(phrase))
							strcopy(item.desc, sizeof(item.desc), phrase);
					}
					
					loadout.itemList.PushArray(item);
				}
				else
				{
					LogError("An item in the Auto Loadout entry %s could not be parsed!", loadout.name);
					continue;
				}
			} while(kv.GotoNextKey());
			
			kv.GoBack();
			
			AutoLoadoutList.PushArray(loadout);
		}
		else
		{
			LogError("An Auto Loadout entry could not be parsed!");
			continue;
		}
	} while(kv.GotoNextKey());
	
	delete kv;
	
	AutoLoadouts_MapNamesToData();
}

void AutoLoadouts_MapNamesToData()
{
	int mainLength = AutoLoadoutList.Length;
	for (int i = 0; i < mainLength; i++)
	{
		AutoLoadout loadout;
		AutoLoadoutList.GetArray(i, loadout);
		
		int subLength = loadout.itemList.Length;
		for (int j = 0; j < subLength; j++)
		{
			AutoLoadoutItem loadoutItem;
			loadout.itemList.GetArray(j, loadoutItem);
			loadoutItem.index = Store_GetItemIndexByName(loadoutItem.name);
			if (loadoutItem.index == -1)
			{
				LogError("Failed to find item %s on Auto Loadout entry %s!", loadoutItem.name, loadout.name);
				continue;
			}
			
			loadout.itemList.SetArray(j, loadoutItem);
		}
		
		AutoLoadoutList.SetArray(i, loadout);
	}
}

bool AutoLoadouts_SpecificNameToPlayer(int client, char Name[64])
{
	int length = AutoLoadoutList.Length;
	if (length == 0)
		return false;
	
	AutoLoadout loadout;
	for (int i = 0; i < length; i++)
	{
		AutoLoadoutList.GetArray(i, loadout);
		if(StrEqual(loadout.name, Name, false))
		{
			AutoLoadouts_SetPlayerLoadout(client, i);
			if(ClientTutorialStep(client) == 2)
			{
				f_TutorialUpdateStep[client] = GetGameTime() + 10.0;
				SetClientTutorialStep(client, 3);
			}
			return true;
		}
	}
	
	return false;
}

void AutoLoadouts_SetPlayerLoadout(int client, int id)
{
	AutoLoadouts_RemovePlayerLoadout(client);
	if(!AutoLoadouts_IsEnabled())
		return;

	
	AutoLoadout loadout;
	AutoLoadoutList.GetArray(id, loadout);
	strcopy(ClientAutoLoadout[client].name, sizeof(loadout.name), loadout.name);
	
	ClientAutoLoadout[client].itemList = loadout.itemList.Clone();
	Store_SellAutoBoughtItems(client);
}

void AutoLoadouts_RemovePlayerLoadout(int client)
{
	if (ClientAutoLoadout[client].itemList)
		delete ClientAutoLoadout[client].itemList;
}

bool AutoLoadouts_IsClientUsing(int client)
{
	return ClientAutoLoadout[client].itemList != null;
}

void AutoLoadouts_RemoveEnhancementsFromClientList(int client)
{
	// if we manually enhance a weapon or buy a different weapon, we should break the enhancement links
	if (!AutoLoadouts_IsClientUsing(client))
		return;
	
	int length = ClientAutoLoadout[client].itemList.Length;
	for (int i = length - 1; i >= 0; i--)
	{
		AutoLoadoutItem item;
		ClientAutoLoadout[client].itemList.GetArray(i, item);
		if (item.level > 0)
			ClientAutoLoadout[client].itemList.Erase(i);
	}
}

bool AutoLoadouts_IsItemInClientList(int client, int index)
{
	return ClientAutoLoadout[client].itemList.FindValue(index, AutoLoadoutItem::index) != -1;
}

void AutoLoadouts_GetNextItem(int client, AutoLoadoutItem item)
{
	ClientAutoLoadout[client].itemList.GetArray(0, item);
}

void AutoLoadouts_Handle()
{
	for (int client = 1; client <= MaxClients; client++)
	{
		if (!IsValidClient(client) || !AutoLoadouts_IsClientUsing(client))
			continue;
		
		AutoLoadoutItem item;
		ClientAutoLoadout[client].itemList.GetArray(0, item);
		
		if (item.index == 0)
		{
			// corrupted entry from a typo in the config, skip!
			ClientAutoLoadout[client].itemList.Erase(0);
			
			if (ClientAutoLoadout[client].itemList.Length == 0)
				AutoLoadouts_RemovePlayerLoadout(client);
			
			continue;
		}
		
		int result;
		if (item.level == 0)
		{
			result = Store_TryToBuyItem(client, item.index, true);
			if (result == BUY_RESULT_SUCCESS)
			{
				char name[128], desc[255];
				FormatEx(name, sizeof(name), "%T", item.name, client);
				
				if (item.desc[0])
					FormatEx(desc, sizeof(desc), "%T", item.desc, client);
				
				if (!desc[0])
					SPrintToChat(client, "%t", "Generic Bought Item", name);
				else
					SPrintToChat(client, "%t", "Autoloadout Bought Item With Desc", name, desc);
			}
		}
		else
		{
			Item storeItem;
			Store_GetItemByIndex(item.index, storeItem);
			result = Store_TryToPapWeapon(client, storeItem, item.index, item.level, PAP_DESC_BOUGHT_AUTO, true);
		}
		
		if (result == BUY_RESULT_FAILURE || result == BUY_RESULT_SUCCESS || result == BUY_RESULT_ALREADY_HAS_ITEM)
			ClientAutoLoadout[client].itemList.Erase(0);
		
		// Can't afford the next item, leave the starter store if we're in it
		if (result == BUY_RESULT_CANT_AFFORD && StarterCashMode[client])
			StarterCashMode[client] = false;
		
		// We're done and don't need the auto loadout anymore
		if (ClientAutoLoadout[client].itemList.Length == 0)
			AutoLoadouts_RemovePlayerLoadout(client);
	}
}

bool AutoLoadouts_IsEnabled()
{
	return !CvarDisableAutoLoadouts.BoolValue && !Store_HasBlacklistOrWhitelist();
}

void Autoloadout_DisplayCurrentAuto(int client, char[] buffer, int sizeofbuffer)
{
	Format(buffer, sizeofbuffer, "%s\n%T",buffer,  "Autoloadout Current Have", client);
	if(AutoLoadouts_IsClientUsing(client))
		Format(buffer, sizeofbuffer, "%s %T",buffer, ClientAutoLoadout[client].name, client);
	else
		Format(buffer, sizeofbuffer, "%s %T",buffer, "None", client);
}

void AutoLoadouts_DisplayNextItem(int client, char[] buffer, int sizeofbuffer)
{
	AutoLoadoutItem item;
	AutoLoadouts_GetNextItem(client, item);
	
	char name[128];
	FormatEx(name, sizeof(name), "%T", item.name, client);
	if (item.level > 0)
		Format(name, sizeof(name), "%T", "Autoloadout Next Item Is Enhancement", client, name);
	
	char nextItem[128];
	
	Item storeItem;
	Store_GetItemByIndex(item.index, storeItem);
	
	ItemInfo info;
	storeItem.GetItemInfo(item.level, info);
	
	int cost = info.Cost;
	if (item.level == 0)
		ItemCost(client, storeItem, cost);
	else
		ItemCostPap(storeItem, cost);
	
	FormatEx(nextItem, sizeof(nextItem), "%T", "Autoloadout Next Item", client, name, cost);
	Format(buffer, sizeofbuffer, "%s\n%s\n ",buffer, nextItem);
}

void AutoLoadouts_DisplayLoadouts(int client)
{
	char buffer[256];
	Menu menu2 = new Menu(AutoLoadouts_DisplayLoadouts_Page);

	Format(buffer, sizeof(buffer), "%T", "Autoloadout Select Header", client);
	Autoloadout_DisplayCurrentAuto(client, buffer, sizeof(buffer));
	menu2.SetTitle("%s", buffer, client);

	Format(buffer, sizeof(buffer), "%T", "Autoloadout Store Page", client);
	menu2.AddItem("-2", buffer);

	Format(buffer, sizeof(buffer), "%T \n%T\n ", "Autoloadout CancelLoadout", client, "Autoloadout Role Header", client);
	if (!AutoLoadouts_IsClientUsing(client))
		menu2.AddItem("-3", buffer, ITEMDRAW_DISABLED);
	else
		menu2.AddItem("-3", buffer, ITEMDRAW_DEFAULT);

	bool counts = Store_RoleCountRefresh();
	char data[16];
	for (int i = 0; i < AUTOROLE_MAX; i++)
	{
		Format(buffer, sizeof(buffer), "%T", AutoRolePhrases[i], client);
		if (counts)
		{
			int count = AutoLoadouts_RoleCount(i);
			Format(buffer, sizeof(buffer), "%s %T", buffer, count == 1 ? "Store Role Player Count One" : "Store Role Player Count", client, count);
		}

		IntToString(-10 - i, data, sizeof(data));
		menu2.AddItem(data, buffer);
	}

	menu2.Pagination = MENU_NO_PAGINATION;
	menu2.ExitButton = true;
	menu2.Display(client, MENU_TIME_FOREVER);
	AnyMenuOpen[client] = 2;
}


public int AutoLoadouts_DisplayLoadouts_Page(Menu menu, MenuAction action, int client, int choice)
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
			AnyMenuOpen[client] = 0;
		}
		case MenuAction_Select:
		{
			AnyMenuOpen[client] = 0;
			char buffer[64];
			menu.GetItem(choice, buffer, sizeof(buffer));
			int id = StringToInt(buffer);
			switch(id)
			{
				case -2:
				{
					RequestFrame(RequestFrameStoreOpen, EntIndexToEntRef(client));
				}
				case -3:
				{
					AutoLoadouts_RemovePlayerLoadout(client);
					AutoLoadouts_DisplayLoadouts(client);
				}
				default:
				{
					int autoRole = -10 - id;
					if(autoRole >= 0 && autoRole < AUTOROLE_MAX)
						AutoLoadouts_DisplayRole(client, autoRole);
				}
			}
		}
	}
	return 0;
}

void AutoLoadouts_DisplayRole(int client, int autoRole)
{
	char buffer[256];
	Menu menu2 = new Menu(AutoLoadouts_DisplayRole_Page);

	Format(buffer, sizeof(buffer), "%T", "Autoloadout Select Header", client);
	Autoloadout_DisplayCurrentAuto(client, buffer, sizeof(buffer));
	Format(buffer, sizeof(buffer), "%s\n \n%T", buffer, AutoRolePhrases[autoRole], client);
	menu2.SetTitle("%s", buffer);

	bool found;
	int mainLength = AutoLoadoutList.Length;
	for (int i = 0; i < mainLength; i++)
	{
		AutoLoadout loadout;
		AutoLoadoutList.GetArray(i, loadout);
		if (loadout.role != autoRole)
			continue;

		Format(buffer, sizeof(buffer), "%T", loadout.name, client);
		menu2.AddItem(loadout.name, buffer);
		found = true;
	}

	if (!found)
	{
		Format(buffer, sizeof(buffer), "%T", "None", client);
		menu2.AddItem("", buffer, ITEMDRAW_DISABLED);
	}

	menu2.ExitBackButton = true;
	menu2.Display(client, MENU_TIME_FOREVER);
	AnyMenuOpen[client] = 2;
}

public int AutoLoadouts_DisplayRole_Page(Menu menu, MenuAction action, int client, int choice)
{
	switch(action)
	{
		case MenuAction_End:
		{
			delete menu;
		}
		case MenuAction_Cancel:
		{
			AnyMenuOpen[client] = 0;
			if(choice == MenuCancel_ExitBack)
				AutoLoadouts_DisplayLoadouts(client);
		}
		case MenuAction_Select:
		{
			AnyMenuOpen[client] = 0;
			char buffer[64];
			menu.GetItem(choice, buffer, sizeof(buffer));
			AutoLoadouts_SpecificNameToPlayer(client, buffer);
		}
	}
	return 0;
}
void RequestFrameStoreOpen(int ref)
{
	int client = EntRefToEntIndex(ref);
	if(!IsValidClient(client))
		return;
	Store_Menu(client);
}