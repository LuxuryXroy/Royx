-- ╔══════════════════════════════════════════════╗
-- ║       ULTRA FAST ATTACK  |  Fluent UI       ║
-- ║   Multi-Thread Spam + Switch Hub Theme      ║
-- ╚══════════════════════════════════════════════╝

local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
local SaveManager   = loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Addons/SaveManager.lua"))()
local InterfaceManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Addons/InterfaceManager.lua"))()

-- ══════════════════════════════════════════════
--                 WINDOW
-- ══════════════════════════════════════════════

Window = Fluent:CreateWindow({
    Title        = "Switch Hub",
    SubTitle     = "Blox Fruits",
    TabWidth     = 155,
    Theme        = "Darker",
    Acrylic      = true,
    Size         = UDim2.fromOffset(555, 320),
    MinimizeKey  = Enum.KeyCode.LeftControl,
})

-- ══════════════════════════════════════════════
--                  TABS
-- ══════════════════════════════════════════════

local Tabs = {
    Attack = Window:AddTab({ Title = "Attack",  Icon = "sword" }),
    Config = Window:AddTab({ Title = "Settings", Icon = "settings" }),
}

-- ══════════════════════════════════════════════
--           GLOBAL FLAGS
-- ══════════════════════════════════════════════

_G.AutoAttack   = false
_G.AttackRange  = 60
_G.AttackThreads = 10          -- số luồng song song
_G.AttackDelay   = 0           -- 0 = nhanh nhất có thể (task.wait() = 1 frame)

-- ══════════════════════════════════════════════
--        REMOTE EVENT SCANNER
-- ══════════════════════════════════════════════

local v1 = next
local v2 = {
    game.ReplicatedStorage.Util,
    game.ReplicatedStorage.Common,
    game.ReplicatedStorage.Remotes,
    game.ReplicatedStorage.Assets,
    game.ReplicatedStorage.FX,
}
local v3 = nil
local u4 = nil
local u5 = nil

while true do
    local v6
    v3, v6 = v1(v2, v3)
    if v3 == nil then break end

    local v7 = next
    local v8, v9 = v6:GetChildren()

    while true do
        local v10
        v9, v10 = v7(v8, v9)
        if v9 == nil then break end
        if v10:IsA("RemoteEvent") and v10:GetAttribute("Id") then
            u5 = v10:GetAttribute("Id")
            u4 = v10
        end
    end

    v6.ChildAdded:Connect(function(p11)
        if p11:IsA("RemoteEvent") and p11:GetAttribute("Id") then
            u5 = p11:GetAttribute("Id")
            u4 = p11
        end
    end)
end

-- ══════════════════════════════════════════════
--            CORE ATTACK FUNCTION
-- ══════════════════════════════════════════════

local function doAttack()
    local _Character = game.Players.LocalPlayer.Character
    if not _Character then return end

    local v13 = _Character:FindFirstChild("HumanoidRootPart")
    if not v13 then return end

    local u17 = {}

    for _, container in ipairs({ workspace.Enemies, workspace.Characters }) do
        for _, v22 in ipairs(container:GetChildren()) do
            local _HRP = v22:FindFirstChild("HumanoidRootPart")
            local _Hum = v22:FindFirstChild("Humanoid")

            if v22 ~= _Character and _HRP and _Hum
                and _Hum.Health > 0
                and (_HRP.Position - v13.Position).Magnitude <= _G.AttackRange
            then
                for _, v28 in ipairs(v22:GetChildren()) do
                    if v28:IsA("BasePart")
                        and (_HRP.Position - v13.Position).Magnitude <= _G.AttackRange
                    then
                        u17[#u17 + 1] = { v22, v28 }
                    end
                end
            end
        end
    end

    local _Tool = _Character:FindFirstChildOfClass("Tool")
    if #u17 == 0 or not _Tool then return end
    if _Tool:GetAttribute("WeaponType") ~= "Melee"
        and _Tool:GetAttribute("WeaponType") ~= "Sword" then return end

    pcall(function()
        require(game.ReplicatedStorage.Modules.Net):RemoteEvent("RegisterHit", true)
        game.ReplicatedStorage.Modules.Net["RE/RegisterAttack"]:FireServer()

        local _Head = u17[1][1]:FindFirstChild("Head")
        if _Head then
            game.ReplicatedStorage.Modules.Net["RE/RegisterHit"]:FireServer(
                _Head, u17, {},
                tostring(game.Players.LocalPlayer.UserId):sub(2, 4) ..
                tostring(coroutine.running()):sub(11, 15)
            )
            cloneref(u4):FireServer(
                string.gsub("RE/RegisterHit", ".", function(p31)
                    return string.char(bit32.bxor(
                        string.byte(p31),
                        math.floor(workspace:GetServerTimeNow() / 10 % 10) + 1
                    ))
                end),
                bit32.bxor(
                    u5 + 909090,
                    game.ReplicatedStorage.Modules.Net.seed:InvokeServer() * 2
                ),
                _Head, u17
            )
        end
    end)
end

-- ══════════════════════════════════════════════
--   MULTI-THREAD ATTACK SPAM (MAX SPEED)
-- ══════════════════════════════════════════════
-- Thay vì 1 loop, spawn N luồng song song
-- → hitrate tăng ~N lần so với single thread

local function spawnAttackThread()
    task.spawn(function()
        while true do
            task.wait(_G.AttackDelay)     -- 0 = mỗi frame Roblox (~60fps per thread)
            if _G.AutoAttack then
                doAttack()
            end
        end
    end)
end

-- Khởi động toàn bộ luồng ngay khi load
for i = 1, _G.AttackThreads do
    spawnAttackThread()
end

-- ══════════════════════════════════════════════
--            FLUENT UI  —  ATTACK TAB
-- ══════════════════════════════════════════════

local AttackSection = Tabs.Attack:AddSection("Fast Attack")

-- Toggle bật/tắt
AttackSection:AddToggle("AutoAttack", {
    Title   = "Auto Attack",
    Default = false,
    Callback = function(val)
        _G.AutoAttack = val
    end,
})

-- Slider range
AttackSection:AddSlider("AttackRange", {
    Title   = "Attack Range",
    Default = 60,
    Min     = 10,
    Max     = 200,
    Rounding = 0,
    Callback = function(val)
        _G.AttackRange = val
    end,
})

-- Slider số thread (càng nhiều càng spam nhanh)
AttackSection:AddSlider("AttackThreads", {
    Title    = "Thread Count  (more = faster)",
    Default  = 10,
    Min      = 1,
    Max      = 50,
    Rounding = 0,
    Callback = function(val)
        -- spawn thêm luồng nếu tăng
        local diff = val - _G.AttackThreads
        _G.AttackThreads = val
        if diff > 0 then
            for i = 1, diff do
                spawnAttackThread()
            end
        end
    end,
})

-- Slider delay (0 = max speed)
AttackSection:AddSlider("AttackDelay", {
    Title    = "Attack Delay  (0 = max speed)",
    Default  = 0,
    Min      = 0,
    Max      = 1,
    Rounding = 4,
    Callback = function(val)
        _G.AttackDelay = val
    end,
})

-- Paragraph thông tin
Tabs.Attack:AddParagraph({
    Title = "ℹ️  Speed Info",
    Content = "Default: 10 threads × no delay = cực kỳ nhanh.\nTăng Thread Count để spam mạnh hơn.\nDelay = 0 nghĩa là mỗi frame Roblox đều đánh."
})

-- ══════════════════════════════════════════════
--            FLUENT UI  —  SETTINGS TAB
-- ══════════════════════════════════════════════

SaveManager:SetLibrary(Fluent)
InterfaceManager:SetLibrary(Fluent)

InterfaceManager:BuildInterfaceSection(Tabs.Config)
SaveManager:BuildConfigSection(Tabs.Config)

SaveManager:LoadAutoloadConfig()

-- ══════════════════════════════════════════════
--              NOTIFY ON LOAD
-- ══════════════════════════════════════════════

Window:SelectTab(1)

Fluent:Notify({
    Title    = "Switch Hub",
    Content  = "Ultra Fast Attack loaded! [Ctrl] = ẩn/hiện",
    Duration = 5,
})
