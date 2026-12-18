-------------------------------------------------------------------------------
--  PanelMenu (WoW Forever)
--  A Titan Panel / LibDataBroker plugin: click it for a list of every game
--  panel (character, spellbook, talents, quest log, ...) and click one to open
--  it.
--
--  Panels with a micro button are opened by a secure click on that button,
--  the same as clicking it yourself: opening the spellbook or talents from
--  addon code taints them on this client. The list is a small frame of secure
--  buttons, so it can't be opened in combat (the game forbids showing it).
-------------------------------------------------------------------------------

local ADDON = ...
local PREFIX = "|cff66ccffPanelMenu:|r "

local function Print(msg) print(PREFIX .. msg) end

local function LoadUI(name)
    local load = (C_AddOns and C_AddOns.LoadAddOn) or LoadAddOn
    if load then pcall(load, name) end
end

-- Each entry: label, icon, micro = micro button names (first that exists is
-- used, by secure click), func = fallback when there is no micro button.
local ENTRIES = {
    { label = CHARACTER_BUTTON or "Character", icon = "INV_Chest_Cloth_17",
      micro = { "CharacterMicroButton" } },
    { label = SPELLBOOK or "Spellbook", icon = "INV_Misc_Book_09",
      micro = { "SpellbookMicroButton", "PlayerSpellsMicroButton" } },
    { label = TALENTS or "Talents", icon = "Ability_Marksmanship",
      micro = { "TalentMicroButton" } },
    { label = PROFESSIONS_BUTTON or "Professions", icon = "Trade_BlackSmithing",
      micro = { "ProfessionMicroButton" } },
    { label = QUEST_LOG or "Quest Log", icon = "INV_Misc_Note_01",
      micro = { "QuestLogMicroButton" } },
    { label = ACHIEVEMENTS or "Achievements", icon = "INV_Misc_Coin_02",
      micro = { "AchievementMicroButton" } },
    { label = SOCIAL_BUTTON or "Social", icon = "INV_Letter_15",
      micro = { "SocialsMicroButton", "FriendsMicroButton", "QuickJoinToastButton" },
      func = function() if ToggleFriendsFrame then ToggleFriendsFrame() end end },
    { label = GUILD or "Guild", icon = "INV_Shirt_GuildTabard_01",
      micro = { "GuildMicroButton" } },
    { label = DUNGEONS_BUTTON or "Group Finder", icon = "Spell_Holy_PrayerOfHealing02",
      micro = { "LFGMicroButton", "LFDMicroButton" } },
    { label = PLAYER_V_PLAYER or "PvP", icon = "INV_BannerPVP_01",
      micro = { "PVPMicroButton" } },
    { label = COLLECTIONS or "Collections", icon = "Ability_Mount_RidingHorse",
      micro = { "CollectionsMicroButton" } },
    { label = ADVENTURE_JOURNAL or "Adventure Guide", icon = "INV_Misc_Book_11",
      micro = { "EJMicroButton" } },
    { label = WORLD_MAP or "World Map", icon = "INV_Misc_Map_01",
      micro = { "WorldMapMicroButton" },
      func = function() if ToggleWorldMap then ToggleWorldMap() end end },
    { label = "Bags", icon = "INV_Misc_Bag_08",
      func = function() if ToggleAllBags then ToggleAllBags() end end },
    { label = MACROS or "Macros", icon = "INV_Misc_Note_06",
      func = function()
          if not ShowMacroFrame then LoadUI("Blizzard_MacroUI") end
          if ShowMacroFrame then ShowMacroFrame() end
      end },
    { label = "Calendar", icon = "INV_Misc_Note_02",
      available = function()
          if ToggleCalendar then return true end
          return C_AddOns and C_AddOns.DoesAddOnExist and C_AddOns.DoesAddOnExist("Blizzard_Calendar") or false
      end,
      func = function()
          if not ToggleCalendar then LoadUI("Blizzard_Calendar") end
          if ToggleCalendar then ToggleCalendar() end
      end },
    { label = "Options", icon = "INV_Misc_Gear_01",
      func = function()
          if SettingsPanel and SettingsPanel.Open then SettingsPanel:Open()
          elseif InterfaceOptionsFrame_Show then InterfaceOptionsFrame_Show() end
      end },
    { label = ADDONS or "AddOns", icon = "Trade_Engineering",
      available = function() return AddonList ~= nil end,
      func = function()
          if AddonList_Show then AddonList_Show()
          else ToggleFrame(AddonList) end
      end },
    { label = HELP_BUTTON or "Help", icon = "INV_Misc_QuestionMark",
      micro = { "HelpMicroButton" } },
    -- The game menu's micro button doesn't react to a click on this client
    { label = MAINMENU_BUTTON or "Game Menu", icon = "INV_Misc_Gear_02",
      func = function()
          if GameMenuFrame and ToggleFrame then ToggleFrame(GameMenuFrame)
          elseif ToggleGameMenu then ToggleGameMenu() end
      end },
}

-- Right-click list: run as secure macros, the same as typing the command
local SYSTEM_ENTRIES = {
    { label = "Reload UI", icon = "Spell_Holy_BorrowedTime", macro = "/reload" },
    { label = LOGOUT or "Log Out", icon = "Spell_Nature_Sleep", macro = "/logout" },
    { label = EXIT_GAME or "Exit Game", icon = "Ability_Rogue_Sprint", macro = "/quit" },
}

local function FindMicro(e)
    for _, name in ipairs(e.micro or {}) do
        local b = _G[name]
        if b and b.Click then return b end
    end
end

-------------------------------------------------------------------------------
--  Popup lists (left-click: panels, right-click: reload / log out / exit)
-------------------------------------------------------------------------------
local ROW_H, ROW_W, PAD = 22, 190, 6
local popups = {}

local function StyleRow(row, e)
    row:SetSize(ROW_W - PAD * 2, ROW_H)
    local icon = row:CreateTexture(nil, "ARTWORK")
    icon:SetSize(ROW_H - 4, ROW_H - 4)
    icon:SetPoint("LEFT", 2, 0)
    icon:SetTexture("Interface\\Icons\\" .. e.icon)
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    local text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    text:SetPoint("LEFT", icon, "RIGHT", 6, 0)
    text:SetText(e.label)
    local hl = row:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 1, 1, 0.08)
end

local function NewPopup(name, entries)
    local popup = CreateFrame("Frame", name, UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    popup:SetFrameStrata("FULLSCREEN_DIALOG")
    popup:SetClampedToScreen(true)
    popup:EnableMouse(true)
    popup:Hide()
    popup:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    popup:SetBackdropColor(0.05, 0.05, 0.05, 0.92)
    popup:SetBackdropBorderColor(0.35, 0.35, 0.35, 1)
    tinsert(UISpecialFrames, name) -- Escape closes it

    local built = false
    local function HidePopup()
        if not InCombatLockdown() then popup:Hide() end
    end

    -- Secure frames can only be made out of combat.
    function popup:Build()
        if built or InCombatLockdown() then return end
        built = true
        local n = 0
        for _, e in ipairs(entries) do
            local micro = FindMicro(e)
            local usable = micro or e.macro or (e.func and (not e.available or e.available()))
            if usable then
                n = n + 1
                local row
                if micro or e.macro then
                    row = CreateFrame("Button", name .. "Row" .. n, popup, "SecureActionButtonTemplate")
                    if micro then
                        -- Same as clicking the micro button yourself
                        row:SetAttribute("*type1", "click")
                        row:SetAttribute("*clickbutton1", micro)
                    else
                        -- Same as typing the slash command
                        row:SetAttribute("*type1", "macro")
                        row:SetAttribute("*macrotext1", e.macro)
                    end
                    row:SetAttribute("useOnKeyDown", false)
                    row:RegisterForClicks("AnyUp")
                    row:SetScript("PostClick", HidePopup)
                else
                    row = CreateFrame("Button", name .. "Row" .. n, popup)
                    row:RegisterForClicks("LeftButtonUp")
                    row:SetScript("OnClick", function()
                        HidePopup()
                        local ok, err = pcall(e.func)
                        if not ok then Print("couldn't open " .. e.label .. ": " .. tostring(err)) end
                    end)
                end
                StyleRow(row, e)
                row:SetPoint("TOPLEFT", PAD, -PAD - (n - 1) * ROW_H)
            end
        end
        popup:SetSize(ROW_W, math.max(n, 1) * ROW_H + PAD * 2)
    end

    -- Close once the mouse has been away from the list (and its button) a moment
    local away = 0
    popup:SetScript("OnUpdate", function(self, dt)
        if self:IsMouseOver() or (self.anchor and self.anchor:IsMouseOver()) then
            away = 0
        else
            away = away + dt
            if away > 1.5 then HidePopup() end
        end
    end)
    popup:SetScript("OnShow", function() away = 0 end)

    function popup:Toggle(anchor)
        if InCombatLockdown() then
            Print("the menu can't be opened in combat.")
            return
        end
        if self:IsShown() then self:Hide() return end
        for _, other in ipairs(popups) do
            if other ~= self then other:Hide() end
        end
        self:Build()
        self.anchor = anchor
        self:ClearAllPoints()
        local _, y = anchor:GetCenter()
        if y and y < UIParent:GetHeight() / 2 then
            self:SetPoint("BOTTOM", anchor, "TOP", 0, 4)
        else
            self:SetPoint("TOP", anchor, "BOTTOM", 0, -4)
        end
        self:Show()
    end

    popups[#popups + 1] = popup
    return popup
end

local panelPopup = NewPopup("PanelMenuPopup", ENTRIES)
local systemPopup = NewPopup("PanelMenuSystemPopup", SYSTEM_ENTRIES)

-------------------------------------------------------------------------------
--  LibDataBroker plugin (Titan Panel picks this up)
-------------------------------------------------------------------------------
local LDB = LibStub("LibDataBroker-1.1")
LDB:NewDataObject("PanelMenu", {
    type = "data source",
    label = "Menu",
    text = "Menu",
    icon = "Interface\\Icons\\INV_Misc_Gear_01",
    OnClick = function(self, button)
        GameTooltip:Hide()
        if button == "LeftButton" then
            panelPopup:Toggle(self)
        elseif button == "RightButton" then
            systemPopup:Toggle(self)
        end
    end,
    OnTooltipShow = function(tt)
        if panelPopup:IsShown() or systemPopup:IsShown() then return end
        tt:AddLine("PanelMenu")
        tt:AddLine("|cffaaaaaaLeft-click: open a game panel|r")
        tt:AddLine("|cffaaaaaaRight-click: reload, log out or exit|r")
    end,
})

-------------------------------------------------------------------------------
--  Events
-------------------------------------------------------------------------------
local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")
ev:RegisterEvent("PLAYER_REGEN_DISABLED")
ev:RegisterEvent("PLAYER_REGEN_ENABLED")
ev:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_REGEN_DISABLED" then
        for _, p in ipairs(popups) do p:Hide() end -- still allowed as combat starts
    else
        -- Micro buttons exist by login; build the lists while out of combat
        C_Timer.After(1, function()
            for _, p in ipairs(popups) do p:Build() end
        end)
    end
end)
