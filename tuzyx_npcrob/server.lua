local ESX = exports['es_extended']:getSharedObject()

ESX.RegisterServerCallback('robbery:canRob', function(source, cb)
    local xPlayers = ESX.GetExtendedPlayers('job', Config.PoliceJobName)
    
    if #xPlayers < Config.MinimumPolice then
        cb(false, 'Not enough police in the city!')
    else
        cb(true)
    end
end)

RegisterNetEvent('robbery:payout', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    local roll = math.random(1, 100)
    local cumulativeChance = 0
    local selectedReward = nil

    for _, reward in ipairs(Config.Rewards) do
        cumulativeChance = cumulativeChance + reward.chance
        if roll <= cumulativeChance then
            selectedReward = reward
            break
        end
    end

    if selectedReward then
        local amount = math.random(selectedReward.min, selectedReward.max)
        
        if selectedReward.item == 'money' then
            xPlayer.addMoney(amount)
        elseif selectedReward.item == 'black_money' then
            xPlayer.addAccountMoney('black_money', amount)
        else
            if exports.ox_inventory:CanCarryItem(src, selectedReward.item, amount) then
                exports.ox_inventory:AddItem(src, selectedReward.item, amount)
            end
        end
        TriggerClientEvent('ox_lib:notify', src, {type = 'success', description = 'You found '..amount..'x '..selectedReward.item})
    end
end)