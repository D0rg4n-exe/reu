Config = {}

-- Interaction point (change to your location)
Config.RidePoint   = vector3(-370.12, 793.86, 116.18) -- example near Valentine
Config.RideHeading = 0.0

Config.UseMarker      = true
Config.MarkerDrawDist = 25.0
Config.InteractDist   = 2.0

-- Keys
Config.KeySpawnOrRide = 0xCEFD9220 -- E
Config.KeyCycle       = 0x8CC9CD42 -- G
Config.KeyDespawn     = 0x156F7119 -- BACKSPACE

-- Bull skins you can cycle
Config.Bulls = {
  { label = "Bull (a_c_bull_01)", model = "a_c_bull_01" },
  -- Add more animals if you like:
  -- { label = "Bison", model = "a_c_bison_01" },
}

-- Controlled bull mode:
-- We mount an invisible horse (fully steerable), and attach a bull ped as the visible skin.
Config.HorseModel = "a_c_horse_americanpaint_overo"

-- Adjust bull position/rotation relative to the horse (fine-tune in-game)
Config.AttachOffset = vector3(0.0, 0.25, 0.05) -- x, y, z
Config.AttachRot    = vector3(0.0, 0.0, 0.0)   -- pitch, roll, yaw

-- If your server build dislikes chat:addMessage, set this false (still shows 3D prompt)
Config.UseChatNotify = true
