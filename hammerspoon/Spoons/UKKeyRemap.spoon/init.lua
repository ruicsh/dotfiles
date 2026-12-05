--- === UKKeyRemap ===
---
--- Remaps keycodes from a table and can disable keys.
---
--- Defaults: an Apple UK (ISO) keyboard on the macOS British input source,
--- remapped to the Windows UK layout. The top-left key types ` / ¬, the key
--- left of Z types \ / |, the key right of ' types # / ~, and 2 / ' swap
--- " and @.
---
--- Outputs are injected as literal characters, so they do not depend on the
--- active input source and work even where Option is treated as Meta (e.g.
--- terminals). Combos with cmd, option, ctrl or fn still pass through.

local obj = {}
obj.__index = obj

-- Metadata
obj.name = "UKKeyRemap"
obj.version = "1.1"

--- UKKeyRemap.remaps
--- Variable
--- Keycode-to-character remaps, keyed by input state. `plain` is the
--- unshifted output, `shifted` the Shift output; a missing state passes
--- through, e.g. { [42] = { plain = "#", shifted = "~" } }.
--- Empty strings are not valid targets; omit the state instead.
obj.remaps = {
	-- Top-left key types ` / ¬.
	[10] = { plain = "`", shifted = "¬" },
	-- Key left of Z types \ / |.
	[50] = { plain = "\\", shifted = "|" },
	-- Key right of ' types # / ~.
	[42] = { plain = "#", shifted = "~" },
	-- Shift+2 and Shift+' swap " and @ (British has @ on 2, " on ').
	[19] = { shifted = "\"" },
	[39] = { shifted = "@" },
}

--- UKKeyRemap.disable_keycodes
--- Variable
--- Keycodes to disable for typing, e.g. { 50 }.
--- Combos with cmd, option, ctrl or fn still pass through.
obj.disable_keycodes = {}

-- Tags every event this spoon posts, so the tap ignores its own output.
local POSTED = 0x4B524D50

local function post(char, down)
	local e = hs.eventtap.event.newKeyEvent({}, 0, down)
	e:setUnicodeString(char)
	e:setProperty(hs.eventtap.event.properties.eventSourceUserData, POSTED)
	e:post()
end

--- UKKeyRemap:init()
--- Method
--- Starts the eventtap that performs the remaps.
function obj:init()
	-- Keycodes we swallowed, mapped to the character we posted, so keyUp matches.
	self.pressed = {}

	local disabled = {}
	for _, code in ipairs(self.disable_keycodes) do
		disabled[code] = true
	end

	self.eventtap = hs.eventtap.new({
		hs.eventtap.event.types.keyDown,
		hs.eventtap.event.types.keyUp,
	}, function(e)
		if e:getProperty(hs.eventtap.event.properties.eventSourceUserData) == POSTED then
			return false
		end

		local code = e:getKeyCode()
		local flags = e:getFlags()

		if e:getType() == hs.eventtap.event.types.keyUp then
			local applied = self.pressed[code]
			if not applied then
				return false
			end
			self.pressed[code] = nil
			post(applied, false)
			return true
		end

		-- Combos like Cmd+` or Ctrl+\ keep their native behavior.
		if flags.cmd or flags.alt or flags.ctrl or flags.fn then
			return false
		end

		-- Disabled keys only go dead for typing.
		if disabled[code] then
			return true
		end

		local entry = self.remaps[code]
		local target = entry and (flags.shift and entry.shifted or entry.plain)
		if not target then
			return false
		end

		self.pressed[code] = target
		post(target, true)
		return true
	end)
	self.eventtap:start()
	return self
end

return obj
