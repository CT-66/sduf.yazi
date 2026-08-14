local DEFAULT = {
	filled_bg = "#227d02",
	filled_bg_warn = "#a27001",
	filled_bg_danger = "#991237",
	unfilled_bg = "#45475A",
	text_fg = "#FFFFFF",
	error_fg = "red",
	warn_at = 75,
	danger_at = 90,
	border_open = "",
	border_close = "",
	margin = " ",
	position = 2900,
}

local setup = ya.sync(function(state, conf)
	state.conf = conf

	if state._done then
		return
	end
	state._done = true

	Status:children_add(function(_)
		local c = state.conf

		local pipe = io.popen("df -h . 2>/dev/null | awk 'NR==2 {printf \"%s/%s %s\", $3, $2, $5}'")
		local raw = pipe and pipe:read("*a") or ""
		if pipe then
			pipe:close()
		end

		local used_total, percent = raw:match("^(%S+/%S+)%s+(%d+%%)$")
		if not used_total then
			used_total, percent = "??", "??"
		end

		local display = c.margin .. used_total .. c.margin .. percent .. c.margin
		local num = tonumber(percent:match("%d+"))

		if used_total == "??" or not num then
			return ui.Line({ ui.Span(" Disk: ?? "):fg(c.error_fg) })
		end

		local filled_bg = c.filled_bg
		if num >= c.danger_at then
			filled_bg = c.filled_bg_danger
		elseif num >= c.warn_at then
			filled_bg = c.filled_bg_warn
		end

		local len = #display
		local split_idx = math.floor((num / 100) * len)

		local s1 = display:sub(1, split_idx)
		local s2 = display:sub(split_idx + 1)

		local left_cap_color = (split_idx > 0) and filled_bg or c.unfilled_bg
		local right_cap_color = (split_idx < len) and c.unfilled_bg or filled_bg

		return ui.Line({
			ui.Span(c.margin),
			ui.Span(c.border_open):fg(left_cap_color),
			ui.Span(s1):bg(filled_bg):fg(c.text_fg),
			ui.Span(s2):bg(c.unfilled_bg):fg(c.text_fg),
			ui.Span(c.border_close):fg(right_cap_color),
		})
	end, conf.position, Status.CENTER)
end)

return {
	setup = function(_, args)
		local conf = {}
		for k, v in pairs(DEFAULT) do
			conf[k] = v
		end
		for k, v in pairs(args or {}) do
			conf[k] = v
		end
		setup(conf)
	end,
}
