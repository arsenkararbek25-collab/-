-- saturation + key overlay + autobhop + autostrafe | xeno
local Players = game:GetService("Players")
local UIS     = game:GetService("UserInputService")

local genv = (getgenv and getgenv()) or _G
if genv.__satkb then pcall(genv.__satkb) end

local CFG = {
    satMin     = -1,
    satMax     = 3,
    satDefault = 0,
    menuKey    = Enum.KeyCode.RightShift,
    idle       = Color3.fromRGB(255, 255, 255), -- контур + текст
    fill       = Color3.fromRGB(255, 255, 255), -- заливка нажатой
    fillAlpha  = 0.35,
    textDown   = Color3.fromRGB(0, 0, 0),
    -- геометрия (px)
    keyH = 30, keyW = 42, firstW = 46, gap = 3, rowGap = 2,
    skew = 9,  line = 2,
}

local conns = {}
local function bind(sig, fn) local c = sig:Connect(fn); conns[#conns + 1] = c; return c end

local function getParent()
    local ok, h = pcall(function() return gethui and gethui() end)
    if ok and h then return h end
    local ok2 = pcall(function() return game:GetService("CoreGui").Name end)
    if ok2 then return game:GetService("CoreGui") end
    return Players.LocalPlayer:WaitForChild("PlayerGui")
end

-- ================= saturation =================
local DEBUG = true -- warn() в консоль когда эффект убили/сбросили

local function rname()
    local t = {}
    for i = 1, math.random(8, 14) do t[i] = string.char(math.random(97, 122)) end
    return table.concat(t)
end

local satValue = CFG.satDefault
local alive = true
local eff
local sigConns = {}

local function dropSignals()
    for _, c in ipairs(sigConns) do pcall(function() c:Disconnect() end) end
    sigConns = {}
end

local make
local function respawn(why)
    if not alive then return end
    if DEBUG then warn("[sat] " .. why) end
    task.delay(0.25, function()
        if alive and (not eff or eff.Parent ~= workspace.CurrentCamera) then make() end
    end)
end

make = function()
    local cam = workspace.CurrentCamera
    if not cam then return end
    if eff then
        local old = eff; eff = nil
        dropSignals()
        pcall(function() old:Destroy() end)
    end
    eff = Instance.new("ColorCorrectionEffect")
    eff.Name = rname()
    eff.Saturation = satValue
    eff.Parent = cam

    sigConns[#sigConns + 1] = eff.AncestryChanged:Connect(function(_, p)
        if p ~= workspace.CurrentCamera then respawn("removed / reparented") end
    end)
    sigConns[#sigConns + 1] = eff:GetPropertyChangedSignal("Saturation"):Connect(function()
        if eff and eff.Saturation ~= satValue then
            if DEBUG then warn("[sat] value reset by game") end
            eff.Saturation = satValue
        end
    end)
    sigConns[#sigConns + 1] = eff:GetPropertyChangedSignal("Enabled"):Connect(function()
        if eff and not eff.Enabled then
            if DEBUG then warn("[sat] disabled by game") end
            eff.Enabled = true
        end
    end)
end

make()
bind(workspace:GetPropertyChangedSignal("CurrentCamera"), function()
    if DEBUG then warn("[sat] camera changed") end
    make()
end)

-- ================= gui =================
local gui = Instance.new("ScreenGui")
gui.Name = rname()
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = getParent()

local function drag(frame, canDrag)
    local dragging, start, origin
    bind(frame.InputBegan, function(i)
        if canDrag and not canDrag() then return end
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, start, origin = true, i.Position, frame.Position
        end
    end)
    bind(UIS.InputChanged, function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - start
            frame.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
        end
    end)
    bind(UIS.InputEnded, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

-- ---------- menu (slider) ----------
local menu = Instance.new("Frame")
menu.Size = UDim2.fromOffset(230, 74)
menu.Position = UDim2.fromOffset(20, 60)
menu.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
menu.BackgroundTransparency = 0.15
menu.BorderSizePixel = 0
menu.Active = true
menu.Parent = gui
Instance.new("UICorner", menu).CornerRadius = UDim.new(0, 8)

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(12, 8)
title.Size = UDim2.new(1, -24, 0, 20)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Parent = menu

local hit = Instance.new("Frame")
hit.BackgroundTransparency = 1
hit.Position = UDim2.fromOffset(12, 38)
hit.Size = UDim2.new(1, -24, 0, 24)
hit.Parent = menu

local track = Instance.new("Frame")
track.AnchorPoint = Vector2.new(0, 0.5)
track.Position = UDim2.fromScale(0, 0.5)
track.Size = UDim2.new(1, 0, 0, 6)
track.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
track.BorderSizePixel = 0
track.Parent = hit
Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

local fill = Instance.new("Frame")
fill.Size = UDim2.fromScale(0, 1)
fill.BackgroundColor3 = Color3.fromRGB(255, 215, 0)
fill.BorderSizePixel = 0
fill.Parent = track
Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

local knob = Instance.new("Frame")
knob.AnchorPoint = Vector2.new(0.5, 0.5)
knob.Size = UDim2.fromOffset(14, 14)
knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
knob.BorderSizePixel = 0
knob.Parent = track
Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

local function setSat(v)
    v = math.clamp(math.floor(v * 100 + 0.5) / 100, CFG.satMin, CFG.satMax)
    satValue = v
    if eff then eff.Saturation = v end
    local a = (v - CFG.satMin) / (CFG.satMax - CFG.satMin)
    fill.Size = UDim2.fromScale(a, 1)
    knob.Position = UDim2.fromScale(a, 0.5)
    title.Text = ("Saturation: %.2f  (max %d)"):format(v, CFG.satMax)
end
setSat(CFG.satDefault)

local sliding = false
local function fromX(x)
    local a = math.clamp((x - hit.AbsolutePosition.X) / hit.AbsoluteSize.X, 0, 1)
    setSat(CFG.satMin + a * (CFG.satMax - CFG.satMin))
end
bind(hit.InputBegan, function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        sliding = true; fromX(i.Position.X)
    end
end)
bind(UIS.InputChanged, function(i)
    if sliding and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        fromX(i.Position.X)
    end
end)
bind(UIS.InputEnded, function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        sliding = false
    end
end)
drag(menu, function() return not sliding end)

-- ---------- keyboard overlay (skewed, outline only) ----------
local K = Enum.KeyCode
local H, S, TH = CFG.keyH, CFG.skew, CFG.line
local LAYOUT = {
    { x = 0,  keys = { {"TAB",   {K.Tab},                         CFG.firstW}, {"Q", {K.Q}, CFG.keyW}, {"W", {K.W}, CFG.keyW}, {"E", {K.E}, CFG.keyW}, {"R", {K.R}, CFG.keyW} } },
    { x = 0,  keys = { {"SHIFT", {K.LeftShift, K.RightShift},     CFG.firstW}, {"A", {K.A}, CFG.keyW}, {"S", {K.S}, CFG.keyW}, {"D", {K.D}, CFG.keyW}, {"F", {K.F}, CFG.keyW} } },
    { x = 0,  keys = { {"CTRL",  {K.LeftControl, K.RightControl}, CFG.firstW}, {"Z", {K.Z}, CFG.keyW}, {"X", {K.X}, CFG.keyW}, {"C", {K.C}, CFG.keyW} } },
    { x = 46, keys = { {"",      {K.Space},                       134} } },
}

local overlay = Instance.new("Frame")
overlay.Size = UDim2.fromOffset(CFG.firstW + 4 * (CFG.keyW + CFG.gap) + S, 4 * (H + CFG.rowGap))
overlay.Position = UDim2.new(0, 5, 0.6, 0)
overlay.BackgroundTransparency = 1
overlay.Active = true
overlay.Parent = gui

local fontFace
pcall(function()
    fontFace = Font.new("rbxasset://fonts/families/Arimo.json", Enum.FontWeight.Bold, Enum.FontStyle.Italic)
end)

local function seg(parent, cx, cy, w, h, rot, color, z)
    local f = Instance.new("Frame")
    f.AnchorPoint = Vector2.new(0.5, 0.5)
    f.Position = UDim2.fromOffset(cx, cy)
    f.Size = UDim2.fromOffset(w, h)
    f.Rotation = rot
    f.BackgroundColor3 = color
    f.BorderSizePixel = 0
    f.ZIndex = z or 1
    f.Parent = parent
    return f
end

local function makeKey(parent, x, y, W, label)
    local holder = Instance.new("Frame")
    holder.BackgroundTransparency = 1
    holder.Position = UDim2.fromOffset(x, y)
    holder.Size = UDim2.fromOffset(W + S, H)
    holder.Parent = parent

    -- заливка (нажато): полоски по 2px со сдвигом по скосу
    local strips = {}
    for yy = 0, H - 2, 2 do
        local xo = S * (1 - (yy + 1) / H)
        local f = Instance.new("Frame")
        f.Position = UDim2.fromOffset(xo, yy)
        f.Size = UDim2.fromOffset(W, 2)
        f.BackgroundColor3 = CFG.fill
        f.BackgroundTransparency = CFG.fillAlpha
        f.BorderSizePixel = 0
        f.Visible = false
        f.ZIndex = 1
        f.Parent = holder
        strips[#strips + 1] = f
    end

    -- контур
    local sideLen = math.sqrt(H * H + S * S)
    local ang = math.deg(math.atan(S / H))
    seg(holder, S + W / 2, TH / 2,     W, TH, 0, CFG.idle, 3)           -- top
    seg(holder, W / 2,     H - TH / 2, W, TH, 0, CFG.idle, 3)           -- bottom
    seg(holder, S / 2,     H / 2,      TH, sideLen, ang, CFG.idle, 3)   -- left
    seg(holder, W + S / 2, H / 2,      TH, sideLen, ang, CFG.idle, 3)   -- right

    local t = Instance.new("TextLabel")
    t.BackgroundTransparency = 1
    t.Position = UDim2.fromOffset(S / 2, 0)
    t.Size = UDim2.fromOffset(W, H)
    if fontFace then t.FontFace = fontFace else t.Font = Enum.Font.SourceSansItalic end
    t.TextSize = (#label > 2) and 13 or 17
    t.Text = label
    t.TextColor3 = CFG.idle
    t.ZIndex = 4
    t.Parent = holder

    return { strips = strips, text = t }
end

local keyMap = {}
for r, row in ipairs(LAYOUT) do
    local x = row.x
    for _, k in ipairs(row.keys) do
        local obj = makeKey(overlay, x, (r - 1) * (H + CFG.rowGap), k[3], k[1])
        for _, kc in ipairs(k[2]) do keyMap[kc] = obj end
        x = x + k[3] + CFG.gap
    end
end

local function paint(o, down)
    for _, s in ipairs(o.strips) do s.Visible = down end
    o.text.TextColor3 = down and CFG.textDown or CFG.idle
end

bind(UIS.InputBegan, function(i, gpe)
    if i.UserInputType == Enum.UserInputType.Keyboard then
        local o = keyMap[i.KeyCode]
        if o then paint(o, true) end
        if not gpe and i.KeyCode == CFG.menuKey then menu.Visible = not menu.Visible end
    end
end)
bind(UIS.InputEnded, function(i)
    if i.UserInputType == Enum.UserInputType.Keyboard then
        local o = keyMap[i.KeyCode]
        if o then paint(o, false) end
    end
end)
bind(UIS.WindowFocusReleased, function()
    for _, o in pairs(keyMap) do paint(o, false) end
end)

-- ---------- autobhop ----------
local RunService = game:GetService("RunService")
local bhopOn = true

menu.Size = UDim2.fromOffset(230, 114)

local btn = Instance.new("TextButton")
btn.Position = UDim2.fromOffset(12, 76)
btn.Size = UDim2.new(1, -24, 0, 26)
btn.BorderSizePixel = 0
btn.AutoButtonColor = false
btn.Font = Enum.Font.GothamBold
btn.TextSize = 13
btn.TextColor3 = Color3.fromRGB(255, 255, 255)
btn.Parent = menu
Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

local function refreshBtn()
    btn.Text = "Autobhop: " .. (bhopOn and "ON" or "OFF")
    btn.BackgroundColor3 = bhopOn and Color3.fromRGB(40, 120, 60) or Color3.fromRGB(45, 45, 45)
end
refreshBtn()
bind(btn.MouseButton1Click, function() bhopOn = not bhopOn; refreshBtn() end)

bind(RunService.Heartbeat, function()
    if not bhopOn or not UIS:IsKeyDown(Enum.KeyCode.Space) or UIS:GetFocusedTextBox() then return end
    local char = Players.LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health > 0 and hum.FloorMaterial ~= Enum.Material.Air then
        hum.Jump = true
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

-- ---------- autostrafe ----------
local strafeOn = true
menu.Size = UDim2.fromOffset(230, 144)

local btn2 = Instance.new("TextButton")
btn2.Position = UDim2.fromOffset(12, 108)
btn2.Size = UDim2.new(1, -24, 0, 26)
btn2.BorderSizePixel = 0
btn2.AutoButtonColor = false
btn2.Font = Enum.Font.GothamBold
btn2.TextSize = 13
btn2.TextColor3 = Color3.fromRGB(255, 255, 255)
btn2.Parent = menu
Instance.new("UICorner", btn2).CornerRadius = UDim.new(0, 6)

local function refreshBtn2()
    btn2.Text = "Autostrafe: " .. (strafeOn and "ON" or "OFF")
    btn2.BackgroundColor3 = strafeOn and Color3.fromRGB(40, 120, 60) or Color3.fromRGB(45, 45, 45)
end
refreshBtn2()
bind(btn2.MouseButton1Click, function() strafeOn = not strafeOn; refreshBtn2() end)

local function flatLook()
    local cam = workspace.CurrentCamera
    if not cam then return nil end
    local l = cam.CFrame.LookVector
    return Vector3.new(l.X, 0, l.Z)
end

local lastLook = flatLook()
local stName = rname()
RunService:BindToRenderStep(stName, Enum.RenderPriority.Last.Value, function()
    local cur = flatLook()
    if not cur or cur.Magnitude < 1e-3 then return end
    cur = cur.Unit
    local prev = lastLook
    lastLook = cur
    if not strafeOn or not prev then return end
    if not UIS:IsKeyDown(Enum.KeyCode.Space) or UIS:GetFocusedTextBox() then return end

    local char = Players.LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 or hum.FloorMaterial ~= Enum.Material.Air then return end

    -- >0 = камера повернулась влево, <0 = вправо
    local delta = math.atan2(prev:Cross(cur).Y, prev:Dot(cur))
    if math.abs(delta) < 0.0008 then return end

    local fwd = UIS:IsKeyDown(Enum.KeyCode.S) and 1 or (UIS:IsKeyDown(Enum.KeyCode.W) and -1 or 0)
    hum:Move(Vector3.new(delta > 0 and -1 or 1, 0, fwd), true) -- relative to camera
end)
conns[#conns + 1] = { Disconnect = function() RunService:UnbindFromRenderStep(stName) end }

drag(overlay, function() return menu.Visible end)

genv.__satkb = function()
    alive = false
    dropSignals()
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    pcall(function() gui:Destroy() end)
    pcall(function() if eff then eff:Destroy() end end)
    genv.__satkb = nil
end
