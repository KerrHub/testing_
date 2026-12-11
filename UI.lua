--[[
    ELITE CHEATS | MURDER DUELS
    Kerr Hub UI Library (Custom Toggle Logo + Big Open Menu + No Main Tab Features + No Transparency + Unique Slider + Color Picker + Reset + Max 3 2D Notifications)
    Smooth Aimbot + Sticky Lock + Prediction
    Silent Aim (soft) + Triggerbot
    Full ESP: Box / Corner / Tracer / Name / Dist / Health / Skeleton / Chams
    Bullet Tracers • Hit Markers • Kill Flash
    Knife Aura • Hitbox Expand • No Recoil / No Spread
    Speed / Inf Jump / Noclip / Soft Fly
    Fullbright / No Fog / FPS Boost
    Auto Re-attach • Config Save • UI Color Customize
    Works any UNC executor (Xeno / Wave / Solara / Delta / JJSploit / etc.)
]]

-- ======================== KERR HUB UI LIBRARY ========================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

local CUSTOM_TOGGLE_LOGO_URL = "https://raw.githubusercontent.com/KerrHub/Kerrhub.png/refs/heads/main/2f08b843f04c28f61a85d3f16544539e.jpg"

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

local function loadCustomImageAsset(url, cacheFileName)
	if type(url) ~= "string" or url == "" then
		return nil
	end

	local hasHttp = pcall(function()
		return typeof(game.HttpGet) == "function"
	end)
	local hasWrite = typeof(writefile) == "function"
	local hasCustomAsset = typeof(getcustomasset) == "function"

	if hasHttp and hasWrite and hasCustomAsset then
		local ok, assetId = pcall(function()
			local body = game:HttpGet(url)
			if type(body) == "string" and #body > 0 then
				if not isfolder("KerrHub_Assets") and typeof(makefolder) == "function" then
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

local DefaultTheme = {
	Background = Color3.fromRGB(16, 17, 22),
	Sidebar = Color3.fromRGB(21, 23, 30),
	Card = Color3.fromRGB(27, 29, 38),
	CardHover = Color3.fromRGB(33, 36, 47),
	CardActive = Color3.fromRGB(38, 42, 56),
	Stroke = Color3.fromRGB(42, 46, 60),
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

local function addTouchAnimation(guiObject, pressScale, hoverBgColor, activeBgColor, baseBgGetter)
	local targetScale = pressScale or 0.975
	local uiScale = guiObject:FindFirstChildOfClass("UIScale")
	if not uiScale then
		uiScale = create("UIScale", { Scale = 1, Parent = guiObject })
	end

	local isDown = false

	local function getIdleColor()
		if baseBgGetter then
			return baseBgGetter()
		end
		return Theme.Card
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
		if dragging and input == activeInput then
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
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
		if resizing and input == activeInput then
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				local delta = input.Position - resizeStart
				local newW = math.clamp(startSize.X.Offset + delta.X, minSize.X, maxSize.X)
				local newH = math.clamp(startSize.Y.Offset + delta.Y, minSize.Y, maxSize.Y)
				targetFrame.Size = UDim2.fromOffset(newW, newH)
			end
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
	local titleText = options.Title or "Kerr Hub"
	local subtitleText = options.Subtitle or ""
	local toggleKey = options.ToggleKey or Enum.KeyCode.RightShift
	local baseSize = options.Size or UDim2.fromOffset(720, 460)
	local minSize = options.MinSize or Vector2.new(420, 280)
	local maxSize = options.MaxSize or Vector2.new(1280, 860)
	local defaultAccent = typeof(options.Accent) == "Color3" and options.Accent or DefaultTheme.Accent
	local toggleLogoUrl = options.ToggleLogoUrl or CUSTOM_TOGGLE_LOGO_URL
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

	-- Notification Stack (Max 3 Active Cards)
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

	local toggleButton = create("TextButton", {
		Name = "RoundToggleButton",
		Text = "KH",
		Font = Enum.Font.GothamBlack,
		TextSize = 16,
		TextColor3 = Theme.Text,
		BackgroundColor3 = Theme.Sidebar,
		BackgroundTransparency = 0,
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

	local toggleLogoImage = create("ImageLabel", {
		Name = "ToggleLogoImage",
		Image = "",
		ScaleType = Enum.ScaleType.Crop,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Visible = false,
		ZIndex = 31,
		Parent = toggleButton,
	}, {
		corner("round"),
	})

	task.spawn(function()
		local customAsset = loadCustomImageAsset(toggleLogoUrl, "kerrhub_toggle_logo.jpg")
		if customAsset and toggleLogoImage and toggleLogoImage.Parent then
			toggleLogoImage.Image = customAsset
			toggleLogoImage.Visible = true
			toggleButton.Text = ""
		end
	end)

	local toggleStroke = toggleButton:FindFirstChildOfClass("UIStroke")
	local toggleScale = create("UIScale", { Scale = 1, Parent = toggleButton })

	local mainFrame = create("Frame", {
		Name = "MainFrame",
		Size = baseSize,
		Position = UDim2.fromScale(0.5, 0.5) - UDim2.fromOffset(baseSize.X.Offset / 2, baseSize.Y.Offset / 2),
		BackgroundColor3 = Theme.Background,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = screenGui,
	}, {
		corner(12),
		stroke(Theme.Stroke, 1, 0),
	})

	-- Top Header
	local header = create("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 48),
		BackgroundColor3 = Theme.Sidebar,
		BackgroundTransparency = 0,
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
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = header,
	})

	local hasSubtitle = subtitleText ~= ""

	create("TextLabel", {
		Text = titleText,
		Font = Enum.Font.GothamBold,
		TextSize = 15,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundTransparency = 1,
		ZIndex = 4,
		Position = hasSubtitle and UDim2.fromOffset(16, 8) or UDim2.fromOffset(16, 0),
		Size = hasSubtitle and UDim2.new(0.45, 0, 0, 18) or UDim2.new(0.45, 0, 1, 0),
		Parent = header,
	})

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

	-- Search Bar with Vector Magnifying Glass Icon
	local searchBoxFrame = create("Frame", {
		Name = "SearchBar",
		BackgroundColor3 = Theme.Card,
		BackgroundTransparency = 0,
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
		BackgroundTransparency = 0,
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

	-- Sidebar
	local sidebarWidth = 160
	local sidebar = create("Frame", {
		Name = "Sidebar",
		Size = UDim2.new(0, sidebarWidth, 1, -48),
		Position = UDim2.fromOffset(0, 48),
		BackgroundColor3 = Theme.Sidebar,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = mainFrame,
	})

	create("UIListLayout", {
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = sidebar,
	})

	create("UIPadding", {
		PaddingTop = UDim.new(0, 10),
		PaddingLeft = UDim.new(0, 10),
		PaddingRight = UDim.new(0, 10),
		Parent = sidebar,
	})

	-- Content Container
	local contentArea = create("Frame", {
		Name = "ContentArea",
		Size = UDim2.new(1, -sidebarWidth, 1, -48),
		Position = UDim2.fromOffset(sidebarWidth, 48),
		BackgroundColor3 = Theme.Background,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = mainFrame,
	})

	-- Large Bottom-Right Resize Grip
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
		_screenGui = screenGui,
	}

	local function applySearchFilter()
		local query = string.lower(searchInput.Text or "")
		for _, tabObj in ipairs(window.Tabs) do
			for _, entry in ipairs(tabObj._items) do
				if query == "" or string.find(string.lower(entry.Label), query, 1, true) then
					entry.Frame.Visible = true
				else
					entry.Frame.Visible = false
				end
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
		local customAsset = loadCustomImageAsset(url, "kerrhub_toggle_logo.jpg")
		if customAsset then
			toggleLogoImage.Image = customAsset
			toggleLogoImage.Visible = true
			toggleButton.Text = ""
		end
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

	function window:Destroy()
		if screenGui and screenGui.Parent then
			screenGui:Destroy()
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
			BackgroundTransparency = 0,
			Position = UDim2.fromOffset(cardWidth + 16, 0),
			Size = UDim2.fromOffset(cardWidth, cardHeight),
			Parent = holder,
		}, {
			corner(6),
			stroke(Color3.fromRGB(64, 68, 82), 1, 0),
		})

		local badgeBox = create("Frame", {
			BackgroundColor3 = Color3.fromRGB(48, 51, 62),
			BackgroundTransparency = 0,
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
		local progressTween = TweenService:Create(barFill, TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), {
			Size = UDim2.new(0, 0, 1, 0),
		})
		progressTween:Play()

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

	function window:CreateTab(tabName)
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
				Padding = UDim.new(0, 8),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			create("UIPadding", {
				PaddingTop = UDim.new(0, 12),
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
			Text = tabName,
			Font = Enum.Font.GothamMedium,
			TextSize = 13,
			TextColor3 = Theme.SubText,
			BackgroundColor3 = Theme.Sidebar,
			BackgroundTransparency = 0,
			Size = UDim2.new(1, 0, 0, 34),
			AutoButtonColor = false,
			ZIndex = 4,
			Parent = sidebar,
		}, {
			corner(7),
		})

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
				TweenService:Create(t.Button, SmoothOut, {
					BackgroundColor3 = Theme.Sidebar,
					TextColor3 = Theme.SubText,
				}):Play()
			end
			page.Visible = true
			TweenService:Create(tabBtn, SmoothOut, {
				BackgroundColor3 = Theme.Card,
				TextColor3 = Theme.Text,
			}):Play()
			window.ActiveTab = tabName
			applySearchFilter()
		end

		tabBtn.MouseButton1Click:Connect(selectTab)

		local tabObj = {
			Name = tabName,
			Page = page,
			Button = tabBtn,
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

		function tabObj:AddSection(sectionTitle)
			local secFrame = create("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 22),
				Parent = page,
			})

			create("TextLabel", {
				Text = string.upper(tostring(sectionTitle or "SECTION")),
				Font = Enum.Font.GothamBold,
				TextSize = 11,
				TextColor3 = Theme.SubText,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(4, 2),
				Size = UDim2.new(1, -8, 1, 0),
				Parent = secFrame,
			})

			registerItem(secFrame, tostring(sectionTitle or ""))
			return secFrame
		end

		function tabObj:AddParagraph(cfg)
			cfg = type(cfg) == "table" and cfg or {}
			local pTitle = tostring(cfg.Title or "Info")
			local pContent = tostring(cfg.Content or "")

			local pCard = create("Frame", {
				BackgroundColor3 = Theme.Card,
				BackgroundTransparency = 0,
				Size = UDim2.new(1, 0, 0, 58),
				AutomaticSize = Enum.AutomaticSize.Y,
				Parent = page,
			}, {
				corner(8),
				stroke(Theme.Stroke, 1, 0),
				create("UIPadding", {
					PaddingTop = UDim.new(0, 8),
					PaddingBottom = UDim.new(0, 8),
					PaddingLeft = UDim.new(0, 12),
					PaddingRight = UDim.new(0, 12),
				}),
				create("UIListLayout", {
					Padding = UDim.new(0, 3),
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
			})

			create("TextLabel", {
				Text = pTitle,
				Font = Enum.Font.GothamBold,
				TextSize = 12,
				TextColor3 = Theme.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 16),
				Parent = pCard,
			})

			create("TextLabel", {
				Text = pContent,
				Font = Enum.Font.Gotham,
				TextSize = 11,
				TextColor3 = Theme.SubText,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				TextWrapped = true,
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 16),
				Parent = pCard,
			})

			registerItem(pCard, pTitle .. " " .. pContent)
			return pCard
		end

		function tabObj:AddButton(cfg)
			cfg = cfg or {}
			local itemName = cfg.Name or "Button"
			local actionText = tostring(cfg.ActionText or "Run")

			local btnCard = create("TextButton", {
				Text = "",
				BackgroundColor3 = Theme.Card,
				BackgroundTransparency = 0,
				Size = UDim2.new(1, 0, 0, 38),
				AutoButtonColor = false,
				Parent = page,
			}, {
				corner(8),
				stroke(Theme.Stroke, 1, 0),
			})

			create("TextLabel", {
				Text = itemName,
				Font = Enum.Font.GothamMedium,
				TextSize = 13,
				TextColor3 = Theme.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(12, 0),
				Size = UDim2.new(1, -80, 1, 0),
				Parent = btnCard,
			})

			local runLabel = create("TextLabel", {
				Text = actionText,
				Font = Enum.Font.GothamBold,
				TextSize = 11,
				TextColor3 = Theme.Accent,
				BackgroundTransparency = 1,
				Position = UDim2.new(1, -56, 0, 0),
				Size = UDim2.fromOffset(44, 38),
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
			local itemName = cfg.Name or "Toggle"
			local state = cfg.Default == true

			local card = create("Frame", {
				BackgroundColor3 = Theme.Card,
				BackgroundTransparency = 0,
				Size = UDim2.new(1, 0, 0, 38),
				Parent = page,
			}, {
				corner(8),
				stroke(Theme.Stroke, 1, 0),
			})

			create("TextLabel", {
				Text = itemName,
				Font = Enum.Font.GothamMedium,
				TextSize = 13,
				TextColor3 = Theme.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(12, 0),
				Size = UDim2.new(1, -70, 1, 0),
				Parent = card,
			})

			local switch = create("TextButton", {
				Text = "",
				BackgroundColor3 = state and Theme.Accent or Theme.ToggleOff,
				Size = UDim2.fromOffset(40, 20),
				Position = UDim2.new(1, -52, 0.5, -10),
				AutoButtonColor = false,
				Parent = card,
			}, {
				corner(10),
			})

			local knob = create("Frame", {
				Size = UDim2.fromOffset(16, 16),
				Position = state and UDim2.fromOffset(22, 2) or UDim2.fromOffset(2, 2),
				BackgroundColor3 = Theme.Text,
				Parent = switch,
			}, {
				corner(8),
			})

			local knobScale = create("UIScale", { Scale = 1, Parent = knob })

			local function setState(newState, fireCallback)
				state = not not newState
				TweenService:Create(switch, SmoothOut, {
					BackgroundColor3 = state and Theme.Accent or Theme.ToggleOff,
				}):Play()
				TweenService:Create(knob, PopSpring, {
					Position = state and UDim2.fromOffset(22, 2) or UDim2.fromOffset(2, 2),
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
				BackgroundTransparency = 0,
				Size = UDim2.new(1, 0, 0, 56),
				Parent = page,
			}, {
				corner(9),
				stroke(Theme.Stroke, 1, 0),
			})

			local cardStroke = card:FindFirstChildOfClass("UIStroke")

			local titleLabel = create("TextLabel", {
				Text = itemName,
				Font = Enum.Font.GothamMedium,
				TextSize = 13,
				TextColor3 = enabled and Theme.Text or Theme.Disabled,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(12, 6),
				Size = UDim2.new(0.52, -12, 0, 18),
				Parent = card,
			})

			local valuePill = create("Frame", {
				BackgroundColor3 = Theme.Sidebar,
				BackgroundTransparency = 0,
				Position = UDim2.new(1, -104, 0, 6),
				Size = UDim2.fromOffset(50, 18),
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
				TextSize = 11,
				TextColor3 = enabled and Theme.Accent or Theme.Disabled,
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				Parent = valuePill,
			})

			local enableSwitch = create("TextButton", {
				Name = "SliderToggle",
				Text = "",
				BackgroundColor3 = enabled and Theme.Accent or Theme.ToggleOff,
				Size = UDim2.fromOffset(34, 18),
				Position = UDim2.new(1, -46, 0, 7),
				AutoButtonColor = false,
				Parent = card,
			}, {
				corner(9),
			})

			local enableKnob = create("Frame", {
				Size = UDim2.fromOffset(14, 14),
				Position = enabled and UDim2.fromOffset(18, 2) or UDim2.fromOffset(2, 2),
				BackgroundColor3 = Theme.Text,
				Parent = enableSwitch,
			}, {
				corner(7),
			})

			local enableKnobScale = create("UIScale", { Scale = 1, Parent = enableKnob })

			local track = create("Frame", {
				BackgroundColor3 = Theme.ToggleOff,
				Position = UDim2.fromOffset(12, 35),
				Size = UDim2.new(1, -24, 0, 8),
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
				create("UIGradient", {
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(215, 220, 255)),
					}),
				}),
			})

			local thumbHalo = create("Frame", {
				Size = UDim2.fromOffset(20, 20),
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
				Size = UDim2.fromOffset(13, 13),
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
					enableSwitch.BackgroundColor3 = newAccent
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

			local function setEnabledState(newEnabled, fireCallbacks)
				enabled = not not newEnabled
				if not enabled then
					sliding = false
					activeSlideInput = nil
					TweenService:Create(thumbHaloScale, SmoothOut, { Scale = 1 }):Play()
					TweenService:Create(pillScale, SmoothOut, { Scale = 1 }):Play()
					if cardStroke then
						TweenService:Create(cardStroke, SmoothOut, { Color = Theme.Stroke }):Play()
					end
				end

				TweenService:Create(enableSwitch, SmoothOut, {
					BackgroundColor3 = enabled and Theme.Accent or Theme.ToggleOff,
				}):Play()
				TweenService:Create(enableKnob, PopSpring, {
					Position = enabled and UDim2.fromOffset(18, 2) or UDim2.fromOffset(2, 2),
				}):Play()
				TweenService:Create(enableKnobScale, FastOut, { Scale = 1.15 }):Play()
				task.delay(0.11, function()
					if enableKnobScale and enableKnobScale.Parent then
						TweenService:Create(enableKnobScale, PopSpring, { Scale = 1 }):Play()
					end
				end)

				TweenService:Create(titleLabel, SmoothOut, {
					TextColor3 = enabled and Theme.Text or Theme.Disabled,
				}):Play()
				TweenService:Create(valueLabel, SmoothOut, {
					TextColor3 = enabled and Theme.Accent or Theme.Disabled,
				}):Play()
				TweenService:Create(fill, SmoothOut, {
					BackgroundColor3 = enabled and Theme.Accent or Theme.Disabled,
				}):Play()
				TweenService:Create(thumb, SmoothOut, {
					BackgroundColor3 = enabled and Theme.Text or Theme.Disabled,
				}):Play()
				TweenService:Create(thumbHalo, SmoothOut, {
					BackgroundTransparency = enabled and 0.72 or 1,
				}):Play()
				if pillStroke then
					TweenService:Create(pillStroke, SmoothOut, {
						Color = enabled and Theme.Accent or Theme.Stroke,
					}):Play()
				end
				if thumbStroke then
					TweenService:Create(thumbStroke, SmoothOut, {
						Color = enabled and Theme.Accent or Theme.Stroke,
					}):Play()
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
				local rounded = math.floor(value * stepScale + 0.5) / stepScale
				value = math.clamp(rounded, minVal, maxVal)
				local actualRatio = (value - minVal) / (maxVal - minVal)
				applyRatioVisual(actualRatio, animate)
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
				local rawVal = minVal + (maxVal - minVal) * rel
				applyValue(rawVal, animate, true)
			end

			enableSwitch.MouseButton1Click:Connect(function()
				setEnabledState(not enabled, true)
			end)

			track.InputBegan:Connect(function(input)
				if not enabled then
					return
				end
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					sliding = true
					activeSlideInput = input
					TweenService:Create(thumbHaloScale, PopSpring, { Scale = 1.28 }):Play()
					TweenService:Create(thumbHalo, FastOut, { BackgroundTransparency = 0.45 }):Play()
					TweenService:Create(pillScale, PopSpring, { Scale = 1.08 }):Play()
					if cardStroke then
						TweenService:Create(cardStroke, FastOut, { Color = Theme.Accent }):Play()
					end
					updateFromX(input.Position.X, false)
				end
			end)

			UserInputService.InputChanged:Connect(function(input)
				if sliding and input == activeSlideInput then
					if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
						updateFromX(input.Position.X, false)
					end
				end
			end)

			UserInputService.InputEnded:Connect(function(input)
				if sliding and input == activeSlideInput then
					sliding = false
					activeSlideInput = nil
					TweenService:Create(thumbHaloScale, PopSpring, { Scale = 1 }):Play()
					TweenService:Create(thumbHalo, SmoothOut, { BackgroundTransparency = enabled and 0.72 or 1 }):Play()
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
			local rowHeight = 28
			local headerHeight = 38

			local card = create("Frame", {
				BackgroundColor3 = Theme.Card,
				BackgroundTransparency = 0,
				Size = UDim2.new(1, 0, 0, headerHeight),
				ClipsDescendants = true,
				Parent = page,
			}, {
				corner(8),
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
				TextSize = 13,
				TextColor3 = Theme.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(12, 0),
				Size = UDim2.new(0.48, -12, 1, 0),
				Parent = topBtn,
			})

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
			local itemName = cfg.Name or "Keybind"
			local currentKey = typeof(cfg.Default) == "EnumItem" and cfg.Default or nil
			local listening = false

			local card = create("Frame", {
				BackgroundColor3 = Theme.Card,
				BackgroundTransparency = 0,
				Size = UDim2.new(1, 0, 0, 38),
				Parent = page,
			}, {
				corner(8),
				stroke(Theme.Stroke, 1, 0),
			})

			create("TextLabel", {
				Text = itemName,
				Font = Enum.Font.GothamMedium,
				TextSize = 13,
				TextColor3 = Theme.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(12, 0),
				Size = UDim2.new(1, -112, 1, 0),
				Parent = card,
			})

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
				currentKey = newKey
				listening = false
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

				if not gameProcessed and currentKey and input.UserInputType == Enum.UserInputType.Keyboard then
					if input.KeyCode == currentKey and cfg.Callback then
						task.spawn(cfg.Callback)
					end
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
			local itemName = cfg.Name or "Color"
			local currentColor = typeof(cfg.Default) == "Color3" and cfg.Default or Theme.Accent
			local applyToTheme = cfg.ApplyToTheme == true

			local h, s, v = Color3.toHSV(currentColor)
			local isOpen = false
			local collapsedHeight = 40
			local expandedHeight = 206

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
				BackgroundTransparency = 0,
				Size = UDim2.new(1, 0, 0, collapsedHeight),
				ClipsDescendants = true,
				Parent = page,
			}, {
				corner(8),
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
				TextSize = 13,
				TextColor3 = Theme.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(12, 0),
				Size = UDim2.new(0.42, -12, 1, 0),
				Parent = topRow,
			})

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
				Size = UDim2.fromOffset(36, 22),
				Position = UDim2.new(1, -48, 0.5, -11),
				AutoButtonColor = false,
				Parent = topRow,
			}, {
				corner(6),
				stroke(Theme.Text, 1, 0.35),
			})

			addTouchAnimation(previewBtn, 0.92, nil, nil)

			local pickerBody = create("Frame", {
				BackgroundColor3 = Theme.Sidebar,
				BackgroundTransparency = 0,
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
				BackgroundTransparency = 0,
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

			local draggingSV = false
			local activeSVInput = nil

			local function updateSV(pos)
				local relX = math.clamp((pos.X - svBox.AbsolutePosition.X) / math.max(svBox.AbsoluteSize.X, 1), 0, 1)
				local relY = math.clamp((pos.Y - svBox.AbsolutePosition.Y) / math.max(svBox.AbsoluteSize.Y, 1), 0, 1)
				s = relX
				v = 1 - relY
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
				local relX = math.clamp((posX - hueBar.AbsolutePosition.X) / math.max(hueBar.AbsoluteSize.X, 1), 0, 1)
				h = relX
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

			if cfg.SyncReset ~= false then
				table.insert(window._syncCallbacks, function(resetAccent)
					setColorInternal(resetAccent, false)
				end)
			end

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

-- ======================== SETTINGS ========================
local S = {
    -- Aimbot
    Aimbot          = false,
    SilentAim       = false,
    AlwaysOn        = false,
    AimKey          = Enum.UserInputType.MouseButton2,
    FOV             = 145,
    Smoothness      = 0.10,
    AimPart         = "Head",
    TeamCheck       = true,
    WallCheck       = true,
    Prediction      = true,
    PredMult        = 0.09,
    Sticky          = true,
    ShowFOV         = true,
    FOVColor        = Color3.fromRGB(0, 220, 255),
    AimMethod       = "Camera",

    -- Triggerbot
    Triggerbot      = false,
    TriggerDelay    = 0.03,
    TriggerFOV      = 32,
    TriggerChance   = 100,

    -- Combat
    KnifeAura       = false,
    KnifeRange      = 14,
    KnifeDelay      = 0.11,
    HitboxExpand    = false,
    HitboxSize      = 5.5,
    NoRecoil        = true,
    NoSpread        = true,
    RapidFire       = false,

    -- ESP
    ESP             = true,
    Box             = true,
    BoxStyle        = "Full",
    Tracer          = true,
    TracerOrigin    = "Bottom",
    Name            = true,
    Distance        = true,
    HealthBar       = true,
    HealthText      = true,
    Skeleton        = true,
    Chams           = false,
    ESPTeamCheck    = true,
    MaxDist         = 2500,
    BoxColor        = Color3.fromRGB(0, 220, 255),
    BoxFill         = false,
    TracerColor     = Color3.fromRGB(0, 200, 255),
    NameColor       = Color3.fromRGB(255, 255, 255),
    SkelColor       = Color3.fromRGB(0, 230, 255),
    ChamsColor      = Color3.fromRGB(0, 180, 255),
    VisibleColor    = Color3.fromRGB(80, 255, 140),
    HiddenColor     = Color3.fromRGB(255, 70, 90),

    -- Bullet tracers
    BulletTracer    = true,
    BulletColor     = Color3.fromRGB(0, 255, 220),
    BulletThick     = 2,
    BulletLife      = 1.2,
    BulletMaxDist   = 1500,

    -- Feedback
    HitMarker       = true,
    KillFlash       = true,

    -- Movement
    Speed           = false,
    WalkSpeed       = 28,
    InfJump         = false,
    Noclip          = false,
    Fly             = false,
    FlySpeed        = 48,

    -- World
    FullBright      = false,
    NoFog           = false,
    FPSBoost        = false,

    -- System
    AutoReattach    = true,
}

-- ======================== STATE ========================
local HoldingAim     = false
local HoldingFire    = false
local currentTarget  = nil
local lastTrigger    = 0
local lastKnife      = 0
local espCache       = {}
local bulletLines    = {}
local lastShotTime   = 0
local chamsCache     = {}
local originalSizes  = {}
local flyBV, flyBG

local FOVCircle = Drawing.new("Circle")
FOVCircle.Visible      = false
FOVCircle.Thickness    = 1.4
FOVCircle.Filled       = false
FOVCircle.NumSides     = 72
FOVCircle.Transparency = 0.85
FOVCircle.Color        = S.FOVColor
FOVCircle.Radius       = S.FOV

-- Hit marker
local HitX1 = Drawing.new("Line")
local HitX2 = Drawing.new("Line")
for _, h in ipairs({HitX1, HitX2}) do
    h.Thickness = 2.2
    h.Color = Color3.fromRGB(255, 255, 255)
    h.Visible = false
    h.Transparency = 1
end

-- ======================== HELPERS ========================
local function getChar()
    return LocalPlayer.Character
end

local function getHum()
    local c = getChar()
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function getHRP()
    local c = getChar()
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function isAlive(plr)
    local c = plr.Character
    if not c then return false end
    local h = c:FindFirstChildOfClass("Humanoid")
    return h and h.Health > 0
end

local function isEnemy(plr)
    if plr == LocalPlayer then return false end
    if not isAlive(plr) then return false end
    if S.TeamCheck or S.ESPTeamCheck then
        if LocalPlayer.Team and plr.Team and LocalPlayer.Team == plr.Team then
            return false
        end
    end
    return true
end

local function hasLineOfSight(fromPos, toPart)
    if not S.WallCheck then return true end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {LocalPlayer.Character, toPart.Parent}
    params.IgnoreWater = true
    local result = Workspace:Raycast(fromPos, (toPart.Position - fromPos), params)
    return result == nil or result.Instance:IsDescendantOf(toPart.Parent)
end

local function getPredictedPos(part)
    if not S.Prediction or not part then return part.Position end
    local vel = part.AssemblyLinearVelocity or Vector3.zero
    return part.Position + vel * S.PredMult
end

local function getClosestTarget(maxFOV)
    local closest, closestDist = nil, maxFOV or S.FOV
    local mousePos = UserInputService:GetMouseLocation()

    -- sticky
    if S.Sticky and currentTarget then
        local part = currentTarget
        local char = part and part.Parent
        local plr = char and Players:GetPlayerFromCharacter(char)
        if plr and isEnemy(plr) then
            local pos = getPredictedPos(part)
            local screen, onScreen = Camera:WorldToViewportPoint(pos)
            if onScreen then
                local dist = (Vector2.new(screen.X, screen.Y) - mousePos).Magnitude
                if dist < (maxFOV or S.FOV) * 1.35 and hasLineOfSight(Camera.CFrame.Position, part) then
                    return part
                end
            end
        end
        currentTarget = nil
    end

    for _, plr in ipairs(Players:GetPlayers()) do
        if isEnemy(plr) then
            local char = plr.Character
            local part = char and (char:FindFirstChild(S.AimPart) or char:FindFirstChild("HumanoidRootPart"))
            if part then
                local pos = getPredictedPos(part)
                local screen, onScreen = Camera:WorldToViewportPoint(pos)
                if onScreen then
                    local dist = (Vector2.new(screen.X, screen.Y) - mousePos).Magnitude
                    if dist < closestDist and hasLineOfSight(Camera.CFrame.Position, part) then
                        closestDist = dist
                        closest = part
                    end
                end
            end
        end
    end
    currentTarget = closest
    return closest
end

local function getClosestInRange(range)
    local closest, closestDist = nil, range
    local hrp = getHRP()
    if not hrp then return nil end
    for _, plr in ipairs(Players:GetPlayers()) do
        if isEnemy(plr) then
            local char = plr.Character
            local targetHRP = char and char:FindFirstChild("HumanoidRootPart")
            if targetHRP then
                local dist = (targetHRP.Position - hrp.Position).Magnitude
                if dist < closestDist then
                    closestDist = dist
                    closest = char
                end
            end
        end
    end
    return closest
end

local function worldToScreen(pos)
    local v, on = Camera:WorldToViewportPoint(pos)
    return Vector2.new(v.X, v.Y), on, v.Z
end

-- ======================== UI ========================
local Window = Library:CreateWindow({
    Title = "Kerr Hub",
    Subtitle = "ELITE CHEATS • Murder Duels",
    ToggleKey = Enum.KeyCode.RightShift,
    ToggleLogoUrl = CUSTOM_TOGGLE_LOGO_URL,
    Size = UDim2.fromOffset(720, 460),
    MaxSize = Vector2.new(1280, 860),
})

local AimTab      = Window:CreateTab("Aimbot")
local CombatTab   = Window:CreateTab("Combat")
local ESPTab      = Window:CreateTab("ESP")
local MoveTab     = Window:CreateTab("Movement")
local WorldTab    = Window:CreateTab("World")
local CustomTab   = Window:CreateTab("Customize")
local MiscTab     = Window:CreateTab("Misc")
local InfoTab     = Window:CreateTab("Info")

-- ---------- AIMBOT ----------
AimTab:AddSection("Core Aim")

AimTab:AddToggle({
    Name = "Aimbot",
    Default = S.Aimbot,
    Callback = function(v) S.Aimbot = v end
})

AimTab:AddToggle({
    Name = "Silent Aim (Soft)",
    Default = S.SilentAim,
    Callback = function(v) S.SilentAim = v end
})

AimTab:AddToggle({
    Name = "Always On (no key)",
    Default = S.AlwaysOn,
    Callback = function(v) S.AlwaysOn = v end
})

AimTab:AddToggle({
    Name = "Sticky Target",
    Default = S.Sticky,
    Callback = function(v) S.Sticky = v end
})

AimTab:AddToggle({
    Name = "Team Check",
    Default = S.TeamCheck,
    Callback = function(v) S.TeamCheck = v end
})

AimTab:AddToggle({
    Name = "Wall Check",
    Default = S.WallCheck,
    Callback = function(v) S.WallCheck = v end
})

AimTab:AddToggle({
    Name = "Prediction",
    Default = S.Prediction,
    Callback = function(v) S.Prediction = v end
})

AimTab:AddToggle({
    Name = "Show FOV Circle",
    Default = S.ShowFOV,
    Callback = function(v)
        S.ShowFOV = v
        FOVCircle.Visible = v and (S.Aimbot or S.SilentAim)
    end
})

AimTab:AddDropdown({
    Name = "Aim Part",
    Options = {"Head", "HumanoidRootPart", "UpperTorso", "LowerTorso"},
    Default = S.AimPart,
    Callback = function(opt)
        S.AimPart = type(opt) == "table" and opt[1] or opt
    end
})

AimTab:AddDropdown({
    Name = "Aim Method",
    Options = {"Camera", "Mouse"},
    Default = S.AimMethod,
    Callback = function(opt)
        S.AimMethod = type(opt) == "table" and opt[1] or opt
    end
})

AimTab:AddSlider({
    Name = "FOV Radius",
    Min = 40,
    Max = 400,
    Decimals = 0,
    Default = S.FOV,
    Callback = function(v)
        if type(v) == "number" then
            S.FOV = v
            FOVCircle.Radius = v
        end
    end
})

AimTab:AddSlider({
    Name = "Smoothness (lower = smoother)",
    Min = 0.02,
    Max = 0.35,
    Decimals = 2,
    Default = S.Smoothness,
    Callback = function(v)
        if type(v) == "number" then
            S.Smoothness = v
        end
    end
})

AimTab:AddSlider({
    Name = "Prediction Multiplier",
    Min = 0.02,
    Max = 0.25,
    Decimals = 2,
    Default = S.PredMult,
    Callback = function(v)
        if type(v) == "number" then
            S.PredMult = v
        end
    end
})

AimTab:AddSection("Triggerbot")

AimTab:AddToggle({
    Name = "Triggerbot",
    Default = S.Triggerbot,
    Callback = function(v) S.Triggerbot = v end
})

AimTab:AddSlider({
    Name = "Trigger Delay (s)",
    Min = 0,
    Max = 0.15,
    Decimals = 3,
    Default = S.TriggerDelay,
    Callback = function(v)
        if type(v) == "number" then
            S.TriggerDelay = v
        end
    end
})

AimTab:AddSlider({
    Name = "Trigger FOV",
    Min = 10,
    Max = 80,
    Decimals = 0,
    Default = S.TriggerFOV,
    Callback = function(v)
        if type(v) == "number" then
            S.TriggerFOV = v
        end
    end
})

AimTab:AddSlider({
    Name = "Trigger Chance %",
    Min = 10,
    Max = 100,
    Decimals = 0,
    Suffix = "%",
    Default = S.TriggerChance,
    Callback = function(v)
        if type(v) == "number" then
            S.TriggerChance = v
        end
    end
})

-- ---------- COMBAT ----------
CombatTab:AddSection("Knife / Melee")

CombatTab:AddToggle({
    Name = "Knife Aura",
    Default = S.KnifeAura,
    Callback = function(v) S.KnifeAura = v end
})

CombatTab:AddSlider({
    Name = "Aura Range",
    Min = 6,
    Max = 25,
    Decimals = 1,
    Default = S.KnifeRange,
    Callback = function(v)
        if type(v) == "number" then
            S.KnifeRange = v
        end
    end
})

CombatTab:AddSlider({
    Name = "Aura Delay",
    Min = 0.05,
    Max = 0.3,
    Decimals = 2,
    Default = S.KnifeDelay,
    Callback = function(v)
        if type(v) == "number" then
            S.KnifeDelay = v
        end
    end
})

CombatTab:AddSection("Hitbox & Weapon")

CombatTab:AddToggle({
    Name = "Hitbox Expander",
    Default = S.HitboxExpand,
    Callback = function(v) S.HitboxExpand = v end
})

CombatTab:AddSlider({
    Name = "Hitbox Size",
    Min = 2,
    Max = 12,
    Decimals = 1,
    Default = S.HitboxSize,
    Callback = function(v)
        if type(v) == "number" then
            S.HitboxSize = v
        end
    end
})

CombatTab:AddToggle({
    Name = "No Recoil",
    Default = S.NoRecoil,
    Callback = function(v) S.NoRecoil = v end
})

CombatTab:AddToggle({
    Name = "No Spread",
    Default = S.NoSpread,
    Callback = function(v) S.NoSpread = v end
})

CombatTab:AddToggle({
    Name = "Rapid Fire Assist",
    Default = S.RapidFire,
    Callback = function(v) S.RapidFire = v end
})

-- ---------- ESP ----------
ESPTab:AddSection("Master")

ESPTab:AddToggle({
    Name = "ESP Enabled",
    Default = S.ESP,
    Callback = function(v) S.ESP = v end
})

ESPTab:AddToggle({
    Name = "Team Check (ESP)",
    Default = S.ESPTeamCheck,
    Callback = function(v) S.ESPTeamCheck = v end
})

ESPTab:AddSection("Elements")

ESPTab:AddToggle({
    Name = "Box",
    Default = S.Box,
    Callback = function(v) S.Box = v end
})

ESPTab:AddDropdown({
    Name = "Box Style",
    Options = {"Full", "Corner"},
    Default = S.BoxStyle,
    Callback = function(opt)
        S.BoxStyle = type(opt) == "table" and opt[1] or opt
    end
})

ESPTab:AddToggle({
    Name = "Tracers",
    Default = S.Tracer,
    Callback = function(v) S.Tracer = v end
})

ESPTab:AddDropdown({
    Name = "Tracer Origin",
    Options = {"Bottom", "Center", "Mouse"},
    Default = S.TracerOrigin,
    Callback = function(opt)
        S.TracerOrigin = type(opt) == "table" and opt[1] or opt
    end
})

ESPTab:AddToggle({
    Name = "Name",
    Default = S.Name,
    Callback = function(v) S.Name = v end
})

ESPTab:AddToggle({
    Name = "Distance",
    Default = S.Distance,
    Callback = function(v) S.Distance = v end
})

ESPTab:AddToggle({
    Name = "Health Bar",
    Default = S.HealthBar,
    Callback = function(v) S.HealthBar = v end
})

ESPTab:AddToggle({
    Name = "Health Text",
    Default = S.HealthText,
    Callback = function(v) S.HealthText = v end
})

ESPTab:AddToggle({
    Name = "Skeleton",
    Default = S.Skeleton,
    Callback = function(v) S.Skeleton = v end
})

ESPTab:AddToggle({
    Name = "Chams",
    Default = S.Chams,
    Callback = function(v) S.Chams = v end
})

ESPTab:AddSlider({
    Name = "Max Distance",
    Min = 200,
    Max = 5000,
    Decimals = 0,
    Default = S.MaxDist,
    Callback = function(v)
        if type(v) == "number" then
            S.MaxDist = v
        end
    end
})

ESPTab:AddSection("Colors")

ESPTab:AddColorPicker({
    Name = "Box Color",
    Default = S.BoxColor,
    ApplyToTheme = false,
    SyncReset = false,
    Callback = function(c) S.BoxColor = c end
})

ESPTab:AddColorPicker({
    Name = "Tracer Color",
    Default = S.TracerColor,
    ApplyToTheme = false,
    SyncReset = false,
    Callback = function(c) S.TracerColor = c end
})

ESPTab:AddColorPicker({
    Name = "Name Color",
    Default = S.NameColor,
    ApplyToTheme = false,
    SyncReset = false,
    Callback = function(c) S.NameColor = c end
})

-- ---------- MOVEMENT ----------
MoveTab:AddSection("Speed & Jump")

MoveTab:AddToggle({
    Name = "Speed Hack",
    Default = S.Speed,
    Callback = function(v) S.Speed = v end
})

MoveTab:AddSlider({
    Name = "WalkSpeed",
    Min = 16,
    Max = 80,
    Decimals = 0,
    Default = S.WalkSpeed,
    Callback = function(v)
        if type(v) == "number" then
            S.WalkSpeed = v
        end
    end
})

MoveTab:AddToggle({
    Name = "Infinite Jump",
    Default = S.InfJump,
    Callback = function(v) S.InfJump = v end
})

MoveTab:AddSection("Fly / Noclip")

MoveTab:AddToggle({
    Name = "Fly",
    Default = S.Fly,
    Callback = function(v)
        S.Fly = v
        if not v then
            if flyBV then flyBV:Destroy() flyBV = nil end
            if flyBG then flyBG:Destroy() flyBG = nil end
        end
    end
})

MoveTab:AddSlider({
    Name = "Fly Speed",
    Min = 20,
    Max = 120,
    Decimals = 0,
    Default = S.FlySpeed,
    Callback = function(v)
        if type(v) == "number" then
            S.FlySpeed = v
        end
    end
})

MoveTab:AddToggle({
    Name = "Noclip",
    Default = S.Noclip,
    Callback = function(v) S.Noclip = v end
})

-- ---------- WORLD ----------
WorldTab:AddSection("Visuals")

WorldTab:AddToggle({
    Name = "Fullbright",
    Default = S.FullBright,
    Callback = function(v)
        S.FullBright = v
        if v then
            Lighting.Brightness = 2
            Lighting.ClockTime = 14
            Lighting.FogEnd = 100000
            Lighting.GlobalShadows = false
            Lighting.OutdoorAmbient = Color3.fromRGB(180, 180, 180)
        else
            Lighting.Brightness = 1
            Lighting.GlobalShadows = true
        end
    end
})

WorldTab:AddToggle({
    Name = "No Fog",
    Default = S.NoFog,
    Callback = function(v)
        S.NoFog = v
        if v then
            Lighting.FogEnd = 100000
            Lighting.FogStart = 0
        end
    end
})

WorldTab:AddToggle({
    Name = "FPS Boost",
    Default = S.FPSBoost,
    Callback = function(v)
        S.FPSBoost = v
        if v then
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
            for _, obj in ipairs(Workspace:GetDescendants()) do
                if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Smoke") or obj:IsA("Fire") then
                    obj.Enabled = false
                end
            end
        end
    end
})

WorldTab:AddSection("Bullet Tracers")

WorldTab:AddToggle({
    Name = "Bullet Tracers",
    Default = S.BulletTracer,
    Callback = function(v) S.BulletTracer = v end
})

WorldTab:AddColorPicker({
    Name = "Tracer Color",
    Default = S.BulletColor,
    ApplyToTheme = false,
    SyncReset = false,
    Callback = function(c) S.BulletColor = c end
})

WorldTab:AddSection("Hit Feedback")

WorldTab:AddToggle({
    Name = "Hit Marker",
    Default = S.HitMarker,
    Callback = function(v) S.HitMarker = v end
})

WorldTab:AddToggle({
    Name = "Kill Flash",
    Default = S.KillFlash,
    Callback = function(v) S.KillFlash = v end
})

-- ---------- MISC ----------
MiscTab:AddSection("System")

MiscTab:AddToggle({
    Name = "Auto Re-attach",
    Default = S.AutoReattach,
    Callback = function(v) S.AutoReattach = v end
})

MiscTab:AddButton({
    Name = "Unload Script",
    ActionText = "Unload",
    Callback = function()
        for _, cache in pairs(espCache) do
            for _, d in pairs(cache) do
                if typeof(d) == "Instance" and d.Destroy then
                    pcall(function() d:Destroy() end)
                elseif type(d) == "table" then
                    for _, line in pairs(d) do
                        if line and line.Remove then pcall(function() line:Remove() end) end
                    end
                elseif d and d.Remove then
                    pcall(function() d:Remove() end)
                end
            end
        end
        FOVCircle:Remove()
        HitX1:Remove()
        HitX2:Remove()
        Window:Destroy()
    end
})

-- ---------- CUSTOMIZE UI COLORS ----------
CustomTab:AddSection("UI Accent & Reset")

CustomTab:AddColorPicker({
    Name = "UI Accent Color",
    Default = Theme.Accent,
    ApplyToTheme = true,
    Callback = function(color, hex)
        Window:Notify({
            Title = "Accent Updated",
            Message = "Color set to " .. hex,
            Duration = 2,
            Accent = color,
        })
    end
})

CustomTab:AddResetButton({
    Name = "Reset UI Accent",
    Callback = function()
        print("Reset default accent.")
    end
})

CustomTab:AddSection("ESP Colors")

local boxPicker = CustomTab:AddColorPicker({
    Name = "Box Color",
    Default = S.BoxColor,
    ApplyToTheme = false,
    SyncReset = false,
    Callback = function(c) S.BoxColor = c end
})

local tracerPicker = CustomTab:AddColorPicker({
    Name = "Tracer Color",
    Default = S.TracerColor,
    ApplyToTheme = false,
    SyncReset = false,
    Callback = function(c) S.TracerColor = c end
})

local namePicker = CustomTab:AddColorPicker({
    Name = "Name Color",
    Default = S.NameColor,
    ApplyToTheme = false,
    SyncReset = false,
    Callback = function(c) S.NameColor = c end
})

local skelPicker = CustomTab:AddColorPicker({
    Name = "Skeleton Color",
    Default = S.SkelColor,
    ApplyToTheme = false,
    SyncReset = false,
    Callback = function(c) S.SkelColor = c end
})

local chamsPicker = CustomTab:AddColorPicker({
    Name = "Chams Color",
    Default = S.ChamsColor,
    ApplyToTheme = false,
    SyncReset = false,
    Callback = function(c) S.ChamsColor = c end
})

CustomTab:AddSection("Aim / Feedback")

local fovPicker = CustomTab:AddColorPicker({
    Name = "FOV Circle Color",
    Default = S.FOVColor,
    ApplyToTheme = false,
    SyncReset = false,
    Callback = function(c)
        S.FOVColor = c
        FOVCircle.Color = c
    end
})

local bulletPicker = CustomTab:AddColorPicker({
    Name = "Bullet Tracer Color",
    Default = S.BulletColor,
    ApplyToTheme = false,
    SyncReset = false,
    Callback = function(c) S.BulletColor = c end
})

CustomTab:AddColorPicker({
    Name = "Visible Color",
    Default = S.VisibleColor,
    ApplyToTheme = false,
    SyncReset = false,
    Callback = function(c) S.VisibleColor = c end
})

CustomTab:AddColorPicker({
    Name = "Hidden Color",
    Default = S.HiddenColor,
    ApplyToTheme = false,
    SyncReset = false,
    Callback = function(c) S.HiddenColor = c end
})

CustomTab:AddSection("Presets")

local function applyPalettePreset(presetName, cols)
    S.BoxColor = cols.Box
    S.TracerColor = cols.Tracer
    S.NameColor = cols.Name
    S.SkelColor = cols.Skel
    S.ChamsColor = cols.Chams
    S.FOVColor = cols.FOV
    S.BulletColor = cols.Bullet
    FOVCircle.Color = S.FOVColor

    boxPicker:Set(cols.Box, false)
    tracerPicker:Set(cols.Tracer, false)
    namePicker:Set(cols.Name, false)
    skelPicker:Set(cols.Skel, false)
    chamsPicker:Set(cols.Chams, false)
    fovPicker:Set(cols.FOV, false)
    bulletPicker:Set(cols.Bullet, false)

    Window:Notify({
        Title = "ELITE",
        Message = presetName .. " preset applied",
        Duration = 2,
        Accent = cols.FOV,
    })
end

CustomTab:AddButton({
    Name = "Cyan (Default)",
    ActionText = "Apply",
    Callback = function()
        applyPalettePreset("Cyan", {
            Box = Color3.fromRGB(0, 220, 255),
            Tracer = Color3.fromRGB(0, 200, 255),
            Name = Color3.fromRGB(255, 255, 255),
            Skel = Color3.fromRGB(0, 230, 255),
            Chams = Color3.fromRGB(0, 180, 255),
            FOV = Color3.fromRGB(0, 220, 255),
            Bullet = Color3.fromRGB(0, 255, 220),
        })
    end
})

CustomTab:AddButton({
    Name = "Red Rage",
    ActionText = "Apply",
    Callback = function()
        applyPalettePreset("Red Rage", {
            Box = Color3.fromRGB(255, 50, 60),
            Tracer = Color3.fromRGB(255, 80, 90),
            Name = Color3.fromRGB(255, 245, 245),
            Skel = Color3.fromRGB(255, 110, 120),
            Chams = Color3.fromRGB(255, 40, 50),
            FOV = Color3.fromRGB(255, 55, 70),
            Bullet = Color3.fromRGB(255, 90, 100),
        })
    end
})

CustomTab:AddButton({
    Name = "Purple Elite",
    ActionText = "Apply",
    Callback = function()
        applyPalettePreset("Purple Elite", {
            Box = Color3.fromRGB(180, 80, 255),
            Tracer = Color3.fromRGB(200, 100, 255),
            Name = Color3.fromRGB(255, 255, 255),
            Skel = Color3.fromRGB(190, 100, 255),
            Chams = Color3.fromRGB(160, 60, 255),
            FOV = Color3.fromRGB(180, 80, 255),
            Bullet = Color3.fromRGB(210, 120, 255),
        })
    end
})

CustomTab:AddButton({
    Name = "Green Stealth",
    ActionText = "Apply",
    Callback = function()
        applyPalettePreset("Green Stealth", {
            Box = Color3.fromRGB(50, 255, 120),
            Tracer = Color3.fromRGB(80, 255, 140),
            Name = Color3.fromRGB(220, 255, 230),
            Skel = Color3.fromRGB(60, 255, 130),
            Chams = Color3.fromRGB(40, 220, 100),
            FOV = Color3.fromRGB(50, 255, 120),
            Bullet = Color3.fromRGB(80, 255, 160),
        })
    end
})

-- ---------- INFO ----------
InfoTab:AddSection("ELITE CHEATS • Murder Duels")

InfoTab:AddParagraph({
    Title = "Build",
    Content = "Kerr Hub UI • ELITE CHEATS • Murder Duels\nSticky aim • Full ESP suite\nWorks any UNC executor"
})

InfoTab:AddParagraph({
    Title = "Discord",
    Content = "https://discord.gg/JyHTa3M7h"
})

InfoTab:AddParagraph({
    Title = "Credits",
    Content = "ELITE CHEATS • For robloxscripts.net"
})

-- ======================== ESP DRAW ========================
local function clearESP(plr)
    local cache = espCache[plr]
    if not cache then return end
    for k, v in pairs(cache) do
        if k == "skel" and type(v) == "table" then
            for _, line in pairs(v) do
                if line and line.Remove then pcall(function() line:Remove() end) end
            end
        elseif v and v.Remove then
            pcall(function() v:Remove() end)
        end
    end
    espCache[plr] = nil
end

local function ensureESP(plr)
    if espCache[plr] then return espCache[plr] end
    local cache = {
        box = Drawing.new("Square"),
        boxOutline = Drawing.new("Square"),
        tracer = Drawing.new("Line"),
        name = Drawing.new("Text"),
        dist = Drawing.new("Text"),
        healthBar = Drawing.new("Square"),
        healthBg = Drawing.new("Square"),
        healthTxt = Drawing.new("Text"),
        skel = {},
    }
    for i = 1, 14 do
        cache.skel[i] = Drawing.new("Line")
        cache.skel[i].Thickness = 1.4
        cache.skel[i].Color = S.SkelColor
        cache.skel[i].Visible = false
        cache.skel[i].Transparency = 0.9
    end

    cache.box.Filled = false
    cache.box.Thickness = 1.5
    cache.box.Color = S.BoxColor
    cache.box.Visible = false
    cache.boxOutline.Filled = false
    cache.boxOutline.Thickness = 3
    cache.boxOutline.Color = Color3.new(0,0,0)
    cache.boxOutline.Visible = false
    cache.tracer.Thickness = 1.3
    cache.tracer.Color = S.TracerColor
    cache.tracer.Visible = false
    cache.name.Size = 14
    cache.name.Center = true
    cache.name.Outline = true
    cache.name.Color = S.NameColor
    cache.name.Visible = false
    cache.dist.Size = 12
    cache.dist.Center = true
    cache.dist.Outline = true
    cache.dist.Color = Color3.fromRGB(200, 220, 255)
    cache.dist.Visible = false
    cache.healthBg.Filled = true
    cache.healthBg.Color = Color3.fromRGB(20,20,20)
    cache.healthBg.Visible = false
    cache.healthBar.Filled = true
    cache.healthBar.Visible = false
    cache.healthTxt.Size = 11
    cache.healthTxt.Center = true
    cache.healthTxt.Outline = true
    cache.healthTxt.Color = Color3.fromRGB(255,255,255)
    cache.healthTxt.Visible = false

    espCache[plr] = cache
    return cache
end

local function updateESP()
    if not S.ESP then
        for plr in pairs(espCache) do clearESP(plr) end
        return
    end

    local myHRP = getHRP()
    local viewport = Camera.ViewportSize
    local bottomCenter = Vector2.new(viewport.X / 2, viewport.Y)
    local center = Vector2.new(viewport.X / 2, viewport.Y / 2)
    local mousePos = UserInputService:GetMouseLocation()

    for _, plr in ipairs(Players:GetPlayers()) do
        if not isEnemy(plr) then
            clearESP(plr)
            continue
        end

        local char = plr.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local head = char and char:FindFirstChild("Head")
        if not (hrp and hum and head) then
            clearESP(plr)
            continue
        end

        local dist3d = myHRP and (hrp.Position - myHRP.Position).Magnitude or 9999
        if dist3d > S.MaxDist then
            clearESP(plr)
            continue
        end

        local cache = ensureESP(plr)
        local pos, onScreen, depth = worldToScreen(hrp.Position)
        local headPos = worldToScreen(head.Position + Vector3.new(0, 0.4, 0))
        local footPos = worldToScreen(hrp.Position - Vector3.new(0, 3, 0))

        if not onScreen or depth < 0 then
            for k, v in pairs(cache) do
                if k == "skel" then
                    for _, line in pairs(v) do line.Visible = false end
                elseif v and v.Visible ~= nil then
                    v.Visible = false
                end
            end
            continue
        end

        local height = math.abs(headPos.Y - footPos.Y)
        local width = height * 0.55
        local boxPos = Vector2.new(pos.X - width / 2, headPos.Y)
        local boxSize = Vector2.new(width, height)

        -- Box
        if S.Box then
            cache.box.Position = boxPos
            cache.box.Size = boxSize
            cache.box.Color = S.BoxColor
            cache.box.Visible = true
            cache.boxOutline.Position = boxPos
            cache.boxOutline.Size = boxSize
            cache.boxOutline.Visible = true
        else
            cache.box.Visible = false
            cache.boxOutline.Visible = false
        end

        -- Tracer
        if S.Tracer then
            local origin = bottomCenter
            if S.TracerOrigin == "Center" then origin = center
            elseif S.TracerOrigin == "Mouse" then origin = mousePos end
            cache.tracer.From = origin
            cache.tracer.To = Vector2.new(pos.X, footPos.Y)
            cache.tracer.Color = S.TracerColor
            cache.tracer.Visible = true
        else
            cache.tracer.Visible = false
        end

        -- Name
        if S.Name then
            cache.name.Text = plr.DisplayName or plr.Name
            cache.name.Position = Vector2.new(pos.X, headPos.Y - 16)
            cache.name.Color = S.NameColor
            cache.name.Visible = true
        else
            cache.name.Visible = false
        end

        -- Distance
        if S.Distance then
            cache.dist.Text = string.format("[%d studs]", math.floor(dist3d))
            cache.dist.Position = Vector2.new(pos.X, footPos.Y + 4)
            cache.dist.Visible = true
        else
            cache.dist.Visible = false
        end

        -- Health
        if S.HealthBar or S.HealthText then
            local hp = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
            local barH = height * hp
            local barX = boxPos.X - 5
            if S.HealthBar then
                cache.healthBg.Position = Vector2.new(barX, boxPos.Y)
                cache.healthBg.Size = Vector2.new(3, height)
                cache.healthBg.Visible = true
                cache.healthBar.Position = Vector2.new(barX, boxPos.Y + height - barH)
                cache.healthBar.Size = Vector2.new(3, barH)
                cache.healthBar.Color = Color3.fromRGB(255 * (1 - hp), 255 * hp, 40)
                cache.healthBar.Visible = true
            else
                cache.healthBg.Visible = false
                cache.healthBar.Visible = false
            end
            if S.HealthText then
                cache.healthTxt.Text = tostring(math.floor(hum.Health))
                cache.healthTxt.Position = Vector2.new(barX - 10, boxPos.Y + height / 2)
                cache.healthTxt.Visible = true
            else
                cache.healthTxt.Visible = false
            end
        else
            cache.healthBg.Visible = false
            cache.healthBar.Visible = false
            cache.healthTxt.Visible = false
        end

        -- Skeleton
        if S.Skeleton then
            local bones = {
                {"Head", "UpperTorso"},
                {"UpperTorso", "LowerTorso"},
                {"UpperTorso", "LeftUpperArm"},
                {"LeftUpperArm", "LeftLowerArm"},
                {"LeftLowerArm", "LeftHand"},
                {"UpperTorso", "RightUpperArm"},
                {"RightUpperArm", "RightLowerArm"},
                {"RightLowerArm", "RightHand"},
                {"LowerTorso", "LeftUpperLeg"},
                {"LeftUpperLeg", "LeftLowerLeg"},
                {"LeftLowerLeg", "LeftFoot"},
                {"LowerTorso", "RightUpperLeg"},
                {"RightUpperLeg", "RightLowerLeg"},
                {"RightLowerLeg", "RightFoot"},
            }
            for i, pair in ipairs(bones) do
                local a = char:FindFirstChild(pair[1])
                local b = char:FindFirstChild(pair[2])
                local line = cache.skel[i]
                if a and b and line then
                    local pa, oa = worldToScreen(a.Position)
                    local pb, ob = worldToScreen(b.Position)
                    if oa and ob then
                        line.From = pa
                        line.To = pb
                        line.Color = S.SkelColor
                        line.Visible = true
                    else
                        line.Visible = false
                    end
                elseif line then
                    line.Visible = false
                end
            end
        else
            for _, line in pairs(cache.skel) do line.Visible = false end
        end
    end
end

-- Chams
local function updateChams()
    for plr, hl in pairs(chamsCache) do
        if not S.Chams or not isEnemy(plr) then
            if hl and hl.Parent then hl:Destroy() end
            chamsCache[plr] = nil
        end
    end
    if not S.Chams then return end
    for _, plr in ipairs(Players:GetPlayers()) do
        if isEnemy(plr) and plr.Character then
            if not chamsCache[plr] or not chamsCache[plr].Parent then
                local hl = Instance.new("Highlight")
                hl.FillColor = S.ChamsColor
                hl.OutlineColor = Color3.new(1,1,1)
                hl.FillTransparency = 0.55
                hl.OutlineTransparency = 0.2
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                hl.Parent = plr.Character
                chamsCache[plr] = hl
            end
        end
    end
end

-- ======================== AIMBOT LOOP ========================
local function aimAt(part)
    if not part then return end
    local pos = getPredictedPos(part)
    if S.AimMethod == "Camera" or S.SilentAim then
        local cf = CFrame.new(Camera.CFrame.Position, pos)
        Camera.CFrame = Camera.CFrame:Lerp(cf, S.Smoothness)
    else
        local screen = Camera:WorldToViewportPoint(pos)
        local mousePos = UserInputService:GetMouseLocation()
        local delta = Vector2.new(screen.X - mousePos.X, screen.Y - mousePos.Y) * S.Smoothness
        mousemoverel(delta.X, delta.Y)
    end
end

-- ======================== COMBAT LOOPS ========================
local function knifeAuraTick()
    if not S.KnifeAura then return end
    local now = tick()
    if now - lastKnife < S.KnifeDelay then return end
    local targetChar = getClosestInRange(S.KnifeRange)
    if not targetChar then return end
    local tool = getChar() and getChar():FindFirstChildOfClass("Tool")
    if tool then
        pcall(function()
            tool:Activate()
        end)
        lastKnife = now
    end
end

local function hitboxTick()
    if not S.HitboxExpand then
        for plr, sizes in pairs(originalSizes) do
            local char = plr.Character
            if char then
                for partName, size in pairs(sizes) do
                    local p = char:FindFirstChild(partName)
                    if p and p:IsA("BasePart") then
                        p.Size = size
                    end
                end
            end
        end
        return
    end
    for _, plr in ipairs(Players:GetPlayers()) do
        if isEnemy(plr) and plr.Character then
            local char = plr.Character
            if not originalSizes[plr] then originalSizes[plr] = {} end
            for _, name in ipairs({"Head", "HumanoidRootPart", "UpperTorso", "LowerTorso"}) do
                local p = char:FindFirstChild(name)
                if p and p:IsA("BasePart") then
                    if not originalSizes[plr][name] then
                        originalSizes[plr][name] = p.Size
                    end
                    p.Size = Vector3.new(S.HitboxSize, S.HitboxSize, S.HitboxSize)
                    p.Transparency = 0.7
                    p.CanCollide = false
                end
            end
        end
    end
end

-- ======================== MOVEMENT ========================
local function movementTick()
    local char = getChar()
    local hum = getHum()
    local hrp = getHRP()
    if not (char and hum and hrp) then return end

    if S.Speed then
        hum.WalkSpeed = S.WalkSpeed
    end

    if S.Noclip then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end

    if S.Fly then
        if not flyBV or not flyBV.Parent then
            flyBV = Instance.new("BodyVelocity")
            flyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
            flyBV.Velocity = Vector3.zero
            flyBV.Parent = hrp
        end
        if not flyBG or not flyBG.Parent then
            flyBG = Instance.new("BodyGyro")
            flyBG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
            flyBG.P = 9e4
            flyBG.Parent = hrp
        end
        flyBG.CFrame = Camera.CFrame
        local dir = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.new(0, 1, 0) end
        flyBV.Velocity = dir.Magnitude > 0 and dir.Unit * S.FlySpeed or Vector3.zero
    end
end

-- Infinite jump
UserInputService.JumpRequest:Connect(function()
    if S.InfJump then
        local hum = getHum()
        if hum then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end)

-- ======================== INPUT ========================
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.UserInputType == S.AimKey or input.UserInputType == Enum.UserInputType.MouseButton2 then
        HoldingAim = true
    end
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        HoldingFire = true
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == S.AimKey or input.UserInputType == Enum.UserInputType.MouseButton2 then
        HoldingAim = false
    end
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        HoldingFire = false
    end
end)

-- ======================== MAIN RENDER LOOP ========================
RunService.RenderStepped:Connect(function()
    -- FOV
    FOVCircle.Position = UserInputService:GetMouseLocation()
    FOVCircle.Radius = S.FOV
    FOVCircle.Color = S.FOVColor
    FOVCircle.Visible = S.ShowFOV and (S.Aimbot or S.SilentAim)

    -- Aimbot
    if S.Aimbot or S.SilentAim then
        local shouldAim = S.AlwaysOn or HoldingAim or (S.SilentAim and HoldingFire)
        if shouldAim then
            local target = getClosestTarget(S.FOV)
            if target then
                aimAt(target)
            end
        end
    end

    -- Triggerbot
    if S.Triggerbot and HoldingFire == false then
        local target = getClosestTarget(S.TriggerFOV)
        if target and tick() - lastTrigger > S.TriggerDelay then
            if math.random(1, 100) <= S.TriggerChance then
                pcall(function()
                    mouse1click()
                end)
                lastTrigger = tick()
            end
        end
    end

    updateESP()
    updateChams()
    knifeAuraTick()
    hitboxTick()
    movementTick()
end)

-- ======================== REATTACH ========================
Players.PlayerRemoving:Connect(function(plr)
    clearESP(plr)
    if chamsCache[plr] then
        pcall(function() chamsCache[plr]:Destroy() end)
        chamsCache[plr] = nil
    end
    originalSizes[plr] = nil
end)

LocalPlayer.CharacterAdded:Connect(function()
    if S.AutoReattach then
        task.wait(1)
        -- re-bind nothing special needed; loops already live
    end
end)

-- ======================== NOTIFY ========================
Window:Notify({
    Title = "Kerr Hub • Murder Duels",
    Message = "Loaded. Dominate.",
    Duration = 5
})

print("[KERR HUB] Murder Duels — ready")
