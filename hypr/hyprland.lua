local snap = require("orion_snap")
local ok_scheme, scheme = pcall(require, "scheme.current")
if not ok_scheme or type(scheme) ~= "table" then
    scheme = {}
end
local active_border_col = scheme.primary and ("rgba(" .. scheme.primary .. "cc)") or "rgba(8aa2ffaa)"
local inactive_border_col = scheme.outlineVariant and ("rgba(" .. scheme.outlineVariant .. "55)") or "rgba(ffffff18)"

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("GTK_IM_MODULE", "simple")

hl.config({
    general = {
        gaps_in = 4,
        gaps_out = 8,
        border_size = 2,
        col = {
            active_border = active_border_col,
            inactive_border = inactive_border_col,
        },
        resize_on_border = true,
        layout = "dwindle",
    },
    decoration = {
        rounding = 14,
        rounding_power = 2,
        dim_special = 0.35,
        shadow = {
            enabled = true,
            range = 18,
            render_power = 3,
            color = "rgba(00000055)",
        },
        blur = {
            enabled = true,
            size = 8,
            passes = 3,
            vibrancy = 0.25,
            new_optimizations = true,
            popups = false,
            special = true,
        },
    },
    animations = { enabled = true },
    input = {
        kb_layout = "es",
        follow_mouse = 1,
        touchpad = { natural_scroll = true },
    },
    xwayland = { force_zero_scaling = true },
    dwindle = { preserve_split = true },
    misc = {
        disable_hyprland_logo = true,
        force_default_wallpaper = 0,
    },
})

hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })
hl.curve("easy", { type = "spring", mass = 1, stiffness = 238.1191, damping = 24.21279333 })
hl.animation({ leaf = "global", enabled = true, speed = 8, bezier = "quick" })
hl.animation({ leaf = "windows", enabled = true, speed = 4.8, spring = "easy" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4.1, spring = "easy", style = "popin 87%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.6, bezier = "quick", style = "popin 87%" })
hl.animation({ leaf = "layers", enabled = true, speed = 3.6, bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 2.0, bezier = "quick", style = "fade" })

hl.window_rule({
    name = "terminal-glass",
    match = { class = "^(com\\.mitchellh\\.ghostty|kitty|Alacritty|foot|org\\.wezfurlong\\.wezterm)$" },
    opacity = "0.93 override 0.89 override 1.0 override",
})

hl.layer_rule({
    name = "caelestia-blur",
    match = { namespace = "^caelestia-.*$" },
    blur = true,
    ignore_alpha = 0.15,
})

hl.layer_rule({
    name = "caelestia-area-picker-noblur",
    match = { namespace = "^caelestia-area-picker$" },
    blur = false,
})

hl.layer_rule({
    name = "caelestia-session-confirm-noblur",
    match = { namespace = "^caelestia-session-confirm$" },
    blur = false,
})

-- os.execute does not work inside the Hyprland Lua runtime (it returns "No child processes"),
-- so look the binary up in PATH with io.open instead.
local function in_path(name)
    for dir in (os.getenv("PATH") or ""):gmatch("[^:]+") do
        local f = io.open(dir .. "/" .. name, "r")
        if f then
            f:close()
            return true
        end
    end
    return false
end

local function pick_terminal()
    for _, term in ipairs({ "foot", "ghostty", "kitty", "alacritty", "wezterm", "konsole", "gnome-terminal", "xterm" }) do
        if in_path(term) then
            return term
        end
    end
    return "xterm"
end

local terminal = pick_terminal()

local mainMod = "SUPER"
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))
local function is_hidden_workspace(name)
    return name == "special:hidden" or name:sub(1, 15) == "special:hidden-"
end

hl.bind(mainMod .. " + Q", function()
    local mon = hl.get_active_monitor()
    local drawer = mon and mon.active_special_workspace
    local win = hl.get_active_window()
    if not win then
        return
    end
    if drawer and drawer.name ~= "" and (not win.workspace or win.workspace.name ~= drawer.name) then
        return
    end
    hl.dispatch(hl.dsp.window.close())
end)

hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen(1))

hl.bind(mainMod .. " + H", function()
    local win = hl.get_active_window()
    local mon = hl.get_active_monitor()
    local ws = mon and mon.active_workspace
    local drawer = mon and mon.active_special_workspace
    if not win or not ws or not ws.id then
        return
    end
    if win.workspace and is_hidden_workspace(win.workspace.name) then
        hl.dispatch(hl.dsp.window.move({ workspace = ws.id, follow = false }))
    elseif not (drawer and drawer.name ~= "") then
        hl.dispatch(hl.dsp.window.move({ workspace = "special:hidden-" .. tostring(ws.id), follow = false }))
    end
end)

hl.bind(mainMod .. " + SHIFT + H", function()
    local mon = hl.get_active_monitor()
    local ws = mon and mon.active_workspace
    if not ws or not ws.id then
        return
    end
    hl.dispatch(hl.dsp.workspace.toggle_special("hidden-" .. tostring(ws.id)))
end)

hl.on("workspace.active", function()
    local mon = hl.get_active_monitor()
    local ws = mon and mon.active_workspace
    local drawer = mon and mon.active_special_workspace
    if ws and ws.id and drawer and is_hidden_workspace(drawer.name) and
        drawer.name ~= "special:hidden-" .. tostring(ws.id) then
        hl.dispatch(hl.dsp.workspace.toggle_special(drawer.name:sub(9)))
    end
end)

hl.bind(mainMod .. " + Space", hl.dsp.exec_cmd("qs -c caelestia ipc call drawers toggle launcher"))
hl.bind(mainMod .. " + C", hl.dsp.exec_cmd("qs -c caelestia ipc call drawers toggle dashboard"))
hl.bind(mainMod .. " + U", hl.dsp.exec_cmd("qs -c caelestia ipc call drawers toggle utilities"))
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("qs -c caelestia ipc call drawers toggle sidebar"))
hl.bind(mainMod .. " + I", hl.dsp.exec_cmd("qs -c caelestia ipc call nexus open"))
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("qs -c caelestia ipc call lock lock"))
hl.bind(mainMod .. " + Escape", hl.dsp.exec_cmd("qs -c caelestia ipc call drawers toggle session"))
hl.bind("XF86PowerOff", hl.dsp.exec_cmd("qs -c caelestia ipc call drawers toggleDebounced session"), { locked = true })
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd("qs -c caelestia ipc call picker openFreeze"))
hl.bind("Print", hl.dsp.exec_cmd("qs -c caelestia ipc call picker openFreeze"))
hl.bind(mainMod .. " + SHIFT + V", hl.dsp.exec_cmd("qs -c caelestia ipc call clipboard toggle"))

snap.setup(mainMod, { gaps_in = 4, gaps_out = 8, bar_height = 0 })
hl.bind(mainMod .. " + SHIFT + Left", hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + Right", hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + Up", hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + Down", hl.dsp.window.move({ direction = "down" }))
hl.bind("ALT + Left", hl.dsp.focus({ direction = "left" }))
hl.bind("ALT + Right", hl.dsp.focus({ direction = "right" }))
hl.bind("ALT + Up", hl.dsp.focus({ direction = "up" }))
hl.bind("ALT + Down", hl.dsp.focus({ direction = "down" }))
hl.bind(mainMod .. " + CTRL + Left", hl.dsp.focus({ workspace = "r-1" }))
hl.bind(mainMod .. " + CTRL + Right", hl.dsp.focus({ workspace = "r+1" }))

for workspace = 1, 10 do
    local key = workspace % 10
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = workspace }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = workspace }))
end

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true, repeating = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("qs -c caelestia ipc call brightness set +5%"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("qs -c caelestia ipc call brightness set 5%-"), { locked = true, repeating = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("qs -c caelestia ipc call mpris next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("qs -c caelestia ipc call mpris playPause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("qs -c caelestia ipc call mpris playPause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("qs -c caelestia ipc call mpris previous"), { locked = true })

hl.on("hyprland.start", function()
    hl.exec_cmd("caelestia shell -d")
end)
