QBCore = exports['qb-core']:GetCoreObject()
local inJob = false
local truck, trailer
local dropOff = nil
local dropOffBlip = nil

-- NPC and blip creation (unchanged)
Citizen.CreateThread(function()
    local model = GetHashKey("s_m_m_trucker_01")
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(1) end

    local npc = CreatePed(4, model, Config.JobNPC.coords.x, Config.JobNPC.coords.y, Config.JobNPC.coords.z-1, Config.JobNPC.heading, false, true)
    FreezeEntityPosition(npc, true)
    SetEntityInvincible(npc, true)
    SetBlockingOfNonTemporaryEvents(npc, true)

    if Config.JobNPC.blip then
        local blip = AddBlipForCoord(Config.JobNPC.coords.x, Config.JobNPC.coords.y, Config.JobNPC.coords.z)
        SetBlipSprite(blip, Config.JobNPC.blipSprite)
        SetBlipColour(blip, Config.JobNPC.blipColor)
        SetBlipScale(blip, 0.8)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(Config.JobNPC.blipName)
        EndTextCommandSetBlipName(blip)
    end
end)

-- NPC interaction
Citizen.CreateThread(function()
    while true do
        Wait(0)
        local ped = PlayerPedId()
        local pos = GetEntityCoords(ped)
        local dist = #(pos - Config.JobNPC.coords)
        if dist < 3.0 then
            QBCore.Functions.DrawText3D(Config.JobNPC.coords.x, Config.JobNPC.coords.y, Config.JobNPC.coords.z + 1.0, "[E] Start Trucking Job")
            if IsControlJustReleased(0, 38) and not inJob then
                startJob()
            end
        end
    end
end)

function startJob()
    inJob = true
    dropOff = Config.DropOffs[math.random(1, #Config.DropOffs)]

    -- Spawn truck and trailer
    local truckHash = GetHashKey(Config.TruckModel)
    local trailerHash = GetHashKey(Config.TrailerModel)
    RequestModel(truckHash)
    RequestModel(trailerHash)
    while not HasModelLoaded(truckHash) or not HasModelLoaded(trailerHash) do Wait(10) end

    truck = CreateVehicle(truckHash, Config.SpawnLocation.coords.x, Config.SpawnLocation.coords.y, Config.SpawnLocation.coords.z, Config.SpawnLocation.heading, true, false)
    trailer = CreateVehicle(trailerHash, Config.SpawnLocation.coords.x + 5, Config.SpawnLocation.coords.y, Config.SpawnLocation.coords.z, Config.SpawnLocation.heading, true, false)

    AttachVehicleToTrailer(trailer, truck, 10.0)

    -- Give keys
    TriggerEvent('vehiclekeys:client:SetOwner', QBCore.Functions.GetPlate(truck))

    -- Put player in truck
    SetPedIntoVehicle(PlayerPedId(), truck, -1)

    -- Set GPS waypoint
    SetNewWaypoint(dropOff.coords.x, dropOff.coords.y)

    -- Drop-off blip
    if dropOffBlip then RemoveBlip(dropOffBlip) end
    dropOffBlip = AddBlipForCoord(dropOff.coords.x, dropOff.coords.y, dropOff.coords.z)
    SetBlipSprite(dropOffBlip, 477)
    SetBlipColour(dropOffBlip, 5)
    SetBlipScale(dropOffBlip, 0.8)
    SetBlipAsShortRange(dropOffBlip, false)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Delivery Location")
    EndTextCommandSetBlipName(dropOffBlip)

    QBCore.Functions.Notify("Trucking job started! Deliver the trailer to the marked location.")

    -- Marker & delivery check
    Citizen.CreateThread(function()
        while inJob do
            Wait(0)
            local pos = GetEntityCoords(PlayerPedId())
            local distance = #(pos - dropOff.coords)
            DrawMarker(1, dropOff.coords.x, dropOff.coords.y, dropOff.coords.z - 1.0, 0,0,0,0,0,0,3.0,3.0,1.0,255,165,0,100,0,0,0,1)

            if distance < 3.0 then
    QBCore.Functions.DrawText3D(dropOff.coords.x, dropOff.coords.y, dropOff.coords.z + 1.0, "[E] Deliver Trailer")
    if IsControlJustReleased(0, 38) then
        local playerVehicle = GetVehiclePedIsIn(PlayerPedId(), false)
        -- Check if player is in assigned truck AND trailer is attached
        if playerVehicle == truck and IsVehicleAttachedToTrailer(truck) then
            completeJob()
        else
            QBCore.Functions.Notify("You must use the assigned truck with the attached trailer!", "error")
        end
    end
end

        end
    end)
end

function completeJob()
    if inJob and dropOff then
        TriggerServerEvent('dingos_trucking:completeJob', dropOff.pay)
        if truck and DoesEntityExist(truck) then DeleteVehicle(truck) end
        if trailer and DoesEntityExist(trailer) then DeleteVehicle(trailer) end
        if dropOffBlip then RemoveBlip(dropOffBlip) dropOffBlip = nil end
        inJob = false
        dropOff = nil
        QBCore.Functions.Notify("Delivery complete!")
    end
end
