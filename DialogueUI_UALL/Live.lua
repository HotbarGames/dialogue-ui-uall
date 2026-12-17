-- Dialogue UI - UALL: parts of the window that follow the game's own data and UALL Forever's
-- show-the-English key. Same rules as Window.lua: UALLF's and ClassicUA's words only (Sources.lua picks),
-- any error of ours leaves the English.
--
--   Reply options and quests in an NPC's list: Window.lua's SetButtonText wrapper asks here first.
--     Dialogue UI keeps on each button what it shows (gossipOptionID, questID); we ask the game for that
--     option's or quest's English text and swap exactly that part of the label, so the key prefix ("1. "),
--     Forever's quest level and Dialogue UI's colours stay as it drew them. A label the game's text
--     isn't in ("Show answer.", a renamed option) goes the old way (ByLabel, Window.lua's ListTitle).
--     (UALLF looks quest titles up by English name: its table by quest ID is not reachable from outside.)
--   NPC name on the page: with Dialogue UI's "Show NPC Name On Page" on, it writes "Name: " before
--     the quest text, but not before a translation. We add it, with UALLF's name for the NPC.
--   UALLF's original key (Shift by default, its settings can change it): Dialogue UI draws its page
--     once, so when the key's state flips we draw the open quest page again, keeping the picked reward.
--     Gossip pages are left as they are: drawing them again drops the earlier lines shown above and
--     can make Dialogue UI auto-pick an option.

local _, ns = ...
local Text, UA = ns.Text, ns.UA
local Reply, QuestTitle, NpcName = ns.Reply, ns.QuestTitle, ns.NpcName   -- UALLF's or ClassicUA's (Sources.lua)
if not (Text and UA and Reply and QuestTitle and NpcName) then return end   -- a file didn't load: stay English

local function Try(fn, ...)
    local ok, res = pcall(fn, ...)
    if ok then return res end
end

-- `label` with the game's English `en` at its end (or anywhere, for options) swapped for `ua`.
local function Swap(label, en, ua, anywhere)
    local s, e
    if anywhere then
        s, e = label:find(en, 1, true)
    elseif #label >= #en and label:sub(-#en) == en then
        s, e = #label - #en + 1, #label
    end
    if s then return label:sub(1, s - 1) .. ua .. label:sub(e + 1) end
end

-- ── Reply options ───────────────────────────────────────────────────────────────

-- The label without its key prefix ("<key>. ", "1." by default), maybe coloured.
local function ByLabel(name, Strip)
    local prefix, rest = name:match("^([%w%-]+%. )(.+)$")
    local ua = rest and Reply(Strip(rest))
    if not ua then
        if prefix and prefix:find("^%d+%. $") then return nil end   -- a number: it was a key prefix
        prefix, rest = nil, name
        ua = Reply(Strip(name))
        if not ua then return nil end
    end
    local color = rest:match("^(|c%x%x%x%x%x%x%x%x)") or rest:match("^(|cn[%w_]+:)")
    if color and rest:sub(-2) == "|r" then ua = color .. ua .. "|r" end
    return (prefix or "") .. ua
end

-- The game's English for the option with this ID (C_GossipInfo, the list Dialogue UI drew from).
local function OptionEnglish(id)
    if id == nil or not (C_GossipInfo and C_GossipInfo.GetOptions) then return nil end
    for _, o in ipairs(C_GossipInfo.GetOptions() or {}) do
        if type(o) == "table" and o.gossipOptionID == id then return Text(o.name) end
    end
end

-- Window.lua's ButtonText calls this for every reply option label (Strip: its colour-code remover).
function ns.OptionText(button, name, Strip)
    local en = Try(OptionEnglish, button.gossipOptionID)
    en = en and Strip(en)
    if not (en and name:find(en, 1, true)) then return ByLabel(name, Strip) end
    local ua = Reply(en)
    return ua and Swap(name, en, ua, true)
end

-- ── Quests in an NPC's list ─────────────────────────────────────────────────────

-- The game's English title for this quest ID: the gossip lists, else the quest greeting's.
local function QuestEnglish(questID)
    if type(questID) ~= "number" or questID <= 0 then return nil end
    local G = C_GossipInfo or {}
    for _, get in ipairs({ G.GetAvailableQuests or false, G.GetActiveQuests or false }) do
        for _, q in ipairs(get and get() or {}) do
            if type(q) == "table" and q.questID == questID then return Text(q.title) end
        end
    end
    for i = 1, (GetNumAvailableQuests and GetNumAvailableQuests() or 0) do
        if select(5, GetAvailableQuestInfo(i)) == questID then return Text(GetAvailableTitle(i)) end
    end
    for i = 1, (GetNumActiveQuests and GetNumActiveQuests() or 0) do
        if GetActiveQuestID(i) == questID then return Text(GetActiveTitle(i)) end
    end
end

-- Window.lua's ButtonText calls this for quest buttons; `fallback` is its ListTitle (by the label alone).
function ns.QuestLabel(button, name, fallback)
    local en = Try(QuestEnglish, button.questID)
    if not (en and Swap(name, en, "")) then return fallback(name) end
    local ua = QuestTitle(button.questID, en)
    return ua and Swap(name, en, ua)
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
    local name = NpcName(en) or en
    local out = {}
    for k, v in pairs(r) do out[k] = v end
    for _, k in ipairs({ "description", "progress", "completion" }) do
        if Text(out[k]) then out[k] = name .. ": " .. out[k] end
    end
    return out
end

-- ── Redraw when UALLF's original key flips ──────────────────────────────────────

-- UALLF's state and the key for every source (Sources.lua): either flip changes the page.
local function ShowsOriginal()
    local ok, v = pcall(ns.QuestShowsOriginal or error)
    local ok2, k = pcall(ns.KeyOriginal or error)
    return tostring(ok and v or false) .. tostring(ok2 and k or false)
end

-- Quest pages whose drawing depends only on the quest; the Complete page's picked reward is put back.
local QUEST_PAGES = { HandleQuestDetail = true, HandleQuestProgress = true, HandleQuestComplete = true }

local function PageToRedraw()
    local f = _G.DUIQuestFrame
    if type(f) ~= "table" or not (f.IsVisible and f:IsVisible()) then return nil end
    local h = f.handler
    if QUEST_PAGES[h] and type(f[h]) == "function" then return f, h end
end

-- Dialogue UI's own calls stay outside our pcall: its errors stay its own.
local function Redraw()
    local ok, f, h = pcall(PageToRedraw)
    if not (ok and f) then return end
    local choice = f.rewardChoiceID
    f[h](f)
    if choice ~= nil and f.rewardChoiceID == nil and type(f.SelectRewardChoice) == "function" then
        f:SelectRewardChoice(choice)
    end
end
ns.Redraw = Redraw

-- Next frame, once per frame: Core.lua answers Dialogue UI from its per-frame cache within one frame.
local shown, queued = ShowsOriginal(), false   -- UALLF's settings, if it's on, are loaded before us (OptionalDeps)
local function RedrawNow()
    queued = false
    Redraw()
end
local keyWatch = CreateFrame("Frame")
keyWatch:RegisterEvent("MODIFIER_STATE_CHANGED")
keyWatch:SetScript("OnEvent", function()
    local now = ShowsOriginal()
    if now == shown or queued then
        shown = now
        return
    end
    shown, queued = now, true
    if not pcall(C_Timer.After, 0, RedrawNow) then queued = false end
end)

ns.liveInstalled = true
