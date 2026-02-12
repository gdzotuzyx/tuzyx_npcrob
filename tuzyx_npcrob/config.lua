Config = {}

Config.MinimumPolice = 1            -- How many police must be online
Config.RobTime = 5000               -- Time in milliseconds (5 seconds)
Config.PoliceNotifyChance = 30      -- Percentage chance (0-100) to call police
Config.PoliceJobName = 'police'     -- The name of your police job in ESX

Config.Rewards = {
    { item = 'money', min = 1000, max = 5000, chance = 40 },
    { item = 'black_money', min = 2000, max = 10000, chance = 40 },
    { item = 'jewels', min = 1, max = 3, chance = 20 }
}