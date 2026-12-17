-- Dialogue UI - UALL: names on the reward and required-item buttons, and the objective progress lines of
-- the Progress page, from UALL Forever's and ClassicUA's data (no words of ours: what both lack stays English).
-- ClassicUA (Sources.lua) answers by the item's or spell's ID and translates whole objective lines.
--
-- Two more oracles (Window.lua's header says how an oracle works):
--   item   QuestProgressItem1's name (QuestHooks pins it: itemNames by English name)  settings quests.items, items.name
--   spell  a cast bar's text, pet bar first (CastBarHooks: uiStrings, then spell
--          names by English name)                                                  settings spells.castbar, spells.name
-- Dialogue UI keeps QuestFrame hidden, so the item button is never on screen. A cast bar is used only while
-- its unit casts nothing: UALLF's hook would otherwise answer with the name of the spell being cast.
--
-- Where it goes in: after SetItemName of Dialogue UI's item button (we read the name it drew, swap it and
-- let the button measure it again), and Window.lua's InsertText wrapper on the Progress page (lines "- <objective>" from GetQuestLogLeaderBoard).
-- Without ClassicUA's line, one changes only when its name part is a whole item or NPC name UALLF has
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

-- ── Reward buttons ──────────────────────────────────────────────────────────────

local function Try(fn, ...)
    local ok, res = pcall(fn, ...)
    if ok then return res end
end

-- What the button shows now, read back from its name FontString, and UALLF's word for it. Dialogue UI
-- marks each button with what it holds (objectType, set before the name): an item or a spell asks that
-- oracle; the rest (currency, faction, skill, "Honor"...) asks for a game label. Amounts stay as they are.
local ORACLE_FOR = { item = "item", spell = "spell" }

local function Shown(button)
    local fs = button.Name
    local en = type(fs) == "table" and fs.GetText and Text(fs:GetText())
    if not en or en:find("^[%d%s%p]+$") then return nil end
    local kind = ORACLE_FOR[button.objectType]
    if kind == "item" and ns.ItemName then return fs, en, ns.ItemName(button.itemID, en) end    -- Sources.lua: ClassicUA by ID too
    if kind == "spell" and ns.SpellName then return fs, en, ns.SpellName(button.spellID, en) end
    if kind then return fs, en, UA(kind, en) end
    return fs, en, UA("label", en, true)
end

-- Dialogue UI's own steps after a name (SetItemName): size back to default, the text, fit the button to it.
local function Refit(button, fs, text)
    if button.ResetToDefaultSize then button:ResetToDefaultSize() end
    fs:SetText(text)
    if button.FitToName then button:FitToName() end
end

-- Runs after Dialogue UI's SetItemName: the English is drawn and measured, then swapped and measured again.
-- If that fails half way, the English goes back the same way.
local function AfterItemName(button)
    local ok, fs, en, ua = pcall(Shown, button)
    if not (ok and ua) then return end
    if not pcall(Refit, button, fs, ua) then pcall(Refit, button, fs, en) end
end

local hooked = setmetatable({}, { __mode = "k" })

local function HookItemButton(obj)   -- once per object
    if type(obj) ~= "table" or type(obj.SetItemName) ~= "function" or hooked[obj] then return end
    if pcall(hooksecurefunc, obj, "SetItemName", AfterItemName) then hooked[obj] = true end
end

-- "Linen Cloth: 3/10" (Classic), "3/10 Linen Cloth" (Retail), each maybe with "(Complete)" after.
local function LineUA(body)
    local core, done = body:match("^(.-)%s*%(([^%(%)]+)%)$")
    local whole = ns.ObjectiveLine and ns.ObjectiveLine(GetQuestID and GetQuestID(), body)   -- ClassicUA: the whole
    if whole and whole ~= body and not (done and whole:find("(" .. done .. ")", 1, true)) then   -- line, "(Complete)"
        return whole                                                                        -- too, unless left English
    end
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
    HookItemButton(_G.DUIDialogItemButtonMixin)   -- buttons Dialogue UI creates later (the small buttons show only amounts)
    if type(f) ~= "table" then return false end
    if type(f.itemButtonPool) == "table" and f.itemButtonPool.ProcessAllObjects then
        pcall(f.itemButtonPool.ProcessAllObjects, f.itemButtonPool, HookItemButton)
    end
    return true
end

ns.rewardsInstalled = Try(Install) or false
