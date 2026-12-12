-- Kerr Hub UI Library (Auto-Icon Loader + Custom Toggle Button Logo)
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local TOGGLE_LOGO_URL = "https://raw.githubusercontent.com/KerrHub/Kerrhub.png/refs/heads/main/SAVE_20261212_022758.jpg"

local DefaultTheme = {
	Background = Color3.fromRGB(16, 17, 22),
	Sidebar = Color3.fromRGB(21, 23, 30),
	Card = Color3.fromRGB(27, 29, 38),
	CardHover = Color3.fromRGB(33, 36, 47),
	CardActive = Color3.fromRGB(38, 42, 56),
	Stroke = Color3.fromRGB(42, 46, 60),
	Accent = Color3.fromRGB(99, 102, 241),
	BrandBlue = Color3.fromRGB(59, 130, 246),
	Text = Color3.fromRGB(240, 242, 248),
	SubText = Color3.fromRGB(150, 156, 175),
	ToggleOff = Color3.fromRGB(52, 56, 72),
	Disabled = Color3.fromRGB(95, 100, 118),
}

local Theme = {}
for k, v in pairs(DefaultTheme) do
	Theme[k] = v
end

-- Built-in Icon Map (WindUI style name -> asset / rect)
local BuiltinIcons = {
	["home"] = { Image = "rbxassetid://3926305904", RectOffset = Vector2.new(964, 204), RectSize = Vector2.new(36, 36) },
	["settings"] = { Image = "rbxassetid://3926307971", RectOffset = Vector2.new(324, 124), RectSize = Vector2.new(36, 36) },
	["search"] = { Image = "rbxassetid://3926305904", RectOffset = Vector2.new(964, 324), RectSize = Vector2.new(36, 36) },
	["user"] = { Image = "rbxassetid://3926307971", RectOffset = Vector2.new(884, 4), RectSize = Vector2.new(36, 36) },
	["shield"] = { Image = "rbxassetid://3926307971", RectOffset = Vector2.new(4, 244), RectSize = Vector2.new(36, 36) },
	["zap"] = { Image = "rbxassetid://3926305904", RectOffset = Vector2.new(116, 444), RectSize = Vector2.new(36, 36) },
	["sliders"] = { Image = "rbxassetid://3926305904", RectOffset = Vector2.new(644, 444), RectSize = Vector2.new(36, 36) },
	["palette"] = { Image = "rbxassetid://3926305904", RectOffset = Vector2.new(44, 444), RectSize = Vector2.new(36, 36) },
	["refresh"] = { Image = "rbxassetid://3926307971", RectOffset = Vector2.new(404, 84), RectSize = Vector2.new(36, 36) },
	["refresh-cw"] = { Image = "rbxassetid://3926307971", RectOffset = Vector2.new(404, 84), RectSize = Vector2.new(36, 36) },
	["play"] = { Image = "rbxassetid://3926307971", RectOffset = Vector2.new(764, 244), RectSize = Vector2.new(36, 36) },
	["eye"] = { Image = "rbxassetid://3926305904", RectOffset = Vector2.new(84, 44), RectSize = Vector2.new(36, 36) },
	["crosshair"] = { Image = "rbxassetid://3926305904", RectOffset = Vector2.new(204, 444), RectSize = Vector2.new(36, 36) },
	["star"] = { Image = "rbxassetid://3926305904", RectOffset = Vector2.new(116, 4), RectSize = Vector2.new(36, 36) },
}

local SmoothOut = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local PopSpring = TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local FastOut = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local Library = {}
Library.__index = Library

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
	return Color3.fromRGB(
		tonumber(string.sub(clean, 1, 2), 16),
		tonumber(string.sub(clean, 3, 4), 16),
		tonumber(string.sub(clean, 5, 6), 16)
	)
end

-- Auto-Icon Resolver: Supports URL (GitHub/raw), rbxassetid://, numeric ID, or icon name
local iconCache = {}

local function loadCustomImageAsset(url, cacheFileName)
	if iconCache[url] then
		return iconCache[url]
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
				local cleanName = tostring(cacheFileName or ("icon_" .. tostring(math.abs(#url * 31 + string.byte(url, 1) * 17)) .. ".png"))
				local filePath = "KerrHub_Assets/" .. cleanName
				writefile(filePath, body)
				return getcustomasset(filePath)
			end
			return nil
		end)
		if ok and type(assetId) == "string" and assetId ~= "" then
			iconCache[url] = assetId
			return assetId
		end
	end
	return nil
end

local function applyAutoIcon(imageLabel, iconSource, onLoaded)
	if not imageLabel or type(iconSource) ~= "string" or iconSource == "" then
		return false
	end

	imageLabel.ImageRectOffset = Vector2.zero
	imageLabel.ImageRectSize = Vector2.zero

	-- 1. Built-in icon name (e.g. "settings", "home", "palette")
	local named = BuiltinIcons[string.lower(iconSource)]
	if named then
		imageLabel.Image = named.Image
		imageLabel.ImageRectOffset = named.RectOffset
		imageLabel.ImageRectSize = named.RectSize
		imageLabel.Visible = true
		if onLoaded then
			onLoaded(true)
		end
		return true
	end

	-- 2. Direct rbxassetid or numeric Roblox Asset ID
	if string.match(iconSource, "^rbxassetid://") or string.match(iconSource, "^rbxasset://") or string.match(iconSource, "^rbxthumb://") then
		imageLabel.Image = iconSource
		imageLabel.Visible = true
		if onLoaded then
			onLoaded(true)
		end
		return true
	elseif string.match(iconSource, "^%d+$") then
		imageLabel.Image = "rbxassetid://" .. iconSource
		imageLabel.Visible = true
		if onLoaded then
			onLoaded(true)
		end
		return true
	end

	-- 3. HTTP / GitHub raw image URL (async download + cache)
	if string.match(iconSource, "^https?://") then
		task.spawn(function()
			local fileExt = string.match(iconSource, "%.([a-zA-Z0-9]+)%??") or "png"
			local hash = 0
			for i = 1, #iconSource do
				hash = (hash * 31 + string.byte(iconSource, i)) % 1000000007
			end
			local asset = loadCustomImageAsset(iconSource, "auto_" .. tostring(hash) .. "." .. fileExt)
			if asset and imageLabel and imageLabel.Parent then
				imageLabel.Image = asset
				imageLabel.Visible = true
				if onLoaded then
					onLoaded(true)
				end
			elseif onLoaded then
				onLoaded(false)
			end
		end)
		return true
	end

	return false
end

local function addTouchAnimation(guiObject, pressScale, hoverBgColor, activeBgColor, baseBgGetter)
	local targetScale = pressScale or 0.975
	local uiScale = guiObject:FindFirstChildOfClass("UIScale") or create("UIScale", { Scale = 1, Parent = guiObject })
	local isDown = false

	guiObject.MouseEnter:Connect(function()
		if not isDown and hoverBgColor and (guiObject:IsA("GuiButton") or guiObject:IsA("Frame")) then
			TweenService:Create(guiObject, FastOut, { BackgroundColor3 = hoverBgColor }):Play()
		end
	end)

	guiObject.MouseLeave:Connect(function()
		if not isDown then
			TweenService:Create(uiScale, SmoothOut, { Scale = 1 }):Play()
			if hoverBgColor and (guiObject:IsA("GuiButton") or guiObject:IsA("Frame")) then
				TweenService:Create(guiObject, FastOut, { BackgroundColor3 = baseBgGetter and baseBgGetter() or Theme.Card }):Play()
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
		if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and isDown then
			isDown = false
			TweenService:Create(uiScale, PopSpring, { Scale = 1 }):Play()
			if hoverBgColor and (guiObject:IsA("GuiButton") or guiObject:IsA("Frame")) then
				TweenService:Create(guiObject, SmoothOut, { BackgroundColor3 = hoverBgColor }):Play()
			end
		end
	end)
end

local function makeDraggable(dragHandle, targetFrame, onTap)
	local dragging, moved = false, false
	local activeInput = nil
	local dragStart = Vector3.zero
	local startPos = targetFrame.Position

	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging, moved, activeInput = true, false, input
			dragStart, startPos = input.Position, targetFrame.Position
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and input == activeInput and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			if delta.Magnitude > 5 then
				moved = true
			end
			targetFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if dragging and input == activeInput then
			local wasMoved = moved
			dragging, activeInput = false, nil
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
			resizing, activeInput = true, input
			resizeStart, startSize = input.Position, targetFrame.Size
			if onStateChange then
				onStateChange(true)
			end
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if resizing and input == activeInput and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - resizeStart
			targetFrame.Size = UDim2.fromOffset(
				math.clamp(startSize.X.Offset + delta.X, minSize.X, maxSize.X),
				math.clamp(startSize.Y.Offset + delta.Y, minSize.Y, maxSize.Y)
			)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if resizing and input == activeInput then
			resizing, activeInput = false, nil
			if onStateChange then
				onStateChange(false)
			end
		end
	end)
end

function Library:CreateWindow(options)
	options = options or {}
	local titleText = options.Title or "Kerr Hub"
	local subtitleText = options.Subtitle or ""
	local toggleKey = options.ToggleKey or Enum.KeyCode.RightShift
	local baseSize = options.Size or UDim2.fromOffset(720, 460)
	local minSize = options.MinSize or Vector2.new(420, 280)
	local maxSize = options.MaxSize or Vector2.new(1280, 860)
	local defaultAccent = typeof(options.Accent) == "Color3" and options.Accent or DefaultTheme.Accent
	local toggleLogoSource = options.ToggleLogo or options.ToggleLogoUrl or options.Icon or TOGGLE_LOGO_URL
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

	local maxNotifications = 3
	local activeNotifications = {}

	local notifyContainer = create("Frame", {
		Name = "NotifyStack",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 14),
		Size = UDim2.fromOffset(252, 220),
		ZIndex = 50,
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

	-- Custom Toggle Button (Auto-loads URL, Asset ID, or Icon Name)
	local toggleButton = create("TextButton", {
		Name = "RoundToggleButton",
		Text = "",
		BackgroundColor3 = Theme.Sidebar,
		ClipsDescendants = true,
		Size = UDim2.fromOffset(56, 56),
		Position = UDim2.new(0, 18, 0.5, -28),
		ZIndex = 30,
		Active = true,
		AutoButtonColor = false,
		Parent = screenGui,
	}, {
		corner("round"),
		stroke(Theme.Accent, 2, 0.1),
	})

	local fallbackLabelRow = create("Frame", {
		Name = "FallbackBrandText",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 31,
		Parent = toggleButton,
	}, {
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 1),
		}),
		create("TextLabel", {
			Text = "K",
			Font = Enum.Font.GothamBlack,
			TextSize = 18,
			TextColor3 = Theme.BrandBlue,
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.new(0, 0, 1, 0),
			ZIndex = 31,
		}),
		create("TextLabel", {
			Text = "H",
			Font = Enum.Font.GothamBlack,
			TextSize = 18,
			TextColor3 = Theme.Text,
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.new(0, 0, 1, 0),
			ZIndex = 31,
		}),
	})

	local toggleLogoImage = create("ImageLabel", {
		Name = "ToggleLogoImage",
		Image = "",
		ScaleType = Enum.ScaleType.Crop,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Visible = false,
		ZIndex = 32,
		Parent = toggleButton,
	}, {
		corner("round"),
	})

	local function applyToggleLogo(source)
		local isNamedIcon = type(source) == "string" and BuiltinIcons[string.lower(source)] ~= nil
		toggleLogoImage.ScaleType = isNamedIcon and Enum.ScaleType.Fit or Enum.ScaleType.Crop
		toggleLogoImage.Size = isNamedIcon and UDim2.fromOffset(28, 28) or UDim2.fromScale(1, 1)
		toggleLogoImage.AnchorPoint = isNamedIcon and Vector2.new(0.5, 0.5) or Vector2.zero
		toggleLogoImage.Position = isNamedIcon and UDim2.fromScale(0.5, 0.5) or UDim2.zero

		applyAutoIcon(toggleLogoImage, source, function(loaded)
			if loaded and toggleLogoImage and toggleLogoImage.Parent then
				toggleLogoImage.Visible = true
				fallbackLabelRow.Visible = false
			end
		end)
	end

	applyToggleLogo(toggleLogoSource)

	local toggleStroke = toggleButton:FindFirstChildOfClass("UIStroke")
	local toggleScale = create("UIScale", { Scale = 1, Parent = toggleButton })

	local mainFrame = create("Frame", {
		Name = "MainFrame",
		Size = baseSize,
		Position = UDim2.fromScale(0.5, 0.5) - UDim2.fromOffset(baseSize.X.Offset / 2, baseSize.Y.Offset / 2),
		BackgroundColor3 = Theme.Background,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = screenGui,
	}, {
		corner(12),
		stroke(Theme.Stroke, 1, 0),
	})

	local header = create("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 48),
		BackgroundColor3 = Theme.Sidebar,
		BorderSizePixel = 0,
		ZIndex = 3,
		Active = true,
		Parent = mainFrame,
	}, {
		corner(12),
	})

	create("Frame", {
		Size = UDim2.new(1, 0, 0, 12),
		Position = UDim2.fromOffset(0, 36),
		BackgroundColor3 = Theme.Sidebar,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = header,
	})

	local hasSubtitle = subtitleText ~= ""
	local titleHolder = create("Frame", {
		Name = "TitleHolder",
		BackgroundTransparency = 1,
		ZIndex = 4,
		Position = UDim2.fromOffset(16, hasSubtitle and 8 or 0),
		Size = UDim2.new(0.45, 0, 0, hasSubtitle and 18 or 48),
		Parent = header,
	}, {
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 4),
		}),
	})

	local firstWord, restWords = string.match(titleText, "^(%S+)%s*(.*)$")
	create("TextLabel", {
		Name = "BrandBlueLabel",
		Text = firstWord or titleText,
		Font = Enum.Font.GothamBold,
		TextSize = 15,
		TextColor3 = Theme.BrandBlue,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 1, 0),
		LayoutOrder = 1,
		ZIndex = 4,
		Parent = titleHolder,
	})

	if restWords and restWords ~= "" then
		create("TextLabel", {
			Name = "BrandWhiteLabel",
			Text = restWords,
			Font = Enum.Font.GothamBold,
			TextSize = 15,
			TextColor3 = Theme.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.new(0, 0, 1, 0),
			LayoutOrder = 2,
			ZIndex = 4,
			Parent = titleHolder,
		})
	end

	if hasSubtitle then
		create("TextLabel", {
			Text = subtitleText,
			Font = Enum.Font.Gotham,
			TextSize = 11,
			TextColor3 = Theme.SubText,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			ZIndex = 4,
			Position = UDim2.fromOffset(16, 25),
			Size = UDim2.new(0.45, 0, 0, 14),
			Parent = header,
		})
	end

	local searchBoxFrame = create("Frame", {
		Name = "SearchBar",
		BackgroundColor3 = Theme.Card,
		Size = UDim2.fromOffset(164, 28),
		Position = UDim2.new(1, -212, 0.5, -14),
		ZIndex = 4,
		Parent = header,
	}, {
		corner(7),
		stroke(Theme.Stroke, 1, 0),
	})

	local searchIcon = create("ImageLabel", {
		Name = "SearchIcon",
		ImageColor3 = Theme.SubText,
		BackgroundTransparency = 1,
		ZIndex = 5,
		Position = UDim2.fromOffset(7, 6),
		Size = UDim2.fromOffset(15, 15),
		Parent = searchBoxFrame,
	})
	applyAutoIcon(searchIcon, "search")

	local searchInput = create("TextBox", {
		Name = "SearchInput",
		Text = "",
		PlaceholderText = "Search...",
		PlaceholderColor3 = Theme.SubText,
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		BackgroundTransparency = 1,
		ZIndex = 5,
		Position = UDim2.fromOffset(27, 0),
		Size = UDim2.new(1, -31, 1, 0),
		Parent = searchBoxFrame,
	})

	local closeBtn = create("TextButton", {
		Text = "×",
		Font = Enum.Font.GothamBold,
		TextSize = 18,
		TextColor3 = Theme.SubText,
		BackgroundColor3 = Theme.Card,
		Size = UDim2.fromOffset(28, 28),
		Position = UDim2.new(1, -40, 0.5, -14),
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
	makeDraggable(toggleButton, toggleButton, function()
		setWindowVisible(not mainFrame.Visible)
	end)

	local sidebarWidth = 160
	local sidebar = create("Frame", {
		Name = "Sidebar",
		Size = UDim2.new(0, sidebarWidth, 1, -48),
		Position = UDim2.fromOffset(0, 48),
		BackgroundColor3 = Theme.Sidebar,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = mainFrame,
	}, {
		create("UIListLayout", {
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		create("UIPadding", {
			PaddingTop = UDim.new(0, 10),
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 10),
		}),
	})

	local contentArea = create("Frame", {
		Name = "ContentArea",
		Size = UDim2.new(1, -sidebarWidth, 1, -48),
		Position = UDim2.fromOffset(sidebarWidth, 48),
		BackgroundColor3 = Theme.Background,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = mainFrame,
	})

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

	function window:SetToggleLogo(source)
		applyToggleLogo(source)
	end

	function window:SetSize(width, height)
		TweenService:Create(mainFrame, SmoothOut, {
			Size = UDim2.fromOffset(
				math.clamp(tonumber(width) or baseSize.X.Offset, minSize.X, maxSize.X),
				math.clamp(tonumber(height) or baseSize.Y.Offset, minSize.Y, maxSize.Y)
			),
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

		local cardWidth, cardHeight = 244, 64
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

		local badgeDot = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(10, 10),
			BackgroundColor3 = Color3.fromRGB(220, 224, 236),
			Parent = badgeBox,
		}, {
			corner(2),
		})

		if cfg.Icon then
			local nIcon = create("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(16, 16),
				BackgroundTransparency = 1,
				ImageColor3 = Color3.fromRGB(235, 238, 248),
				Visible = false,
				Parent = badgeBox,
			})
			applyAutoIcon(nIcon, cfg.Icon, function(ok)
				if ok then
					badgeDot.Visible = false
				end
			end)
		end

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

	-- CreateTab supports both CreateTab("Settings", "settings") and WindUI-style Tab({ Title = "Settings", Icon = "settings" })
	function window:CreateTab(tabArg, tabIcon)
		local tabName = type(tabArg) == "table" and (tabArg.Title or tabArg.Name or "Tab") or tostring(tabArg or "Tab")
		local iconSource = type(tabArg) == "table" and tabArg.Icon or tabIcon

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
			create("UIListLayout", {
				Padding = UDim.new(0, 6),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			create("UIPadding", {
				PaddingTop = UDim.new(0, 10),
				PaddingLeft = UDim.new(0, 12),
				PaddingRight = UDim.new(0, 12),
				PaddingBottom = UDim.new(0, 48),
			}),
		})

		registerAccentElement(function(newAccent)
			page.ScrollBarImageColor3 = newAccent
		end)

		local tabBtn = create("TextButton", {
			Name = tabName .. "_Tab",
			Text = "",
			BackgroundColor3 = Theme.Sidebar,
			Size = UDim2.new(1, 0, 0, 34),
			AutoButtonColor = false,
			ZIndex = 4,
			Parent = sidebar,
		}, {
			corner(7),
		})

		local tabIconImg = create("ImageLabel", {
			Name = "TabIcon",
			BackgroundTransparency = 1,
			ImageColor3 = Theme.SubText,
			Position = UDim2.fromOffset(10, 9),
			Size = UDim2.fromOffset(16, 16),
			Visible = false,
			ZIndex = 5,
			Parent = tabBtn,
		})

		local tabLabel = create("TextLabel", {
			Name = "TabLabel",
			Text = tabName,
			Font = Enum.Font.GothamMedium,
			TextSize = 13,
			TextColor3 = Theme.SubText,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(12, 0),
			Size = UDim2.new(1, -18, 1, 0),
			ZIndex = 5,
			Parent = tabBtn,
		})

		if iconSource then
			applyAutoIcon(tabIconImg, iconSource, function(ok)
				if ok and tabLabel and tabLabel.Parent then
					tabLabel.Position = UDim2.fromOffset(32, 0)
					tabLabel.Size = UDim2.new(1, -38, 1, 0)
				end
			end)
		end

		local tabScale = create("UIScale", { Scale = 1, Parent = tabBtn })

		tabBtn.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				TweenService:Create(tabScale, FastOut, { Scale = 0.96 }):Play()
			end
		end)

		tabBtn.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				TweenService:Create(tabScale, PopSpring, { Scale = 1 }):Play()
			end
		end)

		local function selectTab()
			for _, t in ipairs(window.Tabs) do
				t.Page.Visible = false
				TweenService:Create(t.Button, SmoothOut, { BackgroundColor3 = Theme.Sidebar }):Play()
				TweenService:Create(t.Label, SmoothOut, { TextColor3 = Theme.SubText }):Play()
				if t.Icon then
					TweenService:Create(t.Icon, SmoothOut, { ImageColor3 = Theme.SubText }):Play()
				end
			end
			page.Visible = true
			TweenService:Create(tabBtn, SmoothOut, { BackgroundColor3 = Theme.Card }):Play()
			TweenService:Create(tabLabel, SmoothOut, { TextColor3 = Theme.Text }):Play()
			if tabIconImg.Visible then
				TweenService:Create(tabIconImg, SmoothOut, { ImageColor3 = Theme.Accent }):Play()
			end
			window.ActiveTab = tabName
			applySearchFilter()
		end

		registerAccentElement(function(newAccent)
			if window.ActiveTab == tabName and tabIconImg.Visible then
				tabIconImg.ImageColor3 = newAccent
			end
		end)

		tabBtn.MouseButton1Click:Connect(selectTab)

		local tabObj = {
			Name = tabName,
			Page = page,
			Button = tabBtn,
			Label = tabLabel,
			Icon = tabIconImg,
			_items = {},
		}
		table.insert(window.Tabs, tabObj)

		if #window.Tabs == 1 then
			selectTab()
		end

		local function registerItem(frame, itemLabel)
			table.insert(tabObj._items, {
				Frame = frame,
				Label = tostring(itemLabel or ""),
			})
		end

		local function attachItemIcon(parentCard, iconSrc, titleLabel, defaultX, rightReserve)
			if not iconSrc then
				return
			end
			local itemIcon = create("ImageLabel", {
				Name = "ItemIcon",
				BackgroundTransparency = 1,
				ImageColor3 = Theme.SubText,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, defaultX, 0.5, 0),
				Size = UDim2.fromOffset(15, 15),
				Visible = false,
				Parent = parentCard,
			})
			applyAutoIcon(itemIcon, iconSrc, function(ok)
				if ok and titleLabel and titleLabel.Parent then
					titleLabel.Position = UDim2.fromOffset(defaultX + 21, titleLabel.Position.Y.Offset)
					titleLabel.Size = UDim2.new(titleLabel.Size.X.Scale, rightReserve - 21, titleLabel.Size.Y.Scale, titleLabel.Size.Y.Offset)
				end
			end)
		end

		function tabObj:AddButton(cfg)
			cfg = cfg or {}
			local itemName = cfg.Title or cfg.Name or "Button"
			local actionText = tostring(cfg.ActionText or "Run")

			local btnCard = create("TextButton", {
				Text = "",
				BackgroundColor3 = Theme.Card,
				Size = UDim2.new(1, 0, 0, 36),
				AutoButtonColor = false,
				Parent = page,
			}, {
				corner(7),
				stroke(Theme.Stroke, 1, 0),
			})

			local titleLbl = create("TextLabel", {
				Text = itemName,
				Font = Enum.Font.GothamMedium,
				TextSize = 12,
				TextColor3 = Theme.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(12, 0),
				Size = UDim2.new(1, -80, 1, 0),
				Parent = btnCard,
			})

			attachItemIcon(btnCard, cfg.Icon, titleLbl, 12, -80)

			local runLabel = create("TextLabel", {
				Text = actionText,
				Font = Enum.Font.GothamBold,
				TextSize = 11,
				TextColor3 = Theme.Accent,
				BackgroundTransparency = 1,
				Position = UDim2.new(1, -56, 0, 0),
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
			local itemName = cfg.Title or cfg.Name or "Toggle"
			local state = cfg.Default == true

			local card = create("Frame", {
				BackgroundColor3 = Theme.Card,
				Size = UDim2.new(1, 0, 0, 34),
				Parent = page,
			}, {
				corner(7),
				stroke(Theme.Stroke, 1, 0),
			})

			local titleLbl = create("TextLabel", {
				Text = itemName,
				Font = Enum.Font.GothamMedium,
				TextSize = 12,
				TextColor3 = Theme.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(12, 0),
				Size = UDim2.new(1, -66, 1, 0),
				Parent = card,
			})

			attachItemIcon(card, cfg.Icon, titleLbl, 12, -66)

			local switch = create("TextButton", {
				Text = "",
				BackgroundColor3 = state and Theme.Accent or Theme.ToggleOff,
				Size = UDim2.fromOffset(36, 18),
				Position = UDim2.new(1, -48, 0.5, -9),
				AutoButtonColor = false,
				Parent = card,
			}, {
				corner("round"),
			})

			local knob = create("Frame", {
				Size = UDim2.fromOffset(14, 14),
				Position = state and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2),
				BackgroundColor3 = Theme.Text,
				Parent = switch,
			}, {
				corner("round"),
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
			local itemName = cfg.Title or cfg.Name or "Slider"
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
			local showToggle = (cfg.ShowToggle == nil) and true or (cfg.ShowToggle == true)

			local function formatVal(num)
				if decimals > 0 then
					return string.format("%." .. tostring(decimals) .. "f%s", num, suffix)
				end
				return tostring(math.floor(num + 0.5)) .. suffix
			end

			local card = create("Frame", {
				BackgroundColor3 = Theme.Card,
				Size = UDim2.new(1, 0, 0, 34),
				Parent = page,
			}, {
				corner(7),
				stroke(Theme.Stroke, 1, 0),
			})

			local cardStroke = card:FindFirstChildOfClass("UIStroke")
			local rightOffset = showToggle and -98 or -54

			local titleLabel = create("TextLabel", {
				Text = itemName,
				Font = Enum.Font.GothamMedium,
				TextSize = 12,
				TextColor3 = enabled and Theme.Text or Theme.Disabled,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(12, 0),
				Size = UDim2.new(0.42, -12, 1, 0),
				Parent = card,
			})

			attachItemIcon(card, cfg.Icon, titleLabel, 12, -12)

			local trackHitBox = create("TextButton", {
				Name = "SliderTrackHitBox",
				Text = "",
				BackgroundTransparency = 1,
				Position = UDim2.new(0.44, 0, 0, 0),
				Size = UDim2.new(0.56, rightOffset, 1, 0),
				AutoButtonColor = false,
				Parent = card,
			})

			local track = create("Frame", {
				Name = "SliderTrack",
				BackgroundColor3 = Theme.ToggleOff,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 0, 0.5, 0),
				Size = UDim2.new(1, 0, 0, 5),
				BorderSizePixel = 0,
				Parent = trackHitBox,
			}, {
				corner("round"),
			})

			local initRatio = (value - minVal) / (maxVal - minVal)

			local fill = create("Frame", {
				Name = "SliderFill",
				BackgroundColor3 = enabled and Theme.Accent or Theme.Disabled,
				Size = UDim2.fromScale(initRatio, 1),
				BorderSizePixel = 0,
				ZIndex = 2,
				Parent = track,
			}, {
				corner("round"),
			})

			local thumb = create("Frame", {
				Name = "SliderThumb",
				Size = UDim2.fromOffset(12, 12),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(initRatio, 0, 0.5, 0),
				BackgroundColor3 = enabled and Theme.Text or Theme.Disabled,
				ZIndex = 3,
				Parent = track,
			}, {
				corner("round"),
				stroke(enabled and Theme.Accent or Theme.Stroke, 1.5, 0),
			})

			local thumbStroke = thumb:FindFirstChildOfClass("UIStroke")
			local thumbScale = create("UIScale", { Scale = 1, Parent = thumb })

			local valueLabel = create("TextLabel", {
				Name = "SliderValue",
				Text = formatVal(value),
				Font = Enum.Font.GothamMedium,
				TextSize = 11,
				TextColor3 = enabled and Theme.Text or Theme.Disabled,
				TextXAlignment = Enum.TextXAlignment.Right,
				BackgroundTransparency = 1,
				Position = UDim2.new(1, showToggle and -90 or -48, 0, 0),
				Size = UDim2.fromOffset(38, 34),
				Parent = card,
			})

			local enableSwitch = create("TextButton", {
				Name = "FeatureToggle",
				Text = "",
				Visible = showToggle,
				BackgroundColor3 = enabled and Theme.Accent or Theme.ToggleOff,
				Size = UDim2.fromOffset(36, 18),
				Position = UDim2.new(1, -48, 0.5, -9),
				AutoButtonColor = false,
				Parent = card,
			}, {
				corner("round"),
			})

			local enableKnob = create("Frame", {
				Size = UDim2.fromOffset(14, 14),
				Position = enabled and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2),
				BackgroundColor3 = Theme.Text,
				Parent = enableSwitch,
			}, {
				corner("round"),
			})

			local enableKnobScale = create("UIScale", { Scale = 1, Parent = enableKnob })

			registerAccentElement(function(newAccent)
				if enabled then
					enableSwitch.BackgroundColor3 = newAccent
					fill.BackgroundColor3 = newAccent
					if thumbStroke then
						thumbStroke.Color = newAccent
					end
				end
			end)

			local sliding, activeSlideInput = false, nil

			local function applyRatioVisual(ratio, animate)
				ratio = math.clamp(ratio, 0, 1)
				local targetFill = UDim2.fromScale(ratio, 1)
				local targetThumb = UDim2.new(ratio, 0, 0.5, 0)
				if animate then
					TweenService:Create(fill, SmoothOut, { Size = targetFill }):Play()
					TweenService:Create(thumb, SmoothOut, { Position = targetThumb }):Play()
				else
					fill.Size = targetFill
					thumb.Position = targetThumb
				end
			end

			local function setEnabledState(newEnabled, fireCallbacks)
				enabled = not not newEnabled
				if not enabled then
					sliding, activeSlideInput = false, nil
					TweenService:Create(thumbScale, SmoothOut, { Scale = 1 }):Play()
					if cardStroke then
						TweenService:Create(cardStroke, SmoothOut, { Color = Theme.Stroke }):Play()
					end
				end

				TweenService:Create(enableSwitch, SmoothOut, { BackgroundColor3 = enabled and Theme.Accent or Theme.ToggleOff }):Play()
				TweenService:Create(enableKnob, PopSpring, { Position = enabled and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2) }):Play()
				TweenService:Create(enableKnobScale, FastOut, { Scale = 1.15 }):Play()
				task.delay(0.11, function()
					if enableKnobScale and enableKnobScale.Parent then
						TweenService:Create(enableKnobScale, PopSpring, { Scale = 1 }):Play()
					end
				end)

				TweenService:Create(titleLabel, SmoothOut, { TextColor3 = enabled and Theme.Text or Theme.Disabled }):Play()
				TweenService:Create(valueLabel, SmoothOut, { TextColor3 = enabled and Theme.Text or Theme.Disabled }):Play()
				TweenService:Create(fill, SmoothOut, { BackgroundColor3 = enabled and Theme.Accent or Theme.Disabled }):Play()
				TweenService:Create(thumb, SmoothOut, { BackgroundColor3 = enabled and Theme.Text or Theme.Disabled }):Play()
				if thumbStroke then
					TweenService:Create(thumbStroke, SmoothOut, { Color = enabled and Theme.Accent or Theme.Stroke }):Play()
				end

				if fireCallbacks then
					if cfg.OnToggle then
						task.spawn(cfg.OnToggle, enabled)
					end
					if cfg.Callback then
						task.spawn(cfg.Callback, enabled and value or nil, enabled)
					end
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

			enableSwitch.MouseButton1Click:Connect(function()
				setEnabledState(not enabled, true)
			end)

			trackHitBox.InputBegan:Connect(function(input)
				if not enabled then
					return
				end
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					sliding, activeSlideInput = true, input
					TweenService:Create(thumbScale, PopSpring, { Scale = 1.2 }):Play()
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
					sliding, activeSlideInput = false, nil
					TweenService:Create(thumbScale, PopSpring, { Scale = 1 }):Play()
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
				SetEnabled = function(_, stateBool, fireCallback)
					setEnabledState(stateBool, fireCallback ~= false)
				end,
				GetEnabled = function()
					return enabled
				end,
			}
		end

		function tabObj:AddDropdown(cfg)
			cfg = cfg or {}
			local itemName = cfg.Title or cfg.Name or "Dropdown"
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
			local rowHeight, headerHeight = 28, 36

			local card = create("Frame", {
				BackgroundColor3 = Theme.Card,
				Size = UDim2.new(1, 0, 0, headerHeight),
				ClipsDescendants = true,
				Parent = page,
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

			local titleLbl = create("TextLabel", {
				Text = itemName,
				Font = Enum.Font.GothamMedium,
				TextSize = 12,
				TextColor3 = Theme.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(12, 0),
				Size = UDim2.new(0.48, -12, 1, 0),
				Parent = topBtn,
			})

			attachItemIcon(topBtn, cfg.Icon, titleLbl, 12, -12)

			local valuePill = create("TextLabel", {
				Text = tostring(selected or "None") .. "  ▾",
				Font = Enum.Font.GothamBold,
				TextSize = 11,
				TextColor3 = Theme.Accent,
				TextXAlignment = Enum.TextXAlignment.Right,
				TextTruncate = Enum.TextTruncate.AtEnd,
				BackgroundTransparency = 1,
				Position = UDim2.new(0.48, 0, 0, 0),
				Size = UDim2.new(0.52, -12, 1, 0),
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
				valuePill.Text = tostring(selected or "None") .. (isOpen and "  ▴" or "  ▾")
			end

			registerAccentElement(function(newAccent)
				valuePill.TextColor3 = newAccent
				refreshOptionsVisual()
			end)

			local function setOpen(openState)
				isOpen = not not openState
				TweenService:Create(card, PopSpring, {
					Size = UDim2.new(1, 0, 0, headerHeight + (isOpen and (#optionsList * (rowHeight + 4) + 10) or 0)),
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
					TextSize = 12,
					TextColor3 = Theme.SubText,
					BackgroundColor3 = Theme.Sidebar,
					Size = UDim2.new(1, 0, 0, rowHeight),
					AutoButtonColor = false,
					Parent = listHolder,
				}, {
					corner(6),
				})

				local optScale = create("UIScale", { Scale = 1, Parent = optBtn })
				optBtn.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						TweenService:Create(optScale, FastOut, { Scale = 0.97 }):Play()
					end
				end)
				optBtn.InputEnded:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						TweenService:Create(optScale, PopSpring, { Scale = 1 }):Play()
					end
				end)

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

		function tabObj:AddKeybind(cfg)
			cfg = cfg or {}
			local itemName = cfg.Title or cfg.Name or "Keybind"
			local currentKey = typeof(cfg.Default) == "EnumItem" and cfg.Default or nil
			local listening = false

			local card = create("Frame", {
				BackgroundColor3 = Theme.Card,
				Size = UDim2.new(1, 0, 0, 36),
				Parent = page,
			}, {
				corner(7),
				stroke(Theme.Stroke, 1, 0),
			})

			local titleLbl = create("TextLabel", {
				Text = itemName,
				Font = Enum.Font.GothamMedium,
				TextSize = 12,
				TextColor3 = Theme.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(12, 0),
				Size = UDim2.new(1, -112, 1, 0),
				Parent = card,
			})

			attachItemIcon(card, cfg.Icon, titleLbl, 12, -112)

			local bindBtn = create("TextButton", {
				Text = currentKey and currentKey.Name or "None",
				Font = Enum.Font.GothamBold,
				TextSize = 11,
				TextColor3 = Theme.Text,
				BackgroundColor3 = Theme.Sidebar,
				Size = UDim2.fromOffset(86, 24),
				Position = UDim2.new(1, -98, 0.5, -12),
				AutoButtonColor = false,
				Parent = card,
			}, {
				corner(6),
				stroke(Theme.Stroke, 1, 0),
			})

			addTouchAnimation(bindBtn, 0.93, Theme.CardHover, Theme.CardActive, function()
				return Theme.Sidebar
			end)

			local function updateBindLabel()
				if listening then
					bindBtn.Text = "..."
					bindBtn.TextColor3 = Theme.Accent
				else
					bindBtn.Text = currentKey and currentKey.Name or "None"
					bindBtn.TextColor3 = currentKey and Theme.Text or Theme.SubText
				end
			end

			registerAccentElement(function(newAccent)
				if listening then
					bindBtn.TextColor3 = newAccent
				end
			end)

			local function setKey(newKey, fireChanged)
				currentKey, listening = newKey, false
				updateBindLabel()
				if fireChanged and cfg.OnChange then
					task.spawn(cfg.OnChange, currentKey)
				end
			end

			bindBtn.MouseButton1Click:Connect(function()
				listening = true
				updateBindLabel()
			end)

			UserInputService.InputBegan:Connect(function(input, gameProcessed)
				if listening then
					if input.UserInputType == Enum.UserInputType.Keyboard then
						if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace then
							setKey(nil, true)
						elseif input.KeyCode ~= Enum.KeyCode.Unknown then
							setKey(input.KeyCode, true)
						end
					end
					return
				end
				if not gameProcessed and currentKey and input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == currentKey and cfg.Callback then
					task.spawn(cfg.Callback)
				end
			end)

			registerItem(card, itemName)
			return {
				Set = function(_, newKey)
					setKey(typeof(newKey) == "EnumItem" and newKey or nil, true)
				end,
				Get = function()
					return currentKey
				end,
			}
		end

		function tabObj:AddColorPicker(cfg)
			cfg = cfg or {}
			local itemName = cfg.Title or cfg.Name or "Color"
			local currentColor = typeof(cfg.Default) == "Color3" and cfg.Default or Theme.Accent
			local applyToTheme = cfg.ApplyToTheme ~= false

			local h, s, v = Color3.toHSV(currentColor)
			local isOpen = false
			local collapsedHeight, expandedHeight = 38, 204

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
				Parent = page,
			}, {
				corner(7),
				stroke(Theme.Stroke, 1, 0),
			})

			local topRow = create("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, collapsedHeight),
				Parent = card,
			})

			local titleLbl = create("TextLabel", {
				Text = itemName,
				Font = Enum.Font.GothamMedium,
				TextSize = 12,
				TextColor3 = Theme.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(12, 0),
				Size = UDim2.new(0.42, -12, 1, 0),
				Parent = topRow,
			})

			attachItemIcon(topRow, cfg.Icon, titleLbl, 12, -12)

			local swatchRow = create("Frame", {
				BackgroundTransparency = 1,
				Position = UDim2.new(0.42, 0, 0.5, -8),
				Size = UDim2.new(0.42, -6, 0, 16),
				ClipsDescendants = true,
				Parent = topRow,
			}, {
				create("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Right,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Padding = UDim.new(0, 5),
				}),
			})

			local previewBtn = create("TextButton", {
				Text = "",
				BackgroundColor3 = currentColor,
				Size = UDim2.fromOffset(36, 20),
				Position = UDim2.new(1, -48, 0.5, -10),
				AutoButtonColor = false,
				Parent = topRow,
			}, {
				corner(6),
				stroke(Theme.Text, 1, 0.35),
			})

			addTouchAnimation(previewBtn, 0.92, nil, nil)

			local pickerBody = create("Frame", {
				BackgroundColor3 = Theme.Sidebar,
				Position = UDim2.fromOffset(10, collapsedHeight + 2),
				Size = UDim2.new(1, -20, 0, expandedHeight - collapsedHeight - 12),
				Parent = card,
			}, {
				corner(8),
				stroke(Theme.Stroke, 1, 0.2),
			})

			local svBox = create("Frame", {
				Name = "SVBox",
				BackgroundColor3 = Color3.fromHSV(h, 1, 1),
				Position = UDim2.fromOffset(10, 10),
				Size = UDim2.new(1, -20, 0, 92),
				Parent = pickerBody,
			}, {
				corner(6),
				stroke(Theme.Stroke, 1, 0.2),
			})

			create("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderSizePixel = 0,
				ZIndex = 2,
				Parent = svBox,
			}, {
				corner(6),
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
				corner(6),
				create("UIGradient", {
					Rotation = 90,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(1, 0),
					}),
				}),
			})

			local svCursor = create("Frame", {
				Size = UDim2.fromOffset(12, 12),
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
				Position = UDim2.fromOffset(10, 110),
				Size = UDim2.new(1, -114, 0, 12),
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
				Size = UDim2.fromOffset(12, 14),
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
				Position = UDim2.new(1, -96, 0, 105),
				Size = UDim2.fromOffset(86, 22),
				Parent = pickerBody,
			}, {
				corner(6),
				stroke(Theme.Stroke, 1, 0),
			})

			local hexBox = create("TextBox", {
				Text = colorToHex(currentColor),
				Font = Enum.Font.GothamBold,
				TextSize = 11,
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
						Size = UDim2.fromOffset(14, 14),
						AutoButtonColor = false,
						Parent = swatchRow,
					}, {
						corner("round"),
						stroke(Theme.Text, 1, 0.5),
					})

					dot.MouseButton1Click:Connect(function()
						h, s, v = Color3.toHSV(presetCol)
						syncColorVisuals(true)
					end)
				end
			end

			local draggingSV, draggingHue = false, false
			local activeSVInput, activeHueInput = nil, nil

			local function updateSV(pos)
				s = math.clamp((pos.X - svBox.AbsolutePosition.X) / math.max(svBox.AbsoluteSize.X, 1), 0, 1)
				v = 1 - math.clamp((pos.Y - svBox.AbsolutePosition.Y) / math.max(svBox.AbsoluteSize.Y, 1), 0, 1)
				syncColorVisuals(true)
			end

			local function updateHue(posX)
				h = math.clamp((posX - hueBar.AbsolutePosition.X) / math.max(hueBar.AbsoluteSize.X, 1), 0, 1)
				syncColorVisuals(true)
			end

			svBox.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					draggingSV, activeSVInput = true, input
					updateSV(input.Position)
				end
			end)

			hueBar.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					draggingHue, activeHueInput = true, input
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
					draggingSV, activeSVInput = false, nil
				end
				if input == activeHueInput then
					draggingHue, activeHueInput = false, nil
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
				Icon = cfg.Icon or "refresh-cw",
				ActionText = cfg.ActionText or "Reset",
				Callback = function()
					window:ResetAccent()
					if cfg.Callback then
						task.spawn(cfg.Callback)
					end
					window:Notify({
						Title = "Reset Complete",
						Message = "Default accent restored",
						Icon = "refresh-cw",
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
	Title = "Kerr Hub",
	Subtitle = "",
	ToggleKey = Enum.KeyCode.RightShift,
	ToggleLogo = TOGGLE_LOGO_URL, -- Accepts GitHub URL, "rbxassetid://...", ya "shield"
	Size = UDim2.fromOffset(720, 460),
	MaxSize = Vector2.new(1280, 860),
})

local SettingsTab = Win:CreateTab("Settings", "settings")

SettingsTab:AddColorPicker({
	Name = "Custom Accent",
	Icon = "palette",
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

SettingsTab:AddResetButton({
	Name = "Reset",
	Icon = "refresh-cw",
})
