-- The intro must work before Shared, the plot and the character replicate.
local first = game:GetService("ReplicatedFirst")
require(first:WaitForChild("Locale"))
local player = game:GetService("Players").LocalPlayer
local gui = player:WaitForChild("PlayerGui")
local tweens = game:GetService("TweenService")
local input = game:GetService("UserInputService")
local run = game:GetService("RunService")
local rgb, scale, px = Color3.fromRGB, UDim2.fromScale, UDim2.fromOffset
local center = Vector2.new(0.5, 0.5)
local ink, cream, gold = rgb(14, 44, 45), rgb(255, 249, 226), rgb(255, 211, 39)
local screen = Instance.new("ScreenGui")
screen.Name = "ZooLoading"
screen.ResetOnSpawn = false
screen.DisplayOrder = 1000
screen.ScreenInsets = Enum.ScreenInsets.None
screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local function create(class, parent, name, pos, size, color, radius)
	local item = Instance.new(class)
	item.Name = name
	item.AnchorPoint = center
	item.Position = pos
	item.Size = size
	item.BorderSizePixel = 0
	item.BackgroundTransparency = color and 0 or 1
	item.BackgroundColor3 = color or cream
	if radius then
		local round = Instance.new("UICorner")
		round.CornerRadius = UDim.new(0.0, radius)
		round.Parent = item
	end
	item.Parent = parent
	return item
end
local function shape(parent, x, y, w, h, color, angle)
	local item = create("Frame", parent, "Shape", px(x, y), px(w, h), color, math.max(w, h))
	item.Rotation = angle or 0
	return item
end
local function text(parent, name, str, x, y, w, h, color)
	local label = create("TextLabel", parent, name, px(x, y), px(w, h))
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.TextColor3 = color
	label.Text = str
	return label
end
local function animate(item, duration, goal, repeatMotion)
	local info = TweenInfo.new(
		duration,
		Enum.EasingStyle.Sine,
		Enum.EasingDirection.InOut,
		repeatMotion and -1 or 0,
		repeatMotion or false
	)
	local tween = tweens:Create(item, info, goal)
	tween:Play()
	return tween
end
local sky = create("Frame", screen, "Sky", scale(0.5, 0.5), scale(1, 1), Color3.new(1, 1, 1))
sky.Active = true
local gradient = Instance.new("UIGradient")
gradient.Color = ColorSequence.new(rgb(89, 202, 203), rgb(255, 242, 176))
gradient.Rotation = 90
gradient.Parent = sky
local sun = create("Frame", sky, "Sun", scale(0.78, 0.22), px(116, 116), cream, 70)
for i = 1, 3 do
	local halo = shape(sun, 58, 58, 120 + i * 24, 120 + i * 24, cream)
	halo.BackgroundTransparency = 0.85
end
for _, side in { -1, 1 } do
	local cloud = create("Frame", sky, "Cloud", scale(0.5 + 0.32 * side, side == 1 and 0.24 or 0.35), px(150, 54))
	shape(cloud, 75, 34, 144, 31, cream)
	shape(cloud, 61, 23, 54, 49, cream)
	shape(cloud, 100, 26, 45, 39, cream)
	animate(cloud, 4, { Position = cloud.Position + px(32 * side, 0) }, true)
end
for i, tint in { rgb(70, 161, 126), rgb(37, 124, 99), rgb(23, 88, 76), ink } do
	for _, side in { -1, 1 } do
		local hill = create(
			"Frame",
			sky,
			"Hill",
			scale(0.5 + side * 0.48, 0.99 + i * 0.093 + side * 0.035),
			scale(1.6, 1.13),
			tint,
			2000
		)
		hill.Rotation = side * (i % 2 == 0 and -9 or 3)
	end
end
local panel = create("Frame", sky, "Welcome", scale(0.5, 0.5), px(520, 480))
local fit = Instance.new("UIScale")
fit.Parent = panel
local function resize()
	local size = sky.AbsoluteSize
	fit.Scale = math.clamp(math.min(size.X / 550, size.Y / 540), 0.35, 1.45)
end
sky:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
-- A sleepy lion cub peeking over the park sign.
local lion = create("Frame", panel, "Cub", px(260, 123), px(200, 200))
local brown = rgb(109, 55, 34)
for i = 1, 12 do
	local t = i * math.pi / 6
	shape(lion, 100 + math.cos(t) * 72, 100 + math.sin(t) * 72, 70, 70, rgb(192, 48, 21))
end
shape(lion, 100, 100, 179, 179, rgb(248, 86, 24))
for _, s in { -1, 1 } do
	shape(lion, 100 + s * 58, 48, 47, 47, gold)
	shape(lion, 100 + s * 58, 48, 29, 29, brown)
end
shape(lion, 100, 102, 144, 138, gold)
for _, s in { -1, 1 } do
	local eye = shape(lion, 100 + s * 31, 93, 15, 21, brown)
	shape(eye, 5, 6, 5, 5, cream)
	shape(lion, 100 + s * 46, 112, 21, 10, rgb(246, 139, 71))
	shape(lion, 100 + s * 16, 128, 42, 34, cream)
end
shape(lion, 100, 113, 24, 15, brown)
animate(lion, 1.25, { Position = px(260, 114), Rotation = 4 }, true)
create("Frame", panel, "Shadow", px(260, 245), px(456, 87), rgb(14, 64, 59), 24)
local sign = create("Frame", panel, "Sign", px(260, 238), px(456, 87), rgb(0, 105, 93), 24)
text(sign, "Title", "SỞ THÚ CỦA BẠN", 228, 43, 414, 52, cream)
for _, s in { -1, 1 } do
	shape(panel, 260 + s * 78, 198, 49, 33, gold)
end
local status = text(panel, "Status", "Đang mở cổng…", 260, 322, 460, 26, cream)
local track = create("Frame", panel, "Track", px(260, 360), px(358, 15), rgb(12, 64, 60), 9)
local fill = create("Frame", track, "Fill", scale(0, 0.5), scale(0.05, 1), gold, 9)
fill.AnchorPoint = Vector2.new(0, 0.5)
local skip = create("TextButton", panel, "Skip", px(260, 428), px(218, 64), cream, 32)
skip.Text = "Bỏ qua   »"
skip.TextColor3 = ink
skip.Font = Enum.Font.GothamBold
skip.TextSize = 26
screen.Parent = gui
resize()
first:RemoveDefaultLoadingScreen()

-- Count presented frames, so time spent starting Studio doesn't consume the intro.
local shown, readyTime = 0, 0
local park
local skipped = false
local function requestSkip()
	skipped = true
	skip.Visible = false
end
skip.Activated:Connect(requestSkip)
local key = input.InputBegan:Connect(function(event, processed)
	if not processed and (event.KeyCode == Enum.KeyCode.Return or event.KeyCode == Enum.KeyCode.ButtonA) then
		requestSkip()
	end
end)
local stage = 0
local captions = {
	"Đang mở cổng…",
	"Đang chuẩn bị sở thú…",
	"Đang đón bạn vào vườn…",
	"Chào mừng bạn!",
}
while screen.Parent do
	local dt = math.min(run.RenderStepped:Wait(), 1 / 24)
	shown += dt
	local plots = workspace:FindFirstChild("Zoos")
	local zoo = plots and plots:FindFirstChild("Zoo_" .. player.UserId)
	local char = player.Character
	local spawned = char and char:FindFirstChild("HumanoidRootPart")
	local n = 1
	if game:IsLoaded() then
		n = 2
	end
	if n == 2 and zoo and zoo:FindFirstChild("Ground") and zoo:GetAttribute("Layout") then
		n = 3
	end
	if n == 3 and spawned and gui:FindFirstChild("ZooUI") then
		n = 4
	end
	if n == 4 then
		park = zoo
		readyTime += dt
	end
	local progress = math.min(({ 0.16, 0.4, 0.72, 1 })[n], 0.05 + 0.95 * math.min(1, shown / 3.6))
	fill.Size = scale(progress, 1)
	local chapter = math.min(n, 1 + math.floor(shown / 1.1))
	if chapter ~= stage then
		stage = chapter
		status.Text = captions[chapter]
	end
	if skipped or shown >= 18 or (stage == 4 and readyTime >= 2.5 and shown >= 4.1) then
		break
	end
end

local function flyIn()
	local camera = workspace.CurrentCamera
	local ground = park and park:FindFirstChild("Ground")
	local hud = gui:FindFirstChild("ZooUI")
	if not camera or not ground or not hud or skipped then
		return
	end
	local enabled = hud.Enabled
	hud.Enabled = false
	local labels = {}
	for _, obj in park:GetDescendants() do
		if obj:IsA("BillboardGui") and obj.Enabled then
			table.insert(labels, obj)
			obj.Enabled = false
		end
	end
	local cf = ground.CFrame
	local arrival = player.Character and cf:PointToObjectSpace(player.Character:GetPivot().Position) or Vector3.new(0, 3, 54)
	local elapsed = 0
	local duration = 2.65
	local bars = {}
	for _, side in { -1, 1 } do
		local bar = create("Frame", screen, "Cinema", scale(0.5, 0.5 + 0.47 * side), scale(1, 0.065), rgb(7, 28, 34))
		table.insert(bars, bar)
	end
	local caption = text(screen, "Arrival", player.DisplayName .. "  •  Sở thú của bạn", 0, 0, 320, 30, cream)
	caption.Size = UDim2.new(0.64, 0, 0.052, 0)
	caption.Position = scale(0.5, 0.76)
	caption.TextStrokeTransparency = 0.25
	skip.Parent = screen
	skip.Size = px(148, 46)
	skip.TextSize = 20
	skip.Position = UDim2.new(0.5, 0, 0.91, 0)
	for _, v in sky:GetDescendants() do
		if v:IsA("GuiObject") then
			local goal = { BackgroundTransparency = 1 }
			if v:IsA("TextLabel") then
				goal.TextTransparency = 1
			end
			animate(v, 0.45, goal)
		end
	end
	animate(sky, 0.45, { BackgroundTransparency = 1 })
	-- Compose over the live player camera and ease back to its current position.
	run:BindToRenderStep("ZooArrival", Enum.RenderPriority.Camera.Value + 4, function(dt)
		elapsed += math.min(dt, 0.06)
		local t = math.min(1, elapsed / duration)
		local u = t * t * (3 - 2 * t)
		local eye = cf * Vector3.new(57,81,96):Lerp(arrival + Vector3.new(0,16,17),u)
		local focus = cf * Vector3.new(0,2,8):Lerp(arrival - Vector3.new(0,0,9),u)
		local blend = math.clamp((t - 0.58) / 0.42, 0, 1)
		camera.CFrame = CFrame.lookAt(eye, focus):Lerp(camera.CFrame, blend * blend * (3 - 2 * blend))
		caption.TextTransparency = blend
		caption.TextStrokeTransparency = 0.25 + 0.75 * blend
		for _, bar in bars do
			bar.BackgroundTransparency = blend
		end
	end)
	repeat
		run.RenderStepped:Wait()
	until skipped or elapsed >= duration or camera ~= workspace.CurrentCamera or not screen.Parent
	run:UnbindFromRenderStep("ZooArrival")
	for _, obj in labels do
		if obj.Parent then obj.Enabled = true end
	end
	hud.Enabled = enabled
end
if not skipped and park then
	flyIn()
else
	for _, item in screen:GetDescendants() do
		if item:IsA("GuiObject") then
			local goal = { BackgroundTransparency = 1 }
			if item:IsA("TextLabel") or item:IsA("TextButton") then
				goal.TextTransparency = 1
			end
			animate(item, 0.18, goal)
		end
	end
	task.wait(0.18)
end
key:Disconnect()
screen:Destroy()
