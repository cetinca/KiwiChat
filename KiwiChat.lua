-- Create the KiwiChat main UI frame (Inheriting backdrop layout for classic engines)
local alertFrame = CreateFrame("Button", "KiwiChatAlertFrame", UIParent, "BackdropTemplate")
alertFrame:SetSize(140, 45)
alertFrame:SetPoint("CENTER", 400, 300) -- Standard position, slightly above center

-- Style the frame with a distinct background and border
alertFrame:SetBackdrop({
    bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 14,
    insets = { left = 3, right = 3, top = 3, bottom = 3 }
})

-- Create the alert text inside the frame
local alertText = alertFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
alertText:SetPoint("CENTER", 0, 0)

-- Tracks the current active alert state ("Whisper", "Group", "Guild", or nil)
local currentAlertType = nil

-- Variables used for the blink animation system
local blinkTime = 0
local blinkDuration = 1.2 -- Increased to 1.2 for a slower, smoother pulse animation
local isFadingOut = true

-- Function to set the alert UI state dynamically
local function SetAlertState(alertType)
    currentAlertType = alertType
    blinkTime = 0 -- Reset animation timer
    
    -- High contrast theme: Vivid Yellow Background with rich Blue borders/text
    if alertType == "Whisper" then
        alertText:SetText("Whisper!")
        alertText:SetTextColor(0, 0.44, 0.87) -- Bright Royal Blue Text
        alertFrame:SetBackdropColor(1, 0.86, 0, 0.95) -- Strong Yellow Background
        alertFrame:SetBackdropBorderColor(0, 0.44, 0.87, 1) -- Royal Blue Border
        alertFrame:Show()
    elseif alertType == "Group" then
        alertText:SetText("Group!")
        alertText:SetTextColor(0, 0.35, 0.95) -- Deep Cobalt Blue Text
        alertFrame:SetBackdropColor(1, 0.86, 0, 0.95) -- Strong Yellow Background
        alertFrame:SetBackdropBorderColor(0, 0.35, 0.95, 1) -- Deep Cobalt Blue Border
        alertFrame:Show()
    elseif alertType == "Guild" then
        alertText:SetText("Guild!")
        alertText:SetTextColor(0, 0.75, 1) -- Electric/Cyan Blue Text
        alertFrame:SetBackdropColor(0.95, 0.8, 0, 0.95) -- Deep Gold/Yellow Background
        alertFrame:SetBackdropBorderColor(0, 0.75, 1, 1) -- Electric Blue Border
        alertFrame:Show()
    else
        alertFrame:Hide()
    end
end

-- BLINK ANIMATION ENGINE
-- Smoothly fades the frame alpha up and down to create a blinking effect
alertFrame:HookScript("OnUpdate", function(self, elapsed)
    if not currentAlertType then return end
    
    blinkTime = blinkTime + elapsed
    if blinkTime >= blinkDuration then
        blinkTime = 0
        isFadingOut = not isFadingOut -- Reverse the animation loop direction
    end
    
    -- Calculate alpha percentage based on time passed
    local progress = blinkTime / blinkDuration
    local alphaValue
    
    if isFadingOut then
        alphaValue = 1.0 - (progress * 0.6) -- Fades down to 40% visibility
    else
        alphaValue = 0.4 + (progress * 0.6) -- Fades back up to 100% visibility
    end
    
    -- Apply the alpha directly to the visual frame elements
    self:SetAlpha(alphaValue)
end)

-- Make the frame draggable using a Right-Click so you don't accidentally close it while moving
alertFrame:SetMovable(true)
alertFrame:EnableMouse(true)
alertFrame:RegisterForDrag("RightButton")
alertFrame:SetScript("OnDragStart", alertFrame.StartMoving)
alertFrame:SetScript("OnDragStop", alertFrame.StopMovingOrSizing)

-- Hide by default
alertFrame:Hide()

-- Manually close the frame when Left-Clicked directly
alertFrame:RegisterForClicks("LeftButtonUp")
alertFrame:SetScript("OnClick", function(self, button)
    if button == "LeftButton" then
        SetAlertState(nil)
    end
end)

-- Register events for Whisper alerts
alertFrame:RegisterEvent("CHAT_MSG_WHISPER")
alertFrame:RegisterEvent("CHAT_MSG_BN_WHISPER")

-- Register events for Group alerts (Party, Raid, and BG / Instance)
alertFrame:RegisterEvent("CHAT_MSG_PARTY")
alertFrame:RegisterEvent("CHAT_MSG_PARTY_LEADER")
alertFrame:RegisterEvent("CHAT_MSG_RAID")
alertFrame:RegisterEvent("CHAT_MSG_RAID_LEADER")
alertFrame:RegisterEvent("CHAT_MSG_RAID_WARNING")
alertFrame:RegisterEvent("CHAT_MSG_INSTANCE_CHAT")
alertFrame:RegisterEvent("CHAT_MSG_INSTANCE_CHAT_LEADER")

-- Register events for Guild alerts
alertFrame:RegisterEvent("CHAT_MSG_GUILD")
alertFrame:RegisterEvent("CHAT_MSG_OFFICER")
alertFrame:RegisterEvent("CHAT_MSG_GUILD_ACHIEVEMENT")

-- Handle incoming event alerts
alertFrame:SetScript("OnEvent", function(self, event, msg, sender, ...)
    -- Ignore messages sent by your own character
    if sender then
        local myName = UnitName("player")
        local cleanSender = Ambiguate and Ambiguate(sender, "short") or sender:match("^([^-]+)")
        if myName and cleanSender == myName then
            return
        end
    end

    if event == "CHAT_MSG_WHISPER" or event == "CHAT_MSG_BN_WHISPER" then
        SetAlertState("Whisper")
    elseif event == "CHAT_MSG_PARTY" or event == "CHAT_MSG_PARTY_LEADER"
        or event == "CHAT_MSG_RAID" or event == "CHAT_MSG_RAID_LEADER"
        or event == "CHAT_MSG_RAID_WARNING" or event == "CHAT_MSG_INSTANCE_CHAT"
        or event == "CHAT_MSG_INSTANCE_CHAT_LEADER" then
        -- Only show Group alert if in a party/raid/BG and a Whisper alert isn't active
        if (IsInGroup() or IsInRaid()) and currentAlertType ~= "Whisper" then
            SetAlertState("Group")
        end
    elseif event == "CHAT_MSG_GUILD" or event == "CHAT_MSG_OFFICER" or event == "CHAT_MSG_GUILD_ACHIEVEMENT" then
        -- Only show Guild alert if a Whisper or Group alert isn't already active
        if currentAlertType ~= "Whisper" and currentAlertType ~= "Group" then
            SetAlertState("Guild")
        end
    end
end)

-- GLOBAL MOUSE CLICK SENSOR
-- Tracks whenever you click anywhere on screen to see if your mouse is inside the chat area
local mouseWatcher = CreateFrame("Frame")
mouseWatcher:SetScript("OnUpdate", function(self)
    if not currentAlertType then return end

    if IsMouseButtonDown("LeftButton") then
        if ChatFrame1:IsMouseOver() or (GeneralDockManager and GeneralDockManager:IsMouseOver()) then
            SetAlertState(nil)
        end
    end
end)

-- TEST SLASH COMMANDS
SLASH_KIWICHAT1 = "/kiwichat"
SlashCmdList["KIWICHAT"] = function(msg)
    local arg = strtrim(msg or ""):lower()

    if arg == "group" then
        SetAlertState("Group")
        print("|cFF44FF44KiwiChat:|r Testing |cFFFFD100Group!|r alert.")
    elseif arg == "whisper" then
        SetAlertState("Whisper")
        print("|cFF44FF44KiwiChat:|r Testing |cFFFFD100Whisper!|r alert.")
    elseif arg == "guild" then
        SetAlertState("Guild")
        print("|cFF44FF44KiwiChat:|r Testing |cFFFFD100Guild!|r alert.")
    elseif arg == "hide" or arg == "clear" then
        SetAlertState(nil)
        print("|cFF44FF44KiwiChat:|r Alert cleared.")
    else
        print("|cFF44FF44KiwiChat Test Commands:|r")
        print("  |cFFFFD100/kiwichat group|r - Trigger the Group alert")
        print("  |cFFFFD100/kiwichat whisper|r - Trigger the Whisper alert")
        print("  |cFFFFD100/kiwichat guild|r - Trigger the Guild alert")
        print("  |cFFFFD100/kiwichat hide|r - Hide any active alert")
    end
end
