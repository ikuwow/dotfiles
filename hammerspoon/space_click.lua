-- Clicking while control, shift and command are held, with no other modifier,
-- moves one Space through Mission Control's "Move left/right a space"
-- shortcuts: a left click sends control-left and a right click sends
-- control-right. The whole click, including its drags and release, is deleted,
-- so no app sees it and no control-click becomes a secondary click.

local SPACE_CLICK_MODS = { "cmd", "ctrl", "shift" }
local SPACE_KEY_MODS = { "ctrl" }

local swallowingButton = { left = false, right = false }

local function onSpaceClick(event)
  local types = hs.eventtap.event.types
  local eventType = event:getType()

  if eventType == types.leftMouseDown or eventType == types.rightMouseDown then
    local button = (eventType == types.leftMouseDown) and "left" or "right"
    -- Set on every press, so a release missed while the tap was off cannot
    -- leave the flag on and swallow the release of a later plain click.
    swallowingButton[button] = event:getFlags():containExactly(SPACE_CLICK_MODS)
    if swallowingButton[button] then
      return true, {
        hs.eventtap.event.newKeyEvent(SPACE_KEY_MODS, button, true),
        hs.eventtap.event.newKeyEvent(SPACE_KEY_MODS, button, false),
      }
    end
    return false
  end

  local button = (eventType == types.leftMouseUp or eventType == types.leftMouseDragged) and "left" or "right"
  if not swallowingButton[button] then
    return false
  end
  if eventType == types.leftMouseUp or eventType == types.rightMouseUp then
    swallowingButton[button] = false
  end
  return true
end

-- require keeps the returned table in package.loaded, so the watchers it holds
-- outlive this chunk. Collecting one runs its __gc, which stops it.
local M = {}

M.tap = hs.eventtap.new({
  hs.eventtap.event.types.leftMouseDown,
  hs.eventtap.event.types.leftMouseDragged,
  hs.eventtap.event.types.leftMouseUp,
  hs.eventtap.event.types.rightMouseDown,
  hs.eventtap.event.types.rightMouseDragged,
  hs.eventtap.event.types.rightMouseUp,
}, onSpaceClick)
M.tap:start()

-- Guard for a tap that does not resume after sleep. Cycling a live tap is
-- idempotent.
M.wakeWatcher = hs.caffeinate.watcher.new(function(eventType)
  if eventType == hs.caffeinate.watcher.systemDidWake then
    M.tap:stop():start()
  end
end)
M.wakeWatcher:start()

return M
