-- Kerr Hub UI Library (VENYX-style Dual-Column Layout + Quick Bar + Side Panel + Custom Toggle Logo + Solid UI)
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local TOGGLE_LOGO_URL = "https://raw.githubusercontent.com/KerrHub/Kerrhub.png/refs/heads/main/SAVE_20261212_022758.jpg"

local DefaultTheme = {
	Background = Color3.fromRGB(15, 16, 20),
	Sidebar = Color3.fromRGB(20, 22, 27),
	Card = Color3.fromRGB(25, 27, 34),
	CardHover = Color3.fromRGB(31, 34, 43),
	CardActive = Color3.fromRGB(37, 40, 51),
	Stroke = Color3.fromRGB(43, 47, 58),
	Accent = Color3.fromRGB(99, 102, 241),
	Text = Color3.fromRGB(240, 242, 248),
	SubText = Color3.fromRGB(145, 152, 170),
	ToggleOff = Color3.fromRGB(54, 58, 72),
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

local function stroke(color, thickness, transparency)
	return create("UIStroke", {
		Color = color or Theme.Stroke,
		Thickness = thickness or 1,
		Transparency = transparency or 0,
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

local function addTouchAnimation(guiObject, pressScale, hoverBgColor, activeBgColor, baseBgGetter)
	local targetScale = pressScale or 0.975
	local uiScale = guiObject:FindFirstChildOfClass("UIScale")
	if not uiScale then
		uiScale = create("UIScale", { Scale = 1, Parent = guiObject })
	end

	local isDown = false

	local function getIdleColor()
		return baseBgGetter and baseBgGetter() or Theme.Card
	end

	guiObject.MouseEnter:Connect(function()
		if not isDown and hoverBgColor and (guiObject:IsA("GuiButton") or guiObject:IsA("Frame")) then
			TweenService:Create(guiObject, FastOut, { BackgroundColor3 = hoverBgColor }):Play()
		end
	end)

	guiObject.MouseLeave:Connect(function()
		if not isDown then
			TweenService:Create(uiScale, SmoothOut, { Scale = 1 }):Play()
			if hoverBgColor and (guiObject:IsA("GuiButton") or guiObject:IsA("Frame")) then
				TweenService:Create(guiObject, FastOut, { BackgroundColor3 = getIdleColor() }):Play()
			end
		end
	end)

	guiObject.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			isDown = true
			TweenService:Create(uiScale, FastOut, { Scale = targetScale }):Play()
			if activeBgColor and (guiObject:IsA("GuiButton") or guiObject:IsA("Frame")) then
				TweenService:Create(guiObject, FastOut, { BackgroundColor3 = activeBgColor }):Play()
			end
		end
	end)

	guiObject.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			if isDown then
				isDown = false
				TweenService:Create(uiScale, PopSpring, { Scale = 1 }):Play()
				if hoverBgColor and (guiObject:IsA("GuiButton") or guiObject:IsA("Frame")) then
					TweenService:Create(guiObject, SmoothOut, { BackgroundColor3 = hoverBgColor }):Play()
				end
			end
		end
	end)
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

local function makeBottomRightResizable(gripHandle, targetFrame, minSize, maxSize, onStateChange)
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
			if onStateChange then
				onStateChange(true)
			end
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
			if onStateChange then
				onStateChange(false)
			end
		end
	end)
end

function Library:CreateWindow(options)
	options = options or {}
	local titleText = options.Title or "KERR HUB"
	local tagText = options.Tag or "v1.0"
	local toggleKey = options.ToggleKey or Enum.KeyCode.RightShift
	local baseSize = options.Size or UDim2.fromOffset(780, 470)
	local minSize = options.MinSize or Vector2.new(540, 320)
	local maxSize = options.MaxSize or Vector2.new(1280, 860)
	local defaultAccent = typeof(options.Accent) == "Color3" and options.Accent or DefaultTheme.Accent
	local toggleLogoUrl = options.ToggleLogoUrl or TOGGLE_LOGO_URL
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

	local accentListeners = {}
	local function registerAccentElement(callback)
		table.insert(accentListeners, callback)
		callback(Theme.Accent)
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

	-- Toggle Button
	local toggleButton = create("TextButton", {
		Name = "RoundToggleButton",
		Text = "KH",
		Font = Enum.Font.GothamBlack,
		TextSize = 16,
		TextColor3 = Theme.Text,
		BackgroundColor3 = Theme.Sidebar,
		ClipsDescendants = true,
		Size = UDim2.fromOffset(56, 56),
		Position = UDim2.new(0, 16, 0.5, -28),
		ZIndex = 40,
		Active = true,
		AutoButtonColor = false,
		Parent = screenGui,
	}, {
		corner("round"),
		stroke(Theme.Accent, 2, 0.1),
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
		Position = UDim2.fromScale(0.5, 0.5) - UDim2.fromOffset(baseSize.X.Offset / 2, baseSize.Y.Offset / 2),
		BackgroundColor3 = Theme.Background,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = screenGui,
	}, {
		corner(10),
		stroke(Theme.Stroke, 1, 0),
	})

	local railWidth = 46
	local topBarHeight = 46

	-- Left Icon Rail (VENYX-style)
	local iconRail = create("Frame", {
		Name = "IconRail",
		Size = UDim2.new(0, railWidth, 1, 0),
		Position = UDim2.fromOffset(0, 0),
		BackgroundColor3 = Theme.Sidebar,
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = mainFrame,
	}, {
		stroke(Theme.Stroke, 1, 0),
	})

	local brandBadge = create("Frame", {
		Name = "BrandMark",
		BackgroundColor3 = Theme.Card,
		Position = UDim2.fromOffset(9, 9),
		Size = UDim2.fromOffset(28, 28),
		ZIndex = 5,
		Parent = iconRail,
	}, {
		corner(6),
		stroke(Theme.Accent, 1, 0.2),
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
		Position = UDim2.fromOffset(6, 48),
		Size = UDim2.new(1, -12, 1, -56),
		ZIndex = 5,
		Parent = iconRail,
	}, {
		create("UIListLayout", {
			Padding = UDim.new(0, 6),
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})

	-- Top Header Bar (Brand + Tag + Sub-tab Pills + Search + Close)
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
		stroke(Theme.Stroke, 1, 0),
	})

	create("TextLabel", {
		Text = titleText,
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundTransparency = 1,
		ZIndex = 4,
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(0, 110, 1, 0),
		Parent = header,
	})

	local versionPill = create("Frame", {
		BackgroundColor3 = Theme.Card,
		Position = UDim2.fromOffset(118, 13),
		Size = UDim2.fromOffset(42, 20),
		ZIndex = 4,
		Parent = header,
	}, {
		corner(5),
		stroke(Theme.Stroke, 1, 0),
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
		Position = UDim2.fromOffset(172, 9),
		Size = UDim2.new(1, -388, 0, 28),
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
		Size = UDim2.fromOffset(156, 28),
		Position = UDim2.new(1, -202, 0.5, -14),
		ZIndex = 4,
		Parent = header,
	}, {
		corner(6),
		stroke(Theme.Stroke, 1, 0),
	})

	local searchIcon = create("ImageLabel", {
		Name = "SearchIcon",
		Image = "rbxassetid://3926305904",
		ImageRectOffset = Vector2.new(964, 324),
		ImageRectSize = Vector2.new(36, 36),
		ImageColor3 = Theme.SubText,
		BackgroundTransparency = 1,
		ZIndex = 5,
		Position = UDim2.fromOffset(7, 6),
		Size = UDim2.fromOffset(15, 15),
		Parent = searchBoxFrame,
	})

	local searchInput = create("TextBox", {
		Name = "SearchInput",
		Text = "",
		PlaceholderText = "Search",
		PlaceholderColor3 = Theme.SubText,
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		BackgroundTransparency = 1,
		ZIndex = 5,
		Position = UDim2.fromOffset(26, 0),
		Size = UDim2.new(1, -30, 1, 0),
		Parent = searchBoxFrame,
	})

	local closeBtn = create("TextButton", {
		Text = "—",
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextColor3 = Theme.SubText,
		BackgroundColor3 = Theme.Card,
		Size = UDim2.fromOffset(28, 28),
		Position = UDim2.new(1, -38, 0.5, -14),
		AutoButtonColor = false,
		ZIndex = 4,
		Parent = header,
	}, {
		corner(6),
		stroke(Theme.Stroke, 1, 0),
	})

	addTouchAnimation(closeBtn, 0.9, Theme.CardHover, Theme.CardActive, function()
		return Theme.Card
	end)

	-- Section Title Strip under Top Header (e.g., "Settings")
	local sectionBar = create("Frame", {
		Name = "SectionBar",
		Size = UDim2.new(1, -railWidth, 0, 34),
		Position = UDim2.fromOffset(railWidth, topBarHeight),
		BackgroundColor3 = Theme.Background,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = mainFrame,
	})

	local sectionTitleLabel = create("TextLabel", {
		Text = "Settings",
		Font = Enum.Font.GothamBold,
		TextSize = 15,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(16, 4),
		Size = UDim2.new(1, -32, 0, 24),
		ZIndex = 3,
		Parent = sectionBar,
	})

	-- Dual-Column Content Area
	local contentArea = create("Frame", {
		Name = "ContentArea",
		Size = UDim2.new(1, -railWidth, 1, -(topBarHeight + 34)),
		Position = UDim2.fromOffset(railWidth, topBarHeight + 34),
		BackgroundColor3 = Theme.Background,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = mainFrame,
	})

	-- Bottom-Right Resize Grip
	local resizeGrip = create("TextButton", {
		Name = "BottomRightResizeGrip",
		Text = "◢",
		Font = Enum.Font.GothamBold,
		TextSize = 18,
		TextColor3 = Theme.SubText,
		TextTransparency = 0.25,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextYAlignment = Enum.TextYAlignment.Bottom,
		BackgroundColor3 = Theme.Card,
		BackgroundTransparency = 0.35,
		Size = UDim2.fromOffset(42, 42),
		Position = UDim2.new(1, -44, 1, -44),
		ZIndex = 25,
		Active = true,
		AutoButtonColor = false,
		Parent = mainFrame,
	}, {
		corner(8),
		stroke(Theme.Stroke, 1, 0.3),
	})

	local isResizingGrip = false

	resizeGrip.MouseEnter:Connect(function()
		TweenService:Create(resizeGrip, FastOut, {
			TextColor3 = Theme.Accent,
			TextTransparency = 0,
			BackgroundTransparency = 0.15,
		}):Play()
	end)

	resizeGrip.MouseLeave:Connect(function()
		if not isResizingGrip then
			TweenService:Create(resizeGrip, SmoothOut, {
				TextColor3 = Theme.SubText,
				TextTransparency = 0.25,
				BackgroundTransparency = 0.35,
			}):Play()
		end
	end)

	makeBottomRightResizable(resizeGrip, mainFrame, minSize, maxSize, function(active)
		isResizingGrip = active
		TweenService:Create(resizeGrip, FastOut, {
			TextColor3 = active and Theme.Accent or Theme.SubText,
			TextTransparency = active and 0 or 0.25,
			BackgroundTransparency = active and 0.15 or 0.35,
		}):Play()
	end)

	-- Optional Floating Quick Bar (Right side, like VENYX)
	local quickBar = create("Frame", {
		Name = "QuickBar",
		Size = UDim2.fromOffset(184, 112),
		Position = UDim2.new(1, -204, 0.14, 0),
		BackgroundColor3 = Theme.Sidebar,
		Visible = false,
		ZIndex = 22,
		Active = true,
		Parent = screenGui,
	}, {
		corner(8),
		stroke(Theme.Stroke, 1, 0),
	})

	local quickBarHeader = create("Frame", {
		Size = UDim2.new(1, 0, 0, 24),
		BackgroundColor3 = Theme.Card,
		ZIndex = 23,
		Parent = quickBar,
	}, {
		corner(8),
	})

	create("TextLabel", {
		Text = "QUICK BAR",
		Font = Enum.Font.GothamBold,
		TextSize = 10,
		TextColor3 = Theme.SubText,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -20, 1, 0),
		ZIndex = 24,
		Parent = quickBarHeader,
	})

	local quickBarList = create("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(8, 30),
		Size = UDim2.new(1, -16, 1, -36),
		ZIndex = 23,
		Parent = quickBar,
	}, {
		create("UIListLayout", {
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})

	makeDraggable(quickBarHeader, quickBar, nil)

	-- Optional Side List Panel (Right side, like VENYX Steal/Value list)
	local sidePanel = create("Frame", {
		Name = "SidePanel",
		Size = UDim2.fromOffset(230, 260),
		Position = UDim2.new(1, -246, 0.42, 0),
		BackgroundColor3 = Theme.Sidebar,
		Visible = false,
		ZIndex = 21,
		Active = true,
		Parent = screenGui,
	}, {
		corner(8),
		stroke(Theme.Stroke, 1, 0),
	})

	local sidePanelHeader = create("Frame", {
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundColor3 = Theme.Card,
		ZIndex = 22,
		Parent = sidePanel,
	}, {
		corner(8),
	})

	local sidePanelTitle = create("TextLabel", {
		Text = "Panel",
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -20, 1, 0),
		ZIndex = 23,
		Parent = sidePanelHeader,
	})

	local sidePanelScroll = create("ScrollingFrame", {
		Size = UDim2.new(1, -12, 1, -40),
		Position = UDim2.fromOffset(6, 36),
		BackgroundTransparency = 1,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Theme.Accent,
		CanvasSize = UDim2.fromOffset(0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0,
		ZIndex = 22,
		Parent = sidePanel,
	}, {
		create("UIListLayout", {
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})

	makeDraggable(sidePanelHeader, sidePanel, nil)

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
		sidePanelScroll.ScrollBarImageColor3 = newAccent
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

	toggleButton.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			TweenService:Create(toggleScale, FastOut, { Scale = 0.9 }):Play()
		end
	end)

	toggleButton.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			TweenService:Create(toggleScale, PopSpring, { Scale = 1 }):Play()
		end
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

	function window:SetQuickBarVisible(vis)
		quickBar.Visible = not not vis
	end

	function window:AddQuickBarToggle(cfg)
		cfg = cfg or {}
		quickBar.Visible = true
		local labelText = tostring(cfg.Name or "Quick Option")
		local state = cfg.Default == true

		local row = create("Frame", {
			BackgroundColor3 = Theme.Card,
			Size = UDim2.new(1, 0, 0, 28),
			ZIndex = 24,
			Parent = quickBarList,
		}, {
			corner(6),
			stroke(Theme.Stroke, 1, 0),
		})

		create("TextLabel", {
			Text = labelText,
			Font = Enum.Font.GothamMedium,
			TextSize = 11,
			TextColor3 = Theme.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(8, 0),
			Size = UDim2.new(1, -46, 1, 0),
			ZIndex = 25,
			Parent = row,
		})

		local sw = create("TextButton", {
			Text = "",
			BackgroundColor3 = state and Theme.Accent or Theme.ToggleOff,
			Size = UDim2.fromOffset(30, 16),
			Position = UDim2.new(1, -36, 0.5, -8),
			AutoButtonColor = false,
			ZIndex = 25,
			Parent = row,
		}, {
			corner(8),
		})

		local kb = create("Frame", {
			Size = UDim2.fromOffset(12, 12),
			Position = state and UDim2.fromOffset(16, 2) or UDim2.fromOffset(2, 2),
			BackgroundColor3 = Theme.Text,
			ZIndex = 26,
			Parent = sw,
		}, {
			corner(6),
		})

		registerAccentElement(function(newAccent)
			if state then
				sw.BackgroundColor3 = newAccent
			end
		end)

		sw.MouseButton1Click:Connect(function()
			state = not state
			TweenService:Create(sw, SmoothOut, { BackgroundColor3 = state and Theme.Accent or Theme.ToggleOff }):Play()
			TweenService:Create(kb, PopSpring, { Position = state and UDim2.fromOffset(16, 2) or UDim2.fromOffset(2, 2) }):Play()
			if cfg.Callback then
				task.spawn(cfg.Callback, state)
			end
		end)
	end

	function window:SetSidePanelVisible(vis, title)
		sidePanel.Visible = not not vis
		if title then
			sidePanelTitle.Text = tostring(title)
		end
	end

	function window:AddSidePanelEntry(cfg)
		cfg = cfg or {}
		sidePanel.Visible = true
		local entryTitle = tostring(cfg.Title or "Item")
		local entrySub = tostring(cfg.Subtitle or "")
		local actionLabel = tostring(cfg.ActionText or "Action")

		local itemCard = create("Frame", {
			BackgroundColor3 = Theme.Card,
			Size = UDim2.new(1, 0, 0, 50),
			ZIndex = 23,
			Parent = sidePanelScroll,
		}, {
			corner(6),
			stroke(Theme.Stroke, 1, 0),
		})

		create("TextLabel", {
			Text = entryTitle,
			Font = Enum.Font.GothamBold,
			TextSize = 11,
			TextColor3 = Theme.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(8, 6),
			Size = UDim2.new(1, -66, 0, 14),
			ZIndex = 24,
			Parent = itemCard,
		})

		create("TextLabel", {
			Text = entrySub,
			Font = Enum.Font.Gotham,
			TextSize = 10,
			TextColor3 = Theme.SubText,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(8, 22),
			Size = UDim2.new(1, -66, 0, 14),
			ZIndex = 24,
			Parent = itemCard,
		})

		local actBtn = create("TextButton", {
			Text = actionLabel,
			Font = Enum.Font.GothamBold,
			TextSize = 10,
			TextColor3 = Theme.Text,
			BackgroundColor3 = Theme.Accent,
			Position = UDim2.new(1, -54, 0.5, -10),
			Size = UDim2.fromOffset(46, 20),
			AutoButtonColor = false,
			ZIndex = 24,
			Parent = itemCard,
		}, {
			corner(5),
		})

		registerAccentElement(function(newAccent)
			actBtn.BackgroundColor3 = newAccent
		end)

		actBtn.MouseButton1Click:Connect(function()
			if cfg.Callback then
				task.spawn(cfg.Callback)
			end
		end)

		return itemCard
	end

	function window:SetSize(width, height)
		local w = math.clamp(tonumber(width) or baseSize.X.Offset, minSize.X, maxSize.X)
		local h = math.clamp(tonumber(height) or baseSize.Y.Offset, minSize.Y, maxSize.Y)
		TweenService:Create(mainFrame, SmoothOut, {
			Size = UDim2.fromOffset(w, h),
		}):Play()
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

		if entry.Toast and entry.Toast.Parent then
			local outTween = TweenService:Create(entry.Toast, FastOut, {
				Position = UDim2.fromOffset(entry.CardWidth + 16, 0),
			})
			outTween:Play()
			outTween.Completed:Connect(function()
				if entry.Holder and entry.Holder.Parent then
					entry.Holder:Destroy()
				end
			end)
		elseif entry.Holder and entry.Holder.Parent then
			entry.Holder:Destroy()
		end
	end

	function window:Notify(cfg)
		cfg = type(cfg) == "table" and cfg or {}
		local nTitle = tostring(cfg.Title or titleText)
		local nMsg = tostring(cfg.Message or cfg.Content or "")
		local duration = math.max(tonumber(cfg.Duration) or 3, 0.5)
		local nAccent = typeof(cfg.Accent) == "Color3" and cfg.Accent or Theme.Accent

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
			stroke(Color3.fromRGB(64, 68, 82), 1, 0),
		})

		local badgeBox = create("Frame", {
			BackgroundColor3 = Color3.fromRGB(48, 51, 62),
			Position = UDim2.fromOffset(10, 12),
			Size = UDim2.fromOffset(30, 30),
			Parent = toast,
		}, {
			corner(5),
			stroke(Color3.fromRGB(82, 87, 104), 1, 0),
		})

		create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(10, 10),
			BackgroundColor3 = Color3.fromRGB(220, 224, 236),
			Parent = badgeBox,
		}, {
			corner(2),
		})

		create("TextLabel", {
			Text = nTitle,
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			TextColor3 = Color3.fromRGB(242, 244, 248),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(48, 9),
			Size = UDim2.new(1, -58, 0, 15),
			Parent = toast,
		})

		create("TextLabel", {
			Text = nMsg,
			Font = Enum.Font.Gotham,
			TextSize = 11,
			TextColor3 = Color3.fromRGB(190, 195, 208),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextTruncate = Enum.TextTruncate.AtEnd,
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(48, 25),
			Size = UDim2.new(1, -58, 0, 16),
			Parent = toast,
		})

		local barTrack = create("Frame", {
			BackgroundColor3 = Color3.fromRGB(62, 66, 80),
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(10, 50),
			Size = UDim2.new(1, -44, 0, 5),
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

		local timeLabel = create("TextLabel", {
			Text = tostring(math.max(1, math.ceil(duration))),
			Font = Enum.Font.GothamBold,
			TextSize = 11,
			TextColor3 = Color3.fromRGB(165, 170, 184),
			TextXAlignment = Enum.TextXAlignment.Right,
			BackgroundTransparency = 1,
			Position = UDim2.new(1, -30, 0, 44),
			Size = UDim2.fromOffset(20, 15),
			Parent = toast,
		})

		local entry = {
			Holder = holder,
			Toast = toast,
			CardWidth = cardWidth,
			Dismissed = false,
		}
		table.insert(activeNotifications, entry)

		TweenService:Create(toast, SmoothOut, { Position = UDim2.fromOffset(0, 0) }):Play()
		TweenService:Create(barFill, TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), {
			Size = UDim2.new(0, 0, 1, 0),
		}):Play()

		task.spawn(function()
			local remaining = duration
			while not entry.Dismissed and remaining > 0 and timeLabel and timeLabel.Parent do
				timeLabel.Text = tostring(math.max(1, math.ceil(remaining)))
				task.wait(0.2)
				remaining -= 0.2
			end
		end)

		task.delay(duration, function()
			dismissNotification(entry)
		end)
	end

	function window:CreateTab(tabName, railShortText)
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
				PaddingTop = UDim.new(0, 8),
				PaddingLeft = UDim.new(0, 12),
				PaddingRight = UDim.new(0, 12),
				PaddingBottom = UDim.new(0, 48),
			}),
		})

		local columnsGrid = create("Frame", {
			Name = "ColumnsGrid",
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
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
				AutomaticSize = Enum.AutomaticSize.Y,
				Parent = columnsGrid,
			}, {
				corner(8),
				stroke(Theme.Stroke, 1, 0),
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
			Text = tostring(railShortText or string.sub(tabName, 1, 2)),
			Font = Enum.Font.GothamBold,
			TextSize = 11,
			TextColor3 = Theme.SubText,
			BackgroundColor3 = Theme.Card,
			Size = UDim2.fromOffset(32, 32),
			AutoButtonColor = false,
			ZIndex = 6,
			Parent = railButtonsHolder,
		}, {
			corner(6),
			stroke(Theme.Stroke, 1, 0),
		})

		local subPillBtn = create("TextButton", {
			Name = tabName .. "_Pill",
			Text = tabName,
			Font = Enum.Font.GothamMedium,
			TextSize = 11,
			TextColor3 = Theme.SubText,
			BackgroundColor3 = Theme.Card,
			Size = UDim2.fromOffset(88, 24),
			AutoButtonColor = false,
			ZIndex = 5,
			Parent = subTabHolder,
		}, {
			corner(6),
			stroke(Theme.Stroke, 1, 0),
		})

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

		function tabObj:AddSection(cfg)
			cfg = type(cfg) == "table" and cfg or { Name = tostring(cfg or "SECTION") }
			local parentCol = getParentCol(cfg)
			local headerLbl = create("TextLabel", {
				Text = string.upper(tostring(cfg.Name or "SECTION")),
				Font = Enum.Font.GothamBold,
				TextSize = 10,
				TextColor3 = Theme.SubText,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 16),
				Parent = parentCol,
			})
			registerItem(headerLbl, headerLbl.Text)
			return headerLbl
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
				stroke(Theme.Stroke, 1, 0),
			})

			create("TextLabel", {
				Text = itemName,
				Font = Enum.Font.GothamMedium,
				TextSize = 12,
				TextColor3 = Theme.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(10, 0),
				Size = UDim2.new(1, -68, 1, 0),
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

			addTouchAnimation(btnCard, 0.98, Theme.CardHover, Theme.CardActive, function()
				return Theme.Card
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
				stroke(Theme.Stroke, 1, 0),
			})

			create("TextLabel", {
				Text = itemName,
				Font = Enum.Font.GothamMedium,
				TextSize = 12,
				TextColor3 = Theme.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(10, 0),
				Size = UDim2.new(1, -56, 1, 0),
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

			addTouchAnimation(card, 0.99, Theme.CardHover, nil, function()
				return Theme.Card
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
				stroke(Theme.Stroke, 1, 0),
			})

			local cardStroke = card:FindFirstChildOfClass("UIStroke")

			local titleLabel = create("TextLabel", {
				Text = itemName,
				Font = Enum.Font.GothamMedium,
				TextSize = 12,
				TextColor3 = enabled and Theme.Text or Theme.Disabled,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(10, 5),
				Size = UDim2.new(0.55, -10, 0, 16),
				Parent = card,
			})

			local valuePill = create("Frame", {
				BackgroundColor3 = Theme.Background,
				Position = UDim2.new(1, -56, 0, 5),
				Size = UDim2.fromOffset(46, 16),
				Parent = card,
			}, {
				corner("round"),
				stroke(enabled and Theme.Accent or Theme.Stroke, 1, 0),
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

			for i = 1, 3 do
				create("Frame", {
					BackgroundColor3 = Theme.Text,
					BackgroundTransparency = 0.78,
					BorderSizePixel = 0,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(i / 4, 0.5),
					Size = UDim2.fromOffset(2, 4),
					ZIndex = 2,
					Parent = track,
				}, {
					corner("round"),
				})
			end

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
				BackgroundTransparency = enabled and 0.72 or 1,
				ZIndex = 4,
				Parent = track,
			}, {
				corner("round"),
			})

			local thumb = create("Frame", {
				Size = UDim2.fromOffset(12, 12),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				BackgroundColor3 = enabled and Theme.Text or Theme.Disabled,
				ZIndex = 5,
				Parent = thumbHalo,
			}, {
				corner("round"),
				stroke(enabled and Theme.Accent or Theme.Stroke, 2, 0),
			})

			local thumbStroke = thumb:FindFirstChildOfClass("UIStroke")
			local thumbHaloScale = create("UIScale", { Scale = 1, Parent = thumbHalo })

			registerAccentElement(function(newAccent)
				thumbHalo.BackgroundColor3 = newAccent
				if enabled then
					valueLabel.TextColor3 = newAccent
					fill.BackgroundColor3 = newAccent
					if pillStroke then
						pillStroke.Color = newAccent
					end
					if thumbStroke then
						thumbStroke.Color = newAccent
					end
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
				stroke(Theme.Stroke, 1, 0),
			})

			local topBtn = create("TextButton", {
				Text = "",
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, headerHeight),
				AutoButtonColor = false,
				Parent = card,
			})

			create("TextLabel", {
				Text = itemName,
				Font = Enum.Font.GothamMedium,
				TextSize = 12,
				TextColor3 = Theme.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(10, 0),
				Size = UDim2.new(0.45, -10, 1, 0),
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
			local expandedHeight = 198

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
				stroke(Theme.Stroke, 1, 0),
			})

			local topRow = create("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, collapsedHeight),
				Parent = card,
			})

			create("TextLabel", {
				Text = itemName,
				Font = Enum.Font.GothamMedium,
				TextSize = 12,
				TextColor3 = Theme.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(10, 0),
				Size = UDim2.new(0.45, -10, 1, 0),
				Parent = topRow,
			})

			local swatchRow = create("Frame", {
				BackgroundTransparency = 1,
				Position = UDim2.new(0.45, 0, 0.5, -7),
				Size = UDim2.new(0.55, -52, 0, 14),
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
				Size = UDim2.fromOffset(32, 20),
				Position = UDim2.new(1, -42, 0.5, -10),
				AutoButtonColor = false,
				Parent = topRow,
			}, {
				corner(5),
				stroke(Theme.Text, 1, 0.35),
			})

			local pickerBody = create("Frame", {
				BackgroundColor3 = Theme.Background,
				Position = UDim2.fromOffset(8, collapsedHeight + 2),
				Size = UDim2.new(1, -16, 0, expandedHeight - collapsedHeight - 10),
				Parent = card,
			}, {
				corner(6),
				stroke(Theme.Stroke, 1, 0.2),
			})

			local svBox = create("Frame", {
				Name = "SVBox",
				BackgroundColor3 = Color3.fromHSV(h, 1, 1),
				Position = UDim2.fromOffset(8, 8),
				Size = UDim2.new(1, -16, 0, 88),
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
				stroke(Color3.new(0, 0, 0), 2, 0),
			})

			local hueBar = create("Frame", {
				Name = "HueBar",
				Position = UDim2.fromOffset(8, 104),
				Size = UDim2.new(1, -98, 0, 11),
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
				stroke(Color3.new(0, 0, 0), 1.5, 0),
			})

			local hexFrame = create("Frame", {
				BackgroundColor3 = Theme.Card,
				Position = UDim2.new(1, -84, 0, 99),
				Size = UDim2.fromOffset(76, 20),
				Parent = pickerBody,
			}, {
				corner(5),
				stroke(Theme.Stroke, 1, 0),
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

-- Setup (Settings tab only, no Main tab features, no transparency, big open window)
local Win = Library:CreateWindow({
	Title = "KERR HUB",
	Tag = "v1.0",
	ToggleKey = Enum.KeyCode.RightShift,
	ToggleLogoUrl = TOGGLE_LOGO_URL,
	Size = UDim2.fromOffset(780, 470),
	MaxSize = Vector2.new(1280, 860),
})

local SettingsTab = Win:CreateTab("Settings", "ST")

SettingsTab:AddSection({ Name = "APPEARANCE", Side = "Left" })
SettingsTab:AddColorPicker({
	Name = "Custom Accent",
	Side = "Left",
	Default = Theme.Accent,
	ApplyToTheme = true,
	Callback = function(color, hex)
		Win:Notify({
			Title = "Accent Updated",
			Message = "Color set to " .. hex,
			Duration = 2,
			Accent = color,
		})
	end,
})

SettingsTab:AddSection({ Name = "ACTIONS", Side = "Right" })
SettingsTab:AddResetButton({
	Name = "Reset",
	Side = "Right",
})
