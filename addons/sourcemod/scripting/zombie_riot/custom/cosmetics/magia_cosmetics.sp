static int i_WingsBodyGroupActive[MAXPLAYERS] = {-1, ...};

void MagiaWingsOnPluginStart()
{
	RegConsoleCmd("zr_magia_wings_set", Command_MagiaWingsSelector, "Only works if you have the wings equiped");
}
static Action Command_MagiaWingsSelector(int client, int args)
{
	if(client == 0)
	{
		if(GetCmdReplySource() == SM_REPLY_TO_CONSOLE)
		{
			PrintToServer("[ZR] Please be ingame to use this command.");
		}
		return Plugin_Handled;
	}

	if(!MagiaWingsDo(client))
	{
		ReplyToCommand(client, "you do not have the wings equiped");
		return Plugin_Handled;
	}

	if(args <= 0)
	{
		ReplyToCommand(client, "usage: \"zr_magia_wings_set <string|bodygroup>\" string is relative to known ruina cosmetic type. check \"magia_cosmetics.sp\" to know more.");
		return Plugin_Handled;
	}
	
	char arg[MAX_TARGET_LENGTH];
	GetCmdArg(1, arg, sizeof(arg));

	int type = TryConvertToKnownCosmetics(arg);

	if(type == -1)
		type = StringToInt(arg);

	i_WingsBodyGroupActive[client] = type;

	return Plugin_Continue;
	
}
static int TryConvertToKnownCosmetics(const char selction[MAX_TARGET_LENGTH])	//as far as I know, there is no way to make it automatically register new additions to the enum. 
																				//well okay i might have an idea how. 
																				//but it would require a menu, and each "selection" would just be a number.
{
	//fusion is left out, cause its fusion, not ruina.
	//plus not my wings so can't touch em.
	int group = 0;
	bool failed = true;
	if(StrContains(selction, "twirl") != -1)
	{
		failed = false;
		group |= WINGS_TWIRL;
	}
	if(StrContains(selction, "lancelot") != -1)
	{
		failed = false;
		group |= WINGS_LANCELOT;
	}
	if(StrContains(selction, "ruliana") != -1)
	{
		failed = false;
		group |= WINGS_RULIANA;
	}
	if(StrContains(selction, "helia") != -1)
	{
		failed = false;
		group |= WINGS_HELIA;
	}
	if(StrContains(selction, "stella") != -1)
	{
		failed = false;
		group |= WINGS_STELLA;
	}
	if(StrContains(selction, "karlas") != -1)
	{
		failed = false;
		group |= WINGS_KARLAS;
	}
	if(StrContains(selction, "elf ears") != -1)
	{
		failed = false;
		group |= RUINA_GAMER_HEADSET;
	}
	if(failed)
		return -1;

	return group;
}
public bool MagiaWingsDo(int client)
{
	return i_WingsBodyGroupActive[client] != -1;
}

public void EnableMagiaCosmetic(int client) 
{
	//for now block
	if(TeutonType[client] != TEUTON_NONE)
	{
		i_WingsBodyGroupActive[client] = -1;
		return;
	}

	//block entirely for now.
	bool HasWings = view_as<bool>(Store_HasNamedItem(client, "Magia Wings [???]"));
	if(!HasWings)
		return;

	if(i_WingsBodyGroupActive[client] == -1)
		i_WingsBodyGroupActive[client] = WINGS_TWIRL;
}
int MagiaWingsType(int client)
{
	return i_WingsBodyGroupActive[client];
}