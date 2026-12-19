local map = vim.keymap.set
local autocmd = vim.api.nvim_create_autocmd
local usercmd = vim.api.nvim_create_user_command

-- mini.nvim
vim.pack.add({ Config.gh("nvim-mini/mini.nvim") })

-- Set up to not prefer extension-based icon for some extensions
local ext3_blocklist = { scm = true, txt = true, yml = true }
local ext4_blocklist = { json = true, yaml = true }
require("mini.icons").setup({
  use_file_extension = function(ext, _)
    return not (ext3_blocklist[ext:sub(-3)] or ext4_blocklist[ext:sub(-4)])
  end,
})

-- Mock mock_nvim_web_devicons
require("mini.icons").mock_nvim_web_devicons()

require("mini.files").setup({
  windows = {
    preview = true,
  },
})

-- Image preview support (with Snacks.image)
autocmd("User", {
  group = Config.augr,
  pattern = "MiniFilesWindowUpdate",
  callback = function(ev)
    local win, buf = ev.data.win_id, ev.data.buf_id

    -- clean the previous image manually
    local prev = vim.w[win].minifiles_image_buf
    if prev and prev ~= buf then
      Snacks.image.placement.clean(prev)
      vim.w[win].minifiles_image_buf = nil
    end

    -- in case the event get triggered for every explorer window, use the path of this one
    local state = MiniFiles.get_explorer_state() or { windows = {} }
    local this = vim.iter(state.windows):find(function(w)
      return w.win_id == win
    end)
    local path = this and this.path
    if not path or vim.fn.filereadable(path) ~= 1 then return end
    if not Snacks.image.supports_file(path) then return end

    -- avoid mini.files shrinking previews of binary files to one line on every update
    vim.api.nvim_win_resize(win, -1, math.floor(vim.o.lines * 0.6))

    -- avoid loading the same image
    if prev == buf then return end
    vim.w[win].minifiles_image_buf = buf
    Snacks.image.buf.attach(buf, { src = path })

    -- Clean when the window is closed (mini.files deletes the buffer right after)
    autocmd("BufWinLeave", {
      group = Config.augr,
      buffer = buf,
      once = true,
      callback = function()
        Snacks.image.placement.clean(buf)
      end,
    })
  end,
})

map("n", "<leader>E", function()
  MiniFiles.open()
end, { desc = "Explore (working dir)" })

map("n", "<leader>e", function()
  local this_buffer = vim.api.nvim_buf_get_name(0)
  -- Open the working directory if current buffer does not start with a file path
  if not vim.startswith(this_buffer, "/") then
    MiniFiles.open()
    return
  end
  MiniFiles.open(this_buffer)
end, { desc = "Explore" })

autocmd("User", {
  group = Config.augr,
  pattern = "MiniFilesBufferCreate",
  callback = function(args)
    local buf_id = args.data.buf_id
    map("n", "<C-h>", "h", { buffer = buf_id, desc = "Move cursor left in mini.files" })
    map("n", "<C-l>", "l", { buffer = buf_id, desc = "Move cursor right in mini.files" })
  end,
})

local minitrailspace = require("mini.trailspace")
minitrailspace.setup()
usercmd("TrimWhitespace", MiniTrailspace.trim, {
  desc = "Trim trailing whitespace from all lines in the current buffer using Mini.Trailspace",
})
usercmd("TrimLastLine", MiniTrailspace.trim_last_lines, {
  desc = "Trim last lines that are empty or contain only whitespace using Mini.Trailspace",
})

-- set color for trailing whitespace and ensure it stays the same across colorschemes
local trailspace_color = "#4C1036"
vim.api.nvim_set_hl(0, "MiniTrailspace", { bg = trailspace_color })
autocmd("ColorScheme", {
  group = Config.augr,
  pattern = "*",
  callback = function()
    vim.api.nvim_set_hl(0, "MiniTrailspace", { bg = trailspace_color })
  end,
})

require("mini.ai").setup()

local minisurround = require("mini.surround")
minisurround.setup({
  mappings = {
    add = "gsa", -- Add surrounding in Normal and Visual modes
    delete = "gsd", -- Delete surrounding
    find = "gsf", -- Find surrounding (to the right)
    find_left = "gsF", -- Find surrounding (to the left)
    highlight = "gsh", -- Highlight surrounding
    replace = "gsc", -- Replace surrounding
  },
})

require("mini.pairs").setup({ modes = { command = true } })

-- Insert `<>` pair if `<` is typed at line start, don't register for <CR>
MiniPairs.map("i", "<", {
  action = "open",
  pair = "<>",
  neigh_pattern = "\r.",
  register = { cr = false },
})

MiniPairs.map("i", ">", { action = "close", pair = "<>", register = { cr = false } })

-- Several pairs of Chinese punctuation marks
MiniPairs.map("i", "（", {
  action = "open",
  pair = "（）",
})

MiniPairs.map("i", "）", { action = "close", pair = "（）" })

MiniPairs.map("i", "《", {
  action = "open",
  pair = "《》",
})

MiniPairs.map("i", "》", { action = "close", pair = "《》" })

MiniPairs.map("i", "“", {
  action = "open",
  pair = "“”",
})

MiniPairs.map("i", "”", { action = "close", pair = "“”" })

MiniPairs.map("i", "「", {
  action = "open",
  pair = "「」",
})

MiniPairs.map("i", "」", { action = "close", pair = "「」" })

-- Create symmetrical `$$` pair only in Tex files
autocmd("FileType", {
  group = Config.augr,
  pattern = "tex",
  callback = function()
    MiniPairs.map_buf(0, "i", "$", { action = "closeopen", pair = "$$" })
  end,
})

require("mini.cursorword").setup()

local miniclue = require("mini.clue")

Config.leader_group_clues = {
  { mode = "n", keys = "<leader>a", desc = "+AI" },
  { mode = "n", keys = "<leader>b", desc = "+Buffer" },
  { mode = "n", keys = "<leader>f", desc = "+Find" },
  { mode = "n", keys = "<leader>g", desc = "+Git" },
  { mode = "n", keys = "<leader>l", desc = "+Language" },
  { mode = "n", keys = "<leader>o", desc = "+Other" },
  { mode = "n", keys = "<leader>s", desc = "+Session" },
  { mode = "n", keys = "<leader>t", desc = "+Terminal" },
  { mode = "x", keys = "<leader>a", desc = "+AI" },
  { mode = "x", keys = "<leader>g", desc = "+Git" },
}

Config.localleader_group_clues = {
  { mode = "n", keys = "<localleader>l", desc = "+VimTex" },
}

miniclue.setup({
  -- Define which clues to show. By default shows only clues for custom mappings
  -- (uses `desc` field from the mapping; takes precedence over custom clue).
  window = {
    delay = 0,
    -- wrapped when the width exceeds max_width
    config = function(buf_id)
      local max_width = 50
      local lines = vim.api.nvim_buf_get_lines(buf_id, 0, -1, false)
      local width = vim.iter(lines):map(vim.fn.strdisplaywidth):fold(0, math.max) + 1
      if width > max_width then
        -- mini.clue sets 'nowrap' and one row per clue after this returns, so fix both afterwards
        vim.schedule(function()
          local win = vim.fn.bufwinid(buf_id)
          if win == -1 then return end
          vim.wo[win].wrap = true
          -- align with the standard format of mini.clues
          -- i.e. "<key> | <desc>"
          local desc_col = vim.fn.strdisplaywidth(lines[1]:match("^.-│ ") or " ")
          vim.wo[win].breakindent = true
          vim.wo[win].breakindentopt = "shift:" .. (desc_col - 1)
          local height = vim.api.nvim_win_text_height(win, {}).all
          vim.api.nvim_win_set_config(
            win,
            { height = math.min(height, vim.o.lines - vim.o.cmdheight - 4) }
          )
          vim.cmd("redraw")
        end)
      end
      return { width = math.min(width, max_width), border = "double" }
    end,
  },
  clues = {
    -- This is defined in 'keymaps.lua' with Leader group descriptions
    Config.leader_group_clues,
    Config.localleader_group_clues,
    miniclue.gen_clues.builtin_completion(),
    miniclue.gen_clues.g(),
    miniclue.gen_clues.marks(),
    miniclue.gen_clues.registers(),
    miniclue.gen_clues.square_brackets(),
    miniclue.gen_clues.windows({ submode_resize = true }),
    miniclue.gen_clues.z(),
  },
  -- Explicitly opt-in for set of common keys to trigger clue window
  triggers = {
    { mode = { "n", "x" }, keys = "<Leader>" }, -- Leader triggers
    { mode = { "n", "x" }, keys = "<localleader>" }, -- Leader triggers
    { mode = { "n", "x" }, keys = "]" },
    { mode = { "n", "x" }, keys = "[" },
    -- { mode = "i", keys = "<C-x>" }, -- Built-in completion
    { mode = { "n", "x" }, keys = "g" }, -- `g` key
    { mode = { "n", "x" }, keys = "'" }, -- Marks
    { mode = { "n", "x" }, keys = "`" },
    { mode = { "n", "x" }, keys = '"' }, -- Registers
    { mode = { "i", "c" }, keys = "<C-r>" },
    { mode = "n", keys = "<C-w>" }, -- Window commands
    { mode = { "n", "x" }, keys = "z" }, -- `z` key
  },
})

-- mini.starter
require("mini.starter").setup({
  header = table.concat({
    "▗▄▄▖ ▗▄▄▄▖▗▖  ▗▖▗▖   ▗▄▄▄▖▗▖  ▗▖",
    "▐▌ ▐▌▐▌    ▝▚▞▘ ▐▌     █   ▝▚▞▘ ",
    "▐▛▀▘ ▐▛▀▀▘  ▐▌  ▐▌     █    ▐▌  ",
    "▐▌   ▐▙▄▄▖  ▐▌  ▐▙▄▄▖▗▄█▄▖▗▞▘▝▚▖",
    "                                ",
    "▗▖  ▗▖▗▖  ▗▖▗▄▄▄▖▗▖  ▗▖         ",
    "▐▛▚▖▐▌▐▌  ▐▌  █  ▐▛▚▞▜▌         ",
    "▐▌ ▝▜▌▐▌  ▐▌  █  ▐▌  ▐▌         ",
    "▐▌  ▐▌ ▝▚▞▘ ▗▄█▄▖▐▌  ▐▌         ",
  }, "\n"),
  footer = "Have a nice day!",
})

map("n", "<leader>S", function()
  MiniStarter.open()
end, { desc = "Toggle starter page" })

-- ensure mini.clue is available on mini.starter
autocmd("User", {
  pattern = "MiniStarterOpened",
  callback = function(event)
    MiniClue.enable_buf_triggers(event.buf)
    local map_query = function(key)
      local rhs = function()
        MiniStarter.add_to_query(key, event.buf)
      end
      vim.keymap.set("n", key, rhs, { buffer = event.buf, nowait = true })
    end
    map_query("g")
    map_query("z")
  end,
})

require("mini.sessions").setup({
  autoread = true,
  autowrite = true,
})

map("n", "<leader>sd", '<cmd>lua MiniSessions.select("delete")<CR>', { desc = "Delete" })
map("n", "<leader>sn", function()
  vim.ui.input({ prompt = "Session name: " }, function(n)
    if n and n ~= "" then MiniSessions.write(n) end
  end)
end, { desc = "New" })
map("n", "<leader>sr", '<cmd>lua MiniSessions.select("read")<CR>', { desc = "Read" })
map("n", "<leader>sw", "<cmd>lua MiniSessions.write()<CR>", { desc = "Write current" })

-- mini.snippets
local latex_patterns = { "latex/**/*.json", "**/latex.json" }
local lang_patterns = {
  tex = latex_patterns,
  plaintex = latex_patterns,
  markdown_inline = { "markdown.json" },
}
local gen_loader = require("mini.snippets").gen_loader
require("mini.snippets").setup({
  snippets = {
    -- Load custom file with global snippets first
    gen_loader.from_file("~/.config/nvim/snippets/global.json"),

    -- Load snippets based on current language by reading files from
    -- "snippets/" subdirectories from 'runtimepath' directories.
    gen_loader.from_lang({ lang_patterns = lang_patterns }),
  },
})

-- mini.bufremove
require("mini.bufremove").setup()

-- Close buffer
map("n", "<leader>c", function()
  MiniBufremove.delete()
end, { silent = true, desc = "Close buffer" })

-- mini.notify
require("mini.notify").setup()
