-- Kerr Hub UI Library (Fixed Layout + Custom Toggle Logo + Auto Icons + Solid UI)
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local TOGGLE_LOGO_URL = "https://raw.githubusercontent.com/KerrHub/Kerrhub.png/refs/heads/main/SAVE_20261212_022758.jpg"

local IconRegistry = {
	settings = "rbxassetid://3926307971",
	gear = "rbxassetid://3926307971",
	cog = "rbxassetid://3926307971",
	palette = "rbxassetid://3926307971",
	color = "rbxassetid://3926307971",
	reset = "rbxassetid://3926305904",
	search = "rbxassetid://3926305904",
	combat = "rbxassetid://3926307971",
	sword = "rbxassetid://3926307971",
	gun = "rbxassetid://3926305904",
	aim = "rbxassetid://3926307971",
	shield = "rbxassetid://3926307971",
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

local function resolveIconAsset(iconInput, customMap)
	if iconInput == nil or iconInput == false then
		return nil
	end
	if type(iconInput) == "table" then
		iconInput = iconInput.Icon or iconInput.AssetId or iconInput.Id or iconInput.Name
	end
	local direct = normalizeAssetId(iconInput)
	if direct then
		return direct
	end
	if type(iconInput) == "string" then
		local key = string.lower(iconInput:match("^%s*(.-)%s*$"))
		local compact = key:gsub("[%s_%-]", "")
		if type(customMap) == "table" then
			if customMap[key] then return resolveIconAsset(customMap[key], nil) end
			if customMap[compact] then return resolveIconAsset(customMap[compact], nil) end
		end
		if IconRegistry[key] then return resolveIconAsset(IconRegistry[key], nil) end
		if IconRegistry[compact] then return resolveIconAsset(IconRegistry[compact], nil) end
		for k, v in pairs(IconRegistry) do
			if #k >= 3 and string.find(compact, k, 1, true) then
				return resolveIconAsset(v, nil)
			end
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
		for k, v in pairs(iconsTable) do
			if type(k) == "string" and k ~= "" then
				IconRegistry[string.lower(k)] = v
			end
		end
	end
end

local function getParentGui()
	local okHui, hui = pcall(function()
		return typeof(gethui) == "function" and gethui() or nil
	end)
	if okHui and hui then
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
	local minSize = options.MinSize or Vector2.new(340, 240)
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
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = parentGui,
	})

	local camera = workspace.CurrentCamera
	local vp = camera and camera.ViewportSize or Vector2.new(720, 460)
	local initW = math.clamp((options.Size and options.Size.X.Offset) or math.floor(vp.X * 0.72), minSize.X, math.max(minSize.X, vp.X - 24))
	local initH = math.clamp((options.Size and options.Size.Y.Offset) or math.floor(vp.Y * 0.72), minSize.Y, math.max(minSize.Y, vp.Y - 24))
	local baseSize = UDim2.fromOffset(initW, initH)

	local accentListeners = {}
	local function registerAccentElement(callback)
		table.insert(accentListeners, callback)
		callback(Theme.Accent)
	end

	local function resolveIcon(input)
		return resolveIconAsset(input, customIconMap)
	end

	-- Notifications (Max 3 Active)
	local maxNotifications = 3
	local activeNotifications = {}

	local notifyContainer = create("Frame", {
		Name = "NotifyStack",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 12),
		Size = UDim2.fromOffset(244, 210),
		ZIndex = 60,
		Parent = screenGui,
	}, {
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 6),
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
		Size = UDim2.fromOffset(52, 52),
		Position = UDim2.new(0, 12, 0, 12),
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
		Position = UDim2.fromOffset(
			math.max(10, math.floor((vp.X - initW) / 2)),
			math.max(10, math.floor((vp.Y - initH) / 2))
		),
		BackgroundColor3 = Theme.Background,
		BorderSizePixel = 0,
		Parent = screenGui,
	}, {
		corner(10),
		stroke(Theme.Stroke, 1),
	})

	local railWidth = 42
	local topBarHeight = 42

	local iconRail = create("Frame", {
		Name = "IconRail",
		Size = UDim2.new(0, railWidth, 1, 0),
		Position = UDim2.fromOffset(0, 0),
		BackgroundColor3 = Theme.Sidebar,
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = mainFrame,
	}, {
		corner(10),
		stroke(Theme.Stroke, 1),
	})

	local brandBadge = create("Frame", {
		Name = "BrandMark",
		BackgroundColor3 = Theme.Card,
		Position = UDim2.fromOffset(7, 7),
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
		Position = UDim2.fromOffset(5, 42),
		Size = UDim2.new(1, -10, 1, -48),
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
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.fromOffset(86, topBarHeight),
		Parent = header,
	})

	local versionPill = create("Frame", {
		BackgroundColor3 = Theme.Card,
		Position = UDim2.fromOffset(96, 11),
		Size = UDim2.fromOffset(36, 20),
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
		Position = UDim2.fromOffset(138, 8),
		Size = UDim2.new(1, -304, 0, 26),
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
		Size = UDim2.fromOffset(122, 26),
		Position = UDim2.new(1, -160, 0.5, -13),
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
		Position = UDim2.fromOffset(6, 6),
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
		Position = UDim2.fromOffset(23, 0),
		Size = UDim2.new(1, -26, 1, 0),
		Parent = searchBoxFrame,
	})

	local closeBtn = create("TextButton", {
		Text = "—",
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextColor3 = Theme.SubText,
		BackgroundColor3 = Theme.Card,
		Size = UDim2.fromOffset(26, 26),
		Position = UDim2.new(1, -32, 0.5, -13),
		AutoButtonColor = false,
		ZIndex = 4,
		Parent = header,
	}, {
		corner(6),
		stroke(Theme.Stroke, 1),
	})

	local sectionBar = create("Frame", {
		Name = "SectionBar",
		Size = UDim2.new(1, -railWidth, 0, 30),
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
		Size = UDim2.fromOffset(15, 15),
		Position = UDim2.fromOffset(12, 7.5),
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
		Position = UDim2.fromOffset(12, 4),
		Size = UDim2.new(1, -24, 0, 22),
		ZIndex = 3,
		Parent = sectionBar,
	})

	local contentArea = create("Frame", {
		Name = "ContentArea",
		Size = UDim2.new(1, -railWidth, 1, -(topBarHeight + 30)),
		Position = UDim2.fromOffset(railWidth, topBarHeight + 30),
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
		Size = UDim2.fromOffset(34, 34),
		Position = UDim2.new(1, -36, 1, -36),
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
			for k, v in pairs(iconsTable) do
				if type(k) == "string" and k ~= "" then
					customIconMap[string.lower(k)] = v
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

		local cardWidth = 240
		local cardHeight = 62

		local holder = create("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(cardWidth, cardHeight),
			ClipsDescendants = true,
			Parent = notifyContainer,
		})

		local toast = create("Frame", {
			Name = "NotifyCard",
			BackgroundColor3 = Color3.fromRGB(36, 38, 46),
			Position = UDim2.fromOffset(cardWidth + 12, 0),
			Size = UDim2.fromOffset(cardWidth, cardHeight),
			Parent = holder,
		}, {
			corner(6),
			stroke(Color3.fromRGB(64, 68, 82), 1),
		})

		local textLeft = 10
		if nIconAsset then
			create("ImageLabel", {
				Image = nIconAsset,
				ScaleType = Enum.ScaleType.Fit,
				ImageColor3 = nAccent,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(10, 11),
				Size = UDim2.fromOffset(16, 16),
				Parent = toast,
			})
			textLeft = 32
		end

		create("TextLabel", {
			Text = nTitle,
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			TextColor3 = Color3.fromRGB(242, 244, 248),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(textLeft, 8),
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
			Position = UDim2.fromOffset(textLeft, 24),
			Size = UDim2.new(1, -(textLeft + 10), 0, 15),
			Parent = toast,
		})

		local barTrack = create("Frame", {
			BackgroundColor3 = Color3.fromRGB(62, 66, 80),
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(10, 48),
			Size = UDim2.new(1, -20, 0, 5),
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
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ScrollBarThickness = 3,
			ScrollBarImageColor3 = Theme.Accent,
			CanvasSize = UDim2.fromOffset(0, 320),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			Visible = false,
			BorderSizePixel = 0,
			Parent = contentArea,
		})

		-- Explicit left/right column frames so nothing collapses or clips
		local leftColumn = create("Frame", {
			Name = "LeftColumn",
			BackgroundColor3 = Theme.Sidebar,
			Position = UDim2.fromOffset(10, 6),
			Size = UDim2.new(0.5, -15, 0, 260),
			Parent = page,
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
				PaddingBottom = UDim.new(0, 10),
			}),
		})

		local rightColumn = create("Frame", {
			Name = "RightColumn",
			BackgroundColor3 = Theme.Sidebar,
			Position = UDim2.new(0.5, 5, 0, 6),
			Size = UDim2.new(0.5, -15, 0, 260),
			Parent = page,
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
				PaddingBottom = UDim.new(0, 10),
			}),
		})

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
				Size = UDim2.fromOffset(15, 15),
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
			Size = UDim2.fromOffset(resolvedTabIcon and 90 or 78, 24),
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
				Position = UDim2.fromOffset(6, 5),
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
				sectionTitleLabel.Position = UDim2.fromOffset(32, 4)
			else
				sectionIcon.Visible = false
				sectionTitleLabel.Position = UDim2.fromOffset(12, 4)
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
			local img = create("ImageLabel", {
				Image = asset,
				ScaleType = Enum.ScaleType.Fit,
				ImageColor3 = Theme.Accent,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(10, yOffset or 10.5),
				Size = UDim2.fromOffset(15, 15),
				ZIndex = 4,
				Parent = parentCard,
			})
			registerAccentElement(function(newAccent)
				img.ImageColor3 = newAccent
			end)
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
				local sImg = create("ImageLabel", {
					Image = secIconAsset,
					ScaleType = Enum.ScaleType.Fit,
					ImageColor3 = Theme.Accent,
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(0, 1.5),
					Size = UDim2.fromOffset(13, 13),
					ZIndex = 3,
					Parent = holder,
				})
				registerAccentElement(function(newAccent)
					sImg.ImageColor3 = newAccent
				end)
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
				Size = UDim2.new(1, -(labelX + 56), 1, 0),
				Parent = btnCard,
			})

			local runLabel = create("TextLabel", {
				Text = actionText,
				Font = Enum.Font.GothamBold,
				TextSize = 11,
				TextColor3 = Theme.Accent,
				BackgroundTransparency = 1,
				Position = UDim2.new(1, -52, 0, 0),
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

		function tabObj:AddColorPicker(cfg)
			cfg = cfg or {}
			local parentCol = getParentCol(cfg)
			local itemName = cfg.Name or "Color"
			local currentColor = typeof(cfg.Default) == "Color3" and cfg.Default or Theme.Accent
			local applyToTheme = cfg.ApplyToTheme ~= false

			local h, s, v = Color3.toHSV(currentColor)
			local isOpen = false
			local collapsedHeight = 38
			local expandedHeight = 194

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
				Size = UDim2.new(0.58, -46, 0, 14),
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
				Size = UDim2.fromOffset(28, 20),
				Position = UDim2.new(1, -36, 0.5, -10),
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
				Size = UDim2.new(1, -16, 0, 84),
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
				Position = UDim2.fromOffset(8, 100),
				Size = UDim2.new(1, -92, 0, 11),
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
				Position = UDim2.new(1, -78, 0, 95),
				Size = UDim2.fromOffset(70, 20),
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

-- Setup
local Win = Library:CreateWindow({
	Title = "KERR HUB",
	Tag = "v1.0",
	ToggleKey = Enum.KeyCode.RightShift,
	ToggleLogoUrl = TOGGLE_LOGO_URL,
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
