-- Dialogue UI - UALL: names on the reward and required-item buttons, and the objective progress lines of
-- the Progress page, from UALL Forever's own data (no words of ours: what UALLF lacks stays English).
--
-- Two more oracles (Window.lua's header says how an oracle works):
--   item   QuestProgressItem1's name (QuestHooks pins it: itemNames by English name)  settings quests.items, items.name
--   spell  a cast bar's text, pet bar first (CastBarHooks: uiStrings, then spell
--          names by English name)                                                  settings spells.castbar, spells.name
-- Dialogue UI keeps QuestFrame hidden, so the item button is never on screen. A cast bar is used only while
-- its unit casts nothing: UALLF's hook would otherwise answer with the name of the spell being cast.
--
-- Where it goes in: SetItemName of Dialogue UI's item button mixins (it measures the name right after),
-- and Window.lua's InsertText wrapper on the Progress page (lines "- <objective>" from GetQuestLogLeaderBoard).
-- An objective line changes only when its name part is a whole item or NPC name UALLF has
-- ("- Linen Cloth: 3/10"); "- Kobold Vermin slain: 3/10" stays English: UALLF's objective-line table
-- is only reachable through its quest tracker, and writing there could break the tracker's layout.

local _, ns = ...
local Text, UA, ORACLE, GATES, Ask = ns.Text, ns.UA, ns.ORACLE, ns.GATES, ns.Ask
if not (Text and UA and ORACLE and GATES and Ask) then return end   -- Window.lua didn't load: stay English

-- ── Oracles ─────────────────────────────────────────────────────────────────────

local function ItemWidget()
    local qf = _G.QuestFrame
    if type(qf) == "table" and qf.IsVisible and qf:IsVisible() then return nil end   -- Blizzard's window in use
    local b = _G.QuestProgressItem1
    return (type(b) == "table" and b.Name) or _G.QuestProgressItem1Name
end

local BARS = { "PetCastingBarFrame", "TargetFrameSpellBar", "FocusFrameSpellBar" }

local function Casting(unit)
    if type(unit) ~= "string" then return true end
    local ok, busy = pcall(function()
        return (UnitCastingInfo and UnitCastingInfo(unit)) ~= nil or (UnitChannelInfo and UnitChannelInfo(unit)) ~= nil
    end)
    return not ok or busy
end

local function SpellWidget()
    for _, name in ipairs(BARS) do
        local bar = _G[name]
        if type(bar) == "table" and type(bar.Text) == "table" and not Casting(bar.unit) then return bar.Text end
    end
end

ORACLE.item  = function(en) return Ask(ItemWidget(), en) end
ORACLE.spell = function(en) return Ask(SpellWidget(), en) end
GATES.item   = { "quests.items", "items.name" }
GATES.spell  = { "spells.castbar", "spells.name" }

-- ── Wrapping Dialogue UI ────────────────────────────────────────────────────────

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

-- An item, else a spell, else a game label ("Honor", "Experience": rewards that are labels).
local function RewardName(name)
    return UA("item", name) or UA("spell", name, true) or UA("label", name, true)
end

local function WrapItemButton(obj)
    Wrap(obj, "SetItemName", function(orig)
        return function(self, name, ...)
            return orig(self, Text(name) and Try(RewardName, name) or name, ...)
        end
    end)
end

-- "Linen Cloth: 3/10" (Classic), "3/10 Linen Cloth" (Retail), each maybe with "(Complete)" after.
local function LineUA(body)
    local core, done = body:match("^(.-)%s*%(([^%(%)]+)%)$")
    if not core then core = body end
    local doneUA = done and UA("label", done, true)
    if done and not doneUA then return nil end   -- never half English
    local tail = doneUA and (" (" .. doneUA .. ")") or ""
    local name, count = core:match("^(.-):%s*(%d+%s*/%s*%d+)$")
    if name then
        local ua = UA("item", name) or UA("npc", name, true)
        return ua and (ua .. ": " .. count .. tail)
    end
    local count2, rest = core:match("^(%d+%s*/%s*%d+)%s+(.+)$")
    if rest then
        local ua = UA("item", rest) or UA("npc", rest, true)
        return ua and (count2 .. " " .. ua .. tail)
    end
end

local function ProgressLines(text)
    local changed = false
    local out = text:gsub("[^\n]+", function(line)
        local body = line:match("^%- (.+)$")
        local ua = body and LineUA(body)
        if ua then
            changed = true
            return "- " .. ua
        end
    end)
    return changed and out or nil
end
ns.ProgressLines = ProgressLines   -- Window.lua's InsertText wrapper calls it on the Progress page

local function Install()
    local f = _G.DUIQuestFrame
    WrapItemButton(_G.DUIDialogItemButtonMixin)        -- buttons Dialogue UI creates later
    WrapItemButton(_G.DUIDialogSmallItemButtonMixin)
    if type(f) ~= "table" then return false end
    if type(f.itemButtonPool) == "table" and f.itemButtonPool.ProcessAllObjects then
        pcall(f.itemButtonPool.ProcessAllObjects, f.itemButtonPool, WrapItemButton)
    end
    return true
end

ns.rewardsInstalled = Try(Install) or false
