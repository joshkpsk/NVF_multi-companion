--!strict

local DEFAULT_MAX_COMPANIONS = 4
local followers_quest: FormId? = nil

local function get_max_companions(): number
    return config.get_int("max_companions") or DEFAULT_MAX_COMPANIONS
end

local function resolve_followers_quest(): FormId?
    if followers_quest == nil then
        followers_quest = forms.by_editor_id("VNPCFollowers")
        if followers_quest == nil then
            log.warn("Multi-Companion: could not resolve VNPCFollowers quest")
        end
    end
    return followers_quest
end

local function refresh_companion_flags()
    local quest_id = resolve_followers_quest()
    if quest_id == nil then
        return
    end

    local raw_count = quests.variable(quest_id, "nCurrentFollowers")
    local current = if type(raw_count) == "number" then raw_count else 0
    local max_allowed = get_max_companions()

    if current < max_allowed then
        quests.set_variable(quest_id, "bHumanoidInParty", 0)
        quests.set_variable(quest_id, "bCritterInParty", 0)
        log.debug("Multi-Companion: cleared party flags (" .. tostring(current) .. "/" .. tostring(max_allowed) .. ")")
    end
end

function on_init()
    events.subscribe("game-loaded")
    events.subscribe("new-game")
    events.subscribe("menu-close")
    log.info("Multi-Companion initialized (max_companions = " .. tostring(get_max_companions()) .. ")")
end

function on_event(kind: EventKind, _data: any)
    if kind == "game-loaded" or kind == "new-game" then
        followers_quest = nil
        refresh_companion_flags()
    elseif kind == "menu-close" then
        refresh_companion_flags()
    end
end

function on_config_changed(key: string)
    if key == "max_companions" then
        refresh_companion_flags()
    end
end