#pragma semicolon 1
#pragma newdecls required

#define ENMITY_PER_HU					0.5

#define ENMITY_ROLE_TANK				1500.0
#define ENMITY_ROLE_DPS					0.0
#define ENMITY_ROLE_HEALER				100.0
#define ENMITY_ROLE_BUILDER				500.0
#define ENMITY_ROLE_MELEE				500.0
#define ENMITY_ROLE_OTHER				0.0

#define ENMITY_DPS_STEP					0.1
#define ENMITY_DPS_GAIN					100.0

#define ENMITY_DOWN_DPS					-50.0
#define ENMITY_DOWN_HEALER				-100.0
#define ENMITY_BUILDING_LOST			-50.0

#define ENMITY_BANTER_AMOUNT			4000.0
#define ENMITY_BANTER_RANGE				2000.0
#define ENMITY_BANTER_COOLDOWN			60.0
#define ENMITY_SCREAM_AMOUNT			1000.0
#define ENMITY_SCREAM_RADIUS			500.0
#define ENMITY_SCREAM_COOLDOWN			60.0
#define ENMITY_STANCE_AMOUNT			-2000.0
#define ENMITY_STANCE_RADIUS			1000.0
#define ENMITY_STANCE_COOLDOWN			180.0

#define ENMITY_WRATHFUL_PER_SECOND		50.0
#define ENMITY_LOWHP_MAX				-2000.0
#define ENMITY_LOWHP_START				0.5
#define ENMITY_OPERA_OUT_OF_RANGE		-500.0
#define ENMITY_RIOT_SHIELD_BROKEN		-1000.0
#define ENMITY_STEEL_DAGGER_M2			500.0
#define ENMITY_NEARL_SWORD				6000.0
#define ENMITY_FLAMETAIL_RAID			-1000.0
#define ENMITY_RAPIER_NO_RAID			2000.0
#define ENMITY_RAPIER_NEAR				1000.0
#define ENMITY_RAPIER_RADIUS			1000.0
#define ENMITY_SURVIVAL_KNIFE			10.0
#define ENMITY_VAMPIRE_KNIFE			50.0
#define ENMITY_VAMPIRE_CLEAVER			100.0
#define ENMITY_GLADIIA_M2				500.0
#define ENMITY_EXPLORER_CREEP			2000.0
#define ENMITY_YAKUZA_BEAST				1000.0
#define ENMITY_YAKUZA_RUSH				-500.0
#define ENMITY_DWELLER_SUMMON			4000.0
#define ENMITY_ZEALOT_NO_RAID			3000.0
#define ENMITY_ZEALOT_NEAR				1000.0
#define ENMITY_ZEALOT_RADIUS			1000.0
#define ENMITY_LEPER_M2_READY			1000.0
#define ENMITY_FLAGELLANT_RANGED		500.0
#define ENMITY_THERAPY_GUN				1000.0
#define ENMITY_PURGE_NEAR				1000.0
#define ENMITY_HEARTBROKEN_COUNTER		500.0
#define ENMITY_REDMIST_EGO				2000.0
#define ENMITY_MINION_MELEE				1000.0
#define ENMITY_MINION_OTHER				0.0

#define ENMITY_PULL_MIN					4000.0
#define ENMITY_PULL_WINDOW				4.0
#define ENMITY_PULL_LOCK				6.0

#define ENMITY_SOUL_OF_HATE				250.0

#define ENMITY_CURRENT_TARGET_BONUS		0.0
#define ENMITY_BASE_CACHE				0.2

#define ENMITY_VISUAL_Z					127.0
#define ENMITY_VISUAL_INTERVAL			0.5
#define ENMITY_VISUAL_BARS				10
#define ENMITY_VISUAL_GROUPS			16
#define ENMITY_VISUAL_MAX_TEXTS			80
#define ENMITY_VISUAL_TEXTLEN			32

#define ENMITY_OPP_INTERVAL				0.2
#define ENMITY_OPP_FRONT_DOT			0.5
#define ENMITY_OPP_KEEP					1.15
#define ENMITY_OPP_TOUCH_TIME			0.5
#define ENMITY_RANGED_MIN_SHOTS			3
#define ENMITY_RANGED_WALK_SHARE		0.25
#define ENMITY_RANGED_STILL_TIME		3.0
#define ENMITY_RANGED_LOCK				5.0
#define ENMITY_NPC_IDS					4096
#define ENMITY_RANGED_CONFIG			"enmity_ranged"
#define ENMITY_RANGED_LEARNED			"data/zombie_riot/enmity_ranged_learned.cfg"

static ConVar CvarEnmity;

static float RelEnmity[MAXENTITIES][MAXPLAYERS+1];
static float DpsDamage[MAXENTITIES][MAXPLAYERS+1];
static int OnceBits[MAXENTITIES][4];
static bool RowUsed[MAXENTITIES];
static float PullTime[MAXENTITIES];
static float PullLock[MAXENTITIES];

static float EntBase[MAXENTITIES];
static float WeaponFlat[MAXENTITIES];
static float WeaponBurning[MAXENTITIES];
static float WeaponBleeding[MAXENTITIES];

static float WavePenalty[MAXPLAYERS+1];
static bool SoulOfHate[MAXPLAYERS+1];
static float BaseCache[MAXPLAYERS+1];
static float BaseCacheUntil[MAXPLAYERS+1];
static float AuraLast[MAXPLAYERS+1];
static float ArmorCredit[MAXPLAYERS+1][MAXPLAYERS+1];
static int LastHitNpc[MAXPLAYERS+1] = {INVALID_ENT_REFERENCE, ...};
static bool Visualiser[MAXPLAYERS+1];
static bool RapierTauntOff[MAXPLAYERS+1];
static float RapierToggleLast[MAXPLAYERS+1];
static int VisualText[ENMITY_VISUAL_GROUPS][MAXPLAYERS+1];
static char VisualLast[ENMITY_VISUAL_GROUPS][MAXPLAYERS+1][ENMITY_VISUAL_TEXTLEN];
static int VisualGroupNpc[ENMITY_VISUAL_GROUPS];
static int VisualViewerGroup[MAXPLAYERS+1];
static int VisualTextGroup[MAXENTITIES];
static int OppKind[MAXENTITIES];
static int OppRef[MAXENTITIES];
static int OppAggro[MAXENTITIES];
static float OppNext[MAXENTITIES];
static float OppStill[MAXENTITIES];
static float OppRangedLock[MAXENTITIES];
static int TouchClient[MAXENTITIES];
static float TouchTime[MAXENTITIES];
static int PickRef[MAXENTITIES];
static bool PickNew[MAXENTITIES];
static int RangedShots[ENMITY_NPC_IDS];
static int RangedWalking[ENMITY_NPC_IDS];
static float RangedMax[ENMITY_NPC_IDS];
static float RangedCfgRange[ENMITY_NPC_IDS] = {-1.0, ...};
static int RangedCfgWalks[ENMITY_NPC_IDS] = {-1, ...};
static bool RangedDirty;

void Enmity_PluginStart()
{
	CvarEnmity = CreateConVar("zr_enmity", "1", "If enemies pick their target by enmity (role, weapon and what players do) instead of the closest one");
	CreateTimer(ENMITY_VISUAL_INTERVAL, Enmity_VisualTimer, _, TIMER_REPEAT);
}

static bool Enmity_Enabled()
{
	return (CvarEnmity != null && CvarEnmity.BoolValue);
}

static bool Enmity_IsEnemyNpc(int entity)
{
	if(entity <= MaxClients || entity >= MAXENTITIES)
		return false;

	if(b_NpcHasDied[entity] || !b_ThisWasAnNpc[entity])
		return false;

	return GetTeam(entity) != TFTeam_Red;
}

static bool Enmity_SearcherUses(int entity)
{
	if(!Enmity_Enabled() || !Enmity_IsEnemyNpc(entity))
		return false;

	if(Arena_Mode() || BetWar_Mode() || Construction_Mode() || Dungeon_Mode())
		return false;

	return true;
}

static bool Enmity_Shown()
{
	return (Enmity_Enabled() && !Arena_Mode() && !BetWar_Mode() && !Construction_Mode() && !Dungeon_Mode());
}

static bool Enmity_RaidActive()
{
	return IsValidEntity(EntRefToEntIndex(RaidBossActive));
}

static bool Enmity_RoleIsTank(int role)
{
	return (role == ROLE_MELEE_TANK || role == ROLE_RANGED_TANK || role == ROLE_MAGE_TANK);
}

static bool Enmity_RoleIsDps(int role)
{
	return (role == ROLE_RANGED_DPS || role == ROLE_MELEE_DPS || role == ROLE_MAGE);
}

static float Enmity_RoleBase(int role)
{
	switch(role)
	{
		case ROLE_MELEE_TANK, ROLE_RANGED_TANK, ROLE_MAGE_TANK:
			return ENMITY_ROLE_TANK;

		case ROLE_MELEE_DPS:
			return ENMITY_ROLE_MELEE;

		case ROLE_RANGED_DPS, ROLE_MAGE:
			return ENMITY_ROLE_DPS;

		case ROLE_HEALER:
			return ENMITY_ROLE_HEALER;

		case ROLE_BUILDER:
			return ENMITY_ROLE_BUILDER;
	}
	return ENMITY_ROLE_OTHER;
}

static void Enmity_Touch(int npc)
{
	RowUsed[npc] = true;
}

static void Enmity_ClearRow(int entity)
{
	if(!RowUsed[entity])
		return;

	RowUsed[entity] = false;
	for(int client; client <= MAXPLAYERS; client++)
	{
		RelEnmity[entity][client] = 0.0;
		DpsDamage[entity][client] = 0.0;
	}

	for(int i; i < sizeof(OnceBits[]); i++)
	{
		OnceBits[entity][i] = 0;
	}
}

void Enmity_EntityCreated(int entity)
{
	if(entity < 0 || entity >= MAXENTITIES)
		return;

	Enmity_ClearRow(entity);
	PullTime[entity] = 0.0;
	PullLock[entity] = 0.0;
	EntBase[entity] = 0.0;
	WeaponFlat[entity] = 0.0;
	WeaponBurning[entity] = 0.0;
	WeaponBleeding[entity] = 0.0;
	OppKind[entity] = 0;
	OppNext[entity] = 0.0;
	OppStill[entity] = 0.0;
	OppRangedLock[entity] = 0.0;
	TouchClient[entity] = 0;
	TouchTime[entity] = 0.0;
	PickNew[entity] = false;
}

void Enmity_ResetClient(int client)
{
	if(client < 0 || client > MAXPLAYERS)
		return;

	WavePenalty[client] = 0.0;
	BaseCacheUntil[client] = 0.0;
	AuraLast[client] = 0.0;
	LastHitNpc[client] = INVALID_ENT_REFERENCE;
	RapierTauntOff[client] = false;
	RapierToggleLast[client] = 0.0;
	for(int other; other <= MAXPLAYERS; other++)
	{
		ArmorCredit[client][other] = 0.0;
		ArmorCredit[other][client] = 0.0;
	}

	for(int entity; entity < MAXENTITIES; entity++)
	{
		if(!RowUsed[entity])
			continue;

		RelEnmity[entity][client] = 0.0;
		DpsDamage[entity][client] = 0.0;
	}
}

static void Enmity_RangedRead(const char[] path, StringMap ids, bool learned)
{
	if(!FileExists(path))
		return;

	KeyValues kv = new KeyValues("EnmityRanged");
	if(kv.ImportFromFile(path) && kv.GotoFirstSubKey())
	{
		char plugin[64];
		int id;
		do
		{
			kv.GetSectionName(plugin, sizeof(plugin));
			if(!ids.GetValue(plugin, id))
				continue;

			if(learned)
			{
				RangedShots[id] = kv.GetNum("shots");
				RangedWalking[id] = kv.GetNum("shots_walking");
				RangedMax[id] = kv.GetFloat("range");
			}
			else
			{
				RangedCfgRange[id] = kv.GetFloat("range", -1.0);
				RangedCfgWalks[id] = kv.GetNum("walks", -1);
			}
		}
		while(kv.GotoNextKey());
	}
	delete kv;
}

static void Enmity_RangedSave()
{
	if(!RangedDirty)
		return;

	RangedDirty = false;
	char path[PLATFORM_MAX_PATH];
	BuildPath(Path_SM, path, sizeof(path), ENMITY_RANGED_LEARNED);
	KeyValues kv = new KeyValues("EnmityRanged");
	if(FileExists(path))
		kv.ImportFromFile(path);

	char plugin[64];
	int count = NPC_GetCount();
	for(int id = 1; id < count && id < ENMITY_NPC_IDS; id++)
	{
		if(RangedShots[id] < 1)
			continue;

		NPC_GetPluginById(id, plugin, sizeof(plugin));
		if(!kv.JumpToKey(plugin, true))
			continue;

		kv.SetNum("range", RoundToCeil(RangedMax[id]));
		kv.SetNum("walks", (float(RangedWalking[id]) >= float(RangedShots[id]) * ENMITY_RANGED_WALK_SHARE) ? 1 : 0);
		kv.SetNum("shots", RangedShots[id]);
		kv.SetNum("shots_walking", RangedWalking[id]);
		kv.GoBack();
	}

	kv.Rewind();
	kv.ExportToFile(path);
	delete kv;
}

void Enmity_ConfigSetup()
{
	Enmity_RangedSave();
	for(int id; id < ENMITY_NPC_IDS; id++)
	{
		RangedShots[id] = 0;
		RangedWalking[id] = 0;
		RangedMax[id] = 0.0;
		RangedCfgRange[id] = -1.0;
		RangedCfgWalks[id] = -1;
	}

	StringMap ids = new StringMap();
	char buffer[PLATFORM_MAX_PATH];
	int count = NPC_GetCount();
	for(int id = 1; id < count && id < ENMITY_NPC_IDS; id++)
	{
		NPC_GetPluginById(id, buffer, sizeof(buffer));
		ids.SetValue(buffer, id, false);
	}

	BuildPath(Path_SM, buffer, sizeof(buffer), ENMITY_RANGED_LEARNED);
	Enmity_RangedRead(buffer, ids, true);
	BuildPath(Path_SM, buffer, sizeof(buffer), CONFIG_CFG, ENMITY_RANGED_CONFIG);
	Enmity_RangedRead(buffer, ids, false);
	delete ids;
}

void Enmity_MapEnd()
{
	Enmity_RangedSave();
}

void Enmity_NpcFired(int npc, const float aim[3], bool useAim)
{
	if(!Enmity_SearcherUses(npc))
		return;

	int id = i_NpcInternalId[npc];
	if(id < 1 || id >= ENMITY_NPC_IDS)
		return;

	CClotBody body = view_as<CClotBody>(npc);
	float pos[3], other[3];
	WorldSpaceCenter(npc, pos);
	float dist = -1.0;
	int target = body.m_iTarget;
	if(target > 0 && target < MAXENTITIES && IsValidEntity(target))
	{
		WorldSpaceCenter(target, other);
		dist = GetVectorDistance(pos, other);
	}

	if(useAim)
	{
		float aimDist = GetVectorDistance(pos, aim);
		if(dist < 0.0 || aimDist < dist)
			dist = aimDist;
	}

	if(dist < 0.0)
		return;

	if(RangedShots[id] >= 1000000)
	{
		RangedShots[id] /= 2;
		RangedWalking[id] /= 2;
	}

	RangedShots[id]++;
	if(body.m_bPathing && body.m_flSpeed > 0.0)
		RangedWalking[id]++;

	if(dist > RangedMax[id])
		RangedMax[id] = dist;

	RangedDirty = true;
}

static float Enmity_RangedRange(int npc)
{
	if(OppRangedLock[npc] > GetGameTime())
		return 0.0;

	int id = i_NpcInternalId[npc];
	if(id < 1 || id >= ENMITY_NPC_IDS)
		return 0.0;

	bool learned = (RangedShots[id] >= ENMITY_RANGED_MIN_SHOTS);
	bool walks;
	if(RangedCfgWalks[id] >= 0)
		walks = (RangedCfgWalks[id] > 0);
	else
		walks = (learned && float(RangedWalking[id]) >= float(RangedShots[id]) * ENMITY_RANGED_WALK_SHARE);

	if(!walks)
		return 0.0;

	if(RangedCfgRange[id] >= 0.0)
		return RangedCfgRange[id];

	return learned ? RangedMax[id] : 0.0;
}

void Enmity_WaveEnd()
{
	for(int client; client <= MAXPLAYERS; client++)
	{
		WavePenalty[client] = 0.0;
		BaseCacheUntil[client] = 0.0;
	}

	Enmity_RangedSave();
}

void Enmity_SoulOfHate(int client, bool state)
{
	SoulOfHate[client] = state;
	BaseCacheUntil[client] = 0.0;
}

void Enmity_Visualiser(int client, bool state)
{
	Visualiser[client] = state;
}

void Enmity_WeaponSet(int weapon, float flat, float burning, float bleeding)
{
	if(weapon <= MaxClients || weapon >= MAXENTITIES)
		return;

	WeaponFlat[weapon] = flat;
	WeaponBurning[weapon] = burning;
	WeaponBleeding[weapon] = bleeding;
}

void Enmity_SetEntityBase(int entity, float value)
{
	if(entity <= MaxClients || entity >= MAXENTITIES)
		return;

	EntBase[entity] = value;
}

void Enmity_SetMinionBase(int entity, const char[] icon)
{
	bool melee = (StrContains(icon, "strength_arm") != -1 || StrContains(icon, "powerup_regen") != -1
		|| StrContains(icon, "powerup_thorns") != -1 || StrContains(icon, "powerup_knockout") != -1);

	Enmity_SetEntityBase(entity, melee ? ENMITY_MINION_MELEE : ENMITY_MINION_OTHER);
}

void Enmity_AddRelative(int npc, int client, float amount)
{
	if(client < 1 || client > MaxClients || !Enmity_Enabled() || !Enmity_IsEnemyNpc(npc))
		return;

	Enmity_Touch(npc);
	RelEnmity[npc][client] += amount;
}

static void Enmity_ForceRetarget(int npc)
{
	CClotBody body = view_as<CClotBody>(npc);
	body.m_flGetClosestTargetTime = 0.0;
}

int Enmity_AddRelativeInRadius(int client, float radius, float amount, bool retarget = false)
{
	if(client < 1 || client > MaxClients || !Enmity_Enabled())
		return 0;

	float pos[3], npcPos[3];
	GetClientAbsOrigin(client, pos);
	float limit = radius * radius;
	int count;
	for(int i; i < i_MaxcountNpcTotal; i++)
	{
		int npc = EntRefToEntIndexFast(i_ObjectsNpcsTotal[i]);
		if(!Enmity_IsEnemyNpc(npc) || !IsValidEntity(npc))
			continue;

		GetEntPropVector(npc, Prop_Data, "m_vecAbsOrigin", npcPos);
		if(GetVectorDistance(pos, npcPos, true) > limit)
			continue;

		Enmity_Touch(npc);
		RelEnmity[npc][client] += amount;
		if(retarget)
			Enmity_ForceRetarget(npc);

		count++;
	}
	return count;
}

static void Enmity_AuraTick(int client, float radius, float perSecond)
{
	if(client < 1 || client > MaxClients)
		return;

	float gameTime = GetGameTime();
	float passed = gameTime - AuraLast[client];
	if(passed >= 0.0 && passed < 0.5)
		return;

	AuraLast[client] = gameTime;
	if(passed < 0.0 || passed > 1.0)
		passed = 0.5;

	Enmity_AddRelativeInRadius(client, radius, perSecond * passed);
}

void Enmity_WrathfulBlade(int client, float radius)
{
	Enmity_AuraTick(client, radius, ENMITY_WRATHFUL_PER_SECOND);
}

void Enmity_SteelDagger(int npc, int client)
{
	Enmity_AddRelative(npc, client, ENMITY_STEEL_DAGGER_M2);
}

void Enmity_NearlSword(int entity)
{
	Enmity_SetEntityBase(entity, ENMITY_NEARL_SWORD);
}

void Enmity_SurvivalKnife(int npc, int client)
{
	Enmity_AddRelative(npc, client, ENMITY_SURVIVAL_KNIFE);
}

void Enmity_VampireKnife(int npc, int client, bool cleaver)
{
	Enmity_AddRelative(npc, client, cleaver ? ENMITY_VAMPIRE_CLEAVER : ENMITY_VAMPIRE_KNIFE);
}

void Enmity_ArkParry(int npc, int client, float mitigated)
{
	if(client < 1 || client > MaxClients || mitigated <= 0.0)
		return;

	float maxhealth = float(SDKCall_GetMaxHealth(client));
	if(mitigated > maxhealth)
		mitigated = maxhealth;

	Enmity_AddRelative(npc, client, mitigated);
}

void Enmity_GladiiaPull(int npc, int client)
{
	Enmity_AddRelative(npc, client, ENMITY_GLADIIA_M2);
}

void Enmity_DwellerSummon(int entity)
{
	Enmity_SetEntityBase(entity, ENMITY_DWELLER_SUMMON);
}

void Enmity_FlagellantRanged(int npc, int client)
{
	Enmity_AddRelative(npc, client, ENMITY_FLAGELLANT_RANGED);
}

void Enmity_HeartbrokenCounter(int npc, int client)
{
	Enmity_AddRelative(npc, client, ENMITY_HEARTBROKEN_COUNTER);
}

static float Enmity_LowHealthLoss(int client)
{
	int maxhealth = SDKCall_GetMaxHealth(client);
	if(maxhealth < 1)
		return 0.0;

	float share = float(GetClientHealth(client)) / float(maxhealth);
	if(share >= ENMITY_LOWHP_START)
		return 0.0;

	if(share <= 0.01)
		return ENMITY_LOWHP_MAX;

	return ENMITY_LOWHP_MAX * (ENMITY_LOWHP_START - share) / (ENMITY_LOWHP_START - 0.01);
}

static float Enmity_WeaponState(int client, int weapon)
{
	float value;
	bool raid = Enmity_RaidActive();
	switch(i_CustomWeaponEquipLogic[weapon])
	{
		case WEAPON_HELL_HOE_1, WEAPON_HELL_HOE_2, WEAPON_HELL_HOE_3, WEAPON_ANGELIC_SHOTGUN, WEAPON_FULLMOON:
		{
			value += Enmity_LowHealthLoss(client);
		}
		case WEAPON_IMPACT_LANCE:
		{
			if(OperaMute_WeaponHas(client) && !OpeaMute_DamageMulti(client))
				value += ENMITY_OPERA_OUT_OF_RANGE;
		}
		case WEAPON_RIOT_SHIELD:
		{
			if(Armor_Charge[client] <= 0)
				value += ENMITY_RIOT_SHIELD_BROKEN;
		}
		case WEAPON_FLAMETAIL:
		{
			if(raid)
				value += ENMITY_FLAMETAIL_RAID;
		}
		case WEAPON_RAPIER:
		{
			if(!raid)
				value += ENMITY_RAPIER_NO_RAID;
		}
		case WEAPON_EXPLORER:
		{
			if(VoidArea_TouchingAbyss(client))
				value += ENMITY_EXPLORER_CREEP;
		}
		case WEAPON_YAKUZA:
		{
			if(Yakuza_IsBeastMode(client))
				value += ENMITY_YAKUZA_BEAST;
			else if(Yakuza_IsRushMode(client))
				value += ENMITY_YAKUZA_RUSH;
		}
		case WEAPON_ZEALOT_MELEE, WEAPON_ZEALOT_GUN, WEAPON_ZEALOT_POTION:
		{
			if(!raid)
				value += ENMITY_ZEALOT_NO_RAID;
		}
		case WEAPON_LEPER_MELEE, WEAPON_LEPER_MELEE_PAP:
		{
			if(CurrentPapLeper[client] >= 2 && Leper_SolemnyCharge[client] >= MaxCurrentHitsNeededSolemnity(client))
				value += ENMITY_LEPER_M2_READY;
		}
	}
	return value;
}

static float Enmity_PlayerBase(int client)
{
	float gameTime = GetGameTime();
	if(BaseCacheUntil[client] > gameTime && BaseCacheUntil[client] - gameTime <= ENMITY_BASE_CACHE)
		return BaseCache[client];

	float value = Enmity_RoleBase(Store_EnmityRole(client));
	value += WavePenalty[client];
	if(SoulOfHate[client])
		value += ENMITY_SOUL_OF_HATE;

	if(HasSpecificBuff(client, "Ego Manifestation"))
		value += ENMITY_REDMIST_EGO;

	int weapon = GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon");
	if(weapon > MaxClients && weapon < MAXENTITIES)
	{
		value += WeaponFlat[weapon];
		value += Enmity_WeaponState(client, weapon);

		if(RapierTauntOff[client] && value > 0.0 && i_CustomWeaponEquipLogic[weapon] == WEAPON_RAPIER)
			value = 0.0;
	}

	BaseCache[client] = value;
	BaseCacheUntil[client] = gameTime + ENMITY_BASE_CACHE;
	return value;
}

static float Enmity_Conditional(int npc, int client, float distance)
{
	int weapon = GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon");
	if(weapon <= MaxClients || weapon >= MAXENTITIES)
		return 0.0;

	float value;
	if(WeaponBurning[weapon] != 0.0 && IgniteFor[npc] > 0)
		value += WeaponBurning[weapon];

	if(WeaponBleeding[weapon] != 0.0 && BleedAmountCountStack[npc] > 0)
		value += WeaponBleeding[weapon];

	switch(i_CustomWeaponEquipLogic[weapon])
	{
		case WEAPON_RAPIER:
		{
			if(distance <= ENMITY_RAPIER_RADIUS)
				value += ENMITY_RAPIER_NEAR;
		}
		case WEAPON_ZEALOT_MELEE, WEAPON_ZEALOT_GUN, WEAPON_ZEALOT_POTION:
		{
			if(distance <= ENMITY_ZEALOT_RADIUS)
				value += ENMITY_ZEALOT_NEAR;
		}
		case WEAPON_KIT_PURGE_CRUSHER, WEAPON_KIT_PURGE_RAMPAGER, WEAPON_KIT_PURGE_ANNAHILATOR, WEAPON_KIT_PURGE_MISC:
		{
			if(distance <= PURGE_ENERGY_CLOSE_RANGE)
				value += ENMITY_PURGE_NEAR;
		}
	}
	return value;
}

static float Enmity_Total(int npc, int client, float distance)
{
	return Enmity_PlayerBase(client) + RelEnmity[npc][client] + Enmity_Conditional(npc, client, distance);
}

static float Enmity_Distance(int npc, int client)
{
	float pos1[3], pos2[3];
	GetEntPropVector(npc, Prop_Data, "m_vecAbsOrigin", pos1);
	GetClientAbsOrigin(client, pos2);
	return GetVectorDistance(pos1, pos2);
}

public bool Enmity_TraceWorld(int entity, int contentsMask, any data)
{
	if(entity == 0)
		return true;

	if(entity < 0 || entity >= MAXENTITIES)
		return false;

	return b_is_a_brush[entity];
}

static bool Enmity_CanSee(int npc, int target)
{
	float from[3], to[3];
	WorldSpaceCenter(npc, from);
	if(target > 0 && target <= MaxClients)
		GetClientEyePosition(target, to);
	else
		WorldSpaceCenter(target, to);

	Handle trace = TR_TraceRayFilterEx(from, to, MASK_SOLID, RayType_EndPoint, Enmity_TraceWorld, npc);
	bool hit = TR_DidHit(trace);
	delete trace;
	return !hit;
}

static int Enmity_AggroOf(int npc)
{
	int target = view_as<CClotBody>(npc).m_iTarget;
	if(OppKind[npc] && target > 0 && target == EntRefToEntIndex(OppRef[npc]))
	{
		int aggro = EntRefToEntIndex(OppAggro[npc]);
		if(aggro > 0)
			return aggro;
	}
	return target;
}

static float Enmity_MeleeReach(int npc)
{
	return b_IsGiant[npc] ? GIANT_ENEMY_MELEE_RANGE_FLOAT : NORMAL_ENEMY_MELEE_RANGE_FLOAT;
}

static float Enmity_CenterDistance(int entity, int target)
{
	float pos1[3], pos2[3];
	WorldSpaceCenter(entity, pos1);
	WorldSpaceCenter(target, pos2);
	return GetVectorDistance(pos1, pos2);
}

static void Enmity_OppStart(int npc, int client, int kind, int aggro)
{
	OppKind[npc] = kind;
	OppRef[npc] = EntIndexToEntRef(client);
	OppAggro[npc] = EntIndexToEntRef(aggro);
	OppStill[npc] = 0.0;
	view_as<CClotBody>(npc).m_iTarget = client;
	f_DelayComputingOfPath[npc] = 0.0;
}

static void Enmity_OppEnd(int npc)
{
	CClotBody body = view_as<CClotBody>(npc);
	int aggro = EntRefToEntIndex(OppAggro[npc]);
	OppKind[npc] = 0;
	if(aggro > 0 && IsValidEnemy(npc, aggro, true))
	{
		body.m_iTarget = aggro;
	}
	else
	{
		body.m_flGetClosestTargetTime = 0.0;
	}

	f_DelayComputingOfPath[npc] = 0.0;
}

static bool Enmity_OppHolds(int npc, int client, float gameTime)
{
	if(!IsValidEnemy(npc, client, true))
		return false;

	int aggro = EntRefToEntIndex(OppAggro[npc]);
	if(aggro < 1 || !IsValidEnemy(npc, aggro, true))
		return false;

	float reach = Enmity_MeleeReach(npc);
	float aggroDist = Enmity_CenterDistance(npc, aggro);
	if(aggroDist <= reach)
		return false;

	float dist = Enmity_CenterDistance(npc, client);
	if(dist <= reach * ENMITY_OPP_KEEP || (TouchClient[npc] == client && TouchTime[npc] + ENMITY_OPP_TOUCH_TIME > gameTime))
	{
		OppKind[npc] = 1;
		return true;
	}

	if(OppKind[npc] != 2)
		return false;

	float range = Enmity_RangedRange(npc);
	if(range <= 0.0 || dist > range * ENMITY_OPP_KEEP)
		return false;

	if(aggroDist <= range && Enmity_CanSee(npc, aggro))
		return false;

	if(!Enmity_CanSee(npc, client))
		return false;

	if(view_as<CClotBody>(npc).m_bPathing)
	{
		OppStill[npc] = 0.0;
	}
	else if(OppStill[npc] <= 0.0)
	{
		OppStill[npc] = gameTime;
	}
	else if(OppStill[npc] + ENMITY_RANGED_STILL_TIME < gameTime)
	{
		OppRangedLock[npc] = gameTime + ENMITY_RANGED_LOCK;
		return false;
	}
	return true;
}

void Enmity_NpcThink(int npc)
{
	float gameTime = GetGameTime();
	if(OppNext[npc] > gameTime && !PickNew[npc])
		return;

	OppNext[npc] = gameTime + ENMITY_OPP_INTERVAL;
	bool picked = PickNew[npc];
	PickNew[npc] = false;
	if(!Enmity_SearcherUses(npc))
	{
		OppKind[npc] = 0;
		return;
	}

	CClotBody body = view_as<CClotBody>(npc);
	int target = body.m_iTarget;
	if(OppKind[npc])
	{
		int opp = EntRefToEntIndex(OppRef[npc]);
		if(opp < 1 || target != opp || (picked && EntRefToEntIndex(PickRef[npc]) == opp))
		{
			OppKind[npc] = 0;
		}
		else
		{
			if(!Enmity_OppHolds(npc, opp, gameTime))
				Enmity_OppEnd(npc);

			return;
		}
	}

	if(target < 1 || target >= MAXENTITIES)
		return;

	if(target > MaxClients && i_IsABuilding[target])
		return;

	if(!IsValidEnemy(npc, target, true))
		return;

	float reach = Enmity_MeleeReach(npc);
	float aggroDist = Enmity_CenterDistance(npc, target);
	if(aggroDist <= reach)
		return;

	float range = Enmity_RangedRange(npc);
	if(range > 0.0 && aggroDist <= range && Enmity_CanSee(npc, target))
		range = 0.0;

	int bumped = (TouchTime[npc] + ENMITY_OPP_TOUCH_TIME > gameTime) ? TouchClient[npc] : 0;
	float pos[3], other[3], ang[3], facing[3], dir[3];
	GetEntPropVector(npc, Prop_Data, "m_vecAbsOrigin", pos);
	GetEntPropVector(npc, Prop_Data, "m_angRotation", ang);
	ang[0] = 0.0;
	ang[2] = 0.0;
	GetAngleVectors(ang, facing, NULL_VECTOR, NULL_VECTOR);

	int inReach, inRange;
	float inReachDist, inRangeDist;
	for(int client = 1; client <= MaxClients; client++)
	{
		if(client == target || !IsClientInGame(client) || !IsPlayerAlive(client))
			continue;

		GetClientAbsOrigin(client, other);
		float dist = GetVectorDistance(pos, other);
		bool isClose = (client == bumped || dist <= reach);
		if(!isClose && (range <= 0.0 || dist > range))
			continue;

		if(Vehicle_Driver(client) != -1 || !IsValidEnemy(npc, client, client == bumped))
			continue;

		if(isClose)
		{
			if(inReach && dist >= inReachDist)
				continue;

			if(client != bumped)
			{
				MakeVectorFromPoints(pos, other, dir);
				dir[2] = 0.0;
				NormalizeVector(dir, dir);
				if(GetVectorDotProduct(facing, dir) < ENMITY_OPP_FRONT_DOT)
					continue;
			}

			if(!Enmity_CanSee(npc, client))
				continue;

			inReach = client;
			inReachDist = dist;
		}
		else
		{
			if(inReach || (inRange && dist >= inRangeDist))
				continue;

			if(!Enmity_CanSee(npc, client))
				continue;

			inRange = client;
			inRangeDist = dist;
		}
	}

	if(inReach)
	{
		Enmity_OppStart(npc, inReach, 1, target);
	}
	else if(inRange)
	{
		Enmity_OppStart(npc, inRange, 2, target);
	}
}

bool Enmity_WalkGoal(int npc, float goal[3])
{
	if(npc < 0 || npc >= MAXENTITIES || OppKind[npc] != 2)
		return false;

	int aggro = EntRefToEntIndex(OppAggro[npc]);
	if(aggro < 1 || view_as<CClotBody>(npc).m_iTarget != EntRefToEntIndex(OppRef[npc]))
		return false;

	GetEntPropVector(aggro, Prop_Data, "m_vecAbsOrigin", goal);
	return true;
}

bool Enmity_PickTarget(int entity, float fldistancelimit, float fldistancelimitAllyNPC, const float EntityLocation[3], bool UseVectorDistance, float MinimumDistance, int &result)
{
	result = -1;
	if(!Enmity_SearcherUses(entity))
		return false;

	int count;
	bool buildings;
	while(count < MAXENTITIES && GetClosestTarget_EnemiesToCollect[count] > 0)
	{
		if(GetClosestTarget_Enemy_Type[count] == 4)
			buildings = true;

		count++;
	}

	if(!count)
		return false;

	if(buildings)
	{
		int write;
		for(int i; i < count; i++)
		{
			if(GetClosestTarget_Enemy_Type[i] != 4)
				continue;

			GetClosestTarget_EnemiesToCollect[write] = GetClosestTarget_EnemiesToCollect[i];
			GetClosestTarget_Enemy_Type[write] = 4;
			write++;
		}

		for(int i = write; i < count; i++)
		{
			GetClosestTarget_EnemiesToCollect[i] = 0;
			GetClosestTarget_Enemy_Type[i] = 0;
		}
		return false;
	}

	static int scoreOwner[MAXENTITIES];
	static float targetPos[MAXENTITIES][3];
	static float targetDist[MAXENTITIES];

	if(!UseVectorDistance)
	{
		CBaseNPC baseNPC = view_as<CClotBody>(entity).GetBaseNPC();
		if(baseNPC == INVALID_NPC)
			return false;

		f_DelayComputingOfPath[entity] = 0.0;

		CNavArea area = TheNavMesh.GetNavArea(EntityLocation, 100.0);
		if(area == NULL_AREA)
			area = TheNavMesh.GetNearestNavArea(EntityLocation, _, _, _, _, _);

		static CNavArea targetNav[MAXENTITIES];
		for(int i; i < count; i++)
		{
			int target = GetClosestTarget_EnemiesToCollect[i];
			scoreOwner[i] = target;

			int vehicle = Vehicle_Driver(target);
			if(vehicle != -1)
			{
				GetClosestTarget_EnemiesToCollect[i] = vehicle;
				target = vehicle;
			}

			GetEntPropVector(target, Prop_Data, "m_vecAbsOrigin", targetPos[i]);
			CNavArea under = TheNavMesh.GetNavArea(targetPos[i], 100.0);
			if(under == NULL_AREA)
				under = TheNavMesh.GetNearestNavArea(targetPos[i], _, _, _, _, _);

			targetNav[i] = under;
			targetDist[i] = -1.0;
		}

		SurroundingAreasCollector iterator = TheNavMesh.CollectSurroundingAreas(area, 99999.9, 2000.0, baseNPC.flDeathDropHeight);
		int length = iterator.Count();
		int left = count;
		for(int i; i < length && left > 0; i++)
		{
			CNavArea area2 = iterator.Get(i);
			float cost = -1.0;
			for(int a; a < count; a++)
			{
				if(targetDist[a] >= 0.0 || targetNav[a] != area2)
					continue;

				if(cost < 0.0)
					cost = area2.GetCostSoFar();

				targetDist[a] = (cost == 0.0) ? GetVectorDistance(targetPos[a], EntityLocation, false) : cost;
				left--;
			}
		}

		delete iterator;
	}
	else
	{
		for(int i; i < count; i++)
		{
			int target = GetClosestTarget_EnemiesToCollect[i];
			scoreOwner[i] = target;
			GetEntPropVector(target, Prop_Data, "m_vecAbsOrigin", targetPos[i]);
			targetDist[i] = GetVectorDistance(EntityLocation, targetPos[i], false);
		}
	}

	int current = Enmity_AggroOf(entity);
	float best;
	bool found;
	for(int i; i < count; i++)
	{
		float distance = targetDist[i];
		if(distance < 0.0)
			continue;

		int who = scoreOwner[i];
		int type = GetClosestTarget_Enemy_Type[i];
		float value;
		if(who <= MaxClients)
		{
			if(distance > fldistancelimit)
				continue;

			float straight = UseVectorDistance ? distance : GetVectorDistance(targetPos[i], EntityLocation, false);
			float own = Enmity_PlayerBase(who);
			value = own + RelEnmity[entity][who] + Enmity_Conditional(entity, who, straight);

			if(own > 0.0 && !Enmity_CanSee(entity, who))
			{
				value -= own;
			}

			if(i_CurrentEquippedPerk[who] & PERK_BLOODY)
				distance *= 1.4142;

			int weapon = GetEntPropEnt(who, Prop_Send, "m_hActiveWeapon");
			if(IsValidEntity(weapon))
			{
				float taunt = Attributes_Get(weapon, Attrib_TauntRangeValue, 0.0);
				if(taunt != 0.0 && straight < taunt)
					distance = 0.0;
			}
		}
		else
		{
			value = EntBase[who];

			float limit = fldistancelimit;
			if(type == 3 && value <= 0.0)
				limit = fldistancelimitAllyNPC;

			if(distance > limit)
				continue;

			float taunt = Attributes_Get(who, Attrib_TauntRangeValue, 0.0);
			if(taunt != 0.0 && distance < taunt)
				distance = 0.0;
		}

		if(UseVectorDistance && MinimumDistance >= targetDist[i] * targetDist[i])
			continue;

		value -= distance * ENMITY_PER_HU;
		if(GetClosestTarget_EnemiesToCollect[i] == current || who == current)
			value += ENMITY_CURRENT_TARGET_BONUS;

		if(!found || value > best)
		{
			found = true;
			best = value;
			result = GetClosestTarget_EnemiesToCollect[i];
		}
	}
	if(!UseVectorDistance)
	{
		PickRef[entity] = (result > 0) ? EntIndexToEntRef(result) : INVALID_ENT_REFERENCE;
		PickNew[entity] = true;
	}
	return true;
}

public bool Enmity_TraceBuildings(int entity, int contentsMask, any data)
{
	if(entity <= MaxClients || entity >= MAXENTITIES)
		return false;

	if(!i_IsABuilding[entity] || b_ThisEntityIgnored[entity])
		return false;

	if(IsValidEntity(Building_Mounted[entity]))
		return false;

	return GetTeam(entity) == TFTeam_Red;
}

static bool Enmity_SameSide(int npc, int client)
{
	float from[3], to[3];
	WorldSpaceCenter(npc, from);
	WorldSpaceCenter(client, to);
	Handle trace = TR_TraceRayFilterEx(from, to, (MASK_NPCSOLID | MASK_PLAYERSOLID), RayType_EndPoint, Enmity_TraceBuildings, npc);
	bool hit = TR_DidHit(trace);
	delete trace;
	return !hit;
}

static void Enmity_TryPull(int npc, int client)
{
	CClotBody body = view_as<CClotBody>(npc);
	int target = body.m_iTarget;
	if(target <= MaxClients || target >= MAXENTITIES || !i_IsABuilding[target])
		return;

	if(!Enmity_SearcherUses(npc))
		return;

	float gameTime = GetGameTime();
	if(PullLock[npc] > gameTime)
		return;

	if(dieingstate[client] > 0 || TeutonType[client] != TEUTON_NONE || !IsValidEnemy(npc, client, true))
		return;

	if(Enmity_Total(npc, client, Enmity_Distance(npc, client)) < ENMITY_PULL_MIN)
		return;

	if(!Enmity_SameSide(npc, client))
		return;

	body.m_iTarget = client;
	body.m_flGetClosestTargetTime = GetGameTime(npc) + GetRandomRetargetTime();
	f_DelayComputingOfPath[npc] = 0.0;
	PullTime[npc] = gameTime;
}

bool Enmity_TouchRule(int npc, int target)
{
	if(target > 0 && target <= MaxClients)
	{
		if(!Enmity_SearcherUses(npc))
			return false;

		TouchClient[npc] = target;
		TouchTime[npc] = GetGameTime();
		return true;
	}

	if(npc > MaxClients && npc < MAXENTITIES && PullTime[npc] > 0.0 && target > MaxClients && target < MAXENTITIES && i_IsABuilding[target])
	{
		float gameTime = GetGameTime();
		if(PullTime[npc] + ENMITY_PULL_WINDOW > gameTime && Enmity_SearcherUses(npc))
		{
			PullLock[npc] = gameTime + ENMITY_PULL_LOCK;
		}

		PullTime[npc] = 0.0;
	}
	return false;
}

static bool Enmity_OnceTest(int npc, int client)
{
	return (OnceBits[npc][client / 32] & (1 << (client % 32))) != 0;
}

static void Enmity_OnceSet(int npc, int client)
{
	Enmity_Touch(npc);
	OnceBits[npc][client / 32] |= (1 << (client % 32));
}

void Enmity_OnNpcDamaged(int victim, int attacker, int inflictor, int weapon, float damage, int damagetype)
{
	if(!Enmity_Enabled() || damage <= 0.0)
		return;

	int client = (inflictor > 0 && inflictor <= MaxClients) ? inflictor : attacker;
	if(client < 1 || client > MaxClients || !Enmity_IsEnemyNpc(victim))
		return;

	LastHitNpc[client] = EntIndexToEntRef(victim);

	if(Enmity_RoleIsDps(Store_EnmityRole(client)))
	{
		int maxhealth = ReturnEntityMaxHealth(victim);
		if(maxhealth > 0)
		{
			float step = float(maxhealth) * ENMITY_DPS_STEP;
			if(damage > float(maxhealth))
				damage = float(maxhealth);

			Enmity_Touch(victim);
			DpsDamage[victim][client] += damage;
			int steps = RoundToFloor(DpsDamage[victim][client] / step);
			if(steps > 0)
			{
				DpsDamage[victim][client] -= float(steps) * step;
				RelEnmity[victim][client] += float(steps) * ENMITY_DPS_GAIN;
			}
		}
	}

	if(weapon > MaxClients && weapon < MAXENTITIES && i_CustomWeaponEquipLogic[weapon] == WEAPON_PURNELL_PRIMARY && !(damagetype & DMG_CLUB))
	{
		if(!Enmity_OnceTest(victim, client))
		{
			Enmity_OnceSet(victim, client);
			RelEnmity[victim][client] += ENMITY_THERAPY_GUN;
		}
	}

	Enmity_TryPull(victim, client);
}

void Enmity_OnBuffMitigation(int victim, int attacker, float prevented, const bool[] owners)
{
	if(!Enmity_Enabled() || prevented <= 0.0 || victim < 1 || victim > MaxClients || !Enmity_IsEnemyNpc(attacker))
		return;

	int count;
	for(int client = 1; client <= MaxClients; client++)
	{
		if(client != victim && owners[client] && IsClientInGame(client) && Store_EnmityRole(client) == ROLE_HEALER)
			count++;
	}

	if(!count)
		return;

	float maxhealth = float(SDKCall_GetMaxHealth(victim));
	if(prevented > maxhealth)
		prevented = maxhealth;

	float share = prevented / float(count);
	Enmity_Touch(attacker);
	for(int client = 1; client <= MaxClients; client++)
	{
		if(client != victim && owners[client] && IsClientInGame(client) && Store_EnmityRole(client) == ROLE_HEALER)
			RelEnmity[attacker][client] += share;
	}
}

void Enmity_OnArmorGiven(int client, int giver, float amount)
{
	if(client < 1 || client > MaxClients || giver < 1 || giver > MaxClients || giver == client || amount <= 0.0)
		return;

	float limit = float(Armor_Charge[client]);
	if(limit < 0.0)
		limit = 0.0;

	ArmorCredit[client][giver] += amount;
	if(ArmorCredit[client][giver] > limit)
		ArmorCredit[client][giver] = limit;
}

void Enmity_OnArmorAbsorb(int victim, int attacker, int armorEnt, float absorbed)
{
	if(armorEnt != victim || victim < 1 || victim > MaxClients || absorbed <= 0.0)
		return;

	float charge = float(Armor_Charge[victim]);
	if(absorbed > charge)
		absorbed = charge;

	bool counts = (Enmity_Enabled() && Enmity_IsEnemyNpc(attacker));
	for(int healer = 1; healer <= MaxClients && absorbed > 0.0; healer++)
	{
		float credit = ArmorCredit[victim][healer];
		if(credit <= 0.0)
			continue;

		float take = credit < absorbed ? credit : absorbed;
		ArmorCredit[victim][healer] -= take;
		absorbed -= take;
		if(counts && IsClientInGame(healer) && Store_EnmityRole(healer) == ROLE_HEALER)
		{
			Enmity_Touch(attacker);
			RelEnmity[attacker][healer] += take;
		}
	}
}

void Enmity_OnPlayerDowned(int client)
{
	if(!Enmity_Enabled() || client < 1 || client > MaxClients)
		return;

	int role = Store_EnmityRole(client);
	if(role == ROLE_HEALER)
		WavePenalty[client] += ENMITY_DOWN_HEALER;
	else if(Enmity_RoleIsDps(role))
		WavePenalty[client] += ENMITY_DOWN_DPS;

	BaseCacheUntil[client] = 0.0;
}

void Enmity_OnBuildingDestroyed(int owner)
{
	if(!Enmity_Enabled() || owner < 1 || owner > MaxClients)
		return;

	if(Store_EnmityRole(owner) != ROLE_BUILDER)
		return;

	WavePenalty[owner] += ENMITY_BUILDING_LOST;
	BaseCacheUntil[owner] = 0.0;
}


static float Enmity_RelativeShown(int client)
{
	int npc = EntRefToEntIndex(LastHitNpc[client]);
	if(!Enmity_IsEnemyNpc(npc))
		return 0.0;

	float distance = Enmity_Distance(npc, client);
	return RelEnmity[npc][client] + Enmity_Conditional(npc, client, distance) - distance * ENMITY_PER_HU;
}

bool Enmity_HudText(int client, char[] buffer, int length, bool spaced)
{
	if(!Enmity_Shown())
		return false;

	if(!b_AlwaysShowEnmity[client] && !Enmity_RoleIsTank(Store_EnmityRole(client)))
		return false;

	int own = RoundFloat(Enmity_PlayerBase(client));
	int relative = RoundFloat(Enmity_RelativeShown(client));
	if(spaced)
	{
		Format(buffer, length, "%s [Taunt %d | Relative Taunt %d]", buffer, own, relative);
	}
	else
	{
		Format(buffer, length, "%s[Taunt %d | Relative Taunt %d]", buffer, own, relative);
	}
	return true;
}

public Action Enmity_VisualTransmit(int entity, int client)
{
	if(client > 0 && client <= MaxClients)
	{
		if(!Visualiser[client] || VisualViewerGroup[client] != VisualTextGroup[entity])
			return Plugin_Stop;

		if(EntRefToEntIndex(i_OwnerEntityEnvLaser[entity]) == client)
			return Plugin_Stop;
	}
	return Plugin_Continue;
}

static void Enmity_VisualSet(int group, int client, bool show, float total, float highest)
{
	int text = EntRefToEntIndex(VisualText[group][client]);
	if(!show)
	{
		if(text > MaxClients && IsValidEntity(text))
			RemoveEntity(text);

		VisualText[group][client] = 0;
		return;
	}

	if(text <= MaxClients || !IsValidEntity(text))
	{
		float offset[3];
		offset[2] = ENMITY_VISUAL_Z;
		text = SpawnFormattedWorldText("----", offset, 10, {0,0,0,0}, client);
		if(text <= MaxClients || !IsValidEntity(text))
			return;

		DispatchKeyValue(text, "font", "1");
		VisualText[group][client] = EntIndexToEntRef(text);
		VisualTextGroup[text] = group;
		i_OwnerEntityEnvLaser[text] = EntIndexToEntRef(client);
		SDKHook(text, SDKHook_SetTransmit, Enmity_VisualTransmit);
		VisualLast[group][client][0] = 0;
	}

	int filled;
	bool top;
	if(highest > 0.0 && total > 0.0)
	{
		filled = RoundFloat(total / highest * float(ENMITY_VISUAL_BARS));
		if(filled > ENMITY_VISUAL_BARS)
			filled = ENMITY_VISUAL_BARS;

		top = (total >= highest);
	}

	char message[ENMITY_VISUAL_TEXTLEN];
	Format(message, sizeof(message), "%d\n[", RoundFloat(total));
	for(int i; i < ENMITY_VISUAL_BARS; i++)
	{
		if(i < filled)
		{
			StrCat(message, sizeof(message), "|");
		}
		else
		{
			StrCat(message, sizeof(message), ".");
		}
	}
	StrCat(message, sizeof(message), "]");
	if(top)
	{
		StrCat(message, sizeof(message), "!");
	}
	else
	{
		StrCat(message, sizeof(message), " ");
	}
	if(StrEqual(message, VisualLast[group][client]))
		return;

	strcopy(VisualLast[group][client], ENMITY_VISUAL_TEXTLEN, message);
	message[strlen(message) - 1] = 0;
	if(top)
	{
		DispatchKeyValue(text, "color", " 255 70 70 200 ");
	}
	else
	{
		DispatchKeyValue(text, "color", " 255 150 40 200 ");
	}
	DispatchKeyValue(text, "message", message);
}

static int Enmity_StrongestNpc()
{
	int best;
	int bestHealth = -1;
	for(int i; i < i_MaxcountNpcTotal; i++)
	{
		int npc = EntRefToEntIndexFast(i_ObjectsNpcsTotal[i]);
		if(!Enmity_IsEnemyNpc(npc) || !IsValidEntity(npc))
			continue;

		int health = GetEntProp(npc, Prop_Data, "m_iHealth");
		if(health > bestHealth)
		{
			bestHealth = health;
			best = npc;
		}
	}
	return best;
}

public Action Enmity_VisualTimer(Handle timer)
{
	static bool show[MAXPLAYERS+1];
	static int want[MAXPLAYERS+1];
	static float total[MAXPLAYERS+1];
	static bool used[ENMITY_VISUAL_GROUPS];
	static int viewers[ENMITY_VISUAL_GROUPS];
	static int only[ENMITY_VISUAL_GROUPS];

	bool active = Enmity_Shown();
	int team;
	int perkOnTeam;
	int perkOffTeam;
	for(int group; group < ENMITY_VISUAL_GROUPS; group++)
	{
		used[group] = false;
		viewers[group] = 0;
		only[group] = 0;
	}

	for(int client = 1; client <= MaxClients; client++)
	{
		VisualViewerGroup[client] = -1;
		want[client] = -1;
		show[client] = false;
		if(!active || !IsClientInGame(client))
			continue;

		bool onTeam = (GetClientTeam(client) == 2);
		if(onTeam)
			team++;

		show[client] = (onTeam && IsPlayerAlive(client) && TeutonType[client] == TEUTON_NONE && dieingstate[client] == 0);
		if(Visualiser[client])
		{
			if(onTeam)
			{
				perkOnTeam++;
			}
			else
			{
				perkOffTeam++;
			}

			int npc = EntRefToEntIndex(LastHitNpc[client]);
			if(Enmity_IsEnemyNpc(npc))
			{
				want[client] = npc;
			}
			else
			{
				want[client] = 0;
			}
		}
	}

	bool shared = (perkOnTeam * (team - 1) + perkOffTeam * team > ENMITY_VISUAL_MAX_TEXTS);
	int strongest;
	if(shared)
		strongest = Enmity_StrongestNpc();

	for(int client = 1; client <= MaxClients; client++)
	{
		if(want[client] < 0)
			continue;

		if(shared || want[client] == 0)
		{
			VisualViewerGroup[client] = 0;
			continue;
		}

		for(int group = 1; group < ENMITY_VISUAL_GROUPS; group++)
		{
			if(EntRefToEntIndex(VisualGroupNpc[group]) == want[client])
			{
				VisualViewerGroup[client] = group;
				used[group] = true;
				break;
			}
		}
	}

	for(int client = 1; client <= MaxClients; client++)
	{
		if(want[client] <= 0 || VisualViewerGroup[client] != -1)
			continue;

		int pick;
		for(int group = 1; group < ENMITY_VISUAL_GROUPS; group++)
		{
			if(used[group] && EntRefToEntIndex(VisualGroupNpc[group]) == want[client])
			{
				pick = group;
				break;
			}
		}

		if(!pick)
		{
			for(int group = 1; group < ENMITY_VISUAL_GROUPS; group++)
			{
				if(!used[group])
				{
					pick = group;
					VisualGroupNpc[group] = EntIndexToEntRef(want[client]);
					used[group] = true;
					break;
				}
			}
		}
		VisualViewerGroup[client] = pick;
	}

	for(int client = 1; client <= MaxClients; client++)
	{
		int group = VisualViewerGroup[client];
		if(group < 0)
			continue;

		used[group] = true;
		viewers[group]++;
		only[group] = client;
	}

	for(int group; group < ENMITY_VISUAL_GROUPS; group++)
	{
		int npc;
		int texts;
		float highest;
		if(used[group])
		{
			if(group > 0)
			{
				npc = EntRefToEntIndex(VisualGroupNpc[group]);
			}
			else if(shared)
			{
				npc = strongest;
			}

			for(int client = 1; client <= MaxClients; client++)
			{
				if(!show[client])
					continue;

				total[client] = Enmity_PlayerBase(client);
				if(npc > MaxClients)
				{
					float distance = Enmity_Distance(npc, client);
					total[client] += RelEnmity[npc][client] + Enmity_Conditional(npc, client, distance) - distance * ENMITY_PER_HU;
				}

				if(total[client] > highest)
					highest = total[client];
			}
		}

		for(int client = 1; client <= MaxClients; client++)
		{
			bool visible = (used[group] && show[client]);
			if(visible && viewers[group] == 1 && only[group] == client)
				visible = false;

			if(visible && shared && ++texts > ENMITY_VISUAL_MAX_TEXTS)
				visible = false;

			Enmity_VisualSet(group, client, visible, total[client], highest);
		}
	}
	return Plugin_Continue;
}

static void Enmity_GearDeny(int client)
{
	ClientCommand(client, "playgamesound items/medshotno1.wav");
}

static bool Enmity_GearReady(int client)
{
	if(dieingstate[client] > 0 || !Enmity_Enabled())
	{
		Enmity_GearDeny(client);
		return false;
	}

	float cooldown = GetAbilityCooldownM3(client);
	if(cooldown > 0.0 && !CvarInfiniteCash.BoolValue)
	{
		Enmity_GearDeny(client);
		SetDefaultHudPosition(client);
		SetGlobalTransTarget(client);
		ShowSyncHudText(client, SyncHud_Notifaction, "%t", "Ability has cooldown", cooldown);
		return false;
	}
	return true;
}

static int Enmity_AimTeammate(int client, float range)
{
	float eyePos[3], eyeAng[3], hitPos[3];
	GetClientEyePosition(client, eyePos);
	GetClientEyeAngles(client, eyeAng);
	Handle trace = TR_TraceRayFilterEx(eyePos, eyeAng, (MASK_SOLID | CONTENTS_SOLID), RayType_Infinite, Trace_ClientAlly, client);
	int hit = -1;
	if(TR_DidHit(trace))
	{
		TR_GetEndPosition(hitPos, trace);
		if(GetVectorDistance(eyePos, hitPos, true) <= range * range)
			hit = TR_GetEntityIndex(trace);
	}

	delete trace;
	return hit;
}

static void Enmity_BanterHandOver(int npc, int client, int target)
{
	Enmity_Touch(npc);
	RelEnmity[npc][target] += ENMITY_BANTER_AMOUNT;
	if(RelEnmity[npc][client] > 0.0)
	{
		RelEnmity[npc][client] -= ENMITY_BANTER_AMOUNT;
		if(RelEnmity[npc][client] < 0.0)
			RelEnmity[npc][client] = 0.0;
	}
	Enmity_ForceRetarget(npc);
}

static int Enmity_ClosestNpc(int client)
{
	float pos[3], npcPos[3];
	GetClientAbsOrigin(client, pos);
	int best;
	float bestDistance = -1.0;
	for(int i; i < i_MaxcountNpcTotal; i++)
	{
		int npc = EntRefToEntIndexFast(i_ObjectsNpcsTotal[i]);
		if(!Enmity_IsEnemyNpc(npc) || !IsValidEntity(npc))
			continue;

		GetEntPropVector(npc, Prop_Data, "m_vecAbsOrigin", npcPos);
		float distance = GetVectorDistance(pos, npcPos, true);
		if(bestDistance < 0.0 || distance < bestDistance)
		{
			bestDistance = distance;
			best = npc;
		}
	}
	return best;
}

void Enmity_GearBanter(int client)
{
	if(!Enmity_GearReady(client))
		return;

	float pos[3];
	if(GetClientButtons(client) & IN_DUCK)
	{
		b_LagCompNPC_No_Layers = true;
		StartPlayerOnlyLagComp(client, true);
		int target = Enmity_AimTeammate(client, ENMITY_BANTER_RANGE);
		EndPlayerOnlyLagComp(client);

		if(target < 1 || target > MaxClients || target == client || !IsClientInGame(target) || GetTeam(target) != GetTeam(client)
			|| !IsPlayerAlive(target) || TeutonType[target] != TEUTON_NONE || dieingstate[target] > 0)
		{
			Enmity_GearDeny(client);
			return;
		}

		int count;
		for(int i; i < i_MaxcountNpcTotal; i++)
		{
			int npc = EntRefToEntIndexFast(i_ObjectsNpcsTotal[i]);
			if(!Enmity_IsEnemyNpc(npc) || !IsValidEntity(npc))
				continue;

			if(Enmity_AggroOf(npc) != client)
				continue;

			Enmity_BanterHandOver(npc, client, target);
			count++;
		}

		if(!count)
		{
			int nearest = Enmity_ClosestNpc(client);
			if(nearest <= MaxClients)
			{
				Enmity_GearDeny(client);
				return;
			}

			Enmity_BanterHandOver(nearest, client, target);
			count = 1;
		}

		EmitSoundToAll("ui/chime_rd_2base_pos.wav", client, SNDCHAN_STATIC, 80, _, 1.0);
	}
	else
	{
		b_LagCompNPC_No_Layers = true;
		b_LagCompNPC_OnlyAllies = false;
		StartLagCompensation_Base_Boss(client);
		int target = GetClientPointVisiblePlayersNPCs(client, ENMITY_BANTER_RANGE, pos, true);
		FinishLagCompensation_Base_boss(.client = client);

		if(!Enmity_IsEnemyNpc(target) || !IsValidEnemy(client, target, true))
		{
			Enmity_GearDeny(client);
			return;
		}

		Enmity_Touch(target);
		RelEnmity[target][client] += ENMITY_BANTER_AMOUNT;
		Enmity_ForceRetarget(target);
		EmitSoundToAll("weapons/samurai/tf_marked_for_death_indicator.wav", client, SNDCHAN_STATIC, 80, _, 1.0);
	}

	SetAbilityCooldownM3(client, ENMITY_BANTER_COOLDOWN * CooldownReductionAmount(client));
}

void Enmity_GearScream(int client)
{
	if(!Enmity_GearReady(client))
		return;

	int count = Enmity_AddRelativeInRadius(client, ENMITY_SCREAM_RADIUS, ENMITY_SCREAM_AMOUNT, true);
	if(!count)
	{
		Enmity_GearDeny(client);
		return;
	}

	EmitSoundToAll("mvm/mvm_tank_horn.wav", client, SNDCHAN_STATIC, 80, _, 0.8);
	SetAbilityCooldownM3(client, ENMITY_SCREAM_COOLDOWN * CooldownReductionAmount(client));
}

void Enmity_GearStance(int client)
{
	if(!Enmity_GearReady(client))
		return;

	int count = Enmity_AddRelativeInRadius(client, ENMITY_STANCE_RADIUS, ENMITY_STANCE_AMOUNT, true);
	if(!count)
	{
		Enmity_GearDeny(client);
		return;
	}

	EmitSoundToAll("player/invuln_off_vaccinator.wav", client, SNDCHAN_STATIC, 80, _, 1.0);
	SetAbilityCooldownM3(client, ENMITY_STANCE_COOLDOWN * CooldownReductionAmount(client));
}

#define ENMITY_RAPIER_TOGGLE_HOLD		0.6

public void Weapon_Rapier_TauntToggle(int client, int weapon, bool crit, int slot)
{
	float gameTime = GetGameTime();
	bool held = (RapierToggleLast[client] <= gameTime && RapierToggleLast[client] + ENMITY_RAPIER_TOGGLE_HOLD > gameTime);
	RapierToggleLast[client] = gameTime;
	if(held)
		return;

	RapierTauntOff[client] = !RapierTauntOff[client];
	BaseCacheUntil[client] = 0.0;
	if(RapierTauntOff[client])
		ClientCommand(client, "playgamesound player/invuln_off_vaccinator.wav");
	else
		ClientCommand(client, "playgamesound player/invuln_on_vaccinator.wav");
}
