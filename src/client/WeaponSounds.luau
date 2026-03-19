local WeaponSounds = {}

local camera = workspace.CurrentCamera

-- Roblox library sound asset IDs per weapon
local SOUND_IDS = {
	AssaultRifle = { Fire = "rbxassetid://168143115", Reload = "rbxassetid://168411640" },
	SMG = { Fire = "rbxassetid://168143115", Reload = "rbxassetid://168411640" },
	Shotgun = { Fire = "rbxassetid://168013145", Reload = "rbxassetid://168411640" },
	Sniper = { Fire = "rbxassetid://168143115", Reload = "rbxassetid://168411640" },
	Pistol = { Fire = "rbxassetid://168143115", Reload = "rbxassetid://168411640" },
	RocketLauncher = { Fire = "rbxassetid://168513088", Reload = "rbxassetid://168411640" },
}

-- Per-weapon pitch/volume tuning
local SOUND_SETTINGS = {
	AssaultRifle = { FireVolume = 0.7, FirePitch = 1.0, ReloadVolume = 0.5 },
	SMG = { FireVolume = 0.6, FirePitch = 1.3, ReloadVolume = 0.5 },
	Shotgun = { FireVolume = 0.9, FirePitch = 0.8, ReloadVolume = 0.5 },
	Sniper = { FireVolume = 1.0, FirePitch = 0.7, ReloadVolume = 0.5 },
	Pistol = { FireVolume = 0.6, FirePitch = 1.4, ReloadVolume = 0.5 },
	RocketLauncher = { FireVolume = 1.0, FirePitch = 0.6, ReloadVolume = 0.5 },
}

local fireSounds: { [string]: Sound } = {}
local reloadSounds: { [string]: Sound } = {}

function WeaponSounds:Init()
	for weaponId, ids in SOUND_IDS do
		local settings = SOUND_SETTINGS[weaponId]

		local fireSound = Instance.new("Sound")
		fireSound.Name = weaponId .. "_Fire"
		fireSound.SoundId = ids.Fire
		fireSound.Volume = settings and settings.FireVolume or 0.7
		fireSound.PlaybackSpeed = settings and settings.FirePitch or 1.0
		fireSound.Parent = camera
		fireSounds[weaponId] = fireSound

		local reloadSound = Instance.new("Sound")
		reloadSound.Name = weaponId .. "_Reload"
		reloadSound.SoundId = ids.Reload
		reloadSound.Volume = settings and settings.ReloadVolume or 0.5
		reloadSound.PlaybackSpeed = 1.0
		reloadSound.Parent = camera
		reloadSounds[weaponId] = reloadSound
	end
end

function WeaponSounds:PlayFire(weaponId: string)
	local sound = fireSounds[weaponId]
	if sound then
		sound:Stop()
		sound:Play()
	end
end

function WeaponSounds:PlayReload(weaponId: string)
	local sound = reloadSounds[weaponId]
	if sound then
		sound:Stop()
		sound:Play()
	end
end

return WeaponSounds
