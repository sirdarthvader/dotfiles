-- Daily AI notes (~/notes/ai/<repo>/<day>.md, made by ~/.config/tmux/notes.sh).
-- Every prompt sent to Claude is logged there by a Claude hook; this file adds opening notes,
-- sending an entry to this window's Claude pane, the capture popup (tmux prefix v), dictation (vox), and
-- M.send / M.compose, which review.lua and tmux/ai-send.sh use to send other text to Claude.
local M = {}

local notes_sh = vim.fn.expand("~/.config/tmux/notes.sh")
local ai_sh = vim.fn.expand("~/.config/tmux/ai.sh")
M.root = vim.fn.expand("~/notes/ai")

local function warn(msg) vim.notify(msg, vim.log.levels.WARN, { title = "Notes" }) end

local function tmux(args, stdin)
  local r = vim.system(vim.list_extend({ "tmux" }, args), { stdin = stdin, text = true }):wait()
  return vim.trim(r.stdout or "")
end

-- Today's note for the repo holding dir (created if missing).
function M.path(dir)
  return vim.trim(vim.fn.system({ notes_sh, "path", dir or vim.fn.getcwd() }))
end

function M.open() vim.cmd.edit(vim.fn.fnameescape(M.path())) end

-- Today's notes in every repo.
function M.today_all()
  Snacks.picker.files({ cwd = M.root, pattern = vim.fn.fnamemodify(M.path(), ":t:r") })
end

function M.search() Snacks.picker.grep({ cwd = M.root }) end

-- Paste text into the Claude pane and press Enter (Claude's hook then logs it in today's note).
local function paste(ai, origin, text)
  vim.system({ ai_sh, "show", origin }):wait()
  tmux({ "load-buffer", "-b", "notes", "-" }, text)
  tmux({ "paste-buffer", "-p", "-d", "-b", "notes", "-t", ai })
  vim.wait(200) -- let Claude take in the paste before Enter
  tmux({ "send-keys", "-t", ai, "Enter" })
end

-- Send text to the Claude pane of the window that owns `origin` (any pane id). With no Claude pane
-- there yet, open one with the text as its first message. `port` pins a new Claude to this nvim.
-- Returns true once the text is on its way, nil with a warning otherwise.
local function send_to_claude(origin, text, port)
  if not origin then return warn("Not inside tmux") end
  local owner = tmux({ "show", "-pqv", "-t", origin, "@ai_window" })
  if owner ~= "" then origin = owner end
  local ai = tmux({ "show", "-wqv", "-t", origin, "@ai_pane" })
  if ai ~= "" and tmux({ "display", "-p", "-t", ai, "#{pane_id}" }) == ai then
    paste(ai, origin, text)
    return true
  end
  local r = vim.system({ ai_sh, "ask", origin }, { env = { AI_PROMPT = text, CLAUDE_CODE_SSE_PORT = port } }):wait()
  if r.code ~= 0 then return warn("Couldn't open a Claude pane: " .. vim.trim(r.stderr or "")) end
  return true
end
M.send = send_to_claude

-- The `## ` entry around line `lnum`: first and last line (1-based) and the text to send.
-- Logged entries ("## 14:05 · session") send their body; a hand-written heading is sent too.
local function entry_at(lnum)
  local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
  local first = lnum
  while first > 0 and not lines[first]:match("^## ") do first = first - 1 end
  if first == 0 then return end
  local last = first
  while lines[last + 1] and not lines[last + 1]:match("^## ") do last = last + 1 end
  local body = vim.trim(table.concat(lines, "\n", first + 1, last))
  local title = lines[first]:sub(4)
  if not title:match("^%d%d:%d%d") then body = vim.trim(title .. "\n" .. body) end
  return first, last, body
end

-- <leader>os: send the entry under the cursor to this window's Claude (opened if it isn't yet), and
-- take it out of the note (the hook writes it back as sent, at the bottom).
function M.send_entry()
  vim.cmd.checktime()
  local first, last, text = entry_at(vim.fn.line("."))
  if not first or text == "" then return warn("Put the cursor in a ## entry first") end
  if not vim.env.TMUX_PANE then return warn("Not inside tmux") end
  vim.api.nvim_buf_set_lines(0, first - 1, last, false, {})
  vim.cmd("silent write")
  -- claudecode.nvim's port, so a Claude opened by this send is connected to this nvim.
  local ok, claudecode = pcall(require, "claudecode")
  local port = ok and claudecode.state.port and tostring(claudecode.state.port) or nil
  if not send_to_claude(vim.env.TMUX_PANE, text, port) then
    vim.cmd("silent undo | silent write") -- not sent: put the entry back
    return
  end
  vim.defer_fn(function() vim.cmd.checktime() end, 1500)
end

-- Record with vox and insert what it heard at the cursor. In the small window: Enter = done, Esc = cancel.
function M.dictate()
  local vox = vim.fn.exepath("vox")
  if vox == "" then return warn("vox isn't on PATH") end
  vim.cmd.stopinsert()
  local win, out = vim.api.nvim_get_current_win(), vim.fn.tempname()
  local buf = vim.api.nvim_create_buf(false, true)
  local cancelled = false
  local float = vim.api.nvim_open_win(buf, true, {
    relative = "editor", row = 1, col = 2, height = 8, width = math.min(72, vim.o.columns - 6),
    border = "rounded", title = " vox · speak · Enter: done · Esc: cancel ",
  })
  local job = vim.fn.jobstart({ "sh", "-c", '"$0" --stdout > "$1"', vox, out }, {
    term = true,
    on_exit = function(_, code)
      vim.schedule(function()
        pcall(vim.api.nvim_win_close, float, true)
        pcall(vim.api.nvim_buf_delete, buf, { force = true })
        vim.api.nvim_set_current_win(win)
        local text = vim.trim(table.concat(vim.fn.readfile(out), " "))
        os.remove(out)
        if cancelled then
          -- nothing to insert
        elseif code ~= 0 or text == "" then
          warn("vox heard nothing")
        else
          if vim.api.nvim_get_current_line():match("%S") then text = " " .. text end
          vim.api.nvim_put({ text }, "c", true, true)
        end
        vim.cmd("startinsert!")
      end)
    end,
  })
  vim.keymap.set("t", "<Esc>", function()
    cancelled = true
    vim.fn.jobstop(job)
  end, { buffer = buf, desc = "Cancel dictation" })
  -- Keys only reach vox in Terminal mode. Called from Insert mode (Ctrl+d in the popup), the stopinsert
  -- above only lands once this mapping returns and would cancel a startinsert made here, leaving the
  -- window in Normal mode where Enter does nothing. So enter Terminal mode on the next tick.
  vim.schedule(function()
    if vim.api.nvim_win_is_valid(float) then
      vim.api.nvim_set_current_win(float)
      vim.cmd.startinsert()
    end
  end)
end

-- The tmux popup (prefix v, via `notes.sh capture <pane>`): an empty entry, in insert mode so dictated
-- words go in as text. <C-s> sends it to the Claude pane of the window it was opened from (opening one if needed). Closing it
-- any other way keeps a non-empty entry in today's note, marked "not sent".
function M.capture()
  local origin = vim.env.NOTE_ORIGIN
  local buf = vim.api.nvim_get_current_buf()
  vim.bo[buf].buftype, vim.bo[buf].filetype = "nofile", "markdown"
  -- This nvim is a throwaway: don't let it overwrite the project's saved session (<leader>qs).
  pcall(function() require("persistence").stop() end)
  local function body() return vim.trim(table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), "\n")) end
  local handled = false

  local function keep()
    if handled or body() == "" then return end
    handled = true
    local env = origin and { TMUX_PANE = origin } or nil
    vim.system({ notes_sh, "log", vim.fn.getcwd(), body(), "not sent" }, { env = env }):wait()
  end

  local function send()
    if body() == "" then return warn("Nothing to send yet") end
    if not send_to_claude(origin, body()) then return end
    handled = true
    vim.cmd("qall!")
  end

  local o = { buffer = buf }
  vim.keymap.set({ "n", "i" }, "<C-s>", send, vim.tbl_extend("force", o, { desc = "Send to Claude" }))
  vim.keymap.set({ "n", "i" }, "<C-d>", M.dictate, vim.tbl_extend("force", o, { desc = "Dictate (vox)" }))
  vim.keymap.set("n", "q", "<cmd>qall!<cr>", vim.tbl_extend("force", o, { desc = "Keep as not sent and close" }))
  vim.api.nvim_create_autocmd("VimLeavePre", { callback = keep })
  vim.wo.winbar = " " .. vim.fn.fnamemodify(M.path(), ":h:t") .. " · Ctrl+s send · Ctrl+d dictate · Esc q keep"
  vim.cmd.startinsert()
end

-- A popup editor opened by tmux/ai-send.sh (via `notes.sh compose`) on a file it filled in: a test's output,
-- failing CI logs, a failed commit. Line 1 is left empty for your words (type, or Ctrl+d to dictate);
-- Ctrl+s sends it all to the Claude of the window NOTE_ORIGIN belongs to; Esc q closes without sending.
function M.compose()
  local origin = vim.env.NOTE_ORIGIN
  local buf = vim.api.nvim_get_current_buf()
  vim.bo[buf].buftype, vim.bo[buf].filetype = "nofile", "markdown"
  vim.b[buf].completion = false
  pcall(function() require("persistence").stop() end)
  local function body() return vim.trim(table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), "\n")) end

  local function send()
    if body() == "" then return warn("Nothing to send") end
    if not send_to_claude(origin, body()) then return end
    vim.cmd("qall!")
  end

  local o = { buffer = buf }
  vim.keymap.set({ "n", "i" }, "<C-s>", send, vim.tbl_extend("force", o, { desc = "Send to Claude" }))
  vim.keymap.set({ "n", "i" }, "<C-d>", M.dictate, vim.tbl_extend("force", o, { desc = "Dictate (vox)" }))
  vim.keymap.set("n", "q", "<cmd>qall!<cr>", vim.tbl_extend("force", o, { desc = "Close without sending" }))
  vim.wo.winbar = " " .. (vim.env.NOTE_TITLE or "send to Claude") .. " · line 1: your words · Ctrl+s send · Ctrl+d dictate · Esc q cancel"
  vim.api.nvim_win_set_cursor(0, { 1, 0 })
  vim.cmd.startinsert()
end

return M
