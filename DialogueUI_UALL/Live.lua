-- Dialogue UI - UALL: parts of the window that follow Dialogue UI's own data and UALL Forever's
-- show-the-English key. Same rules as Window.lua: UALLF's words only (through Window.lua's oracles),
-- every wrapper calls the original outside our pcall, any error of ours leaves the English.
--
--   Reply options: SetGossip gets the option's text from the game (data.name). We look up exactly that
--     text and swap it inside the label, so the key prefix ("1. ") and Dialogue UI's colour stay.
--     Labels SetGossip didn't draw ("Show answer.") go the old way: the label without its key prefix.
--   Quests in an NPC's list: SetQuestName gets the title alone (questInfo.title); Dialogue UI adds the
--     level itself. We hand it a copy with UALLF's title. (UALLF looks titles up by English name here:
--     its table by quest ID is not reachable from outside.) Window.lua's ListTitle stays as the fallback.
--   NPC name on the page: with Dialogue UI's "Show NPC Name On Page" on, it writes "Name: " before
--     the quest text, but not before a translation. We add it, with UALLF's name for the NPC.
--   UALLF's original key (Shift by default, its settings can change it): Dialogue UI draws its page
--     once, so when the key's state flips we ask it to redraw (its own OnSettingsChanged, as after a
--     change of its own settings).

local _, ns = ...
local Text, Same, UA = ns.Text, ns.Same, ns.UA
if not (Text and Same and UA) then return end   -- Core.lua or Window.lua didn't load: stay English

local wrapped = setmetatable({}, { __mode = "k" })

local function Wrap(obj, key, make)   -- obj[key] = make(original); once per object and key
    if type(obj) ~= "table" or type(obj[key]) ~= "function" then return end
    wrapped[obj] = wrapped[obj] or {}
    if wrapped[obj][key] then return end
    wrapped[obj][key] = true
    obj[key] = make(obj[key])
end

local function Try(fn, ...)
    local ok, res = pcall(fn, ...)
    if ok then return res end
end

-- ── Reply options ───────────────────────────────────────────────────────────────

local pending   -- data.name of the option SetGossip is drawing now

-- The label without its key prefix ("<key>. ", "1." by default), maybe coloured.
local function ByLabel(name, Strip)
    local prefix, rest = name:match("^([%w%-]+%. )(.+)$")
    local ua = rest and UA("talk", Strip(rest))
    if not ua then
        if prefix and prefix:find("^%d+%. $") then return nil end   -- a number: it was a key prefix
        prefix, rest = nil, name
        ua = UA("talk", Strip(name))
        if not ua then return nil end
    end
    local color = rest:match("^(|c%x%x%x%x%x%x%x%x)") or rest:match("^(|cn[%w_]+:)")
    if color and rest:sub(-2) == "|r" then ua = color .. ua .. "|r" end
    return (prefix or "") .. ua
end

-- Window.lua's ButtonText calls this for every reply option label (Strip: its colour-code remover).
function ns.OptionText(name, Strip)
    local en = pending and Text(Strip(pending))
    local s, e
    if en then s, e = name:find(en, 1, true) end
    if not s then return ByLabel(name, Strip) end   -- not from SetGossip, or Dialogue UI renamed the option
    local ua = UA("talk", en)
    return ua and (name:sub(1, s - 1) .. ua .. name:sub(e + 1))
end

-- ── Quests in an NPC's list ─────────────────────────────────────────────────────

-- UALLF's bag lookup checks UI strings and NPC names before quest titles: such a hit isn't the quest's own.
local function ListTitleUA(questInfo)
    local en = type(questInfo) == "table" and Text(questInfo.title)
    local ua = en and UA("title", en)
    if ua and (Same(ua, UA("label", en, true)) or Same(ua, UA("npc", en, true))) then return nil end
    return ua
end

local function WrapOptionButton(obj)
    Wrap(obj, "SetGossip", function(orig)
        return function(self, data, ...)
            pending = type(data) == "table" and Try(Text, data.name) or nil
            local a, b = orig(self, data, ...)
            pending = nil
            return a, b
        end
    end)
    Wrap(obj, "SetQuestName", function(orig)
        return function(self, questInfo, ...)
            local ua = Try(ListTitleUA, questInfo)
            local info = ua and setmetatable({ title = ua }, { __index = questInfo }) or questInfo
            ns.questNamed = true   -- looked up here: Window.lua's ListTitle skips this label
            local a, b = orig(self, info, ...)
            ns.questNamed = false
            return a, b
        end
    end)
end

-- ── NPC name before the quest text ──────────────────────────────────────────────

-- Core.lua's getter passes Dialogue UI's answer through this (under pcall); a copy, never the cached table.
function ns.WithNpcName(r)
    local db = _G.DialogueUI_DB
    if type(r) ~= "table" or type(db) ~= "table" or db.ShowNPCNameOnPage ~= true then return r end
    if db.TranslatorShowOriginalText == true then return r end   -- its English paragraph already has the name
    if not (UnitExists and UnitExists("npc")) then return r end
    local en = Text(UnitName("npc"))
    if not en then return r end
    local name = UA("npc", en) or en
    local out = {}
    for k, v in pairs(r) do out[k] = v end
    for _, k in ipairs({ "description", "progress", "completion" }) do
        if Text(out[k]) then out[k] = name .. ": " .. out[k] end
    end
    return out
end

-- ── Redraw when UALLF's original key flips ──────────────────────────────────────

local function ShowsOriginal()
    local ok, v = pcall(ns.QuestShowsOriginal or error)
    return ok and v or false
end

local function Redraw()
    local f = _G.DUIQuestFrame
    if type(f) ~= "table" or type(f.OnSettingsChanged) ~= "function" then return end
    if f.IsVisible and not f:IsVisible() then return end
    f:OnSettingsChanged()
end
ns.Redraw = Redraw

local shown = ShowsOriginal()   -- UALLF's settings are loaded: it is our dependency
local keyWatch = CreateFrame("Frame")
keyWatch:RegisterEvent("MODIFIER_STATE_CHANGED")
keyWatch:SetScript("OnEvent", function()
    local now = ShowsOriginal()
    if now == shown then return end
    shown = now
    Try(Redraw)
end)

local function Install()
    local f = _G.DUIQuestFrame
    WrapOptionButton(_G.DUIDialogOptionButtonMixin)   -- buttons Dialogue UI creates later
    if type(f) ~= "table" then return false end
    WrapOptionButton(f.AcceptButton)
    WrapOptionButton(f.ExitButton)
    if type(f.optionButtonPool) == "table" and f.optionButtonPool.ProcessAllObjects then
        pcall(f.optionButtonPool.ProcessAllObjects, f.optionButtonPool, WrapOptionButton)
    end
    return true
end

ns.liveInstalled = Try(Install) or false
