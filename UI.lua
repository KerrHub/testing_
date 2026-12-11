-- Kerr Hub UI Library (Player Card + Custom Toggle Logo + Big Open Menu + No Main Tab Features + No Transparency + Max 3 Notifications)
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

local function getPlayerHeadshot(userId)
	local fallback = "rbxasset://textures/ui/GuiImagePlaceholder.png"
	if not userId then
		return fallback
	end
	local ok, content = pcall(function()
		return Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
	end)
	if ok and type(content) == "string" and content ~= "" then
		return content
	end
	return fallback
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
	local titleText = options.Title or "Kerr Hub"
	local subtitleText = options.Subtitle or ""
	local toggleKey = options.ToggleKey or Enum.KeyCode.RightShift
	local baseSize = options.Size or UDim2.fromOffset(720, 460)
	local minSize = options.MinSize or Vector2.new(420, 280)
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

	function window:SetToggleLogo(url)
		applyToggleLogo(url)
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
			Text = tabName,
			Font = Enum.Font.GothamMedium,
			TextSize = 13,
			TextColor3 = Theme.SubText,
			BackgroundColor3 = Theme.Sidebar,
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

		function tabObj:AddPlayerCard(cfg)
			cfg = cfg or {}
			local targetPlayer = cfg.Player or LocalPlayer
			local displayName = tostring(cfg.DisplayName or (targetPlayer and targetPlayer.DisplayName) or "Player")
			local userName = tostring(cfg.UserName or (targetPlayer and targetPlayer.Name) or "Player")
			local userId = tonumber(cfg.UserId) or (targetPlayer and targetPlayer.UserId) or 0
			local itemName = cfg.Name or ("Player Card " .. displayName .. " @" .. userName)

			local card = create("Frame", {
				Name = "PlayerCard",
				BackgroundColor3 = Theme.Card,
				Size = UDim2.new(1, 0, 0, 58),
				Parent = page,
			}, {
				corner(8),
				stroke(Theme.Stroke, 1, 0),
			})

			local avatarFrame = create("Frame", {
				Name = "AvatarFrame",
				BackgroundColor3 = Theme.Sidebar,
				Position = UDim2.fromOffset(10, 9),
				Size = UDim2.fromOffset(40, 40),
				ClipsDescendants = true,
				Parent = card,
			}, {
				corner("round"),
				stroke(Theme.Accent, 1.5, 0),
			})

			local avatarStroke = avatarFrame:FindFirstChildOfClass("UIStroke")

			local avatarImage = create("ImageLabel", {
				Name = "AvatarImage",
				Image = getPlayerHeadshot(userId),
				ScaleType = Enum.ScaleType.Crop,
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				Parent = avatarFrame,
			}, {
				corner("round"),
			})

			local displayLabel = create("TextLabel", {
				Text = displayName,
				Font = Enum.Font.GothamBold,
				TextSize = 13,
				TextColor3 = Theme.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(58, 9),
				Size = UDim2.new(1, -148, 0, 18),
				Parent = card,
			})

			local metaLabel = create("TextLabel", {
				Text = string.format("@%s  •  ID: %d", userName, userId),
				Font = Enum.Font.Gotham,
				TextSize = 11,
				TextColor3 = Theme.SubText,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(58, 28),
				Size = UDim2.new(1, -148, 0, 16),
				Parent = card,
			})

			local statusBadge = create("Frame", {
				Name = "StatusBadge",
				BackgroundColor3 = Theme.Sidebar,
				Position = UDim2.new(1, -84, 0.5, -11),
				Size = UDim2.fromOffset(74, 22),
				Parent = card,
			}, {
				corner("round"),
				stroke(Theme.Accent, 1, 0),
			})

			local badgeStroke = statusBadge:FindFirstChildOfClass("UIStroke")

			local statusText = create("TextLabel", {
				Text = tostring(cfg.Status or "Active"),
				Font = Enum.Font.GothamBold,
				TextSize = 11,
				TextColor3 = Theme.Accent,
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				Parent = statusBadge,
			})

			registerAccentElement(function(newAccent)
				statusText.TextColor3 = newAccent
				if avatarStroke then
					avatarStroke.Color = newAccent
				end
				if badgeStroke then
					badgeStroke.Color = newAccent
				end
			end)

			addTouchAnimation(card, 0.99, Theme.CardHover, nil, function()
				return Theme.Card
			end)

			registerItem(card, itemName)
			return {
				SetStatus = function(_, txt)
					statusText.Text = tostring(txt or "")
				end,
				Refresh = function()
					avatarImage.Image = getPlayerHeadshot(userId)
				end,
			}
		end

		function tabObj:AddButton(cfg)
			cfg = cfg or {}
			local itemName = cfg.Name or "Button"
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

			create("TextLabel", {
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
			local itemName = cfg.Name or "Toggle"
			local state = cfg.Default == true

			local card = create("Frame", {
				BackgroundColor3 = Theme.Card,
				Size = UDim2.new(1, 0, 0, 34),
				Parent = page,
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
				Position = UDim2.fromOffset(12, 0),
				Size = UDim2.new(1, -66, 1, 0),
				Parent = card,
			})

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

			local sliding = false
			local activeSlideInput = nil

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
					sliding = false
					activeSlideInput = nil
					TweenService:Create(thumbScale, SmoothOut, { Scale = 1 }):Play()
					if cardStroke then
						TweenService:Create(cardStroke, SmoothOut, { Color = Theme.Stroke }):Play()
					end
				end

				TweenService:Create(enableSwitch, SmoothOut, {
					BackgroundColor3 = enabled and Theme.Accent or Theme.ToggleOff,
				}):Play()
				TweenService:Create(enableKnob, PopSpring, {
					Position = enabled and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2),
				}):Play()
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
					sliding = true
					activeSlideInput = input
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
					sliding = false
					activeSlideInput = nil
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
			local headerHeight = 36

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

			create("TextLabel", {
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
				Size = UDim2.new(1, 0, 0, 36),
				Parent = page,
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
			local itemName = cfg.Name or "Color"
			local currentColor = typeof(cfg.Default) == "Color3" and cfg.Default or Theme.Accent
			local applyToTheme = cfg.ApplyToTheme ~= false

			local h, s, v = Color3.toHSV(currentColor)
			local isOpen = false
			local collapsedHeight = 38
			local expandedHeight = 204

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

			create("TextLabel", {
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

-- Setup
local Win = Library:CreateWindow({
	Title = "Kerr Hub",
	Subtitle = "",
	ToggleKey = Enum.KeyCode.RightShift,
	ToggleLogoUrl = TOGGLE_LOGO_URL,
	Size = UDim2.fromOffset(720, 460),
	MaxSize = Vector2.new(1280, 860),
})

local SettingsTab = Win:CreateTab("Settings")

SettingsTab:AddPlayerCard({
	Player = LocalPlayer,
	Status = "Ready",
})

SettingsTab:AddColorPicker({
	Name = "Custom Accent",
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

SettingsTab:AddResetButton({
	Name = "Reset",
})
