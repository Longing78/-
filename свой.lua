local p, uis, run = game:GetService("Players"), game:GetService("UserInputService"), game:GetService("RunService")
local lp = p.LocalPlayer
local mouse = lp:GetMouse()

local old = lp:WaitForChild("PlayerGui"):FindFirstChild("AdvMenu")
if old then old:Destroy() end

local ST = { Noclip = false, Fly = false, AntiAFK = true, ClickTP = false }
local FLY, SPEED, Teleports = false, 50, {}
local bg, bv

local sg = Instance.new("ScreenGui", lp:WaitForChild("PlayerGui"))
sg.Name = "AdvMenu"
sg.ResetOnSpawn = false

local main = Instance.new("Frame", sg)
main.Size, main.Position, main.BackgroundColor3 = UDim2.new(0, 220, 0, 350), UDim2.new(0.1, 0, 0.2, 0), Color3.fromRGB(30,30,30)

local title = Instance.new("TextLabel", main)
title.Size, title.BackgroundColor3, title.Text, title.TextColor3, title.Font, title.TextSize = UDim2.new(1,0,0,30), Color3.fromRGB(45,45,45), "  MENU (RALT/P)", Color3.fromRGB(255,255,255), 4, 16
title.TextXAlignment = Enum.TextXAlignment.Left

local closeBtn = Instance.new("TextButton", main)
closeBtn.Size, closeBtn.Position, closeBtn.BackgroundColor3 = UDim2.new(0, 25, 0, 25), UDim2.new(1, -27.5, 0, 2.5), Color3.fromRGB(150, 0, 0)
closeBtn.Text, closeBtn.TextColor3, closeBtn.Font, closeBtn.TextSize = "X", Color3.fromRGB(255, 255, 255), 4, 14
closeBtn.ZIndex = 5

local closeCorner = Instance.new("UICorner", closeBtn)
closeCorner.CornerRadius = UDim.new(0, 4)

local container = Instance.new("Frame", main)
container.Size, container.Position, container.BackgroundTransparency = UDim2.new(1,0,1,-35), UDim2.new(0,0,0,35), 1
local ll = Instance.new("UIListLayout", container)
ll.Padding, ll.HorizontalAlignment = UDim.new(0,4), 1

local function createSub(name)
	local m = Instance.new("Frame", sg)
	m.Size, m.Position, m.BackgroundColor3, m.Visible = UDim2.new(0,220,0,320), UDim2.new(0.1,230,0.2,0), Color3.fromRGB(35,35,35), false
	local t = Instance.new("TextLabel", m)
	t.Size, t.BackgroundColor3, t.Text, t.TextColor3, t.Font, t.TextSize = UDim2.new(1,0,0,30), Color3.fromRGB(50,50,50), name, Color3.fromRGB(255,255,255), 4, 16
	local scr = Instance.new("ScrollingFrame", m)
	scr.Size, scr.Position, scr.BackgroundColor3, scr.CanvasSize = UDim2.new(0.9,0,0,240), UDim2.new(0.05,0,0,70), Color3.fromRGB(25,25,25), UDim2.new(0,0,0,0)
	Instance.new("UIListLayout", scr).Padding = UDim.new(0,4)
	return m, scr
end

local tpM, tpS = createSub("TP Points")
local tabM, tabS = createSub("Player TP")

closeBtn.MouseButton1Click:Connect(function()
	FLY = false
	ST.Noclip = false
	ST.AntiAFK = false
	ST.ClickTP = false
	local _, _, hum = getChar() 
	if hum then hum.PlatformStand = false end
	if bg then bg:Destroy() end
	if bv then bv:Destroy() end
	sg:Destroy()
end)

local inp = Instance.new("TextBox", tpM)
inp.Size, inp.Position, inp.BackgroundColor3, inp.PlaceholderText, inp.TextColor3 = UDim2.new(0.9,0,0,25), UDim2.new(0.05,0,0,38), Color3.fromRGB(20,20,20), "Name...", Color3.fromRGB(255,255,255)

function getChar() return lp.Character, lp.Character and lp.Character:FindFirstChild("HumanoidRootPart"), lp.Character and lp.Character:FindFirstChildOfClass("Humanoid") end

local function startFly()
	FLY = true
	local c, r, h = getChar()
	if not r or not h then return end
	bg, bv = Instance.new("BodyGyro", r), Instance.new("BodyVelocity", r)
	bg.MaxTorque, bv.MaxForce = Vector3.new(9e9,9e9,9e9), Vector3.new(9e9,9e9,9e9)
	task.spawn(function()
		while FLY and task.wait() do
			local char, root, hum = getChar()
			local cam = workspace.CurrentCamera
			if not root or not hum or not cam then break end
			hum.PlatformStand = true
			
			local forward = (uis:IsKeyDown(Enum.KeyCode.W) and 1 or 0) - (uis:IsKeyDown(Enum.KeyCode.S) and 1 or 0)
			local side = (uis:IsKeyDown(Enum.KeyCode.D) and 1 or 0) - (uis:IsKeyDown(Enum.KeyCode.A) and 1 or 0)
			
			if forward ~= 0 or side ~= 0 then
				local dir = (cam.CFrame.LookVector * forward) + (cam.CFrame.RightVector * side)
				bv.Velocity = dir.Unit * SPEED
			else
				bv.Velocity = Vector3.new(0,0,0)
			end
			bg.CFrame = cam.CFrame
		end
		if bg then bg:Destroy() end if bv then bv:Destroy() end
		local _, _, hum = getChar() if hum then hum.PlatformStand = false end
	end)
end

local function refreshTP()
	for _, v in ipairs(tpS:GetChildren()) do if v:IsA("TextButton") then v:Destroy() end end
	for n, cf in pairs(Teleports) do
		local b = Instance.new("TextButton", tpS)
		b.Size, b.BackgroundColor3, b.Text, b.TextColor3 = UDim2.new(1,0,0,25), Color3.fromRGB(45,45,45), n, Color3.fromRGB(255,255,255)
		b.MouseButton1Click:Connect(function() local _, r = getChar() if r then r.CFrame = cf end end)
		b.MouseButton2Click:Connect(function() Teleports[n] = nil refreshTP() end)
	end
	tpS.CanvasSize = UDim2.new(0,0,0, #tpS:GetChildren()*27)
end

local function refreshPlayers()
	for _, v in ipairs(tabS:GetChildren()) do if v:IsA("TextButton") then v:Destroy() end end
	for _, pl in ipairs(p:GetPlayers()) do
		if pl ~= lp and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart") then
			local b = Instance.new("TextButton", tabS)
			b.Size, b.BackgroundColor3, b.Text, b.TextColor3 = UDim2.new(1,0,0,25), Color3.fromRGB(45,45,45), pl.DisplayName, Color3.fromRGB(255,255,255)
			b.MouseButton1Click:Connect(function()
				local _, r = getChar() local tr = pl.Character:FindFirstChild("HumanoidRootPart")
				if r and tr then r.CFrame = tr.CFrame + Vector3.new(0,3,0) end
			end)
		end
	end
	tabS.CanvasSize = UDim2.new(0,0,0, #tabS:GetChildren()*27)
end

-- Переименовали текст кнопок прямо в массиве для полной безопасности
local btns = {
	{["Noclip (Ctrl+N): OFF"] = function(b) ST.Noclip = b if b then run.Stepped:Connect(function() local c = lp.Character if c and ST.Noclip then for _, v in ipairs(c:GetDescendants()) do if v:IsA("BasePart") then v.CanCollide = false end end end end) end end},
	{["Fly (Ctrl+F): OFF"] = function(b) ST.Fly = b if b then startFly() else FLY = false end end},
	{["TP Menu >"] = function() tabM.Visible = false tpM.Visible = not tpM.Visible end},
	{["Anti-AFK: ON"] = function(b) ST.AntiAFK = b end, init = true},
	{["TAB TP >"] = function() tpM.Visible = false tabM.Visible = not tabM.Visible refreshPlayers() end},
	{["Click TP (Ctrl+T): OFF"] = function(b) ST.ClickTP = b end}
}

-- Таблица для быстрого программного нажатия
local hotkeys = {}

for i, data in ipairs(btns) do
	local txt, func = next(data)
	if txt == "init" then txt, func = next(data, txt) end
	local btn = Instance.new("TextButton", container)
	btn.Size, btn.BackgroundColor3, btn.Text, btn.TextColor3, btn.Font, btn.TextSize = UDim2.new(0.9,0,0,35), data.init and Color3.fromRGB(0,120,0) or Color3.fromRGB(120,0,0), txt, Color3.fromRGB(255,255,255), 4, 14
	
	if txt:sub(-1) ~= ">" then
		-- Функция переключения состояния
		local function press()
			local act = btn.BackgroundColor3.G == 0
			btn.BackgroundColor3 = act and Color3.fromRGB(0,120,0) or Color3.fromRGB(120,0,0)
			
			if act then
				btn.Text = txt:gsub("OFF", "ON")
			else
				btn.Text = txt:gsub("ON", "OFF")
			end
			func(act)
		end
		
		btn.MouseButton1Click:Connect(press)
		
		-- Привязываем функции к ключам для биндов
		if txt:find("Fly") then hotkeys["F"] = press
		elseif txt:find("Noclip") then hotkeys["N"] = press
		elseif txt:find("Click TP") then hotkeys["T"] = press
		end
	else
		btn.BackgroundColor3 = Color3.fromRGB(50,50,50)
		btn.MouseButton1Click:Connect(func)
	end
end

local speedInput = Instance.new("TextBox", container)
speedInput.Size = UDim2.new(0.9, 0, 0, 30)
speedInput.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
speedInput.Text = "Speed: 50"
speedInput.TextColor3 = Color3.fromRGB(255, 255, 255)
speedInput.Font = 4
speedInput.TextSize = 14

speedInput.FocusLost:Connect(function(enterPressed)
	local text = speedInput.Text:gsub("Speed:%s*", "")
	local num = tonumber(text)
	if num then
		SPEED = num
		speedInput.Text = "Speed: " .. tostring(SPEED)
	else
		speedInput.Text = "Speed: " .. tostring(SPEED)
	end
end)

local addBtn = Instance.new("TextButton", tpM)
addBtn.Size, addBtn.Position, addBtn.BackgroundColor3, addBtn.Text, addBtn.TextColor3 = UDim2.new(0.9,0,0,25), UDim2.new(0.05,0,0,10), Color3.fromRGB(0,120,0), "Add Position", Color3.fromRGB(255,255,255)
addBtn.MouseButton1Click:Connect(function()
	local _, r = getChar()
	if r then
		local name = inp.Text ~= "" and inp.Text or "Point_" .. tostring(#tpS:GetChildren() + 1)
		Teleports[name] = r.CFrame inp.Text = "" refreshTP()
	end
end)

uis.InputBegan:Connect(function(i, g)
	if g then return end
	
	-- Проверка зажатого Ctrl
	local ctrlDown = uis:IsKeyDown(Enum.KeyCode.LeftControl) or uis:IsKeyDown(Enum.KeyCode.RightControl)
	
	if i.KeyCode == Enum.KeyCode.RightAlt or i.KeyCode == Enum.KeyCode.P then
		main.Visible = not main.Visible if not main.Visible then tpM.Visible, tabM.Visible = false, false end
	elseif ctrlDown and i.KeyCode == Enum.KeyCode.F and hotkeys["F"] then
		hotkeys["F"]()
	elseif ctrlDown and i.KeyCode == Enum.KeyCode.N and hotkeys["N"] then
		hotkeys["N"]()
	elseif ctrlDown and i.KeyCode == Enum.KeyCode.T and hotkeys["T"] then
		hotkeys["T"]()
	elseif ST.ClickTP and i.KeyCode == Enum.KeyCode.V then
		local _, r = getChar() if r then r.CFrame = CFrame.new(mouse.Hit.p + Vector3.new(0,3,0)) end
	end
end)

local drag, dStart, sPos
main.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 then
		drag, dStart, sPos = true, i.Position, main.Position
		i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then drag = false end end)
	end
end)
uis.InputChanged:Connect(function(i)
	if drag and i.UserInputType == Enum.UserInputType.MouseMovement then
		local delta = i.Position - dStart
		main.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset + delta.X, sPos.Y.Scale, sPos.Y.Offset + delta.Y)
		tpM.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset + delta.X + 230, sPos.Y.Scale, sPos.Y.Offset + delta.Y)
		tabM.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset + delta.X + 230, sPos.Y.Scale, sPos.Y.Offset + delta.Y)
	end
end)
