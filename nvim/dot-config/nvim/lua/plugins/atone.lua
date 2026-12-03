local window = require("symbols.window")

--- @module "lazy"
--- @type LazySpec
return {
	"XXiaoA/atone.nvim",
	cmd = "Atone",
	---@module "atone"
	---@type AtoneConfig
	opts = {
		layout = {
			direction = "right",
		},
		ui = {
			border = window.border,
		},
	},
	config = function(_, opts)
		require("atone").setup(opts)

		local function set_atone_winbar(target_buf)
			if not vim.api.nvim_buf_is_valid(target_buf) then
				return
			end

			local name = vim.api.nvim_buf_get_name(target_buf)
			local filename = name ~= "" and vim.fn.fnamemodify(name, ":t") or "[No Name]"

			for _, win in ipairs(vim.api.nvim_list_wins()) do
				local buf = vim.api.nvim_win_get_buf(win)
				if vim.bo[buf].filetype == "atone" then
					-- Escape '%' so filenames containing '%' don't break statusline formatting
					local safe_name = filename:gsub("%%", "%%%%")
					vim.wo[win].winbar = "  " .. safe_name
				end
			end
		end

		-- We want to display the filename that the undo tree is for to avoid potential confusion
		local last_buf = vim.api.nvim_get_current_buf()
		local group = vim.api.nvim_create_augroup("AtoneWinbar", { clear = true })
		vim.api.nvim_create_autocmd({ "BufEnter", "FileType" }, {
			group = group,
			callback = function(ev)
				if vim.bo[ev.buf].filetype == "atone" then
					if last_buf ~= nil then
						vim.schedule(function()
							set_atone_winbar(last_buf)
						end)
					end
				elseif vim.bo[ev.buf].buftype == "" then
					-- Update the winbar dynamically as auto_attach follows you between files
					last_buf = ev.buf
					vim.schedule(function()
						set_atone_winbar(ev.buf)
					end)
				end
			end,
		})
	end,
	keys = {
		{
			"<F6>",
			function()
				local atone = require("atone.core")
				local tree_buf = atone._tree_buf
				local current_buf = vim.api.nvim_get_current_buf()

				if tree_buf ~= current_buf then
					atone.open()
				else
					atone.close()
				end
			end,
			desc = "Toggle undotree",
		},
	},
}
