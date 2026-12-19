local map = vim.keymap.set

-- snacks.nvim
vim.pack.add({ Config.gh("folke/snacks.nvim") })

local snacks = require("snacks")

snacks.setup({
  picker = {
    enabled = true,
    layout = {
      preset = "ivy",
      layout = {
        backdrop = 60,
      },
    },
    win = {
      input = {
        keys = {
          ["<a-c>"] = {
            "toggle_cwd",
            mode = { "n", "i" },
          },
        },
      },
    },
    sources = {
      gh_issue = {},
      gh_pr = {},
    },
  },
  gh = {
    enabled = true,
  },
  image = {
    enabled = true,
  },
  scratch = {
    enabled = true,
  },
  indent = {
    enabled = true,
    animate = {
      enabled = false,
    },
    chunk = {
      enabled = true,
    },
  },
  bigfile = {
    enabled = true,
  },
})

-- Keymaps

-- Resume previous search
map("n", "<leader>f<CR>", function()
  Snacks.picker.resume()
end, { desc = "Resume previous search" })

-- Marks
map("n", "<leader>f'", function()
  Snacks.picker.marks()
end, { desc = "Marks" })

-- Search config files
map("n", "<leader>fa", function()
  local config_dir = vim.fn.stdpath("config")
  Snacks.picker.files({
    cwd = config_dir,
    confirm = function(picker)
      -- open in a new tab, then set that tab's directory
      Snacks.picker.actions.jump(picker, nil, { cmd = "tab" })
      vim.schedule(function()
        vim.cmd.tcd(config_dir)
      end)
    end,
  })
end, { desc = "Find config files" })

-- Buffers
map("n", "<leader>fb", function()
  Snacks.picker.buffers()
end, { desc = "Buffers" })

-- Word at cursor
map("n", "<leader>fc", function()
  Snacks.picker.grep_word()
end, { desc = "Word at cursor" })

-- Commands
map("n", "<leader>fC", function()
  Snacks.picker.commands()
end, { desc = "Commands" })

-- Find files
map("n", "<leader>ff", function()
  Snacks.picker.files()
end, { desc = "Find files" })

-- Find files (include hidden)
map("n", "<leader>fF", function()
  Snacks.picker.files({ hidden = true, ignored = true })
end, { desc = "Find files (include hidden)" })

-- Git tracked files
map("n", "<leader>fg", function()
  Snacks.picker.git_files()
end, { desc = "Git tracked files" })

-- Help Tags
map("n", "<leader>fh", function()
  Snacks.picker.help()
end, { desc = "Help Tags" })

-- Keymaps
map("n", "<leader>fk", function()
  Snacks.picker.keymaps()
end, { desc = "Keymaps" })

-- Lines (current buffer)
map("n", "<leader>fl", function()
  Snacks.picker.lines()
end, { desc = "Lines" })

-- Man Pages
map("n", "<leader>fm", function()
  Snacks.picker.man()
end, { desc = "Man Pages" })

-- Notifications
map("n", "<leader>fn", function()
  MiniNotify.show_history()
end, { desc = "Notifications" })

-- Old Files (recent files)
map("n", "<leader>fo", function()
  Snacks.picker.recent()
end, { desc = "Old Files" })

-- Old Files (current directory only)
map("n", "<leader>f0", function()
  Snacks.picker.recent({ filter = { cwd = true } })
end, { desc = "Old Files (current directory)" })

-- Projects
map("n", "<leader>fp", function()
  Snacks.picker.projects()
end, { desc = "Projects" })

-- Registers
map("n", "<leader>fr", function()
  Snacks.picker.registers()
end, { desc = "Registers" })

-- Smart (buffers, recent, files)
map("n", "<leader>fs", function()
  Snacks.picker.smart()
end, { desc = "Smart (buffers, recent, files)" })

-- Colorschemes
map("n", "<leader>ft", function()
  Snacks.picker.colorschemes()
end, { desc = "Colorschemes" })

-- Undo History
map("n", "<leader>fu", function()
  Snacks.picker.undo()
end, { desc = "Undo History" })

-- Live Grep
map("n", "<leader>fw", function()
  Snacks.picker.grep()
end, { desc = "Live Grep" })

-- Live Grep (include hidden files)
map("n", "<leader>fW", function()
  Snacks.picker.grep({ hidden = true, ignored = true })
end, { desc = "Live Grep (include hidden)" })

-- Git Branches
map("n", "<leader>gb", function()
  Snacks.picker.git_branches()
end, { desc = "Git Branches" })

-- Git Commits (repository)
map("n", "<leader>gc", function()
  Snacks.picker.git_log()
end, { desc = "Git Commits (repository)" })

-- Git Commits (current file)
map("n", "<leader>gC", function()
  Snacks.picker.git_log_file()
end, { desc = "Git Commits (current file)" })

-- Git browse (open in browser)
map("n", "<leader>go", function()
  Snacks.gitbrowse()
end, { desc = "Git browse (open)" })

-- Git Status
map("n", "<leader>gt", function()
  Snacks.picker.git_status()
end, { desc = "Git Status" })

-- Git Stash
map("n", "<leader>gT", function()
  Snacks.picker.git_stash()
end, { desc = "Git Stash" })

-- LSP Symbols (document)
map("n", "<leader>ls", function()
  Snacks.picker.lsp_symbols()
end, { desc = "LSP Symbols" })

-- LSP Workspace Symbols
map("n", "<leader>lG", function()
  Snacks.picker.lsp_workspace_symbols()
end, { desc = "LSP Workspace Symbols" })

-- GitHub Issues (open)
map("n", "<leader>gi", function()
  Snacks.picker.gh_issue()
end, { desc = "GitHub Issues (open)" })

-- GitHub Issues (all)
map("n", "<leader>gI", function()
  Snacks.picker.gh_issue({ state = "all" })
end, { desc = "GitHub Issues (all)" })

-- GitHub Pull Requests (open)
map("n", "<leader>gq", function()
  Snacks.picker.gh_pr()
end, { desc = "GitHub Pull Requests (open)" })

-- GitHub Pull Requests (all)
map("n", "<leader>gQ", function()
  Snacks.picker.gh_pr({ state = "all" })
end, { desc = "GitHub Pull Requests (all)" })

-- Toggle Scratch Buffer
map("n", "<leader>ba", function()
  Snacks.scratch()
end, { desc = "Toggle Scratch Buffer" })

-- Select Scratch Buffer
map("n", "<leader>bA", function()
  Snacks.scratch.select()
end, { desc = "Select Scratch Buffer" })
