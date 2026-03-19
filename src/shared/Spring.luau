--[[
	Spring physics class for smooth weapon sway, recoil, and camera effects.
	Usage:
		local spring = Spring.new(Vector3.zero)
		spring.Speed = 20
		spring.Damper = 0.8
		spring:Impulse(Vector3.new(0, 1, 0)) -- kick upward
		local offset = spring:Update(dt) -- call each frame
]]

local Spring = {}
Spring.__index = Spring

function Spring.new(initial: Vector3?): any
	local self = setmetatable({}, Spring)
	local init = initial or Vector3.zero

	self.Position = init
	self.Velocity = Vector3.zero
	self.Target = init
	self.Speed = 20
	self.Damper = 0.8

	return self
end

function Spring:Impulse(force: Vector3)
	self.Velocity += force
end

function Spring:SetTarget(target: Vector3)
	self.Target = target
end

function Spring:Update(dt: number): Vector3
	local speed = self.Speed
	local damper = self.Damper

	local displacement = self.Position - self.Target
	local springForce = -speed * speed * displacement
	local dampingForce = -2 * damper * speed * self.Velocity

	local acceleration = springForce + dampingForce
	self.Velocity += acceleration * dt
	self.Position += self.Velocity * dt

	return self.Position
end

function Spring:Reset(position: Vector3?)
	local pos = position or Vector3.zero
	self.Position = pos
	self.Velocity = Vector3.zero
	self.Target = pos
end

return Spring
