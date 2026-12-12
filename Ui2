local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

-- Clean up previous UI instance if re-executed
local TargetGui = (gethui and gethui()) or CoreGui
if TargetGui:FindFirstChild("DriftUI") then
	TargetGui.DriftUI:Destroy()
end

-- Theme Palette matching the image
local Theme = {
	MainBg = Color3.fromRGB(11, 12, 16),
	SidebarBg = Color3.fromRGB(14, 15, 20),
	ElementBg = Color3.fromRGB(18, 20, 27),
	ElementHover = Color3.fromRGB(24, 27, 36),
	Border = Color3.fromRGB(28, 31, 41),
	Accent = Color3.fromRGB(64, 118, 245),
	TextPrimary = Color3.fromRGB(240, 242, 248),
	TextSecondary = Color3.fromRGB(145, 150, 165),
	TextMuted = Color3.fromRGB(95, 100, 115),
}

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DriftUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = TargetGui

-- Main Window
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 680, 0, 440)
MainFrame.Position = UDim2.new(0.5, -340, 0.5, -220)
MainFrame.BackgroundColor3 = Theme.MainBg
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 8)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Theme.Border
MainStroke.Thickness = 1
MainStroke.Parent = MainFrame

-- Mobile / PC Floating Toggle Button
local OpenBtn = Instance.new("TextButton")
OpenBtn.Name = "ToggleBtn"
OpenBtn.Size = UDim2.new(0, 44, 0, 44)
OpenBtn.Position = UDim2.new(0, 18, 0.5, -22)
OpenBtn.BackgroundColor3 = Theme.SidebarBg
OpenBtn.Text = "D"
OpenBtn.Font = Enum.Font.GothamBlack
OpenBtn.TextSize = 20
OpenBtn.TextColor3 = Theme.TextPrimary
OpenBtn.Parent = ScreenGui

local OpenCorner = Instance.new("UICorner")
OpenCorner.CornerRadius = UDim.new(0, 10)
OpenCorner.Parent = OpenBtn

local OpenStroke = Instance.new("UIStroke")
OpenStroke.Color = Theme.Accent
OpenStroke.Thickness = 1.5
OpenStroke.Parent = OpenBtn

OpenBtn.MouseButton1Click:Connect(function()
	MainFrame.Visible = not MainFrame.Visible
end)

UserInputService.InputBegan:Connect(function(input, gpe)
	if not gpe and input.KeyCode == Enum.KeyCode.RightShift then
		MainFrame.Visible = not MainFrame.Visible
	end
end)

-- Drag Functionality (PC & Mobile)
local function MakeDraggable(dragHandle, targetFrame)
	local dragging, dragInput, dragStart, startPos
	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = targetFrame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)
	dragHandle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			targetFrame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
end

MakeDraggable(MainFrame, MainFrame)
MakeDraggable(OpenBtn, OpenBtn)

-- Left Sidebar
local Sidebar = Instance.new("Frame")
Sidebar.Name = "Sidebar"
Sidebar.Size = UDim2.new(0, 165, 1, 0)
Sidebar.BackgroundColor3 = Theme.SidebarBg
Sidebar.BorderSizePixel = 0
Sidebar.Parent = MainFrame

local SidebarDivider = Instance.new("Frame")
SidebarDivider.Size = UDim2.new(0, 1, 1, 0)
SidebarDivider.Position = UDim2.new(1, -1, 0, 0)
SidebarDivider.BackgroundColor3 = Theme.Border
SidebarDivider.BorderSizePixel = 0
SidebarDivider.Parent = Sidebar

-- Brand Title ("DRIFT")
local BrandTitle = Instance.new("TextLabel")
BrandTitle.Size = UDim2.new(1, 0, 0, 62)
BrandTitle.BackgroundTransparency = 1
BrandTitle.Text = "DRIFT"
BrandTitle.Font = Enum.Font.GothamBlack
BrandTitle.TextSize = 23
BrandTitle.TextColor3 = Theme.TextPrimary
BrandTitle.Parent = Sidebar

local TabList = Instance.new("ScrollingFrame")
TabList.Size = UDim2.new(1, 0, 1, -66)
TabList.Position = UDim2.new(0, 0, 0, 62)
TabList.BackgroundTransparency = 1
TabList.BorderSizePixel = 0
TabList.ScrollBarThickness = 0
TabList.CanvasSize = UDim2.new(0, 0, 0, 0)
TabList.AutomaticCanvasSize = Enum.AutomaticSize.Y
TabList.Parent = Sidebar

local TabListLayout = Instance.new("UIListLayout")
TabListLayout.SortOrder = Enum.SortOrder.LayoutOrder
TabListLayout.Padding = UDim.new(0, 4)
TabListLayout.Parent = TabList

local TabListPad = Instance.new("UIPadding")
TabListPad.PaddingLeft = UDim.new(0, 14)
TabListPad.PaddingRight = UDim.new(0, 14)
TabListPad.Parent = TabList

-- Right Content Container
local RightContainer = Instance.new("Frame")
RightContainer.Name = "RightContainer"
RightContainer.Size = UDim2.new(1, -165, 1, 0)
RightContainer.Position = UDim2.new(0, 165, 0, 0)
RightContainer.BackgroundTransparency = 1
RightContainer.Parent = MainFrame

-- Top Header Bar ("General")
local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 42)
TopBar.BackgroundTransparency = 1
TopBar.Parent = RightContainer

local SubTabLabel = Instance.new("TextLabel")
SubTabLabel.Size = UDim2.new(0, 120, 1, 0)
SubTabLabel.Position = UDim2.new(0, 18, 0, 0)
SubTabLabel.BackgroundTransparency = 1
SubTabLabel.Text = "General"
SubTabLabel.Font = Enum.Font.GothamMedium
SubTabLabel.TextSize = 12
SubTabLabel.TextColor3 = Theme.TextSecondary
SubTabLabel.TextXAlignment = Enum.TextXAlignment.Left
SubTabLabel.Parent = TopBar

local TopDivider = Instance.new("Frame")
TopDivider.Size = UDim2.new(1, 0, 0, 1)
TopDivider.Position = UDim2.new(0, 0, 1, -1)
TopDivider.BackgroundColor3 = Theme.Border
TopDivider.BorderSizePixel = 0
TopDivider.Parent = TopBar

-- Pages Container
local PagesHolder = Instance.new("Frame")
PagesHolder.Size = UDim2.new(1, 0, 1, -42)
PagesHolder.Position = UDim2.new(0, 0, 0, 42)
PagesHolder.BackgroundTransparency = 1
PagesHolder.Parent = RightContainer

-- UI Builder Helpers
local Tabs = {}
local ActiveTab = nil

local function AddCategory(name)
	local Cat = Instance.new("TextLabel")
	Cat.Size = UDim2.new(1, 0, 0, 22)
	Cat.BackgroundTransparency = 1
	Cat.Text = name
	Cat.Font = Enum.Font.GothamMedium
	Cat.TextSize = 11
	Cat.TextColor3 = Theme.TextMuted
	Cat.TextXAlignment = Enum.TextXAlignment.Left
	Cat.Parent = TabList
end

local function CreatePageColumns(page)
	local LeftCol = Instance.new("ScrollingFrame")
	LeftCol.Size = UDim2.new(0.46, -12, 1, -16)
	LeftCol.Position = UDim2.new(0, 14, 0, 10)
	LeftCol.BackgroundTransparency = 1
	LeftCol.BorderSizePixel = 0
	LeftCol.ScrollBarThickness = 2
	LeftCol.ScrollBarImageColor3 = Theme.Border
	LeftCol.AutomaticCanvasSize = Enum.AutomaticSize.Y
	LeftCol.CanvasSize = UDim2.new(0, 0, 0, 0)
	LeftCol.Parent = page

	local LeftLayout = Instance.new("UIListLayout")
	LeftLayout.SortOrder = Enum.SortOrder.LayoutOrder
	LeftLayout.Padding = UDim.new(0, 6)
	LeftLayout.Parent = LeftCol

	local RightCol = Instance.new("ScrollingFrame")
	RightCol.Size = UDim2.new(0.54, -14, 1, -16)
	RightCol.Position = UDim2.new(0.46, 6, 0, 10)
	RightCol.BackgroundTransparency = 1
	RightCol.BorderSizePixel = 0
	RightCol.ScrollBarThickness = 2
	RightCol.ScrollBarImageColor3 = Theme.Border
	RightCol.AutomaticCanvasSize = Enum.AutomaticSize.Y
	RightCol.CanvasSize = UDim2.new(0, 0, 0, 0)
	RightCol.Parent = page

	local RightLayout = Instance.new("UIListLayout")
	RightLayout.SortOrder = Enum.SortOrder.LayoutOrder
	RightLayout.Padding = UDim.new(0, 6)
	RightLayout.Parent = RightCol

	return LeftCol, RightCol
end

local function AddTab(name, iconChar, subHeaderText)
	local Btn = Instance.new("TextButton")
	Btn.Size = UDim2.new(1, 0, 0, 30)
	Btn.BackgroundTransparency = 1
	Btn.Text = ""
	Btn.AutoButtonColor = false
	Btn.Parent = TabList

	local Icon = Instance.new("TextLabel")
	Icon.Size = UDim2.new(0, 20, 1, 0)
	Icon.BackgroundTransparency = 1
	Icon.Text = iconChar
	Icon.Font = Enum.Font.GothamBold
	Icon.TextSize = 13
	Icon.TextColor3 = Theme.Accent
	Icon.TextXAlignment = Enum.TextXAlignment.Left
	Icon.Parent = Btn

	local Label = Instance.new("TextLabel")
	Label.Size = UDim2.new(1, -24, 1, 0)
	Label.Position = UDim2.new(0, 22, 0, 0)
	Label.BackgroundTransparency = 1
	Label.Text = name
	Label.Font = Enum.Font.GothamMedium
	Label.TextSize = 12
	Label.TextColor3 = Theme.TextSecondary
	Label.TextXAlignment = Enum.TextXAlignment.Left
	Label.Parent = Btn

	local Page = Instance.new("Frame")
	Page.Name = name .. "Page"
	Page.Size = UDim2.new(1, 0, 1, 0)
	Page.BackgroundTransparency = 1
	Page.Visible = false
	Page.Parent = PagesHolder

	local TabData = {
		Button = Btn,
		Label = Label,
		Icon = Icon,
		Page = Page,
		SubHeader = subHeaderText or "General",
	}

	Btn.MouseButton1Click:Connect(function()
		for _, t in ipairs(Tabs) do
			t.Page.Visible = false
			TweenService:Create(t.Label, TweenInfo.new(0.15), { TextColor3 = Theme.TextSecondary }):Play()
		end
		Page.Visible = true
		SubTabLabel.Text = TabData.SubHeader
		TweenService:Create(Label, TweenInfo.new(0.15), { TextColor3 = Theme.TextPrimary }):Play()
		ActiveTab = TabData
	end)

	table.insert(Tabs, TabData)
	return Page
end

-- Element Components
local function AddSectionHeader(parent, text)
	local Header = Instance.new("TextLabel")
	Header.Size = UDim2.new(1, 0, 0, 22)
	Header.BackgroundTransparency = 1
	Header.Text = text
	Header.Font = Enum.Font.GothamSemibold
	Header.TextSize = 12
	Header.TextColor3 = Theme.TextPrimary
	Header.TextXAlignment = Enum.TextXAlignment.Left
	Header.Parent = parent
end

local function AddDivider(parent)
	local Line = Instance.new("Frame")
	Line.Size = UDim2.new(1, -12, 0, 1)
	Line.BackgroundColor3 = Theme.Border
	Line.BorderSizePixel = 0
	Line.Parent = parent
end

-- Clean Toggle Row with Animated On/Off Pill Switch
local function AddToggle(parent, text, default, callback)
	local State = default or false

	local Row = Instance.new("TextButton")
	Row.Size = UDim2.new(1, -6, 0, 28)
	Row.BackgroundTransparency = 1
	Row.Text = ""
	Row.AutoButtonColor = false
	Row.Parent = parent

	local Title = Instance.new("TextLabel")
	Title.Size = UDim2.new(1, -46, 1, 0)
	Title.Position = UDim2.new(0, 10, 0, 0)
	Title.BackgroundTransparency = 1
	Title.Text = text
	Title.Font = Enum.Font.GothamMedium
	Title.TextSize = 12
	Title.TextColor3 = State and Theme.TextPrimary or Theme.TextSecondary
	Title.TextXAlignment = Enum.TextXAlignment.Left
	Title.Parent = Row

	local SwitchBg = Instance.new("Frame")
	SwitchBg.Size = UDim2.new(0, 32, 0, 16)
	SwitchBg.Position = UDim2.new(1, -36, 0.5, -8)
	SwitchBg.BackgroundColor3 = State and Theme.Accent or Theme.ElementBg
	SwitchBg.BorderSizePixel = 0
	SwitchBg.Parent = Row

	local SwitchCorner = Instance.new("UICorner")
	SwitchCorner.CornerRadius = UDim.new(1, 0)
	SwitchCorner.Parent = SwitchBg

	local SwitchStroke = Instance.new("UIStroke")
	SwitchStroke.Color = State and Theme.Accent or Theme.Border
	SwitchStroke.Thickness = 1
	SwitchStroke.Parent = SwitchBg

	local Knob = Instance.new("Frame")
	Knob.Size = UDim2.new(0, 12, 0, 12)
	Knob.Position = State and UDim2.new(1, -14, 0.5, -6) or UDim2.new(0, 2, 0.5, -6)
	Knob.BackgroundColor3 = Theme.TextPrimary
	Knob.BorderSizePixel = 0
	Knob.Parent = SwitchBg

	local KnobCorner = Instance.new("UICorner")
	KnobCorner.CornerRadius = UDim.new(1, 0)
	KnobCorner.Parent = Knob

	local function SetState(val)
		State = val
		TweenService:Create(SwitchBg, TweenInfo.new(0.18, Enum.EasingStyle.Quad), {
			BackgroundColor3 = State and Theme.Accent or Theme.ElementBg
		}):Play()
		TweenService:Create(SwitchStroke, TweenInfo.new(0.18, Enum.EasingStyle.Quad), {
			Color = State and Theme.Accent or Theme.Border
		}):Play()
		TweenService:Create(Knob, TweenInfo.new(0.18, Enum.EasingStyle.Quad), {
			Position = State and UDim2.new(1, -14, 0.5, -6) or UDim2.new(0, 2, 0.5, -6)
		}):Play()
		TweenService:Create(Title, TweenInfo.new(0.15), {
			TextColor3 = State and Theme.TextPrimary or Theme.TextSecondary
		}):Play()
		if callback then
			callback(State)
		end
	end

	Row.MouseButton1Click:Connect(function()
		SetState(not State)
	end)

	return { Set = SetState, Get = function() return State end }
end

-- Keybind Row ("Bind: [Right Mouse]")
local function AddKeybind(parent, labelText, defaultKeyName, callback)
	local Row = Instance.new("Frame")
	Row.Size = UDim2.new(1, -6, 0, 28)
	Row.BackgroundTransparency = 1
	Row.Parent = parent

	local Label = Instance.new("TextLabel")
	Label.Size = UDim2.new(0, 42, 1, 0)
	Label.BackgroundTransparency = 1
	Label.Text = labelText
	Label.Font = Enum.Font.GothamMedium
	Label.TextSize = 12
	Label.TextColor3 = Theme.TextSecondary
	Label.TextXAlignment = Enum.TextXAlignment.Left
	Label.Parent = Row

	local BindBtn = Instance.new("TextButton")
	BindBtn.Size = UDim2.new(0, 96, 0, 24)
	BindBtn.Position = UDim2.new(0, 44, 0.5, -12)
	BindBtn.BackgroundColor3 = Theme.ElementBg
	BindBtn.Text = defaultKeyName
	BindBtn.Font = Enum.Font.GothamMedium
	BindBtn.TextSize = 11
	BindBtn.TextColor3 = Theme.TextPrimary
	BindBtn.AutoButtonColor = false
	BindBtn.Parent = Row

	local Corner = Instance.new("UICorner")
	Corner.CornerRadius = UDim.new(0, 5)
	Corner.Parent = BindBtn

	local Stroke = Instance.new("UIStroke")
	Stroke.Color = Theme.Border
	Stroke.Thickness = 1
	Stroke.Parent = BindBtn

	local Listening = false
	BindBtn.MouseButton1Click:Connect(function()
		Listening = true
		BindBtn.Text = "..."
	end)

	UserInputService.InputBegan:Connect(function(input)
		if not Listening then return end
		if input.UserInputType == Enum.UserInputType.Keyboard then
			Listening = false
			BindBtn.Text = input.KeyCode.Name
			if callback then callback(input.KeyCode) end
		elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
			Listening = false
			BindBtn.Text = "Right Mouse"
			if callback then callback(input.UserInputType) end
		elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
			Listening = false
			BindBtn.Text = "Left Mouse"
			if callback then callback(input.UserInputType) end
		end
	end)
end

-- Slider Row matching the exact layout in image: [Slider Box + Blue Pill Thumb + Center Value] [Label on Right]
local function AddSlider(parent, labelText, minVal, maxVal, defaultVal, decimals, callback)
	local Value = math.clamp(defaultVal, minVal, maxVal)

	local Row = Instance.new("Frame")
	Row.Size = UDim2.new(1, -6, 0, 28)
	Row.BackgroundTransparency = 1
	Row.Parent = parent

	local Track = Instance.new("TextButton")
	Track.Size = UDim2.new(0, 148, 0, 24)
	Track.Position = UDim2.new(0, 0, 0.5, -12)
	Track.BackgroundColor3 = Theme.ElementBg
	Track.Text = ""
	Track.AutoButtonColor = false
	Track.Parent = Row

	local TrackCorner = Instance.new("UICorner")
	TrackCorner.CornerRadius = UDim.new(0, 5)
	TrackCorner.Parent = Track

	local TrackStroke = Instance.new("UIStroke")
	TrackStroke.Color = Theme.Border
	TrackStroke.Thickness = 1
	TrackStroke.Parent = Track

	local Thumb = Instance.new("Frame")
	Thumb.Size = UDim2.new(0, 7, 0, 16)
	Thumb.BackgroundColor3 = Theme.Accent
	Thumb.BorderSizePixel = 0
	Thumb.ZIndex = 2
	Thumb.Parent = Track

	local ThumbCorner = Instance.new("UICorner")
	ThumbCorner.CornerRadius = UDim.new(0, 3)
	ThumbCorner.Parent = Thumb

	local ValueLabel = Instance.new("TextLabel")
	ValueLabel.Size = UDim2.new(1, 0, 1, 0)
	ValueLabel.BackgroundTransparency = 1
	ValueLabel.Font = Enum.Font.GothamMedium
	ValueLabel.TextSize = 11
	ValueLabel.TextColor3 = Theme.TextPrimary
	ValueLabel.ZIndex = 3
	ValueLabel.Parent = Track

	local RightLabel = Instance.new("TextLabel")
	RightLabel.Size = UDim2.new(1, -158, 1, 0)
	RightLabel.Position = UDim2.new(0, 158, 0, 0)
	RightLabel.BackgroundTransparency = 1
	RightLabel.Text = labelText
	RightLabel.Font = Enum.Font.GothamMedium
	RightLabel.TextSize = 12
	RightLabel.TextColor3 = Theme.TextSecondary
	RightLabel.TextXAlignment = Enum.TextXAlignment.Left
	RightLabel.TextTruncate = Enum.TextTruncate.AtEnd
	RightLabel.Parent = Row

	local function UpdateVisual(val)
		Value = math.clamp(val, minVal, maxVal)
		local alpha = (Value - minVal) / (maxVal - minVal)
		local maxOffset = 148 - 11
		Thumb.Position = UDim2.new(0, 2 + (alpha * maxOffset), 0.5, -8)
		if decimals and decimals > 0 then
			ValueLabel.Text = string.format("%." .. decimals .. "f", Value)
		else
			ValueLabel.Text = tostring(math.floor(Value + 0.5))
		end
		if callback then
			callback(Value)
		end
	end

	UpdateVisual(Value)

	local Sliding = false
	local function UpdateFromInput(input)
		local relX = math.clamp(input.Position.X - Track.AbsolutePosition.X, 0, Track.AbsoluteSize.X)
		local alpha = relX / Track.AbsoluteSize.X
		local raw = minVal + (maxVal - minVal) * alpha
		if not decimals or decimals == 0 then
			raw = math.floor(raw + 0.5)
		else
			local mult = 10 ^ decimals
			raw = math.floor(raw * mult + 0.5) / mult
		end
		UpdateVisual(raw)
	end

	Track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			Sliding = true
			UpdateFromInput(input)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if Sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			UpdateFromInput(input)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			Sliding = false
		end
	end)

	return { Set = UpdateVisual, Get = function() return Value end }
end

-- Dropdown Row matching image: [Selected Value   ▼] [Label on Right]
local function AddDropdown(parent, labelText, options, defaultOption, callback)
	local Selected = defaultOption or options[1]
	local Open = false

	local Wrapper = Instance.new("Frame")
	Wrapper.Size = UDim2.new(1, -6, 0, 28)
	Wrapper.BackgroundTransparency = 1
	Wrapper.ClipsDescendants = true
	Wrapper.Parent = parent

	local Box = Instance.new("TextButton")
	Box.Size = UDim2.new(0, 148, 0, 24)
	Box.Position = UDim2.new(0, 0, 0, 2)
	Box.BackgroundColor3 = Theme.ElementBg
	Box.Text = ""
	Box.AutoButtonColor = false
	Box.Parent = Wrapper

	local BoxCorner = Instance.new("UICorner")
	BoxCorner.CornerRadius = UDim.new(0, 5)
	BoxCorner.Parent = Box

	local BoxStroke = Instance.new("UIStroke")
	BoxStroke.Color = Theme.Border
	BoxStroke.Thickness = 1
	BoxStroke.Parent = Box

	local SelectedText = Instance.new("TextLabel")
	SelectedText.Size = UDim2.new(1, -24, 1, 0)
	SelectedText.Position = UDim2.new(0, 10, 0, 0)
	SelectedText.BackgroundTransparency = 1
	SelectedText.Text = Selected
	SelectedText.Font = Enum.Font.GothamMedium
	SelectedText.TextSize = 11
	SelectedText.TextColor3 = Theme.TextPrimary
	SelectedText.TextXAlignment = Enum.TextXAlignment.Left
	SelectedText.Parent = Box

	local Arrow = Instance.new("TextLabel")
	Arrow.Size = UDim2.new(0, 18, 1, 0)
	Arrow.Position = UDim2.new(1, -20, 0, 0)
	Arrow.BackgroundTransparency = 1
	Arrow.Text = "▼"
	Arrow.Font = Enum.Font.GothamBold
	Arrow.TextSize = 9
	Arrow.TextColor3 = Theme.TextPrimary
	Arrow.Parent = Box

	local RightLabel = Instance.new("TextLabel")
	RightLabel.Size = UDim2.new(1, -158, 0, 28)
	RightLabel.Position = UDim2.new(0, 158, 0, 0)
	RightLabel.BackgroundTransparency = 1
	RightLabel.Text = labelText
	RightLabel.Font = Enum.Font.GothamMedium
	RightLabel.TextSize = 12
	RightLabel.TextColor3 = Theme.TextSecondary
	RightLabel.TextXAlignment = Enum.TextXAlignment.Left
	RightLabel.Parent = Wrapper

	local ListFrame = Instance.new("Frame")
	ListFrame.Size = UDim2.new(0, 148, 0, #options * 24)
	ListFrame.Position = UDim2.new(0, 0, 0, 28)
	ListFrame.BackgroundColor3 = Theme.ElementBg
	ListFrame.BorderSizePixel = 0
	ListFrame.Parent = Wrapper

	local ListCorner = Instance.new("UICorner")
	ListCorner.CornerRadius = UDim.new(0, 5)
	ListCorner.Parent = ListFrame

	local ListLayout = Instance.new("UIListLayout")
	ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	ListLayout.Parent = ListFrame

	for _, opt in ipairs(options) do
		local OptBtn = Instance.new("TextButton")
		OptBtn.Size = UDim2.new(1, 0, 0, 24)
		OptBtn.BackgroundTransparency = 1
		OptBtn.Text = "   " .. opt
		OptBtn.Font = Enum.Font.GothamMedium
		OptBtn.TextSize = 11
		OptBtn.TextColor3 = Theme.TextSecondary
		OptBtn.TextXAlignment = Enum.TextXAlignment.Left
		OptBtn.Parent = ListFrame

		OptBtn.MouseButton1Click:Connect(function()
			Selected = opt
			SelectedText.Text = opt
			Open = false
			TweenService:Create(Wrapper, TweenInfo.new(0.16), { Size = UDim2.new(1, -6, 0, 28) }):Play()
			if callback then callback(opt) end
		end)
	end

	Box.MouseButton1Click:Connect(function()
		Open = not Open
		local targetH = Open and (30 + (#options * 24)) or 28
		TweenService:Create(Wrapper, TweenInfo.new(0.16), { Size = UDim2.new(1, -6, 0, targetH) }):Play()
	end)
end

-- Color Swatch Box matching the image's FOV Color Swatches
local function AddColorSwatches(parent, defaultColor, callback)
	local Container = Instance.new("Frame")
	Container.Size = UDim2.new(1, -6, 0, 54)
	Container.BackgroundTransparency = 1
	Container.Parent = parent

	local PresetColors = {
		Color3.fromRGB(16, 18, 24),
		Color3.fromRGB(255, 255, 255),
		Color3.fromRGB(64, 118, 245),
		Color3.fromRGB(235, 64, 82),
	}
	local Idx = 1

	local Box1 = Instance.new("TextButton")
	Box1.Size = UDim2.new(0, 22, 0, 22)
	Box1.Position = UDim2.new(0, 0, 0, 0)
	Box1.BackgroundColor3 = PresetColors[1]
	Box1.Text = ""
	Box1.Parent = Container
	Instance.new("UICorner", Box1).CornerRadius = UDim.new(0, 4)
	local S1 = Instance.new("UIStroke", Box1)
	S1.Color = Theme.Border

	local Box2 = Instance.new("TextButton")
	Box2.Size = UDim2.new(0, 22, 0, 22)
	Box2.Position = UDim2.new(0, 0, 0, 28)
	Box2.BackgroundColor3 = defaultColor or Color3.fromRGB(255, 255, 255)
	Box2.Text = "▦"
	Box2.TextSize = 16
	Box2.TextColor3 = Color3.fromRGB(150, 155, 165)
	Box2.Parent = Container
	Instance.new("UICorner", Box2).CornerRadius = UDim.new(0, 4)
	local S2 = Instance.new("UIStroke", Box2)
	S2.Color = Theme.Border

	Box2.MouseButton1Click:Connect(function()
		Idx = (Idx % #PresetColors) + 1
		local c = PresetColors[Idx]
		Box1.BackgroundColor3 = c
		Box2.BackgroundColor3 = c
		if callback then callback(c) end
	end)
end

-- ==========================================
-- BUILD EXACT SIDEBAR TABS FROM SCREENSHOT
-- ==========================================
AddCategory("Combat")
local AimbotPage = AddTab("Aimbot", "?", "General")
local TriggerPage = AddTab("Triggerbot", "◎", "General")
local SilentPage = AddTab("Silent Aim", "⊕", "General")

AddCategory("Visuals")
local EspPage = AddTab("ESP", "◉", "Visuals")

AddCategory("Other")
local MiscPage = AddTab("Misc", "⌂", "Miscellaneous")
local ConfigsPage = AddTab("Configs", "⚙", "Configurations")
local ExplorerPage = AddTab("Explorer", "❐", "Instance Explorer")

-- ==========================================
-- AIMBOT PAGE (EXACT LAYOUT FROM IMAGE)
-- ==========================================
local AimLeft, AimRight = CreatePageColumns(AimbotPage)

AddSectionHeader(AimLeft, "Aimbot Settings")
AddToggle(AimLeft, "Enable Aimbot", false)
AddToggle(AimLeft, "Team Check", false)
AddToggle(AimLeft, "Downed Check", false)
AddToggle(AimLeft, "Sticky Aim", false)
AddToggle(AimLeft, "Transparency Check", false)
AddDivider(AimLeft)
AddToggle(AimLeft, "Prediction", false)

AddSectionHeader(AimRight, "Advanced Settings")
AddKeybind(AimRight, "Bind:", "Right Mouse")
AddToggle(AimRight, "Show FOV Circle", false)
AddSlider(AimRight, "FOV Size", 10, 800, 360, 0)
AddColorSwatches(AimRight, Color3.fromRGB(255, 255, 255))
AddDropdown(AimRight, "Mode", { "Hold", "Toggle", "Always" }, "Hold")
AddDropdown(AimRight, "Method", { "Memory", "Mouse", "Camera" }, "Memory")
AddDropdown(AimRight, "Target Bone", { "Head", "UpperTorso", "HumanoidRootPart" }, "Head")
AddSlider(AimRight, "Smoothness", 0.00, 1.00, 0.00, 2)
AddSlider(AimRight, "Range (Studs)", 10, 1000, 100, 0)

-- ==========================================
-- REMAINING TABS MATCHING DRIFT STYLE
-- ==========================================
local TrigLeft, TrigRight = CreatePageColumns(TriggerPage)
AddSectionHeader(TrigLeft, "Triggerbot Settings")
AddToggle(TrigLeft, "Enable Triggerbot", false)
AddToggle(TrigLeft, "Team Check", true)
AddToggle(TrigLeft, "Head Only", false)
AddSectionHeader(TrigRight, "Timing")
AddKeybind(TrigRight, "Bind:", "Left Alt")
AddSlider(TrigRight, "Reaction Delay (ms)", 0, 500, 50, 0)

local SilentLeft, SilentRight = CreatePageColumns(SilentPage)
AddSectionHeader(SilentLeft, "Silent Aim Settings")
AddToggle(SilentLeft, "Enable Silent Aim", false)
AddToggle(SilentLeft, "Team Check", true)
AddToggle(SilentLeft, "Wall Check", false)
AddSectionHeader(SilentRight, "Targeting")
AddSlider(SilentRight, "Hit Chance", 0, 100, 100, 0)
AddSlider(SilentRight, "FOV Radius", 10, 600, 180, 0)
AddDropdown(SilentRight, "Hit Part", { "Head", "Torso", "Random" }, "Head")

local EspLeft, EspRight = CreatePageColumns(EspPage)
AddSectionHeader(EspLeft, "Player ESP")
AddToggle(EspLeft, "Enable ESP", false)
AddToggle(EspLeft, "Box ESP", false)
AddToggle(EspLeft, "Name ESP", false)
AddToggle(EspLeft, "Health Bar", false)
AddSectionHeader(EspRight, "ESP Settings")
AddToggle(EspRight, "Team Check", true)
AddSlider(EspRight, "Max Distance", 50, 2000, 500, 0)

local MiscLeft, MiscRight = CreatePageColumns(MiscPage)
AddSectionHeader(MiscLeft, "Movement")
AddToggle(MiscLeft, "WalkSpeed", false)
AddSlider(MiscLeft, "Speed", 16, 200, 16, 0)
AddToggle(MiscLeft, "Infinite Jump", false)
AddSectionHeader(MiscRight, "Utility")
AddToggle(MiscRight, "Fullbright", false)
AddToggle(MiscRight, "No Fog", false)

local CfgLeft, CfgRight = CreatePageColumns(ConfigsPage)
AddSectionHeader(CfgLeft, "Profiles")
AddDropdown(CfgLeft, "Select Config", { "Default", "Legit", "Rage" }, "Default")
AddSectionHeader(CfgRight, "UI Settings")
AddKeybind(CfgRight, "Menu Key:", "RightShift")

local ExpLeft, ExpRight = CreatePageColumns(ExplorerPage)
AddSectionHeader(ExpLeft, "Workspace")
AddToggle(ExpLeft, "Auto Refresh", true)
AddSectionHeader(ExpRight, "Properties")
AddToggle(ExpRight, "Show Hidden", false)

-- Select Aimbot tab by default
if Tabs[1] then
	Tabs[1].Page.Visible = true
	Tabs[1].Label.TextColor3 = Theme.TextPrimary
	SubTabLabel.Text = Tabs[1].SubHeader
end
