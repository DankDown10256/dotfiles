hl.config({
    general = {
        layout = "dwindle",
    },
    master = {
        new_status = "dwindle",
    },
})

local mainMod = "SUPER"


local terminal = "kitty"
local fileManager = "dolphin"
local menu = "qs ipc call launcher toggle"
local browser = "chromium"

hl.monitor({
    output = "eDP-1",
    -- mode = "1920x1080@60.00",
    position = "0x0",
    scale = 1,
    -- transform = 2,
})
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

hl.on("hyprland.start", function()
    hl.exec_cmd("pipewire")
    hl.exec_cmd("pipewire-pulse")
    hl.exec_cmd("wireplumber")
    hl.exec_cmd("quickshell")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("awww-daemon")
end)

local cream = "rgb(e8d5b5)"
local terracotta = "rgb(c98b6b)"
local espresso = "rgb(2a2320)"
local latte = "rgb(a89584)"
local warm_border = { colors = { cream, terracotta }, angle = 45 }

hl.config({
    group = {
        auto_group = true,
        insert_after_current = true,
        col = {
            border_active = warm_border,
            border_inactive = espresso,
            border_locked_active = terracotta,
            border_locked_inactive = espresso,
        },
        groupbar = {
            enabled = true,
            render_titles = true,
            height = 14,
            font_size = 9,
            -- Solid filled tabs instead of a thin line over a transparent bar
            gradients = true,
            gradient_rounding = 0,
            indicator_height = 0,
            -- gaps_in = 2,
            -- gaps_out = 2,
            col = {
                active = cream,
                inactive = espresso,
                locked_active = terracotta,
                locked_inactive = espresso,
            },
            text_color = espresso,
            text_color_inactive = latte,
            text_color_locked_active = espresso,
            text_color_locked_inactive = latte,
        },
    },
    general = {
        gaps_in = 0,
        gaps_out = 0,
        border_size = 2,
        col = {
            active_border = warm_border,
            inactive_border = espresso,
        },
    },
    decoration = {
        rounding = 0,
        -- active_opacity = 0.90,
        -- inactive_opacity = 0.85,
        dim_inactive = false,
        shadow = { enabled = false },
        blur = {
            enabled = false,
            size = 6,
            passes = 3,
            noise = 0.006,
            brightness = 2,
            contrast = 1,
            vibrancy = 0.25,
            vibrancy_darkness = 0.6,
            new_optimizations = true,
            popups = true,
            special = true,
        },
    },
    binds = {
        -- SUPER+left/right walks through tabs before leaving the group, like i3
        movefocus_cycles_groupfirst = true,
    },
    animations = { enabled = true },
    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo = true,
    },
    input = {
        kb_layout = "fr",
        follow_mouse = 1,
        sensitivity = 0,
        touchpad = { natural_scroll = true },
    },
    xwayland = { force_zero_scaling = true },
})

hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve("easeInOutCubic", { type = "bezier", points = { { 0.65, 0 }, { 0.35, 1 } } })
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })

hl.animation({ leaf = "windows", enabled = true, speed = 4, bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4, bezier = "easeOutQuint", style = "popin" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 4, bezier = "easeInOutCubic", style = "popin 80%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 4, bezier = "easeOutQuint" })
hl.animation({ leaf = "fade", enabled = false })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "easeOutQuint", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 5, bezier = "easeOutQuint", style = "slidevert" })
-- Tabbed mode, i3/sway style: SUPER+T puts every tiled window of the
-- workspace into one tab group, pressing it again splits them back.
local function toggle_tabbed()
    local active = hl.get_active_window()
    if not active or active.floating then return end

    -- Already tabbed: dissolve the group back to a normal split layout
    if active.group then
        hl.dispatch(hl.dsp.group.toggle())
        return
    end

    hl.dispatch(hl.dsp.group.toggle())
    local group = hl.get_active_window().group
    if not group then return end

    local windows = hl.get_windows({ workspace = active.workspace, floating = false, mapped = true })
    for _, w in ipairs(windows) do
        if w.address ~= active.address and not w.group and not w.hidden then
            group:add(w)
        end
    end
end

hl.bind(mainMod .. " + T", toggle_tabbed)
hl.bind(mainMod .. " + ALT + right", hl.dsp.group.next())
hl.bind(mainMod .. " + ALT + left", hl.dsp.group.prev())
hl.bind(mainMod .. " + SHIFT + G", hl.dsp.window.move({ out_of_group = true }))
hl.bind(mainMod .. " + CTRL + h", hl.dsp.window.move({ into_group = "left" }))
hl.bind(mainMod .. " + CTRL + l", hl.dsp.window.move({ into_group = "right" }))
hl.bind(mainMod .. " + CTRL + k", hl.dsp.window.move({ into_group = "up" }))
hl.bind(mainMod .. " + CTRL + j", hl.dsp.window.move({ into_group = "down" }))
hl.bind(mainMod .. " + return", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + SHIFT + T", hl.dsp.exec_cmd("noctalia msg panel-toggle wallpaper"))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + space", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + TAB", hl.dsp.exec_cmd("qs ipc call launcher windows"))
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.exec_cmd("qs ipc call launcher toggle"))
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("qs ipc call controlcenter toggle"))
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.exec_cmd("qs ipc call clipboard toggle"))
hl.bind(mainMod .. " + SHIFT + N", hl.dsp.exec_cmd("qs ipc call notifications toggle"))
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("qs ipc call bar toggle"))
hl.bind(mainMod .. " + G", hl.dsp.exec_cmd("hyprshot -m region --clipboard-only"))
hl.bind(mainMod .. " + I", hl.dsp.exec_cmd("noctalia msg settings-toggle"))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("hyprlock"))
hl.bind(mainMod .. " + ALT + space", hl.dsp.exec_cmd("~/.config/rofi/mainmenu.sh"))
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd("foot nmtui"))

for _, direction in ipairs({ "left", "right", "up", "down" }) do
    hl.bind(mainMod .. " + " .. direction, hl.dsp.focus({ direction = direction }))
    hl.bind(mainMod .. " + SHIFT + " .. direction, hl.dsp.window.move({ direction = direction }))
end

for workspace = 1, 10 do
    local key = "code:" .. (workspace + 9)
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = workspace }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = workspace, follow = true }))
end

hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic", follow = false }))
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.window.move({ workspace = "e+0", follow = true }))
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
hl.bind(mainMod .. " + CONTROL + right", hl.dsp.window.resize({ x = 30, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + CONTROL + left", hl.dsp.window.resize({ x = -30, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + CONTROL + up", hl.dsp.window.resize({ x = 0, y = -30, relative = true }), { repeating = true })
hl.bind(mainMod .. " + CONTROL + down", hl.dsp.window.resize({ x = 0, y = 30, relative = true }), { repeating = true })

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("pactl set-sink-volume @DEFAULT_SINK@ +5% && qs ipc call osd volume"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("pactl set-sink-volume @DEFAULT_SINK@ -5% && qs ipc call osd volume"), { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("pactl set-sink-mute @DEFAULT_SINK@ toggle && qs ipc call osd volume"), { locked = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl set 5%+ && qs ipc call osd brightness"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%- && qs ipc call osd brightness"), { locked = true, repeating = true })

hl.window_rule({ match = { class = "org.gnome.Nautilus" }, float = true, size = "1000 650" })
hl.window_rule({ match = { class = "imv" }, float = true, size = "1000 650" })
hl.window_rule({ match = { class = "firefox" }, opacity = "1.0 override 1.0 override" })

