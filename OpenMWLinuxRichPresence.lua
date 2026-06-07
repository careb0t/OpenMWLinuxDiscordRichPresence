local types = require("openmw.types")
local world = require("openmw.world")

local INTERVAL = 5
local elapsed = 0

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
        local location = cell.isExterior and (region ~= "" and region or "Wilderness") or cell.name

        return {
            name     = npcRec.name,
            race     = raceRec  and raceRec.name  or npcRec.race,
            class    = classRec and classRec.name or npcRec.class,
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
