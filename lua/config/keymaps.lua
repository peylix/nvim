local map = vim.keymap.set

-- Paste linewise before or after current line
map("n", "[p", '<cmd>exe "iput! " . v:register<CR>', { desc = "Paste Above" })
map("n", "]p", '<cmd>exe "iput " . v:register<CR>', { desc = "Paste Below" })

-- Move to the end of the line if this is the last line
map({ "n", "x" }, "j", function()
  return vim.fn.line(".") == vim.fn.line("$") and "$" or "j"
end, { expr = true, desc = "Move to EOL on last line, else move down" })

-- Move to the beginning of the line if this is the first line
map({ "n", "x" }, "k", function()
  return vim.fn.line(".") == 1 and "0" or "k"
end, { expr = true, desc = "Move to BOL on first line, else move up" })

-- Remapping keybindings for moving to the end of line
map({ "n", "x" }, "-", "$", { desc = "Move to end of line" })

-- <leader>/ for commenting the current line or the selected area
map("n", "<leader>/", "gcc", { remap = true, desc = "Toggle comment line" })
map("x", "<leader>/", "gc", { remap = true, desc = "Toggle comment selection" })

-- Clear search highlights after pressing <Esc>
map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })

-- Window related operations
map({ "n", "t" }, "<C-h>", "<Cmd>wincmd h<CR>", { desc = "Left window" })
map({ "n", "t" }, "<C-j>", "<Cmd>wincmd j<CR>", { desc = "Down window" })
map({ "n", "t" }, "<C-k>", "<Cmd>wincmd k<CR>", { desc = "Up window" })
map({ "n", "t" }, "<C-l>", "<Cmd>wincmd l<CR>", { desc = "Right window" })

map("n", "|", "<cmd>vsplit<CR>", { desc = "Vertical split" })
map("n", "\\", "<cmd>split<CR>", { desc = "Horizontal split" })

-- Use tab for indent
map("v", "<Tab>", ">gv", { silent = true, desc = "Indent selection" })
map("v", "<S-Tab>", "<gv", { silent = true, desc = "Outdent selection" })

-- Close buffer
-- map("n", "<leader>c", "<cmd>bdelete<CR>", { silent = true, desc = "Close buffer" })

-- Hide window
map("n", "<leader>h", "<cmd>hide<CR>", { silent = true, desc = "Hide window" })

-- Hide other window(s)
map("n", "<leader>H", "<cmd>only<CR>", { silent = true, desc = "Hide other window(s)" })

-- New terminal buffer
map("n", "<leader>tn", "<cmd>te<CR>", { desc = "New terminal" })

-- New terminal buffer in a horizontal split
map("n", "<leader>th", "<cmd>hor te<CR>", { desc = "New terminal (hor)" })

-- New terminal buffer in a vertical split
map("n", "<leader>tv", "<cmd>vert te<CR>", { desc = "New terminal (vert)" })

-- Back to normal mode in terminal
map("t", "<C-Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

-- Close a terminal
map({ "n", "t" }, "<C-S-Esc>", [[<C-\><C-n><cmd>bd!<cr>]], {
  desc = "Close terminal",
})

-- Toggle an existing terminal
map("n", "<leader>tt", function()
  local terminals = {}

  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if
      vim.api.nvim_buf_is_valid(buf)
      and vim.api.nvim_buf_is_loaded(buf)
      and vim.bo[buf].buftype == "terminal"
    then
      local name = vim.api.nvim_buf_get_name(buf)
      -- local short_name = name ~= "" and vim.fn.fnamemodify(name, ":t") or "[No Name]"
      local label = name ~= "" and vim.fn.fnamemodify(name, ":t") or ("terminal-" .. buf)

      table.insert(terminals, {
        bufnr = buf,
        label = string.format("[%d] %s", buf, label),
      })
    end
  end

  if #terminals == 0 then
    vim.notify("No terminal buffers found", vim.log.levels.INFO)
    return
  end

  vim.ui.select(terminals, {
    prompt = "Select a terminal buffer for this window:",
    format_item = function(item)
      return item.label
    end,
  }, function(choice)
    if not choice then return end

    vim.api.nvim_set_current_buf(choice.bufnr)
    vim.cmd("startinsert")
  end)
end, {
  desc = "Toggle a terminal",
})

-- Rename current terminal buffer
map("n", "<leader>tr", function()
  local bufnr = vim.api.nvim_get_current_buf()

  if vim.bo[bufnr].buftype ~= "terminal" then
    vim.notify("This can only be used in a terminal buffer", vim.log.levels.WARN)
    return
  end

  vim.ui.input({
    prompt = "New term buffer name: ",
  }, function(input)
    if not input or input == "" then return end

    pcall(vim.api.nvim_buf_set_name, bufnr, "term://" .. input)
    vim.notify("Terminal buffer renamed to " .. input, vim.log.levels.INFO)
  end)
end, { desc = "Rename this terminal" })

-- Create new tab
map("n", "<leader>bT", "<cmd>tabnew<CR>", { desc = "New tab" })

-- Yank the entire buffer
local function yank_entire_buffer()
  vim.cmd("%y+")
  local lines = vim.api.nvim_buf_line_count(0)
  vim.notify(("Yanked %d lines"):format(lines))
end

map("n", "<leader>by", yank_entire_buffer, {
  desc = "Yank entire buffer",
})

-- Save buffer(s)
map("n", "<leader>w", "<cmd>w<CR>", { desc = "Save the buffer" })
map("n", "<leader>W", "<cmd>wa<CR>", { desc = "Save all buffers" })

-- Toggle quickfix/location list
map("n", "<leader>oq", function()
  vim.cmd(vim.fn.getqflist({ winid = true }).winid ~= 0 and "cclose" or "copen")
end, { desc = "Quickfix list" })
map("n", "<leader>ol", function()
  if vim.fn.getloclist(0, { winid = true }).winid ~= 0 then
    vim.cmd("lclose")
  else
    -- avoid error if location list is not populated
    local ok, err = pcall(vim.cmd, "lopen")
    if not ok then vim.notify("No location list for this window", vim.log.levels.INFO) end
  end
end, { desc = "Location list" })

-- Rename symbol
vim.api.nvim_create_autocmd("LspAttach", {
  group = Config.augr,
  callback = function(args)
    local opts = { buffer = args.buf, desc = "LSP Rename Symbol" }
    map("n", "<leader>lr", vim.lsp.buf.rename, opts)
  end,
})

-- Format the entire project
local project_formatters = {
  stylua = { "stylua", "." },
  ruff = { "ruff", "format", "." },
  oxfmt = { "oxfmt", "--write", "." },
}

local project_formatting = false

local function format_entire_project()
  if project_formatting then
    return vim.notify("Project formatting already in progress", vim.log.levels.WARN)
  end

  -- Must be in a git repository to format the entire project to avoid formatting an arbitrary directory
  local root = vim.fs.root(0, ".git")
  if not root then return vim.notify("Not in a git repository", vim.log.levels.WARN) end

  local cmds = vim.tbl_filter(function(cmd)
    return vim.fn.executable(cmd[1]) == 1
  end, vim.tbl_values(project_formatters))
  if #cmds == 0 then
    return vim.notify("No project formatter available", vim.log.levels.WARN)
  end

  -- Save unsaved changes inside the project only
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if
      vim.bo[buf].modified
      and vim.bo[buf].buftype == ""
      and vim.fs.relpath(root, vim.api.nvim_buf_get_name(buf))
    then
      vim.api.nvim_buf_call(buf, function()
        vim.cmd("silent! write")
      end)
    end
  end

  project_formatting = true
  vim.notify("Formatting project: " .. root)

  local pending, failed = #cmds, 0
  for _, cmd in ipairs(cmds) do
    vim.system(
      cmd,
      { cwd = root },
      vim.schedule_wrap(function(res)
        if res.code ~= 0 then
          failed = failed + 1
          local msg = vim.trim(res.stderr ~= "" and res.stderr or res.stdout or "")
          vim.notify(cmd[1] .. " failed:\n" .. msg, vim.log.levels.ERROR)
        end
        pending = pending - 1
        if pending == 0 then
          project_formatting = false
          vim.cmd("checktime") -- reload buffers changed on disk
          if failed == 0 then vim.notify("Project formatted: " .. root) end
        end
      end)
    )
  end
end

map("n", "<leader>lF", format_entire_project, { desc = "Format the entire project" })

-- Set current file's directory as the tab's working directory
map("n", "<leader>oc", function()
  vim.cmd.tcd("%:p:h")
  vim.notify(
    "Working directory for the current tab set to " .. vim.fn.getcwd(),
    vim.log.levels.INFO
  )
end, { desc = "Set working dir (current)" })

-- Set the Git repo root as the tab's working directory
map("n", "<leader>og", function()
  local root = vim.fs.root(0, ".git")

  if not root then
    vim.notify(".git was not found", vim.log.levels.WARN)
    return
  end

  vim.cmd.tcd(vim.fn.fnameescape(root))
  vim.notify(
    "Working directory for the current tab set to " .. vim.fn.getcwd(),
    vim.log.levels.INFO
  )
end, { desc = "Set working dir (git)" })
