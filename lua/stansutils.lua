M = {}

M.obj_to_str = function(obj)
	local dump
	dump = function(o, indent)
		indent = indent or 0
		local spacing = string.rep("  ", indent)

		if type(o) == "table" then
			local s = "{\n"
			for k, v in pairs(o) do
				local key = type(k) == "string" and string.format('["%s"]', k) or string.format("[%s]", tostring(k))
				s = s .. spacing .. "  " .. key .. " = " .. dump(v, indent + 1) .. ",\n"
			end
			return s .. spacing .. "}"
		else
			return tostring(o)
		end
	end
	return dump(obj, 0)
end

---Copies the current file path to the system clipboard with optional line and column numbers
---@param opts {full: boolean?, line: boolean?, column: boolean?} Options table where full=use absolute path, line=append line number, column=append column number
---@return string The formatted file reference that was copied to clipboard
function M.copy_file_reference(opts)
	opts.full = opts.full or false
	opts.line = opts.line or false
	opts.column = opts.column or false

	local line_num = vim.api.nvim_win_get_cursor(0)[1]
	local column_num = vim.api.nvim_win_get_cursor(0)[2]
	local full_path = vim.api.nvim_buf_get_name(0)
	local relative_path = vim.fn.fnamemodify(full_path, ":.")
	local path_str = (opts.full and full_path) or relative_path
	if opts.line then
		path_str = path_str .. ":" .. line_num
	end

	if opts.column then
		path_str = path_str .. ":" .. column_num
	end

	vim.fn.setreg("+", path_str)
	vim.fn.setreg("*", path_str)
	vim.notify("Copied path to clipboard: " .. path_str)
	return path_str
end

function M.setup()
	vim.notify(M.obj_to_str(M.copy_line_reference()))
end

return M
