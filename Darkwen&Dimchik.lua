local player = game.Players.LocalPlayer
local gui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
gui.Name = "BobGui"
gui.ResetOnSpawn = false

local function rainbowColor(t)
	local r = math.sin(t) * 127 + 128
	local g = math.sin(t + 2) * 127 + 128
	local b = math.sin(t + 4) * 127 + 128
	return Color3.fromRGB(r, g, b)
end

local mainFrame = Instance.new("Frame", gui)
mainFrame.Size = UDim2.new(0, 180, 0, 35)
mainFrame.Position = UDim2.new(0, 40, 0, 150)
mainFrame.BackgroundTransparency = 1
mainFrame.Active = true
mainFrame.Draggable = false
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 10)

local bobButton = Instance.new("TextButton", mainFrame)
bobButton.Size = UDim2.new(1, 0, 1, 0)
bobButton.Text = "Bob"
bobButton.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
bobButton.TextColor3 = Color3.fromRGB(255, 255, 255)
bobButton.Font = Enum.Font.GothamBold
bobButton.TextSize = 14
bobButton.BorderSizePixel = 0
Instance.new("UICorner", bobButton).CornerRadius = UDim.new(0, 10)

local stroke = Instance.new("UIStroke", bobButton)
stroke.Thickness = 2
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
task.spawn(function()
	local t = 0
	while task.wait(0.05) do
		t += 0.1
		stroke.Color = rainbowColor(t)
	end
end)

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0, 180, 0, 160)
frame.Position = mainFrame.Position + UDim2.new(0, 0, 0, 35)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
frame.Visible = false
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

local scroll = Instance.new("ScrollingFrame", frame)
scroll.Size = UDim2.new(1, -10, 1, -10)
scroll.Position = UDim2.new(0, 5, 0, 5)
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.BackgroundTransparency = 1
scroll.ScrollBarThickness = 5

local layout = Instance.new("UIListLayout", scroll)
layout.Padding = UDim.new(0, 5)
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 10)
end)

local function createButton(text, url)
	local btn = Instance.new("TextButton", scroll)
	btn.Size = UDim2.new(1, -20, 0, 30)
	btn.Text = text
	btn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 13
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
	btn.MouseButton1Click:Connect(function()
		loadstring(game:HttpGet(url))()
	end)
end

createButton("Kurd", "https://raw.githubusercontent.com/Ninja10908/S4/refs/heads/main/Kurdhub")
createButton("Nameless", "https://raw.githubusercontent.com/ily123950/Vulkan/refs/heads/main/Tr")
createButton("Chilli", "https://raw.githubusercontent.com/tienkhanh1/spicy/main/Chilli.lua")
createButton("Miranda", "https://pastefy.app/JJVhs3rK/raw")

local tpButton = Instance.new("TextButton", scroll)
tpButton.Size = UDim2.new(1, -60, 0, 25)
tpButton.Text = "Random Server"
tpButton.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
tpButton.TextColor3 = Color3.fromRGB(255, 255, 255)
tpButton.Font = Enum.Font.GothamBold
tpButton.TextSize = 12
Instance.new("UICorner", tpButton).CornerRadius = UDim.new(0, 6)

tpButton.MouseButton1Click:Connect(function()
	local ts = game:GetService("TeleportService")
	local http = game:GetService("HttpService")
	local placeId = game.PlaceId
	local servers = {}
	local success, result = pcall(function()
		return game:HttpGetAsync("https://games.roblox.com/v1/games/"..placeId.."/servers/Public?sortOrder=Asc&limit=100")
	end)
	if success then
		local data = http:JSONDecode(result)
		for _, server in ipairs(data.data) do
			if server.playing < server.maxPlayers and server.id ~= game.JobId then
				table.insert(servers, server.id)
			end
		end
		if #servers > 0 then
			local randomServer = servers[math.random(1, #servers)]
			ts:TeleportToPlaceInstance(placeId, randomServer, player)
		else
			game.StarterGui:SetCore("SendNotification", {
				Title = "Ошибка";
				Text = "Не найден другой сервер!";
				Duration = 3;
			})
		end
	else
		game.StarterGui:SetCore("SendNotification", {
			Title = "Ошибка";
			Text = "Не удалось загрузить список серверов!";
			Duration = 3;
		})
	end
end)

bobButton.MouseButton1Click:Connect(function()
	frame.Visible = not frame.Visible
end)

local dragging = false
local dragStart, startPos

local function update(input)
	local delta = input.Position - dragStart
	mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	frame.Position = mainFrame.Position + UDim2.new(0, 0, 0, 35)
end

bobButton.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = mainFrame.Position
	end
end)

bobButton.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		update(input)
	end
end)

bobButton.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)
