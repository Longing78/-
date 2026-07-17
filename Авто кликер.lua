local p, uis, run = game:GetService("Players"), game:GetService("UserInputService"), game:GetService("RunService")
local cas = game:GetService("ContextActionService")
local vu = game:GetService("VirtualUser")
local lp = p.LocalPlayer
local mouse = lp:GetMouse()

local oldMacro = lp:WaitForChild("PlayerGui"):FindFirstChild("SolaraAdvancedMacro")
if oldMacro then oldMacro:Destroy() end

local ActiveTasks = {} 
local TasksData = {}   
local currentModeIndex = 1
local bindingTaskId = nil 
local selectedKeyData = {text = "Space", code = Enum.KeyCode.Space, type = "Jump"}

local availableModes = {"Click", "Hold"}
local availableKeys = {
	{text = "Space (Jump)", code = Enum.KeyCode.Space, type = "Jump"},
	{text = "W (Move Forward)", code = Enum.KeyCode.W, type = "Movement", vec = Vector3.new(0, 0, -1)},
	{text = "S (Move Backward)", code = Enum.KeyCode.S, type = "Movement", vec = Vector3.new(0, 0, 1)},
	{text = "A (Move Left)", code = Enum.KeyCode.A, type = "Movement", vec = Vector3.new(-1, 0, 0)},
	{text = "D (Move Right)", code = Enum.KeyCode.D, type = "Movement", vec = Vector3.new(1, 0, 0)},
	{text = "E", code = Enum.KeyCode.E, type = "Keyboard"},
	{text = "Q", code = Enum.KeyCode.Q, type = "Keyboard"},
	{text = "R", code = Enum.KeyCode.R, type = "Keyboard"},
	{text = "F", code = Enum.KeyCode.F, type = "Keyboard"},
	{text = "Shift", code = Enum.KeyCode.LeftShift, type = "Keyboard"},
	{text = "Ctrl", code = Enum.KeyCode.LeftControl, type = "Keyboard"},
	{text = "LeftClick (Current Pos)", type = "MouseClick", btn = "Button1"},
	{text = "RightClick (Current Pos)", type = "MouseClick", btn = "Button2"},
	{text = "LeftClick (Locked Coord)", type = "MousePos", btn = "Button1"},
	{text = "RightClick (Locked Coord)", type = "MousePos", btn = "Button2"}
}

local sg = Instance.new("ScreenGui", lp:WaitForChild("PlayerGui"))
sg.Name = "SolaraAdvancedMacro"
sg.ResetOnSpawn = false

local main = Instance.new("Frame", sg)
main.Size = UDim2.new(0, 350, 0, 480)
main.Position = UDim2.new(0.35, 0, 0.25, 0)
main.BackgroundColor3 = Color3.fromRGB(20, 20, 23)
main.BorderSizePixel = 0

local mainCorner = Instance.new("UICorner", main)
mainCorner.CornerRadius = UDim.new(0, 10)

local mainStroke = Instance.new("UIStroke", main)
mainStroke.Color, mainStroke.Thickness = Color3.fromRGB(45, 45, 50), 1.5

local title = Instance.new("TextLabel", main)
title.Size = UDim2.new(1, 0, 0, 40)
title.BackgroundColor3 = Color3.fromRGB(28, 28, 33)
title.Text = "   Advanced Multi-Macro [RALT / P]"
title.TextColor3 = Color3.fromRGB(230, 230, 235)
title.Font = Enum.Font.SourceSansBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left

local titleCorner = Instance.new("UICorner", title)
titleCorner.CornerRadius = UDim.new(0, 10)

local closeBtn = Instance.new("TextButton", main)
closeBtn.Size = UDim2.new(0, 24, 0, 24)
closeBtn.Position = UDim2.new(1, -32, 0, 8)
closeBtn.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.SourceSansBold
closeBtn.TextSize = 12

local closeCorner = Instance.new("UICorner", closeBtn)
closeCorner.CornerRadius = UDim.new(0, 6)
local controlPanel = Instance.new("Frame", main)
controlPanel.Size = UDim2.new(1, -20, 0, 175)
controlPanel.Position = UDim2.new(0, 10, 0, 50)
controlPanel.BackgroundColor3 = Color3.fromRGB(28, 28, 33)

local cpCorner = Instance.new("UICorner", controlPanel)
cpCorner.CornerRadius = UDim.new(0, 8)

local dropdownToggleBtn = Instance.new("TextButton", controlPanel)
dropdownToggleBtn.Size = UDim2.new(0, 145, 0, 32)
dropdownToggleBtn.Position = UDim2.new(0, 10, 0, 12)
dropdownToggleBtn.BackgroundColor3 = Color3.fromRGB(38, 38, 43)
dropdownToggleBtn.Text = "Select Key ⬇️"
dropdownToggleBtn.TextColor3 = Color3.fromRGB(115, 200, 255)
dropdownToggleBtn.Font = Enum.Font.SourceSansBold
dropdownToggleBtn.TextSize = 13

local dtCorner = Instance.new("UICorner", dropdownToggleBtn)
dtCorner.CornerRadius = UDim.new(0, 6)

local keyDropdownList = Instance.new("ScrollingFrame", controlPanel)
keyDropdownList.Size = UDim2.new(0, 145, 0, 115)
keyDropdownList.Position = UDim2.new(0, 10, 0, 46)
keyDropdownList.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
keyDropdownList.BorderSizePixel = 0
keyDropdownList.ZIndex = 20
keyDropdownList.Visible = false
keyDropdownList.CanvasSize = UDim2.new(0, 0, 0, #availableKeys * 25)
keyDropdownList.ScrollBarThickness = 3

local kdLayout = Instance.new("UIListLayout", keyDropdownList)
local kdCorner = Instance.new("UICorner", keyDropdownList)
kdCorner.CornerRadius = UDim.new(0, 6)

for i, kData in ipairs(availableKeys) do
	local kBtn = Instance.new("TextButton", keyDropdownList)
	kBtn.Size = UDim2.new(1, 0, 0, 24)
	kBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 28)
	kBtn.Text = kData.text
	kBtn.TextColor3 = Color3.fromRGB(230, 230, 235)
	kBtn.Font = Enum.Font.SourceSans
	kBtn.TextSize = 12
	kBtn.ZIndex = 21
	
	kBtn.MouseButton1Click:Connect(function()
		selectedKeyData = kData
		dropdownToggleBtn.Text = "Key: " .. kData.text
		keyDropdownList.Visible = false
	end)
end

dropdownToggleBtn.MouseButton1Click:Connect(function()
	keyDropdownList.Visible = not keyDropdownList.Visible
end)

local modeSelectBtn = Instance.new("TextButton", controlPanel)
modeSelectBtn.Size = UDim2.new(0, 145, 0, 32)
modeSelectBtn.Position = UDim2.new(0, 10, 0, 52)
modeSelectBtn.BackgroundColor3 = Color3.fromRGB(38, 38, 43)
modeSelectBtn.Text = "Action: Click"
modeSelectBtn.TextColor3 = Color3.fromRGB(255, 180, 100)
modeSelectBtn.Font = Enum.Font.SourceSansBold
modeSelectBtn.TextSize = 13

local msCorner = Instance.new("UICorner", modeSelectBtn)
msCorner.CornerRadius = UDim.new(0, 6)

local timeInput = Instance.new("TextBox", controlPanel)
timeInput.Size = UDim2.new(0, 145, 0, 32)
timeInput.Position = UDim2.new(0, 165, 0, 12)
timeInput.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
timeInput.Text = "0.1"
timeInput.PlaceholderText = "Delay/Hold (sec)"
timeInput.TextColor3 = Color3.fromRGB(255, 255, 255)
timeInput.Font = Enum.Font.SourceSans
timeInput.TextSize = 14

local tiCorner = Instance.new("UICorner", timeInput)
tiCorner.CornerRadius = UDim.new(0, 6)

local createMacroBtn = Instance.new("TextButton", controlPanel)
createMacroBtn.Size = UDim2.new(0, 145, 0, 32)
createMacroBtn.Position = UDim2.new(0, 165, 0, 52)
createMacroBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 90)
createMacroBtn.Text = "Create Task"
createMacroBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
createMacroBtn.Font = Enum.Font.SourceSansBold
createMacroBtn.TextSize = 14

local cmCorner = Instance.new("UICorner", createMacroBtn)
cmCorner.CornerRadius = UDim.new(0, 6)

local uHintLabel = Instance.new("TextLabel", controlPanel)
uHintLabel.Size = UDim2.new(1, -20, 0, 75)
uHintLabel.Position = UDim2.new(0, 10, 0, 95)
uHintLabel.BackgroundTransparency = 1
uHintLabel.Text = "⚡ Quick Coord: Press [ U ] to freeze click coordinates at cursor pos!\n⚡ Physical Movement: Fixed W/A/S/D/Space to trigger authentic Humanoid vectors.\n⚡ Individual Bind: Click 'Bind' on any task row, then press hotkey."
uHintLabel.TextColor3 = Color3.fromRGB(160, 160, 170)
uHintLabel.Font = Enum.Font.SourceSansItalic
uHintLabel.TextSize = 11
uHintLabel.TextWrapped = true
uHintLabel.TextYAlignment = Enum.TextYAlignment.Top

local scrollList = Instance.new("ScrollingFrame", main)
scrollList.Size = UDim2.new(1, -20, 0, 225)
scrollList.Position = UDim2.new(0, 10, 0, 235)
scrollList.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
scrollList.BorderSizePixel = 0
scrollList.CanvasSize = UDim2.new(0, 0, 0, 0)
scrollList.ScrollBarThickness = 4

local scrollCorner = Instance.new("UICorner", scrollList)
scrollCorner.CornerRadius = UDim.new(0, 8)

local listLayout = Instance.new("UIListLayout", scrollList)
listLayout.Padding = UDim.new(0, 5)

modeSelectBtn.MouseButton1Click:Connect(function()
	currentModeIndex = currentModeIndex + 1
	if currentModeIndex > #availableModes then currentModeIndex = 1 end
	modeSelectBtn.Text = "Action: " .. availableModes[currentModeIndex]
end)
local function refreshTasksUI()
	for _, child in ipairs(scrollList:GetChildren()) do
		if child:IsA("Frame") then child:Destroy() end
	end
	
	for id, data in ipairs(TasksData) do
		local itemFrame = Instance.new("Frame", scrollList)
		itemFrame.Size = UDim2.new(1, 0, 0, 38)
		itemFrame.BackgroundColor3 = Color3.fromRGB(28, 28, 33)
		
		local ifCorner = Instance.new("UICorner", itemFrame)
		ifCorner.CornerRadius = UDim.new(0, 6)
		
		local label = Instance.new("TextLabel", itemFrame)
		label.Size = UDim2.new(0.48, 0, 1, 0)
		label.Position = UDim2.new(0, 6, 0, 0)
		label.BackgroundTransparency = 1
		label.TextColor3 = Color3.fromRGB(220, 220, 225)
		label.Font = Enum.Font.SourceSans
		label.TextSize = 11
		label.TextXAlignment = Enum.TextXAlignment.Left
		
		local modeMark = (data.ActionMode == "Hold") and "⏳H " or "⚡C "
		local bindText = data.BindKey and " [" .. data.BindKey.Name .. "]" or " [None]"
		
		if data.Type == "Keyboard" or data.Type == "Movement" or data.Type == "Jump" then
			label.Text = modeMark .. "[" .. tostring(data.Name) .. "]" .. bindText .. " ~ " .. tostring(data.Delay) .. "s"
		elseif data.Type == "MouseClick" then
			label.Text = modeMark .. "[" .. tostring(data.Name) .. "]" .. bindText .. " ~ " .. tostring(data.Delay) .. "s"
		else
			label.Text = "📍 (" .. tostring(data.Pos.X) .. "," .. tostring(data.Pos.Y) .. ")" .. bindText .. " ~ " .. tostring(data.Delay) .. "s"
		end
		
		local bindBtn = Instance.new("TextButton", itemFrame)
		bindBtn.Size = UDim2.new(0, 42, 0, 26)
		bindBtn.Position = UDim2.new(0.49, 0, 0, 6)
		bindBtn.BackgroundColor3 = (bindingTaskId == id) and Color3.fromRGB(0, 100, 150) or Color3.fromRGB(45, 45, 50)
		bindBtn.Text = (bindingTaskId == id) and "???" or "Bind"
		bindBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		bindBtn.Font = Enum.Font.SourceSans
		bindBtn.TextSize = 11
		
		local bCorner = Instance.new("UICorner", bindBtn)
		bCorner.CornerRadius = UDim.new(0, 4)
		
		local startStopBtn = Instance.new("TextButton", itemFrame)
		startStopBtn.Size = UDim2.new(0, 45, 0, 26)
		startStopBtn.Position = UDim2.new(0.69, 0, 0, 6)
		startStopBtn.BackgroundColor3 = ActiveTasks[id] and Color3.fromRGB(40, 160, 90) or Color3.fromRGB(150, 50, 50)
		startStopBtn.Text = ActiveTasks[id] and "RUN" or "STOP"
		startStopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		startStopBtn.Font = Enum.Font.SourceSansBold
		startStopBtn.TextSize = 11
		
		local ssCorner = Instance.new("UICorner", startStopBtn)
		ssCorner.CornerRadius = UDim.new(0, 4)
		
		local function runTaskTrigger()
			if ActiveTasks[id] then
				ActiveTasks[id] = false
				startStopBtn.BackgroundColor3 = Color3.fromRGB(150, 50, 50)
				startStopBtn.Text = "STOP"
			else
				ActiveTasks[id] = true
				startStopBtn.BackgroundColor3 = Color3.fromRGB(40, 160, 90)
				startStopBtn.Text = "RUN"
				
				task.spawn(function()
					while ActiveTasks[id] do
						local char = lp.Character
						local hum = char and char:FindFirstChildOfClass("Humanoid")
						
						if data.Type == "Movement" then
							local duration = data.Delay
							local startTick = tick()
							while ActiveTasks[id] and (tick() - startTick) < duration do
								local liveChar = lp.Character
								local liveHum = liveChar and liveChar:FindFirstChildOfClass("Humanoid")
								if liveHum then liveHum:Move(data.Vec, true) end
								run.RenderStepped:Wait()
							end
							if data.ActionMode == "Click" then task.wait(data.Delay) end
						elseif data.Type == "Jump" then
							if hum then hum.Jump = true end
							if data.ActionMode == "Hold" then
								local startTick = tick()
								while ActiveTasks[id] and (tick() - startTick) < data.Delay do
									local liveChar = lp.Character
									local liveHum = liveChar and liveChar:FindFirstChildOfClass("Humanoid")
									if liveHum then liveHum.Jump = true end
									run.RenderStepped:Wait()
								end
							end
						elseif data.Type == "Keyboard" then
							if data.ActionMode == "Hold" then
								vu:KeyDownI(data.Key, workspace.CurrentCamera.CFrame)
								task.wait(data.Delay)
								vu:KeyUpI(data.Key, workspace.CurrentCamera.CFrame)
							else
								vu:ClickButtonI(data.Key, workspace.CurrentCamera.CFrame)
							end
						elseif data.Type == "MouseClick" then
							local actionDown = (data.Btn == "Button1") and vu.Button1Down or vu.Button2Down
							local actionUp = (data.Btn == "Button1") and vu.Button1Up or vu.Button2Up
							if data.ActionMode == "Hold" then
								actionDown(vu, Vector2.new(mouse.X, mouse.Y), workspace.CurrentCamera.CFrame)
								task.wait(data.Delay)
								actionUp(vu, Vector2.new(mouse.X, mouse.Y), workspace.CurrentCamera.CFrame)
							else
								actionDown(vu, Vector2.new(mouse.X, mouse.Y), workspace.CurrentCamera.CFrame)
								task.wait()
								actionUp(vu, Vector2.new(mouse.X, mouse.Y), workspace.CurrentCamera.CFrame)
							end
						elseif data.Type == "MousePos" then
							local actionDown = (data.Btn == "Button1") and vu.Button1Down or vu.Button2Down
							local actionUp = (data.Btn == "Button1") and vu.Button1Up or vu.Button2Up
							if data.ActionMode == "Hold" then
								actionDown(vu, data.Pos, workspace.CurrentCamera.CFrame)
								task.wait(data.Delay)
								actionUp(vu, data.Pos, workspace.CurrentCamera.CFrame)
							else
								actionDown(vu, data.Pos, workspace.CurrentCamera.CFrame)
								task.wait()
								actionUp(vu, data.Pos, workspace.CurrentCamera.CFrame)
							end
						end
						
						if data.ActionMode == "Click" and data.Type ~= "Movement" and data.Type ~= "Jump" then
							task.wait(data.Delay)
						else
							task.wait(0.02)
						end
					end
				end)
			end
		end
		
		local delBtn = Instance.new("TextButton", itemFrame)
		delBtn.Size = UDim2.new(0, 32, 0, 26)
		delBtn.Position = UDim2.new(0.89, 0, 0, 6)
		delBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
		delBtn.Text = "X"
		delBtn.TextColor3 = Color3.fromRGB(240, 240, 245)
		delBtn.Font = Enum.Font.SourceSans
		delBtn.TextSize = 12
		
		local delCorner = Instance.new("UICorner", delBtn)
		delCorner.CornerRadius = UDim.new(0, 4)
		
		startStopBtn.MouseButton1Click:Connect(runTaskTrigger)
		data.TriggerFunc = runTaskTrigger 
		
		bindBtn.MouseButton1Click:Connect(function()
			bindingTaskId = (bindingTaskId == id) and nil or id
			refreshTasksUI()
		end)
		
		delBtn.MouseButton1Click:Connect(function()
			ActiveTasks[id] = false
			if data.ActionBindName then cas:UnbindAction(data.ActionBindName) end
			table.remove(TasksData, id)
			refreshTasksUI()
		end)
	end
	scrollList.CanvasSize = UDim2.new(0, 0, 0, #TasksData * 43)
end
createMacroBtn.MouseButton1Click:Connect(function()
	local delayTime = tonumber(timeInput.Text) or 0.1
	if delayTime < 0.01 then delayTime = 0.01 end
	local currentMode = availableModes[currentModeIndex]
	
	if selectedKeyData.type == "Keyboard" then
		table.insert(TasksData, {Type = "Keyboard", Key = selectedKeyData.code, Name = selectedKeyData.text, Delay = delayTime, ActionMode = currentMode})
	elseif selectedKeyData.type == "Jump" then
		table.insert(TasksData, {Type = "Jump", Key = selectedKeyData.code, Name = selectedKeyData.text, Delay = delayTime, ActionMode = currentMode})
	elseif selectedKeyData.type == "Movement" then
		table.insert(TasksData, {Type = "Movement", Key = selectedKeyData.code, Vec = selectedKeyData.vec, Name = selectedKeyData.text, Delay = delayTime, ActionMode = currentMode})
	elseif selectedKeyData.type == "MouseClick" then
		table.insert(TasksData, {Type = "MouseClick", Btn = selectedKeyData.btn, Name = selectedKeyData.text, Delay = delayTime, ActionMode = currentMode})
	elseif selectedKeyData.type == "MousePos" then
		local currentPos = Vector2.new(mouse.X, mouse.Y)
		table.insert(TasksData, {Type = "MousePos", Pos = currentPos, Btn = selectedKeyData.btn, Name = selectedKeyData.text, Delay = delayTime, ActionMode = currentMode})
	end
	refreshTasksUI()
end)

local function addMousePositionDirectly()
	local delayTime = tonumber(timeInput.Text) or 0.1
	if delayTime < 0.01 then delayTime = 0.01 end
	local currentPos = Vector2.new(mouse.X, mouse.Y)
	local currentMode = availableModes[currentModeIndex]
	
	table.insert(TasksData, {Type = "MousePos", Pos = currentPos, Btn = "Button1", Name = "Fixed LeftClick", Delay = delayTime, ActionMode = currentMode})
	refreshTasksUI()
end

closeBtn.MouseButton1Click:Connect(function()
	for id, _ in pairs(ActiveTasks) do ActiveTasks[id] = false end
	for _, data in ipairs(TasksData) do
		if data.ActionBindName then cas:UnbindAction(data.ActionBindName) end
	end
	cas:UnbindAction("MacroMenu_Toggle")
	cas:UnbindAction("MacroMenu_QuickAddU")
	sg:Destroy()
end)

local function handleAction(actionName, inputState, inputObject)
	if inputState ~= Enum.UserInputState.Begin then return Enum.ContextActionResult.Pass end
	if uis:GetFocusedTextBox() then return Enum.ContextActionResult.Pass end
	if actionName == "MacroMenu_Toggle" then
		main.Visible = not main.Visible
	elseif actionName == "MacroMenu_QuickAddU" then
		addMousePositionDirectly()
	end
	return Enum.ContextActionResult.Pass
end

cas:BindAction("MacroMenu_Toggle", handleAction, false, Enum.KeyCode.RightAlt, Enum.KeyCode.P)
cas:BindAction("MacroMenu_QuickAddU", handleAction, false, Enum.KeyCode.U)

uis.InputBegan:Connect(function(input, processed)
	if processed or uis:GetFocusedTextBox() then return end
	if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
	
	if bindingTaskId and TasksData[bindingTaskId] then
		local data = TasksData[bindingTaskId]
		local selectedKey = input.KeyCode
		if selectedKey ~= Enum.KeyCode.U and selectedKey ~= Enum.KeyCode.RightAlt and selectedKey ~= Enum.KeyCode.P then
			data.BindKey = selectedKey
			local uniqueBindName = "TaskBind_" .. tostring(bindingTaskId) .. "_" .. tostring(tick())
			if data.ActionBindName then cas:UnbindAction(data.ActionBindName) end
			data.ActionBindName = uniqueBindName
			cas:BindAction(uniqueBindName, function(actName, state)
				if state == Enum.UserInputState.Begin and not uis:GetFocusedTextBox() then
					if data.TriggerFunc then data.TriggerFunc() end
				end
				return Enum.ContextActionResult.Pass
			end, false, selectedKey)
			bindingTaskId = nil
			refreshTasksUI()
		end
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
	end
end)
