--- === CtrlEscape ===
---
--- Taps Control for Escape, holds Control as Control.
---
--- With Caps Lock mapped to Control in System Settings > Keyboard > Modifier
--- Keys, a quick tap of Caps Lock sends Escape, while a held press works as a
--- normal Control modifier for chords.
---
--- The tap window is 0.2 seconds; any key press or mouse click cancels Escape.
--- Left Control is indistinguishable from a remapped Caps Lock, so tapping
--- either one also sends Escape.

local obj = {}
obj.__index = obj

-- Metadata
obj.name = "CtrlEscape"
obj.version = "1.0"

--- CtrlEscape.tapWindow
--- Variable
--- Seconds Control must be held before release is treated as Control, not Escape.
obj.tapWindow = 0.2

--- CtrlEscape:init()
--- Method
--- Starts the eventtaps that turn a quick Control tap into Escape.
function obj:init()
	local sendEscape = false
	local ctrlDown = false

	self.timer = hs.timer.delayed.new(self.tapWindow, function()
		sendEscape = false
	end)

	self.tap = hs.eventtap.new({ hs.eventtap.event.types.flagsChanged }, function(e)
		local ctrl = e:getFlags().ctrl and true or false
		if ctrl == ctrlDown then
			return false
		end
		ctrlDown = ctrl

		if ctrl then
			sendEscape = true
			self.timer:start()
		else
			self.timer:stop()
			if sendEscape then
				hs.eventtap.keyStroke({}, "escape")
			end
			sendEscape = false
		end
		return false
	end)
	self.tap:start()

	-- Any real input means Control is being used, not tapped for Escape.
	self.cancel = hs.eventtap.new({
		hs.eventtap.event.types.keyDown,
		hs.eventtap.event.types.leftMouseDown,
		hs.eventtap.event.types.rightMouseDown,
		hs.eventtap.event.types.otherMouseDown,
	}, function()
		sendEscape = false
		self.timer:stop()
		return false
	end)
	self.cancel:start()

	return self
end

return obj
