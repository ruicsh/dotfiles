--- === CtrlEscape ===
---
--- Double-tap Control for Escape, hold Control as Control.
---
--- With Caps Lock mapped to Control in System Settings > Keyboard > Modifier
--- Keys, a quick double tap of Caps Lock sends Escape, while a held press works
--- as a normal Control modifier for chords. A single tap does nothing, so an
--- accidental tap is harmless.
---
--- Each press must last at most 0.2 seconds and the second tap must finish
--- within 0.3 seconds of the first. Any key press or mouse click cancels the
--- gesture, so chords never trigger Escape.
---
--- Left Control is indistinguishable from a remapped Caps Lock, so double
--- tapping either one also sends Escape.

local obj = {}
obj.__index = obj

-- Metadata
obj.name = "CtrlEscape"
obj.version = "1.1"

--- CtrlEscape.tapWindow
--- Variable
--- Seconds a press may last and still count as a tap.
obj.tapWindow = 0.2

--- CtrlEscape.doubleTapWindow
--- Variable
--- Seconds allowed between two taps for Escape.
obj.doubleTapWindow = 0.3

--- CtrlEscape:init()
--- Method
--- Starts the eventtaps that turn a double Control tap into Escape.
function obj:init()
	local lastTap = nil
	local downAt = nil
	local chord = false
	local ctrlDown = false

	self.tap = hs.eventtap.new({ hs.eventtap.event.types.flagsChanged }, function(e)
		local ctrl = e:getFlags().ctrl and true or false
		if ctrl == ctrlDown then
			return false
		end
		ctrlDown = ctrl

		if ctrl then
			downAt = hs.timer.secondsSinceEpoch()
			chord = false
		else
			local now = hs.timer.secondsSinceEpoch()
			local isTap = downAt and not chord and (now - downAt) <= self.tapWindow
			downAt = nil
			if not isTap then
				lastTap = nil
			elseif lastTap and (now - lastTap) <= self.doubleTapWindow then
				lastTap = nil
				hs.eventtap.keyStroke({}, "escape")
			else
				lastTap = now
			end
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
		lastTap = nil
		if ctrlDown then
			chord = true
		end
		return false
	end)
	self.cancel:start()

	return self
end

return obj
