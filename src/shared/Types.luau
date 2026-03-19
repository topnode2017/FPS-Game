export type WeaponConfig = {
	Name: string,
	Damage: number,
	HeadshotMultiplier: number,
	FireRate: number,
	MagSize: number,
	ReserveAmmo: number,
	ReloadTime: number,
	Spread: number,
	SpreadADS: number,
	RecoilPattern: { Vector2 },
	Range: number,
	WeaponType: string,
	BurstCount: number?,
	PelletCount: number?,
	ProjectileSpeed: number?,
	ExplosionRadius: number?,
	EquipTime: number,
	MovementSpeedMult: number,
}

export type PlayerState = {
	Health: number,
	MaxHealth: number,
	Alive: boolean,
	Team: string,
	Kills: number,
	Deaths: number,
	CurrentWeapon: string?,
	Ammo: number,
	ReserveAmmo: number,
	IsReloading: boolean,
	IsSprinting: boolean,
	IsCrouching: boolean,
	IsADS: boolean,
}

export type HitInfo = {
	HitPlayer: Player,
	HitPart: string,
	Damage: number,
	Origin: Vector3,
	Direction: Vector3,
	Distance: number,
	WeaponName: string,
	Timestamp: number,
}

export type RoundState = {
	Phase: string,
	TimeRemaining: number,
	Scores: { [string]: number },
	RoundNumber: number,
}

return nil
