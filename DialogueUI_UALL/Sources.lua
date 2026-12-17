-- Dialogue UI - UALL: where each Ukrainian text comes from. Two sources, both optional (no texts of ours):
--   UALL Forever (UALLF): its words through Window.lua's oracles and Core.lua's probe; it has no public API.
--   ClassicUA: its read-only public API, the global ClassicUA_API (set at ClassicUA's PLAYER_LOGIN; its
--     README, "Для розробників аддонів"). Each function takes an ID and/or the English the game shows and
--     returns the Ukrainian or nil.
-- The API counts only while it is a table whose `version` is a number >= 1 and which has the function asked
-- for. It is looked up on every call (an API that appears late still works), every call runs under pcall,
-- and anything but a non-empty string means "no translation": what happens without ClassicUA.
--
-- Which source goes first when both have a text (measured 2026-12-17 on the Forever data both ship):
--   quest texts and titles  UALLF, ClassicUA fills the rest. Both have ~4,900 of the same quests; ClassicUA has
--                           ~1,000 more, but 27% of its shared ones are marked AI, and the two name NPCs
--                           differently, so the title follows the text it heads.
--   NPC talk, replies       UALLF, ClassicUA fills the rest (93% of ClassicUA's gossip is marked AI).
--   NPC, item, spell names  ClassicUA, UALLF fills the rest (the owner's rule for game names).
--   objective lines         ClassicUA (whole lines, "slain" ones too); UALLF swaps only a whole item or NPC name.
-- The original key (UALLF's own key; ClassicUA's tooltip key without UALLF) shows the English from both. UALLF's own off switch,
-- reverse mode and per-part settings turn off only UALLF's words; ClassicUA's options turn off its API itself.

local _, ns = ...
local Text, KeyHeld = ns.Text, ns.KeyHeld
if not (Text and KeyHeld) then return end   -- Core.lua didn't load: nothing to add to

local FIRST_CLASSICUA = { quest = false, talk = false, name = true, line = true }

local function Loaded(name)
    local ok, v = pcall(function()
        if C_AddOns and C_AddOns.IsAddOnLoaded then return C_AddOns.IsAddOnLoaded(name) end
        return IsAddOnLoaded and IsAddOnLoaded(name)
    end)
    return ok and v and true or false
end
function ns.UALLFLoaded() return Loaded("UALLF") end

-- The original key held: English from every source. UALLF loaded: its key (normal mode). Only ClassicUA:
-- its tooltip key (ClassicUA_Options.tooltip_original_key, read only), as UADD does. Else, or odd: Shift.
local KEYS = { SHIFT = true, CTRL = true, ALT = true }
function ns.KeyOriginal()
    local ok, held = pcall(function()
        local s = _G.UALLFSettingsDB
        if ns.UALLFLoaded() and type(s) == "table" then return s.reverseOriginal ~= true and KeyHeld(s) end
        local o = Loaded("ClassicUA") and not ns.UALLFLoaded() and _G.ClassicUA_Options
        local key = type(o) == "table" and o.tooltip_original_key
        return KeyHeld({ originalKey = KEYS[key] and key or "SHIFT" })
    end)
    return ok and held and true or false
end

-- ── ClassicUA_API ───────────────────────────────────────────────────────────────

-- The function `name` of a usable API; with no name, whether the API is usable at all.
local function Fn(name)
    local ok, fn = pcall(function()
        local api = _G.ClassicUA_API
        if type(api) ~= "table" then return nil end
        local v = api.version
        if type(v) ~= "number" or not (v >= 1) then return nil end
        if name == nil then return true end
        local f = api[name]
        return type(f) == "function" and f or nil
    end)
    return ok and fn or nil
end
function ns.CUAReady() return Fn() ~= nil end

-- Our name in Dialogue UI's translator tooltip ("Translation source: ..."): the sources in use at login.
function ns.SourceNames()
    local uallf, cua = ns.UALLFLoaded(), ns.CUAReady()
    return uallf and cua and "UALL Forever, ClassicUA" or cua and "ClassicUA" or "UALL Forever"
end

-- ClassicUA's text and its second value (isAI, an NPC's title), or nil. Never raises.
local function CUA(name, ...)
    if ns.KeyOriginal() then return nil end
    local f = Fn(name)
    if not f then return nil end
    local ok, text, extra = pcall(f, ...)
    text = ok and Text(text) or nil
    if not text then return nil end
    return text, extra
end
ns.CUA = CUA

-- `uallf` and `cua` are called only as needed: a UALLF lookup writes into a hidden font string and is counted.
local function Pick(part, uallf, cua)
    local a, b = uallf, cua
    if FIRST_CLASSICUA[part] then a, b = cua, uallf end
    local ok, v = pcall(a)
    if ok and v then return v end
    ok, v = pcall(b)
    return ok and v or nil
end

local function U(kind, en, quiet)
    return ns.UA and ns.UA(kind, en, quiet) or nil   -- Window.lua's oracles; it gates them on UALLF
end

-- ── Parts of the window ─────────────────────────────────────────────────────────

-- NPC talk and the quest greeting (Window.lua's TalkText); unit "npc" picks the NPC's own lines.
function ns.Talk(en)
    en = Text(en)
    return en and Pick("talk", function() return U("talk", en) end, function() return (CUA("GetGossipText", en, "npc")) end)
end

-- The player's reply options (Live.lua) and the answer shown after "Show answer." (Window.lua).
function ns.Reply(en)
    en = Text(en)
    return en and Pick("talk", function() return U("talk", en) end, function() return (CUA("GetGossipOption", en, "npc")) end)
end

-- The NPC the player talks to, by the ID in its GUID ("Creature-0-4378-0-38-1234-00004A8E21").
local function NpcID()
    local ok, id = pcall(function()
        local kind, id = UnitGUID("npc"):match("^(%a+)%-[^%-]*%-[^%-]*%-[^%-]*%-[^%-]*%-(%d+)%-")
        if kind == "Creature" or kind == "Vehicle" then return tonumber(id) end
    end)
    return ok and id or nil
end

-- An NPC's name. ClassicUA knows NPCs by ID, so it answers only for the NPC the player talks to.
function ns.NpcName(en)
    en = Text(en)
    return en and Pick("name", function() return U("npc", en) end, function()
        if UnitName("npc") ~= en then return nil end
        local id = NpcID()
        return id and (CUA("GetNpcName", id, "npc", en))
    end)
end

-- A quest's title in an NPC's list. UALLF looks titles up by English name and checks UI strings and NPC
-- names first: such a hit isn't the quest's own.
function ns.QuestTitle(questID, en)
    en = Text(en)
    return en and Pick("quest", function()
        local ua = U("title", en)
        if ua and (ns.Same(ua, U("label", en, true)) or ns.Same(ua, U("npc", en, true))) then return nil end
        return ua
    end, function() return (CUA("GetQuestTitle", questID)) end)
end

-- Reward and required-item buttons (Rewards.lua), by the ID Dialogue UI keeps on the button.
function ns.ItemName(id, en)
    return Pick("name", function() return U("item", en) end, function() return (CUA("GetItemName", id, en)) end)
end
function ns.SpellName(id, en)
    return Pick("name", function() return U("spell", en) end, function() return (CUA("GetSpellName", id, en)) end)
end

-- "Kobold Vermin slain: 3/8" on the Progress page, the whole line (Rewards.lua tries UALLF's names after).
function ns.ObjectiveLine(questID, text)
    return (CUA("GetQuestObjectiveLine", questID, text))
end

-- ── Quest text (Core.lua) ───────────────────────────────────────────────────────

-- UALLF_GetQuestTranslation(questID), if UALLF ever offers it: a copy, never its own table. Text still
-- holding $N/$B tokens is not localized for the player: it doesn't count.
function ns.UALLFApiQuest(questID)
    local api = _G.UALLF_GetQuestTranslation
    if type(api) ~= "function" then return nil end
    local ok, res = pcall(api, questID)
    if not (ok and type(res) == "table") then return nil end
    local function Clean(v)
        v = Text(v)
        local ok2, raw = pcall(function() return v and v:find("%$[NnBbCcRrGg]") end)
        return (ok2 and not raw) and v or nil
    end
    local data = { title = Clean(res.title), description = Clean(res.description),
                   objectives = Clean(res.objectives or res.objective), progress = Clean(res.progress),
                   completion = Clean(res.completion) }
    if data.description or data.progress or data.completion then return data end
end

-- ClassicUA's field per Core.lua field, and the game's English for it: only for the quest the NPC shows
-- (ClassicUA needs it for the parts of a text that depend on the English, else it gives nil).
local QUEST = {
    { field = "title",       api = "GetQuestTitle" },
    { field = "description", api = "GetQuestDescription", en = "GetQuestText" },
    { field = "objectives",  api = "GetQuestObjective",   en = "GetObjectiveText" },
    { field = "progress",    api = "GetQuestProgress",    en = "GetProgressText" },
    { field = "completion",  api = "GetQuestCompletion",  en = "GetRewardText" },
}

local function English(fname)
    local fn = fname and _G[fname]
    if type(fn) ~= "function" then return nil end
    local ok, v = pcall(fn)
    return ok and Text(v) or nil
end

-- UALLF's quest data (or nil) with ClassicUA's for the fields UALLF lacks; the source ("cua" when only
-- ClassicUA's) and whether a ClassicUA text in it is marked AI.
function ns.MergeQuest(questID, uallf)
    if not Fn() then return uallf, nil, nil end
    local current = questID == (GetQuestID and GetQuestID())
    local out, used, ai = {}, false, false
    for _, q in ipairs(QUEST) do
        local mine = uallf and uallf[q.field]
        if mine then
            out[q.field] = mine
        else
            local text, isAI = CUA(q.api, questID, current and English(q.en) or nil)
            out[q.field] = text
            if text then used, ai = true, ai or isAI == true end
        end
    end
    if not used then return uallf, nil, nil end
    return out, uallf and "+cua" or "cua", ai
end

ns.sourcesInstalled = true
