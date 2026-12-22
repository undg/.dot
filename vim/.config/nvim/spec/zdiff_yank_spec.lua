describe("zdiff reference yanking", function()
	local original_zdiff, original_setreg, original_notify
	local registers, notices

	before_each(function()
		original_zdiff = package.loaded.zdiff
		original_setreg = vim.fn.setreg
		original_notify = vim.notify
		registers, notices = {}, {}
		vim.fn.setreg = function(name, value)
			registers[name] = value
		end
		vim.notify = function(message)
			notices[#notices + 1] = message
		end
		package.loaded.zdiff = {
			_sessions = {
				{
					buf = vim.api.nvim_get_current_buf(),
					model = { files = { { path = "lua/example.lua" }, { path = "other.lua" } } },
					rendered = {
						file_at_line = { 1, 1, 1, 1, 2 },
						file_lines = { [1] = 1 },
						sources = {
							{ line = 1 },
							{ line = 10 },
							{ line = 11, deleted = true },
							{ line = 11 },
							{ line = 1 },
						},
					},
				},
			},
		}
	end)

	after_each(function()
		package.loaded.zdiff = original_zdiff
		vim.fn.setreg = original_setreg
		vim.notify = original_notify
	end)

	it("copies the source file and line rather than the diff buffer row", function()
		require("custom.zdiff-yank").yank(2, 2)
		assert.are.equal("lua/example.lua:10", registers['"'])
		assert.are.equal("lua/example.lua:10", registers["+"])
	end)

	it("copies visual ranges while skipping headers and deleted lines", function()
		require("custom.zdiff-yank").yank(1, 4)
		assert.are.equal("lua/example.lua:10-11", registers["+"])
	end)

	it("rejects selections spanning files without changing registers", function()
		require("custom.zdiff-yank").yank(2, 5)
		assert.are.same({}, registers)
		assert.matches("one file", notices[1])
	end)

	it("rejects deleted-only selections without changing registers", function()
		require("custom.zdiff-yank").yank(3, 3)
		assert.are.same({}, registers)
		assert.matches("no addition or context lines", notices[1])
	end)
end)
