return {
	"goolord/alpha-nvim",
	event = "VimEnter",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	config = function()
		local alpha = require("alpha")
		local dashboard = require("alpha.themes.dashboard")

		local banner = {
			"                   ▗▄▄▄▖                                        ",
			"       ▗▄▄██▙▄▖   ▟█▛▜█▘                                        ",
			"      ▟█▛▘   █▌  ▟█▛▄█▘                                         ",
			"     ▐██        ▟██▟▀                 ▗█▙                       ",
			"      ▜████▘   ▟██▛▘                  ▝▀▘                       ",
			"  ▗▄▟█▛▀▘     ▟█▛▘    ▟███▜█▙▄▟▛██▖  ▗██   ▟█▛  ▗▟█▌   ▟████▘   ",
			"▗▟█▛▀     ▗▄▄███   ▗▟██▛▘ ▟██▀ ▗██  ▄█▛▘ ▗██▀  ▗██▘  ▄█▘▗██▘  ▗▖",
			"██▘    ▗▄█▀▘ ██▘ ▄▟▛██▛  ▟█▛  ▗██▘▗███ ▗▟██▌ ▄▟██▘▗▄▛▀ ▗██▘▄▟▛▀ ",
			"▝▜█▙▄█▀▀▘    ▀██▀▀ ▐█▛  ▐█▛   ▝██▛▀▝▜█▛▀ ▀██▀▀ ▜█▛▀▘   ▝█▛▀▀    ",
		}

		local GRAD = 72 -- gradient steps in one colour loop
		local STARS = 4 -- star twinkle groups
		local WIDTH = 50 -- width of the recent files list
		local RECENT = 8 -- recent files shown
		local UTF8 = "[%z\1-\127\194-\244][\128-\191]*"

		local function palette()
			local ok, pal = pcall(require, "patagonia.palette")
			if ok then
				return pal.get(vim.o.background == "light" and "dawn" or "dusk")
			end
			return {
				teal = "#78ddf7", blue = "#7cbbfd", violet = "#ab98f5", purple = "#d49bfa",
				magenta = "#ff8af6", raspberry = "#f498ce", copper = "#f3b688", gold = "#fdd194",
				grey = "#8c7bb5", border = "#5c4a8f", fg = "#e5dff1",
			}
		end

		local function mix(a, b, t)
			local out = {}
			for i = 0, 2 do
				local x = tonumber(a:sub(2 + i * 2, 3 + i * 2), 16)
				local y = tonumber(b:sub(2 + i * 2, 3 + i * 2), 16)
				out[i + 1] = math.floor(x + (y - x) * t + 0.5)
			end
			return string.format("#%02x%02x%02x", out[1], out[2], out[3])
		end

		-- Sunset loop: teal → gold and back, so the scroll never jumps.
		-- Gold vanishes on the light background, so dawn tops out at copper.
		local colors, p
		local function build_colors()
			p = palette()
			local light = vim.o.background == "light"
			p.glow = light and mix(p.copper, p.fg, 0.3) or p.gold
			local stops = { p.teal, p.blue, p.violet, p.purple, p.magenta, p.raspberry, light and p.glow or p.copper }
			if not light then
				table.insert(stops, p.gold)
			end
			for i = #stops - 1, 2, -1 do
				table.insert(stops, stops[i])
			end
			colors = {}
			for k = 0, GRAD - 1 do
				local pos = k / GRAD * #stops
				local i = math.floor(pos)
				colors[k + 1] = mix(stops[i + 1], stops[(i + 1) % #stops + 1], pos - i)
			end
			local set = vim.api.nvim_set_hl
			set(0, "AlphaElmiurRule", { fg = p.border })
			set(0, "AlphaElmiurIcon", { fg = p.teal })
			set(0, "AlphaElmiurButton", { fg = p.fg, bold = true })
			set(0, "AlphaElmiurPath", { fg = p.grey })
			set(0, "AlphaElmiurKey", { fg = p.glow, bold = true })
			set(0, "AlphaElmiurHeading", { fg = p.violet, bold = true })
			set(0, "AlphaElmiurDim", { fg = p.grey, italic = true })
		end

		-- Every filled cell of the name gets a diagonal slot in the moving gradient
		local banner_hl = {}
		for r, line in ipairs(banner) do
			local spans, b, c = {}, 0, 0
			for ch in line:gmatch(UTF8) do
				if ch ~= " " then
					table.insert(spans, { "AlphaElmiurGrad" .. ((c + 2 * r) % GRAD + 1), b, b + #ch })
				end
				b, c = b + #ch, c + 1
			end
			banner_hl[r] = spans
		end

		-- Random starfield above the name
		math.randomseed(os.time())
		local glyphs = { "✦", "✧", "⋆", "·", "·", "·", "˚", "∗" }
		local stars, stars_hl = {}, {}
		for r = 1, 2 do
			local parts, spans, b = {}, {}, 0
			for _ = 1, 80 do
				local ch = math.random() < 0.06 and glyphs[math.random(#glyphs)] or " "
				if ch ~= " " then
					table.insert(spans, { "AlphaElmiurStar" .. math.random(STARS), b, b + #ch })
				end
				table.insert(parts, ch)
				b = b + #ch
			end
			stars[r], stars_hl[r] = table.concat(parts), spans
		end

		local function text(val, hl)
			return { type = "text", val = val, opts = { position = "center", hl = hl } }
		end

		-- "icon  Title ──────────" lined up with the buttons below it
		local function heading(icon, title)
			local label = icon .. "  " .. title .. " "
			local rule = string.rep("─", WIDTH - vim.fn.strdisplaywidth(label))
			return text(label .. rule, {
				{ "AlphaElmiurHeading", 0, #label },
				{ "AlphaElmiurRule", #label, #label + #rule },
			})
		end

		local function button(sc, icon, label, cmd, icon_hl, split)
			local b = dashboard.button(sc, icon .. "  " .. label, cmd)
			split = #icon + 2 + (split or 0)
			b.opts.hl = {
				{ icon_hl or "AlphaElmiurIcon", 0, #icon },
				{ "AlphaElmiurPath", #icon, split },
				{ "AlphaElmiurButton", split, -1 },
			}
			b.opts.hl_shortcut = "AlphaElmiurKey"
			b.opts.width = WIDTH
			return b
		end

		-- Recent files, numbered from 0 like startify; rebuilt each time alpha opens
		local function recent_files()
			local has_icons, devicons = pcall(require, "nvim-web-devicons")
			local items, seen = {}, {}
			-- only this project's files, unless nvim was opened from ~
			local cwd = vim.fn.getcwd()
			local scope = cwd ~= vim.fn.expand("~") and cwd .. "/" or nil
			for _, file in ipairs(vim.v.oldfiles) do
				if #items >= RECENT then
					break
				end
				local path = vim.fn.fnamemodify(file, ":p")
				if not seen[path] and (not scope or vim.startswith(path, scope)) and vim.fn.filereadable(path) == 1 and not path:find("/%.git/") then
					seen[path] = true
					local icon, icon_hl = "\u{f15b}", nil
					if has_icons then
						icon, icon_hl = devicons.get_icon(path, nil, { default = true })
					end
					-- Long paths keep their last folders: …/app/Http/Controller.php
					local short = vim.fn.fnamemodify(path, ":~")
					if #short > WIDTH - 10 then
						local parts = vim.split(short, "/")
						short = parts[#parts]
						for i = #parts - 1, 1, -1 do
							if #parts[i] + #short + 3 > WIDTH - 10 then
								break
							end
							short = parts[i] .. "/" .. short
						end
						short = "…/" .. short
					end
					local dir = short:match(".*/") or ""
					local cmd = "<cmd>e " .. vim.fn.fnameescape(path) .. "<CR>"
					table.insert(items, button(tostring(#items), icon, short, cmd, icon_hl, #dir))
				end
			end
			if #items == 0 then
				return {}
			end
			return { heading("\u{f1da}", "Recent"), { type = "padding", val = 1 }, unpack(items) }
		end

		local v = vim.version()
		local tagline = text(
			string.format("%s   ·   nvim %d.%d.%d", os.date("%A, %d %B"), v.major, v.minor, v.patch),
			"AlphaElmiurDim"
		)

		local function pad(n)
			return { type = "padding", val = n }
		end
		local height = #stars + #banner + 1 + 1 + 2 + (RECENT + 2)
		local top = math.max(1, math.floor((vim.o.lines - height) / 4)) -- sits high, not centred

		build_colors()
		alpha.setup({
			layout = {
				pad(top),
				text(stars, stars_hl),
				text(banner, banner_hl),
				pad(1),
				tagline,
				pad(2),
				{ type = "group", val = recent_files },
			},
			opts = { margin = 5 },
		})

		-- Animation: shift gradient colours and pulse stars while alpha is in front
		local timer, t = nil, 0
		local function tick()
			if vim.bo.filetype ~= "alpha" or vim.api.nvim_get_mode().mode ~= "n" then
				return
			end
			t = t + 1
			for k = 1, GRAD do
				vim.api.nvim_set_hl(0, "AlphaElmiurGrad" .. k, { fg = colors[(k - 1 - t) % GRAD + 1], bold = true })
			end
			for s = 1, STARS do
				local x = (math.sin(t * 0.12 + s * 1.9) + 1) / 2
				vim.api.nvim_set_hl(0, "AlphaElmiurStar" .. s, { fg = mix(p.border, p.glow, x * x) })
			end
			vim.cmd("redraw")
		end

		local group = vim.api.nvim_create_augroup("AlphaElmiur", { clear = true })
		local function start()
			if timer then
				return
			end
			timer = vim.uv.new_timer()
			timer:start(0, 50, vim.schedule_wrap(tick))
		end
		local function stop()
			if timer then
				timer:stop()
				timer:close()
				timer = nil
			end
		end
		vim.api.nvim_create_autocmd("User", { group = group, pattern = "AlphaReady", callback = start })
		vim.api.nvim_create_autocmd("User", { group = group, pattern = "AlphaClosed", callback = stop })
		vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = build_colors })
		if vim.bo.filetype == "alpha" then
			start()
		end

		-- Disable folding on alpha buffer
		vim.api.nvim_create_autocmd("FileType", {
			group = group,
			pattern = "alpha",
			command = "setlocal nofoldenable",
		})
	end,
}
