QBCore = exports['qb-core']:GetCoreObject()

RegisterNetEvent('dingos_trucking:completeJob')
AddEventHandler('dingos_trucking:completeJob', function(pay)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if Player then
        Player.Functions.AddMoney('bank', pay, "trucking-job")
        TriggerClientEvent('QBCore:Notify', src, "Job completed! You earned $"..pay)
    end
end)
