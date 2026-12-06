local OM = OpulentMoon

local function AddPanelMoonEmblem(parentFrame)
    if not parentFrame or parentFrame.moonEmblem then return end
    local M = OM.MOON
    local holder = CreateFrame("Frame", nil, parentFrame)
    holder:SetSize(38, 38)
    holder:SetFrameLevel(parentFrame:GetFrameLevel() + 4)
    holder:SetPoint("TOPLEFT", parentFrame, "TOPLEFT", -10, 10)

    local glow = holder:CreateTexture(nil, "BACKGROUND")
    glow:SetTexture("Interface\\Cooldown\\star4")
    glow:SetBlendMode("ADD")
    glow:SetAllPoints(holder)
    glow:SetVertexColor(M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3], 0.45)

    local moonGlyph = holder:CreateFontString(nil, "OVERLAY")
    pcall(moonGlyph.SetFont, moonGlyph, OM.HEADER_FONT, 14, "OUTLINE")
    moonGlyph:SetPoint("CENTER", holder, "CENTER", 0, 0)
    moonGlyph:SetText("|cFF8EE6FF☾|r")

    local starSparkle = holder:CreateTexture(nil, "OVERLAY")
    starSparkle:SetTexture("Interface\\Cooldown\\star4")
    starSparkle:SetBlendMode("ADD")
    starSparkle:SetSize(16, 16)
    starSparkle:SetPoint("TOPRIGHT", holder, "TOPRIGHT", 2, -2)
    starSparkle:SetVertexColor(M.PLATINUM[1], M.PLATINUM[2], M.PLATINUM[3], 0.9)

    local t = 0
    holder:SetScript("OnUpdate", function(_, elapsed)
        t = t + elapsed
        starSparkle:SetAlpha(0.3 + 0.7 * (0.5 + 0.5 * math.sin(t * 2.8)))
    end)

    parentFrame.moonEmblem = holder
end

local function StyleAllUnitFrames()
    local M = OM.MOON
    if PlayerFrame and not PlayerFrame.moonStyled then
        PlayerFrame.moonStyled = true
        local pContainer = PlayerFrame.PlayerFrameContainer
        if pContainer then
            if pContainer.FrameTexture then OM.DesaturateAndTint(pContainer.FrameTexture, M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3]) end
            if pContainer.AlternatePowerFrameTexture then OM.DesaturateAndTint(pContainer.AlternatePowerFrameTexture, M.SILVER[1], M.SILVER[2], M.SILVER[3]) end
            if pContainer.PlayerPortrait then
                if pContainer.PlayerPortrait.SetDesaturated then pContainer.PlayerPortrait:SetDesaturated(false) end
                pContainer.PlayerPortrait:SetVertexColor(1, 1, 1, 1)
                PlayerFrame.moonHalo = OM.AddStarHalo(PlayerFrame, pContainer.PlayerPortrait, 88, 0.65, M.CELESTIAL)
            end
        elseif PlayerPortrait then
            if PlayerPortrait.SetDesaturated then PlayerPortrait:SetDesaturated(false) end
            PlayerPortrait:SetVertexColor(1, 1, 1, 1)
            PlayerFrame.moonHalo = OM.AddStarHalo(PlayerFrame, PlayerPortrait, 88, 0.65, M.CELESTIAL)
        end
        if PlayerName then OM.StyleLunarHeader(PlayerName, 12, false) end

        PlayerFrame.UpdateMoonColors = function()
            local theme = OM.GetMoonUnitColors("player")
            local pContent = PlayerFrame.PlayerFrameContent and PlayerFrame.PlayerFrameContent.PlayerFrameContentMain
            local hb = (pContent and pContent.HealthBarsContainer and pContent.HealthBarsContainer.HealthBar) or PlayerFrameHealthBar
            if hb and hb.SetStatusBarColor then hb:SetStatusBarColor(theme.bar[1], theme.bar[2], theme.bar[3]) end
            if PlayerFrame.moonHalo then
                PlayerFrame.moonHalo.baseColor = theme.glow
                PlayerFrame.moonHalo:SetVertexColor(theme.glow[1], theme.glow[2], theme.glow[3], math.min(1.0, 0.65 * ((OpulentMoonDB and OpulentMoonDB.glowIntensity) or 1.0)))
            end
        end
    end

    for _, u in ipairs({
        { frame = TargetFrame, unit = "target", legacyPortrait = TargetFramePortrait, legacyHB = TargetFrameHealthBar, legacyName = TargetFrameTextureFrameName },
        { frame = FocusFrame,  unit = "focus",  legacyPortrait = FocusFramePortrait,  legacyHB = FocusFrameHealthBar,  legacyName = FocusFrameTextureFrameName },
    }) do
        local tf = u.frame
        if tf and not tf.moonStyled then
            tf.moonStyled = true
            local tContainer = tf.TargetFrameContainer
            local tContent = tf.TargetFrameContent and tf.TargetFrameContent.TargetFrameContentMain
            if tContainer then
                if tContainer.FrameTexture then OM.DesaturateAndTint(tContainer.FrameTexture, M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3]) end
                if tContainer.Portrait then
                    if tContainer.Portrait.SetDesaturated then tContainer.Portrait:SetDesaturated(false) end
                    tContainer.Portrait:SetVertexColor(1, 1, 1, 1)
                    tf.moonHalo = OM.AddStarHalo(tf, tContainer.Portrait, 88, 0.65, M.CELESTIAL)
                end
            elseif u.legacyPortrait then
                if u.legacyPortrait.SetDesaturated then u.legacyPortrait:SetDesaturated(false) end
                u.legacyPortrait:SetVertexColor(1, 1, 1, 1)
                tf.moonHalo = OM.AddStarHalo(tf, u.legacyPortrait, 88, 0.65, M.CELESTIAL)
            end
            if tContent and tContent.Name then OM.StyleLunarHeader(tContent.Name, 12, false)
            elseif u.legacyName then OM.StyleLunarHeader(u.legacyName, 12, false) end

            tf.UpdateMoonColors = function()
                if not UnitExists(u.unit) then return end
                local theme = OM.GetMoonUnitColors(u.unit)
                local hb = (tContent and tContent.HealthBarsContainer and tContent.HealthBarsContainer.HealthBar) or u.legacyHB
                if hb and hb.SetStatusBarColor then hb:SetStatusBarColor(theme.bar[1], theme.bar[2], theme.bar[3]) end
                if tf.moonHalo then
                    tf.moonHalo.baseColor = theme.glow
                    tf.moonHalo:SetVertexColor(theme.glow[1], theme.glow[2], theme.glow[3], math.min(1.0, 0.65 * ((OpulentMoonDB and OpulentMoonDB.glowIntensity) or 1.0)))
                end
            end
        end
    end
end

local function StyleActionBarsAndMinimap()
    local M = OM.MOON
    local function skinBtn(btn, haloSize, haloAlpha)
        if not btn or btn.moonStyled then return end
        btn.moonStyled = true
        local name = btn:GetName()
        local normalTex = (name and _G[name .. "NormalTexture"]) or btn:GetNormalTexture()
        if normalTex then OM.DesaturateAndTint(normalTex, M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3], 1.0) end
        if btn.SlotBackground then OM.DesaturateAndTint(btn.SlotBackground, 0.05, 0.22, 0.48, 0.92) end
        if btn.SlotArt then OM.DesaturateAndTint(btn.SlotArt, M.SILVER[1], M.SILVER[2], M.SILVER[3], 1.0) end
        local rim = btn:CreateTexture(nil, "OVERLAY")
        rim:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
        rim:SetBlendMode("ADD")
        rim:SetSize(64, 64)
        rim:SetPoint("CENTER", btn, "CENTER", 0, 0)
        rim:SetVertexColor(M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3], 0.60)
        local hotkey = btn.HotKey or (name and _G[name .. "HotKey"])
        if hotkey then hotkey:SetTextColor(M.PLATINUM[1], M.PLATINUM[2], M.PLATINUM[3]) end
        OM.AddStarHalo(btn, btn, haloSize or 58, haloAlpha or 0.38, M.CELESTIAL)
    end

    if OM.CheckAddOnLoaded("Bartender4") then
        for i = 1, 120 do skinBtn(_G["BT4Button" .. i], 58, 0.38) end
        for i = 1, 10 do
            skinBtn(_G["BT4PetButton" .. i], 48, 0.32)
            skinBtn(_G["BT4StanceButton" .. i], 48, 0.32)
        end
    end
    for _, prefix in ipairs({ "ActionButton", "MultiBarBottomLeftButton", "MultiBarBottomRightButton", "MultiBarRightButton", "MultiBarLeftButton", "MultiBar5Button", "MultiBar6Button", "MultiBar7Button", "PetActionButton", "StanceButton" }) do
        for i = 1, 12 do skinBtn(_G[prefix .. i], 58, 0.35) end
    end

    if MainActionBar and MainActionBar.EndCaps then
        MainActionBar.EndCaps:Hide()
    end
    local leftAnchor  = _G["BT4Button1"]  or _G["ActionButton1"]
    local rightAnchor = _G["BT4Button12"] or _G["ActionButton12"]
    OM.BuildCrescentEndCap(leftAnchor, false)
    OM.BuildCrescentEndCap(rightAnchor, true)

    if Minimap and not Minimap.moonStyled then
        Minimap.moonStyled = true
        if MinimapCompassTexture then OM.DesaturateAndTint(MinimapCompassTexture, M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3]) end
        if MinimapCluster and MinimapCluster.BorderTop then OM.TintAllTexturesRecursive(MinimapCluster.BorderTop, 0.55, 0.88, 1.0, 1) end
        if MinimapZoneText then OM.StyleLunarHeader(MinimapZoneText, 12, false) end

        local halo = OM.AddStarHalo(Minimap, Minimap, 225, 0.42, M.CELESTIAL, true)
        local t = 0
        Minimap:HookScript("OnUpdate", function(_, elapsed)
            if OpulentMoonDB and not OpulentMoonDB.glowEnabled then halo:Hide(); return end
            halo:Show()
            local mult = (OpulentMoonDB and OpulentMoonDB.glowIntensity) or 1.0
            if OpulentMoonDB and not OpulentMoonDB.minimapPulse then halo:SetAlpha(math.min(1.0, 0.38 * mult)); return end
            t = t + elapsed
            halo:SetAlpha(math.min(1.0, (0.26 + 0.14 * math.sin(t * 1.6)) * mult))
        end)
    end
end

local function StyleObjectiveTracker()
    local M = OM.MOON
    local tracker = ObjectiveTrackerFrame

    local function skinBlock(block)
        if type(block) ~= "table" or not block.IsShown then return end
        if block.HeaderText then
            OM.StyleLunarHeader(block.HeaderText, 12, false)
        end
        if block.ItemButton and not block.ItemButton.moonStyled then
            block.ItemButton.moonStyled = true
            OM.AddStarHalo(block.ItemButton, block.ItemButton, 42, 0.38, M.CELESTIAL)
        end
        if block.lines then
            for _, line in pairs(block.lines) do
                if line.Text then
                    OM.StyleLunarText(line.Text, nil, M.SILVER, "")
                end
                if line.Dash then
                    OM.StyleLunarText(line.Dash, nil, M.CELESTIAL, "")
                end
            end
        end
        if block.TimerBar and block.TimerBar.Label then
            OM.StyleLunarText(block.TimerBar.Label, nil, M.PLATINUM, "OUTLINE")
        end
        if block.ProgressBar and block.ProgressBar.Bar and block.ProgressBar.Bar.Label then
            OM.StyleLunarText(block.ProgressBar.Bar.Label, nil, M.PLATINUM, "OUTLINE")
        end
    end

    local function skinModule(mod)
        if not mod then return end
        if mod.Header then
            if mod.Header.Background then
                mod.Header.Background:Hide()
            end
            for _, region in ipairs({ mod.Header:GetRegions() }) do
                if region:IsObjectType("Texture") then
                    region:Hide()
                end
            end
            if mod.Header.Text then
                OM.StyleLunarHeader(mod.Header.Text, 13, false)
                mod.Header.Text:SetTextColor(M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3])
            end
        end

        if mod.usedBlocks then
            for _, entry in pairs(mod.usedBlocks) do
                if type(entry) == "table" and entry.IsShown then
                    skinBlock(entry)
                elseif type(entry) == "table" then
                    for _, subBlock in pairs(entry) do
                        skinBlock(subBlock)
                    end
                end
            end
        end

        if not mod.moonHooked and mod.Update then
            mod.moonHooked = true
            hooksecurefunc(mod, "Update", function() skinModule(mod) end)
        end
    end

    if tracker then
        if tracker.moonBg then
            tracker.moonBg:Hide()
        end
        if tracker.NineSlice then
            OM.TintAllTexturesRecursive(tracker.NineSlice, M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3], 1)
        end

        if tracker.Header then
            OM.TintAllTexturesRecursive(tracker.Header, M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3], 1)
            if tracker.Header.Text then
                OM.StyleLunarHeader(tracker.Header.Text, 14, false)
            end
            if tracker.Header.MinimizeButton then
                OM.TintAllTexturesRecursive(tracker.Header.MinimizeButton, M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3], 1)
                if not tracker.Header.MinimizeButton.moonStyled then
                    tracker.Header.MinimizeButton.moonStyled = true
                    OM.AddStarHalo(tracker.Header.MinimizeButton, tracker.Header.MinimizeButton, 36, 0.38, M.CELESTIAL)
                end
            end
        end

        local seenModules = {}
        local modules = {
            QuestObjectiveTracker,
            CampaignQuestObjectiveTracker,
            WorldQuestObjectiveTracker,
            BonusObjectiveTracker,
            AchievementObjectiveTracker,
            ProfessionsRecipeTracker,
            MonthlyActivitiesObjectiveTracker,
            ScenarioObjectiveTracker,
            AdventureObjectiveTracker,
            UIWidgetObjectiveTracker,
        }
        for _, mod in ipairs(modules) do
            if mod and not seenModules[mod] then
                seenModules[mod] = true
                skinModule(mod)
            end
        end
        if type(tracker.modules) == "table" then
            for _, mod in ipairs(tracker.modules) do
                if mod and not seenModules[mod] then
                    seenModules[mod] = true
                    skinModule(mod)
                end
            end
        end

        if not tracker.moonHooked and tracker.Update then
            tracker.moonHooked = true
            hooksecurefunc(tracker, "Update", StyleObjectiveTracker)
        end
    end

    if WatchFrame then
        if WatchFrameTitle then
            OM.StyleLunarHeader(WatchFrameTitle, 13, false)
        end
        if WatchFrameLines then
            for _, region in ipairs({ WatchFrameLines:GetRegions() }) do
                if region:IsObjectType("FontString") then
                    OM.StyleLunarText(region, nil, nil, "")
                end
            end
            for _, child in ipairs({ WatchFrameLines:GetChildren() }) do
                for _, region in ipairs({ child:GetRegions() }) do
                    if region:IsObjectType("FontString") then
                        OM.StyleLunarText(region, nil, nil, "")
                    end
                end
            end
        end
        if not WatchFrame.moonHooked and WatchFrame_Update then
            WatchFrame.moonHooked = true
            hooksecurefunc("WatchFrame_Update", StyleObjectiveTracker)
        end
    end

    if QuestWatchFrame then
        for i = 1, 30 do
            local line = _G["QuestWatchLine" .. i]
            if line then
                OM.StyleLunarText(line, nil, nil, "")
            end
        end
        if not QuestWatchFrame.moonHooked and QuestWatch_Update then
            QuestWatchFrame.moonHooked = true
            hooksecurefunc("QuestWatch_Update", StyleObjectiveTracker)
        end
    end
end

local function AddWIMCornerCrescent(parentFrame, isRightSide)
    local M = OM.MOON
    local holder = CreateFrame("Frame", nil, parentFrame)
    holder:SetSize(44, 44)
    holder:SetFrameLevel(parentFrame:GetFrameLevel() + 5)
    if isRightSide then
        holder:SetPoint("TOPRIGHT", parentFrame, "TOPRIGHT", 14, 14)
    else
        holder:SetPoint("TOPLEFT", parentFrame, "TOPLEFT", -14, 14)
    end

    OM.AddStarHalo(holder, holder, 52, 0.45, M.CELESTIAL)
    OM.AddStarHalo(holder, holder, 36, 0.40, M.AURORA_MINT)

    local arcPoints = isRightSide and {
        { x = -5, y = 12,  size = 15, alpha = 0.85 },
        { x = 0,  y = 7,   size = 20, alpha = 0.95 },
        { x = 3,  y = 0,   size = 24, alpha = 1.00 },
        { x = 0,  y = -7,  size = 20, alpha = 0.95 },
        { x = -5, y = -12, size = 15, alpha = 0.85 },
    } or {
        { x = 5,  y = 12,  size = 15, alpha = 0.85 },
        { x = 0,  y = 7,   size = 20, alpha = 0.95 },
        { x = -3, y = 0,   size = 24, alpha = 1.00 },
        { x = 0,  y = -7,  size = 20, alpha = 0.95 },
        { x = 5,  y = -12, size = 15, alpha = 0.85 },
    }

    for _, pt in ipairs(arcPoints) do
        local core = holder:CreateTexture(nil, "ARTWORK")
        core:SetTexture("Interface\\Cooldown\\star4")
        core:SetBlendMode("ADD")
        core:SetSize(pt.size, pt.size)
        core:SetPoint("CENTER", holder, "CENTER", pt.x, pt.y)
        core:SetVertexColor(M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3], pt.alpha)
    end

    local sp1 = holder:CreateTexture(nil, "OVERLAY")
    sp1:SetTexture("Interface\\Cooldown\\star4")
    sp1:SetBlendMode("ADD")
    sp1:SetSize(14, 14)
    sp1:SetPoint("CENTER", holder, "CENTER", isRightSide and -8 or 8, 14)
    sp1:SetVertexColor(M.PLATINUM[1], M.PLATINUM[2], M.PLATINUM[3], 0.9)

    local sp2 = holder:CreateTexture(nil, "OVERLAY")
    sp2:SetTexture("Interface\\Cooldown\\star4")
    sp2:SetBlendMode("ADD")
    sp2:SetSize(12, 12)
    sp2:SetPoint("CENTER", holder, "CENTER", isRightSide and 7 or -7, -11)
    sp2:SetVertexColor(M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3], 0.9)

    local t = isRightSide and 1.2 or 0.0
    holder:SetScript("OnUpdate", function(_, elapsed)
        t = t + elapsed
        local w1 = 0.5 + 0.5 * math.sin(t * 3.0)
        local w2 = 0.5 + 0.5 * math.sin(t * 2.4 + 2.1)
        sp1:SetAlpha(0.25 + 0.75 * w1)
        sp2:SetAlpha(0.25 + 0.75 * w2)
    end)

    return holder
end

local function ApplyWIMWindowSkin(win)
    if not win or type(win) ~= "table" or not win.CreateTexture then return end
    local M = OM.MOON
    local wname = win:GetName()

    if win.widgets then
        local w = win.widgets
        if w.Backdrop then
            OM.TintAllTexturesRecursive(w.Backdrop, 0.10, 0.34, 0.68, 1)
        end
        if w.from then
            OM.StyleLunarHeader(w.from, 13, false)
        end
        if w.char_info then
            OM.StyleLunarText(w.char_info, nil, M.SILVER, "")
        end
        if w.msg_box then
            if not w.msg_box.moonBg then
                local mbg = CreateFrame("Frame", nil, w.msg_box, BackdropTemplateMixin and "BackdropTemplate" or nil)
                mbg:SetFrameLevel(math.max(0, w.msg_box:GetFrameLevel() - 1))
                mbg:SetPoint("TOPLEFT", w.msg_box, "TOPLEFT", -4, 4)
                mbg:SetPoint("BOTTOMRIGHT", w.msg_box, "BOTTOMRIGHT", 4, -4)
                OM.ApplyMoonBackdrop(mbg, 0.94, 12)
                w.msg_box.moonBg = mbg
            end
            OM.StyleLunarText(w.msg_box, nil, M.PLATINUM, "")
        end
        for _, btnKey in ipairs({ "close", "min", "scroll_up", "scroll_down" }) do
            if w[btnKey] then
                OM.TintAllTexturesRecursive(w[btnKey], M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3], 1)
            end
        end
    elseif wname then
        local fromFS = _G[wname .. "From"]
        if fromFS then OM.StyleLunarHeader(fromFS, 13, false) end
        local infoFS = _G[wname .. "CharInfo"]
        if infoFS then OM.StyleLunarText(infoFS, nil, M.SILVER, "") end
    end

    if not win.moonOverlay then
        local ov = CreateFrame("Frame", nil, win, BackdropTemplateMixin and "BackdropTemplate" or nil)
        ov:SetFrameLevel(math.max(0, win:GetFrameLevel() - 1))
        ov:SetPoint("TOPLEFT", win, "TOPLEFT", -2, 2)
        ov:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", 2, -2)
        OM.ApplyMoonBackdrop(ov, 0.95, 16)

        local stars = ov:CreateTexture(nil, "BORDER")
        stars:SetTexture("Interface\\Cooldown\\star4")
        stars:SetBlendMode("ADD")
        stars:SetAllPoints(ov)
        stars:SetVertexColor(0.36, 0.84, 1.0, 0.18)

        AddWIMCornerCrescent(ov, false)
        AddWIMCornerCrescent(ov, true)

        win.moonOverlay = ov
    end

    if not win.moonHooked then
        win.moonHooked = true
        win:HookScript("OnShow", function(self) ApplyWIMWindowSkin(self) end)
    end
end

local function StyleWIMAll()
    if not OM.CheckAddOnLoaded("WIM") and not _G["WIM"] then return end

    for i = 1, 30 do
        local wf = _G["WIM3_msgFrame" .. i]
        if wf then ApplyWIMWindowSkin(wf) end
    end

    for _, extraName in ipairs({ "WIM_ShortcutBar", "WIM3_HistoryFrame", "WIM_Options" }) do
        if _G[extraName] then ApplyWIMWindowSkin(_G[extraName]) end
    end

    if WIM and type(WIM.CreateWhisperFrame) == "function" and not WIM.moonCreateHooked then
        WIM.moonCreateHooked = true
        hooksecurefunc(WIM, "CreateWhisperFrame", function()
            for i = 1, 30 do
                local wf = _G["WIM3_msgFrame" .. i]
                if wf then ApplyWIMWindowSkin(wf) end
            end
        end)
    end
end

local function ApplyQuestieMoonFrame(qf, bgAlpha)
    if not qf or type(qf) ~= "table" then return end
    local M = OM.MOON

    local actualFrame = (qf.AceGUIWidgetVersion and qf.frame) or qf
    if not actualFrame or type(actualFrame) ~= "table" or not actualFrame.CreateTexture then return end

    if actualFrame.NineSlice then OM.TintAllTexturesRecursive(actualFrame.NineSlice, M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3], 1) end
    if actualFrame.Border then OM.TintAllTexturesRecursive(actualFrame.Border, M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3], 1) end
    if actualFrame.Bg then OM.DesaturateAndTint(actualFrame.Bg, M.MIDNIGHT[1], M.MIDNIGHT[2], M.MIDNIGHT[3], bgAlpha or 0.94) end

    if qf.titlebg then
        OM.DesaturateAndTint(qf.titlebg, 0.08, 0.30, 0.62, 1)
    end
    if qf.titletext then
        OM.StyleLunarHeader(qf.titletext, 14, false)
    end

    if not actualFrame.moonOverlay then
        local ov = CreateFrame("Frame", nil, actualFrame, BackdropTemplateMixin and "BackdropTemplate" or nil)
        ov:SetFrameLevel(math.max(0, actualFrame:GetFrameLevel() - 1))
        ov:SetPoint("TOPLEFT", actualFrame, "TOPLEFT", -3, 3)
        ov:SetPoint("BOTTOMRIGHT", actualFrame, "BOTTOMRIGHT", 3, -3)
        OM.ApplyMoonBackdrop(ov, bgAlpha or 0.92, 14)

        local stars = ov:CreateTexture(nil, "BORDER")
        stars:SetTexture("Interface\\Cooldown\\star4")
        stars:SetBlendMode("ADD")
        stars:SetAllPoints(ov)
        stars:SetVertexColor(0.36, 0.84, 1.0, 0.16)
        actualFrame.moonOverlay = ov
    end

    AddPanelMoonEmblem(actualFrame)

    for _, region in ipairs({ actualFrame:GetRegions() }) do
        if region:IsObjectType("FontString") then
            local text = region:GetText() or ""
            if string.find(text, "Questie") or string.find(text, "Journey") or string.find(text, "Active Quests") then
                OM.StyleLunarHeader(region, 13, false)
            end
        end
    end

    if actualFrame.HookScript and not actualFrame.moonShowHooked then
        actualFrame.moonShowHooked = true
        actualFrame:HookScript("OnShow", function() ApplyQuestieMoonFrame(qf, bgAlpha) end)
    end
end

local function StyleQuestieAll()
    if not OM.CheckAddOnLoaded("Questie") and not _G["Questie"] then return end
    local M = OM.MOON

    local questieFrames = {
        { name = "Questie_BaseFrame",    alpha = 0.78 },
        { name = "QuestieJourneyFrame",  alpha = 0.95 },
        { name = "QuestieConfigFrame",   alpha = 0.95 },
        { name = "QuestieDBSearchFrame", alpha = 0.95 },
    }
    for _, entry in ipairs(questieFrames) do
        local frm = _G[entry.name]
        if frm then
            ApplyQuestieMoonFrame(frm, entry.alpha)
        end
    end

    local function styleQuestieHeader()
        if not Questie_HeaderFrame then return end
        for _, region in ipairs({ Questie_HeaderFrame:GetRegions() }) do
            if region:IsObjectType("FontString") then
                local _, curSize = region:GetFont()
                OM.StyleLunarHeader(region, curSize or 13, false)
            elseif region:IsObjectType("Texture") then
                OM.DesaturateAndTint(region, M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3], 1)
            end
        end
    end
    styleQuestieHeader()

    local function styleQuestieLine(line)
        if not line or not line.label then return end
        local label = line.label
        local _, curSize, curFlags = label:GetFont()
        if line.mode == "zone" or line.mode == "quest" or line.mode == "achieve" then
            OM.StyleLunarHeader(label, curSize or 12, false)
        else
            local txt = (label.GetText and label:GetText()) or ""
            if string.find(txt, "^|c%x+%[") or string.find(txt, "^%[") then
                OM.StyleLunarHeader(label, curSize or 12, false)
            else
                OM.StyleLunarText(label, curSize or 11, nil, curFlags or "")
            end
        end
    end

    local function hookQuestieLine(line)
        if not line then return end
        if not line.moonSetModeHooked and line.SetMode then
            line.moonSetModeHooked = true
            hooksecurefunc(line, "SetMode", styleQuestieLine)
        end
        styleQuestieLine(line)
    end

    local LinePool
    if QuestieLoader then
        local okPool, modPool = pcall(QuestieLoader.ImportModule, QuestieLoader, "TrackerLinePool")
        if okPool then LinePool = modPool end
    end

    for i = 1, 250 do
        local line = _G["linePool" .. i] or (LinePool and LinePool.GetLine and LinePool.GetLine(i))
        if line then
            hookQuestieLine(line)
        end
    end

    if QuestieLoader and not QuestieLoader.moonHooked then
        QuestieLoader.moonHooked = true

        local okHdr, HeaderFrame = pcall(QuestieLoader.ImportModule, QuestieLoader, "TrackerHeaderFrame")
        if okHdr and HeaderFrame and HeaderFrame.Update then
            hooksecurefunc(HeaderFrame, "Update", styleQuestieHeader)
        end

        local okLine, TrackerLine = pcall(QuestieLoader.ImportModule, QuestieLoader, "TrackerLine")
        if okLine and TrackerLine and TrackerLine.New then
            hooksecurefunc(TrackerLine, "New", function(index)
                hookQuestieLine(_G["linePool" .. tostring(index)])
            end)
        end

        local okTrk, Tracker = pcall(QuestieLoader.ImportModule, QuestieLoader, "QuestieTracker")
        if okTrk and Tracker then
            if Tracker.Update then
                hooksecurefunc(Tracker, "Update", StyleQuestieAll)
            end
            if Tracker.UpdateFormatting then
                hooksecurefunc(Tracker, "UpdateFormatting", StyleQuestieAll)
            end
        end
    end
end

local function ApplyLevelCompassMoonSkin(lcFrame)
    if not lcFrame or type(lcFrame) ~= "table" or not lcFrame.CreateTexture then return end
    local M = OM.MOON
    local activeFont = OM.GetActiveFont()

    if lcFrame.NineSlice then OM.TintAllTexturesRecursive(lcFrame.NineSlice, M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3], 1) end
    if lcFrame.Border then OM.TintAllTexturesRecursive(lcFrame.Border, M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3], 1) end
    if lcFrame.Bg then OM.DesaturateAndTint(lcFrame.Bg, M.MIDNIGHT[1], M.MIDNIGHT[2], M.MIDNIGHT[3], 0.95) end

    if lcFrame.GetBackdrop and lcFrame:GetBackdrop() and lcFrame.SetBackdropColor then
        lcFrame:SetBackdropColor(M.MIDNIGHT[1], M.MIDNIGHT[2], M.MIDNIGHT[3], 0.95)
        lcFrame:SetBackdropBorderColor(M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3], 1.0)
    end

    if not lcFrame.moonOverlay then
        local ov = CreateFrame("Frame", nil, lcFrame, BackdropTemplateMixin and "BackdropTemplate" or nil)
        ov:SetFrameLevel(math.max(0, lcFrame:GetFrameLevel() - 1))
        ov:SetPoint("TOPLEFT", lcFrame, "TOPLEFT", -4, 4)
        ov:SetPoint("BOTTOMRIGHT", lcFrame, "BOTTOMRIGHT", 4, -4)
        OM.ApplyMoonBackdrop(ov, 0.95, 14)

        local stars = ov:CreateTexture(nil, "BORDER")
        stars:SetTexture("Interface\\Cooldown\\star4")
        stars:SetBlendMode("ADD")
        stars:SetAllPoints(ov)
        stars:SetVertexColor(0.36, 0.84, 1.0, 0.18)
        lcFrame.moonOverlay = ov
    end

    AddPanelMoonEmblem(lcFrame)

    local function cleanSilverText(raw)
        if not raw or raw == "" then return raw end
        local stripped = string.gsub(raw, "|c%x%x%x%x%x%x%x%x", "")
        stripped = string.gsub(stripped, "|r", "")
        return stripped
    end

    local function styleRegionOrChild(frame, depth)
        if not frame or (depth and depth > 8) then return end
        depth = (depth or 0) + 1

        if frame ~= lcFrame and frame ~= lcFrame.moonOverlay then
            if frame.GetBackdrop and frame:GetBackdrop() and frame.SetBackdropColor then
                frame:SetBackdropColor(0.03, 0.14, 0.34, 0.94)
                frame:SetBackdropBorderColor(M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3], 0.95)
            end
            if frame.SetStatusBarColor then
                frame:SetStatusBarColor(M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3])
            end
        end

        for _, region in ipairs({ frame:GetRegions() }) do
            if region:IsObjectType("FontString") then
                local rawTxt = region:GetText() or ""
                local cleanTxt = cleanSilverText(rawTxt)
                local _, curSize = region:GetFont()
                local targetSize = math.max(11, curSize or 11)

                if not OpulentMoonDB or OpulentMoonDB.lunarFonts then
                    pcall(region.SetFont, region, activeFont, targetSize, "")
                end

                if cleanTxt ~= rawTxt and not region.moonSettingText then
                    region.moonSettingText = true
                    region:SetText(cleanTxt)
                    region.moonSettingText = nil
                end

                if string.find(cleanTxt, "LEVEL COMPASS") or string.find(cleanTxt, "^LEVEL %d+") or string.find(cleanTxt, "Ready to hand in") or string.find(cleanTxt, "In progress") or string.find(cleanTxt, "To pick up") or string.find(cleanTxt, "Worth dropping") or string.find(cleanTxt, "^Next:") then
                    region:SetTextColor(M.PLATINUM[1], M.PLATINUM[2], M.PLATINUM[3])
                else
                    region:SetTextColor(M.SILVER[1], M.SILVER[2], M.SILVER[3])
                end
            elseif region:IsObjectType("Texture") then
                local layer = region:GetDrawLayer()
                local w, h = region:GetSize()
                if layer == "BACKGROUND" or (w and h and w > 120 and h > 40) then
                    OM.DesaturateAndTint(region, M.MIDNIGHT[1], M.MIDNIGHT[2], M.MIDNIGHT[3], 0.95)
                elseif layer == "BORDER" then
                    OM.DesaturateAndTint(region, M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3], 1.0)
                end
            end
        end

        if frame.GetScrollChild then
            local sc = frame:GetScrollChild()
            if sc then styleRegionOrChild(sc, depth) end
        end

        for _, child in ipairs({ frame:GetChildren() }) do
            if child ~= lcFrame.moonOverlay then
                styleRegionOrChild(child, depth)
            end
        end
    end

    styleRegionOrChild(lcFrame, 0)

    if lcFrame.HookScript and not lcFrame.moonShowHooked then
        lcFrame.moonShowHooked = true
        lcFrame:HookScript("OnShow", function(self) ApplyLevelCompassMoonSkin(self) end)
        local elapsedTick = 0
        lcFrame:HookScript("OnUpdate", function(self, elapsed)
            elapsedTick = elapsedTick + elapsed
            if elapsedTick < 0.75 then return end
            elapsedTick = 0
            ApplyLevelCompassMoonSkin(self)
        end)
    end
end

local function StyleLevelCompassAll()
    for _, fname in ipairs({
        "LevelCompassFrame", "LevelCompassMainFrame", "LevelCompassBar",
        "LevelCompassTracker", "LevelCompassOptions", "LevelCompassWindow"
    }) do
        if _G[fname] then ApplyLevelCompassMoonSkin(_G[fname]) end
    end

    for gName, gVal in pairs(_G) do
        if type(gName) == "string" and string.find(gName, "^LevelCompass") and type(gVal) == "table" and gVal.GetObjectType then
            local ok, objType = pcall(gVal.GetObjectType, gVal)
            if ok and (objType == "Frame" or objType == "Button") then
                ApplyLevelCompassMoonSkin(gVal)
            end
        end
    end
end

local function SkinModernFrame(frame, bgAlpha, borderOnly)
    if not frame or frame.moonStyled then return end
    frame.moonStyled = true
    local M = OM.MOON
    if frame.NineSlice then OM.TintAllTexturesRecursive(frame.NineSlice, M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3], 1) end
    if frame.Border then OM.TintAllTexturesRecursive(frame.Border, M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3], 1) end
    if not borderOnly then
        if frame.Bg then OM.DesaturateAndTint(frame.Bg, 0.04, 0.16, 0.38, bgAlpha or 0.94) end
        if frame.Background then OM.DesaturateAndTint(frame.Background, 0.04, 0.16, 0.38, bgAlpha or 0.94) end
        if frame.Inset and frame.Inset.Bg then OM.DesaturateAndTint(frame.Inset.Bg, 0.03, 0.12, 0.28, 0.93) end
        if frame.Inset and frame.Inset.NineSlice then OM.TintAllTexturesRecursive(frame.Inset.NineSlice, M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3], 1) end
        for _, region in ipairs({ frame:GetRegions() }) do
            if region:IsObjectType("Texture") then OM.DesaturateAndTint(region, 0.52, 0.84, 1.0) end
        end
        local bg = frame:CreateTexture(nil, "BACKGROUND", nil, -7)
        bg:SetTexture("Interface\\DialogFrame\\UI-DialogBox-Background-Dark")
        bg:SetPoint("TOPLEFT", frame, "TOPLEFT", 4, -4)
        bg:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -4, 4)
        bg:SetVertexColor(0.03, 0.14, 0.34, bgAlpha or 0.94)
        local stars = frame:CreateTexture(nil, "BACKGROUND", nil, -6)
        stars:SetTexture("Interface\\Cooldown\\star4")
        stars:SetBlendMode("ADD")
        stars:SetAllPoints(bg)
        stars:SetVertexColor(0.36, 0.84, 1.0, 0.18)
    end
    AddPanelMoonEmblem(frame)
    local fname = frame.GetName and frame:GetName()
    local legacyTitle = fname and _G[fname .. "TitleText"]
    if frame.TitleContainer and frame.TitleContainer.TitleText then OM.StyleLunarHeader(frame.TitleContainer.TitleText, 14, false)
    elseif frame.TitleText then OM.StyleLunarHeader(frame.TitleText, 14, false)
    elseif legacyTitle then OM.StyleLunarHeader(legacyTitle, 14, false) end
end

local function HookAndSkinPanel(frame, bgAlpha, borderOnly)
    if not frame then return end
    SkinModernFrame(frame, bgAlpha, borderOnly)
    if not frame.moonShowHooked then
        frame.moonShowHooked = true
        frame:HookScript("OnShow", function(self) SkinModernFrame(self, bgAlpha, borderOnly) end)
    end
end

local function SkinDungeonFinderDeep(dfFrame)
    if not dfFrame or type(dfFrame) ~= "table" or not dfFrame.CreateTexture then return end
    local M = OM.MOON
    HookAndSkinPanel(dfFrame, 0.95, false)

    local function skinSubTree(node, depth)
        if not node or (depth and depth > 5) then return end
        depth = (depth or 0) + 1
        if node.NineSlice then OM.TintAllTexturesRecursive(node.NineSlice, M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3], 1) end
        if node.Border then OM.TintAllTexturesRecursive(node.Border, M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3], 1) end
        if node.Bg then OM.DesaturateAndTint(node.Bg, 0.04, 0.16, 0.38, 0.94) end
        if node.Background then OM.DesaturateAndTint(node.Background, 0.04, 0.16, 0.38, 0.94) end

        for _, region in ipairs({ node:GetRegions() }) do
            if region:IsObjectType("FontString") then
                local _, sz = region:GetFont()
                OM.StyleLunarHeader(region, math.max(11, sz or 12), false)
            elseif region:IsObjectType("Texture") and region:GetDrawLayer() ~= "ARTWORK" then
                OM.DesaturateAndTint(region, M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3], 1.0)
            end
        end

        for _, child in ipairs({ node:GetChildren() }) do
            if child.GetFontString then
                local fs = child:GetFontString()
                if fs then OM.StyleLunarHeader(fs, 12, false) end
            end
            skinSubTree(child, depth)
        end
    end

    skinSubTree(dfFrame, 0)
    if not dfFrame.moonDeepHooked then
        dfFrame.moonDeepHooked = true
        dfFrame:HookScript("OnShow", function(self) skinSubTree(self, 0) end)
    end
end

local function StyleDungeonFinderAll()
    for _, fname in ipairs({
        "PVEFrame", "LFDParentFrame", "LFDQueueFrame", "LFDQueueFrameSpecific",
        "LFDQueueFrameRandom", "LFGParentFrame", "LFGListFrame", "GroupFinderFrame",
        "LFDRoleCheckPopup", "LFGReadyCheckPopup", "LFGInvitePopup"
    }) do
        if _G[fname] then SkinDungeonFinderDeep(_G[fname]) end
    end
    for i = 1, 5 do
        local tab = _G["PVEFrameTab" .. i] or _G["LFDParentFrameTab" .. i] or _G["LFGParentFrameTab" .. i]
        if tab then SkinDungeonFinderDeep(tab) end
    end
end

local function ApplyBagnonMoonSkin(bf)
    if not bf or type(bf) ~= "table" or not bf.CreateTexture then return end
    local M = OM.MOON

    if bf.NineSlice then OM.TintAllTexturesRecursive(bf.NineSlice, M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3], 1) end
    if bf.Bg then OM.DesaturateAndTint(bf.Bg, 0.03, 0.14, 0.34, 0.94) end

    if bf.skin and type(bf.skin) == "table" then
        local sk = bf.skin
        if sk.SetBorderColor then sk:SetBorderColor(M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3], 1.0) end
        if sk.borderColor then pcall(sk, "borderColor", M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3], 1.0) end
        if sk.SetCenterColor then sk:SetCenterColor(0.03, 0.14, 0.34, 0.94) end
        if sk.centerColor then pcall(sk, "centerColor", 0.03, 0.14, 0.34, 0.94) end
        if sk.Center and sk.Center.SetVertexColor then sk.Center:SetVertexColor(0.03, 0.14, 0.34, 0.94) end
        if sk.NineSlice then
            OM.TintAllTexturesRecursive(sk.NineSlice, M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3], 1)
            if sk.NineSlice.SetCenterColor then sk.NineSlice:SetCenterColor(0.03, 0.14, 0.34, 0.94) end
            if sk.NineSlice.Center and sk.NineSlice.Center.SetVertexColor then
                sk.NineSlice.Center:SetVertexColor(0.03, 0.14, 0.34, 0.94)
            end
        end
        if sk.Bg then OM.DesaturateAndTint(sk.Bg, 0.04, 0.16, 0.38, 0.94) end
        if sk.Background then OM.DesaturateAndTint(sk.Background, 0.04, 0.16, 0.38, 0.94) end
        if sk.CreateTexture and not sk.moonStars then
            local stars = sk:CreateTexture(nil, "ARTWORK", nil, -6)
            stars:SetTexture("Interface\\Cooldown\\star4")
            stars:SetBlendMode("ADD")
            stars:SetPoint("TOPLEFT", sk, "TOPLEFT", 4, -4)
            stars:SetPoint("BOTTOMRIGHT", sk, "BOTTOMRIGHT", -4, 4)
            stars:SetVertexColor(0.36, 0.84, 1.0, 0.18)
            sk.moonStars = stars
        end
    end

    if bf.Title then
        local titleFS = (bf.Title.GetFontString and bf.Title:GetFontString()) or bf.Title.Text
        if titleFS then OM.StyleLunarHeader(titleFS, 13, false) end
    end

    if not bf.moonOverlay then
        local ov = CreateFrame("Frame", nil, bf, BackdropTemplateMixin and "BackdropTemplate" or nil)
        ov:SetFrameLevel(math.max(0, bf:GetFrameLevel() - 1))
        ov:SetPoint("TOPLEFT", bf, "TOPLEFT", -4, 4)
        ov:SetPoint("BOTTOMRIGHT", bf, "BOTTOMRIGHT", 4, -4)
        OM.ApplyMoonBackdrop(ov, 0.94, 18)

        local stars = ov:CreateTexture(nil, "BORDER")
        stars:SetTexture("Interface\\Cooldown\\star4")
        stars:SetBlendMode("ADD")
        stars:SetAllPoints(ov)
        stars:SetVertexColor(0.36, 0.84, 1.0, 0.18)
        bf.moonOverlay = ov
    end

    AddPanelMoonEmblem(bf)

    if not bf.moonHooked then
        bf.moonHooked = true
        bf:HookScript("OnShow", function(self) ApplyBagnonMoonSkin(self) end)
        if type(bf.UpdateVisuals) == "function" then
            hooksecurefunc(bf, "UpdateVisuals", function(self) ApplyBagnonMoonSkin(self) end)
        end
    end
end

local function StyleBagnonAll()
    if not OM.CheckAddOnLoaded("Bagnon") and not _G["Bagnon"] then return end

    local bagnonNames = {
        "BagnonInventory1", "BagnonBank1", "BagnonGuild1", "BagnonVoid1",
        "BagnonInventoryFrame1", "BagnonBankFrame1", "BagnonGuildFrame1", "BagnonVoidFrame1",
        "BagnonFrameinventory", "BagnonFramebank", "BagnonFrameguildbank", "BagnonFramekeys", "BagnonFramevoid"
    }
    for _, fname in ipairs(bagnonNames) do
        if _G[fname] then ApplyBagnonMoonSkin(_G[fname]) end
    end

    if Bagnon and Bagnon.Frames then
        if type(Bagnon.Frames.Iterate) == "function" then
            for _, frame in Bagnon.Frames:Iterate() do
                if type(frame) == "table" and frame.CreateTexture then
                    ApplyBagnonMoonSkin(frame)
                end
            end
        elseif type(Bagnon.Frames.Get) == "function" then
            for _, id in ipairs({ "inventory", "bank", "guild", "guildbank", "keys", "vault" }) do
                local frm = Bagnon.Frames:Get(id)
                if type(frm) == "table" and frm.CreateTexture then
                    ApplyBagnonMoonSkin(frm)
                end
            end
        end
        if not Bagnon.Frames.moonHooksInstalled then
            Bagnon.Frames.moonHooksInstalled = true
            local function refreshAllBagnon()
                StyleBagnonAll()
                if C_Timer and C_Timer.After then C_Timer.After(0, StyleBagnonAll) end
            end
            for _, fnName in ipairs({ "New", "Show" }) do
                if type(Bagnon.Frames[fnName]) == "function" then
                    hooksecurefunc(Bagnon.Frames, fnName, refreshAllBagnon)
                end
            end
        end
    end

    if Bagnon and Bagnon.Frame and not Bagnon.Frame.moonClassHooked then
        Bagnon.Frame.moonClassHooked = true
        if type(Bagnon.Frame.UpdateVisuals) == "function" then
            hooksecurefunc(Bagnon.Frame, "UpdateVisuals", function(self) ApplyBagnonMoonSkin(self) end)
        end
        if type(Bagnon.Frame.OnShow) == "function" then
            hooksecurefunc(Bagnon.Frame, "OnShow", function(self) ApplyBagnonMoonSkin(self) end)
        end
        if type(Bagnon.Frame.New) == "function" then
            hooksecurefunc(Bagnon.Frame, "New", function()
                if C_Timer and C_Timer.After then C_Timer.After(0, StyleBagnonAll) else StyleBagnonAll() end
            end)
        end
    end

    for i = 1, 400 do
        local itemBtn = _G["BagnonItem" .. i] or _G["BagnonContainerItem" .. i]
        if not itemBtn then break end
        if not itemBtn.moonStyled then
            itemBtn.moonStyled = true
            local norm = itemBtn:GetNormalTexture()
            if norm then OM.DesaturateAndTint(norm, OM.MOON.CELESTIAL[1], OM.MOON.CELESTIAL[2], OM.MOON.CELESTIAL[3], 0.90) end
        end
    end
end

local function StyleAllPanels()
    local M = OM.MOON
    if GameTooltip and not GameTooltip.moonStyled then
        GameTooltip.moonStyled = true
        GameTooltip:HookScript("OnShow", function(self)
            if self.NineSlice then OM.TintAllTexturesRecursive(self.NineSlice, M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3], 1) end
            if self.SetBackdropBorderColor then
                self:SetBackdropBorderColor(M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3], 1.0)
                self:SetBackdropColor(M.MIDNIGHT[1], M.MIDNIGHT[2], M.MIDNIGHT[3], 0.94)
            end
        end)
    end

    StyleBagnonAll()
    StyleWIMAll()
    StyleQuestieAll()
    StyleLevelCompassAll()
    StyleDungeonFinderAll()
    if ContainerFrameCombinedBags then HookAndSkinPanel(ContainerFrameCombinedBags, 0.94, false) end
    for i = 1, 13 do HookAndSkinPanel(_G["ContainerFrame" .. i], 0.94, false) end
    if BankFrame then HookAndSkinPanel(BankFrame, 0.94, false) end
    if GuildBankFrame then HookAndSkinPanel(GuildBankFrame, 0.94, false) end

    if WorldMapFrame then
        if WorldMapFrame.BorderFrame then
            HookAndSkinPanel(WorldMapFrame.BorderFrame, 0.94, true)
            if WorldMapFrame.BorderFrame.TitleContainer and WorldMapFrame.BorderFrame.TitleContainer.TitleText then
                OM.StyleLunarHeader(WorldMapFrame.BorderFrame.TitleContainer.TitleText, 14, false)
            end
        end
        if WorldMapFrame.NavBar then
            OM.TintAllTexturesRecursive(WorldMapFrame.NavBar, M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3], 1)
            for _, btn in ipairs({ WorldMapFrame.NavBar:GetChildren() }) do
                local fs = btn.GetFontString and btn:GetFontString()
                if fs then OM.StyleLunarHeader(fs, 12, false) end
            end
        end
        if WorldMapFrame.SidePanelToggle then
            OM.TintAllTexturesRecursive(WorldMapFrame.SidePanelToggle, M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3], 1)
        end
    end

    local function LockWhiteLunarFont(fs, size, flags)
        if not fs or not fs.SetTextColor then return end
        local activeFont = OM.GetActiveFont()
        if fs.IsObjectType and fs:IsObjectType("SimpleHTML") then
            for _, tag in ipairs({ "P", "H1", "H2", "H3" }) do
                local ok, _, curSize, curFlags = pcall(fs.GetFont, fs, tag)
                local sz = size or (ok and curSize) or 12
                local fl = (flags ~= nil) and flags or ((ok and curFlags) or "")
                pcall(fs.SetFont, fs, tag, activeFont, sz, fl)
                pcall(fs.SetTextColor, fs, tag, 1, 1, 1)
                if fs.SetShadowOffset then pcall(fs.SetShadowOffset, fs, tag, 1, -1) end
                if fs.SetShadowColor then pcall(fs.SetShadowColor, fs, tag, 0, 0, 0, 0.9) end
            end
            if not fs.moonWhiteHooked then
                fs.moonWhiteHooked = true
                hooksecurefunc(fs, "SetTextColor", function(self, tag, r, g, b)
                    if self.moonSettingWhite then return end
                    if type(tag) == "string" and (r ~= 1 or g ~= 1 or b ~= 1) then
                        self.moonSettingWhite = true
                        pcall(self.SetTextColor, self, tag, 1, 1, 1)
                        self.moonSettingWhite = nil
                    end
                end)
            end
            return
        end
        local _, curSize, curFlags = fs:GetFont()
        fs.moonWhiteSize = size or curSize or 12
        fs.moonWhiteFlags = (flags ~= nil) and flags or (curFlags or "")
        if not fs.moonSettingWhite then
            fs.moonSettingWhite = true
            pcall(fs.SetFont, fs, activeFont, fs.moonWhiteSize, fs.moonWhiteFlags)
            fs:SetTextColor(1, 1, 1)
            if fs.SetShadowOffset then
                fs:SetShadowOffset(1, -1)
                fs:SetShadowColor(0, 0, 0, 0.9)
            end
            fs.moonSettingWhite = nil
        end
        if not fs.moonWhiteHooked then
            fs.moonWhiteHooked = true
            hooksecurefunc(fs, "SetTextColor", function(self, r, g, b)
                if self.moonSettingWhite then return end
                if r ~= 1 or g ~= 1 or b ~= 1 then
                    self.moonSettingWhite = true
                    self:SetTextColor(1, 1, 1)
                    self.moonSettingWhite = nil
                end
            end)
            if fs.SetVertexColor then
                hooksecurefunc(fs, "SetVertexColor", function(self, r, g, b)
                    if self.moonSettingWhite then return end
                    if r ~= 1 or g ~= 1 or b ~= 1 then
                        self.moonSettingWhite = true
                        self:SetTextColor(1, 1, 1)
                        self.moonSettingWhite = nil
                    end
                end)
            end
            if fs.SetFontObject then
                hooksecurefunc(fs, "SetFontObject", function(self)
                    if self.moonSettingWhite then return end
                    self.moonSettingWhite = true
                    pcall(self.SetFont, self, OM.GetActiveFont(), self.moonWhiteSize or 12, self.moonWhiteFlags or "")
                    self:SetTextColor(1, 1, 1)
                    if self.SetShadowOffset then
                        self:SetShadowOffset(1, -1)
                        self:SetShadowColor(0, 0, 0, 0.9)
                    end
                    self.moonSettingWhite = nil
                end)
            end
        end
    end

    local function lockWhiteByNames(names, size, flags)
        for _, name in ipairs(names) do
            local obj = _G[name]
            if obj then LockWhiteLunarFont(obj, size, flags) end
        end
    end

    local function lockContainerFontStrings(container, defaultFlags)
        if not container or not container.GetRegions then return end
        for _, region in ipairs({ container:GetRegions() }) do
            if region:IsObjectType("FontString") and not region.moonWhiteHooked then
                local _, sz, fl = region:GetFont()
                local isHeader = (sz and sz >= 14) or (fl and string.find(fl, "OUTLINE"))
                LockWhiteLunarFont(region, nil, isHeader and "OUTLINE" or (defaultFlags or ""))
            end
        end
    end

    local function StyleMapQuestLog()
        if QuestMapFrame then
            HookAndSkinPanel(QuestMapFrame, 0.94, false)

            if QuestMapFrame.Background then
                OM.DesaturateAndTint(QuestMapFrame.Background, M.MIDNIGHT[1], M.MIDNIGHT[2], M.MIDNIGHT[3], 0.95)
            end

            local function styleQuestListChild(child)
                if not child then return end
                if child.Text then
                    OM.StyleLunarHeader(child.Text, 12, false)
                end
                if child.HeaderText then
                    OM.StyleLunarHeader(child.HeaderText, 13, false)
                    child.HeaderText:SetTextColor(M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3])
                end
                if child.StoryHeader then
                    OM.StyleLunarHeader(child.StoryHeader, 12, false)
                end
                if child.StoryText then
                    OM.StyleLunarText(child.StoryText, nil, M.SILVER, "")
                end
                if child.GetRegions then
                    for _, region in ipairs({ child:GetRegions() }) do
                        if region:IsObjectType("FontString") and region ~= child.Text and region ~= child.HeaderText and region ~= child.StoryHeader and region ~= child.StoryText then
                            OM.StyleLunarText(region, nil, nil, "")
                        end
                    end
                end
            end

            if QuestMapFrame.QuestsFrame then
                if QuestMapFrame.QuestsFrame.Contents then
                    for _, child in ipairs({ QuestMapFrame.QuestsFrame.Contents:GetChildren() }) do
                        styleQuestListChild(child)
                    end
                end
                if QuestMapFrame.QuestsFrame.ScrollBox and QuestMapFrame.QuestsFrame.ScrollBox.ForEachFrame then
                    QuestMapFrame.QuestsFrame.ScrollBox:ForEachFrame(styleQuestListChild)
                    if not QuestMapFrame.QuestsFrame.ScrollBox.moonHooked then
                        QuestMapFrame.QuestsFrame.ScrollBox.moonHooked = true
                        hooksecurefunc(QuestMapFrame.QuestsFrame.ScrollBox, "Update", function(sb)
                            sb:ForEachFrame(styleQuestListChild)
                        end)
                    end
                end
            end

            if QuestMapFrame.DetailsFrame then
                local df = QuestMapFrame.DetailsFrame
                HookAndSkinPanel(df, 0.95, false)
                if df.Bg then OM.DesaturateAndTint(df.Bg, M.MIDNIGHT[1], M.MIDNIGHT[2], M.MIDNIGHT[3], 0.96) end
                if df.BackFrame then
                    OM.TintAllTexturesRecursive(df.BackFrame, M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3], 1)
                    if df.BackFrame.BackButton and df.BackFrame.BackButton.Text then
                        OM.StyleLunarHeader(df.BackFrame.BackButton.Text, 12, false)
                    end
                end
                if df.RewardsFrame then
                    HookAndSkinPanel(df.RewardsFrame, 0.94, false)
                    if df.RewardsFrame.Header then
                        OM.StyleLunarHeader(df.RewardsFrame.Header, 13, false)
                    end
                end
            end
        end

        if QuestInfoTitleHeader then LockWhiteLunarFont(QuestInfoTitleHeader, 15, "OUTLINE") end
        if QuestInfoObjectivesHeader then LockWhiteLunarFont(QuestInfoObjectivesHeader, 13, "OUTLINE") end
        if QuestInfoDescriptionHeader then LockWhiteLunarFont(QuestInfoDescriptionHeader, 13, "OUTLINE") end
        if QuestInfoRewardsFrame then
            if QuestInfoRewardsFrame.Header then LockWhiteLunarFont(QuestInfoRewardsFrame.Header, 13, "OUTLINE") end
            if QuestInfoRewardsFrame.ItemChooseText then LockWhiteLunarFont(QuestInfoRewardsFrame.ItemChooseText, 12, "") end
            if QuestInfoRewardsFrame.ItemReceiveText then LockWhiteLunarFont(QuestInfoRewardsFrame.ItemReceiveText, 12, "") end
            if QuestInfoRewardsFrame.PlayerTitleText then LockWhiteLunarFont(QuestInfoRewardsFrame.PlayerTitleText, 12, "") end
            if QuestInfoRewardsFrame.TitleFrame and QuestInfoRewardsFrame.TitleFrame.Name then LockWhiteLunarFont(QuestInfoRewardsFrame.TitleFrame.Name, 12, "") end
            if QuestInfoRewardsFrame.SkillPointFrame then
                if QuestInfoRewardsFrame.SkillPointFrame.Name then LockWhiteLunarFont(QuestInfoRewardsFrame.SkillPointFrame.Name, 12, "") end
                if QuestInfoRewardsFrame.SkillPointFrame.ValueText then LockWhiteLunarFont(QuestInfoRewardsFrame.SkillPointFrame.ValueText, 12, "") end
            end
            if QuestInfoRewardsFrame.HonorFrame and QuestInfoRewardsFrame.HonorFrame.Name then LockWhiteLunarFont(QuestInfoRewardsFrame.HonorFrame.Name, 12, "") end
            if QuestInfoRewardsFrame.QuestSessionBonusReward and QuestInfoRewardsFrame.QuestSessionBonusReward.Header then
                LockWhiteLunarFont(QuestInfoRewardsFrame.QuestSessionBonusReward.Header, 12, "OUTLINE")
            end
            if QuestInfoRewardsFrame.spellHeaderPool and QuestInfoRewardsFrame.spellHeaderPool.EnumerateActive then
                for header in QuestInfoRewardsFrame.spellHeaderPool:EnumerateActive() do
                    LockWhiteLunarFont(header, 12, "")
                end
            end
            lockContainerFontStrings(QuestInfoRewardsFrame, "")
        end
        if QuestInfoXPFrame then
            if QuestInfoXPFrame.ReceiveText then LockWhiteLunarFont(QuestInfoXPFrame.ReceiveText, 12, "") end
            if QuestInfoXPFrame.ValueText then LockWhiteLunarFont(QuestInfoXPFrame.ValueText, 12, "") end
        end
        lockWhiteByNames({
            "QuestInfoDescriptionText", "QuestInfoObjectivesText", "QuestInfoRewardText",
            "QuestInfoGroupSize", "QuestInfoQuestType", "QuestInfoSpecialObjectivesText",
            "QuestInfoRequiredMoneyText", "QuestInfoSpellObjectiveLearnLabel",
            "QuestInfoAccountCompletedNotice", "QuestInfoTimerText"
        }, nil, "")
        for i = 1, 20 do
            local obj = _G["QuestInfoObjective" .. i]
            if obj then LockWhiteLunarFont(obj, nil, "") end
        end
        lockContainerFontStrings(QuestInfoFrame, "")
    end

    StyleMapQuestLog()
    if QuestMapFrame and not QuestMapFrame.moonMapHooked then
        QuestMapFrame.moonMapHooked = true
        if QuestMapFrame_UpdateAll then
            hooksecurefunc("QuestMapFrame_UpdateAll", StyleMapQuestLog)
        end
    end
    if QuestInfo_Display and not OM.questInfoDisplayHooked then
        OM.questInfoDisplayHooked = true
        hooksecurefunc("QuestInfo_Display", StyleMapQuestLog)
    end

    local function tintParchmentBlue(frame, r, g, b)
        if not frame then return end
        local tr, tg, tb = r or 0.52, g or 0.84, b or 1.0
        if frame.NineSlice then
            OM.TintAllTexturesRecursive(frame.NineSlice, M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3], 1)
        end
        for _, key in ipairs({
            "Bg", "Background", "ScrollBackground", "Material", "Parchment", "DetailBG",
            "TopLeft", "TopRight", "BottomLeft", "BottomRight",
            "MaterialTopLeft", "MaterialTopRight", "MaterialBottomLeft", "MaterialBottomRight",
            "StationeryBackgroundLeft", "StationeryBackgroundRight"
        }) do
            if frame[key] and frame[key].IsObjectType and frame[key]:IsObjectType("Texture") then
                OM.DesaturateAndTint(frame[key], tr, tg, tb)
            end
        end
        if frame.GetRegions then
            for _, region in ipairs({ frame:GetRegions() }) do
                if region:IsObjectType("Texture") and (not region.GetBlendMode or region:GetBlendMode() ~= "ADD") then
                    local tname = region:GetName() or ""
                    if not string.find(tname, "Portrait") and not string.find(tname, "Icon") and not string.find(tname, "Thumb") then
                        local layer = region:GetDrawLayer()
                        local w, h = region:GetSize()
                        local texPath = region.GetTexture and region:GetTexture()
                        local isStationeryTex = (type(texPath) == "string") and (string.find(texPath, "Stationery") or string.find(texPath, "Parchment"))
                        if layer == "BACKGROUND" or layer == "BORDER" or (w and h and (w > 120 or h > 120)) or string.find(tname, "Material") or string.find(tname, "Bg") or string.find(tname, "Parchment") or string.find(tname, "Stationery") or isStationeryTex then
                            OM.DesaturateAndTint(region, tr, tg, tb)
                        end
                    end
                end
            end
        end
    end

    local function styleGossipOrQuestChild(child)
        if not child then return end
        local function walkChild(node, depth)
            if not node or (depth and depth > 3) then return end
            depth = (depth or 0) + 1
            if node.GetRegions then
                for _, region in ipairs({ node:GetRegions() }) do
                    if region:IsObjectType("FontString") then
                        local _, sz, fl = region:GetFont()
                        local isHeader = (region == child.TitleText) or (sz and sz >= 14) or (fl and string.find(fl, "OUTLINE"))
                        LockWhiteLunarFont(region, sz or (isHeader and 15 or 12), isHeader and "OUTLINE" or "")
                    elseif region:IsObjectType("Texture") then
                        local tname = region:GetName() or ""
                        local w, h = region:GetSize()
                        if region ~= child.Icon and not string.find(tname, "Icon") and w and h and w > 80 and h < 60 then
                            OM.DesaturateAndTint(region, 0.52, 0.84, 1.0, 0.85)
                        end
                    end
                end
            end
            if node.GetChildren then
                for _, sub in ipairs({ node:GetChildren() }) do
                    walkChild(sub, depth)
                end
            end
        end
        walkChild(child, 0)
        if not child.moonGossipHooked then
            child.moonGossipHooked = true
            for _, fnName in ipairs({ "Init", "SetElementData", "Update", "Refresh" }) do
                if type(child[fnName]) == "function" then
                    hooksecurefunc(child, fnName, styleGossipOrQuestChild)
                end
            end
        end
    end

    local function StyleGossipAndQuestFrames()
        if GossipFrame then
            HookAndSkinPanel(GossipFrame, 0.94, false)
            tintParchmentBlue(GossipFrame)
            tintParchmentBlue(GossipFrame.Inset)
            tintParchmentBlue(GossipFrame.GreetingPanel)
            tintParchmentBlue(GossipFrame.GreetingPanel and GossipFrame.GreetingPanel.ScrollBox)
            tintParchmentBlue(GossipGreetingScrollFrame)
            tintParchmentBlue(GossipFrameGreetingPanel)
            lockWhiteByNames({ "GossipFrameNpcNameText", "GossipGreetingText" }, nil, "")
            lockWhiteByNames({ "CurrentQuestsText", "AvailableQuestsText" }, nil, "OUTLINE")
            for i = 1, 32 do
                local btn = _G["GossipTitleButton" .. i]
                if btn then
                    local fs = (btn.GetFontString and btn:GetFontString()) or _G["GossipTitleButton" .. i .. "Text"]
                    if fs then LockWhiteLunarFont(fs, nil, "") end
                end
            end
            if GossipGreetingScrollChildFrame then
                styleGossipOrQuestChild(GossipGreetingScrollChildFrame)
            end
            if GossipFrame.GreetingPanel then
                local gp = GossipFrame.GreetingPanel
                if gp.ScrollBox then
                    if gp.ScrollBox.ForEachFrame then
                        gp.ScrollBox:ForEachFrame(styleGossipOrQuestChild)
                    end
                    if gp.ScrollBox.ScrollTarget and gp.ScrollBox.ScrollTarget.GetChildren then
                        for _, child in ipairs({ gp.ScrollBox.ScrollTarget:GetChildren() }) do
                            styleGossipOrQuestChild(child)
                        end
                    end
                    if not gp.ScrollBox.moonGossipHooked and gp.ScrollBox.Update then
                        gp.ScrollBox.moonGossipHooked = true
                        hooksecurefunc(gp.ScrollBox, "Update", function(sb)
                            if sb.ForEachFrame then sb:ForEachFrame(styleGossipOrQuestChild) end
                        end)
                    end
                end
                if not gp.moonGossipHooked then
                    gp.moonGossipHooked = true
                    if gp.Update then
                        hooksecurefunc(gp, "Update", StyleGossipAndQuestFrames)
                    end
                end
            end
            if not GossipFrame.moonGossipHooked then
                GossipFrame.moonGossipHooked = true
                local function deferredGossip()
                    StyleGossipAndQuestFrames()
                    if C_Timer and C_Timer.After then C_Timer.After(0, StyleGossipAndQuestFrames) end
                end
                GossipFrame:HookScript("OnShow", deferredGossip)
                if GossipFrame.Update then hooksecurefunc(GossipFrame, "Update", deferredGossip) end
                if GossipFrame_Update then hooksecurefunc("GossipFrame_Update", deferredGossip) end
            end
        end

        if QuestFrame then
            HookAndSkinPanel(QuestFrame, 0.94, false)
            tintParchmentBlue(QuestFrame)
            tintParchmentBlue(QuestFrame.Inset)
            for _, panelName in ipairs({
                "QuestFrameDetailPanel", "QuestFrameGreetingPanel", "QuestFrameProgressPanel",
                "QuestFrameRewardPanel", "QuestDetailScrollFrame", "QuestGreetingScrollFrame",
                "QuestProgressScrollFrame", "QuestRewardScrollFrame", "QuestLogPopupDetailFrame",
                "QuestLogDetailScrollFrame", "QuestLogFrame", "QuestLogDetailFrame"
            }) do
                tintParchmentBlue(_G[panelName])
            end
            lockWhiteByNames({
                "QuestProgressTitleText", "QuestProgressRequiredItemsText",
                "CurrentQuestsText", "AvailableQuestsText",
                "QuestTitleText", "QuestDetailRewardTitleText",
                "QuestRewardTitleText", "QuestRewardRewardTitleText",
                "QuestLogTitleText", "QuestLogQuestTitle",
                "QuestLogDescriptionTitle", "QuestLogRewardTitleText"
            }, nil, "OUTLINE")
            lockWhiteByNames({
                "QuestFrameNpcNameText", "GreetingText",
                "QuestProgressText", "QuestProgressRequiredMoneyText",
                "QuestDescription", "QuestObjectiveText",
                "QuestDetailItemReceiveText", "QuestDetailItemChooseText",
                "QuestDetailSpellLearnText", "QuestDetailXPText", "QuestDetailPlayerTitleText",
                "QuestRewardText", "QuestRewardItemChooseText", "QuestRewardItemReceiveText",
                "QuestRewardSpellLearnText", "QuestRewardPlayerTitleText", "QuestRewardXPText",
                "QuestLogObjectivesText", "QuestLogQuestDescription",
                "QuestLogItemChooseText", "QuestLogItemReceiveText",
                "QuestLogPlayerTitleText", "QuestLogRequiredMoneyText",
                "QuestLogSpellLearnText", "QuestLogNoQuestsText"
            }, nil, "")
            for i = 1, 20 do
                local obj = _G["QuestLogObjective" .. i]
                if obj then LockWhiteLunarFont(obj, nil, "") end
            end
            for i = 1, 32 do
                local btn = _G["QuestTitleButton" .. i]
                if btn then
                    local fs = (btn.GetFontString and btn:GetFontString()) or _G["QuestTitleButton" .. i .. "Text"]
                    if fs then LockWhiteLunarFont(fs, nil, "") end
                end
            end
            for _, containerName in ipairs({
                "QuestFrameProgressPanel", "QuestProgressScrollChildFrame",
                "QuestFrameDetailPanel", "QuestDetailScrollChildFrame",
                "QuestFrameRewardPanel", "QuestRewardScrollChildFrame",
                "QuestFrameGreetingPanel", "QuestLogDetailScrollChildFrame",
                "QuestLogPopupDetailFrame"
            }) do
                lockContainerFontStrings(_G[containerName], "")
            end
            if QuestGreetingScrollChildFrame then
                styleGossipOrQuestChild(QuestGreetingScrollChildFrame)
            end
            if QuestFrameGreetingPanel and QuestFrameGreetingPanel.ScrollBox then
                local sb = QuestFrameGreetingPanel.ScrollBox
                if sb.ForEachFrame then sb:ForEachFrame(styleGossipOrQuestChild) end
                if not sb.moonQuestHooked and sb.Update then
                    sb.moonQuestHooked = true
                    hooksecurefunc(sb, "Update", function(box)
                        if box.ForEachFrame then box:ForEachFrame(styleGossipOrQuestChild) end
                    end)
                end
            end
            if not QuestFrame.moonQuestDialogHooked then
                QuestFrame.moonQuestDialogHooked = true
                local function deferredQuest()
                    StyleGossipAndQuestFrames()
                    StyleMapQuestLog()
                    if C_Timer and C_Timer.After then
                        C_Timer.After(0, function()
                            StyleGossipAndQuestFrames()
                            StyleMapQuestLog()
                        end)
                    end
                end
                QuestFrame:HookScript("OnShow", deferredQuest)
                for _, panelName in ipairs({
                    "QuestFrameGreetingPanel", "QuestFrameDetailPanel",
                    "QuestFrameProgressPanel", "QuestFrameRewardPanel",
                    "QuestLogPopupDetailFrame", "QuestLogDetailFrame"
                }) do
                    local pnl = _G[panelName]
                    if pnl and pnl.HookScript and not pnl.moonQuestPanelShowHooked then
                        pnl.moonQuestPanelShowHooked = true
                        pnl:HookScript("OnShow", deferredQuest)
                    end
                end
                for _, fnName in ipairs({
                    "QuestFrameGreetingPanel_OnShow", "QuestFrameDetailPanel_OnShow",
                    "QuestFrameProgressPanel_OnShow", "QuestFrameRewardPanel_OnShow",
                    "QuestFrameItems_Update"
                }) do
                    if _G[fnName] then hooksecurefunc(fnName, deferredQuest) end
                end
            end
        end
    end
    StyleGossipAndQuestFrames()

    local function StyleMailFrames()
        if MailFrame then HookAndSkinPanel(MailFrame, 0.94, false) end
        if OpenMailFrame then HookAndSkinPanel(OpenMailFrame, 0.94, false) end

        for _, frameName in ipairs({
            "InboxFrame", "SendMailFrame", "SendMailScrollFrame", "SendMailScrollChildFrame",
            "SendMailMoneyInset", "OpenMailScrollFrame", "OpenMailScrollChildFrame"
        }) do
            local frm = _G[frameName]
            if frm then
                tintParchmentBlue(frm, 0.20, 0.48, 0.84)
                if frm.Inset then tintParchmentBlue(frm.Inset, 0.20, 0.48, 0.84) end
            end
        end

        for i = 1, 7 do
            local mailItem = _G["MailItem" .. i]
            if mailItem then
                tintParchmentBlue(mailItem, 0.20, 0.48, 0.84)
                lockContainerFontStrings(mailItem, "")
            end
            local itemBtn = _G["MailItem" .. i .. "Button"]
            if itemBtn and itemBtn.GetRegions then
                for _, region in ipairs({ itemBtn:GetRegions() }) do
                    if region:IsObjectType("Texture") and (not region.GetBlendMode or region:GetBlendMode() ~= "ADD") then
                        local tname = region:GetName() or ""
                        local layer = region:GetDrawLayer()
                        if region ~= itemBtn.icon and region ~= itemBtn.Icon and not string.find(tname, "Icon") and (layer == "BACKGROUND" or layer == "BORDER" or string.find(tname, "Slot")) then
                            OM.DesaturateAndTint(region, 0.20, 0.48, 0.84)
                        end
                    end
                end
            end
        end

        for _, parentName in ipairs({ "MailFrame", "OpenMailFrame" }) do
            local parentFrame = _G[parentName]
            if parentFrame and parentFrame.GetRegions then
                for _, key in ipairs({ "StationeryBackgroundLeft", "StationeryBackgroundRight" }) do
                    if parentFrame[key] and parentFrame[key].IsObjectType and parentFrame[key]:IsObjectType("Texture") then
                        OM.DesaturateAndTint(parentFrame[key], 0.20, 0.48, 0.84)
                    end
                end
                for _, region in ipairs({ parentFrame:GetRegions() }) do
                    if region:IsObjectType("Texture") and (not region.GetBlendMode or region:GetBlendMode() ~= "ADD") then
                        local tname = region:GetName() or ""
                        local texPath = region.GetTexture and region:GetTexture()
                        if string.find(tname, "Stationery") or string.find(tname, "Parchment") or (type(texPath) == "string" and (string.find(texPath, "Stationery") or string.find(texPath, "Parchment"))) then
                            OM.DesaturateAndTint(region, 0.20, 0.48, 0.84)
                        end
                    end
                end
            end
        end

        for _, texName in ipairs({
            "StationeryBackgroundLeft", "StationeryBackgroundRight",
            "SendMailStationeryBackgroundLeft", "SendMailStationeryBackgroundRight",
            "OpenMailStationeryBackgroundLeft", "OpenMailStationeryBackgroundRight",
            "MailStationeryBackgroundLeft", "MailStationeryBackgroundRight",
            "InboxFrameBg", "SendMailBackground", "SendMailMoneyBg"
        }) do
            local tex = _G[texName]
            if tex and tex.IsObjectType and tex:IsObjectType("Texture") then
                OM.DesaturateAndTint(tex, 0.20, 0.48, 0.84)
            end
        end

        lockWhiteByNames({
            "InboxTitleText",
            "InboxTooMuchMail",
            "SendMailBodyEditBox",
            "OpenMailBodyText",
            "OpenMailAttachmentText",
            "OpenMailInvoiceText",
            "OpenMailInvoiceBuyLabel",
            "OpenMailInvoicePurchaser",
            "OpenMailInvoiceItemLabel",
            "OpenMailInvoiceAmountReceived",
            "OpenMailInvoiceSalePrice",
            "OpenMailInvoiceDeposit",
            "OpenMailInvoiceHouseCut",
            "OpenMailInvoiceIsCOD",
            "OpenMailInvoiceNotYetSent",
            "OpenMailInvoiceMoneyDelay"
        }, nil, "")
        for i = 1, 7 do
            lockWhiteByNames({
                "MailItem" .. i .. "Sender",
                "MailItem" .. i .. "Subject",
                "MailItem" .. i .. "ExpireTime"
            }, nil, "")
        end
        lockContainerFontStrings(InboxFrame, "")
        lockContainerFontStrings(SendMailScrollChildFrame, "")
        lockContainerFontStrings(OpenMailScrollChildFrame, "")

        if MailFrame and not MailFrame.moonMailHooked then
            MailFrame.moonMailHooked = true
            local function deferredMail()
                StyleMailFrames()
                if C_Timer and C_Timer.After then C_Timer.After(0, StyleMailFrames) end
            end
            for _, panelName in ipairs({ "MailFrame", "InboxFrame", "SendMailFrame", "OpenMailFrame" }) do
                local pnl = _G[panelName]
                if pnl and pnl.HookScript and not pnl.moonMailShowHooked then
                    pnl.moonMailShowHooked = true
                    pnl:HookScript("OnShow", deferredMail)
                end
            end
            for i = 1, 2 do
                local tab = _G["MailFrameTab" .. i]
                if tab and tab.HookScript and not tab.moonMailTabHooked then
                    tab.moonMailTabHooked = true
                    tab:HookScript("OnClick", deferredMail)
                end
            end
            for _, fnName in ipairs({
                "SendMailFrame_Update", "OpenMail_Update",
                "MailFrameTab_OnClick", "InboxFrame_Update", "OpenMail_Reply"
            }) do
                if _G[fnName] then hooksecurefunc(fnName, deferredMail) end
            end
        end
    end
    StyleMailFrames()

    local function StylePetitionAndGuildFrames()
        if PetitionFrame then HookAndSkinPanel(PetitionFrame, 0.94, false) end
        if GuildRegistrarFrame then HookAndSkinPanel(GuildRegistrarFrame, 0.94, false) end

        for _, frameName in ipairs({
            "PetitionFrame", "GuildRegistrarFrame",
            "GuildRegistrarGreetingFrame", "GuildRegistrarPurchaseFrame"
        }) do
            local frm = _G[frameName]
            if frm then
                tintParchmentBlue(frm, 0.20, 0.48, 0.84)
                if frm.Inset then tintParchmentBlue(frm.Inset, 0.20, 0.48, 0.84) end
            end
        end

        lockWhiteByNames({
            "PetitionFrameCharterTitle",
            "PetitionFrameMasterTitle",
            "PetitionFrameMemberTitle",
            "AvailableServicesText"
        }, nil, "OUTLINE")
        lockWhiteByNames({
            "PetitionFrameNpcNameText",
            "PetitionFrameCharterName",
            "PetitionFrameMasterName",
            "PetitionFrameInstructions",
            "GuildRegistrarFrameNpcNameText",
            "GuildRegistrarGreetingText",
            "GuildRegistrarPurchaseText"
        }, nil, "")
        for i = 1, 10 do
            local memberFS = _G["PetitionFrameMemberName" .. i]
            if memberFS then LockWhiteLunarFont(memberFS, nil, "") end
        end
        for i = 1, 4 do
            local btn = _G["GuildRegistrarButton" .. i]
            if btn then
                local fs = (btn.GetFontString and btn:GetFontString()) or _G["GuildRegistrarButton" .. i .. "Text"]
                if fs then LockWhiteLunarFont(fs, nil, "") end
            end
        end
        for _, containerName in ipairs({
            "PetitionFrame", "GuildRegistrarFrame",
            "GuildRegistrarGreetingFrame", "GuildRegistrarPurchaseFrame"
        }) do
            lockContainerFontStrings(_G[containerName], "")
        end

        local function deferredPetition()
            StylePetitionAndGuildFrames()
            if C_Timer and C_Timer.After then C_Timer.After(0, StylePetitionAndGuildFrames) end
        end
        for _, panelName in ipairs({
            "PetitionFrame", "GuildRegistrarFrame",
            "GuildRegistrarGreetingFrame", "GuildRegistrarPurchaseFrame"
        }) do
            local pnl = _G[panelName]
            if pnl and pnl.HookScript and not pnl.moonPetitionShowHooked then
                pnl.moonPetitionShowHooked = true
                pnl:HookScript("OnShow", deferredPetition)
            end
        end
        if not OM.petitionHooksInstalled then
            OM.petitionHooksInstalled = true
            for _, fnName in ipairs({ "PetitionFrame_Update", "GuildRegistrar_Update" }) do
                if _G[fnName] then hooksecurefunc(fnName, deferredPetition) end
            end
        end
    end
    StylePetitionAndGuildFrames()

    if ProfessionsFrame then
        HookAndSkinPanel(ProfessionsFrame, 0.94, false)
        if ProfessionsFrame.CraftingPage then
            HookAndSkinPanel(ProfessionsFrame.CraftingPage, 0.92, false)
            if ProfessionsFrame.CraftingPage.SchematicForm then HookAndSkinPanel(ProfessionsFrame.CraftingPage.SchematicForm, 0.92, false) end
            if ProfessionsFrame.CraftingPage.RecipeList then HookAndSkinPanel(ProfessionsFrame.CraftingPage.RecipeList, 0.92, false) end
        end
        if ProfessionsFrame.OrdersPage then HookAndSkinPanel(ProfessionsFrame.OrdersPage, 0.92, false) end
        if ProfessionsFrame.SpecPage then HookAndSkinPanel(ProfessionsFrame.SpecPage, 0.92, false) end
    end
    if ProfessionsBookFrame then
        HookAndSkinPanel(ProfessionsBookFrame, 0.94, false)
        for i = 1, 2 do HookAndSkinPanel(_G["PrimaryProfession" .. i], 0.90, false) end
        for i = 1, 4 do HookAndSkinPanel(_G["SecondaryProfession" .. i], 0.90, false) end
    end

    for _, frmName in ipairs({
        "CharacterFrame", "SpellBookFrame", "PlayerSpellsFrame", "ClassTalentFrame", "PlayerTalentFrame",
        "QuestLogFrame", "QuestLogDetailFrame", "QuestLogPopupDetailFrame", "TradeSkillFrame",
        "FriendsFrame", "GuildFrame", "CommunitiesFrame", "MailFrame", "OpenMailFrame",
        "MerchantFrame", "AuctionHouseFrame", "AuctionFrame", "AchievementFrame",
        "CalendarFrame", "PVEFrame", "LFDParentFrame", "GossipFrame", "QuestFrame", "LootFrame",
        "GameMenuFrame", "SettingsPanel", "InterfaceOptionsFrame"
    }) do HookAndSkinPanel(_G[frmName], 0.94, false) end

    local function StyleSpellBookText()
        local function styleItem(item)
            if not item then return end
            local btn = item.Button
            local function walkFontStrings(node, depth)
                if not node or (depth and depth > 3) then return end
                depth = (depth or 0) + 1
                if node.GetRegions then
                    for _, region in ipairs({ node:GetRegions() }) do
                        if region:IsObjectType("FontString") then
                            local isName = (region == item.Name) or (btn and region == btn.Name)
                            local isSub  = (region == item.SubName) or (btn and region == btn.SubName) or (region == item.RequiredLevelString) or (btn and region == btn.RequiredLevelString)
                            local isHeader = (region == item.Text)
                            local isCount = (btn and (region == btn.Count or region == btn.HotKey))
                            if not isCount then
                                local _, sz = region:GetFont()
                                if isHeader or (not btn and sz and sz >= 14) then
                                    LockWhiteLunarFont(region, sz or 16, "OUTLINE")
                                elseif isName or (not isSub and sz and sz >= 12.5) then
                                    LockWhiteLunarFont(region, sz or 13, "OUTLINE")
                                else
                                    LockWhiteLunarFont(region, sz or 11, "")
                                end
                            end
                        end
                    end
                end
                if node.GetChildren then
                    for _, child in ipairs({ node:GetChildren() }) do
                        walkFontStrings(child, depth)
                    end
                end
            end
            walkFontStrings(item, 0)

            if not item.moonSpellItemHooked then
                item.moonSpellItemHooked = true
                for _, fnName in ipairs({ "UpdateVisuals", "UpdateSpellData", "Update", "Init", "Refresh" }) do
                    if type(item[fnName]) == "function" then
                        hooksecurefunc(item, fnName, styleItem)
                    end
                    if btn and type(btn[fnName]) == "function" then
                        hooksecurefunc(btn, fnName, function() styleItem(item) end)
                    end
                end
            end
        end

        if PlayerSpellsFrame and PlayerSpellsFrame.SpellBookFrame then
            local sbf = PlayerSpellsFrame.SpellBookFrame
            HookAndSkinPanel(sbf, 0.94, false)
            if sbf.PagedSpellsFrame then
                if sbf.PagedSpellsFrame.PagingControls then
                    if sbf.PagedSpellsFrame.PagingControls.PageText then
                        LockWhiteLunarFont(sbf.PagedSpellsFrame.PagingControls.PageText, 11, "")
                    end
                    if sbf.PagedSpellsFrame.PagingControls.GetRegions then
                        for _, region in ipairs({ sbf.PagedSpellsFrame.PagingControls:GetRegions() }) do
                            if region:IsObjectType("FontString") then
                                LockWhiteLunarFont(region, 11, "")
                            end
                        end
                    end
                end
                if sbf.PagedSpellsFrame.ViewFrames then
                    for _, view in ipairs(sbf.PagedSpellsFrame.ViewFrames) do
                        for _, item in ipairs({ view:GetChildren() }) do
                            styleItem(item)
                        end
                    end
                end
            end
        end
        if SpellBookPageText then
            LockWhiteLunarFont(SpellBookPageText, 11, "")
        end
        for i = 1, 12 do
            LockWhiteLunarFont(_G["SpellButton" .. i .. "SpellName"], 13, "OUTLINE")
            LockWhiteLunarFont(_G["SpellButton" .. i .. "SubSpellName"], 11, "")
        end
    end

    if PlayerSpellsFrame then
        if PlayerSpellsFrame.TalentsFrame then HookAndSkinPanel(PlayerSpellsFrame.TalentsFrame, 0.92, false) end
        StyleSpellBookText()
        if not PlayerSpellsFrame.moonSpellHooked then
            PlayerSpellsFrame.moonSpellHooked = true
            local function deferredSpellStyle()
                StyleSpellBookText()
                if C_Timer and C_Timer.After then C_Timer.After(0.05, StyleSpellBookText) end
            end
            PlayerSpellsFrame:HookScript("OnShow", deferredSpellStyle)
            if PlayerSpellsFrame.SpellBookFrame then
                PlayerSpellsFrame.SpellBookFrame:HookScript("OnShow", deferredSpellStyle)
                local psf = PlayerSpellsFrame.SpellBookFrame.PagedSpellsFrame
                if psf then
                    for _, method in ipairs({ "SetDataProvider", "DisplayViewsForCurrentPage", "OnPageChanged", "SetCurrentPage" }) do
                        if type(psf[method]) == "function" then
                            hooksecurefunc(psf, method, deferredSpellStyle)
                        end
                    end
                end
            end
        end
    end
    StyleSpellBookText()

    if OM.CheckAddOnLoaded("totalRP3") then
        for _, fname in ipairs({ "TRP3_MainFrame", "TRP3_TargetFrame", "TRP3_ToolbarFrame", "TRP3_PopupsFrame", "TRP3_CharacterTooltip", "TRP3_CompanionTooltip", "TRP3_GlanceBar" }) do
            local tf = _G[fname]
            if tf and not tf.moonStyled then tf.moonStyled = true; OM.ApplyMoonBackdrop(tf, 0.94, 18) end
        end
    end

    for i = 1, NUM_CHAT_WINDOWS do
        local cf, tab = _G["ChatFrame" .. i], _G["ChatFrame" .. i .. "Tab"]
        if cf and not cf.moonStyled then
            cf.moonStyled = true
            local bg = CreateFrame("Frame", nil, cf, BackdropTemplateMixin and "BackdropTemplate" or nil)
            bg:SetFrameLevel(math.max(0, cf:GetFrameLevel() - 1))
            bg:SetPoint("TOPLEFT", cf, "TOPLEFT", -8, 8)
            bg:SetPoint("BOTTOMRIGHT", cf, "BOTTOMRIGHT", 8, -8)
            OM.ApplyMoonBackdrop(bg, (OpulentMoonDB and OpulentMoonDB.chatBgAlpha) or OM.DEFAULTS.chatBgAlpha, 14)
            table.insert(OM.chatBackdrops, bg)
        end
        if tab and not tab.moonStyled then
            tab.moonStyled = true
            OM.TintAllTexturesRecursive(tab, 0.36, 0.84, 1.0, 1)
            local tabText = tab.Text or _G["ChatFrame" .. i .. "TabText"]
            if tabText then OM.StyleLunarHeader(tabText, 11, false) end
        end
    end

    if BuffFrame and BuffFrame.auraFrames then
        for _, aura in ipairs(BuffFrame.auraFrames) do
            if aura and not aura.moonStyled then
                aura.moonStyled = true
                if aura.Border then OM.DesaturateAndTint(aura.Border, M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3]) end
                OM.AddStarHalo(aura, aura, 46, 0.35, M.CELESTIAL)
            end
        end
    end
end

local function CreateMoonClockBadge()
    if OM.moonClockFrame then return OM.moonClockFrame end
    local M = OM.MOON
    local activeFont = OM.GetActiveFont()
    local phases = {
        { name = "New Moon",        glyph = "☾", tint = { 0.28, 0.68, 0.98 } },
        { name = "Waxing Crescent", glyph = "☾", tint = { 0.42, 0.82, 1.00 } },
        { name = "First Quarter",   glyph = "☾", tint = { 0.56, 0.90, 1.00 } },
        { name = "Waxing Gibbous",  glyph = "☾", tint = { 0.72, 0.94, 1.00 } },
        { name = "Full Moon",       glyph = "✦", tint = { 0.95, 0.98, 1.00 } },
        { name = "Waning Gibbous",  glyph = "☾", tint = { 0.72, 0.94, 1.00 } },
        { name = "Last Quarter",    glyph = "☾", tint = { 0.56, 0.90, 1.00 } },
        { name = "Waning Crescent", glyph = "☾", tint = { 0.42, 0.82, 1.00 } },
    }
    local badge = CreateFrame("Button", "OpulentMoonClockBadge", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    badge:SetSize(168, 40)
    badge:SetPoint("TOP", MinimapCluster or Minimap, "BOTTOM", 0, -6)
    badge:EnableMouse(true)
    badge:SetMovable(true)
    badge:RegisterForDrag("LeftButton")
    badge:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    badge:SetScript("OnDragStart", badge.StartMoving)
    badge:SetScript("OnDragStop", badge.StopMovingOrSizing)
    OM.ApplyMoonBackdrop(badge, 0.94, 14)

    local orb = badge:CreateTexture(nil, "ARTWORK")
    orb:SetTexture("Interface\\Cooldown\\star4")
    orb:SetBlendMode("ADD")
    orb:SetSize(28, 28)
    orb:SetPoint("LEFT", badge, "LEFT", 7, 0)

    local phaseText = badge:CreateFontString(nil, "OVERLAY")
    pcall(phaseText.SetFont, phaseText, activeFont, 11, "OUTLINE")
    phaseText:SetPoint("TOPLEFT", badge, "TOPLEFT", 36, -6)
    phaseText:SetTextColor(M.PLATINUM[1], M.PLATINUM[2], M.PLATINUM[3])

    local timeText = badge:CreateFontString(nil, "OVERLAY")
    pcall(timeText.SetFont, timeText, OM.HEADER_FONT, 10, "OUTLINE")
    timeText:SetPoint("BOTTOMLEFT", badge, "BOTTOMLEFT", 36, 6)
    timeText:SetTextColor(M.SILVER[1], M.SILVER[2], M.SILVER[3])

    local elapsedTotal = 1.0
    badge:SetScript("OnUpdate", function(_, elapsed)
        elapsedTotal = elapsedTotal + elapsed
        if elapsedTotal < 1.0 then return end
        elapsedTotal = 0
        local cyclePos = ((time() - 1704970620) % (29.53058867 * 86400)) / (29.53058867 * 86400)
        local p = phases[math.max(1, math.min(8, math.floor(cyclePos * 8) + 1))]
        orb:SetVertexColor(p.tint[1], p.tint[2], p.tint[3], 0.95)
        phaseText:SetText(p.name)
        local h, m = GetGameTime()
        local ampm = (h >= 12) and "PM" or "AM"
        local h12 = h % 12
        if h12 == 0 then h12 = 12 end
        timeText:SetText(string.format("%s  |cFF7CE0FF%d:%02d %s|r", p.glyph, h12, m, ampm))
    end)
    badge:SetScript("OnClick", function(_, button)
        if button == "RightButton" then SlashCmdList["OPULENTMOON"]("")
        elseif ToggleCalendar then ToggleCalendar() end
    end)
    OM.moonClockFrame = badge
end

local settingsFrame
local function CreateSettingsWindow()
    if settingsFrame then return settingsFrame end
    local sf = CreateFrame("Frame", "OpulentMoonSettingsFrame", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    sf:SetSize(355, 405)
    sf:SetPoint("CENTER", UIParent, "CENTER", 0, 40)
    sf:SetFrameStrata("DIALOG")
    sf:EnableMouse(true)
    sf:SetMovable(true)
    sf:RegisterForDrag("LeftButton")
    sf:SetScript("OnDragStart", sf.StartMoving)
    sf:SetScript("OnDragStop", sf.StopMovingOrSizing)
    sf:Hide()
    OM.ApplyMoonBackdrop(sf, 0.96, 20)

    local title = sf:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOP", sf, "TOP", 0, -14)
    title:SetText("Opulent Moon UI Settings")
    OM.StyleLunarHeader(title, 16, true)

    local closeBtn = CreateFrame("Button", nil, sf, "UIPanelCloseButton")
    closeBtn:SetPoint("TOPRIGHT", sf, "TOPRIGHT", -4, -4)

    local function makeCB(name, y, label, key, applyNow)
        local cb = CreateFrame("CheckButton", name, sf, "UICheckButtonTemplate")
        cb:SetPoint("TOPLEFT", sf, "TOPLEFT", 24, y)
        _G[name .. "Text"]:SetText("|cFFEAF8FF" .. label .. "|r")
        cb:SetScript("OnClick", function(self)
            OpulentMoonDB[key] = self:GetChecked() and true or false
            if applyNow then OM.ApplyLiveSettings() end
        end)
        return cb
    end

    local cbGlow     = makeCB("OpulentMoonCBGlow",     -56,  "Enable Starlight Halos",            "glowEnabled",     true)
    local cbPulse    = makeCB("OpulentMoonCBPulse",    -84,  "Animate Minimap Starlight Pulse",   "minimapPulse",    false)
    local cbPlates   = makeCB("OpulentMoonCBPlates",   -112, "Enable Lunar-Themed Nameplates",    "skinNameplates",  false)
    local cbFonts    = makeCB("OpulentMoonCBFonts",    -140, "Enable Moon-Phase Fonts & Headers", "lunarFonts",      true)
    local cbClock    = makeCB("OpulentMoonCBClock",    -168, "Show Moon-Phase & Celestial Clock", "moonClockBadge",  true)
    local cbCrescent = makeCB("OpulentMoonCBCrescent", -196, "Crescent Moon Action Bar End-Caps", "crescentEndCaps", true)

    local slGlow = CreateFrame("Slider", "OpulentMoonSliderGlow", sf, "OptionsSliderTemplate")
    slGlow:SetPoint("TOPLEFT", sf, "TOPLEFT", 28, -248)
    slGlow:SetWidth(295)
    slGlow:SetMinMaxValues(0.2, 2.0)
    slGlow:SetValueStep(0.1)
    _G["OpulentMoonSliderGlowLow"]:SetText("20%")
    _G["OpulentMoonSliderGlowHigh"]:SetText("200%")
    slGlow:SetScript("OnValueChanged", function(self, val)
        val = math.floor(val * 10 + 0.5) / 10
        OpulentMoonDB.glowIntensity = val
        _G["OpulentMoonSliderGlowText"]:SetText(string.format("|cFF8EE6FFStarlight Halo Brightness: %d%%|r", val * 100))
        OM.ApplyLiveSettings()
    end)

    local slChat = CreateFrame("Slider", "OpulentMoonSliderChat", sf, "OptionsSliderTemplate")
    slChat:SetPoint("TOPLEFT", sf, "TOPLEFT", 28, -302)
    slChat:SetWidth(295)
    slChat:SetMinMaxValues(0.0, 1.0)
    slChat:SetValueStep(0.05)
    _G["OpulentMoonSliderChatLow"]:SetText("Clear")
    _G["OpulentMoonSliderChatHigh"]:SetText("Solid")
    slChat:SetScript("OnValueChanged", function(self, val)
        val = math.floor(val * 20 + 0.5) / 20
        OpulentMoonDB.chatBgAlpha = val
        _G["OpulentMoonSliderChatText"]:SetText(string.format("|cFF8EE6FFChat Midnight Backdrop: %d%%|r", val * 100))
        OM.ApplyLiveSettings()
    end)

    local resetBtn = CreateFrame("Button", nil, sf, "UIPanelButtonTemplate")
    resetBtn:SetSize(120, 24)
    resetBtn:SetPoint("BOTTOM", sf, "BOTTOM", 0, 16)
    resetBtn:SetText("Reset Defaults")
    resetBtn:SetScript("OnClick", function()
        for k, v in pairs(OM.DEFAULTS) do OpulentMoonDB[k] = v end
        sf:RefreshControls()
        OM.ApplyLiveSettings()
    end)

    sf.RefreshControls = function()
        cbGlow:SetChecked(OpulentMoonDB.glowEnabled)
        cbPulse:SetChecked(OpulentMoonDB.minimapPulse)
        cbPlates:SetChecked(OpulentMoonDB.skinNameplates)
        cbFonts:SetChecked(OpulentMoonDB.lunarFonts)
        cbClock:SetChecked(OpulentMoonDB.moonClockBadge)
        cbCrescent:SetChecked(OpulentMoonDB.crescentEndCaps)
        slGlow:SetValue(OpulentMoonDB.glowIntensity)
        slChat:SetValue(OpulentMoonDB.chatBgAlpha)
    end
    sf:SetScript("OnShow", sf.RefreshControls)
    settingsFrame = sf
    return sf
end

function OM.RefreshAllSkins()
    StyleAllUnitFrames()
    StyleActionBarsAndMinimap()
    StyleObjectiveTracker()
    StyleAllPanels()
    if PlayerFrame and PlayerFrame.UpdateMoonColors then PlayerFrame.UpdateMoonColors() end
    if TargetFrame and TargetFrame.UpdateMoonColors then TargetFrame.UpdateMoonColors() end
    if FocusFrame and FocusFrame.UpdateMoonColors then FocusFrame.UpdateMoonColors() end
    OM.ApplyLiveSettings()
end

SLASH_OPULENTMOON1 = "/moonui"
SlashCmdList["OPULENTMOON"] = function(msg)
    msg = string.lower(msg or "")
    if msg == "refresh" then OM.RefreshAllSkins(); print("|cFF8EE6FF[Opulent Moon UI]|r Refreshed!"); return
    elseif msg == "debug" then
        local focus = GetMouseFocus and GetMouseFocus() or (GetMouseFoci and GetMouseFoci()[1])
        print("|cFF8EE6FF[Opulent Moon Debug]|r Frame:", focus and (focus:GetName() or tostring(focus)) or "none")
        return
    end
    local sf = CreateSettingsWindow()
    if sf:IsShown() then sf:Hide() else sf:Show() end
end

local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:RegisterEvent("PLAYER_TARGET_CHANGED")
f:RegisterEvent("PLAYER_FOCUS_CHANGED")
f:RegisterEvent("QUEST_LOG_UPDATE")
f:RegisterEvent("QUEST_WATCH_UPDATE")
f:RegisterEvent("CHAT_MSG_WHISPER")
f:RegisterEvent("CHAT_MSG_BN_WHISPER")
f:RegisterEvent("TRADE_SKILL_SHOW")
f:RegisterEvent("UNIT_AURA")
f:RegisterEvent("UNIT_HEALTH")

f:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 == "OpulentMoonUI" then
            OpulentMoonDB = OpulentMoonDB or {}
            for k, v in pairs(OM.DEFAULTS) do if OpulentMoonDB[k] == nil then OpulentMoonDB[k] = v end end
        else OM.RefreshAllSkins() end
    elseif event == "PLAYER_ENTERING_WORLD" then
        CreateMoonClockBadge()
        OM.RefreshAllSkins()
        if C_Timer and C_Timer.After then C_Timer.After(1.5, OM.RefreshAllSkins) end
        if ToggleBackpack then hooksecurefunc("ToggleBackpack", StyleBagnonAll) end
        if OpenAllBags then hooksecurefunc("OpenAllBags", StyleBagnonAll) end
        if ToggleAllBags then hooksecurefunc("ToggleAllBags", StyleBagnonAll) end
        if ShowUIPanel then
            hooksecurefunc("ShowUIPanel", function(frame)
                if frame and frame ~= WorldMapFrame then HookAndSkinPanel(frame, 0.94, false) end
                OM.RefreshAllSkins()
            end)
        end
        print("|cFF8EE6FF[Opulent Moon UI v5.2]|r Loaded — Starlight Sapphire & Moon theme active!")
    elseif event == "CHAT_MSG_WHISPER" or event == "CHAT_MSG_BN_WHISPER" then
        if C_Timer and C_Timer.After then C_Timer.After(0.05, StyleWIMAll) else StyleWIMAll() end
    elseif event == "UNIT_HEALTH" then
        if arg1 == "player" and PlayerFrame and PlayerFrame.UpdateMoonColors then PlayerFrame.UpdateMoonColors()
        elseif arg1 == "target" and TargetFrame and TargetFrame.UpdateMoonColors then TargetFrame.UpdateMoonColors()
        elseif arg1 == "focus" and FocusFrame and FocusFrame.UpdateMoonColors then FocusFrame.UpdateMoonColors() end
    else OM.RefreshAllSkins() end
end)