local types = require("openmw.types")
local world = require("openmw.world")

local INTERVAL = 5
local elapsed = 0

-- Morrowind race IDs → Tamrielic lore names
local RACE_NAMES = {
    ["argonian"] = "Argonian",
    ["breton"]   = "Breton",
    ["dark elf"] = "Dunmer",
    ["high elf"] = "Altmer",
    ["imperial"] = "Imperial",
    ["khajiit"]  = "Khajiit",
    ["nord"]     = "Nord",
    ["orc"]      = "Orsimer",
    ["redguard"] = "Redguard",
    ["wood elf"] = "Bosmer",
}

-- Capitalises the first letter of each word; apostrophes are treated as
-- interior word characters so "Ald'ruhn" stays "Ald'ruhn", not "Ald'Ruhn".
local function titleCase(str)
    return (str:lower():gsub("(%a)([%w']*)", function(first, rest)
        return first:upper() .. rest
    end))
end

local function getPresence()
    local ok, result = pcall(function()
        local player = world.players[1]
        if not player then return nil end
        if not player.cell then return nil end
        local cell = player.cell
        local npcRec = types.NPC.record(player)

        local classRec = types.NPC.classes.records[npcRec.class]
        local raceRec  = types.NPC.races.records[npcRec.race]

        local region = cell.region
        local rawLocation
        if cell.isExterior then
            -- Named exterior cells (towns, cities) have cell.name set; unnamed cells do not
            rawLocation = cell.name ~= "" and cell.name
                or (region ~= "" and region or "Wilderness")
        else
            rawLocation = cell.name
        end
        local location = titleCase(rawLocation)

        local raceId = npcRec.race:lower()
        local race = RACE_NAMES[raceId]
            or (raceRec and raceRec.name and titleCase(raceRec.name))
            or titleCase(npcRec.race)

        return {
            name     = npcRec.name,
            race     = race,
            class    = classRec and titleCase(classRec.name) or titleCase(npcRec.class),
            level    = types.Actor.stats.level(player).current,
            location = location,
        }
    end)
    if not ok then
        print("[DISCORD] error: " .. tostring(result))
        return nil
    end
    return result
end

local function printPresence()
    local p = getPresence()
    if not p then return end
    print("[DISCORD]"
        .. " name="     .. (p.name or "")
        .. "|race="     .. (p.race or "")
        .. "|class="    .. (p.class or "")
        .. "|level="    .. tostring(p.level or 0)
        .. "|location=" .. (p.location or "Unknown"))
end

local function onUpdate(dt)
    elapsed = elapsed + dt
    if elapsed >= INTERVAL then
        elapsed = 0
        printPresence()
    end
end

return {
    engineHandlers = {
        onUpdate = onUpdate
    }
}
