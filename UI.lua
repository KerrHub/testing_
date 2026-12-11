-- Kerr Hub UI Library (Expanded Combat + All Icon Names + Auto Resolver + Custom Toggle Logo + Solid UI)
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local TOGGLE_LOGO_URL = "https://raw.githubusercontent.com/KerrHub/Kerrhub.png/refs/heads/main/SAVE_20261212_022758.jpg"

-- Comprehensive icon registry covering Combat, Movement/Aim, Items/Loot, UI/Actions, and Settings
local IconRegistry = {
	-- Combat & Weapons
	combat = "rbxassetid://3926307971",
	fight = "rbxassetid://3926307971",
	battle = "rbxassetid://3926307971",
	pvp = "rbxassetid://3926307971",
	attack = "rbxassetid://3926307971",
	sword = "rbxassetid://3926307971",
	swords = "rbxassetid://3926307971",
	blade = "rbxassetid://3926307971",
	slash = "rbxassetid://3926307971",
	melee = "rbxassetid://3926307971",
	gun = "rbxassetid://3926305904",
	guns = "rbxassetid://3926305904",
	weapon = "rbxassetid://3926305904",
	weapons = "rbxassetid://3926305904",
	ranged = "rbxassetid://3926305904",
	shoot = "rbxassetid://3926305904",
	aim = "rbxassetid://3926307971",
	aimbot = "rbxassetid://3926307971",
	silentaim = "rbxassetid://3926307971",
	target = "rbxassetid://3926307971",
	lockon = "rbxassetid://3926307971",
	hitbox = "rbxassetid://3926307971",
	kill = "rbxassetid://3926307971",
	killstreak = "rbxassetid://3926307971",
	damage = "rbxassetid://3926307971",
	crit = "rbxassetid://3926307971",
	parry = "rbxassetid://3926307971",
	block = "rbxassetid://3926307971",
	dodge = "rbxassetid://3926305904",
	fling = "rbxassetid://3926307971",
	spinbot = "rbxassetid://3926307971",
	recoil = "rbxassetid://3926305904",
	rapidfire = "rbxassetid://3926305904",
	autoequip = "rbxassetid://3926305904",

	-- Movement & Character
	movement = "rbxassetid://3926305904",
	move = "rbxassetid://3926305904",
	fly = "rbxassetid://3926305904",
	flight = "rbxassetid://3926305904",
	speed = "rbxassetid://3926305904",
	walkspeed = "rbxassetid://3926305904",
	jump = "rbxassetid://3926305904",
	jumppower = "rbxassetid://3926305904",
	noclip = "rbxassetid://3926305904",
	teleport = "rbxassetid://3926305904",
	tp = "rbxassetid://3926305904",
	dash = "rbxassetid://3926305904",

	-- Items, Loot, Visuals & Survival
	grab = "rbxassetid://3926305904",
	pickup = "rbxassetid://3926305904",
	collect = "rbxassetid://3926305904",
	loot = "rbxassetid://3926305904",
	item = "rbxassetid://3926305904",
	items = "rbxassetid://3926305904",
	esp = "rbxassetid://3926307971",
	wallhack = "rbxassetid://3926307971",
	vision = "rbxassetid://3926307971",
	health = "rbxassetid://3926307971",
	hp = "rbxassetid://3926307971",
	heal = "rbxassetid://3926307971",
	shield = "rbxassetid://3926307971",
	armor = "rbxassetid://3926307971",
	defense = "rbxassetid://3926307971",
	antiguard = "rbxassetid://3926307971",

	-- Settings & Customization
	settings = "rbxassetid://3926307971",
	setting = "rbxassetid://3926307971",
	gear = "rbxassetid://3926307971",
	cog = "rbxassetid://3926307971",
	config = "rbxassetid://3926307971",
	configuration = "rbxassetid://3926307971",
	sliders = "rbxassetid://3926307971",
	slider = "rbxassetid://3926307971",
	palette = "rbxassetid://3926307971",
	color = "rbxassetid://3926307971",
	accent = "rbxassetid://3926307971",
	theme = "rbxassetid://3926307971",
	appearance = "rbxassetid://3926307971",
	keybind = "rbxassetid://3926305904",
	bind = "rbxassetid://3926305904",

	-- Actions, Navigation & System
	reset = "rbxassetid://3926305904",
	refresh = "rbxassetid://3926305904",
	reload = "rbxassetid://3926305904",
	search = "rbxassetid://3926305904",
	home = "rbxassetid://3926305904",
	main = "rbxassetid://3926305904",
	play = "rbxassetid://3926305904",
	bolt = "rbxassetid://3926307971",
	star = "rbxassetid://3926307971",
	check = "rbxassetid://3926307971",
	info = "rbxassetid://3926305904",
	folder = "rbxassetid://3926305904",
	user = "rbxassetid://3926305904",
	players = "rbxassetid://3926305904",
	trash = "rbxassetid://3926305904",
	delete = "rbxassetid://3926305904",
	actions = "rbxassetid://3926307971",
	action = "rbxassetid://3926307971",
}

local DefaultTheme = {
	Background = Color3.fromRGB(16, 17, 22),
	Sidebar = Color3.fromRGB(21, 23, 30),
	Card = Color3.fromRGB(27, 29, 38),
	CardHover = Color3.fromRGB(33, 36, 47),
	CardActive = Color3.fromRGB(38, 42, 56),
	Stroke = Color3.fromRGB(44, 48, 62),
	Accent = Color3.fromRGB(99, 102, 241),
	Text = Color3.fromRGB(240, 242, 248),
	SubText = Color3.fromRGB(150, 156, 175),
	ToggleOff = Color3.fromRGB(52, 56, 72),
	Disabled = Color3.fromRGB(95, 100, 118),
}

local Theme = {
	Background = DefaultTheme.Background,
	Sidebar = DefaultTheme.Sidebar,
	Card = DefaultTheme.Card,
	CardHover = DefaultTheme.CardHover,
	CardActive = DefaultTheme.CardActive,
	Stroke = DefaultTheme.Stroke,
	Accent = DefaultTheme.Accent,
	Text = DefaultTheme.Text,
	SubText = DefaultTheme.SubText,
	ToggleOff = DefaultTheme.ToggleOff,
	Disabled = DefaultTheme.Disabled,
}

local SmoothOut = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local PopSpring = TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local FastOut = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local Library = {}
Library.__index = Library

local function normalizeAssetId(val)
	if typeof(val) == "number" then
		return "rbxassetid://" .. tostring(math.floor(val))
	end
	if type(val) ~= "string" then
		return nil
	end
	local trimmed = val:match("^%s*(.-)%s*$")
	if trimmed == "" then
		return nil
	end
	if trimmed:match("^%d+$") then
		return "rbxassetid://" .. trimmed
	end
	if trimmed:match("^rbxassetid://") or trimmed:match("^rbxthumb://") or trimmed:match("^rbxasset://") then
		return trimmed
	end
	return nil
end

local function lookupIconInMap(key, map)
	if type(map) ~= "table" or key == "" then
		return nil
	end
	local compact = key:gsub("[%s_%-]", "")
	if map[key] ~= nil then
		return map[key]
	end
	if map[compact] ~= nil then
		return map[compact]
	end
	for k, v in pairs(map) do
		local lk = string.lower(tostring(k))
		if lk == key or lk:gsub("[%s_%-]", "") == compact then
			return v
		end
	end
	for k, v in pairs(map) do
		local lk = string.lower(tostring(k))
		if #lk >= 3 and (string.find(key, lk, 1, true) ~= nil or string.find(compact, lk:gsub("[%s_%-]", ""), 1, true) ~= nil) then
			return v
		end
	end
	return nil
end

local function resolveIconAsset(iconInput, customMap)
	if iconInput == nil or iconInput == false then
		return nil
	end
	if type(iconInput) == "table" then
		iconInput = iconInput.Icon or iconInput.AssetId or iconInput.Id or iconInput.Name
	end

	local directAsset = normalizeAssetId(iconInput)
	if directAsset then
		return directAsset
	end

	if type(iconInput) == "string" then
		local key = string.lower(iconInput:match("^%s*(.-)%s*$"))
		local customMatch = lookupIconInMap(key, customMap)
		if customMatch ~= nil then
			return resolveIconAsset(customMatch, nil)
		end
		local regMatch = lookupIconInMap(key, IconRegistry)
		if regMatch ~= nil then
			return resolveIconAsset(regMatch, nil)
		end
	end

	return nil
end

function Library:RegisterIcon(name, assetIdOrUrl)
	if type(name) == "string" and name ~= "" then
		IconRegistry[string.lower(name)] = assetIdOrUrl
	end
end

function Library:RegisterIcons(iconsTable)
	if type(iconsTable) == "table" then
		for name, assetIdOrUrl in pairs(iconsTable) do
			if type(name) == "string" and name ~= "" then
				IconRegistry[string.lower(name)] = assetIdOrUrl
			end
		end
	end
end

local function getParentGui()
	local okGetHui, hui = pcall(function()
		return typeof(gethui) == "function" and gethui() or nil
	end)
	if okGetHui and hui then
		return hui
	end

	local okCore, core = pcall(function()
		return CoreGui
	end)
	if okCore and core then
		return core
	end

	return LocalPlayer:WaitForChild("PlayerGui")
end

local function create(className, props, children)
	local inst = Instance.new(className)
	for prop, val in pairs(props or {}) do
		inst[prop] = val
	end
	for _, child in ipairs(children or {}) do
		child.Parent = inst
	end
	return inst
end

local function corner(radius)
	if radius == "round" then
		return create("UICorner", { CornerRadius = UDim.new(1, 0) })
	end
	return create("UICorner", { CornerRadius = UDim.new(0, radius or 8) })
end

local function stroke(color, thickness)
	return create("UIStroke", {
		Color = color or Theme.Stroke,
		Thickness = thickness or 1,
		Transparency = 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
end

local function colorToHex(c3)
	local r = math.clamp(math.floor(c3.R * 255 + 0.5), 0, 255)
	local g = math.clamp(math.floor(c3.G * 255 + 0.5), 0, 255)
	local b = math.clamp(math.floor(c3.B * 255 + 0.5), 0, 255)
	return string.format("#%02X%02X%02X", r, g, b)
end

local function hexToColor(hexStr)
	if type(hexStr) ~= "string" then
		return nil
	end
	local clean = string.gsub(hexStr, "^%s*#?", "")
	if #clean ~= 6 or string.match(clean, "[^0-9A-Fa-f]") then
		return nil
	end
	local r = tonumber(string.sub(clean, 1, 2), 16)
	local g = tonumber(string.sub(clean, 3, 4), 16)
	local b = tonumber(string.sub(clean, 5, 6), 16)
	if not (r and g and b) then
		return nil
	end
	return Color3.fromRGB(r, g, b)
end

local function loadCustomImageAsset(url, cacheFileName)
	if type(url) ~= "string" or url == "" then
		return nil
	end
	local hasHttp = pcall(function()
		return typeof(game.HttpGet) == "function"
	end)
	if hasHttp and typeof(writefile) == "function" and typeof(getcustomasset) == "function" then
		local ok, assetId = pcall(function()
			local body = game:HttpGet(url)
			if type(body) == "string" and #body > 0 then
				if typeof(makefolder) == "function" and (typeof(isfolder) ~= "function" or not isfolder("KerrHub_Assets")) then
					pcall(makefolder, "KerrHub_Assets")
				end
				local filePath = "KerrHub_Assets/" .. tostring(cacheFileName or "toggle_logo.jpg")
				writefile(filePath, body)
				return getcustomasset(filePath)
			end
			return nil
		end)
		if ok and type(assetId) == "string" and assetId ~= "" then
			return assetId
		end
	end
	return nil
end

local function makeDraggable(dragHandle, targetFrame, onTap)
	local dragging = false
	local moved = false
	local activeInput = nil
	local dragStart = Vector3.zero
	local startPos = targetFrame.Position

	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			moved = false
			activeInput = input
			dragStart = input.Position
			startPos = targetFrame.Position
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and input == activeInput and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			if delta.Magnitude > 5 then
				moved = true
			end
			targetFrame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if dragging and input == activeInput then
			local wasMoved = moved
			dragging = false
			activeInput = nil
			if not wasMoved and onTap then
				task.spawn(onTap)
			end
		end
	end)
end

local function makeBottomRightResizable(gripHandle, targetFrame, minSize, maxSize)
	local resizing = false
	local activeInput = nil
	local resizeStart = Vector3.zero
	local startSize = targetFrame.Size

	gripHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			resizing = true
			activeInput = input
			resizeStart = input.Position
			startSize = targetFrame.Size
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if resizing and input == activeInput and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - resizeStart
			local newW = math.clamp(startSize.X.Offset + delta.X, minSize.X, maxSize.X)
			local newH = math.clamp(startSize.Y.Offset + delta.Y, minSize.Y, maxSize.Y)
			targetFrame.Size = UDim2.fromOffset(newW, newH)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if resizing and input == activeInput then
			resizing = false
			activeInput = nil
		end
	end)
end

function Library:CreateWindow(options)
	options = options or {}
	local titleText = options.Title or "KERR HUB"
	local tagText = options.Tag or "v1.0"
	local toggleKey = options.ToggleKey or Enum.KeyCode.RightShift
	local minSize = options.MinSize or Vector2.new(360, 260)
	local maxSize = options.MaxSize or Vector2.new(1280, 860)
	local defaultAccent = typeof(options.Accent) == "Color3" and options.Accent or DefaultTheme.Accent
	local toggleLogoUrl = options.ToggleLogoUrl or TOGGLE_LOGO_URL
	local customIconMap = type(options.Icons) == "table" and options.Icons or {}
	Theme.Accent = defaultAccent

	local parentGui = getParentGui()
	local existing = parentGui:FindFirstChild("KerrHub_UI")
	if existing then
		existing:Destroy()
	end

	local screenGui = create("ScreenGui", {
		Name = "KerrHub_UI",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = parentGui,
	})

	local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800, 600)
	local initW = math.clamp((options.Size and options.Size.X.Offset) or math.floor(viewport.X * 0.78), minSize.X, math.max(minSize.X, viewport.X - 24))
	local initH = math.clamp((options.Size and options.Size.Y.Offset) or math.floor(viewport.Y * 0.76), minSize.Y, math.max(minSize.Y, viewport.Y - 24))
	local baseSize = UDim2.fromOffset(initW, initH)

	local accentListeners = {}
	local function registerAccentElement(callback)
		table.insert(accentListeners, callback)
		callback(Theme.Accent)
	end

	local function resolveIcon(input)
		return resolveIconAsset(input, customIconMap)
	end

	local function createIconLabel(parent, iconInput, sizePx, posUDim2, zIndex, tintByAccent)
		local asset = resolveIcon(iconInput)
		if not asset then
			return nil
		end
		local img = create("ImageLabel", {
			Name = "Icon",
			Image = asset,
			ScaleType = Enum.ScaleType.Fit,
			ImageColor3 = tintByAccent and Theme.Accent or Theme.Text,
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(sizePx, sizePx),
			Position = posUDim2,
			ZIndex = zIndex or 5,
			Parent = parent,
		})
		if tintByAccent then
			registerAccentElement(function(newAccent)
				img.ImageColor3 = newAccent
			end)
		end
		return img
	end

	-- Notifications (Max 3 Active)
	local maxNotifications = 3
	local activeNotifications = {}

	local notifyContainer = create("Frame", {
		Name = "NotifyStack",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 14),
		Size = UDim2.fromOffset(252, 220),
		ZIndex = 60,
		Parent = screenGui,
	}, {
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 7),
		}),
	})

	-- Custom Logo Toggle Button
	local toggleButton = create("TextButton", {
		Name = "RoundToggleButton",
		Text = "KH",
		Font = Enum.Font.GothamBlack,
		TextSize = 15,
		TextColor3 = Theme.Text,
		BackgroundColor3 = Theme.Sidebar,
		ClipsDescendants = true,
		Size = UDim2.fromOffset(54, 54),
		Position = UDim2.new(0, 14, 0, 14),
		ZIndex = 40,
		Active = true,
		AutoButtonColor = false,
		Parent = screenGui,
	}, {
		corner("round"),
		stroke(Theme.Accent, 2),
	})

	local toggleLogoImage = create("ImageLabel", {
		Name = "ToggleLogoImage",
		Image = "",
		ScaleType = Enum.ScaleType.Crop,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Visible = false,
		ZIndex = 41,
		Parent = toggleButton,
	}, {
		corner("round"),
	})

	local function applyToggleLogo(url)
		local customAsset = loadCustomImageAsset(url, "kerrhub_toggle_logo.jpg")
		if customAsset and toggleLogoImage and toggleLogoImage.Parent then
			toggleLogoImage.Image = customAsset
			toggleLogoImage.Visible = true
			toggleButton.Text = ""
		end
	end

	task.spawn(applyToggleLogo, toggleLogoUrl)

	local toggleStroke = toggleButton:FindFirstChildOfClass("UIStroke")
	local toggleScale = create("UIScale", { Scale = 1, Parent = toggleButton })

	-- Main Window
	local mainFrame = create("Frame", {
		Name = "MainFrame",
		Size = baseSize,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundColor3 = Theme.Background,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = screenGui,
	}, {
		corner(10),
		stroke(Theme.Stroke, 1),
	})

	local railWidth = 44
	local topBarHeight = 44

	local iconRail = create("Frame", {
		Name = "IconRail",
		Size = UDim2.new(0, railWidth, 1, 0),
		Position = UDim2.fromOffset(0, 0),
		BackgroundColor3 = Theme.Sidebar,
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = mainFrame,
	}, {
		stroke(Theme.Stroke, 1),
	})

	local brandBadge = create("Frame", {
		Name = "BrandMark",
		BackgroundColor3 = Theme.Card,
		Position = UDim2.fromOffset(8, 8),
		Size = UDim2.fromOffset(28, 28),
		ZIndex = 5,
		Parent = iconRail,
	}, {
		corner(6),
		stroke(Theme.Accent, 1),
	})

	local brandBadgeStroke = brandBadge:FindFirstChildOfClass("UIStroke")

	create("TextLabel", {
		Text = "K",
		Font = Enum.Font.GothamBlack,
		TextSize = 14,
		TextColor3 = Theme.Text,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 6,
		Parent = brandBadge,
	})

	local railButtonsHolder = create("Frame", {
		Name = "RailButtons",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(6, 44),
		Size = UDim2.new(1, -12, 1, -52),
		ZIndex = 5,
		Parent = iconRail,
	}, {
		create("UIListLayout", {
			Padding = UDim.new(0, 6),
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})

	local header = create("Frame", {
		Name = "Header",
		Size = UDim2.new(1, -railWidth, 0, topBarHeight),
		Position = UDim2.fromOffset(railWidth, 0),
		BackgroundColor3 = Theme.Sidebar,
		BorderSizePixel = 0,
		ZIndex = 3,
		Active = true,
		Parent = mainFrame,
	}, {
		stroke(Theme.Stroke, 1),
	})

	create("TextLabel", {
		Text = titleText,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundTransparency = 1,
		ZIndex = 4,
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(0, 96, 1, 0),
		Parent = header,
	})

	local versionPill = create("Frame", {
		BackgroundColor3 = Theme.Card,
		Position = UDim2.fromOffset(104, 12),
		Size = UDim2.fromOffset(40, 20),
		ZIndex = 4,
		Parent = header,
	}, {
		corner(5),
		stroke(Theme.Stroke, 1),
	})

	create("TextLabel", {
		Text = tagText,
		Font = Enum.Font.GothamMedium,
		TextSize = 10,
		TextColor3 = Theme.SubText,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 5,
		Parent = versionPill,
	})

	local subTabHolder = create("Frame", {
		Name = "SubTabHolder",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(152, 9),
		Size = UDim2.new(1, -342, 0, 26),
		ClipsDescendants = true,
		ZIndex = 4,
		Parent = header,
	}, {
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})

	local searchBoxFrame = create("Frame", {
		Name = "SearchBar",
		BackgroundColor3 = Theme.Card,
		Size = UDim2.fromOffset(140, 26),
		Position = UDim2.new(1, -182, 0.5, -13),
		ZIndex = 4,
		Parent = header,
	}, {
		corner(6),
		stroke(Theme.Stroke, 1),
	})

	local searchIcon = create("ImageLabel", {
		Name = "SearchIcon",
		Image = resolveIcon("search") or "rbxassetid://3926305904",
		ImageColor3 = Theme.SubText,
		BackgroundTransparency = 1,
		ZIndex = 5,
		Position = UDim2.fromOffset(6, 5),
		Size = UDim2.fromOffset(14, 14),
		Parent = searchBoxFrame,
	})

	local searchInput = create("TextBox", {
		Name = "SearchInput",
		Text = "",
		PlaceholderText = "Search",
		PlaceholderColor3 = Theme.SubText,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		BackgroundTransparency = 1,
		ZIndex = 5,
		Position = UDim2.fromOffset(24, 0),
		Size = UDim2.new(1, -28, 1, 0),
		Parent = searchBoxFrame,
	})

	local closeBtn = create("TextButton", {
		Text = "—",
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextColor3 = Theme.SubText,
		BackgroundColor3 = Theme.Card,
		Size = UDim2.fromOffset(26, 26),
		Position = UDim2.new(1, -34, 0.5, -13),
		AutoButtonColor = false,
		ZIndex = 4,
		Parent = header,
	}, {
		corner(6),
		stroke(Theme.Stroke, 1),
	})

	local sectionBar = create("Frame", {
		Name = "SectionBar",
		Size = UDim2.new(1, -railWidth, 0, 32),
		Position = UDim2.fromOffset(railWidth, topBarHeight),
		BackgroundColor3 = Theme.Background,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = mainFrame,
	})

	local sectionIcon = create("ImageLabel", {
		Name = "SectionIcon",
		Image = "",
		ScaleType = Enum.ScaleType.Fit,
		ImageColor3 = Theme.Accent,
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(16, 16),
		Position = UDim2.fromOffset(14, 8),
		Visible = false,
		ZIndex = 3,
		Parent = sectionBar,
	})

	local sectionTitleLabel = create("TextLabel", {
		Text = "Settings",
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(14, 4),
		Size = UDim2.new(1, -28, 0, 22),
		ZIndex = 3,
		Parent = sectionBar,
	})

	local contentArea = create("Frame", {
		Name = "ContentArea",
		Size = UDim2.new(1, -railWidth, 1, -(topBarHeight + 32)),
		Position = UDim2.fromOffset(railWidth, topBarHeight + 32),
		BackgroundColor3 = Theme.Background,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = mainFrame,
	})

	local resizeGrip = create("TextButton", {
		Name = "BottomRightResizeGrip",
		Text = "◢",
		Font = Enum.Font.GothamBold,
		TextSize = 16,
		TextColor3 = Theme.SubText,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextYAlignment = Enum.TextYAlignment.Bottom,
		BackgroundColor3 = Theme.Card,
		Size = UDim2.fromOffset(36, 36),
		Position = UDim2.new(1, -38, 1, -38),
		ZIndex = 25,
		Active = true,
		AutoButtonColor = false,
		Parent = mainFrame,
	}, {
		corner(7),
		stroke(Theme.Stroke, 1),
	})

	makeBottomRightResizable(resizeGrip, mainFrame, minSize, maxSize)

	local function setWindowVisible(isVisible)
		mainFrame.Visible = not not isVisible
		TweenService:Create(toggleButton, SmoothOut, {
			BackgroundColor3 = mainFrame.Visible and Theme.Sidebar or Theme.Accent,
		}):Play()
		TweenService:Create(toggleScale, PopSpring, {
			Scale = mainFrame.Visible and 1 or 1.06,
		}):Play()
		task.delay(0.16, function()
			if toggleScale and toggleScale.Parent then
				TweenService:Create(toggleScale, SmoothOut, { Scale = 1 }):Play()
			end
		end)
	end

	registerAccentElement(function(newAccent)
		if toggleStroke then
			toggleStroke.Color = newAccent
		end
		if brandBadgeStroke then
			brandBadgeStroke.Color = newAccent
		end
		sectionIcon.ImageColor3 = newAccent
		if not mainFrame.Visible then
			toggleButton.BackgroundColor3 = newAccent
		end
		if searchInput.Text ~= "" then
			searchIcon.ImageColor3 = newAccent
		end
	end)

	closeBtn.MouseButton1Click:Connect(function()
		setWindowVisible(false)
	end)

	makeDraggable(header, mainFrame, nil)
	makeDraggable(sectionBar, mainFrame, nil)
	makeDraggable(toggleButton, toggleButton, function()
		setWindowVisible(not mainFrame.Visible)
	end)

	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if not gameProcessed and input.KeyCode == toggleKey then
			setWindowVisible(not mainFrame.Visible)
		end
	end)

	local window = {
		Tabs = {},
		ActiveTab = nil,
		DefaultAccent = defaultAccent,
		_syncCallbacks = {},
	}

	local function applySearchFilter()
		local query = string.lower(searchInput.Text or "")
		for _, tabObj in ipairs(window.Tabs) do
			for _, entry in ipairs(tabObj._items) do
				entry.Frame.Visible = (query == "" or string.find(string.lower(entry.Label), query, 1, true) ~= nil)
			end
		end
	end

	searchInput:GetPropertyChangedSignal("Text"):Connect(function()
		searchIcon.ImageColor3 = (searchInput.Text ~= "") and Theme.Accent or Theme.SubText
		applySearchFilter()
	end)

	function window:SetVisible(isVisible)
		setWindowVisible(isVisible)
	end

	function window:SetToggleLogo(url)
		applyToggleLogo(url)
	end

	function window:RegisterIcon(name, assetIdOrUrl)
		if type(name) == "string" and name ~= "" then
			customIconMap[string.lower(name)] = assetIdOrUrl
		end
	end

	function window:RegisterIcons(iconsTable)
		if type(iconsTable) == "table" then
			for name, assetIdOrUrl in pairs(iconsTable) do
				if type(name) == "string" and name ~= "" then
					customIconMap[string.lower(name)] = assetIdOrUrl
				end
			end
		end
	end

	function window:SetAccent(newColor)
		if typeof(newColor) ~= "Color3" then
			return
		end
		Theme.Accent = newColor
		for _, listener in ipairs(accentListeners) do
			pcall(listener, newColor)
		end
	end

	function window:ResetAccent()
		window:SetAccent(window.DefaultAccent)
		for _, cb in ipairs(window._syncCallbacks) do
			pcall(cb, window.DefaultAccent)
		end
	end

	local function dismissNotification(entry)
		if not entry or entry.Dismissed then
			return
		end
		entry.Dismissed = true
		for i, item in ipairs(activeNotifications) do
			if item == entry then
				table.remove(activeNotifications, i)
				break
			end
		end
		if entry.Holder and entry.Holder.Parent then
			entry.Holder:Destroy()
		end
	end

	function window:Notify(cfg)
		cfg = type(cfg) == "table" and cfg or {}
		local nTitle = tostring(cfg.Title or titleText)
		local nMsg = tostring(cfg.Message or cfg.Content or "")
		local duration = math.max(tonumber(cfg.Duration) or 3, 0.5)
		local nAccent = typeof(cfg.Accent) == "Color3" and cfg.Accent or Theme.Accent
		local nIconAsset = resolveIcon(cfg.Icon or nTitle)

		while #activeNotifications >= maxNotifications do
			dismissNotification(activeNotifications[1])
		end

		local cardWidth = 244
		local cardHeight = 64

		local holder = create("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(cardWidth, cardHeight),
			ClipsDescendants = true,
			Parent = notifyContainer,
		})

		local toast = create("Frame", {
			Name = "NotifyCard",
			BackgroundColor3 = Color3.fromRGB(36, 38, 46),
			Position = UDim2.fromOffset(cardWidth + 16, 0),
			Size = UDim2.fromOffset(cardWidth, cardHeight),
			Parent = holder,
		}, {
			corner(6),
			stroke(Color3.fromRGB(64, 68, 82), 1),
		})

		local textLeft = 12
		if nIconAsset then
			create("ImageLabel", {
				Image = nIconAsset,
				ScaleType = Enum.ScaleType.Fit,
				ImageColor3 = nAccent,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(10, 11),
				Size = UDim2.fromOffset(18, 18),
				Parent = toast,
			})
			textLeft = 34
		end

		create("TextLabel", {
			Text = nTitle,
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			TextColor3 = Color3.fromRGB(242, 244, 248),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(textLeft, 9),
			Size = UDim2.new(1, -(textLeft + 10), 0, 15),
			Parent = toast,
		})

		create("TextLabel", {
			Text = nMsg,
			Font = Enum.Font.Gotham,
			TextSize = 11,
			TextColor3 = Color3.fromRGB(190, 195, 208),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(textLeft, 25),
			Size = UDim2.new(1, -(textLeft + 10), 0, 16),
			Parent = toast,
		})

		local barTrack = create("Frame", {
			BackgroundColor3 = Color3.fromRGB(62, 66, 80),
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(12, 50),
			Size = UDim2.new(1, -24, 0, 5),
			Parent = toast,
		}, {
			corner("round"),
		})

		local barFill = create("Frame", {
			BackgroundColor3 = nAccent,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 1, 0),
			Parent = barTrack,
		}, {
			corner("round"),
		})

		local entry = { Holder = holder, Dismissed = false }
		table.insert(activeNotifications, entry)

		TweenService:Create(toast, SmoothOut, { Position = UDim2.fromOffset(0, 0) }):Play()
		TweenService:Create(barFill, TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), {
			Size = UDim2.new(0, 0, 1, 0),
		}):Play()

		task.delay(duration, function()
			dismissNotification(entry)
		end)
	end

	function window:CreateTab(tabConfig, railShortText)
		local tabName = "Tab"
		local tabIconInput = nil
		local shortText = railShortText

		if type(tabConfig) == "table" then
			tabName = tostring(tabConfig.Name or "Tab")
			tabIconInput = tabConfig.Icon or tabConfig.Image or tabName
			shortText = tabConfig.RailText or tabConfig.ShortText or shortText
		else
			tabName = tostring(tabConfig or "Tab")
			tabIconInput = tabName
		end

		local resolvedTabIcon = resolveIcon(tabIconInput)

		local page = create("ScrollingFrame", {
			Name = tabName .. "_Page",
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			ScrollBarThickness = 3,
			ScrollBarImageColor3 = Theme.Accent,
			CanvasSize = UDim2.fromOffset(0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			Visible = false,
			BorderSizePixel = 0,
			Parent = contentArea,
		}, {
			create("UIPadding", {
				PaddingTop = UDim.new(0, 6),
				PaddingLeft = UDim.new(0, 12),
				PaddingRight = UDim.new(0, 12),
				PaddingBottom = UDim.new(0, 44),
			}),
		})

		local columnsGrid = create("Frame", {
			Name = "ColumnsGrid",
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			Parent = page,
		}, {
			create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, 12),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
		})

		local function makeColumn(colName)
			return create("Frame", {
				Name = colName,
				BackgroundColor3 = Theme.Sidebar,
				Size = UDim2.new(0.5, -6, 0, 0),
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				Parent = columnsGrid,
			}, {
				corner(8),
				stroke(Theme.Stroke, 1),
				create("UIListLayout", {
					Padding = UDim.new(0, 8),
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
				create("UIPadding", {
					PaddingTop = UDim.new(0, 10),
					PaddingLeft = UDim.new(0, 10),
					PaddingRight = UDim.new(0, 10),
					PaddingBottom = UDim.new(0, 12),
				}),
			})
		end

		local leftColumn = makeColumn("LeftColumn")
		local rightColumn = makeColumn("RightColumn")

		registerAccentElement(function(newAccent)
			page.ScrollBarImageColor3 = newAccent
		end)

		local railBtn = create("TextButton", {
			Name = tabName .. "_RailBtn",
			Text = resolvedTabIcon and "" or tostring(shortText or string.sub(tabName, 1, 2)),
			Font = Enum.Font.GothamBold,
			TextSize = 11,
			TextColor3 = Theme.SubText,
			BackgroundColor3 = Theme.Card,
			Size = UDim2.fromOffset(30, 30),
			AutoButtonColor = false,
			ZIndex = 6,
			Parent = railButtonsHolder,
		}, {
			corner(6),
			stroke(Theme.Stroke, 1),
		})

		if resolvedTabIcon then
			create("ImageLabel", {
				Image = resolvedTabIcon,
				ScaleType = Enum.ScaleType.Fit,
				ImageColor3 = Theme.Text,
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(16, 16),
				ZIndex = 7,
				Parent = railBtn,
			})
		end

		local subPillBtn = create("TextButton", {
			Name = tabName .. "_Pill",
			Text = resolvedTabIcon and ("  " .. tabName) or tabName,
			Font = Enum.Font.GothamMedium,
			TextSize = 11,
			TextColor3 = Theme.SubText,
			BackgroundColor3 = Theme.Card,
			Size = UDim2.fromOffset(resolvedTabIcon and 96 or 82, 24),
			AutoButtonColor = false,
			ZIndex = 5,
			Parent = subTabHolder,
		}, {
			corner(6),
			stroke(Theme.Stroke, 1),
		})

		if resolvedTabIcon then
			create("ImageLabel", {
				Image = resolvedTabIcon,
				ScaleType = Enum.ScaleType.Fit,
				ImageColor3 = Theme.Accent,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(7, 5),
				Size = UDim2.fromOffset(14, 14),
				ZIndex = 6,
				Parent = subPillBtn,
			})
		end

		local function selectTab()
			for _, t in ipairs(window.Tabs) do
				t.Page.Visible = false
				TweenService:Create(t.RailButton, SmoothOut, {
					BackgroundColor3 = Theme.Card,
					TextColor3 = Theme.SubText,
				}):Play()
				TweenService:Create(t.PillButton, SmoothOut, {
					BackgroundColor3 = Theme.Card,
					TextColor3 = Theme.SubText,
				}):Play()
			end
			page.Visible = true
			sectionTitleLabel.Text = tabName
			if resolvedTabIcon then
				sectionIcon.Image = resolvedTabIcon
				sectionIcon.Visible = true
				sectionTitleLabel.Position = UDim2.fromOffset(36, 4)
			else
				sectionIcon.Visible = false
				sectionTitleLabel.Position = UDim2.fromOffset(14, 4)
			end
			TweenService:Create(railBtn, SmoothOut, {
				BackgroundColor3 = Theme.Accent,
				TextColor3 = Theme.Text,
			}):Play()
			TweenService:Create(subPillBtn, SmoothOut, {
				BackgroundColor3 = Theme.CardActive,
				TextColor3 = Theme.Text,
			}):Play()
			window.ActiveTab = tabName
			applySearchFilter()
		end

		railBtn.MouseButton1Click:Connect(selectTab)
		subPillBtn.MouseButton1Click:Connect(selectTab)

		local tabObj = {
			Name = tabName,
			Icon = resolvedTabIcon,
			Page = page,
			LeftColumn = leftColumn,
			RightColumn = rightColumn,
			RailButton = railBtn,
			PillButton = subPillBtn,
			_items = {},
		}
		table.insert(window.Tabs, tabObj)

		if #window.Tabs == 1 then
			selectTab()
		end

		local function getParentCol(cfg)
			if cfg and tostring(cfg.Side or cfg.Column or ""):lower() == "right" then
				return rightColumn
			end
			return leftColumn
		end

		local function registerItem(frame, itemLabel)
			table.insert(tabObj._items, {
				Frame = frame,
				Label = tostring(itemLabel or ""),
			})
		end

		local function addCardIcon(parentCard, iconInput, yOffset)
			local asset = resolveIcon(iconInput)
			if not asset then
				return 10
			end
			createIconLabel(parentCard, asset, 15, UDim2.fromOffset(10, yOffset or 10.5), 4, true)
			return 30
		end

		function tabObj:AddSection(cfg)
			cfg = type(cfg) == "table" and cfg or { Name = tostring(cfg or "SECTION") }
			local parentCol = getParentCol(cfg)
			local secName = string.upper(tostring(cfg.Name or "SECTION"))
			local secIconAsset = resolveIcon(cfg.Icon or secName)

			local holder = create("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 16),
				Parent = parentCol,
			})

			local textX = 0
			if secIconAsset then
				createIconLabel(holder, secIconAsset, 13, UDim2.fromOffset(0, 1.5), 3, true)
				textX = 18
			end

			create("TextLabel", {
				Text = secName,
				Font = Enum.Font.GothamBold,
				TextSize = 10,
				TextColor3 = Theme.SubText,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(textX, 0),
				Size = UDim2.new(1, -textX, 1, 0),
				Parent = holder,
			})

			registerItem(holder, secName)
			return holder
		end

		function tabObj:AddButton(cfg)
			cfg = cfg or {}
			local parentCol = getParentCol(cfg)
			local itemName = cfg.Name or "Button"
			local actionText = tostring(cfg.ActionText or "Run")

			local btnCard = create("TextButton", {
				Text = "",
				BackgroundColor3 = Theme.Card,
				Size = UDim2.new(1, 0, 0, 36),
				AutoButtonColor = false,
				Parent = parentCol,
			}, {
				corner(7),
				stroke(Theme.Stroke, 1),
			})

			local labelX = addCardIcon(btnCard, cfg.Icon or itemName, 10.5)

			create("TextLabel", {
				Text = itemName,
				Font = Enum.Font.GothamMedium,
				TextSize = 12,
				TextColor3 = Theme.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(labelX, 0),
				Size = UDim2.new(1, -(labelX + 58), 1, 0),
				Parent = btnCard,
			})

			local runLabel = create("TextLabel", {
				Text = actionText,
				Font = Enum.Font.GothamBold,
				TextSize = 11,
				TextColor3 = Theme.Accent,
				BackgroundTransparency = 1,
				Position = UDim2.new(1, -54, 0, 0),
				Size = UDim2.fromOffset(44, 36),
				Parent = btnCard,
			})

			registerAccentElement(function(newAccent)
				runLabel.TextColor3 = newAccent
			end)

			btnCard.MouseButton1Click:Connect(function()
				if cfg.Callback then
					task.spawn(cfg.Callback)
				end
			end)

			registerItem(btnCard, itemName)
			return btnCard
		end

		function tabObj:AddToggle(cfg)
			cfg = cfg or {}
			local parentCol = getParentCol(cfg)
			local itemName = cfg.Name or "Toggle"
			local state = cfg.Default == true

			local card = create("Frame", {
				BackgroundColor3 = Theme.Card,
				Size = UDim2.new(1, 0, 0, 36),
				Parent = parentCol,
			}, {
				corner(7),
				stroke(Theme.Stroke, 1),
			})

			local labelX = addCardIcon(card, cfg.Icon or itemName, 10.5)

			create("TextLabel", {
				Text = itemName,
				Font = Enum.Font.GothamMedium,
				TextSize = 12,
				TextColor3 = Theme.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(labelX, 0),
				Size = UDim2.new(1, -(labelX + 46), 1, 0),
				Parent = card,
			})

			local switch = create("TextButton", {
				Text = "",
				BackgroundColor3 = state and Theme.Accent or Theme.ToggleOff,
				Size = UDim2.fromOffset(36, 18),
				Position = UDim2.new(1, -46, 0.5, -9),
				AutoButtonColor = false,
				Parent = card,
			}, {
				corner(9),
			})

			local knob = create("Frame", {
				Size = UDim2.fromOffset(14, 14),
				Position = state and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2),
				BackgroundColor3 = Theme.Text,
				Parent = switch,
			}, {
				corner(7),
			})

			local knobScale = create("UIScale", { Scale = 1, Parent = knob })

			local function setState(newState, fireCallback)
				state = not not newState
				TweenService:Create(switch, SmoothOut, {
					BackgroundColor3 = state and Theme.Accent or Theme.ToggleOff,
				}):Play()
				TweenService:Create(knob, PopSpring, {
					Position = state and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2),
				}):Play()
				TweenService:Create(knobScale, FastOut, { Scale = 1.15 }):Play()
				task.delay(0.11, function()
					if knobScale and knobScale.Parent then
						TweenService:Create(knobScale, PopSpring, { Scale = 1 }):Play()
					end
				end)

				if fireCallback and cfg.Callback then
					task.spawn(cfg.Callback, state)
				end
			end

			registerAccentElement(function(newAccent)
				if state then
					switch.BackgroundColor3 = newAccent
				end
			end)

			switch.MouseButton1Click:Connect(function()
				setState(not state, true)
			end)

			registerItem(card, itemName)
			return {
				Set = function(_, v)
					setState(v, true)
				end,
				Get = function()
					return state
				end,
			}
		end

		function tabObj:AddSlider(cfg)
			cfg = cfg or {}
			local parentCol = getParentCol(cfg)
			local itemName = cfg.Name or "Slider"
			local minVal = tonumber(cfg.Min) or 0
			local maxVal = tonumber(cfg.Max) or 100
			if maxVal <= minVal then
				maxVal = minVal + 1
			end
			local decimals = math.max(tonumber(cfg.Decimals) or 0, 0)
			local stepScale = 10 ^ decimals
			local suffix = tostring(cfg.Suffix or "")
			local value = math.clamp(tonumber(cfg.Default) or minVal, minVal, maxVal)
			local enabled = (cfg.Enabled == nil) and true or (cfg.Enabled == true)

			local function formatVal(num)
				if decimals > 0 then
					return string.format("%." .. tostring(decimals) .. "f%s", num, suffix)
				end
				return tostring(math.floor(num + 0.5)) .. suffix
			end

			local card = create("Frame", {
				BackgroundColor3 = Theme.Card,
				Size = UDim2.new(1, 0, 0, 52),
				Parent = parentCol,
			}, {
				corner(7),
				stroke(Theme.Stroke, 1),
			})

			local cardStroke = card:FindFirstChildOfClass("UIStroke")
			local labelX = addCardIcon(card, cfg.Icon or itemName, 6)

			local titleLabel = create("TextLabel", {
				Text = itemName,
				Font = Enum.Font.GothamMedium,
				TextSize = 12,
				TextColor3 = enabled and Theme.Text or Theme.Disabled,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(labelX, 5),
				Size = UDim2.new(0.55, -(labelX + 4), 0, 16),
				Parent = card,
			})

			local valuePill = create("Frame", {
				BackgroundColor3 = Theme.Background,
				Position = UDim2.new(1, -56, 0, 5),
				Size = UDim2.fromOffset(46, 16),
				Parent = card,
			}, {
				corner("round"),
				stroke(enabled and Theme.Accent or Theme.Stroke, 1),
			})

			local pillStroke = valuePill:FindFirstChildOfClass("UIStroke")
			local pillScale = create("UIScale", { Scale = 1, Parent = valuePill })

			local valueLabel = create("TextLabel", {
				Text = formatVal(value),
				Font = Enum.Font.GothamBold,
				TextSize = 10,
				TextColor3 = enabled and Theme.Accent or Theme.Disabled,
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				Parent = valuePill,
			})

			local track = create("Frame", {
				BackgroundColor3 = Theme.ToggleOff,
				Position = UDim2.fromOffset(10, 32),
				Size = UDim2.new(1, -20, 0, 7),
				Parent = card,
			}, {
				corner("round"),
			})

			local initRatio = (value - minVal) / (maxVal - minVal)

			local fill = create("Frame", {
				BackgroundColor3 = enabled and Theme.Accent or Theme.Disabled,
				Size = UDim2.fromScale(initRatio, 1),
				ZIndex = 3,
				Parent = track,
			}, {
				corner("round"),
			})

			local thumbHalo = create("Frame", {
				Size = UDim2.fromOffset(18, 18),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(initRatio, 0, 0.5, 0),
				BackgroundColor3 = Theme.Accent,
				BackgroundTransparency = 0.72,
				ZIndex = 4,
				Parent = track,
			}, {
				corner("round"),
			})

			local thumb = create("Frame", {
				Size = UDim2.fromOffset(12, 12),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				BackgroundColor3 = Theme.Text,
				ZIndex = 5,
				Parent = thumbHalo,
			}, {
				corner("round"),
				stroke(Theme.Accent, 2),
			})

			local thumbStroke = thumb:FindFirstChildOfClass("UIStroke")
			local thumbHaloScale = create("UIScale", { Scale = 1, Parent = thumbHalo })

			registerAccentElement(function(newAccent)
				thumbHalo.BackgroundColor3 = newAccent
				valueLabel.TextColor3 = newAccent
				fill.BackgroundColor3 = newAccent
				if pillStroke then
					pillStroke.Color = newAccent
				end
				if thumbStroke then
					thumbStroke.Color = newAccent
				end
			end)

			local sliding = false
			local activeSlideInput = nil

			local function applyRatioVisual(ratio, animate)
				ratio = math.clamp(ratio, 0, 1)
				local targetFill = UDim2.fromScale(ratio, 1)
				local targetHalo = UDim2.new(ratio, 0, 0.5, 0)
				if animate then
					TweenService:Create(fill, SmoothOut, { Size = targetFill }):Play()
					TweenService:Create(thumbHalo, SmoothOut, { Position = targetHalo }):Play()
				else
					fill.Size = targetFill
					thumbHalo.Position = targetHalo
				end
			end

			local function applyValue(newVal, animate, fireCallback)
				value = math.clamp(tonumber(newVal) or minVal, minVal, maxVal)
				value = math.clamp(math.floor(value * stepScale + 0.5) / stepScale, minVal, maxVal)
				applyRatioVisual((value - minVal) / (maxVal - minVal), animate)
				valueLabel.Text = formatVal(value)
				if fireCallback and cfg.Callback then
					task.spawn(cfg.Callback, value, enabled)
				end
			end

			local function updateFromX(inputX, animate)
				if not enabled then
					return
				end
				local rel = math.clamp((inputX - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
				applyValue(minVal + (maxVal - minVal) * rel, animate, true)
			end

			track.InputBegan:Connect(function(input)
				if not enabled then
					return
				end
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					sliding = true
					activeSlideInput = input
					TweenService:Create(thumbHaloScale, PopSpring, { Scale = 1.25 }):Play()
					TweenService:Create(pillScale, PopSpring, { Scale = 1.06 }):Play()
					if cardStroke then
						TweenService:Create(cardStroke, FastOut, { Color = Theme.Accent }):Play()
					end
					updateFromX(input.Position.X, false)
				end
			end)

			UserInputService.InputChanged:Connect(function(input)
				if sliding and input == activeSlideInput and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
					updateFromX(input.Position.X, false)
				end
			end)

			UserInputService.InputEnded:Connect(function(input)
				if sliding and input == activeSlideInput then
					sliding = false
					activeSlideInput = nil
					TweenService:Create(thumbHaloScale, PopSpring, { Scale = 1 }):Play()
					TweenService:Create(pillScale, SmoothOut, { Scale = 1 }):Play()
					if cardStroke then
						TweenService:Create(cardStroke, SmoothOut, { Color = Theme.Stroke }):Play()
					end
				end
			end)

			registerItem(card, itemName)
			return {
				Set = function(_, v, fireCallback)
					applyValue(v, true, fireCallback == true)
				end,
				Get = function()
					return value
				end,
			}
		end

		function tabObj:AddDropdown(cfg)
			cfg = cfg or {}
			local parentCol = getParentCol(cfg)
			local itemName = cfg.Name or "Dropdown"
			local optionsList = type(cfg.Options) == "table" and cfg.Options or {}
			local selected = nil

			if type(cfg.Default) == "number" then
				selected = optionsList[cfg.Default]
			elseif type(cfg.Default) == "string" then
				for _, opt in ipairs(optionsList) do
					if opt == cfg.Default then
						selected = opt
						break
					end
				end
			end
			if selected == nil and #optionsList > 0 then
				selected = optionsList[1]
			end

			local isOpen = false
			local rowHeight = 26
			local headerHeight = 36

			local card = create("Frame", {
				BackgroundColor3 = Theme.Card,
				Size = UDim2.new(1, 0, 0, headerHeight),
				ClipsDescendants = true,
				Parent = parentCol,
			}, {
				corner(7),
				stroke(Theme.Stroke, 1),
			})

			local topBtn = create("TextButton", {
				Text = "",
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, headerHeight),
				AutoButtonColor = false,
				Parent = card,
			})

			local labelX = addCardIcon(topBtn, cfg.Icon or itemName, 10.5)

			create("TextLabel", {
				Text = itemName,
				Font = Enum.Font.GothamMedium,
				TextSize = 12,
				TextColor3 = Theme.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(labelX, 0),
				Size = UDim2.new(0.45, -(labelX + 4), 1, 0),
				Parent = topBtn,
			})

			local valueBadge = create("TextLabel", {
				Text = tostring(selected or "None") .. "  ▾",
				Font = Enum.Font.GothamBold,
				TextSize = 11,
				TextColor3 = Theme.Accent,
				TextXAlignment = Enum.TextXAlignment.Right,
				TextTruncate = Enum.TextTruncate.AtEnd,
				BackgroundTransparency = 1,
				Position = UDim2.new(0.45, 0, 0, 0),
				Size = UDim2.new(0.55, -10, 1, 0),
				Parent = topBtn,
			})

			local listHolder = create("Frame", {
				Name = "OptionsHolder",
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(8, headerHeight + 2),
				Size = UDim2.new(1, -16, 0, #optionsList * (rowHeight + 4)),
				Parent = card,
			}, {
				create("UIListLayout", {
					Padding = UDim.new(0, 4),
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
			})

			local optionButtons = {}

			local function refreshOptionsVisual()
				for optText, optBtn in pairs(optionButtons) do
					local active = (optText == selected)
					TweenService:Create(optBtn, SmoothOut, {
						BackgroundColor3 = active and Theme.Accent or Theme.Sidebar,
						TextColor3 = active and Theme.Text or Theme.SubText,
					}):Play()
				end
				valueBadge.Text = tostring(selected or "None") .. (isOpen and "  ▴" or "  ▾")
			end

			registerAccentElement(function(newAccent)
				valueBadge.TextColor3 = newAccent
				refreshOptionsVisual()
			end)

			local function setOpen(openState)
				isOpen = not not openState
				local expandedHeight = headerHeight + (isOpen and (#optionsList * (rowHeight + 4) + 10) or 0)
				TweenService:Create(card, PopSpring, {
					Size = UDim2.new(1, 0, 0, expandedHeight),
				}):Play()
				refreshOptionsVisual()
			end

			local function selectOption(optText, fireCallback)
				selected = optText
				refreshOptionsVisual()
				if fireCallback and cfg.Callback then
					task.spawn(cfg.Callback, selected)
				end
			end

			for _, opt in ipairs(optionsList) do
				local optStr = tostring(opt)
				local optBtn = create("TextButton", {
					Text = optStr,
					Font = Enum.Font.GothamMedium,
					TextSize = 11,
					TextColor3 = Theme.SubText,
					BackgroundColor3 = Theme.Sidebar,
					Size = UDim2.new(1, 0, 0, rowHeight),
					AutoButtonColor = false,
					Parent = listHolder,
				}, {
					corner(5),
				})

				optBtn.MouseButton1Click:Connect(function()
					selectOption(optStr, true)
					setOpen(false)
				end)

				optionButtons[optStr] = optBtn
			end

			refreshOptionsVisual()

			topBtn.MouseButton1Click:Connect(function()
				setOpen(not isOpen)
			end)

			registerItem(card, itemName)
			return {
				Set = function(_, newVal)
					selectOption(tostring(newVal), true)
				end,
				Get = function()
					return selected
				end,
			}
		end

		function tabObj:AddColorPicker(cfg)
			cfg = cfg or {}
			local parentCol = getParentCol(cfg)
			local itemName = cfg.Name or "Color"
			local currentColor = typeof(cfg.Default) == "Color3" and cfg.Default or Theme.Accent
			local applyToTheme = cfg.ApplyToTheme ~= false

			local h, s, v = Color3.toHSV(currentColor)
			local isOpen = false
			local collapsedHeight = 38
			local expandedHeight = 196

			local presetSwatches = cfg.Presets or {
				Color3.fromRGB(239, 68, 68),
				Color3.fromRGB(249, 115, 22),
				Color3.fromRGB(234, 179, 8),
				Color3.fromRGB(34, 197, 94),
				Color3.fromRGB(6, 182, 212),
				Color3.fromRGB(99, 102, 241),
				Color3.fromRGB(236, 72, 153),
			}

			local card = create("Frame", {
				BackgroundColor3 = Theme.Card,
				Size = UDim2.new(1, 0, 0, collapsedHeight),
				ClipsDescendants = true,
				Parent = parentCol,
			}, {
				corner(7),
				stroke(Theme.Stroke, 1),
			})

			local topRow = create("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, collapsedHeight),
				Parent = card,
			})

			local labelX = addCardIcon(topRow, cfg.Icon or itemName, 11.5)

			create("TextLabel", {
				Text = itemName,
				Font = Enum.Font.GothamMedium,
				TextSize = 12,
				TextColor3 = Theme.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(labelX, 0),
				Size = UDim2.new(0.42, -(labelX + 4), 1, 0),
				Parent = topRow,
			})

			local swatchRow = create("Frame", {
				BackgroundTransparency = 1,
				Position = UDim2.new(0.42, 0, 0.5, -7),
				Size = UDim2.new(0.58, -48, 0, 14),
				ClipsDescendants = true,
				Parent = topRow,
			}, {
				create("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Right,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Padding = UDim.new(0, 4),
				}),
			})

			local previewBtn = create("TextButton", {
				Text = "",
				BackgroundColor3 = currentColor,
				Size = UDim2.fromOffset(30, 20),
				Position = UDim2.new(1, -40, 0.5, -10),
				AutoButtonColor = false,
				Parent = topRow,
			}, {
				corner(5),
				stroke(Theme.Text, 1),
			})

			local pickerBody = create("Frame", {
				BackgroundColor3 = Theme.Background,
				Position = UDim2.fromOffset(8, collapsedHeight + 2),
				Size = UDim2.new(1, -16, 0, expandedHeight - collapsedHeight - 10),
				Parent = card,
			}, {
				corner(6),
				stroke(Theme.Stroke, 1),
			})

			local svBox = create("Frame", {
				Name = "SVBox",
				BackgroundColor3 = Color3.fromHSV(h, 1, 1),
				Position = UDim2.fromOffset(8, 8),
				Size = UDim2.new(1, -16, 0, 86),
				Parent = pickerBody,
			}, {
				corner(5),
			})

			create("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderSizePixel = 0,
				ZIndex = 2,
				Parent = svBox,
			}, {
				corner(5),
				create("UIGradient", {
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(1, 1),
					}),
				}),
			})

			create("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Color3.new(0, 0, 0),
				BorderSizePixel = 0,
				ZIndex = 3,
				Parent = svBox,
			}, {
				corner(5),
				create("UIGradient", {
					Rotation = 90,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(1, 0),
					}),
				}),
			})

			local svCursor = create("Frame", {
				Size = UDim2.fromOffset(11, 11),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(s, 1 - v),
				BackgroundColor3 = Color3.new(1, 1, 1),
				ZIndex = 5,
				Parent = svBox,
			}, {
				corner("round"),
				stroke(Color3.new(0, 0, 0), 2),
			})

			local hueBar = create("Frame", {
				Name = "HueBar",
				Position = UDim2.fromOffset(8, 102),
				Size = UDim2.new(1, -94, 0, 11),
				BorderSizePixel = 0,
				Parent = pickerBody,
			}, {
				corner("round"),
				create("UIGradient", {
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 1, 1)),
						ColorSequenceKeypoint.new(0.17, Color3.fromHSV(0.17, 1, 1)),
						ColorSequenceKeypoint.new(0.33, Color3.fromHSV(0.33, 1, 1)),
						ColorSequenceKeypoint.new(0.5, Color3.fromHSV(0.5, 1, 1)),
						ColorSequenceKeypoint.new(0.67, Color3.fromHSV(0.67, 1, 1)),
						ColorSequenceKeypoint.new(0.83, Color3.fromHSV(0.83, 1, 1)),
						ColorSequenceKeypoint.new(1, Color3.fromHSV(1, 1, 1)),
					}),
				}),
			})

			local hueKnob = create("Frame", {
				Size = UDim2.fromOffset(11, 13),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(h, 0, 0.5, 0),
				BackgroundColor3 = Theme.Text,
				ZIndex = 4,
				Parent = hueBar,
			}, {
				corner("round"),
				stroke(Color3.new(0, 0, 0), 1.5),
			})

			local hexFrame = create("Frame", {
				BackgroundColor3 = Theme.Card,
				Position = UDim2.new(1, -80, 0, 97),
				Size = UDim2.fromOffset(72, 20),
				Parent = pickerBody,
			}, {
				corner(5),
				stroke(Theme.Stroke, 1),
			})

			local hexBox = create("TextBox", {
				Text = colorToHex(currentColor),
				Font = Enum.Font.GothamBold,
				TextSize = 10,
				TextColor3 = Theme.Text,
				BackgroundTransparency = 1,
				ClearTextOnFocus = false,
				Size = UDim2.fromScale(1, 1),
				Parent = hexFrame,
			})

			local function syncColorVisuals(fireCallback)
				currentColor = Color3.fromHSV(h, s, v)
				svBox.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
				svCursor.Position = UDim2.fromScale(s, 1 - v)
				hueKnob.Position = UDim2.new(h, 0, 0.5, 0)
				previewBtn.BackgroundColor3 = currentColor
				hexBox.Text = colorToHex(currentColor)

				if applyToTheme then
					window:SetAccent(currentColor)
				end

				if fireCallback and cfg.Callback then
					task.spawn(cfg.Callback, currentColor, colorToHex(currentColor))
				end
			end

			for _, presetCol in ipairs(presetSwatches) do
				if typeof(presetCol) == "Color3" then
					local dot = create("TextButton", {
						Text = "",
						BackgroundColor3 = presetCol,
						Size = UDim2.fromOffset(12, 12),
						AutoButtonColor = false,
						Parent = swatchRow,
					}, {
						corner("round"),
					})

					dot.MouseButton1Click:Connect(function()
						h, s, v = Color3.toHSV(presetCol)
						syncColorVisuals(true)
					end)
				end
			end

			local draggingSV = false
			local activeSVInput = nil

			local function updateSV(pos)
				s = math.clamp((pos.X - svBox.AbsolutePosition.X) / math.max(svBox.AbsoluteSize.X, 1), 0, 1)
				v = 1 - math.clamp((pos.Y - svBox.AbsolutePosition.Y) / math.max(svBox.AbsoluteSize.Y, 1), 0, 1)
				syncColorVisuals(true)
			end

			svBox.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					draggingSV = true
					activeSVInput = input
					updateSV(input.Position)
				end
			end)

			local draggingHue = false
			local activeHueInput = nil

			local function updateHue(posX)
				h = math.clamp((posX - hueBar.AbsolutePosition.X) / math.max(hueBar.AbsoluteSize.X, 1), 0, 1)
				syncColorVisuals(true)
			end

			hueBar.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					draggingHue = true
					activeHueInput = input
					updateHue(input.Position.X)
				end
			end)

			UserInputService.InputChanged:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
					if draggingSV and input == activeSVInput then
						updateSV(input.Position)
					elseif draggingHue and input == activeHueInput then
						updateHue(input.Position.X)
					end
				end
			end)

			UserInputService.InputEnded:Connect(function(input)
				if input == activeSVInput then
					draggingSV = false
					activeSVInput = nil
				end
				if input == activeHueInput then
					draggingHue = false
					activeHueInput = nil
				end
			end)

			hexBox.FocusLost:Connect(function()
				local parsed = hexToColor(hexBox.Text)
				if parsed then
					h, s, v = Color3.toHSV(parsed)
					syncColorVisuals(true)
				else
					hexBox.Text = colorToHex(currentColor)
				end
			end)

			previewBtn.MouseButton1Click:Connect(function()
				isOpen = not isOpen
				TweenService:Create(card, PopSpring, {
					Size = UDim2.new(1, 0, 0, isOpen and expandedHeight or collapsedHeight),
				}):Play()
			end)

			local function setColorInternal(newCol, fireCallback)
				if typeof(newCol) == "Color3" then
					h, s, v = Color3.toHSV(newCol)
					syncColorVisuals(fireCallback)
				end
			end

			table.insert(window._syncCallbacks, function(resetAccent)
				setColorInternal(resetAccent, false)
			end)

			syncColorVisuals(false)
			registerItem(card, itemName)

			return {
				Set = function(_, newCol, fireCallback)
					setColorInternal(newCol, fireCallback ~= false)
				end,
				Get = function()
					return currentColor
				end,
			}
		end

		function tabObj:AddResetButton(cfg)
			cfg = cfg or {}
			return tabObj:AddButton({
				Name = cfg.Name or "Reset",
				Icon = cfg.Icon or "reset",
				Side = cfg.Side or "Right",
				ActionText = cfg.ActionText or "Reset",
				Callback = function()
					window:ResetAccent()
					if cfg.Callback then
						task.spawn(cfg.Callback)
					end
					window:Notify({
						Title = "Reset Complete",
						Message = "Default accent restored",
						Icon = "reset",
						Duration = 2,
						Accent = window.DefaultAccent,
					})
				end,
			})
		end

		return tabObj
	end

	return window
end

-- Setup with Settings icons + automatic combat & general icon name / Roblox asset ID support
local Win = Library:CreateWindow({
	Title = "KERR HUB",
	Tag = "v1.0",
	ToggleKey = Enum.KeyCode.RightShift,
	ToggleLogoUrl = TOGGLE_LOGO_URL,
	Icons = {
		-- Customize any icon name or Roblox asset ID here (e.g. sword = 123456789 or "rbxassetid://123456789")
		settings = "rbxassetid://3926307971",
		combat = "rbxassetid://3926307971",
	},
})

local SettingsTab = Win:CreateTab({ Name = "Settings", Icon = "settings", RailText = "ST" })

SettingsTab:AddSection({ Name = "APPEARANCE", Icon = "palette", Side = "Left" })
SettingsTab:AddColorPicker({
	Name = "Custom Accent",
	Icon = "palette",
	Side = "Left",
	Default = Theme.Accent,
	ApplyToTheme = true,
	Callback = function(color, hex)
		Win:Notify({
			Title = "Accent Updated",
			Message = "Color set to " .. hex,
			Icon = "palette",
			Duration = 2,
			Accent = color,
		})
	end,
})

SettingsTab:AddSection({ Name = "ACTIONS", Icon = "settings", Side = "Right" })
SettingsTab:AddResetButton({
	Name = "Reset",
	Icon = "reset",
	Side = "Right",
})
