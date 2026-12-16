-- ollie tag lock (Delta Executor) - visual só na sua tela
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

local TAG_SCALE = 0.6 -- tamanho da tag em relação ao nome

-- limpa a execução anterior
local env = getgenv()
for _, c in ipairs(env.OllieConns or {}) do c:Disconnect() end
local conns = {}
env.OllieConns = conns
local token = {}
env.OllieTagLockToken = token
local old = CoreGui:FindFirstChild("OllieNameMenu")
if old then old:Destroy() end

local function connect(signal, fn)
    table.insert(conns, signal:Connect(fn))
end

local rgb = Color3.fromRGB
local currentColor = rgb(255, 255, 255)
local tagMode = "none"
local hooked = {}

local tags = {
    {"Sem Tag", "none", rgb(180, 180, 180), ""},
    {"[W]", "W1", rgb(170, 0, 255), ' <font color="#aa00ff" size="%d">[W]</font>'},
    {"[W] [W]", "W2", rgb(170, 0, 255), ' <font color="#aa00ff" size="%d">[W] [W]</font>'},
    {"[W]x3", "W3", rgb(170, 0, 255), ' <font color="#aa00ff" size="%d">[W] [W] [W]</font>'},
    {"[W]x4", "W4", rgb(170, 0, 255), ' <font color="#aa00ff" size="%d">[W] [W] [W] [W]</font>'},
    {"[PRO]", "PRO", rgb(255, 220, 0), ' <font color="#ffdc00" size="%d">[PRO]</font>'},
    {"[Owner]", "Owner", rgb(255, 50, 50), ' <font color="#ff3232" size="%d">[Owner]</font>'},
    {"[GOAT]", "GOAT", rgb(0, 255, 255), ' <font color="#00ffff" size="%d">[GOAT]</font>'},
}
local colors = {
    rgb(255, 255, 255), rgb(0, 255, 255), rgb(0, 200, 255), rgb(0, 140, 255), rgb(40, 60, 255),
    rgb(170, 0, 255), rgb(200, 150, 255), rgb(255, 0, 255), rgb(255, 80, 180),
    rgb(255, 40, 40), rgb(140, 0, 0), rgb(255, 140, 0), rgb(255, 190, 80), rgb(255, 230, 0),
    rgb(0, 255, 100), rgb(0, 150, 60), rgb(150, 150, 160), rgb(20, 20, 20),
}

local customName -- nil = usa o seu DisplayName

-- ===================== NAMETAG =====================
local function wantedText(size)
    local name = customName or LocalPlayer.DisplayName
    for _, t in ipairs(tags) do
        if t[2] == tagMode then return name .. t[4]:format(math.floor(size * TAG_SCALE)) end
    end
    return name
end

local function set(obj, prop, value)
    if obj[prop] ~= value then obj[prop] = value end
end

local function enforce(label)
    if label:GetAttribute("OllieHidden") then
        set(label, "Visible", false)
        return
    end
    -- guarda o tamanho normal do nome
    local size = label:GetAttribute("OllieSize")
    if not size then
        size = label.TextScaled and math.floor(label.TextBounds.Y) or label.TextSize
        if size <= 0 then size = 14 end
        label:SetAttribute("OllieSize", size)
    end
    set(label, "RichText", true)
    set(label, "TextScaled", false)
    set(label, "TextSize", size)
    set(label, "Visible", true)
    set(label, "TextTransparency", 0)
    set(label, "TextStrokeTransparency", 0.35)
    set(label, "TextColor3", currentColor)
    set(label, "Text", wantedText(size))
end

local function hook(label)
    if hooked[label] then return end
    hooked[label] = true
    for _, prop in ipairs({"Text", "TextColor3", "TextSize", "TextScaled", "Visible"}) do
        connect(label:GetPropertyChangedSignal(prop), function() enforce(label) end)
    end
end

local function applyName()
    local char = LocalPlayer.Character
    if not char then return end
    local list, keeper = {}, nil
    for _, v in ipairs(char:GetDescendants()) do
        if (v:IsA("TextLabel") or v:IsA("TextButton")) and v:FindFirstAncestorOfClass("BillboardGui") then
            if hooked[v] or v.Text:find(LocalPlayer.DisplayName, 1, true) or v.Text:find(LocalPlayer.Name, 1, true) then
                table.insert(list, v)
                if not keeper or v.AbsoluteSize.Y > keeper.AbsoluteSize.Y then keeper = v end
            end
        end
    end
    for _, label in ipairs(list) do
        label:SetAttribute("OllieHidden", label ~= keeper)
        hook(label)
        enforce(label)
    end
end

-- ===================== MENU =====================
local gui = Instance.new("ScreenGui")
gui.Name = "OllieNameMenu"
gui.ResetOnSpawn = false
gui.Parent = CoreGui

local function make(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end
local function round(o, r) make("UICorner", {CornerRadius = UDim.new(0, r or 8)}, o) return o end

local W, H = 290, 204
local main = round(make("Frame", {
    Size = UDim2.fromOffset(W, H), Position = UDim2.fromOffset(20, 60),
    BackgroundColor3 = rgb(14, 14, 18), BackgroundTransparency = 0.08,
    BorderSizePixel = 0, Active = true, ClipsDescendants = true,
}, gui), 12)
make("UIStroke", {Color = rgb(255, 255, 255), Transparency = 0.85}, main)

local bar = make("Frame", {Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, Active = true}, main)
make("TextLabel", {
    Size = UDim2.new(1, -70, 1, 0), Position = UDim2.fromOffset(12, 0), BackgroundTransparency = 1,
    Text = "Change Your Name Prime - by ohick", TextColor3 = rgb(255, 255, 255), Font = Enum.Font.GothamBold,
    TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
}, bar)

local function button(text, parent, pos, size, color, bg)
    return round(make("TextButton", {
        Text = text, Position = pos, Size = size, TextColor3 = color,
        BackgroundColor3 = bg or rgb(30, 30, 38), BorderSizePixel = 0,
        Font = Enum.Font.GothamMedium, TextSize = 12,
    }, parent))
end

local minBtn = button("-", bar, UDim2.new(1, -54, 0, 5), UDim2.fromOffset(22, 20), rgb(220, 220, 220))
local closeBtn = button("×", bar, UDim2.new(1, -28, 0, 5), UDim2.fromOffset(22, 20), rgb(255, 90, 90))
local body = make("Frame", {Size = UDim2.fromOffset(266, 160), Position = UDim2.fromOffset(12, 34), BackgroundTransparency = 1}, main)

local nameBox = round(make("TextBox", {
    Size = UDim2.fromOffset(266, 28), BackgroundColor3 = rgb(30, 30, 38), BorderSizePixel = 0,
    PlaceholderText = "Escreva o nome e aperte Enter", Text = "", ClearTextOnFocus = false,
    TextColor3 = rgb(255, 255, 255), Font = Enum.Font.GothamMedium, TextSize = 12,
}, body))
connect(nameBox.FocusLost, function()
    local text = nameBox.Text:sub(1, 30):gsub("[<>&]", "")
    customName = text ~= "" and text or nil
    applyName()
end)

for i, t in ipairs(tags) do
    local label = i == 1 and "Sem" or t[1]
    local b = button(label, body, UDim2.fromOffset((i - 1) % 4 * 68, 36 + math.floor((i - 1) / 4) * 34), UDim2.fromOffset(62, 28), t[3])
    connect(b.MouseButton1Click, function() tagMode = t[2] applyName() end)
end

for i, color in ipairs(colors) do
    local b = button("", body, UDim2.fromOffset((i - 1) % 9 * 30, 106 + math.floor((i - 1) / 9) * 30), UDim2.fromOffset(24, 24), color, color)
    b:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
    connect(b.MouseButton1Click, function() currentColor = color applyName() end)
end

-- arrastar pela barra (funciona no toque)
local dragging, startInput, startPos
connect(bar.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging, startInput, startPos = input, input.Position, main.Position
    end
end)
connect(UIS.InputChanged, function(input)
    if dragging and (input == dragging or input.UserInputType == Enum.UserInputType.MouseMovement) then
        local d = input.Position - startInput
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)
connect(UIS.InputEnded, function(input)
    if input == dragging or input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = nil end
end)

connect(minBtn.MouseButton1Click, function()
    body.Visible = not body.Visible
    main.Size = UDim2.fromOffset(W, body.Visible and H or 30)
    minBtn.Text = body.Visible and "-" or "+"
end)
connect(closeBtn.MouseButton1Click, function()
    env.OllieTagLockToken = nil
    for _, c in ipairs(conns) do c:Disconnect() end
    gui:Destroy()
end)

task.spawn(function()
    while env.OllieTagLockToken == token do
        applyName()
        task.wait(0.5)
    end
end)
