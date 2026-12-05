#pragma semicolon 1
#pragma newdecls required

//C
//C

#define SOUL_TRUESIGHT_MAX		75.0
#define SOUL_SEVERANCE_MAX		90.0
#define SOUL_SEVERANCE_RANGE	140.0

static float TrueSightStacks[MAXPLAYERS+1];
static float TrueSightTime[MAXPLAYERS+1];
static float SeveranceLoss[MAXPLAYERS+1];
static float SeveranceTime[MAXPLAYERS+1];

static int BuildingRef[MAXENTITIES];
static float BuildingPlaced[MAXENTITIES];
static float BuildingCooldown[MAXENTITIES];
static int BuildingSelected[MAXPLAYERS+1];
static bool OwnsTwoBuildings[MAXPLAYERS+1];

void LevelPerks_ResetClient(int client)
{
	TrueSightStacks[client] = 0.0;
	TrueSightTime[client] = 0.0;
	SeveranceLoss[client] = 0.0;
	SeveranceTime[client] = 0.0;
	BuildingSelected[client] = 0;
	OwnsTwoBuildings[client] = false;
}

static bool SoulRoleMatch(int client, int mask)
{
	int role = Store_HeldWeaponRole(client);
	if(role < 0)
		return true;

	return (mask & (1 << role)) != 0;
}

bool LevelPerks_IronActive(int client)
{
	if(client < 1 || client > MaxClients || !b_SoulIron[client])
		return false;

	return SoulRoleMatch(client, (1 << ROLE_MELEE_TANK) | (1 << ROLE_RANGED_TANK) | (1 << ROLE_MAGE_TANK));
}

bool LevelPerks_RuinaActive(int client)
{
	if(client < 1 || client > MaxClients || !b_SoulRuina[client])
		return false;

	return SoulRoleMatch(client, (1 << ROLE_MAGE) | (1 << ROLE_MAGE_TANK));
}

bool LevelPerks_TrueSightActive(int client)
{
	if(client < 1 || client > MaxClients || !b_SoulTrueSight[client])
		return false;

	return SoulRoleMatch(client, (1 << ROLE_RANGED_DPS) | (1 << ROLE_RANGED_TANK));
}

bool LevelPerks_BenevolenceActive(int client)
{
	if(client < 1 || client > MaxClients || !b_SoulBenevolence[client])
		return false;

	return SoulRoleMatch(client, (1 << ROLE_HEALER));
}

bool LevelPerks_IngenuityActive(int client)
{
	if(client < 1 || client > MaxClients || !b_SoulIngenuity[client])
		return false;

	return SoulRoleMatch(client, (1 << ROLE_BUILDER));
}

bool LevelPerks_SeveranceActive(int client)
{
	if(client < 1 || client > MaxClients || !b_SoulSeverance[client])
		return false;

	return SoulRoleMatch(client, (1 << ROLE_MELEE_DPS));
}

static float Severance_Bonus(int client)
{
	float gameTime = GetGameTime();
	if(SeveranceLoss[client] > 0.0)
	{
		float passed = gameTime - SeveranceTime[client];
		if(passed > 0.0)
			SeveranceLoss[client] -= passed;

		if(SeveranceLoss[client] < 0.0)
			SeveranceLoss[client] = 0.0;
	}
	SeveranceTime[client] = gameTime;
	return SOUL_SEVERANCE_MAX - SeveranceLoss[client];
}

void LevelPerks_OnPlayerHurt(int victim, float damage)
{
	if(victim < 1 || victim > MaxClients || !b_SoulSeverance[victim] || damage <= 0.0)
		return;

	int maxhealth = SDKCall_GetMaxHealth(victim);
	if(maxhealth < 1)
		return;

	Severance_Bonus(victim);
	SeveranceLoss[victim] += 250.0 * damage / float(maxhealth);
	if(SeveranceLoss[victim] > SOUL_SEVERANCE_RANGE)
		SeveranceLoss[victim] = SOUL_SEVERANCE_RANGE;

}

static float TrueSight_Stacks(int client)
{
	float gameTime = GetGameTime();
	if(TrueSightStacks[client] > 0.0)
	{
		float passed = gameTime - TrueSightTime[client];
		if(passed > 0.0)
			TrueSightStacks[client] -= passed;

		if(TrueSightStacks[client] < 0.0)
			TrueSightStacks[client] = 0.0;
	}
	TrueSightTime[client] = gameTime;
	return TrueSightStacks[client];
}

void LevelPerks_TrueSightHeadshot(int attacker)
{
	if(!LevelPerks_TrueSightActive(attacker))
		return;

	TrueSight_Stacks(attacker);
	TrueSightStacks[attacker] += 1.0;
	if(TrueSightStacks[attacker] > SOUL_TRUESIGHT_MAX)
		TrueSightStacks[attacker] = SOUL_TRUESIGHT_MAX;

}

float LevelPerks_TrueSightMulti(int attacker)
{
	if(!LevelPerks_TrueSightActive(attacker))
		return 1.0;

	return 0.5 + (TrueSight_Stacks(attacker) / 100.0);
}

float LevelPerks_DamageDealtMulti(int attacker)
{
	float multi = 1.0;
	if(attacker < 1 || attacker > MaxClients)
		return multi;

	if(b_SoulIrln[attacker])
		multi *= 1.2;

	if(LevelPerks_IronActive(attacker))
		multi *= 0.1;

	if(LevelPerks_SeveranceActive(attacker))
		multi *= 1.0 + (Severance_Bonus(attacker) / 100.0);

	return multi;
}

float LevelPerks_DamageTakenMulti(int victim)
{
	float multi = 1.0;
	if(victim < 1 || victim > MaxClients)
		return multi;

	if(LevelPerks_IronActive(victim))
		multi *= 0.75;

	if(LevelPerks_BenevolenceActive(victim))
		multi *= 1.25;

	return multi;
}

static int UniqueBuildingsOwned(int client, const char[] plugin, bool &same)
{
	int count;
	int entity = -1;
	char buffer[64];
	while((entity = FindEntityByClassname(entity, "obj_building")) != -1)
	{
		if(!view_as<ObjectGeneric>(entity).SentryBuilding)
			continue;

		if(GetEntPropEnt(entity, Prop_Send, "m_hOwnerEntity") != client)
			continue;

		count++;
		NPC_GetPluginById(i_NpcInternalId[entity], buffer, sizeof(buffer));
		if(plugin[0] && StrEqual(buffer, plugin, false))
			same = true;
	}
	return count;
}

void LevelPerks_BuildOverride(int client, Function func, const char[] plugin, bool &allowed, int &count, int &maxcount)
{
	if(client < 1 || client > MaxClients)
		return;

	if(func == ObjectGeneric_CanBuildSentry)
	{
		if(allowed || maxcount != 1 || count < 1)
			return;

		if(!LevelPerks_IngenuityActive(client))
			return;

		bool same;
		int owned = UniqueBuildingsOwned(client, plugin, same);
		count = owned;
		maxcount = 2;
		allowed = (owned < 2 && !same);
	}
	else if(func == ObjectBarricade_CanBuild)
	{
		if(maxcount <= 1)
			return;

		if(!LevelPerks_IngenuityActive(client))
		{
			bool same;
			if(UniqueBuildingsOwned(client, "", same) < 2)
				return;
		}

		maxcount = 1;
		if(count >= 1)
			allowed = false;
	}
}

void LevelPerks_SelectBuilding(int client)
{
	if(client < 1 || client > MaxClients)
		return;

	if(!b_SoulIngenuity[client] && !OwnsTwoBuildings[client])
		return;

	int first = -1;
	int second = -1;
	int entity = -1;
	while((entity = FindEntityByClassname(entity, "obj_building")) != -1)
	{
		if(!view_as<ObjectGeneric>(entity).SentryBuilding)
			continue;

		if(GetEntPropEnt(entity, Prop_Send, "m_hOwnerEntity") != client)
			continue;

		int ref = EntIndexToEntRef(entity);
		if(BuildingRef[entity] != ref)
		{
			BuildingRef[entity] = ref;
			BuildingPlaced[entity] = GetGameTime();
			BuildingCooldown[entity] = 0.0;
		}

		if(first == -1 || BuildingPlaced[entity] < BuildingPlaced[first])
		{
			second = first;
			first = entity;
		}
		else if(second == -1 || BuildingPlaced[entity] < BuildingPlaced[second])
		{
			second = entity;
		}
	}
	OwnsTwoBuildings[client] = (second != -1);

	int want = first;
	if(second != -1 && !(GetClientButtons(client) & IN_DUCK))
		want = second;

	if(want == -1)
	{
		BuildingSelected[client] = 0;
		return;
	}

	int have = EntRefToEntIndex(i_PlayerToCustomBuilding[client]);
	int mine = EntRefToEntIndex(BuildingSelected[client]);
	if(mine != first && mine != second)
		mine = -1;

	if(mine == -1 && have == want)
	{
		BuildingSelected[client] = EntIndexToEntRef(want);
		return;
	}

	if(mine == want)
	{
		if(have != want)
			i_PlayerToCustomBuilding[client] = EntIndexToEntRef(want);

		return;
	}

	if(mine != -1)
		BuildingCooldown[mine] = f_BuildingIsNotReady[client];

	f_BuildingIsNotReady[client] = BuildingCooldown[want];
	i_PlayerToCustomBuilding[client] = EntIndexToEntRef(want);
	BuildingSelected[client] = EntIndexToEntRef(want);
}
