--[[
  Pomodoro widget for awesome 4.x

  Usage (in the theme / wibar setup):
      local pomodoro = require("pomodoro")
      ... pomodoro.widget, ...

  Mouse on the widget:
      left click   idle -> ask minutes (empty = default); running -> pause/resume
      right click  stop / reset
      wheel up/dn  +/- 1 minute
--]]

local awful     = require("awful")
local gears     = require("gears")
local wibox     = require("wibox")
local naughty   = require("naughty")
local beautiful = require("beautiful")

local pomodoro = {}

-- Configuration ------------------------------------------------------------
pomodoro.default_minutes = 16
pomodoro.icon            = "🍅"
pomodoro.alarm_sound     = "/usr/share/sounds/freedesktop/stereo/alarm-clock-elapsed.oga"
pomodoro.alarm_repeat    = 3   -- how many times the sound is played
pomodoro.color_running   = "#e0e0e0"
pomodoro.color_paused    = "#7f7f7f"
pomodoro.color_last_min  = "#ff6347"

-- State --------------------------------------------------------------------
local end_time  = nil   -- os.time() at which the timer expires (when running)
local remaining = nil   -- seconds left (when paused)
local total     = nil   -- seconds requested, for the notification text

local textbox = wibox.widget.textbox()
pomodoro.widget = wibox.container.margin(textbox, 4, 4)

local function fmt(secs)
    secs = math.max(0, secs)
    return string.format("%02d:%02d", math.floor(secs / 60), secs % 60)
end

local function font(s)
    if beautiful.font then
        return string.format("<span font='%s'>%s</span>", beautiful.font, s)
    end
    return s
end

local function render()
    local text
    if end_time then
        local left  = end_time - os.time()
        local color = left <= 60 and pomodoro.color_last_min or pomodoro.color_running
        text = string.format("%s <span foreground='%s'>%s</span>",
                             pomodoro.icon, color, fmt(left))
    elseif remaining then
        text = string.format("%s <span foreground='%s'>%s ⏸</span>",
                             pomodoro.icon, pomodoro.color_paused, fmt(remaining))
    else
        text = pomodoro.icon
    end
    textbox:set_markup(font(text))
end

local function play_alarm()
    local cmd
    if gears.filesystem.file_readable(pomodoro.alarm_sound) then
        if pomodoro.alarm_sound:match("%.oga$") or pomodoro.alarm_sound:match("%.ogg$")
           or pomodoro.alarm_sound:match("%.wav$") then
            cmd = { "paplay", pomodoro.alarm_sound }
        else
            cmd = { "mpv", "--no-video", "--really-quiet", pomodoro.alarm_sound }
        end
    else
        cmd = { "play", "--no-show-progress", "--null", "--channels", "1",
                "synth", "0.3", "sine", "1000" }
    end
    local n = 0
    local function once()
        awful.spawn(cmd, false)
        n = n + 1
        return n < pomodoro.alarm_repeat
    end
    if once() then
        gears.timer { timeout = 2, autostart = true, callback = function(t)
            if not once() then t:stop() end
        end }
    end
end

local ticker

local function finish()
    ticker:stop()
    end_time, remaining = nil, nil
    render()
    naughty.notify {
        preset  = naughty.config.presets.critical,
        title   = pomodoro.icon .. " Pomodoro",
        text    = string.format("BREAK! (%d min finished)", math.floor((total or 0) / 60)),
        timeout = 0,
    }
    play_alarm()
end

ticker = gears.timer {
    timeout  = 1,
    callback = function()
        if end_time and os.time() >= end_time then
            finish()
        else
            render()
        end
    end,
}

-- Public API ---------------------------------------------------------------
function pomodoro.start(minutes)
    minutes = tonumber(minutes)
    if not minutes or minutes <= 0 then return end
    total     = math.floor(minutes * 60)
    end_time  = os.time() + total
    remaining = nil
    if not ticker.started then ticker:start() end
    render()
    naughty.notify { title = pomodoro.icon .. " Pomodoro",
                     text  = string.format("Start! %s min, ends at %s",
                                           minutes, os.date("%H:%M", end_time)) }
end

function pomodoro.stop()
    if ticker.started then ticker:stop() end
    end_time, remaining = nil, nil
    render()
end

function pomodoro.toggle()
    if end_time then                       -- pause
        remaining = end_time - os.time()
        end_time  = nil
        ticker:stop()
    elseif remaining then                  -- resume
        end_time  = os.time() + remaining
        remaining = nil
        ticker:start()
    end
    render()
end

function pomodoro.adjust(delta_minutes)
    if end_time then
        end_time = end_time + delta_minutes * 60
        if end_time <= os.time() then end_time = os.time() + 1 end
    elseif remaining then
        remaining = math.max(1, remaining + delta_minutes * 60)
    end
    render()
end

function pomodoro.prompt()
    local s = awful.screen.focused()
    if not (s and s.mypromptbox) then return end
    awful.prompt.run {
        prompt       = string.format("Pomodoro minutes [%d]: ", pomodoro.default_minutes),
        textbox      = s.mypromptbox.widget,
        exe_callback = function(input)
            if not input or input:match("^%s*$") then
                input = pomodoro.default_minutes
            end
            pomodoro.start(input)
        end,
    }
end

-- Left click: start if idle, otherwise pause/resume
function pomodoro.click()
    if end_time or remaining then
        pomodoro.toggle()
    else
        pomodoro.prompt()
    end
end

pomodoro.widget:buttons(gears.table.join(
    awful.button({}, 1, pomodoro.click),
    awful.button({}, 3, pomodoro.stop),
    awful.button({}, 4, function() pomodoro.adjust( 1) end),
    awful.button({}, 5, function() pomodoro.adjust(-1) end)
))

awful.tooltip {
    objects        = { pomodoro.widget },
    timer_function = function()
        if end_time then
            return "Ends at " .. os.date("%H:%M:%S", end_time)
                   .. "\nleft: pause · right: stop · wheel: ±1 min"
        elseif remaining then
            return "Paused, " .. fmt(remaining) .. " left\nleft: resume · right: stop"
        end
        return "Left click: start a pomodoro"
    end,
}

render()

return pomodoro
