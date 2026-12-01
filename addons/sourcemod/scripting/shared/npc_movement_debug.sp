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
	NpcMovementDebug_Collision(file, entity, origin);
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
	float bodyMins[3], bodyMaxs[3];
	npc.GetBaseNPC().GetBody().GetHullMins(bodyMins);
	npc.GetBaseNPC().GetBody().GetHullMaxs(bodyMaxs);
	LogToFileEx(file, "ref=%d bodyMask=%x bodyMins=(%.1f %.1f %.1f) bodyMaxs=(%.1f %.1f %.1f)",
		EntIndexToEntRef(entity), npc.GetBaseNPC().GetBody().GetSolidMask(), bodyMins[0], bodyMins[1], bodyMins[2], bodyMaxs[0], bodyMaxs[1], bodyMaxs[2]);
	NpcMovementDebug_Hull(file, entity, "spawn-body", origin, origin, false, true);
	float motion[3], locoVelocity[3];
	npc.GetLocomotion().GetMotionVector(motion);
	npc.GetLocomotion().GetVelocity(locoVelocity);
	LogToFileEx(file, "ref=%d desiredSpeed=%.1f speedLimit=%.1f onGround=%d ground=%d locoVelocity=(%.2f %.2f %.2f) motion=(%.3f %.3f %.3f)",
		EntIndexToEntRef(entity), npc.GetLocomotion().GetDesiredSpeed(), npc.GetLocomotion().GetSpeedLimit(),
		npc.GetLocomotion().IsOnGround(), npc.GetLocomotion().GetGround(),
		locoVelocity[0], locoVelocity[1], locoVelocity[2], motion[0], motion[1], motion[2]);
	// A stale/missing slot must not be used as an extension pointer.
	if(slot >= 0 && GetEntProp(entity, Prop_Data, "zr_pPath") == view_as<int>(g_NpcPathFollower[slot]))
	{
		LogToFileEx(file, "ref=%d pathValid=%d pathLength=%.1f pathAge=%.1f",
			EntIndexToEntRef(entity), npc.GetPathFollower().IsValid(), npc.GetPathFollower().GetLength(), npc.GetPathFollower().GetAge());
		if(npc.GetPathFollower().IsValid())
		{
			Segment goal = npc.GetPathFollower().GetCurrentGoal();
			if(view_as<int>(goal) != 0)
			{
				float goalPos[3], end[3], direction[3];
				goal.GetPosition(goalPos);
				LogToFileEx(file, "ref=%d goal=(%.1f %.1f %.1f) goalType=%d goalHow=%d goalArea=%x goalDistance=%.1f hindrance=%d",
					EntIndexToEntRef(entity), goalPos[0], goalPos[1], goalPos[2], goal.Type, goal.How, goal.Area,
					GetVectorDistance(origin, goalPos), npc.GetPathFollower().GetHindrance());
				SubtractVectors(goalPos, origin, direction);
				direction[2] = 0.0;
				float distance = NormalizeVector(direction, direction);
				ScaleVector(direction, distance < 32.0 ? distance : 32.0);
				AddVectors(origin, direction, end);
				NpcMovementDebug_Hull(file, entity, "goal32", origin, end, false);
				NpcMovementDebug_Hull(file, entity, "goal32-world", origin, end, true);
				NpcMovementDebug_Hull(file, entity, "goal32-body", origin, end, false, true);
				float raised[3];
				raised = origin;
				raised[2] += 18.0;
				end[2] += 18.0;
				NpcMovementDebug_Hull(file, entity, "goal32-raised18", raised, end, false);
			}
		}
	}
}

void NpcMovementDebug_Collision(const char[] file, int entity, const float origin[3])
{
	float mins[3], maxs[3];
	GetEntPropVector(entity, Prop_Data, "m_vecMins", mins);
	GetEntPropVector(entity, Prop_Data, "m_vecMaxs", maxs);
	LogToFileEx(file, "ref=%d collisionDebug=3 mins=(%.1f %.1f %.1f) maxs=(%.1f %.1f %.1f) solidType=%d solidFlags=%x collisionGroup=%d groundEnt=%d parent=%d team=%d selfTeamCollision=%d carriedIgnore=%d",
		EntIndexToEntRef(entity), mins[0], mins[1], mins[2], maxs[0], maxs[1], maxs[2],
		NpcMovementDebug_Int(entity, "m_nSolidType"), NpcMovementDebug_Int(entity, "m_usSolidFlags"),
		NpcMovementDebug_Int(entity, "m_CollisionGroup"), NpcMovementDebug_Ent(entity, "m_hGroundEntity"),
		NpcMovementDebug_Ent(entity, "m_hMoveParent"), GetTeam(entity), b_AllowCollideWithSelfTeam[entity], b_ThisEntityIgnoredBeingCarried[entity]);
	NpcMovementDebug_Hull(file, entity, "spawn", origin, origin, false);
	NpcMovementDebug_Hull(file, entity, "spawn-world", origin, origin, true);
	int overlaps;
	for(int other = 1; other < MAXENTITIES; other++)
	{
		if(other == entity || !IsValidEntity(other) || !HasEntProp(other, Prop_Data, "m_vecMins")
			|| !HasEntProp(other, Prop_Data, "m_vecMaxs") || !HasEntProp(other, Prop_Send, "m_nSolidType"))
			continue;
		if(other <= MaxClients && (!IsClientInGame(other) || !IsPlayerAlive(other)))
			continue;
		float otherPos[3], otherMins[3], otherMaxs[3];
		GetEntPropVector(other, Prop_Data, "m_vecAbsOrigin", otherPos);
		GetEntPropVector(other, Prop_Data, "m_vecMins", otherMins);
		GetEntPropVector(other, Prop_Data, "m_vecMaxs", otherMaxs);
		bool overlap = true;
		for(int axis; axis < 3; axis++)
		{
			if(origin[axis] + maxs[axis] <= otherPos[axis] + otherMins[axis]
				|| origin[axis] + mins[axis] >= otherPos[axis] + otherMaxs[axis])
				overlap = false;
		}
		if(!overlap)
			continue;
		overlaps++;
		if(overlaps <= 16)
			NpcMovementDebug_Entity(file, entity, other, "overlapCandidate");
	}
	LogToFileEx(file, "ref=%d overlapCandidates=%d loggedLimit=16", EntIndexToEntRef(entity), overlaps);
}

void NpcMovementDebug_Entity(const char[] file, int entity, int other, const char[] label)
{
	if(other < 0 || !IsValidEntity(other))
		return;
	char classname[64], targetname[128];
	GetEntityClassname(other, classname, sizeof(classname));
	if(HasEntProp(other, Prop_Data, "m_iName"))
		GetEntPropString(other, Prop_Data, "m_iName", targetname, sizeof(targetname));
	LogToFileEx(file, "ref=%d %s ent=%d otherRef=%d class=%s name=%s solidType=%d solidFlags=%x collisionGroup=%d parent=%d owner=%d team=%d selfTeamCollision=%d cantCollide=%d brush=%d",
		EntIndexToEntRef(entity), label, other, EntIndexToEntRef(other), classname, targetname,
		NpcMovementDebug_Int(other, "m_nSolidType"), NpcMovementDebug_Int(other, "m_usSolidFlags"),
		NpcMovementDebug_Int(other, "m_CollisionGroup"), NpcMovementDebug_Ent(other, "m_hMoveParent"),
		NpcMovementDebug_Ent(other, "m_hOwnerEntity"), NpcMovementDebug_Int(other, "m_iTeamNum"), b_AllowCollideWithSelfTeam[other], b_CantCollidie[other], b_is_a_brush[other]);
}

void NpcMovementDebug_Hull(const char[] file, int entity, const char[] label, const float start[3], const float end[3], bool worldOnly, bool useBody = false)
{
	float mins[3], maxs[3];
	GetEntPropVector(entity, Prop_Data, "m_vecMins", mins);
	GetEntPropVector(entity, Prop_Data, "m_vecMaxs", maxs);
	int mask = MASK_NPCSOLID;
	if(useBody)
	{
		CClotBody npc = view_as<CClotBody>(entity);
		npc.GetBaseNPC().GetBody().GetHullMins(mins);
		npc.GetBaseNPC().GetBody().GetHullMaxs(maxs);
		mask = npc.GetBaseNPC().GetBody().GetSolidMask();
	}
	Handle trace = TR_TraceHullFilterEx(start, end, mins, maxs, mask,
		NpcMovementDebug_TraceFilter, worldOnly ? -entity : entity);
	int hit = TR_GetEntityIndex(trace);
	LogToFileEx(file, "ref=%d hull=%s mask=%x startSolid=%d allSolid=%d fraction=%.3f hit=%d",
		EntIndexToEntRef(entity), label, mask, TR_StartSolid(trace), TR_AllSolid(trace), TR_GetFraction(trace), hit);
	delete trace;
	if(hit > 0)
		NpcMovementDebug_Entity(file, entity, hit, label);
}

public bool NpcMovementDebug_TraceFilter(int other, int contentsMask, any data)
{
	if(data < 0)
		return other == 0;
	if(other == data)
		return false;
	if(other > 0 && IsValidEntity(other))
	{
		if(NpcMovementDebug_Ent(other, "m_hMoveParent") == data)
			return false;
		if(NpcMovementDebug_Ent(other, "m_hOwnerEntity") == data)
			return false;
	}
	return true;
}

int NpcMovementDebug_Int(int entity, const char[] property)
{
	if(HasEntProp(entity, Prop_Data, property))
		return GetEntProp(entity, Prop_Data, property);
	if(HasEntProp(entity, Prop_Send, property))
		return GetEntProp(entity, Prop_Send, property);
	return -1;
}

int NpcMovementDebug_Ent(int entity, const char[] property)
{
	if(HasEntProp(entity, Prop_Data, property))
		return GetEntPropEnt(entity, Prop_Data, property);
	if(HasEntProp(entity, Prop_Send, property))
		return GetEntPropEnt(entity, Prop_Send, property);
	return -1;
}
