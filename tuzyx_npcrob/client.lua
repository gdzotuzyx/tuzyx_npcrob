local ESX = exports['es_extended']:getSharedObject()
local robbedPeds = {}

local function loadAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        RequestAnimDict(dict)
        Wait(5)
    end
end

local function robNpc(entity)
    -- Manual Distance Check (Extra Security)
    local playerCoords = GetEntityCoords(cache.ped)
    local npcCoords = GetEntityCoords(entity)
    if #(playerCoords - npcCoords) > 2.5 then 
        return lib.notify({type = 'error', description = 'You are too far away!'}) 
    end

    local serverId = NetworkGetNetworkIdFromEntity(entity)
    if robbedPeds[serverId] then
        return lib.notify({type = 'error', description = 'This person has already been robbed!'})
    end

    ESX.TriggerServerCallback('robbery:canRob', function(canRob, reason)
        if not canRob then
            return lib.notify({type = 'error', description = reason})
        end

        local dict = "random@mugging3"
        loadAnimDict(dict)
        FreezeEntityPosition(entity, true)
        TaskSetBlockingOfNonTemporaryEvents(entity, true)
        TaskPlayAnim(entity, dict, "handsup_standing_base", 8.0, -8.0, -1, 49, 0, false, false, false)

        if math.random(1, 100) <= Config.PoliceNotifyChance then
            TriggerServerEvent('cd_dispatch:AddNotification', {
                job_table = {Config.PoliceJobName}, 
                coords = npcCoords,
                title = '10-18 - Okradanie miestnich',
                message = 'Miestni bol okradnuti',
                flash = 0,
                unique_id = tostring(math.random(000000, 999999)),
                blip = { sprite = 458, scale = 1.2, color = 1, label = 'NPC Robbery', time = 60 }
            })
        end

        TaskStartScenarioInPlace(cache.ped, "PROP_HUMAN_PARKING_METER", 0, true)
        
        if lib.progressBar({
            duration = Config.RobTime,
            label = 'Searching pockets...',
            useWhileDead = false,
            canCancel = true,
            disable = { move = true, car = true, combat = true }
        }) then
            ClearPedTasks(cache.ped)
            robbedPeds[serverId] = true
            TriggerServerEvent('robbery:payout')
            
            SetTimeout(5000, function()
                if DoesEntityExist(entity) then
                    FreezeEntityPosition(entity, false)
                    ClearPedTasks(entity)
                    TaskSmartFleePed(entity, cache.ped, 100.0, -1)
                end
            end)
        else
            ClearPedTasks(cache.ped)
            if DoesEntityExist(entity) then
                FreezeEntityPosition(entity, false)
                ClearPedTasks(entity)
                TaskSmartFleePed(entity, cache.ped, 100.0, -1)
            end
        end
    end)
end

exports.ox_target:addGlobalPed({
    {
        name = 'npc_robbery',
        icon = 'fa-solid fa-mask',
        label = 'Rob Citizen',
        distance = 2.0, -- This limits how far away the 'eye' icon appears
        canInteract = function(entity)
            -- Only allow interaction if NPC is alive and NOT a player
            return not IsPedAPlayer(entity) and not IsPedDeadOrDying(entity)
        end,
        onSelect = function(data)
            robNpc(data.entity)
        end
    }
})