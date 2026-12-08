-- Crit attribution from UNIT_COMBAT("target"), which fires for everyone's hits on the target.
-- Only hits that one of our casts, swings or ticks explains may show as ours.

local now = 0
local swingSpeed = 2.0
local targetGUID = "Creature-1"

GetTime = function() return now end
UnitGUID = function(unit)
	if unit == "target" then return targetGUID end
	return "Player-1"
end
UnitAttackSpeed = function() return swingSpeed, nil end
UnitRangedDamage = function() return 3.0 end
IsAutoRepeatSpell = function() return false end
IsCurrentSpell = function() return false end
InCombatLockdown = function() return true end

local FIRE, PHYSICAL, NATURE = 4, 1, 8
local SPELLS = {
	[133] = { role = "damage", school = FIRE, periodic = false },   -- Fireball
	[8921] = { role = "damage", school = 64, periodic = true },     -- Moonfire
	[1079] = { role = "damage", school = PHYSICAL, periodic = true }, -- Rip
	[467] = { role = "aura", school = NATURE, periodic = true },    -- Thorns
}

local ns = {
	L = {},
	char = {},
	Logic = { AutoAttackID = function() return 6603 end },
	Database = { Get = function() return nil end },
	ValueIsSecret = function() return false end,
	TableIsSecret = function() return false end,
	SpellRole = function(id) return SPELLS[id] and SPELLS[id].role or "other" end,
	SpellSchool = function(id) return SPELLS[id] and SPELLS[id].school or nil end,
	SpellPeriodic = function(id) return SPELLS[id] and SPELLS[id].periodic or false end,
}

local chunk = assert(loadfile("CritMaticForever/Recorder.lua"))
chunk("CritMaticForever", ns)

local shown = {}
ns.Recorder.ShowCrit = function(kind, amount, spellID)
	shown[#shown + 1] = spellID
end
ns.Recorder.inCombat = true

local failures = 0
local function check(label, expected)
	local got = shown[#shown]
	if #shown == 0 then
		got = nil
	end
	if got ~= expected then
		failures = failures + 1
		io.stderr:write(string.format("FAIL %s: expected %s, got %s\n", label, tostring(expected), tostring(got)))
	end
	shown = {}
end

local function reset()
	ns.Recorder.damageCasts = {}
	ns.Recorder.castHistory = {}
	ns.Recorder.channelCast = nil
	ns.Recorder.reactiveSpell = nil
	ns.Recorder.lastHurt = nil
	ns.Recorder.lastTick = {}
	ns.Recorder.meleeActive = false
	ns.Recorder.autoRepeat = false
	ns.Recorder.ResetSwing()
	ns.char.castLearn = {}
	shown = {}
end

local function cast(spellID)
	ns.Recorder.NoteCast("player", nil, spellID)
end

local function hit(crit, school, action)
	ns.Recorder.OnUnitCombat("target", action or "WOUND", crit and "CRITICAL" or "", 100, school)
end

-- Our Fireball lands as a normal hit; a party mage's fire crit right after is not ours.
reset()
now = 10
cast(133)
now = 11
hit(false, FIRE)
hit(true, FIRE)
check("other fire crit after our normal Fireball", nil)

-- Our Fireball crit is still ours.
reset()
now = 20
cast(133)
now = 21
hit(true, FIRE)
check("our Fireball crit", 133)

-- Our Fireball is resisted; the next fire crit is someone else's.
reset()
now = 30
cast(133)
now = 31
hit(false, FIRE, "RESIST")
hit(true, FIRE)
check("other fire crit after our resisted Fireball", nil)

-- Not swinging and no cast: a physical crit belongs to someone else.
reset()
now = 40
hit(true, PHYSICAL)
check("physical crit while not attacking", nil)

-- Swinging every 2s. Our swing, then a warrior's crit half a second later, then our crit swing.
reset()
ns.Recorder.meleeActive = true
now = 50
hit(false, PHYSICAL)
now = 50.5
hit(true, PHYSICAL)
check("warrior crit between our swings", nil)
now = 52
hit(true, PHYSICAL)
check("our auto attack crit on time", 6603)

-- First swing after starting to attack counts at once.
reset()
ns.Recorder.meleeActive = true
now = 60
hit(true, PHYSICAL)
check("first auto attack crit", 6603)

-- Moonfire ticks every 3s. A crit 0.5s after our tick is someone else's arcane hit.
reset()
now = 70
cast(8921)
now = 71
hit(false, 64) -- the direct part
now = 73
hit(false, 64) -- first tick
now = 73.5
hit(true, 64)
check("other arcane crit between Moonfire ticks", nil)
now = 76
hit(true, 64)
check("our Moonfire tick crit", 8921)

-- Rip bleeding while we stand still: a tick crit after 3s is ours.
reset()
now = 80
cast(1079)
now = 81
hit(false, PHYSICAL) -- Rip's cast is used up by the first hit
now = 83
hit(true, PHYSICAL)
check("our Rip tick crit while not swinging", 1079)

-- Thorns only answers a hit on us. A party shaman's nature crit is not Thorns.
reset()
now = 90
ns.Recorder.NoteCast("player", nil, 467)
now = 92
hit(true, NATURE)
check("nature crit without being hit", nil)
ns.Recorder.OnUnitCombat("player", "WOUND", "", 50, PHYSICAL)
hit(true, NATURE)
check("Thorns crit right after we are hit", 467)

-- A cast on another mob cannot take a crit on the current target.
reset()
now = 100
cast(133)
targetGUID = "Creature-2"
now = 101
hit(true, FIRE)
check("Fireball cast on another target", nil)
targetGUID = "Creature-1"

if failures > 0 then
	io.stderr:write(failures .. " recorder test(s) failed\n")
	os.exit(1)
end
print("recorder tests passed")
