-- Review notes: mark up Claude's changes line by line while you read the diff, then send every note
-- to this window's Claude as one message. Keys (config/keymaps.lua): <leader>ar add or edit a note on
-- the line or selection, <leader>al list them, <leader>aR send them all. :ReviewNotesClear deletes them.
-- Notes work in any file of a git repo and on both sides of a diffview. They are kept per worktree in
-- stdpath("state")/review-notes/ (never in the repo) until they are sent.
local M = {}

local ns = vim.api.nvim_create_namespace("review_notes")
local store_dir = vim.fn.stdpath("state") .. "/review-notes"
local cache = {} -- git root -> { next = <id>, notes = { note, ... } }
-- note = { id, path (from the git root), side ("new" | "old"), rev (old side only), lnum, end_lnum,
--          code (up to 3 lines as they were), text }

local function warn(msg) vim.notify(msg, vim.log.levels.WARN, { title = "Review notes" }) end

local function realpath(p) return vim.uv.fs_realpath(p) or p end

local function store_file(root) return store_dir .. "/" .. (root:gsub("[/:]", "%%")) .. ".json" end

local function load(root)
  if cache[root] then return cache[root] end
  local data = { next = 1, notes = {} }
  local f = io.open(store_file(root), "r")
  if f then
    local ok, decoded = pcall(vim.json.decode, f:read("*a"))
    f:close()
    if ok and type(decoded) == "table" and type(decoded.notes) == "table" then data = decoded end
  end
  cache[root] = data
  return data
end

local function save(root)
  local data = cache[root]
  if #data.notes == 0 then
    data.next = 1
    os.remove(store_file(root))
    return
  end
  vim.fn.mkdir(store_dir, "p")
  local f = assert(io.open(store_file(root), "w"))
  f:write(vim.json.encode(data))
  f:close()
end

-- Where a buffer's lines live: { root, path, side, rev, real }, or nil when notes can't go there.
-- A diffview buffer (diffview://...) is one side of the diff: "old" on the left, "new" on the right.
local function where(buf)
  local name = vim.api.nvim_buf_get_name(buf)
  if name:match("^diffview://") then
    local ok, lib = pcall(require, "diffview.lib")
    local view = ok and lib.get_current_view() or nil
    local layout = view and view.cur_layout
    if not layout then return end
    for _, w in ipairs(layout.windows or {}) do
      local file = w.file
      if file and file.bufnr == buf then
        local old = w == layout.a
        local rev = file.rev and (file.rev.commit and file.rev.commit:sub(1, 11) or file.rev.stage and (":" .. file.rev.stage))
        return {
          root = realpath(file.adapter.ctx.toplevel),
          path = file.path,
          side = old and "old" or "new",
          rev = old and rev or nil,
          real = false,
        }
      end
    end
    return
  end
  if name == "" or vim.bo[buf].buftype ~= "" then return end
  name = realpath(name)
  local root = vim.fs.root(name, ".git")
  if not root then return end
  root = realpath(root)
  return { root = root, path = name:sub(#root + 2), side = "new", real = true }
end

local function matches(note, info)
  return note.path == info.path and note.side == info.side and (info.side == "new" or note.rev == info.rev)
end

-- Draw the notes of a buffer: a mark in the sign column and the note at the end of its first line.
local function render(buf)
  if not vim.api.nvim_buf_is_valid(buf) or not vim.api.nvim_buf_is_loaded(buf) then return end
  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
  local info = where(buf)
  if not info then return end
  local count = vim.api.nvim_buf_line_count(buf)
  for _, n in ipairs(load(info.root).notes) do
    if matches(n, info) then
      local label = vim.trim((n.text:gsub("%s+", " ")))
      if vim.fn.strchars(label) > 60 then label = vim.fn.strcharpart(label, 0, 59) .. "…" end
      local range = n.end_lnum > n.lnum and ("lines %d-%d: "):format(n.lnum, n.end_lnum) or ""
      vim.api.nvim_buf_set_extmark(buf, ns, math.min(n.lnum, count) - 1, 0, {
        id = n.id,
        sign_text = "▍",
        sign_hl_group = "ReviewNoteSign",
        virt_text = { { "  ◂ " .. range .. label, "ReviewNoteText" } },
        virt_text_pos = "eol",
        priority = 200,
      })
    end
  end
end

local function render_root(root)
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    local info = vim.api.nvim_buf_is_loaded(buf) and where(buf)
    if info and info.root == root then render(buf) end
  end
end

-- Notes follow your own edits: read their marks back from the file buffers (not diffview's copies).
local function sync(root)
  local data = cache[root]
  if not data then return end
  local by_id = {}
  for _, n in ipairs(data.notes) do by_id[n.id] = n end
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    local info = vim.api.nvim_buf_is_loaded(buf) and where(buf)
    if info and info.real and info.root == root then
      for _, m in ipairs(vim.api.nvim_buf_get_extmarks(buf, ns, 0, -1, {})) do
        local n = by_id[m[1]]
        if n and matches(n, info) then
          n.end_lnum = m[2] + 1 + (n.end_lnum - n.lnum)
          n.lnum = m[2] + 1
        end
      end
    end
  end
end

-- The repo to list or send: the current buffer's, else the one nvim was started in.
local function current_root()
  local info = where(vim.api.nvim_get_current_buf())
  if info then return info.root end
  local root = vim.fs.root(realpath(vim.fn.getcwd()), ".git")
  return root and realpath(root)
end

local function sorted(notes)
  local list = vim.deepcopy(notes)
  table.sort(list, function(a, b)
    if a.path ~= b.path then return a.path < b.path end
    if a.side ~= b.side then return a.side == "new" end
    return a.lnum < b.lnum
  end)
  return list
end

-- <leader>ar: add a note on lines l1..l2, or edit the note already there. A small box opens under the
-- cursor in insert mode: type or dictate (Ctrl+d). Esc (or closing it any way) keeps it; empty deletes it.
function M.edit(l1, l2)
  local buf = vim.api.nvim_get_current_buf()
  local info = where(buf)
  if not info then return warn("Review notes go on a file in a git repo, or on either side of a diff view") end
  if l1 > l2 then l1, l2 = l2, l1 end
  local data = load(info.root)
  sync(info.root)
  local note
  for _, n in ipairs(data.notes) do
    if matches(n, info) and n.lnum <= l1 and l1 <= n.end_lnum then
      note = n
      break
    end
  end
  local first, last = note and note.lnum or l1, note and note.end_lnum or l2

  local fbuf = vim.api.nvim_create_buf(false, true)
  vim.b[fbuf].completion = false
  if note then vim.api.nvim_buf_set_lines(fbuf, 0, -1, false, vim.split(note.text, "\n")) end
  local place = vim.fn.fnamemodify(info.path, ":t") .. ":" .. first .. (last > first and ("-" .. last) or "")
  local win = vim.api.nvim_open_win(fbuf, true, {
    relative = "cursor",
    row = 1,
    col = 0,
    width = math.max(20, math.min(64, vim.o.columns - 6)),
    height = 4,
    style = "minimal",
    border = "rounded",
    title = " Note · " .. place .. (info.side == "old" and " (old version) " or " "),
    footer = " Ctrl+d dictate · Esc keep · empty deletes ",
    footer_pos = "right",
  })
  vim.wo[win].wrap, vim.wo[win].linebreak = true, true

  local done = false
  local function finish()
    if done then return end
    done = true
    local text = vim.trim(table.concat(vim.api.nvim_buf_get_lines(fbuf, 0, -1, false), "\n"))
    sync(info.root)
    if note and text == "" then
      for i, n in ipairs(data.notes) do
        if n.id == note.id then table.remove(data.notes, i) break end
      end
    elseif note then
      note.text = text
    elseif text ~= "" then
      local code = vim.api.nvim_buf_get_lines(buf, l1 - 1, math.min(l2, l1 + 2), false)
      table.insert(data.notes, {
        id = data.next or 1, path = info.path, side = info.side, rev = info.rev,
        lnum = l1, end_lnum = l2, code = code, text = text,
      })
      data.next = (data.next or 1) + 1
    end
    save(info.root)
    render_root(info.root)
    vim.schedule(function() pcall(vim.api.nvim_buf_delete, fbuf, { force = true }) end)
  end
  local function close()
    finish()
    if vim.api.nvim_win_is_valid(win) then vim.api.nvim_win_close(win, true) end
    vim.cmd.stopinsert()
  end

  local o = { buffer = fbuf, nowait = true }
  vim.keymap.set({ "n", "i" }, "<Esc>", close, vim.tbl_extend("force", o, { desc = "Keep the note" }))
  vim.keymap.set({ "n", "i" }, "<C-s>", close, vim.tbl_extend("force", o, { desc = "Keep the note" }))
  vim.keymap.set("n", "q", close, vim.tbl_extend("force", o, { desc = "Keep the note" }))
  vim.keymap.set({ "n", "i" }, "<C-d>", function() require("config.notes").dictate() end,
    vim.tbl_extend("force", o, { desc = "Dictate (vox)" }))
  vim.api.nvim_create_autocmd("WinClosed", { pattern = tostring(win), once = true, callback = finish })
  vim.cmd.startinsert({ bang = note ~= nil })
end

-- The message <leader>aR sends: each note's place, the code there, then the note.
function M.message(notes)
  local out = {
    ("Review notes on your changes (%d). For each: the place, the code there, then what to change."):format(#notes),
  }
  for i, n in ipairs(sorted(notes)) do
    local place = n.path .. ":" .. n.lnum .. (n.end_lnum > n.lnum and ("-" .. n.end_lnum) or "")
    if n.side == "old" then place = place .. " (old version, before the change)" end
    out[#out + 1] = ""
    out[#out + 1] = ("%d. %s"):format(i, place)
    for _, l in ipairs(n.code or {}) do out[#out + 1] = "   > " .. vim.trim(l) end
    if n.end_lnum - n.lnum + 1 > #(n.code or {}) then out[#out + 1] = "   > …" end
    for _, l in ipairs(vim.split(n.text, "\n")) do out[#out + 1] = "   " .. l end
  end
  return table.concat(out, "\n")
end

-- <leader>aR: send every note of this repo to this window's Claude (opened if needed), then clear them.
function M.send()
  local root = current_root()
  if not root then return warn("Not in a git repo") end
  local data = load(root)
  sync(root)
  if #data.notes == 0 then return warn("No review notes in " .. vim.fs.basename(root)) end
  local ok, claudecode = pcall(require, "claudecode")
  local port = ok and claudecode.state.port and tostring(claudecode.state.port) or nil
  local n = #data.notes
  if not require("config.notes").send(vim.env.TMUX_PANE, M.message(data.notes), port) then return end
  data.notes = {}
  save(root)
  render_root(root)
  vim.notify(("Sent %d review note%s to Claude"):format(n, n == 1 and "" or "s"), vim.log.levels.INFO, { title = "Review notes" })
end

-- <leader>al: every note of this repo in the quickfix list (Enter jumps to it).
function M.list()
  local root = current_root()
  if not root then return warn("Not in a git repo") end
  local data = load(root)
  sync(root)
  if #data.notes == 0 then return warn("No review notes in " .. vim.fs.basename(root)) end
  local items = {}
  for _, n in ipairs(sorted(data.notes)) do
    items[#items + 1] = {
      filename = root .. "/" .. n.path,
      lnum = n.lnum,
      end_lnum = n.end_lnum,
      text = (n.side == "old" and "[old version] " or "") .. (n.text:gsub("%s+", " ")),
    }
  end
  vim.fn.setqflist({}, " ", { title = "Review notes", items = items })
  vim.cmd("botright copen")
end

-- :ReviewNotesClear: delete this repo's notes without sending them.
function M.clear()
  local root = current_root()
  if not root then return warn("Not in a git repo") end
  local data = load(root)
  if #data.notes == 0 then return warn("No review notes in " .. vim.fs.basename(root)) end
  local ask = ("Delete all %d review notes in %s?"):format(#data.notes, vim.fs.basename(root))
  if vim.fn.confirm(ask, "&Yes\n&No", 2) ~= 1 then return end
  data.notes = {}
  save(root)
  render_root(root)
end

function M.setup()
  local function colors()
    vim.api.nvim_set_hl(0, "ReviewNoteSign", { fg = "#f94dff", default = true })
    vim.api.nvim_set_hl(0, "ReviewNoteText", { fg = "#c58cd1", italic = true, default = true })
  end
  colors()
  local group = vim.api.nvim_create_augroup("review_notes", { clear = true })
  vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = colors })
  -- Draw notes when a buffer is shown, and again after it is reloaded from disk (a reload loses marks).
  vim.api.nvim_create_autocmd({ "BufWinEnter", "BufReadPost", "FileChangedShellPost" }, {
    group = group,
    callback = function(ev) render(ev.buf) end,
  })
  vim.api.nvim_create_autocmd("User", {
    group = group,
    pattern = { "DiffviewDiffBufWinEnter", "DiffviewViewPostLayout" },
    callback = function()
      vim.schedule(function()
        for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do render(vim.api.nvim_win_get_buf(win)) end
      end)
    end,
  })
  vim.api.nvim_create_autocmd("BufWritePost", {
    group = group,
    callback = function(ev)
      local info = where(ev.buf)
      if info and cache[info.root] and #cache[info.root].notes > 0 then
        sync(info.root)
        save(info.root)
      end
    end,
  })
  vim.api.nvim_create_user_command("ReviewNotesClear", M.clear, { desc = "Delete this repo's review notes" })
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do render(buf) end
end

return M
