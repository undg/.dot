local M = {}

---Yank source references for a diff selection, excluding deleted lines.
---@param first integer First diff buffer row (1-based).
---@param last integer Last diff buffer row (1-based).
function M.yank(first, last)
	-- Upstream exposes sessions, but has no public source-location/yank command.
	local session
	for _, candidate in pairs(require("zdiff")._sessions) do
		if candidate.buf == vim.api.nvim_get_current_buf() then
			session = candidate
			break
		end
	end
	if not session then
		return
	end

	local file_index
	local ranges = {}
	for row = first, last do
		local index = session.rendered.file_at_line[row]
		if not index or (file_index and file_index ~= index) then
			vim.notify("[zdiff] Cannot yank: selection must contain diff lines from one file", vim.log.levels.WARN)
			return
		end
		file_index = index
		local source = session.rendered.sources[row]
		if source and not source.deleted and not session.rendered.file_lines[row] then
			local range = ranges[#ranges]
			if range and source.line == range.finish + 1 then
				range.finish = source.line
			else
				ranges[#ranges + 1] = { start = source.line, finish = source.line }
			end
		end
	end
	if #ranges == 0 then
		vim.notify("[zdiff] Cannot yank: no addition or context lines in selection", vim.log.levels.WARN)
		return
	end

	local parts = {}
	for _, range in ipairs(ranges) do
		parts[#parts + 1] = range.start == range.finish and tostring(range.start)
			or range.start .. "-" .. range.finish
	end
	local ref = session.model.files[file_index].path .. ":" .. table.concat(parts, ", ")
	vim.fn.setreg('"', ref)
	vim.fn.setreg("+", ref)
	vim.notify("[zdiff] Yanked: " .. ref)
end

return M
