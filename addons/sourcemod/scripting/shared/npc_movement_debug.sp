// Observe movement from a separate timer: broken NPC Think hooks must not hide
// the evidence. This does not change targeting, paths, or locomotion.
static ConVar CvarNpcMovementDebug;
static int DebugRef[MAXENTITIES];
static float DebugOrigin[MAXENTITIES][3];
static float DebugMovedAt[MAXENTITIES];
static float DebugLoggedAt[MAXENTITIES];

void NpcMovementDebug_PluginStart()
{
	CvarNpcMovementDebug = CreateConVar("zr_debug_npc_movement", "1",
		"Log enemies stationary for 20s when <=5 enemies remain; 0 disables automatic logging.",
		FCVAR_NONE, true, 0.0, true, 1.0);
	RegAdminCmd("zr_debug_npc_movement_dump", NpcMovementDebug_Command, ADMFLAG_ROOT,
		"Log all living enemy NPC movement states to logs/zr_npc_movement.log.");
	// Survives map changes; entrefs AND game-time rollback reset samples.
	CreateTimer(5.0, NpcMovementDebug_Timer, _, TIMER_REPEAT);
}

bool NpcMovementDebug_IsEnemy(int entity)
{
	return b_ThisWasAnNpc[entity] && !b_NpcHasDied[entity]
		&& i_IsNpcType[entity] == NORMAL_NPC && GetTeam(entity) != TFTeam_Red;
}

public Action NpcMovementDebug_Timer(Handle timer)
{
	if(!CvarNpcMovementDebug.BoolValue)
		return Plugin_Continue;

	float now = GetGameTime();
	int entity = -1;
	// Do not rely on the NPC/path registry: a missing registration is one of
	// the failures this diagnostic is intended to expose.
	while((entity = FindEntityByClassname(entity, "zr_base_npc")) != -1)
	{
		if(entity >= MAXENTITIES || !NpcMovementDebug_IsEnemy(entity))
			continue;
		float origin[3];
		GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", origin);
		int ref = EntIndexToEntRef(entity);
		if(DebugRef[entity] != ref || now < DebugMovedAt[entity]
			|| GetVectorDistance(origin, DebugOrigin[entity], true) > 1024.0)
		{
			DebugRef[entity] = ref;
			DebugOrigin[entity] = origin;
			DebugMovedAt[entity] = now;
			DebugLoggedAt[entity] = now - 30.0;
		}
		if(Zombies_Currently_Still_Ongoing > 0 && Zombies_Currently_Still_Ongoing <= 5
			&& now - DebugMovedAt[entity] >= 20.0 && now - DebugLoggedAt[entity] >= 30.0)
		{
			DebugLoggedAt[entity] = now;
			NpcMovementDebug_Log(entity, now - DebugMovedAt[entity]);
		}
	}
	return Plugin_Continue;
}

public Action NpcMovementDebug_Command(int client, int args)
{
	int entity = -1;
	int count;
	while((entity = FindEntityByClassname(entity, "zr_base_npc")) != -1)
	{
		if(entity < MAXENTITIES && NpcMovementDebug_IsEnemy(entity))
		{
			// -1 means no stationary-duration measurement for this manual dump.
			NpcMovementDebug_Log(entity, -1.0);
			count++;
		}
	}
	ReplyToCommand(client, "[ZR] Logged %d NPCs to addons/sourcemod/logs/zr_npc_movement.log", count);
	return Plugin_Handled;
}

void NpcMovementDebug_Log(int entity, float stationary)
{
	char file[PLATFORM_MAX_PATH], map[PLATFORM_MAX_PATH], version[64];
	BuildPath(Path_SM, file, sizeof(file), "logs/zr_npc_movement.log");
	GetCurrentMap(map, sizeof(map));
	FindConVar("sourcemod_version").GetString(version, sizeof(version));
	CClotBody npc = view_as<CClotBody>(entity);
	float now = GetGameTime();
	float origin[3], velocity[3];
	GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", origin);
	GetEntPropVector(entity, Prop_Data, "m_vecAbsVelocity", velocity);
	int slot = -1;
	for(int i; i < i_MaxcountNpcTotal; i++)
	{
		if(EntRefToEntIndexFast(i_ObjectsNpcsTotal[i]) == entity)
		{
			slot = i;
			break;
		}
	}
	// Write plain state before querying extension natives, in case the native
	// itself fails. Pair records by entref.
	LogToFileEx(file, "map=%s sm=%s remaining=%d ent=%d ref=%d name=%s stationary=%.1f pos=(%.1f %.1f %.1f) velocity=(%.1f %.1f %.1f)",
		map, version, Zombies_Currently_Still_Ongoing, entity, EntIndexToEntRef(entity), c_NpcName[entity], stationary,
		origin[0], origin[1], origin[2], velocity[0], velocity[1], velocity[2]);
	LogToFileEx(file, "ref=%d slot=%d pathptr=%x pathing=%d target=%d speed=%.1f moveType=%d flags=%x thinkDisabled=%d hasCallback=%d callbackError=%d baseThinkAt=%.2f aiSuccessAt=%.2f pathUpdateAt=%.2f now=%.2f nextThink=%.2f nextDelay=%.2f pathDelay=%.2f frozenUntil=%.2f npcTime=%.2f grabbedUntil=%.2f",
		EntIndexToEntRef(entity), slot, GetEntProp(entity, Prop_Data, "zr_pPath"), npc.m_bPathing, npc.m_iTarget,
		npc.m_flSpeed, GetEntityMoveType(entity), GetEntityFlags(entity), CvarDisableThink.BoolValue,
		(func_NPCThink[entity] && func_NPCThink[entity] != INVALID_FUNCTION), i_NpcDebugThinkError[entity], f_LastBaseThinkTime[entity], f_NpcDebugThinkSuccess[entity],
		f_NpcDebugPathUpdate[entity], now, npc.m_flNextThinkTime, npc.m_flNextDelayTime,
		f_DelayComputingOfPath[entity], f_TimeFrozenStill[entity], GetGameTime(entity), f_TankGrabbedStandStill[entity]);
	if(npc.m_iTarget > 0 && IsValidEntity(npc.m_iTarget))
	{
		float targetOrigin[3];
		GetEntPropVector(npc.m_iTarget, Prop_Data, "m_vecAbsOrigin", targetOrigin);
		LogToFileEx(file, "ref=%d targetDistance=%.1f targetPos=(%.1f %.1f %.1f)",
			EntIndexToEntRef(entity), GetVectorDistance(origin, targetOrigin), targetOrigin[0], targetOrigin[1], targetOrigin[2]);
	}
	static const char settings[][] = {"nb_stop", "nb_update_frequency", "ai_disabled"};
	for(int i; i < sizeof(settings); i++)
	{
		ConVar setting = FindConVar(settings[i]);
		if(setting != null)
		{
			char value[32];
			setting.GetString(value, sizeof(value));
			LogToFileEx(file, "ref=%d %s=%s", EntIndexToEntRef(entity), settings[i], value);
		}
	}
	if(!TheNPCs.IsValidNPC(npc.GetBaseNPC()))
	{
		LogToFileEx(file, "ref=%d INVALID CBaseNPC", EntIndexToEntRef(entity));
		return;
	}
	LogToFileEx(file, "ref=%d locomotionStuck=%d navArea=%x extraSpeed=%.2f frictionMultiplier=%.2f spawnProtection=%d climbingUntil=%.2f",
		EntIndexToEntRef(entity), npc.GetLocomotion().IsStuck(), npc.GetLastKnownArea(),
		fl_Extra_Speed[entity], f_NpcAdjustFriction[entity], i_npcspawnprotection[entity], GetEntPropFloat(entity, Prop_Data, "f_ClimbingAm"));
	LogToFileEx(file, "ref=%d computeAt=%.2f computeSuccess=%d extensionRunSpeed=%.1f extensionWalkSpeed=%.1f",
		EntIndexToEntRef(entity), f_NpcDebugComputeAt[entity], b_NpcDebugComputeSuccess[entity],
		npc.GetBaseNPC().flRunSpeed, npc.GetBaseNPC().flWalkSpeed);
	LogToFileEx(file, "ref=%d acceleration=%.1f frictionForward=%.2f frictionSideways=%.2f",
		EntIndexToEntRef(entity), npc.GetBaseNPC().flAcceleration,
		npc.GetBaseNPC().flFrictionForward, npc.GetBaseNPC().flFrictionSideways);
	// A stale/missing slot must not be used as an extension pointer.
	if(slot >= 0 && GetEntProp(entity, Prop_Data, "zr_pPath") == view_as<int>(g_NpcPathFollower[slot]))
	{
		LogToFileEx(file, "ref=%d pathValid=%d pathLength=%.1f pathAge=%.1f",
			EntIndexToEntRef(entity), npc.GetPathFollower().IsValid(), npc.GetPathFollower().GetLength(), npc.GetPathFollower().GetAge());
	}
}
