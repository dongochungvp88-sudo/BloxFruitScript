
-- BLOX FRUITS AUTO FRUIT + AUTO HOP
-- Experimental version for Arceus X

local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local StarterGui = game:GetService("StarterGui")

local Player = Players.LocalPlayer
local Running = false
local Busy = false
local PLACE_ID = game.PlaceId

local SCRIPT_URL =
"https://raw.githubusercontent.com/dongochungvp88-sudo/BloxFruitScript/main/main.lua"

local function Notify(title, message)
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = title,
            Text = message,
            Duration = 5
        })
    end)
end

local function FindFruit()
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Tool")
        and string.find(string.lower(obj.Name), "fruit")
        and obj:FindFirstChild("Handle") then
            return obj
        end
    end
    return nil
end

local function PickFruit(fruit)
    local character = Player.Character
    local root = character and
        character:FindFirstChild("HumanoidRootPart")

    local handle = fruit:FindFirstChild("Handle")

    if not root or not handle then
        return false
    end

    Notify("AUTO FRUIT", "Đang nhặt: " .. fruit.Name)

    root.CFrame = handle.CFrame + Vector3.new(0, 2, 0)

    if firetouchinterest then
        pcall(function()
            firetouchinterest(root, handle, 0)
            task.wait(0.2)
            firetouchinterest(root, handle, 1)
        end)
    end

    for i = 1, 5 do
        task.wait(1)

        if fruit.Parent ~= workspace then
            Notify("AUTO FRUIT", "Đã nhặt: " .. fruit.Name)
            return true
        end
    end

    return false
end

local function HopServer()
    Notify("AUTO HOP", "Đang tìm server...")

    if queue_on_teleport then
        pcall(function()
            queue_on_teleport(
                'loadstring(game:HttpGet("' ..
                SCRIPT_URL .. '"))()'
            )
        end)
    end

    local success, result = pcall(function()
        return game:HttpGet(
            "https://games.roblox.com/v1/games/" ..
            PLACE_ID ..
            "/servers/Public?sortOrder=Asc&limit=100"
        )
    end)

    if not success then
        Notify("AUTO HOP", "Không lấy được danh sách server")
        return
    end

    local data = HttpService:JSONDecode(result)

    for _, server in ipairs(data.data) do
        if server.id ~= game.JobId
        and server.playing < server.maxPlayers then

            local ok = pcall(function()
                TeleportService:TeleportToPlaceInstance(
                    PLACE_ID,
                    server.id,
                    Player
                )
            end)

            if ok then
                return
            end
        end
    end

    Notify("AUTO HOP", "Không tìm thấy server phù hợp")
end

local function Start()
    if Running then return end
    Running = true

    Notify("AUTO FRUIT", "Đã bật!")

    task.spawn(function()
        while Running do
            if not Busy then
                local fruit = FindFruit()

                if fruit then
                    Busy = true

                    local picked = PickFruit(fruit)

                    if picked and Running then
                        task.wait(3)
                        HopServer()
                    end

                    Busy = false
                end
            end

            task.wait(1)
        end
    end)
end

-- GUI
local Gui = Instance.new("ScreenGui")
Gui.Name = "AutoFruitGui"
Gui.ResetOnSpawn = false

pcall(function()
    Gui.Parent = game:GetService("CoreGui")
end)

if not Gui.Parent then
    Gui.Parent = Player:WaitForChild("PlayerGui")
end

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 200, 0, 125)
Frame.Position = UDim2.new(0.5, -100, 0.5, -60)
Frame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
Frame.Active = true
Frame.Draggable = true
Frame.Parent = Gui

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 30)
Title.Text = "AUTO FRUIT"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.BackgroundTransparency = 1
Title.Parent = Frame

local function MakeButton(name, y, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(0.85, 0, 0, 35)
    button.Position = UDim2.new(0.075, 0, 0, y)
    button.Text = name
    button.TextColor3 = Color3.new(1, 1, 1)
    button.BackgroundColor3 = Color3.fromRGB(40, 120, 70)
    button.Parent = Frame
    button.MouseButton1Click:Connect(callback)
    return button
end

MakeButton("START", 35, function()
    Start()
end)

MakeButton("STOP", 78, function()
    Running = false
    Notify("AUTO FRUIT", "Đã tắt!")
end)

Notify("AUTO FRUIT", "Script đã tải!")
