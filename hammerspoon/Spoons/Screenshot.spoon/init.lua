--- === Screenshot ===
---
--- Sends screenshots straight to the clipboard instead of a file.
---
--- Cmd+Shift+3 captures the full screen, Cmd+Shift+4 captures a selection
--- or window (Space toggles window mode). Cmd+Shift+5 stays native, so the
--- screenshot toolbar and screen recording are unchanged.
---
--- An eventtap is used instead of hs.hotkey: macOS registers the built-in
--- screenshot shortcuts itself, and a Carbon hotkey races them.

local obj = {}
obj.__index = obj

-- Metadata
obj.name = "Screenshot"
obj.version = "1.1"

--- Screenshot:Capture()
--- Method
--- Runs screencapture with the given arguments.
---
--- Parameters:
---  * args - Table of screencapture arguments, e.g. { "-ic" }.
function obj:Capture(args)
	local task = hs.task.new("/usr/sbin/screencapture", nil, args)
	task:start()
end

function obj:init()
	-- Keycodes 20 and 21 are the top-row 3 and 4 keys.
	local keysToArgs = {
		{ 20, { "-c" } },
		{ 21, { "-ic" } },
	}

	local argsByKeycode = {}
	for _, entry in ipairs(keysToArgs) do
		argsByKeycode[entry[1]] = entry[2]
	end

	self.eventtap = hs.eventtap.new({ hs.eventtap.event.types.keyDown }, function(e)
		local args = argsByKeycode[e:getKeyCode()]
		if not args then
			return false
		end

		local flags = e:getFlags()
		if not (flags.cmd and flags.shift) or flags.ctrl or flags.alt then
			return false
		end

		self:Capture(args)
		return true
	end)
	self.eventtap:start()

	return self
end

return obj
