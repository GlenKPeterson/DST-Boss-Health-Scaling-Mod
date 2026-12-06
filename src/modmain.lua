if not (GLOBAL.TheNet:GetIsServer() or GLOBAL.TheNet:IsDedicated()) then
    return
end

local dstTuning = GLOBAL.TUNING

-- If another Automatic Health Adjust mod loads first, we'll detect it and log an error.
-- If our mod loads first, the original mod might subsequently initialize AUTOHEALTHMOD and start modifying health too.
-- We could investigate checking DST's enabled-mod list also/instead,
-- which might make detection independent of load order.
if dstTuning.AUTOHEALTHMOD ~= nil then
    print("[boss-health-scaling] ============================================================")
    print("[boss-health-scaling] Boss Health Scaling Mod: compatibility ERROR")
    print("[boss-health-scaling] The Automatic Health Adjust mod appears to be loaded.")
    print("[boss-health-scaling] These mods modify the same boss health values and cannot")
    print("[boss-health-scaling] safely be used together. Please disable one of them.")
    print("[boss-health-scaling] ============================================================")
    return
end

-- The shadow pieces are a special case: their three levels use different
-- fractions of the configured maximum health.
local shadowPieceHealthMultipliers = {0.1, 0.4, 1.0}

local minimumAffectedHealth = 2500
local defaultMaxBossHealth = 4000
local maxPlayersForScaling = 6

-- The list describes which prefabs are boss encounters. defaultHealth is
-- populated from DST's TUNING table below; it is never maintained here.
local bosses = {
    { name = "AncGuardian", prefabs = {"minotaur"} },
    { name = "Ancient_Guard_Tower", prefabs = {"vault_pillar_guard"} },
    { name = "Antlion", prefabs = {"antlion"} },
    { name = "Bearger", prefabs = {"bearger"} },
    { name = "Bearger_Armored", prefabs = {"mutatedbearger"} },
    { name = "Beequeen", prefabs = {"beequeen"} },
    { name = "Celestial_Champion1", prefabs = {"alterguardian_phase1"} },
    { name = "Celestial_Champion2", prefabs = {"alterguardian_phase2"} },
    { name = "Celestial_Champion3", prefabs = {"alterguardian_phase3"} },
    { name = "Celestial_Revenant", prefabs = {"alterguardian_phase1_lunarrift"} },
    { name = "Celestial_Scion", prefabs = {"alterguardian_phase4_lunarrift"} },
    { name = "Crabking", prefabs = {"crabking"} },
    { name = "Deerclops", prefabs = {"deerclops"} },
    { name = "Deerclops_Crystal", prefabs = {"mutateddeerclops"} },
    { name = "Dragonfly", prefabs = {"dragonfly"} },
    { name = "Eye_of_Terror", prefabs = {"eyeofterror"} },
    { name = "Eye_of_Terror_Twin1", prefabs = {"twinofterror1"} },
    { name = "Eye_of_Terror_Twin2", prefabs = {"twinofterror2"} },
    { name = "Frostjaw", prefabs = {"sharkboi"} },
    { name = "Klaus", prefabs = {"klaus"} },
    { name = "Malbatross", prefabs = {"malbatross"} },
    { name = "Moose", prefabs = {"moose"} },
    { name = "Nightmare_Werepig", prefabs = {"daywalker", "daywalker2"} },
    { name = "RLobster", prefabs = {"rocky"} },
    { name = "Shadow_Bishop", prefabs = {"shadow_bishop"} },
    { name = "Shadow_Knight", prefabs = {"shadow_knight"} },
    { name = "Shadow_Rook", prefabs = {"shadow_rook"} },
    { name = "Skeleton_A", prefabs = {"stalker_atrium"} },
    { name = "Skeleton", prefabs = {"stalker", "stalker_forest"} },
    { name = "Toadstool", prefabs = {"toadstool"} },
    { name = "ToadstoolMisery", prefabs = {"toadstool_dark"}, multiplier = 2 },
    { name = "Treeguard", prefabs = {"leif"} },
    { name = "W.A.R.B.O.T.", prefabs = {"wagboss_robot"} },
    { name = "Warg_Possessed", prefabs = {"mutatedwarg"} },
    { name = "Great_Depths_Worm", prefabs = {"worm_boss"} },
}

-- These prefabs do not use the ordinary PREFAB_HEALTH tuning name.
-- Keep these exceptions separate from the boss data itself.
local specialTuningKeys = {
    mutatedbearger = "MUTATED_BEARGER_HEALTH",
    mutateddeerclops = "MUTATED_DEERCLOPS_HEALTH",
    twinofterror1 = "TWIN1_HEALTH",
    twinofterror2 = "TWIN2_HEALTH",
    daywalker2 = "DAYWALKER_HEALTH",
    stalker_forest = "STALKER_HEALTH",
    mutatedwarg = "MUTATED_WARG_HEALTH",
}

-- Some encounters have additional tuning values that need to scale by the
-- same ratio as their main health value.
local relatedTuningKeys = {
    alterguardian_phase1 = {"ALTERGUARDIAN_PHASE1_SHIELDTRIGGER"},
    alterguardian_phase2 = {"ALTERGUARDIAN_PHASE2_MAXHEALTH"},
    alterguardian_phase3 = {"ALTERGUARDIAN_PHASE3_MAXHEALTH"},
    crabking = {
        "CRABKING_HEALTH_BONUS",
        "CRABKING_REGEN",
        "CRABKING_REGEN_BUFF",
        "CRABKING_FREEZE_THRESHOLD",
        "CRABKING_MOB_HEALTH",
        "CRABKING_MOB_HEALTH_BONUS_MAXGEM",
        "CRABKING_MOB_KNIGHT_HEALTH",
        "CRABKING_ICEWALL_HEALTH",
        "CRABKING_ICEWALL_HEALTH_BONUS",
        "CRABKING_ICEWALL_HEALTH_BONUS_MAXGEM",
    },
    stalker_atrium = {"STALKER_ATRIUM_PHASE2_HEALTH"},
}

-- These entities are deliberately not adjusted while already alive. Their
-- tuning values still change, so newly spawned entities use the new health.
local noExistingEntityHealthChange = {
    crabking = true,
    crabking_claw = true,
    crabking_mob = true,
    crabking_mob_knight = true,
}

local function Upper(value)
    return string.upper(value)
end

local function GetTuningTarget(prefab, name)
    -- Alter Guardian phases 2 and 3 use STARTHEALTH as the value passed to
    -- SetMaxHealth. Their separate MAXHEALTH values are handled above.
    if prefab == "alterguardian_phase2" or prefab == "alterguardian_phase3" then
        local key = Upper(prefab) .. "_STARTHEALTH"
        if dstTuning[key] ~= nil then
            return dstTuning, key
        end
    end

    local specialKey = specialTuningKeys[prefab]
    if specialKey ~= nil and dstTuning[specialKey] ~= nil then
        return dstTuning, specialKey
    end

    -- First try the usual PREFAB_HEALTH key, then the old mod's logical name.
    local candidates = {Upper(prefab) .. "_HEALTH"}
    if name ~= nil then
        table.insert(candidates, Upper(name) .. "_HEALTH")
    end

    for _, key in ipairs(candidates) do
        if dstTuning[key] ~= nil and type(dstTuning[key]) == "number" then
            return dstTuning, key
        end
    end

    -- A few tuning values are nested as globalTuning.PREFAB.HEALTH.
    local prefabTuning = dstTuning[Upper(prefab)]
    if type(prefabTuning) == "table" and type(prefabTuning.HEALTH) == "number" then
        return prefabTuning, "HEALTH"
    end

    if name ~= nil then
        local nameTuning = dstTuning[Upper(name)]
        if type(nameTuning) == "table" and type(nameTuning.HEALTH) == "number" then
            return nameTuning, "HEALTH"
        end
    end

    return nil, nil
end

local function IsShadowPiece(prefab)
    return prefab == "shadow_bishop" or prefab == "shadow_knight" or prefab == "shadow_rook"
end

local function CaptureBossDefaults()
    local prefabToBoss = {}

    for _, boss in ipairs(bosses) do
        boss.prefabData = {}
        boss.defaultHealth = 0

        for _, prefab in ipairs(boss.prefabs) do
            local data = {prefab = prefab, boss = boss}

            if IsShadowPiece(prefab) then
                local tuning = dstTuning[Upper(prefab)]
                local healthByLevel = tuning ~= nil and tuning.HEALTH or nil

                if type(healthByLevel) == "table"
                        and type(healthByLevel[1]) == "number"
                        and type(healthByLevel[2]) == "number"
                        and type(healthByLevel[3]) == "number" then
                    data.isShadowPiece = true
                    data.tuningContainer = tuning
                    data.tuningKey = "HEALTH"
                    data.defaultHealthByLevel = {}

                    for level = 1, 3 do
                        data.defaultHealthByLevel[level] = healthByLevel[level]
                    end

                    data.defaultHealth = healthByLevel[3]
                end
            else
                local tuningContainer, tuningKey = GetTuningTarget(prefab, boss.name)
                if tuningContainer ~= nil and type(tuningContainer[tuningKey]) == "number" then
                    data.tuningContainer = tuningContainer
                    data.tuningKey = tuningKey
                    data.defaultHealth = tuningContainer[tuningKey]
                end
            end

            if data.defaultHealth == nil or data.defaultHealth <= 0 then
                print("[boss-health-scaling] Could not find default health tuning for " .. prefab .. " (" .. boss.name .. ")")
            else
                boss.prefabData[prefab] = data
                boss.defaultHealth = math.max(boss.defaultHealth, data.defaultHealth)
                prefabToBoss[prefab] = data

                if data.defaultHealth > minimumAffectedHealth then
                    data.enabled = true
                    data.relatedTuningDefaults = {}

                    --print(string.format(
                    --        "[boss-health-scaling] Enabled %s (%s): key=%s, defaultHealth=%s",
                    --        boss.name,
                    --        prefab,
                    --        tostring(data.tuningKey),
                    --        tostring(data.defaultHealth)
                    --))

                    local relatedKeys = relatedTuningKeys[prefab]
                    if relatedKeys ~= nil then
                        for _, key in ipairs(relatedKeys) do
                            if type(dstTuning[key]) == "number" then
                                data.relatedTuningDefaults[key] = dstTuning[key]
                            else
                                print("[boss-health-scaling] Related tuning value not found: " .. key)
                            end
                        end
                    end

                    if prefab == "klaus" then
                        local enrageScale = dstTuning.KLAUS_ENRAGE_SCALE or 1
                        data.defaultEnragedHealth = data.defaultHealth * enrageScale * enrageScale * enrageScale
                    end
                else
                    print("[boss-health-scaling] Leaving " .. prefab .. " unchanged (" .. data.defaultHealth .. " HP)")
                end
            end
        end

        if boss.defaultHealth <= 0 then
            print("[boss-health-scaling] No usable default health found for " .. boss.name)
        end
    end

    return prefabToBoss
end

local prefabToBoss = CaptureBossDefaults()

local function CalculateHealth(numPlayers, defaultHealth, soloHealth)
    local onePlayerHealth = math.min(defaultHealth, soloHealth)
    local playerFraction = (numPlayers - 1) / (maxPlayersForScaling - 1)
    return onePlayerHealth + (defaultHealth - onePlayerHealth) * playerFraction
end

local function SetRelatedTuning(data, newHealth)
    if data.defaultHealth == nil or data.defaultHealth <= 0 then
        return
    end

    local ratio = newHealth / data.defaultHealth
    for key, defaultValue in pairs(data.relatedTuningDefaults or {}) do
        dstTuning[key] = defaultValue * ratio
    end
end

local function GetShadowLevel(inst)
    local level = tonumber(inst.level) or 1
    return math.max(1, math.min(3, level))
end

local function GetEntityTargetHealth(inst, data)
    local newHealth

    if data.isShadowPiece then
        local level = GetShadowLevel(inst)
        newHealth = data.currentHealthByLevel[level]
    else
        newHealth = data.currentHealth
    end

    if newHealth == nil then
        return nil
    end

    if inst.prefab == "klaus" and inst.enraged then
        newHealth = math.min(data.defaultEnragedHealth, data.currentHealth * 2)
    elseif (inst.prefab == "alterguardian_phase2" or inst.prefab == "alterguardian_phase3") and inst.unloadedhealthmultiplier ~= nil then
        newHealth = newHealth * inst.unloadedhealthmultiplier
    end

    return newHealth
end

local function AdjustExistingEntity(inst, data)
    if inst.components == nil or inst.components.health == nil then
        return
    end

    if inst.prefab == "leif" then
        if inst.SetLeifScale ~= nil then
            inst:SetLeifScale(inst._scale or 1)
        end
        return
    end

    local newHealth = GetEntityTargetHealth(inst, data)
    if newHealth == nil or newHealth == inst.components.health:GetMaxWithPenalty() then
        return
    end

    local percentBefore = inst.components.health:GetPercent()
    inst.components.health:SetMaxHealth(newHealth)
    inst.components.health:SetPercent(percentBefore)
end

local function DoHealthChange(_, _, testNumPlayers)
    local numPlayers = testNumPlayers or #GLOBAL.AllPlayers
    if numPlayers == nil or numPlayers <= 0 then
        return
    end

    numPlayers = math.max(1, math.min(maxPlayersForScaling, numPlayers))

    print("[boss-health-scaling] config data:" .. GetModConfigData("boss-health-scaling"))

    local maxBossHealth = GetModConfigData("boss-health-scaling") or defaultMaxBossHealth
    maxBossHealth = math.max(minimumAffectedHealth, maxBossHealth)

    -- First update every boss's tuning value. Defaults were captured once at
    -- initialization, so repeated player joins/leaves never compound changes.
    for _, boss in ipairs(bosses) do
        for _, prefab in ipairs(boss.prefabs) do
            local data = boss.prefabData[prefab]
            if data ~= nil and data.enabled then
                if data.isShadowPiece then
                    local healthByLevel = data.tuningContainer[data.tuningKey]
                    data.currentHealthByLevel = {}

                    for level = 1, 3 do
                        local defaultLevelHealth = data.defaultHealthByLevel[level]
                        local soloHealth = maxBossHealth * shadowPieceHealthMultipliers[level]
                        local newHealth = CalculateHealth(numPlayers, defaultLevelHealth, soloHealth)
                        data.currentHealthByLevel[level] = newHealth
                        healthByLevel[level] = newHealth
                    end

                    data.currentHealth = data.currentHealthByLevel[3]
                else
                    local multiplier = boss.multiplier or 1
                    local soloHealth = maxBossHealth * multiplier
                    local newHealth = CalculateHealth(numPlayers, data.defaultHealth, soloHealth)

                    data.currentHealth = newHealth
                    data.tuningContainer[data.tuningKey] = newHealth
                    SetRelatedTuning(data, newHealth)
                end
            end
        end
    end

    -- Then adjust already spawned entities, preserving their current health
    -- percentage. Crab King and its related pieces are deliberately excluded.
    for _, lInst in pairs(GLOBAL.Ents) do
        local prefab = lInst.prefab
        local data = prefab ~= nil and prefabToBoss[prefab] or nil

        if data ~= nil and data.enabled and not noExistingEntityHealthChange[prefab] then
            AdjustExistingEntity(lInst, data)
        end
    end
end

local function DoHealthChangeSoon(world, player)
    world:DoTaskInTime(1, DoHealthChange, player)
end

AddPrefabPostInit("world", function(world)
    world:ListenForEvent("ms_playerspawn", DoHealthChangeSoon)
    world:ListenForEvent("ms_playerleft", DoHealthChangeSoon)
end)

-- Preserve maximum health when boss entities are saved.
local function AddBossPrefabPostInit(prefabName, bossData)
    AddPrefabPostInit(prefabName, function(inst)
        if inst.components ~= nil and inst.components.health ~= nil then
            inst.components.health.save_maxhealth = true
        end

        -- Klaus's prefab scales enraged health by KLAUS_ENRAGE_SCALE cubed.
        -- Cap it after the original Enrage method has applied that scaling.
        if prefabName == "klaus" and type(inst.Enrage) == "function" then
            local oldEnrage = inst.Enrage
            inst.Enrage = function(inst, ...)
                local result = oldEnrage(inst, ...)

                if inst.components ~= nil and inst.components.health ~= nil then
                    local currentBaseHealth = bossData.currentHealth or dstTuning.KLAUS_HEALTH
                    local enragedCap = math.min(bossData.defaultEnragedHealth, currentBaseHealth * 2)
                    local percentBefore = inst.components.health:GetPercent()
                    inst.components.health:SetMaxHealth(enragedCap)
                    inst.components.health:SetPercent(percentBefore)
                end

                return result
            end
        end
    end)
end

for prefab, data in pairs(prefabToBoss) do
    AddBossPrefabPostInit(prefab, data)
end

-- Alter Guardian phases 2 and 3 can retain an unloaded-health multiplier.
-- Save it so the adjusted STARTHEALTH can be reapplied after waking.
for _, prefab in ipairs({"alterguardian_phase2", "alterguardian_phase3"}) do
    AddPrefabPostInit(prefab, function(inst)
        local oldOnSave = inst.OnSave
        inst.OnSave = function(inst, data, ...)
            local result
            if oldOnSave ~= nil then
                result = oldOnSave(inst, data, ...)
            end
            data.unloadedhealthmultiplier = inst.unloadedhealthmultiplier
            return result
        end

        local oldOnLoad = inst.OnLoad
        inst.OnLoad = function(inst, data, ...)
            local result
            if oldOnLoad ~= nil then
                result = oldOnLoad(inst, data, ...)
            end
            if data ~= nil and data.unloadedhealthmultiplier ~= nil then
                inst.unloadedhealthmultiplier = data.unloadedhealthmultiplier
            end
            return result
        end

        local oldOnEntityWake = inst.OnEntityWake
        inst.OnEntityWake = function(fInst, ...)
            if oldOnEntityWake ~= nil then
                oldOnEntityWake(fInst, ...)
            end

            local health = fInst.components ~= nil and fInst.components.health or nil
            local startHealth = dstTuning[Upper(fInst.prefab) .. "_STARTHEALTH"]
            if health ~= nil and startHealth ~= nil and health.maxhealth > startHealth then
                fInst.unloadedhealthmultiplier = health.maxhealth / startHealth
            end
        end
    end)
end
