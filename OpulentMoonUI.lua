local ADDON_NAME = "OpulentMoonUI"
OpulentMoon = {}
local OM = OpulentMoon

OM.DEFAULTS = {
    glowEnabled = true,
    glowIntensity = 1.25,
    chatBgAlpha = 0.88,
    minimapPulse = true,
    skinNameplates = true,
    lunarFonts = true,
    moonClockBadge = true,
    crescentEndCaps = true,
}

OM.MOON = {
    SILVER       = { 0.82, 0.92, 1.00 },
    PLATINUM     = { 0.95, 0.98, 1.00 },
    MIDNIGHT     = { 0.03, 0.12, 0.28 },
    TWILIGHT     = { 0.24, 0.62, 0.98 },
    CELESTIAL    = { 0.36, 0.84, 1.00 },
    AURORA_MINT  = { 0.45, 0.92, 1.00 },
    ECLIPSE_ROSE = { 0.92, 0.36, 0.58 },
    MOON_MIST    = { 0.72, 0.88, 1.00 },
}

-- Place Highcrest.ttf in D:\World of Warcraft\_forever_\Fonts\Highcrest.ttf
OM.TITLE_FONT    = "Fonts\\SKURRI.TTF"
OM.HEADER_FONT   = "Fonts\\SKURRI.TTF"
OM.FALLBACK_FONT = "Fonts\\MORPHEUS.TTF"
OM.allHalos = {}
OM.chatBackdrops = {}
OM.moonClockFrame = nil
OM.crescentCaps = {}
OM.origGlobalFonts = {}
OM.origChatFonts = {}
OM.styledFonts = {}

local resolvedFontCache = nil

function OM.GetActiveFont()
    if resolvedFontCache then return resolvedFontCache end
    local probe = UIParent and UIParent:CreateFontString(nil, "OVERLAY")
    if not probe then
        return OM.FALLBACK_FONT
    end
    local ok = pcall(probe.SetFont, probe, OM.TITLE_FONT, 12, "")
    local applied = ok and probe:GetFont()
    if not applied then
        pcall(probe.SetFont, probe, OM.FALLBACK_FONT, 12, "")
    end
    pcall(probe.SetText, probe, "")
    probe:Hide()
    if applied then
        resolvedFontCache = OM.TITLE_FONT
        return resolvedFontCache
    end
    return OM.FALLBACK_FONT
end

local GLOBAL_LUNAR_FONTS = {
    "GameFontNormal", "GameFontNormalSmall", "GameFontNormalLarge", "GameFontNormalHuge",
    "GameFontNormalMed1", "GameFontNormalMed2", "GameFontNormalMed3",
    "GameFontHighlight", "GameFontHighlightSmall", "GameFontHighlightLarge", "GameFontHighlightMedium",
    "GameFontDisable", "GameFontDisableSmall", "GameFontDisableLarge",
    "GameFontWhite", "GameFontWhiteSmall", "GameFontBlack", "GameFontBlackSmall",
    "GameFontGreen", "GameFontGreenSmall", "GameFontGreenLarge",
    "GameFontRed", "GameFontRedSmall", "GameFontRedLarge",
    "SystemFont_Tiny", "SystemFont_Small", "SystemFont_Small2",
    "SystemFont_Med1", "SystemFont_Med2", "SystemFont_Med3",
    "SystemFont_Large", "SystemFont_Huge1", "SystemFont_Huge2",
    "SystemFont_Shadow_Small", "SystemFont_Shadow_Small2",
    "SystemFont_Shadow_Med1", "SystemFont_Shadow_Med2", "SystemFont_Shadow_Med3",
    "SystemFont_Shadow_Large", "SystemFont_Shadow_Large2", "SystemFont_Shadow_Huge1",
    "SystemFont_Outline_Small", "SystemFont_Outline", "SystemFont_OutlineThick_Huge2",
    "NumberFontNormal", "NumberFontNormalSmall", "NumberFontNormalSmallGray", "NumberFontNormalLarge", "NumberFontNormalHuge",
    "ObjectiveFont", "ObjectiveTrackerLineFont", "ObjectiveTrackerHeaderFont",
    "ObjectiveTrackerFont12", "ObjectiveTrackerFont13", "ObjectiveTrackerFont14", "ObjectiveTrackerFont15",
    "ObjectiveTrackerFont16", "ObjectiveTrackerFont17", "ObjectiveTrackerFont18", "ObjectiveTrackerFont19",
    "ObjectiveTrackerFont20", "ObjectiveTrackerFont21", "ObjectiveTrackerFont22",
    "QuestFont", "QuestFontNormalSmall", "QuestFontHighlight", "QuestFontNormalLarge",
    "QuestFont_Large", "QuestFont_Huge", "QuestFont_Shadow_Huge", "QuestFont_Super_Huge",
    "QuestTitleFont", "QuestTitleFontBlackShadow", "QuestMapRewardsFont",
    "GameTooltipHeaderText", "GameTooltipText", "GameTooltipTextSmall",
    "FriendsFont_Normal", "FriendsFont_Small", "FriendsFont_Large", "FriendsFont_UserText",
    "ChatFontNormal", "ChatFontSmall", "InvoiceFont_Med", "InvoiceFont_Small", "MailFont_Large",
    "AchievementFont_Small", "ReputationDetailFont", "SpellFont_Small",
    "CoreAbilityFont", "DestinyFontLarge", "DestinyFontHuge", "Fancy12Font", "Fancy14Font", "Fancy16Font", "Fancy22Font"
}

function OM.ApplyChatFonts(enable)
    local activeFont = OM.GetActiveFont()
    local count = NUM_CHAT_WINDOWS or 10
    for i = 1, count do
        local cf = _G["ChatFrame" .. i]
        if cf and cf.GetFont and cf.SetFont then
            if not OM.origChatFonts[i] then
                local f, s, fl = cf:GetFont()
                if f then OM.origChatFonts[i] = { f, s, fl } end
            end
            local orig = OM.origChatFonts[i]
            local _, curSize, curFlags = cf:GetFont()
            local size = curSize or (orig and orig[2]) or 14
            if enable then
                pcall(cf.SetFont, cf, activeFont, size, (curFlags and curFlags ~= "") and curFlags or "OUTLINE")
            elseif orig then
                pcall(cf.SetFont, cf, orig[1], size, orig[3] or "")
            end
        end

        local eb = _G["ChatFrame" .. i .. "EditBox"]
        if eb and eb.GetFont and eb.SetFont then
            local key = "eb" .. i
            if not OM.origChatFonts[key] then
                local f, s, fl = eb:GetFont()
                if f then OM.origChatFonts[key] = { f, s, fl } end
            end
            local orig = OM.origChatFonts[key]
            local _, curSize = eb:GetFont()
            local size = curSize or (orig and orig[2]) or 14
            if enable then
                pcall(eb.SetFont, eb, activeFont, size, "OUTLINE")
                if eb.header and eb.header.SetFont then
                    pcall(eb.header.SetFont, eb.header, activeFont, size, "OUTLINE")
                end
            elseif orig then
                pcall(eb.SetFont, eb, orig[1], orig[2], orig[3] or "")
                if eb.header and eb.header.SetFont then
                    pcall(eb.header.SetFont, eb.header, orig[1], orig[2], orig[3] or "")
                end
            end
        end
    end

    if not OM.chatFontHooked and FCF_SetChatWindowFontSize then
        OM.chatFontHooked = true
        hooksecurefunc("FCF_SetChatWindowFontSize", function()
            if OpulentMoonDB and OpulentMoonDB.lunarFonts then
                OM.ApplyChatFonts(true)
            end
        end)
    end
end

function OM.ApplyGlobalLunarFonts(enable)
    local activeFont = OM.GetActiveFont()
    for _, fontName in ipairs(GLOBAL_LUNAR_FONTS) do
        local fontObj = _G[fontName]
        if fontObj and fontObj.GetFont and fontObj.SetFont then
            if not OM.origGlobalFonts[fontName] then
                local f, s, fl = fontObj:GetFont()
                if f then
                    OM.origGlobalFonts[fontName] = { f, s, fl }
                end
            end
            local orig = OM.origGlobalFonts[fontName]
            if orig then
                if enable then
                    local baseSize = orig[2] or 12
                    local newSize = math.max(11, baseSize)
                    local flags = orig[3] or ""
                    local isHeaderOrLarge = string.find(fontName, "Large") or string.find(fontName, "Huge") or string.find(fontName, "Title") or string.find(fontName, "Number") or string.find(fontName, "Outline") or string.find(fontName, "Header")
                    if not isHeaderOrLarge then
                        flags = string.gsub(flags, "THICKOUTLINE", "")
                        flags = string.gsub(flags, "OUTLINE", "")
                        flags = string.gsub(flags, "^,+", "")
                        flags = string.gsub(flags, ",+$", "")
                    elseif not string.find(flags, "OUTLINE") and not string.find(fontName, "Black") then
                        flags = (flags == "") and "OUTLINE" or (flags .. ",OUTLINE")
                    end
                    pcall(fontObj.SetFont, fontObj, activeFont, newSize, flags)
                else
                    pcall(fontObj.SetFont, fontObj, orig[1], orig[2], orig[3] or "")
                end
            end
        end
    end
    OM.ApplyChatFonts(enable)
end

function OM.CheckAddOnLoaded(name)
    if C_AddOns and C_AddOns.IsAddOnLoaded then return C_AddOns.IsAddOnLoaded(name) end
    if IsAddOnLoaded then return IsAddOnLoaded(name) end
    return false
end

function OM.GetMoonUnitColors(unit)
    local M = OM.MOON
    if UnitIsPlayer(unit) then
        local _, class = UnitClass(unit)
        local c = {
            PRIEST = { bar = {0.58,0.88,1.00}, glow = {0.72,0.94,1.00} },
            SHAMAN = { bar = {0.22,0.72,1.00}, glow = {0.36,0.86,1.00} },
            DRUID  = { bar = {0.32,0.76,0.96}, glow = {0.46,0.88,1.00} },
            MAGE   = { bar = {0.42,0.80,1.00}, glow = {0.58,0.90,1.00} },
            PALADIN= { bar = {0.64,0.84,1.00}, glow = {0.82,0.94,1.00} },
            WARLOCK= { bar = {0.38,0.58,0.98}, glow = {0.52,0.74,1.00} },
            HUNTER = { bar = {0.34,0.84,0.92}, glow = {0.48,0.92,1.00} },
            ROGUE  = { bar = {0.54,0.78,0.98}, glow = {0.68,0.88,1.00} },
            WARRIOR= { bar = {0.46,0.72,0.96}, glow = {0.64,0.86,1.00} },
            DEATHKNIGHT = { bar = {0.28,0.68,0.96}, glow = {0.44,0.84,1.00} },
            MONK   = { bar = {0.36,0.88,0.94}, glow = {0.50,0.96,1.00} },
            DEMONHUNTER = { bar = {0.44,0.64,0.98}, glow = {0.60,0.78,1.00} },
            EVOKER = { bar = {0.26,0.78,0.94}, glow = {0.40,0.90,1.00} },
        }
        if class and c[class] then return c[class] end
    end
    local r = UnitReaction(unit, "player")
    if r then
        if r >= 5 then return { bar = M.AURORA_MINT, glow = M.AURORA_MINT }
        elseif r == 4 then return { bar = M.MOON_MIST, glow = M.MOON_MIST }
        else return { bar = M.ECLIPSE_ROSE, glow = M.ECLIPSE_ROSE } end
    end
    return { bar = M.CELESTIAL, glow = M.TWILIGHT }
end

function OM.DesaturateAndTint(tex, r, g, b, a)
    if not tex or not tex.SetVertexColor then return end
    local tname = tex:GetName() or ""
    if string.find(tname, "Portrait") then return end
    if tex.SetDesaturated then tex:SetDesaturated(true) end
    tex:SetVertexColor(r or OM.MOON.SILVER[1], g or OM.MOON.SILVER[2], b or OM.MOON.SILVER[3], a or 1.0)
end

function OM.TintAllTexturesRecursive(frame, r, g, b, depth)
    if not frame or type(frame) ~= "table" or (depth and depth > 4) then return end
    if frame.IsObjectType and frame:IsObjectType("Texture") then
        OM.DesaturateAndTint(frame, r, g, b)
        return
    end
    if not frame.GetRegions then return end
    depth = (depth or 0) + 1
    for _, region in ipairs({ frame:GetRegions() }) do
        if region:IsObjectType("Texture") and region:GetDrawLayer() ~= "ARTWORK" then
            OM.DesaturateAndTint(region, r, g, b)
        end
    end
    if not frame.GetChildren then return end
    for _, child in ipairs({ frame:GetChildren() }) do
        local cname = child:GetName() or ""
        if not string.find(cname, "Item") and not string.find(cname, "Icon") and not string.find(cname, "Portrait") then
            OM.TintAllTexturesRecursive(child, r, g, b, depth)
        end
    end
end

function OM.AddStarHalo(parent, anchor, size, alpha, color, skipRegistry)
    if not parent or not anchor then return nil end
    local halo = parent:CreateTexture(nil, "BACKGROUND")
    halo:SetTexture("Interface\\Cooldown\\star4")
    halo:SetBlendMode("ADD")
    halo:SetSize(size, size)
    halo:SetPoint("CENTER", anchor, "CENTER", 0, 0)
    halo.baseAlpha = alpha or 0.45
    halo.baseColor = color
    halo:SetVertexColor(color[1], color[2], color[3], halo.baseAlpha)
    if not skipRegistry then table.insert(OM.allHalos, halo) end
    return halo
end

function OM.ApplyMoonBackdrop(frame, bgAlpha, edgeSize)
    if not frame then return end
    if BackdropTemplateMixin and not frame.SetBackdrop then Mixin(frame, BackdropTemplateMixin) end
    if not frame.SetBackdrop then return end
    frame:SetBackdrop({
        bgFile   = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        tile     = true, tileSize = 32, edgeSize = edgeSize or 18,
        insets   = { left = 4, right = 4, top = 4, bottom = 4 },
    })
    frame:SetBackdropColor(OM.MOON.MIDNIGHT[1], OM.MOON.MIDNIGHT[2], OM.MOON.MIDNIGHT[3], bgAlpha or 0.94)
    frame:SetBackdropBorderColor(OM.MOON.CELESTIAL[1], OM.MOON.CELESTIAL[2], OM.MOON.CELESTIAL[3], 1.0)
end

local function normalizeFontPath(path)
    return path and string.lower(string.gsub(path, "/", "\\")) or ""
end

local function applyTrackedFont(fontString, isHeader, size, flags)
    if not fontString or not fontString.GetFont or not fontString.SetFont then return false end
    local activeFont = OM.GetActiveFont()
    if not fontString.moonFontTracked then
        fontString.moonFontTracked = true
        local origFont, origSize, origFlags = fontString:GetFont()
        fontString.origFont, fontString.origSize, fontString.origFlags = origFont, origSize, origFlags
        fontString.targetSize = size or math.max(11, origSize or 12)
        fontString.targetFlags = flags or ""
        table.insert(OM.styledFonts, fontString)
    elseif size then
        fontString.targetSize = size
    end
    if flags ~= nil then
        fontString.targetFlags = flags
    end
    fontString.moonIsHeader = isHeader and true or false
    if not OpulentMoonDB or OpulentMoonDB.lunarFonts then
        local curFont, curSize, curFlags = fontString:GetFont()
        local wantSize = fontString.targetSize or 12
        local wantFlags = fontString.targetFlags or ""
        if normalizeFontPath(curFont) ~= normalizeFontPath(activeFont) or curSize ~= wantSize or (curFlags or "") ~= wantFlags then
            pcall(fontString.SetFont, fontString, activeFont, wantSize, wantFlags)
        end
        return true
    end
    return false
end

function OM.StyleLunarHeader(fontString, size, addCrescents)
    if not fontString then return end
    local firstTime = not fontString.moonFontTracked
    local _, origSize = fontString:GetFont()
    local targetSize = size or (firstTime and ((origSize and origSize + 1) or 14)) or fontString.targetSize or 14
    if applyTrackedFont(fontString, true, targetSize, "OUTLINE") then
        fontString:SetTextColor(OM.MOON.PLATINUM[1], OM.MOON.PLATINUM[2], OM.MOON.PLATINUM[3])
        fontString:SetShadowOffset(1, -1)
        fontString:SetShadowColor(0.02, 0.14, 0.32, 0.95)
    end
    if addCrescents and not fontString.moonPhaseOrnament then
        local p = fontString:GetParent()
        if p then
            local orn = p:CreateFontString(nil, "OVERLAY")
            pcall(orn.SetFont, orn, OM.HEADER_FONT, 10, "OUTLINE")
            orn:SetPoint("TOP", fontString, "BOTTOM", 0, -1)
            orn:SetText("|cFF7CE0FF)  ✦  (☾)  ✦  (|r")
            fontString.moonPhaseOrnament = orn
        end
    end
end

function OM.StyleLunarText(fontString, size, color, flags)
    if not fontString then return end
    if applyTrackedFont(fontString, false, size, flags or "") and color then
        fontString:SetTextColor(color[1], color[2], color[3])
    end
end

function OM.ApplyLiveSettings()
    if not OpulentMoonDB then return end
    local activeFont = OM.GetActiveFont()
    OM.ApplyGlobalLunarFonts(OpulentMoonDB.lunarFonts)

    for _, halo in ipairs(OM.allHalos) do
        if OpulentMoonDB.glowEnabled then
            halo:Show()
            local c = halo.baseColor or OM.MOON.CELESTIAL
            halo:SetVertexColor(c[1], c[2], c[3], math.min(1.0, (halo.baseAlpha or 0.35) * OpulentMoonDB.glowIntensity))
        else halo:Hide() end
    end
    for _, cbg in ipairs(OM.chatBackdrops) do
        cbg:SetBackdropColor(OM.MOON.MIDNIGHT[1], OM.MOON.MIDNIGHT[2], OM.MOON.MIDNIGHT[3], OpulentMoonDB.chatBgAlpha)
        cbg:SetBackdropBorderColor(OM.MOON.CELESTIAL[1], OM.MOON.CELESTIAL[2], OM.MOON.CELESTIAL[3], 1.0)
    end
    for _, fs in ipairs(OM.styledFonts) do
        if OpulentMoonDB.lunarFonts then
            pcall(fs.SetFont, fs, activeFont, fs.targetSize or (fs.moonIsHeader and 14 or 12), fs.targetFlags or (fs.moonIsHeader and "OUTLINE" or ""))
            if fs.moonIsHeader then
                fs:SetTextColor(OM.MOON.PLATINUM[1], OM.MOON.PLATINUM[2], OM.MOON.PLATINUM[3])
                if fs.moonPhaseOrnament then fs.moonPhaseOrnament:Show() end
            end
        else
            if fs.origFont then pcall(fs.SetFont, fs, fs.origFont, fs.origSize or 12, fs.origFlags or "") end
            if fs.moonPhaseOrnament then fs.moonPhaseOrnament:Hide() end
        end
    end
    if OM.moonClockFrame then
        if OpulentMoonDB.moonClockBadge then OM.moonClockFrame:Show() else OM.moonClockFrame:Hide() end
    end
    for _, capInfo in pairs(OM.crescentCaps) do
        if OpulentMoonDB.crescentEndCaps then
            capInfo.moonFrame:Show()
        else
            capInfo.moonFrame:Hide()
        end
    end
end

function OM.BuildCrescentEndCap(anchorButton, isRightSide)
    if not anchorButton then return end
    local key = isRightSide and "right" or "left"
    if OM.crescentCaps[key] then return end
    local M = OM.MOON

    local holder = CreateFrame("Frame", nil, UIParent)
    holder:SetSize(80, 80)
    holder:SetFrameStrata("MEDIUM")
    if isRightSide then
        holder:SetPoint("LEFT", anchorButton, "RIGHT", -6, 0)
    else
        holder:SetPoint("RIGHT", anchorButton, "LEFT", 6, 0)
    end

    OM.AddStarHalo(holder, holder, 90, 0.45, M.TWILIGHT)
    OM.AddStarHalo(holder, holder, 66, 0.42, M.CELESTIAL)

    local arcPoints = isRightSide and {
        { x = -8, y = 21,  size = 24, alpha = 0.85 },
        { x = 0,  y = 14,  size = 32, alpha = 0.95 },
        { x = 4,  y = 0,   size = 40, alpha = 1.00 },
        { x = 0,  y = -14, size = 32, alpha = 0.95 },
        { x = -8, y = -21, size = 24, alpha = 0.85 },
    } or {
        { x = 8,  y = 21,  size = 24, alpha = 0.85 },
        { x = 0,  y = 14,  size = 32, alpha = 0.95 },
        { x = -4, y = 0,   size = 40, alpha = 1.00 },
        { x = 0,  y = -14, size = 32, alpha = 0.95 },
        { x = 8,  y = -21, size = 24, alpha = 0.85 },
    }

    for _, pt in ipairs(arcPoints) do
        local core = holder:CreateTexture(nil, "ARTWORK")
        core:SetTexture("Interface\\Cooldown\\star4")
        core:SetBlendMode("ADD")
        core:SetSize(pt.size, pt.size)
        core:SetPoint("CENTER", holder, "CENTER", pt.x, pt.y)
        core:SetVertexColor(M.CELESTIAL[1], M.CELESTIAL[2], M.CELESTIAL[3], pt.alpha)
    end

    local sparkleCoords = isRightSide and {
        { x = -12, y = 24,  size = 18, phase = 0.0, speed = 2.6, col = M.PLATINUM },
        { x = 10,  y = 10,  size = 24, phase = 1.1, speed = 3.1, col = M.CELESTIAL },
        { x = 12,  y = -8,  size = 22, phase = 2.2, speed = 2.4, col = M.PLATINUM },
        { x = -10, y = -24, size = 18, phase = 3.4, speed = 2.9, col = M.CELESTIAL },
        { x = -4,  y = 3,   size = 16, phase = 4.5, speed = 3.5, col = M.SILVER },
    } or {
        { x = 12,  y = 24,  size = 18, phase = 0.4, speed = 2.6, col = M.PLATINUM },
        { x = -10, y = 10,  size = 24, phase = 1.5, speed = 3.1, col = M.CELESTIAL },
        { x = -12, y = -8,  size = 22, phase = 2.6, speed = 2.4, col = M.PLATINUM },
        { x = 10,  y = -24, size = 18, phase = 3.8, speed = 2.9, col = M.CELESTIAL },
        { x = 4,   y = 3,   size = 16, phase = 4.9, speed = 3.5, col = M.SILVER },
    }

    local sparkles = {}
    for _, sp in ipairs(sparkleCoords) do
        local sTex = holder:CreateTexture(nil, "OVERLAY")
        sTex:SetTexture("Interface\\Cooldown\\star4")
        sTex:SetBlendMode("ADD")
        sTex:SetSize(sp.size, sp.size)
        sTex:SetPoint("CENTER", holder, "CENTER", sp.x, sp.y)
        sTex:SetVertexColor(sp.col[1], sp.col[2], sp.col[3], 0.85)
        sTex.phase, sTex.speed, sTex.baseSize = sp.phase, sp.speed, sp.size
        table.insert(sparkles, sTex)
    end

    local t = 0
    holder:SetScript("OnUpdate", function(_, elapsed)
        t = t + elapsed
        for _, sTex in ipairs(sparkles) do
            local wave = 0.5 + 0.5 * math.sin(t * sTex.speed + sTex.phase)
            sTex:SetAlpha(0.25 + 0.75 * wave)
            local scale = 0.82 + 0.32 * wave
            sTex:SetSize(sTex.baseSize * scale, sTex.baseSize * scale)
        end
    end)

    OM.crescentCaps[key] = { moonFrame = holder }
    if not OpulentMoonDB or OpulentMoonDB.crescentEndCaps then holder:Show() else holder:Hide() end
end