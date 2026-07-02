-- [[ OPPO ColorOS 16 — Ultra Vision Zoom Engine with Lens Modules ]]
-- [[ Разработано эксклюзивно для мобильных экзекьюторов уровня Delta ]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local camera = workspace.CurrentCamera

-- Настройки оптической оси
local BASE_FOV = 70
local ULTRA_ZOOM_FOV = 1.2 -- Предел для 120х зума
local MULTIPLIER = 120

-- Таблица фиксированных модулей зума
local LENS_MODULES = {2.5, 5, 10, 60}

-- [1] ИНЖЕКЦИЯ И БЕЗОПАСНОСТЬ ИНТЕРФЕЙСА
local targetCore = nil
pcall(function()
	if gethui then targetCore = gethui()
	elseif game:GetService("CoreGui") then targetCore = game:GetService("CoreGui") end
end)
targetCore = targetCore or Players.LocalPlayer:WaitForChild("PlayerGui")

-- Очистка старых сессий интерфейса (защита от забивания памяти при перезапусках)
for _, oldUi in pairs(targetCore:GetChildren()) do
	if oldUi.Name == "OppoColorOS16Gui" or oldUi.Name == "OppoColorOSGui" then
		oldUi:Destroy()
	end
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "OppoColorOS16Gui"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = targetCore

-- [2] ЭСТЕТИКА COLOROS 16 (Aquamorphic Fluid Capsule)
-- Основной модуль управления увеличен по высоте, чтобы вместить кнопки модулей
local FluidFrame = Instance.new("Frame")
FluidFrame.Size = UDim2.new(0, 260, 0, 95)
FluidFrame.Position = UDim2.new(0.5, -130, 0.83, 0) -- Эргономичное расположение внизу экрана под пальцем
FluidFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 12)
FluidFrame.BackgroundTransparency = 0.4 -- Глубокий эффект матового стекла
FluidFrame.BorderSizePixel = 0
FluidFrame.Parent = ScreenGui

local FrameCorner = Instance.new("UICorner")
FrameCorner.CornerRadius = UDim.new(0, 24)
FrameCorner.Parent = FluidFrame

-- Неоновая микро-обводка по контуру капсулы
local SubtlyStroke = Instance.new("UIStroke")
SubtlyStroke.Color = Color3.fromRGB(255, 255, 255)
SubtlyStroke.Transparency = 0.85
SubtlyStroke.Thickness = 1
SubtlyStroke.Parent = FluidFrame

-- Логотип Hasselblad & ColorOS
local MetaText = Instance.new("TextLabel")
MetaText.Size = UDim2.new(1, 0, 0, 12)
MetaText.Position = UDim2.new(0, 0, 0, 6)
MetaText.BackgroundTransparency = 1
MetaText.Text = "ColorOS 16 • HASSELBLAD ULTRA"
MetaText.Font = Enum.Font.GothamBold
MetaText.TextColor3 = Color3.fromRGB(140, 145, 150)
MetaText.TextSize = 8
MetaText.TextTransparency = 0.3
MetaText.Parent = FluidFrame

-- Цифровой индикатор кратности приближения
local Indicator = Instance.new("TextLabel")
Indicator.Size = UDim2.new(1, 0, 0, 18)
Indicator.Position = UDim2.new(0, 0, 0, 16)
Indicator.BackgroundTransparency = 1
Indicator.Text = "1.0 x"
Indicator.Font = Enum.Font.GothamMedium
Indicator.TextColor3 = Color3.fromRGB(250, 90, 0) -- Фирменный спектр OPPO Hasselblad (оранжевый)
Indicator.TextSize = 15
Indicator.Parent = FluidFrame

-- [3] СОЗДАНИЕ КНОПОК БЫСТРЫХ МОДУЛЕЙ ЗУМА (Lens Selection)
local LensContainer = Instance.new("Frame")
LensContainer.Size = UDim2.new(1, -40, 0, 24)
LensContainer.Position = UDim2.new(0, 20, 0, 36)
LensContainer.BackgroundTransparency = 1
LensContainer.Parent = FluidFrame

local UILIst = Instance.new("UIListLayout")
UILIst.FillDirection = Enum.FillDirection.Horizontal
UILIst.HorizontalAlignment = Enum.HorizontalAlignment.Center
UILIst.VerticalAlignment = Enum.VerticalAlignment.Center
UILIst.SortOrder = Enum.SortOrder.LayoutOrder
UILIst.Padding = UDim.new(0, 14) -- Расстояние между круглыми кнопками
UILIst.Parent = LensContainer

-- Сверхтонкий трек ползунка ручной настройки
local SliderTrack = Instance.new("Frame")
SliderTrack.Size = UDim2.new(0, 200, 0, 2)
SliderTrack.Position = UDim2.new(0.5, -100, 0, 76)
SliderTrack.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
SliderTrack.BackgroundTransparency = 0.8
SliderTrack.BorderSizePixel = 0
SliderTrack.Parent = FluidFrame

-- Направляющая линия заполнения
local SliderFill = Instance.new("Frame")
SliderFill.Size = UDim2.new(0, 0, 1, 0)
SliderFill.BackgroundColor3 = Color3.fromRGB(250, 90, 0)
SliderFill.BorderSizePixel = 0
SliderFill.Parent = SliderTrack

-- Микро-ползунок (Точка фокусировки)
local CenterDot = Instance.new("Frame")
CenterDot.Size = UDim2.new(0, 10, 0, 10)
CenterDot.Position = UDim2.new(0, -5, 0.5, -5)
CenterDot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
CenterDot.BorderSizePixel = 0
CenterDot.Parent = SliderTrack

local DotCorner = Instance.new("UICorner")
DotCorner.CornerRadius = UDim.new(1, 0)
DotCorner.Parent = CenterDot

local DotStroke = Instance.new("UIStroke")
DotStroke.Color = Color3.fromRGB(250, 90, 0)
DotStroke.Thickness = 1.5
DotStroke.Parent = CenterDot

-- Невидимая сенсорная область для удобства нажатия ползунка пальцем
local Hitbox = Instance.new("TextButton")
Hitbox.Size = UDim2.new(1, 20, 0, 26)
Hitbox.Position = UDim2.new(0, -10, 0.5, -13)
Hitbox.BackgroundTransparency = 1
Hitbox.Text = ""
Hitbox.Parent = SliderTrack

-- [4] ВЫСШАЯ МАТЕМАТИКА СГЛАЖИВАНИЯ, СТАБИЛИЗАЦИИ И СВЯЗИ ЭЛЕМЕНТОВ
local isDragging = false
local rawPercentage = 0
local smoothPercentage = 0

-- Математическая функция перевода значения зума в процент ползунка (по четвертой степени f(x)=x^4)
-- Это необходимо, чтобы при нажатии на кнопки ползунок перемещался в правильную позицию на шкале
local function getPercentageFromZoom(zoomValue)
	local t = (zoomValue - 1) / (MULTIPLIER - 1)
	return math.pow(t, 1/4)
end

-- Анимация точки-ползунка
local function updateNode(state)
	local targetSize = state and UDim2.new(0, 14, 0, 14) or UDim2.new(0, 10, 0, 10)
	local targetOffset = state and -7 or -5
	TweenService:Create(CenterDot, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = targetSize,
		Position = UDim2.new(rawPercentage, targetOffset, 0.5, targetOffset)
	}):Play()
end

-- Динамическое создание кнопок модулей на основе таблицы LENS_MODULES
for idx, zoomVal in ipairs(LENS_MODULES) do
	local LensBtn = Instance.new("TextButton")
	LensBtn.Size = UDim2.new(0, 34, 0, 20)
	LensBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
	LensBtn.BackgroundTransparency = 0.3
	LensBtn.BorderSizePixel = 0
	LensBtn.Text = tostring(zoomVal) .. "x"
	LensBtn.Font = Enum.Font.GothamBold
	LensBtn.TextSize = 9
	LensBtn.TextColor3 = Color3.fromRGB(220, 225, 230)
	LensBtn.LayoutOrder = idx
	LensBtn.Parent = LensContainer
	
	local BtnCorner = Instance.new("UICorner")
	BtnCorner.CornerRadius = UDim.new(0, 10)
	BtnCorner.Parent = LensBtn
	
	-- Логика клика/тапа по модулю объектива
	LensBtn.MouseButton1Click:Connect(function()
		-- Вычисляем целевой процент на основе выбранного зума
		rawPercentage = getPercentageFromZoom(zoomVal)
		
		-- Красивый визуальный отклик кнопки (микро-подсветка при активации)
		local oldColor = LensBtn.TextColor3
		TweenService:Create(LensBtn, TweenInfo.new(0.15, Enum.EasingStyle.Quad), {TextColor3 = Color3.fromRGB(250, 90, 0)}):Play()
		task.delay(0.3, function()
			TweenService:Create(LensBtn, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {TextColor3 = oldColor}):Play()
		end)
	end)
end

-- Регистрация ввода для ручного слайдера
Hitbox.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		isDragging = true
		updateNode(true)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		isDragging = false
		updateNode(false)
	end
end)

-- Основной цикл рендеринга и стабилизации картинки
RunService.RenderStepped:Connect(function(deltaTime)
	if not ScreenGui.Parent then return end

	-- Если идет ручное перетаскивание пальцем
	if isDragging then
		local inputLocation = UserInputService:GetMouseLocation().X
		local trackOrigin = SliderTrack.AbsolutePosition.X
		local trackWidth = SliderTrack.AbsoluteSize.X
		
		rawPercentage = math.clamp((inputLocation - trackOrigin) / trackWidth, 0, 1)
	end

	-- Эластичный амортизатор (Демпфирование на основе дельты времени кадра процессора)
	-- Сглаживает как микро-вибрации пальца, так и переход при нажатии на кнопки
	local lerpFactor = math.clamp(10 * deltaTime, 0.01, 0.15)
	smoothPercentage = smoothPercentage + (rawPercentage - smoothPercentage) * lerpFactor

	-- Обновление геометрии и положения UI элементов
	SliderFill.Size = UDim2.new(smoothPercentage, 0, 1, 0)
	if not isDragging then
		CenterDot.Position = UDim2.new(smoothPercentage, -5, 0.5, -5)
	else
		CenterDot.Position = UDim2.new(smoothPercentage, -7, 0.5, -7)
	end

	-- ПРОГРЕССИВНО-КВАДРАТИЧЕСКАЯ СИСТЕМА (Распределение сенсора по 4-й степени)
	-- Исключает резкие рывки скорости в пиковых зонах от 60х до 120х
	local dynamicCurve = math.pow(smoothPercentage, 4)
	local currentZoom = 1 + (dynamicCurve * (MULTIPLIER - 1))
	
	Indicator.Text = string.format("%.1f x", currentZoom)

	-- Управление оптической осью камеры Roblox
	if camera then
		-- Сброс типа камеры, если сторонние скрипты принудительно перевели её в Scriptable
		if camera.CameraType == Enum.CameraType.Scriptable then
			camera.CameraType = Enum.CameraType.Custom
		end
		
		local targetFov = BASE_FOV - (dynamicCurve * (BASE_FOV - ULTRA_ZOOM_FOV))
		
		-- Адаптивная стабилизация: чем сильнее зум, тем «тяжелее» и плавнее линза (cameraSmoothing уменьшается)
		local cameraSmoothing = 0.07 + (0.06 * (1 - dynamicCurve))
		camera.FieldOfView = camera.FieldOfView + (targetFov - camera.FieldOfView) * cameraSmoothing
	end
end)
