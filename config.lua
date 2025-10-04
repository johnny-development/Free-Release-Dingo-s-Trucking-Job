Config = {}

-- NPC Location
Config.JobNPC = {
    coords = vector3(764.57, -3206.4, 6.03),
    heading = 280.0,
    blip = true,
    blipName = "Trucking Jobs",
    blipSprite = 477,
    blipColor = 5
}

-- Truck and trailer spawn location
Config.SpawnLocation = {
    coords = vector3(777.26, -3213.07, 5.9),
    heading = 0.0
}

-- Vehicles
Config.TruckModel = 'packer'
Config.TrailerModel = 'trailers'

-- Drop-off locations with payment
Config.DropOffs = {
-- City
    {coords = vector3(1351.79, -739.48, 67.03), pay = 8000},
	{coords = vector3(625.25, 657.36, 128.91), pay = 9500},
	{coords = vector3(-397.33, 1206.91, 325.64), pay = 12500},
-- sandy
    {coords = vector3(2727.6, 2775.55, 36.05), pay = 23000},
    {coords = vector3(1108.29, 2053.79, 53.51), pay = 23000},
    {coords = vector3(2341.27, 3098.37, 48.06), pay = 23000},
    {coords = vector3(1869.97, 2577.79, 45.67), pay = 23000},
-- paleto
    {coords = vector3(-698.12, 5770.54, 17.33), pay = 37500},
    {coords = vector3(5.73, 6275.35, 31.24), pay = 37500},
    {coords = vector3(1466.22, 6506.54, 20.74), pay = 37500},
	{coords = vector3(2126.63, 4815.6, 41.2), pay = 37500}
}

-- Distance to complete job
Config.CompleteDistance = 10.0
