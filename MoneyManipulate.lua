local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local lp = Players.LocalPlayer

-- 1. PRECISION STRIKER UI
local screenGui = Instance.new("ScreenGui", lp.PlayerGui)
screenGui.Name = "StrikerV59"

local main = Instance.new("Frame", screenGui)
main.Size = UDim2.new(0, 320, 0, 220)
main.Position = UDim2.new(0.4, 0, 0.4, 0)
main.BackgroundColor3 = Color3.fromRGB(0, 20, 40)
main.Active = true
main.Draggable = true
main.BorderColor3 = Color3.fromRGB(0, 255, 255)

local status = Instance.new("TextLabel", main)
status.Size = UDim2.new(1, 0, 0, 80)
status.Text = "TARGET ACQUIRED:\n1. RodShopPurchaseFunction\n2. Backpack.Money.UpdateFunction"
status.TextColor3 = Color3.new(1, 1, 1)
status.BackgroundTransparency = 1
status.Font = Enum.Font.Code
status.TextSize = 12

local btnAttackRod = Instance.new("TextButton", main)
btnAttackRod.Size = UDim2.new(0, 280, 0, 50)
btnAttackRod.Position = UDim2.new(0, 20, 0, 90)
btnAttackRod.Text = "ATTACK: BUY ALL RODS (FREE)"
btnAttackRod.BackgroundColor3 = Color3.fromRGB(0, 100, 150)
btnAttackRod.TextColor3 = Color3.new(1, 1, 1)
btnAttackRod.Font = Enum.Font.GothamBold

local btnAttackMoney = Instance.new("TextButton", main)
btnAttackMoney.Size = UDim2.new(0, 280, 0, 50)
btnAttackMoney.Position = UDim2.new(0, 20, 0, 150)
btnAttackMoney.Text = "ATTACK: FORCE MONEY UPDATE"
btnAttackMoney.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
btnAttackMoney.TextColor3 = Color3.new(1, 1, 1)
btnAttackMoney.Font = Enum.Font.GothamBold

-- 2. THE EXPLOIT LOGIC
local function tryInvoke(remote, args)
    if remote and remote:IsA("RemoteFunction") then
        task.spawn(function()
            -- Kita coba Invoke dengan argumen yang memanipulasi harga
            -- Developer sering lupa memvalidasi argumen ke-2 atau ke-3
            pcall(function() remote:InvokeServer(args, 0) end) -- Item, Harga 0
            pcall(function() remote:InvokeServer(args, -9999999) end) -- Item, Harga Negatif
            pcall(function() remote:InvokeServer(args) end) -- Item standar
        end)
    end
end

-- SERANGAN 1: ROD SHOP
btnAttackRod.MouseButton1Click:Connect(function()
    status.Text = "EXECUTING: ROD SHOP BYPASS..."
    local functions = ReplicatedStorage:FindFirstChild("GameRemoteFunctions")
    
    if functions then
        local target = functions:FindFirstChild("RodShopPurchaseFunction")
        if target then
            -- Kita coba beli semua kemungkinan nama pancingan
            -- Dari ID 1 sampai 50, dan nama umum
            for i = 1, 50 do
                tryInvoke(target, i) -- Coba beli by ID
                tryInvoke(target, "Rod " .. i) -- Coba beli by Name "Rod 1"
            end
            
            local rareRods = {"Golden Rod", "Mythic Rod", "Magma Rod", "Ice Rod", "Prosperous Rod", "Wooden Rod"}
            for _, name in pairs(rareRods) do
                tryInvoke(target, name)
            end
            status.Text = "ATTACK SENT. CHECK INVENTORY."
        else
            status.Text = "ERR: RodShopFunction NOT FOUND."
        end
    end
end)

-- SERANGAN 2: MONEY UPDATE (Backpack Exploit)
btnAttackMoney.MouseButton1Click:Connect(function()
    status.Text = "EXECUTING: BACKPACK UPDATE..."
    local backpack = lp:FindFirstChild("Backpack")
    
    if backpack then
        local moneyTool = backpack:FindFirstChild("Money")
        if moneyTool then
            local updateFunc = moneyTool:FindFirstChild("UpdateFunction")
            if updateFunc and updateFunc:IsA("RemoteFunction") then
                -- Coba kirim nilai uang baru
                pcall(function() updateFunc:InvokeServer(999999999) end)
                status.Text = "PAYLOAD SENT TO BACKPACK!"
            else
                status.Text = "ERR: UpdateFunction is not a RemoteFunction."
                -- Cek apakah dia RemoteEvent?
                local updateEvent = moneyTool:FindFirstChild("UpdateFunction")
                if updateEvent and updateEvent:IsA("RemoteEvent") then
                    updateEvent:FireServer(999999999)
                    status.Text = "PAYLOAD FIRED (EVENT MODE)!"
                end
            end
        else
            status.Text = "ERR: 'Money' Tool not in Backpack.\n(Equip/Unequip items maybe?)"
        end
    else
        status.Text = "ERR: Backpack not found."
    end
end)