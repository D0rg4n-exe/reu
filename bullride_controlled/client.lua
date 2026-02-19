local currentIndex = 1

-- The steerable mount (invisible horse)
local spawnedMount = nil
-- The visible "skin" (bull)
local spawnedSkin  = nil

-- ---------------- Utils ----------------
local function notify(msg)
  if not Config.UseChatNotify then return end
  TriggerEvent('chat:addMessage', { args = { '^3BullRide^7', msg } })
end

local function loadModel(model)
  local hash = GetHashKey(model)
  if not IsModelInCdimage(hash) then
    return false, ("Model not in cdimage: %s"):format(model)
  end

  RequestModel(hash)
  local timeout = GetGameTimer() + 8000
  while not HasModelLoaded(hash) do
    Wait(10)
    if GetGameTimer() > timeout then
      return false, ("Model load timeout: %s"):format(model)
    end
  end
  return true, hash
end

local function drawText3D(x, y, z, text)
  local onScreen, _x, _y = GetScreenCoordFromWorldCoord(x, y, z)
  if not onScreen then return end
  SetTextScale(0.35, 0.35)
  SetTextFontForCurrentCommand(1)
  SetTextColor(255, 255, 255, 215)
  SetTextCentre(true)
  DisplayText(CreateVarString(10, "LITERAL_STRING", text), _x, _y)
end

-- GetMount native (RDR2/RedM)
local function getPlayerMount()
  local ped = PlayerPedId()
  return Citizen.InvokeNative(0xE7E11B8DCBED1058, ped) -- GetMount
end

local function isPlayerMountedOn(entity)
  if not DoesEntityExist(entity) then return false end
  local mount = getPlayerMount()
  return (mount ~= 0 and mount == entity)
end

local function cleanup()
  local ped = PlayerPedId()

  -- If player is on our mount, dismount first
  if spawnedMount and DoesEntityExist(spawnedMount) and isPlayerMountedOn(spawnedMount) then
    TaskDismountAnimal(ped, 0, 0, 0, 0, 0)
    Wait(600)
  end

  if spawnedSkin and DoesEntityExist(spawnedSkin) then
    SetEntityAsMissionEntity(spawnedSkin, true, true)
    DeleteEntity(spawnedSkin)
  end
  spawnedSkin = nil

  if spawnedMount and DoesEntityExist(spawnedMount) then
    SetEntityAsMissionEntity(spawnedMount, true, true)
    DeleteEntity(spawnedMount)
  end
  spawnedMount = nil
end

local function spawnControlledBull()
  local ped = PlayerPedId()
  local bullData = Config.Bulls[currentIndex]

  local okBull, bullHashOrErr = loadModel(bullData.model)
  if not okBull then
    notify(("Error bull: %s"):format(bullHashOrErr))
    return
  end

  local okHorse, horseHashOrErr = loadModel(Config.HorseModel)
  if not okHorse then
    notify(("Error horse: %s"):format(horseHashOrErr))
    return
  end

  -- Remove previous
  cleanup()
  Wait(200)

  local p = Config.RidePoint
  local heading = Config.RideHeading

  -- 1) Invisible horse (steerable)
  local horse = CreatePed(horseHashOrErr, p.x, p.y, p.z, heading, true, true, true, true)
  if not DoesEntityExist(horse) then
    notify("Could not create horse mount.")
    return
  end

  SetEntityAsMissionEntity(horse, true, true)
  SetEntityVisible(horse, false)
  -- Keep collision ON so movement/physics feel normal

  -- 2) Visible bull skin
  local bull = CreatePed(bullHashOrErr, p.x, p.y, p.z, heading, true, true, true, true)
  if not DoesEntityExist(bull) then
    notify("Could not create bull skin.")
    DeleteEntity(horse)
    return
  end

  SetEntityAsMissionEntity(bull, true, true)

  -- Make bull passive & non-interfering
  FreezeEntityPosition(bull, true)
  SetEntityInvincible(bull, true)
  SetBlockingOfNonTemporaryEvents(bull, true)
  SetEntityCollision(bull, false, false)

  -- Attach bull to horse
  local ox, oy, oz = Config.AttachOffset.x, Config.AttachOffset.y, Config.AttachOffset.z
  local rx, ry, rz = Config.AttachRot.x, Config.AttachRot.y, Config.AttachRot.z

  AttachEntityToEntity(
    bull, horse, 0,
    ox, oy, oz,
    rx, ry, rz,
    false, false, false, false, 2, true
  )

  -- Mount the horse -> you can steer like a normal horse
  TaskMountAnimal(ped, horse, -1, -1, 2.0, 1, 0, 0)

  spawnedMount = horse
  spawnedSkin  = bull

  SetModelAsNoLongerNeeded(bullHashOrErr)
  SetModelAsNoLongerNeeded(horseHashOrErr)

  notify(("Controlled bull spawned: %s"):format(bullData.label))
end

-- ---------------- Main Loop ----------------
CreateThread(function()
  notify("BullRide loaded. Go to the point: E=spawn/ride, G=cycle bull, Backspace=despawn.")

  while true do
    Wait(0)

    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local p = Config.RidePoint
    local dist = #(coords - p)

    if dist < Config.MarkerDrawDist then
      if Config.UseMarker then
        DrawMarker(
          1,
          p.x, p.y, p.z - 1.0,
          0.0, 0.0, 0.0,
          0.0, 0.0, 0.0,
          0.6, 0.6, 0.6,
          255, 255, 255, 120,
          false, false, 2, false, nil, nil, false
        )
      end

      if dist < (Config.InteractDist + 1.5) then
        local bullData = Config.Bulls[currentIndex]
        drawText3D(p.x, p.y, p.z + 0.8,
          ("~e~E~q~ = Spawn & Ride\n~e~G~q~ = Cycle bull\n~e~Backspace~q~ = Despawn\nCurrent: ~t6~%s~q~"):format(bullData.label)
        )

        if IsControlJustPressed(0, Config.KeyCycle) then
          currentIndex = currentIndex + 1
          if currentIndex > #Config.Bulls then currentIndex = 1 end
          notify(("Selected: %s"):format(Config.Bulls[currentIndex].label))
        end

        if IsControlJustPressed(0, Config.KeySpawnOrRide) then
          spawnControlledBull()
        end

        if IsControlJustPressed(0, Config.KeyDespawn) then
          cleanup()
          notify("Removed.")
        end
      end
    end
  end
end)

AddEventHandler('onResourceStop', function(res)
  if res ~= GetCurrentResourceName() then return end
  cleanup()
end)
