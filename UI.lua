-- Kerr Hub UI Library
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

		function tabObj:AddSection(sectionName)
			local titleStr = tostring(sectionName or "Section")
			local sectionFrame = create("Frame", {
				Name = "Section_" .. titleStr,
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 22),
				Parent = page,
			}, {
				create("UIPadding", {
					PaddingTop = UDim.new(0, 4),
					PaddingLeft = UDim.new(0, 2),
					PaddingRight = UDim.new(0, 2),
				}),
			})

			local secLabel = create("TextLabel", {
				Text = string.upper(titleStr),
				Font = Enum.Font.GothamBold,
				TextSize = 10,
				TextColor3 = Theme.SubText,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundTransparency = 1,
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.new(0, 0, 1, 0),
				Parent = sectionFrame,
			})

			local line = create("Frame", {
				BackgroundColor3 = Theme.Stroke,
				BorderSizePixel = 0,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 0, 0.5, 1),
				Size = UDim2.new(1, 0, 0, 1),
				Parent = sectionFrame,
			})

			local listLayout = create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 8),
				Parent = sectionFrame,
			})

			secLabel.LayoutOrder = 1
			line.LayoutOrder = 2

			registerAccentElement(function(newAccent)
				secLabel.TextColor3 = newAccent
			end)

			return sectionFrame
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
			local itemName = cfg.Name or "Color"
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

--// Services & Globals
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CAS = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera
local CharactersFolder = Workspace:WaitForChild("Characters", 10)

--// Window creation
local Win = Library:CreateWindow({
	Title = "Pirno.ccx",
	Subtitle = "Blox Strike",
	ToggleKey = Enum.KeyCode.RightShift,
	ToggleLogoUrl = TOGGLE_LOGO_URL,
	Size = UDim2.fromOffset(720, 460),
	MaxSize = Vector2.new(1280, 860),
})

--// ==========================================
--// TABS
--// ==========================================
local Tab_Combat  = Win:CreateTab("Combat")
local Tab_Skins   = Win:CreateTab("Skins")
local Tab_Visuals = Win:CreateTab("Visuals")
local SettingsTab = Win:CreateTab("Settings")

--// ==========================================
--// SHARED LOGIC (TEAM CHECK)
--// ==========================================
local function getTFolder() return CharactersFolder:FindFirstChild("Terrorists") end
local function getCTFolder() return CharactersFolder:FindFirstChild("Counter-Terrorists") end

local function isAlive()
	local t, ct = getTFolder(), getCTFolder()
	return (t and t:FindFirstChild(player.Name)) or (ct and ct:FindFirstChild(player.Name))
end

local function getEnemyFolder()
	if not isAlive() then return nil end
	local t, ct = getTFolder(), getCTFolder()
	if t and t:FindFirstChild(player.Name) then return ct end
	if ct and ct:FindFirstChild(player.Name) then return t end
	return nil
end

--// ==========================================
--// AIMBOT & FOV LOGIC
--// ==========================================
local AimbotEnabled = false
local ShowFOV = false
local FOV_Radius = 100
local Smoothing = 3
local AimKey = Enum.UserInputType.MouseButton2
local isAiming = false

local FOVCircle = Drawing.new("Circle")
FOVCircle.Position = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
FOVCircle.Radius = FOV_Radius
FOVCircle.Filled = false
FOVCircle.Color = Color3.fromRGB(255, 255, 255)
FOVCircle.Visible = false
FOVCircle.Thickness = 1

local function getClosestEnemyToMouse()
	local closestEnemy = nil
	local shortestDistance = FOV_Radius
	local enemyFolder = getEnemyFolder()
	
	if not enemyFolder or not AimbotEnabled then return nil end
	
	local mousePos = UserInputService:GetMouseLocation()
	
	for _, enemy in ipairs(enemyFolder:GetChildren()) do
		local hum = enemy:FindFirstChildOfClass("Humanoid")
		local head = enemy:FindFirstChild("Head")
		
		if hum and hum.Health > 0 and head then
			local headPos, onScreen = camera:WorldToViewportPoint(head.Position)
			if onScreen then
				local distance = (Vector2.new(headPos.X, headPos.Y) - mousePos).Magnitude
				if distance < shortestDistance then
					shortestDistance = distance
					closestEnemy = head
				end
			end
		end
	end
	return closestEnemy
end

UserInputService.InputBegan:Connect(function(input)
	if input.UserInputType == AimKey then isAiming = true end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == AimKey then isAiming = false end
end)

RunService.RenderStepped:Connect(function()
	if ShowFOV then
		FOVCircle.Position = UserInputService:GetMouseLocation()
		FOVCircle.Radius = FOV_Radius
		FOVCircle.Visible = true
	else
		FOVCircle.Visible = false
	end

	if not isAiming or not isAlive() or not AimbotEnabled then return end
	
	local targetHead = getClosestEnemyToMouse()
	if targetHead then
		local headPos = camera:WorldToViewportPoint(targetHead.Position)
		local mousePos = UserInputService:GetMouseLocation()
		
		local moveX = (headPos.X - mousePos.X) / Smoothing
		local moveY = (headPos.Y - mousePos.Y) / Smoothing
		
		if mousemoverel then
			mousemoverel(moveX, moveY)
		end
	end
end)

Tab_Combat:AddSection("Aimbot & FOV")

Tab_Combat:AddToggle({
	Name = "Enable Aimbot (Hold Right Click)",
	Default = false,
	Callback = function(Value) AimbotEnabled = Value end
})

Tab_Combat:AddToggle({
	Name = "Show FOV Circle",
	Default = false,
	Callback = function(Value) ShowFOV = Value end
})

Tab_Combat:AddSlider({
	Name = "FOV Radius",
	Min = 10,
	Max = 500,
	Default = 100,
	Suffix = "px",
	ShowToggle = false,
	Callback = function(Value) FOV_Radius = Value end
})

Tab_Combat:AddSlider({
	Name = "Aimbot Smoothing",
	Min = 1,
	Max = 10,
	Default = 3,
	Suffix = " (Lower is faster)",
	ShowToggle = false,
	Callback = function(Value) Smoothing = Value end
})

--// ==========================================
--// TRIGGERBOT LOGIC
--// ==========================================
local TriggerBotEnabled = false
local TriggerBotDelay = 0

Tab_Combat:AddSection("TriggerBot")

Tab_Combat:AddToggle({
	Name = "Enable TriggerBot",
	Default = false,
	Callback = function(Value) TriggerBotEnabled = Value end
})

Tab_Combat:AddSlider({
	Name = "Shot Delay",
	Min = 0,
	Max = 500,
	Default = 0,
	Suffix = "ms",
	ShowToggle = false,
	Callback = function(Value) TriggerBotDelay = Value end
})

task.spawn(function()
	while task.wait(0.01) do
		if TriggerBotEnabled and isAlive() then
			local viewportSize = camera.ViewportSize
			local ray = camera:ViewportPointToRay(viewportSize.X / 2, viewportSize.Y / 2)
			local raycastParams = RaycastParams.new()
			raycastParams.FilterType = Enum.RaycastFilterType.Exclude
			
			local ignoreList = {camera}
			if player.Character then table.insert(ignoreList, player.Character) end
			raycastParams.FilterDescendantsInstances = ignoreList
			
			local result = Workspace:Raycast(ray.Origin, ray.Direction * 1000, raycastParams)
			
			if result and result.Instance then
				local hitPart = result.Instance
				local model = hitPart:FindFirstAncestorOfClass("Model")
				if model and model:FindFirstChildOfClass("Humanoid") then
					local enemyFolder = getEnemyFolder()
					if enemyFolder and model.Parent == enemyFolder then
						local hum = model:FindFirstChildOfClass("Humanoid")
						if hum and hum.Health > 0 then
							if TriggerBotDelay > 0 then task.wait(TriggerBotDelay / 1000) end
							if mouse1click then mouse1click() end
							task.wait(0.05)
						end
					end
				end
			end
		end
	end
end)

--// ==========================================
--// SIMPLE HITBOX LOGIC (NO HOOKS)
--// ==========================================
local HitboxEnabled = false
local HitboxSize = 3
local originalHeadSizes = {}

Tab_Combat:AddSection("Hitbox Expander")

Tab_Combat:AddToggle({
	Name = "Enable Hitbox",
	Default = false,
	Callback = function(Value) 
		HitboxEnabled = Value 
	end
})

Tab_Combat:AddSlider({
	Name = "Hitbox Size",
	Min = 1,
	Max = 3,
	Decimals = 1,
	Default = 3,
	Suffix = " Studs",
	ShowToggle = false,
	Callback = function(Value) 
		HitboxSize = Value 
	end
})

task.spawn(function()
	while task.wait(0.5) do
		local enemyFolder = getEnemyFolder()
		if enemyFolder then
			for _, enemy in ipairs(enemyFolder:GetChildren()) do
				local head = enemy:FindFirstChild("Head")
				local hum = enemy:FindFirstChildOfClass("Humanoid")
				
				if head and hum and hum.Health > 0 then
					-- Cache original size if not saved
					if not originalHeadSizes[head] then
						originalHeadSizes[head] = head.Size
					end
					
					if HitboxEnabled then
						head.Size = Vector3.new(HitboxSize, HitboxSize, HitboxSize)
						head.CanCollide = false
						head.Transparency = 0.5
					else
						-- Revert to normal if disabled
						if originalHeadSizes[head] and head.Size ~= originalHeadSizes[head] then
							head.Size = originalHeadSizes[head]
							head.Transparency = 0
						end
					end
				end
			end
		end
	end
end)

--// ==========================================
--// BHOP (BUNNY HOP) LOGIC
--// ==========================================
local BhopEnabled = false

Tab_Combat:AddSection("Movement")

Tab_Combat:AddToggle({
	Name = "Enable Bunny Hop (Hold Space)",
	Default = false,
	Callback = function(Value) 
		BhopEnabled = Value 
	end
})

RunService.RenderStepped:Connect(function()
	if BhopEnabled and UserInputService:IsKeyDown(Enum.KeyCode.Space) and isAlive() then
		if player.Character then
			local hum = player.Character:FindFirstChildOfClass("Humanoid")
			if hum and hum:GetState() ~= Enum.HumanoidStateType.Jumping and hum:GetState() ~= Enum.HumanoidStateType.Freefall then
				hum.Jump = true
			end
		end
	end
end)

--// ==========================================
--// SKINS TAB LOGIC
--// ==========================================
local scriptRunning = false
local selectedKnife = "Butterfly Knife"
local spawned = false
local inspecting = false
local swinging = false
local lastAttackTime = 0

local ATTACK_COOLDOWN = 1
local ACTION_INSPECT = "InspectKnifeAction"
local ACTION_ATTACK  = "AttackKnifeAction"

pcall(function() RS.Assets.Weapons.Karambit.Camera.ViewmodelLight.Transparency = 1 end)

local knives = {
	["Karambit"]       = {Offset = CFrame.new(0, -1.5, 1.5)},
	["Butterfly Knife"] = {Offset = CFrame.new(0, -1.5, 1.5)},
	["M9 Bayonet"]     = {Offset = CFrame.new(0, -1.5, 1)},
	["Flip Knife"]     = {Offset = CFrame.new(0, -1.5, 1.25)},
	["Gut Knife"]      = {Offset = CFrame.new(0, -1.5, 0.5)},
}

local vm, animator
local equipAnim, idleAnim, inspectAnim, HeavySwingAnim, Swing1Anim, Swing2Anim

local function getKnifeInCamera() return camera:FindFirstChild("T Knife") or camera:FindFirstChild("CT Knife") end

local function cleanPart(part)
	if not part:IsA("BasePart") then return end
	part.CanCollide, part.Anchored, part.CastShadow, part.CanTouch, part.CanQuery = false, false, false, false, false
end

local function disableCollisions(model)
	for _, part in model:GetDescendants() do cleanPart(part) end
end

local function hideOriginalKnife(knife)
	for _, part in knife:GetDescendants() do
		if part:IsA("BasePart") or part:IsA("MeshPart") or part:IsA("Texture") then part.Transparency = 1 end
	end
end

local function playSound(folder, name)
	local weaponSounds = RS.Sounds:FindFirstChild(selectedKnife)
	if not weaponSounds then return end
	local sound = weaponSounds:WaitForChild(folder):WaitForChild(name):Clone()
	sound.Parent = camera
	sound:Play()
	sound.Ended:Once(function() sound:Destroy() end)
	return sound
end

local function attachAsset(folder, armPartName, assetModelName, finalName, offset)
	local targetArm = vm:FindFirstChild(armPartName)
	if not targetArm then return end
	local assetMesh = folder:WaitForChild(assetModelName):Clone()
	cleanPart(assetMesh)
	assetMesh.Name = finalName
	assetMesh.Parent = targetArm
	local motor = Instance.new("Motor6D")
	motor.Part0, motor.Part1, motor.C0, motor.Parent = targetArm, assetMesh, offset, targetArm
end

local function handleAction(actionName, inputState, inputObject)
	if inputState ~= Enum.UserInputState.Begin or not spawned or not animator or not isAlive() then return Enum.ContextActionResult.Pass end

	if actionName == ACTION_INSPECT then
		if (equipAnim and equipAnim.IsPlaying) or inspecting or swinging then return Enum.ContextActionResult.Pass end
		inspecting = true
		if idleAnim then idleAnim:Stop() end
		inspectAnim:Play()
		inspectAnim.Stopped:Once(function() inspecting = false end)
	elseif actionName == ACTION_ATTACK then
		local currentTime = os.clock()
		if (equipAnim and equipAnim.IsPlaying) or (currentTime - lastAttackTime < ATTACK_COOLDOWN) then return Enum.ContextActionResult.Pass end
		lastAttackTime = currentTime
		if inspecting then inspecting = false; if inspectAnim then inspectAnim:Stop() end end
		swinging = true
		if idleAnim then idleAnim:Stop() end
		local anims = {HeavySwingAnim, Swing1Anim, Swing2Anim}
		local chosenAnim = anims[math.random(1, #anims)]
		local soundFolder = (chosenAnim == HeavySwingAnim and "HitOne") or (chosenAnim == Swing1Anim and "HitTwo") or "HitThree"
		chosenAnim:Play()
		local s = playSound(soundFolder, "1")
		if s then s.Volume = 5 end
		chosenAnim.Stopped:Once(function() swinging = false end)
	end
	return Enum.ContextActionResult.Pass
end

local function removeViewmodel()
	spawned = false
	CAS:UnbindAction(ACTION_INSPECT)
	CAS:UnbindAction(ACTION_ATTACK)
	if vm then vm:Destroy() vm = nil end
	animator, inspecting, swinging = nil, false, false
end

local function spawnViewmodel(knife)
	if spawned or not scriptRunning then return end
	local myModel = isAlive()
	if not myModel then return end
	spawned = true

	local knifeTemplate = RS.Assets.Weapons:WaitForChild(selectedKnife)
	local knifeOffset = knives[selectedKnife].Offset
	vm = knifeTemplate:WaitForChild("Camera"):Clone()
	vm.Name, vm.Parent = selectedKnife, camera

	disableCollisions(vm)
	hideOriginalKnife(knife)

	if myModel.Parent.Name == "Terrorists" then
		local tGloves = RS.Assets.Weapons:WaitForChild("T Glove")
		attachAsset(tGloves, "Left Arm", "Left Arm", "Glove", CFrame.new(0, 0, -1.5))
		attachAsset(tGloves, "Right Arm", "Right Arm", "Glove", CFrame.new(0, 0, -1.5))
	else
		local sleeves = RS.Assets.Sleeves:WaitForChild("IDF")
		local ctGloves = RS.Assets.Weapons:WaitForChild("CT Glove")
		attachAsset(sleeves, "Left Arm", "Left Arm", "Sleeve", CFrame.new(0, 0, 0.5))
		attachAsset(ctGloves, "Left Arm", "Left Arm", "Glove", CFrame.new(0, 0, -1.5))
		attachAsset(sleeves, "Right Arm", "Right Arm", "Sleeve", CFrame.new(0, 0, 0.5))
		attachAsset(ctGloves, "Right Arm", "Right Arm", "Glove", CFrame.new(0, 0, -1.5))
	end

	local animController = vm:FindFirstChildOfClass("AnimationController") or vm:FindFirstChildOfClass("Animator")
	animator = animController:FindFirstChildWhichIsA("Animator") or animController
	local animFolder = RS.Assets.WeaponAnimations:WaitForChild(selectedKnife):WaitForChild("CameraAnimations")

	equipAnim = animator:LoadAnimation(animFolder:WaitForChild("Equip"))
	idleAnim = animator:LoadAnimation(animFolder:WaitForChild("Idle"))
	inspectAnim = animator:LoadAnimation(animFolder:WaitForChild("Inspect"))
	HeavySwingAnim = animator:LoadAnimation(animFolder:WaitForChild("Heavy Swing"))
	Swing1Anim = animator:LoadAnimation(animFolder:WaitForChild("Swing1"))
	Swing2Anim = animator:LoadAnimation(animFolder:WaitForChild("Swing2"))

	vm:SetPrimaryPartCFrame(camera.CFrame * CFrame.new(0, -1.5, 5))
	TweenService:Create(vm.PrimaryPart, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		CFrame = camera.CFrame * knifeOffset
	}):Play()

	equipAnim:Play()
	playSound("Equip", "1")

	CAS:BindAction(ACTION_INSPECT, handleAction, false, Enum.KeyCode.F)
	CAS:BindAction(ACTION_ATTACK, handleAction, false, Enum.UserInputType.MouseButton1)
end

RunService.RenderStepped:Connect(function()
	if not scriptRunning or not vm or not vm.PrimaryPart then return end
	vm.PrimaryPart.CFrame = camera.CFrame * knives[selectedKnife].Offset
	if not (equipAnim and equipAnim.IsPlaying) and not inspecting and not swinging then
		if idleAnim and not idleAnim.IsPlaying then idleAnim:Play() end
	end
end)

task.spawn(function()
	while task.wait(0.1) do
		local living = isAlive()
		local currentKnife = getKnifeInCamera()
		if scriptRunning and living and currentKnife and not spawned then
			spawnViewmodel(currentKnife)
		elseif (not scriptRunning or not currentKnife or not living) and spawned then
			removeViewmodel()
		end
	end
end)

local SkinChangerEnabled = false
local SelectedSkins = {}
local DropdownObjects = {}
local SkinOptions = {}
local COOLDOWN = 0.1
local WEAR = "Factory New"

local CT_ONLY = {["USP-S"]=true, ["Five-SeveN"]=true, ["MP9"]=true, ["FAMAS"]=true, ["M4A1-S"]=true, ["M4A4"]=true, ["AUG"]=true}
local SHARED = {["P250"]=true, ["Desert Eagle"]=true, ["Dual Berettas"]=true, ["Negev"]=true, ["P90"]=true, ["Nova"]=true, ["XM1014"]=true, ["AWP"]=true, ["SSG 08"]=true}
local KNIVES = {["Karambit"]=true, ["Butterfly Knife"]=true, ["M9 Bayonet"]=true, ["Flip Knife"]=true, ["Gut Knife"]=true, ["T Knife"]=true, ["CT Knife"]=true}
local GLOVES = {["Sports Gloves"]=true}
local SkinsFolder = RS:WaitForChild("Assets"):WaitForChild("Skins")
local IgnoreFolders = {["HE Grenade"]=true, ["Incendiary Grenade"]=true, ["Molotov"]=true, ["Smoke Grenade"]=true, ["Flashbang"]=true, ["Decoy Grenade"]=true, ["C4"]=true, ["CT Glove"]=true, ["T Glove"]=true}

local function applyWeaponSkin(model)
	if not model or not SkinChangerEnabled or not isAlive() then return end
	local skinName = SelectedSkins[model.Name]
	if not skinName then return end

	pcall(function()
		local skinFolder = SkinsFolder:FindFirstChild(model.Name)
		if not skinFolder then return end
		local skinType = skinFolder:FindFirstChild(skinName)
		local sourceFolder = skinType and skinType:FindFirstChild("Camera") and skinType.Camera:FindFirstChild(WEAR)
		if not sourceFolder then return end

		for _, obj in camera:GetChildren() do
			local left, right = obj:FindFirstChild("Left Arm"), obj:FindFirstChild("Right Arm")
			if left or right then
				local gloveFolder = SkinsFolder:FindFirstChild("Sports Gloves")
				local gloveSkin = gloveFolder and gloveFolder:FindFirstChild(SelectedSkins["Sports Gloves"])
				local gloveSource = gloveSkin and gloveSkin:FindFirstChild("Camera") and gloveSkin.Camera:FindFirstChild(WEAR)
				if gloveSource then
					for _, side in {"Left Arm", "Right Arm"} do
						local arm, src = obj:FindFirstChild(side), gloveSource:FindFirstChild(side)
						if arm and src then
							local gloveMesh = arm:FindFirstChild("Glove")
							if gloveMesh then
								local existing = gloveMesh:FindFirstChildOfClass("SurfaceAppearance")
								if existing then existing:Destroy() end
								local clone = src:Clone()
								clone.Name, clone.Parent = "SurfaceAppearance", gloveMesh
							end
						end
					end
				end
			end
		end

		if not GLOVES[model.Name] then
			local weaponFolder = model:FindFirstChild("Weapon")
			if weaponFolder then
				for _, part in weaponFolder:GetDescendants() do
					if part:IsA("BasePart") then
						local newSkin = sourceFolder:FindFirstChild(part.Name)
						if newSkin then
							local existing = part:FindFirstChildOfClass("SurfaceAppearance")
							if existing then existing:Destroy() end
							local clone = newSkin:Clone()
							clone.Name, clone.Parent = "SurfaceAppearance", part
						end
					end
				end
			end
		end
		model:SetAttribute("SkinApplied", skinName)
	end)
end

Tab_Skins:AddToggle({
	Name = "Enable Skin Changer",
	Default = false,
	Callback = function(Value)
		SkinChangerEnabled = Value
		if not Value then for _, obj in camera:GetChildren() do obj:SetAttribute("SkinApplied", nil) end end
	end
})

Tab_Skins:AddButton({
	Name = "Randomize All Skins",
	ActionText = "Roll",
	Callback = function()
		for weaponName, optionsList in pairs(SkinOptions) do
			if #optionsList > 0 then
				local randomSkin = optionsList[math.random(1, #optionsList)]
				if DropdownObjects[weaponName] then
					for _, dropdown in ipairs(DropdownObjects[weaponName]) do dropdown:Set(randomSkin) end
				end
			end
		end
	end,
})

local function CreateSkinDropdown(weaponName)
	local folder = SkinsFolder:FindFirstChild(weaponName)
	if not folder then return end
	
	local options = {}
	for _, skin in folder:GetChildren() do table.insert(options, skin.Name) end
	SkinOptions[weaponName] = options
	
	if not SelectedSkins[weaponName] then SelectedSkins[weaponName] = options[1] end

	local dp = Tab_Skins:AddDropdown({
		Name = weaponName,
		Options = options,
		Default = SelectedSkins[weaponName],
		Callback = function(newSkin)
			SelectedSkins[weaponName] = newSkin
			if DropdownObjects[weaponName] then
				for _, other in DropdownObjects[weaponName] do
					if other.Get() ~= newSkin then other:Set(newSkin) end
				end
			end
			for _, obj in camera:GetChildren() do obj:SetAttribute("SkinApplied", nil); applyWeaponSkin(obj) end
		end
	})
	DropdownObjects[weaponName] = DropdownObjects[weaponName] or {}
	table.insert(DropdownObjects[weaponName], dp)
end

Tab_Skins:AddToggle({
	Name = "Enable Custom Knife",
	Default = false,
	Callback = function(Value)
		scriptRunning = Value; if not Value then removeViewmodel() end
	end
})

Tab_Skins:AddDropdown({
	Name = "Selected Custom Knife",
	Options = {"Butterfly Knife", "Karambit", "M9 Bayonet", "Flip Knife", "Gut Knife"},
	Default = "Butterfly Knife",
	Callback = function(newKnife)
		selectedKnife = newKnife; if spawned then removeViewmodel() end
	end
})

for name in pairs(KNIVES) do CreateSkinDropdown(name) end
for name in pairs(GLOVES) do CreateSkinDropdown(name) end
for name in pairs(CT_ONLY) do CreateSkinDropdown(name) end
for name in pairs(SHARED) do CreateSkinDropdown(name) end

for _, folder in SkinsFolder:GetChildren() do
	local n = folder.Name
	if not IgnoreFolders[n] and not KNIVES[n] and not GLOVES[n] and not CT_ONLY[n] and not SHARED[n] then CreateSkinDropdown(n) end
end

camera.ChildAdded:Connect(function(obj)
	if not SkinChangerEnabled or not isAlive() then return end
	task.wait(COOLDOWN); applyWeaponSkin(obj)
end)

task.spawn(function()
	while task.wait(0.5) do
		if SkinChangerEnabled and isAlive() then
			for _, obj in camera:GetChildren() do
				if SelectedSkins[obj.Name] and obj:GetAttribute("SkinApplied") ~= SelectedSkins[obj.Name] then applyWeaponSkin(obj) end
			end
		end
	end
end)

--// ==========================================
--// VISUALS TAB LOGIC (ESP & WORLD)
--// ==========================================
local EspEnabled, EspBox, EspName, EspHealth, EspDistance = false, true, true, true, true
local espCache = {}

local function createESP()
	local esp = {
		boxOutline = Drawing.new("Square"), box = Drawing.new("Square"),
		name = Drawing.new("Text"), distance = Drawing.new("Text"),
		healthOutline = Drawing.new("Line"), healthBar = Drawing.new("Line")
	}
	esp.boxOutline.Thickness = 3; esp.boxOutline.Filled = false; esp.boxOutline.Color = Color3.new(0, 0, 0)
	esp.box.Thickness = 1; esp.box.Filled = false; esp.box.Color = Color3.fromRGB(255, 50, 50)
	esp.name.Center = true; esp.name.Outline = true; esp.name.Color = Color3.new(1, 1, 1); esp.name.Size = 16
	esp.distance.Center = true; esp.distance.Outline = true; esp.distance.Color = Color3.new(0.8, 0.8, 0.8); esp.distance.Size = 13
	esp.healthOutline.Thickness = 3; esp.healthOutline.Color = Color3.new(0, 0, 0)
	esp.healthBar.Thickness = 1; esp.healthBar.Color = Color3.new(0, 1, 0)
	return esp
end

RunService.RenderStepped:Connect(function()
	if not EspEnabled or not isAlive() then
		for _, e in pairs(espCache) do for _, d in pairs(e) do d.Visible = false end end
		return
	end
	
	local enemyFolder = getEnemyFolder()
	if not enemyFolder then return end

	local currentAlive = {}
	for _, enemy in ipairs(enemyFolder:GetChildren()) do
		local hum, root, head = enemy:FindFirstChildOfClass("Humanoid"), enemy:FindFirstChild("HumanoidRootPart"), enemy:FindFirstChild("Head")

		if hum and hum.Health > 0 and root and head then
			currentAlive[enemy] = true
			if not espCache[enemy] then espCache[enemy] = createESP() end
			
			local esp = espCache[enemy]
			local rootPos, onScreen = camera:WorldToViewportPoint(root.Position)
			local headPos = camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
			local legPos = camera:WorldToViewportPoint(root.Position - Vector3.new(0, 3, 0))

			if onScreen then
				local boxH, boxW = math.abs(headPos.Y - legPos.Y), math.abs(headPos.Y - legPos.Y) / 2
				local dist = math.floor((camera.CFrame.Position - root.Position).Magnitude)

				if EspBox then
					esp.boxOutline.Size = Vector2.new(boxW, boxH); esp.boxOutline.Position = Vector2.new(rootPos.X - boxW / 2, headPos.Y); esp.boxOutline.Visible = true
					esp.box.Size = Vector2.new(boxW, boxH); esp.box.Position = Vector2.new(rootPos.X - boxW / 2, headPos.Y); esp.box.Visible = true
				else esp.boxOutline.Visible, esp.box.Visible = false, false end
				
				if EspHealth then
					local hpPct, barX = hum.Health / hum.MaxHealth, rootPos.X - boxW / 2 - 6
					esp.healthOutline.From = Vector2.new(barX, headPos.Y - 1); esp.healthOutline.To = Vector2.new(barX, headPos.Y + boxH + 1); esp.healthOutline.Visible = true
					esp.healthBar.From = Vector2.new(barX, headPos.Y + boxH); esp.healthBar.To = Vector2.new(barX, headPos.Y + boxH - (boxH * hpPct)); esp.healthBar.Color = Color3.new(1 - hpPct, hpPct, 0); esp.healthBar.Visible = true
				else esp.healthOutline.Visible, esp.healthBar.Visible = false, false end
				
				if EspName then esp.name.Text = enemy.Name; esp.name.Position = Vector2.new(rootPos.X, headPos.Y - 20); esp.name.Visible = true 
				else esp.name.Visible = false end

				if EspDistance then esp.distance.Text = "[" .. dist .. "m]"; esp.distance.Position = Vector2.new(rootPos.X, headPos.Y + boxH + 2); esp.distance.Visible = true
				else esp.distance.Visible = false end
			else for _, d in pairs(esp) do d.Visible = false end end
		end
	end
	for cEnemy, e in pairs(espCache) do
		if not currentAlive[cEnemy] then for _, d in pairs(e) do d:Remove() end; espCache[cEnemy] = nil end
	end
end)

Tab_Visuals:AddSection("Player ESP")
Tab_Visuals:AddToggle({Name = "Enable Player ESP", Default = false, Callback = function(Value) EspEnabled = Value end})

Tab_Visuals:AddSection("ESP Elements")
Tab_Visuals:AddToggle({Name = "Show Box", Default = true, Callback = function(Value) EspBox = Value end})
Tab_Visuals:AddToggle({Name = "Show Health", Default = true, Callback = function(Value) EspHealth = Value end})
Tab_Visuals:AddToggle({Name = "Show Name", Default = true, Callback = function(Value) EspName = Value end})
Tab_Visuals:AddToggle({Name = "Show Distance", Default = true, Callback = function(Value) EspDistance = Value end})

local AntiFlashEnabled, AntiSmokeEnabled = false, false
Tab_Visuals:AddSection("World & Effects")
Tab_Visuals:AddToggle({Name = "Anti-Flashbang", Default = false, Callback = function(Value) AntiFlashEnabled = Value end})
Tab_Visuals:AddToggle({Name = "Anti-Smoke", Default = false, Callback = function(Value) AntiSmokeEnabled = Value end})

task.spawn(function()
	while task.wait(0.2) do
		if AntiFlashEnabled then
			local gui, effect = player.PlayerGui:FindFirstChild("FlashbangEffect"), game:GetService("Lighting"):FindFirstChild("FlashbangColorCorrection")
			if gui then gui:Destroy() end; if effect then effect:Destroy() end
		end
	end
end)

task.spawn(function()
	while task.wait(0.5) do
		if AntiSmokeEnabled then
			local debris = Workspace:FindFirstChild("Debris")
			if debris then
				for _, folder in ipairs(debris:GetChildren()) do
					if string.match(folder.Name, "Voxel") then folder:ClearAllChildren(); folder:Destroy() end
				end
			end
		end
	end
end)

--// ==========================================
--// SETTINGS TAB LOGIC
--// ==========================================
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
