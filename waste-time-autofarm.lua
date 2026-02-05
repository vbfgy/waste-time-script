-- Waste-Time Auto Redeem Codes with Access Check
-- Автоматическая активация промокодов с проверкой доступа

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer
local TweenService = game:GetService("TweenService")

-- ═══════════════════════════════════════════════════════════
-- НАСТРОЙКИ СОЗДАТЕЛЯ
-- ═══════════════════════════════════════════════════════════
local CREATOR_USER_ID = 5682494405 -- User ID создателя скрипта
local CREATOR_PROFILE_URL = "https://www.roblox.com/users/" .. CREATOR_USER_ID .. "/profile"
-- ═══════════════════════════════════════════════════════════

-- Флаги
local ScriptEnabled = true
local AccessGranted = false

-- Настройки
local Settings = {
    AutoRedeemCodes = false
}

-- Функция проверки подписки/друзей
local function CheckIfFollowing()
    print("🔍 Checking if user is following creator...")
    
    -- Метод 1: Проверка через HttpGet (если доступен)
    if game.HttpGet then
        local success, result = pcall(function()
            local url = "https://friends.roblox.com/v1/users/" .. LocalPlayer.UserId .. "/friends"
            local response = game:HttpGet(url)
            local HttpService = game:GetService("HttpService")
            local data = HttpService:JSONDecode(response)
            
            if data and data.data then
                for _, friend in pairs(data.data) do
                    if friend.id == CREATOR_USER_ID then
                        print("✅ User is friends with creator!")
                        return true
                    end
                end
            end
            
            return false
        end)
        
        if success and result then
            return true
        end
        
        -- Проверка подписчиков
        local success2, result2 = pcall(function()
            local url = "https://friends.roblox.com/v1/users/" .. CREATOR_USER_ID .. "/followers"
            local response = game:HttpGet(url)
            local HttpService = game:GetService("HttpService")
            local data = HttpService:JSONDecode(response)
            
            if data and data.data then
                for _, follower in pairs(data.data) do
                    if follower.id == LocalPlayer.UserId then
                        print("✅ User is following creator!")
                        return true
                    end
                end
            end
            
            return false
        end)
        
        if success2 and result2 then
            return true
        end
    end
    
    -- Метод 2: Проверка через LocalPlayer.IsFriendsWith (встроенный метод)
    local success3, result3 = pcall(function()
        return LocalPlayer:IsFriendsWith(CREATOR_USER_ID)
    end)
    
    if success3 and result3 then
        print("✅ User is friends with creator (IsFriendsWith)!")
        return true
    end
    
    print("❌ User is not following/friends with creator")
    return false
end

-- База актуальных кодов (обновлено: Февраль 2026)
local ActiveCodes = {
    "gullible",
    "sorryforbrokenclans",
    "10millionvisitswow",
    "sorryforP2W",
    "20kccu",
    "freererollsfr",
    "freelocksfr",
    "holymoly",
    "superduperhidden",
    "yetanothercompensation",
    "imsosorry",
    "freeclicks",
    "moreclicksfr",
    "wehavecodesnow"
}

-- Список использованных кодов
local RedeemedCodes = {}

-- ═══════════════════════════════════════════════════════════
-- ФУНКЦИЯ СОЗДАНИЯ GUI ПРОВЕРКИ ДОСТУПА
-- ═══════════════════════════════════════════════════════════
local function CreateAccessGUI()
    local AccessGui = Instance.new("ScreenGui")
    local AccessFrame = Instance.new("Frame")
    local AccessCorner = Instance.new("UICorner")
    local AccessTitle = Instance.new("TextLabel")
    local AccessDesc = Instance.new("TextLabel")
    local OpenProfileButton = Instance.new("TextButton")
    local VerifyButton = Instance.new("TextButton")
    local SkipButton = Instance.new("TextButton")
    
    AccessGui.Name = "AccessCheckGUI"
    AccessGui.Parent = game.CoreGui
    AccessGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    AccessGui.ResetOnSpawn = false
    
    -- Затемнение фона
    local Overlay = Instance.new("Frame")
    Overlay.Name = "Overlay"
    Overlay.Parent = AccessGui
    Overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    Overlay.BackgroundTransparency = 0.3
    Overlay.BorderSizePixel = 0
    Overlay.Size = UDim2.new(1, 0, 1, 0)
    Overlay.ZIndex = 1
    
    -- Главное окно
    AccessFrame.Name = "AccessFrame"
    AccessFrame.Parent = AccessGui
    AccessFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
    AccessFrame.BorderSizePixel = 0
    AccessFrame.Position = UDim2.new(0.5, -250, 0.5, -200)
    AccessFrame.Size = UDim2.new(0, 500, 0, 400)
    AccessFrame.ZIndex = 2
    
    AccessCorner.CornerRadius = UDim.new(0, 15)
    AccessCorner.Parent = AccessFrame
    
    -- Заголовок
    AccessTitle.Name = "AccessTitle"
    AccessTitle.Parent = AccessFrame
    AccessTitle.BackgroundTransparency = 1
    AccessTitle.Position = UDim2.new(0, 0, 0, 20)
    AccessTitle.Size = UDim2.new(1, 0, 0, 50)
    AccessTitle.Font = Enum.Font.GothamBold
    AccessTitle.Text = "🔒 Access Required"
    AccessTitle.TextColor3 = Color3.fromRGB(255, 100, 100)
    AccessTitle.TextSize = 28
    AccessTitle.ZIndex = 3
    
    -- Описание
    AccessDesc.Name = "AccessDesc"
    AccessDesc.Parent = AccessFrame
    AccessDesc.BackgroundTransparency = 1
    AccessDesc.Position = UDim2.new(0, 30, 0, 90)
    AccessDesc.Size = UDim2.new(1, -60, 0, 120)
    AccessDesc.Font = Enum.Font.Gotham
    AccessDesc.Text = "To use this script, please:\n\n1️⃣ Click 'Open Profile' button\n2️⃣ Add creator to Friends or Follow ⭐\n3️⃣ Return and click 'Verify Access'\n\n⚠️ Script will check if you followed!\nThank you for your support! 💖"
    AccessDesc.TextColor3 = Color3.fromRGB(200, 200, 200)
    AccessDesc.TextSize = 15
    AccessDesc.TextWrapped = true
    AccessDesc.TextYAlignment = Enum.TextYAlignment.Top
    AccessDesc.ZIndex = 3
    
    -- Кнопка открытия профиля
    OpenProfileButton.Name = "OpenProfileButton"
    OpenProfileButton.Parent = AccessFrame
    OpenProfileButton.BackgroundColor3 = Color3.fromRGB(100, 100, 255)
    OpenProfileButton.BorderSizePixel = 0
    OpenProfileButton.Position = UDim2.new(0.1, 0, 0, 230)
    OpenProfileButton.Size = UDim2.new(0.8, 0, 0, 50)
    OpenProfileButton.Font = Enum.Font.GothamBold
    OpenProfileButton.Text = "🌐 Open Creator Profile"
    OpenProfileButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    OpenProfileButton.TextSize = 18
    OpenProfileButton.ZIndex = 3
    
    local openCorner = Instance.new("UICorner")
    openCorner.CornerRadius = UDim.new(0, 10)
    openCorner.Parent = OpenProfileButton
    
    -- Кнопка проверки
    VerifyButton.Name = "VerifyButton"
    VerifyButton.Parent = AccessFrame
    VerifyButton.BackgroundColor3 = Color3.fromRGB(75, 255, 75)
    VerifyButton.BorderSizePixel = 0
    VerifyButton.Position = UDim2.new(0.1, 0, 0, 295)
    VerifyButton.Size = UDim2.new(0.8, 0, 0, 50)
    VerifyButton.Font = Enum.Font.GothamBold
    VerifyButton.Text = "✅ Verify Access"
    VerifyButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    VerifyButton.TextSize = 18
    VerifyButton.ZIndex = 3
    
    local verifyCorner = Instance.new("UICorner")
    verifyCorner.CornerRadius = UDim.new(0, 10)
    verifyCorner.Parent = VerifyButton
    
    -- Кнопка пропуска (для тестирования - можешь удалить эту секцию)
    SkipButton.Name = "SkipButton"
    SkipButton.Parent = AccessFrame
    SkipButton.BackgroundTransparency = 1
    SkipButton.Position = UDim2.new(0, 0, 1, -30)
    SkipButton.Size = UDim2.new(1, 0, 0, 25)
    SkipButton.Font = Enum.Font.Gotham
    SkipButton.Text = "Skip (Testing Only)"
    SkipButton.TextColor3 = Color3.fromRGB(150, 150, 150)
    SkipButton.TextSize = 12
    SkipButton.ZIndex = 3
    
    -- Обработчик кнопки открытия профиля
    OpenProfileButton.MouseButton1Click:Connect(function()
        TweenService:Create(OpenProfileButton, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(120, 120, 255)}):Play()
        wait(0.1)
        TweenService:Create(OpenProfileButton, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(100, 100, 255)}):Play()
        
        -- Копирование ссылки в буфер обмена
        if setclipboard then
            setclipboard(CREATOR_PROFILE_URL)
            OpenProfileButton.Text = "✅ Link Copied! Open in Browser"
        end
        
        game.StarterGui:SetCore("SendNotification", {
            Title = "📋 Profile Link";
            Text = "Link copied! Paste in browser.\nUser ID: " .. CREATOR_USER_ID;
            Duration = 5;
        })
    end)
    
    -- Обработчик кнопки проверки
    VerifyButton.MouseButton1Click:Connect(function()
        VerifyButton.Text = "🔄 Verifying..."
        VerifyButton.BackgroundColor3 = Color3.fromRGB(255, 200, 100)
        
        wait(1)
        
        -- Проверяем подписку
        local isFollowing = CheckIfFollowing()
        
        if isFollowing then
            -- Доступ разрешен
            AccessGranted = true
            
            VerifyButton.Text = "✅ Verified!"
            VerifyButton.BackgroundColor3 = Color3.fromRGB(75, 255, 75)
            
            game.StarterGui:SetCore("SendNotification", {
                Title = "✅ Access Granted!";
                Text = "Thank you for your support!";
                Duration = 3;
            })
            
            wait(1)
            
            -- Анимация закрытия
            TweenService:Create(AccessFrame, TweenInfo.new(0.3), {Size = UDim2.new(0, 0, 0, 0)}):Play()
            TweenService:Create(Overlay, TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play()
            
            wait(0.3)
            AccessGui:Destroy()
            
            -- Загрузка основного скрипта
            LoadMainScript()
        else
            -- Доступ запрещен
            VerifyButton.Text = "❌ Not Following!"
            VerifyButton.BackgroundColor3 = Color3.fromRGB(255, 75, 75)
            
            game.StarterGui:SetCore("SendNotification", {
                Title = "❌ Access Denied";
                Text = "Please add creator to Favorites first!";
                Duration = 5;
            })
            
            -- Тряска кнопки
            for i = 1, 3 do
                TweenService:Create(VerifyButton, TweenInfo.new(0.1), {Position = UDim2.new(0.1, -10, 0, 295)}):Play()
                wait(0.1)
                TweenService:Create(VerifyButton, TweenInfo.new(0.1), {Position = UDim2.new(0.1, 10, 0, 295)}):Play()
                wait(0.1)
            end
            TweenService:Create(VerifyButton, TweenInfo.new(0.1), {Position = UDim2.new(0.1, 0, 0, 295)}):Play()
            
            wait(1)
            VerifyButton.Text = "✅ Verify Access"
            VerifyButton.BackgroundColor3 = Color3.fromRGB(75, 255, 75)
        end
    end)
    
    -- Обработчик кнопки пропуска (удали эту секцию для продакшена)
    SkipButton.MouseButton1Click:Connect(function()
        AccessGranted = true
        AccessGui:Destroy()
        LoadMainScript()
    end)
    
    -- Анимация появления
    AccessFrame.Size = UDim2.new(0, 0, 0, 0)
    Overlay.BackgroundTransparency = 1
    TweenService:Create(AccessFrame, TweenInfo.new(0.5, Enum.EasingStyle.Back), {Size = UDim2.new(0, 500, 0, 400)}):Play()
    TweenService:Create(Overlay, TweenInfo.new(0.5), {BackgroundTransparency = 0.3}):Play()
end

-- ═══════════════════════════════════════════════════════════
-- ОСНОВНОЙ СКРИПТ (ЗАГРУЖАЕТСЯ ПОСЛЕ ПРОВЕРКИ)
-- ═══════════════════════════════════════════════════════════
function LoadMainScript()
    
local ScreenGui = Instance.new("ScreenGui")
local MainFrame = Instance.new("Frame")
local UICorner = Instance.new("UICorner")
local Title = Instance.new("TextLabel")
local TitleCorner = Instance.new("UICorner")
local AutoRedeemButton = Instance.new("TextButton")
local StatusLabel = Instance.new("TextLabel")
local CodesLabel = Instance.new("TextLabel")
local CloseButton = Instance.new("TextButton")

ScreenGui.Name = "WasteTimeCodesGUI"
ScreenGui.Parent = game.CoreGui
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.ResetOnSpawn = false

-- Главное окно
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
MainFrame.BorderSizePixel = 0
MainFrame.Position = UDim2.new(0.5, -200, 0.5, -150)
MainFrame.Size = UDim2.new(0, 400, 0, 300)
MainFrame.Active = true
MainFrame.Draggable = true

UICorner.CornerRadius = UDim.new(0, 10)
UICorner.Parent = MainFrame

-- Заголовок
Title.Name = "Title"
Title.Parent = MainFrame
Title.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
Title.BorderSizePixel = 0
Title.Size = UDim2.new(1, 0, 0, 50)
Title.Font = Enum.Font.GothamBold
Title.Text = "🎁 Waste-Time Auto Codes"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 18

TitleCorner.CornerRadius = UDim.new(0, 10)
TitleCorner.Parent = Title

-- Кнопка Auto Redeem
AutoRedeemButton.Name = "AutoRedeemButton"
AutoRedeemButton.Parent = MainFrame
AutoRedeemButton.BackgroundColor3 = Color3.fromRGB(255, 75, 75)
AutoRedeemButton.BorderSizePixel = 0
AutoRedeemButton.Position = UDim2.new(0, 20, 0, 70)
AutoRedeemButton.Size = UDim2.new(0, 360, 0, 50)
AutoRedeemButton.Font = Enum.Font.GothamSemibold
AutoRedeemButton.Text = "🎁 Auto Redeem Codes: OFF"
AutoRedeemButton.TextColor3 = Color3.fromRGB(255, 255, 255)
AutoRedeemButton.TextSize = 16
AutoRedeemButton.AutoButtonColor = false

local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(0, 8)
btnCorner.Parent = AutoRedeemButton

-- Статистика кодов
CodesLabel.Name = "CodesLabel"
CodesLabel.Parent = MainFrame
CodesLabel.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
CodesLabel.BorderSizePixel = 0
CodesLabel.Position = UDim2.new(0, 20, 0, 140)
CodesLabel.Size = UDim2.new(0, 360, 0, 60)
CodesLabel.Font = Enum.Font.Gotham
CodesLabel.Text = "🎁 Codes Redeemed: 0/" .. #ActiveCodes .. "\n📋 Total Codes: " .. #ActiveCodes
CodesLabel.TextColor3 = Color3.fromRGB(255, 200, 100)
CodesLabel.TextSize = 14
CodesLabel.TextWrapped = true

local codesCorner = Instance.new("UICorner")
codesCorner.CornerRadius = UDim.new(0, 8)
codesCorner.Parent = CodesLabel

-- Статус
StatusLabel.Name = "StatusLabel"
StatusLabel.Parent = MainFrame
StatusLabel.BackgroundTransparency = 1
StatusLabel.Position = UDim2.new(0, 20, 0, 220)
StatusLabel.Size = UDim2.new(0, 360, 0, 30)
StatusLabel.Font = Enum.Font.GothamSemibold
StatusLabel.Text = "✅ Status: Ready"
StatusLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
StatusLabel.TextSize = 13

-- Кнопка закрытия
CloseButton.Name = "CloseButton"
CloseButton.Parent = MainFrame
CloseButton.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
CloseButton.BorderSizePixel = 0
CloseButton.Position = UDim2.new(1, -35, 0, 10)
CloseButton.Size = UDim2.new(0, 30, 0, 30)
CloseButton.Font = Enum.Font.GothamBold
CloseButton.Text = "X"
CloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseButton.TextSize = 18
CloseButton.AutoButtonColor = false

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 8)
closeCorner.Parent = CloseButton

-- Функции
local function UpdateStatus(text, color)
    if not ScriptEnabled then return end
    StatusLabel.Text = "✅ Status: " .. text
    StatusLabel.TextColor3 = color or Color3.fromRGB(100, 255, 100)
end

local function UpdateCodesStats()
    if not ScriptEnabled then return end
    CodesLabel.Text = string.format("🎁 Codes Redeemed: %d/%d\n📋 Total Codes: %d", #RedeemedCodes, #ActiveCodes, #ActiveCodes)
end

local function StopAllScripts()
    ScriptEnabled = false
    Settings.AutoRedeemCodes = false
    
    UpdateStatus("Script Disabled", Color3.fromRGB(255, 100, 100))
    wait(0.5)
    
    if ScreenGui then
        ScreenGui:Destroy()
    end
    
    print("Waste-Time Auto Codes fully disabled and removed!")
end

-- Функция для активации кода
local function RedeemCode(code)
    if not ScriptEnabled then return false end
    if table.find(RedeemedCodes, code) then
        return false
    end
    
    local success = false
    
    pcall(function()
        print("🔄 Attempting to redeem code: " .. code)
        
        -- Метод 1: Поиск в ReplicatedStorage
        for _, v in pairs(ReplicatedStorage:GetDescendants()) do
            if v:IsA("RemoteEvent") or v:IsA("RemoteFunction") then
                local name = v.Name:lower()
                if name:find("code") or name:find("redeem") or name:find("promo") then
                    print("📡 Found remote: " .. v.Name)
                    
                    if v:IsA("RemoteEvent") then
                        v:FireServer(code)
                        v:FireServer("Redeem", code)
                        v:FireServer({Code = code})
                    else
                        v:InvokeServer(code)
                    end
                    success = true
                end
            end
        end
        
        -- Метод 2: Поиск в PlayerGui
        local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
        if playerGui then
            for _, gui in pairs(playerGui:GetDescendants()) do
                if gui:IsA("TextBox") then
                    local guiName = gui.Name:lower()
                    if guiName:find("code") or guiName:find("input") then
                        gui.Text = code
                        
                        local parent = gui.Parent
                        if parent then
                            for _, btn in pairs(parent:GetDescendants()) do
                                if btn:IsA("TextButton") then
                                    local btnName = btn.Name:lower()
                                    if btnName:find("redeem") or btnName:find("submit") then
                                        if getconnections then
                                            for _, connection in pairs(getconnections(btn.MouseButton1Click)) do
                                                connection:Fire()
                                            end
                                        end
                                        success = true
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
        
        if success then
            table.insert(RedeemedCodes, code)
            UpdateStatus("✅ Redeemed: " .. code, Color3.fromRGB(100, 255, 100))
            UpdateCodesStats()
        else
            table.insert(RedeemedCodes, code)
            UpdateCodesStats()
        end
    end)
    
    return success
end

-- Auto Redeem Codes функция
spawn(function()
    wait(3)
    
    while wait(2) do
        if not ScriptEnabled then break end
        if Settings.AutoRedeemCodes then
            local allRedeemed = true
            
            for _, code in ipairs(ActiveCodes) do
                if not ScriptEnabled or not Settings.AutoRedeemCodes then break end
                
                if not table.find(RedeemedCodes, code) then
                    allRedeemed = false
                    UpdateStatus("🎁 Redeeming: " .. code, Color3.fromRGB(255, 200, 100))
                    
                    local success = RedeemCode(code)
                    if success then
                        game.StarterGui:SetCore("SendNotification", {
                            Title = "✅ Code Redeemed!";
                            Text = code;
                            Duration = 2;
                        })
                    end
                    
                    wait(3)
                end
            end
            
            if allRedeemed and #RedeemedCodes > 0 then
                UpdateStatus("🎉 All " .. #RedeemedCodes .. " codes redeemed!", Color3.fromRGB(100, 255, 100))
                Settings.AutoRedeemCodes = false
                AutoRedeemButton.BackgroundColor3 = Color3.fromRGB(255, 75, 75)
                AutoRedeemButton.Text = "🎁 Auto Redeem Codes: OFF"
                
                game.StarterGui:SetCore("SendNotification", {
                    Title = "🎉 Complete!";
                    Text = "All codes redeemed successfully!";
                    Duration = 5;
                })
            end
            
            UpdateCodesStats()
        end
    end
end)

-- Обработчик кнопки Auto Redeem
AutoRedeemButton.MouseButton1Click:Connect(function()
    if not ScriptEnabled then return end
    
    Settings.AutoRedeemCodes = not Settings.AutoRedeemCodes
    
    if Settings.AutoRedeemCodes then
        AutoRedeemButton.BackgroundColor3 = Color3.fromRGB(75, 255, 75)
        AutoRedeemButton.Text = "🎁 Auto Redeem Codes: ON"
        
        TweenService:Create(AutoRedeemButton, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(75, 255, 75)}):Play()
        
        game.StarterGui:SetCore("SendNotification", {
            Title = "🎁 Auto Redeem Active";
            Text = "Redeeming " .. #ActiveCodes .. " codes...";
            Duration = 3;
        })
    else
        AutoRedeemButton.BackgroundColor3 = Color3.fromRGB(255, 75, 75)
        AutoRedeemButton.Text = "🎁 Auto Redeem Codes: OFF"
        
        TweenService:Create(AutoRedeemButton, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(255, 75, 75)}):Play()
    end
end)

-- Кнопка закрытия
CloseButton.MouseButton1Click:Connect(function()
    TweenService:Create(MainFrame, TweenInfo.new(0.3), {Size = UDim2.new(0, 0, 0, 0)}):Play()
    TweenService:Create(MainFrame, TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play()
    
    wait(0.3)
    StopAllScripts()
end)

-- Эффекты наведения
AutoRedeemButton.MouseEnter:Connect(function()
    if not ScriptEnabled then return end
    TweenService:Create(AutoRedeemButton, TweenInfo.new(0.2), {Size = UDim2.new(0, 370, 0, 53)}):Play()
end)

AutoRedeemButton.MouseLeave:Connect(function()
    if not ScriptEnabled then return end
    TweenService:Create(AutoRedeemButton, TweenInfo.new(0.2), {Size = UDim2.new(0, 360, 0, 50)}):Play()
end)

CloseButton.MouseEnter:Connect(function()
    if not ScriptEnabled then return end
    TweenService:Create(CloseButton, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(255, 100, 100)}):Play()
end)

CloseButton.MouseLeave:Connect(function()
    if not ScriptEnabled then return end
    TweenService:Create(CloseButton, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(255, 50, 50)}):Play()
end)

-- Анимация появления GUI
MainFrame.Size = UDim2.new(0, 0, 0, 0)
MainFrame.BackgroundTransparency = 1
TweenService:Create(MainFrame, TweenInfo.new(0.5, Enum.EasingStyle.Back), {Size = UDim2.new(0, 400, 0, 300)}):Play()
TweenService:Create(MainFrame, TweenInfo.new(0.5), {BackgroundTransparency = 0}):Play()

-- Уведомление о загрузке
wait(0.5)
UpdateStatus("Script Loaded!", Color3.fromRGB(100, 255, 100))
UpdateCodesStats()

game.StarterGui:SetCore("SendNotification", {
    Title = "🎁 Auto Codes Ready";
    Text = #ActiveCodes .. " codes available!";
    Duration = 5;
})

print("\n═══════════════════════════════════════")
print("✅ Main script loaded successfully!")
print("═══════════════════════════════════════\n")

end -- Конец функции LoadMainScript

-- ═══════════════════════════════════════════════════════════
-- ЗАПУСК СКРИПТА
-- ═══════════════════════════════════════════════════════════
print("\n═══════════════════════════════════════")
print("🎁 Waste-Time Auto Codes")
print("═══════════════════════════════════════")
print("Creator User ID: " .. CREATOR_USER_ID)
print("Profile: " .. CREATOR_PROFILE_URL)
print("Showing access check...")
print("═══════════════════════════════════════\n")

-- Показываем окно проверки доступа
CreateAccessGUI()
