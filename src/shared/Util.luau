local Util = {}

local REGION_MAP = {
	Head = "Head",
	UpperTorso = "Torso",
	LowerTorso = "Torso",
	LeftUpperArm = "LeftArm",
	LeftLowerArm = "LeftArm",
	LeftHand = "LeftArm",
	RightUpperArm = "RightArm",
	RightLowerArm = "RightArm",
	RightHand = "RightArm",
	LeftUpperLeg = "LeftLeg",
	LeftLowerLeg = "LeftLeg",
	LeftFoot = "LeftLeg",
	RightUpperLeg = "RightLeg",
	RightLowerLeg = "RightLeg",
	RightFoot = "RightLeg",
}

function Util.GetHitRegion(partName: string): string
	return REGION_MAP[partName] or "Torso"
end

function Util.CalculateDamage(baseDamage: number, headshotMult: number, region: string): number
	if region == "Head" then
		return baseDamage * headshotMult
	elseif region == "Torso" then
		return baseDamage
	else
		return baseDamage * 0.75
	end
end

function Util.GetCharacterFromPart(part: BasePart): (Model?, Player?)
	local character = part:FindFirstAncestorOfClass("Model")
	if character then
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			local Players = game:GetService("Players")
			local player = Players:GetPlayerFromCharacter(character)
			return character, player
		end
	end
	return nil, nil
end

return Util
