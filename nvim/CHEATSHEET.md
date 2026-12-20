# Dev Cheat Sheet (Ghostty + tmux + Neovim/LazyVim + lazygit)

`<Space>` is the **leader** key. `<C-x>` means Ctrl+x, `<A-x>` means Alt/Option+x (left Option key), `<S-x>` means Shift+x.

> Lost? Press `<Space>` and wait: a popup lists every shortcut. `<Space>sk` searches all keymaps.

## Start here: the essentials

Learn sections A–D first, then **Power moves** below; the rest of this file can wait. `<C-a>` is the tmux key: press it, let go, then press the next key.

**A. Start your day**

| Do this                               | Keys                         |
| ------------------------------------- | ---------------------------- |
| Open a project                        | `t` in a shell, or `<C-a> f` |
| Switch to another open project        | `<C-a> s`                    |
| Go to window 1 code / 2 run / 3 shell | `<C-a> 1` / `2` / `3`        |

**B. Write code**

| Do this                        | Keys                             |
| ------------------------------ | -------------------------------- |
| Find a file                    | `<Space><Space>`                 |
| Search text across the project | `<Space>/`                       |
| File tree                      | `<Space>e`                       |
| Run a quick command            | `` Ctrl+` `` (same key hides it) |

**C. Ask Claude (replaces Copilot Chat)**

| Do this                               | Keys                          |
| ------------------------------------- | ----------------------------- |
| Open or hide Claude next to your code | `<Space>aa`                   |
| Move between your code and Claude     | `<C-h>` / `<C-l>`             |
| Give it the selected lines            | select, then `<Space>av`      |
| Give it the whole file                | `<Space>af`                   |
| Give it a folder                      | in the file tree, `<Space>ac` |
| Paste a screenshot                    | `<C-v>` inside Claude         |
| Attach any file while typing          | type `@` in Claude            |
| Write or dictate a prompt in a popup  | `<C-a> v`, then `Ctrl+s`      |
| See today's prompts for this repo     | `<Space>oo`                   |

**D. When Claude edits your code**

| Do this                        | Keys                         |
| ------------------------------ | ---------------------------- |
| Accept / reject its change     | `<Space>ay` / `<Space>an`    |
| Review everything that changed | `<Space>gv` (again to close) |
| Note on a line, send all notes | `<Space>ar`, then `<Space>aR` |
| Send a failing command to Claude | `<C-a> y`                  |
| Commit                         | `<Space>gg` (lazygit)        |

**E. Later, when you're comfortable**

| Situation                             | Keys                                               |
| ------------------------------------- | -------------------------------------------------- |
| Big task, give Claude the full screen | `<Space>aw` (again to put it back)                 |
| Second task in parallel               | `wt my-task -p "what to do"` in a shell (`wtls` lists, `wtrm my-task` when done) |
| Reading a markdown doc                | just open it; it renders by itself                 |
| Starting a fresh Claude task          | `/clear` in Claude (watch `ctx %` at the bottom)   |

## Power moves: hop, move, copy, replace

The four things you do all day, fastest keys first.

**1. Hop between projects** (dotfiles → customer-console → another repo)

| I want to…                          | Keys                                         |
| ----------------------------------- | -------------------------------------------- |
| Jump to any project, open or not    | `<C-a> f`, type 3–4 letters (`cus`), `Enter` |
| Flip between the last two projects  | `<C-a> S` (again to flip back)               |
| Pick from all open projects         | `<C-a> s`, then the number shown next to one |
| Go back to the window I was just in | `<C-a> Space`                                |
| See which project's Claude needs me | `● name` at the bottom right                 |
| See every Claude and jump to one    | `<C-a> b` (agent board)                      |
| Find and resume an old conversation | `<C-a> R` (Claude history)                   |

Hopping never closes anything: each project keeps its own nvim, dev server and Claude, as you left them.

**2. Move around a file**

The small numbers on the left are **distances from your line**. Read one, type it, then `j` (down) or `k` (up).

| I want to…                              | Keys                                           |
| --------------------------------------- | ---------------------------------------------- |
| Go to a line I can see                  | `7j` / `7k` (7 = the number next to it)        |
| Jump to any spot I can see              | `s`, type 2 letters from there, then its label |
| Next / previous block (blank-line gap)  | `}` / `{`                                      |
| Next / previous function                | `]f` / `[f`                                    |
| Next / previous use of this word        | `]]` / `[[` (code files)                       |
| Go back to where I was                  | `<C-o>` (forward again: `<C-i>`)               |
| Go back to my last edit                 | `g;`                                           |
| Put my line in the middle of the screen | `zz`                                           |

**3. Copy, duplicate and shift lines**

| I want to…                               | Keys                                            |
| ---------------------------------------- | ----------------------------------------------- |
| Copy this line / 3 lines                 | `yy` / `3yy`                                    |
| Duplicate this line below                | `yyp`                                           |
| Copy the whole block (to the blank line) | `yap`                                           |
| Duplicate the whole block                | `yapP`                                          |
| Copy a whole function / the whole file   | `yaf` / `yag`                                   |
| Shift this line down / up                | `<A-j>` / `<A-k>` (works in insert mode too)    |
| Shift it 3 lines                         | `3<A-j>` / `3<A-k>`                             |
| Shift a whole block                      | `vap` (or `V` + `j`), then `<A-j>` / `<A-k>`    |
| Indent a block                           | `V` + `j`, then `>` (stays selected: `>` again) |
| Add an empty line below / above          | `]<Space>` / `[<Space>` (stays in Normal mode)  |
| Paste something I copied earlier         | `p`, then `[y` until it's the right one         |

Everything you copy also lands on the macOS clipboard, so `Cmd+V` works in other apps.

**4. Replace a word everywhere**

| I want to…                                | Keys                                                                |
| ----------------------------------------- | ------------------------------------------------------------------- |
| Rename a variable or function (all files) | `<Space>cr` on it, type the new name, `Enter`                       |
| Replace a word in this file               | `*` on it, then `:%s//new/g`, `Enter`                               |
| Replace them one by one, choosing         | `*`, `cgn`, type, `Esc`; then `.` = next one, `n` = skip            |
| Replace only in some lines                | `V` + `j` to select, then `:s/old/new/g`                            |
| Replace across the whole project          | `viw` on the word, `<Space>sr`, type the new text, `\` `r` to apply |

- `:%s//new/g`: an empty first part reuses the word `*` found. The file shows the result live as you type.
- `<Space>cr` understands code: it updates imports and skips strings that only look the same. Use `:%s` for plain text.
- `<Space>sr` starts limited to files like this one (`*.ts`). Clear its files box to search everything.

> **Formula:** `[count] verb object`. `d3j` deletes 4 lines, `y2ap` copies 2 blocks, `ci"` changes the text inside quotes. Section 4 lists every verb and object.

## 0. Daily workflow

1. Open Ghostty: you land in tmux automatically (your last session, or a new one called `main`).
2. `<C-a> f` (or `t` in a shell): pick a project. The first time, this creates a session named after the repo with three windows:
   - `1 code`: nvim, already open
   - `2 run`: `pnpm dev`, `pnpm jest --watch`, builds
   - `3 shell`: one-off commands (`pnpm i`, `pc`, `gcnb`...)
3. Code in nvim. Check the server or tests with `<C-a> 2`, and come back with `<C-a> Space`.
   - Need AI? `<Space>aa` opens Claude on the right. Select code + `<Space>av` to hand it over, `<C-.>` to type, `<C-h>` back. Hide it with `<Space>aa` again (see section 14).
4. Commit: `<Space>gg` in nvim (or `<C-a> g` from any window) opens lazygit; `q` returns.
5. Another repo: `<C-a> f` again. `<C-a> S` toggles between the last two projects.
6. End of day: just close Ghostty. Everything keeps running. tmux saves the layout every 15 min, so it also survives a reboot (then press `<Space>qs` in nvim to reopen your files).

**Rules:** no Ghostty tabs or splits (tmux does that). Don't quit nvim to run a command; switch tmux window instead. Files go in nvim splits; processes go in tmux windows.

## 1. Modes

| Key                 | Mode                                                   |
| ------------------- | ------------------------------------------------------ |
| `Esc`               | Back to **Normal** mode (also clears search highlight) |
| `i` / `a`           | Insert before / after cursor                           |
| `I` / `A`           | Insert at start / end of line                          |
| `o` / `O`           | New line below / above, in insert mode                 |
| `v` / `V` / `<C-v>` | Visual: characters / lines / block (columns)           |
| `:`                 | Command line                                           |

## 2. Survival

| Key                 | Action                                          |
| ------------------- | ----------------------------------------------- |
| `<C-s>`             | Save (works in any mode)                        |
| `:w` / `:q` / `:wq` | Save / close window / save and close            |
| `:q!`               | Close without saving                            |
| `<Space>qq`         | Quit everything                                 |
| `u` / `<C-r>`       | Undo / redo                                     |
| `<Space>su`         | Undo tree (browse every past state)             |
| `.`                 | Repeat last change (the most useful key in Vim) |

## 3. Moving around

| Key                   | Action                                                                     |
| --------------------- | -------------------------------------------------------------------------- |
| `h j k l`             | Left, down, up, right                                                      |
| `5j` / `5k`           | 5 lines down / up (the numbers on the left are distances)                  |
| `w` / `b` / `e`       | Next word / previous word / end of word                                    |
| `0` / `^` / `$`       | Line start / first non-blank / line end                                    |
| `gg` / `G` / `42G`    | Top / bottom / line 42                                                     |
| `<C-d>` / `<C-u>`     | Half page down / up                                                        |
| `%`                   | Jump to matching bracket                                                   |
| `{` / `}`             | Previous / next paragraph or block                                         |
| `]f` / `[f`           | Next / previous function start (`]c` / `[c` class)                         |
| `]]` / `[[`           | Next / previous use of the word under the cursor (LSP)                     |
| `zz`                  | Scroll so the cursor line is in the middle                                 |
| `g;`                  | Jump to your last edit (again for the one before)                          |
| `f<char>` / `t<char>` | Jump to / just before next `<char>` on the line (`;` repeats)              |
| `s`                   | **Flash**: type 2 letters, then the label shown to jump anywhere on screen |
| `S`                   | Flash Treesitter: select a whole function/block                            |
| `<C-o>` / `<C-i>`     | Jump back / forward (works across files)                                   |
| `ma` / `` `a ``       | Set mark `a` / jump to mark `a`                                            |

## 4. Editing: operator + motion

Vim edits are **verb + object**. Learn a few of each and combine them.

| Verb        |                          | Object         |                            |
| ----------- | ------------------------ | -------------- | -------------------------- |
| `d`         | delete                   | `w`            | word                       |
| `c`         | change (delete + insert) | `iw` / `aw`    | inner / around word        |
| `y`         | yank (copy)              | `i"` / `a"`    | inside / around quotes     |
| `>` / `<`   | indent / dedent          | `i(` `i{` `i[` | inside brackets            |
| `gc`        | comment                  | `it`           | inside HTML/JSX tag        |
| `gU` / `gu` | upper / lower case       | `if` / `af`    | inside / around function   |
|             |                          | `ic` / `ac`    | inside / around class      |
|             |                          | `ia`           | argument                   |
|             |                          | `ip` / `ap`    | block / block + blank line |
|             |                          | `ag`           | whole file                 |

Examples: `ciw` change word, `di"` delete inside quotes, `yaf` copy whole function, `yap` copy block, `gcc` toggle comment on line, `dd` delete line, `yy` copy line, `yyp` duplicate line, `>>` indent line.

| Key                     | Action                                                                 |
| ----------------------- | ---------------------------------------------------------------------- |
| `p` / `P`               | Paste after / before                                                   |
| `[y` / `]y`             | After pasting: cycle through older yanks (yanky)                       |
| `<Space>p`              | Yank history picker                                                    |
| `x`                     | Delete character                                                       |
| `r<char>`               | Replace one character                                                  |
| `J`                     | Join line below onto this one                                          |
| `<A-j>` / `<A-k>`       | Move line/selection down / up (left Option key; `3<A-j>` moves 3)      |
| `]<Space>` / `[<Space>` | Add an empty line below / above, without leaving Normal mode           |
| `<C-a>` / `<C-x>`       | Increment / decrement number, bool, date (in tmux press `<C-a>` twice) |
| `gco` / `gcO`           | Add comment below / above                                              |

## 5. Search and replace

| Key                              | Action                                                          |
| -------------------------------- | --------------------------------------------------------------- |
| `/text` / `?text`                | Search forward / backward, then `n` / `N`                       |
| `*`                              | Search word under cursor                                        |
| `:%s/old/new/g`                  | Replace in whole file (add `c` at the end to confirm each)      |
| `*` then `:%s//new/g`            | Replace the word under the cursor (empty pattern = last search) |
| `*` then `cgn`, then `.` `.` `.` | Change next match, repeat for each next match                   |
| `<Space>sr`                      | Search and replace across the project (grug-far)                |

## 6. Finding files and text

| Key              | Action                                                                                          |
| ---------------- | ----------------------------------------------------------------------------------------------- |
| `<Space><Space>` | Find files (git/monorepo root, incl. dotfiles)                                                  |
| `<Space>fP`      | Find files in the current package (nearest `package.json`)                                      |
| `<Space>fi`      | Find files incl. gitignored ones (`.env.local`); still skips `node_modules`/`dist`/build output |
| `<Space>fd`      | Find a folder, reveal it in Neo-tree                                                            |
| `<Space>/`       | Grep text in project                                                                            |
| `<Space>,`       | Open buffers                                                                                    |
| `<Space>fr`      | Recent files                                                                                    |
| `<Space>fc`      | Find a Neovim config file                                                                       |
| `<Space>sw`      | Grep word under cursor (or visual selection)                                                    |
| `<Space>sb`      | Search lines in current file                                                                    |
| `<Space>sR`      | Resume last picker                                                                              |
| `<Space>sh`      | Search help pages                                                                               |

**Inside a picker:**

| Key               | Action                              |
| ----------------- | ----------------------------------- |
| `<C-j>` / `<C-k>` | Move down / up                      |
| `Enter`           | Open                                |
| `<C-v>` / `<C-s>` | Open in vertical / horizontal split |
| `<C-t>`           | Open in new tab                     |
| `<Tab>`           | Select multiple                     |
| `<C-q>`           | Send results to quickfix list       |
| `<A-h>` / `<A-i>` | Toggle hidden / gitignored files    |
| `Esc`             | Close                               |

## 7. File explorer (Neo-tree)

| Key                       | Action                              |
| ------------------------- | ----------------------------------- |
| `<Space>e`                | Toggle explorer (project root)      |
| `<Space>E`                | Toggle explorer (current directory) |
| `<Space>ge` / `<Space>be` | Git status view / open buffers view |

**Inside the tree:**

| Key               | Action                                                     |
| ----------------- | ---------------------------------------------------------- |
| `l` / `Enter`     | Open file / expand folder                                  |
| `h`               | Collapse folder                                            |
| `<C-Enter>`       | Open file **and close the tree** (custom)                  |
| `Esc` / `q`       | Close the tree (custom `Esc`)                              |
| `s` / `S` / `t`   | Open in vertical split / horizontal split / tab            |
| `a` / `A`         | New file / new folder (end name with `/` to make a folder) |
| `r` / `d`         | Rename / delete                                            |
| `c` / `m`         | Copy / move                                                |
| `y` / `x` / `p`   | Copy / cut / paste files                                   |
| `Y`               | Copy path to clipboard                                     |
| `O`               | Open with macOS default app                                |
| `P`               | Preview file                                               |
| `H`               | Hide / show dimmed items (gitignored, `node_modules` …)    |
| `/`               | Filter (to find things, `<Space><Space>` / `<Space>fd`)    |
| `.` / `Backspace` | Make folder the root / go up                               |
| `?`               | Show all tree keys                                         |

## 8. Buffers (open files, shown as tabs at the top)

| Key               | Action                  |
| ----------------- | ----------------------- |
| `<S-h>` / `<S-l>` | Previous / next buffer  |
| `<Space>bb`       | Toggle to last buffer   |
| `<Space>bj`       | Pick a buffer by letter |
| `<Space>bd`       | Close buffer            |
| `<Space>bo`       | Close all other buffers |
| `<Space>bp`       | Pin buffer              |

## 9. Splits (windows)

**Create**

| Key                      | Action                                           |
| ------------------------ | ------------------------------------------------ |
| `<Space>\|`              | Split right (vertical)                           |
| `<Space>-`               | Split below (horizontal)                         |
| `:vsp file` / `:sp file` | Open a file in a new vertical / horizontal split |
| `<C-v>` / `<C-s>`        | From a picker: open in split                     |
| `s` / `S`                | From Neo-tree: open in split                     |

**Move between**

| Key                             | Action                                              |
| ------------------------------- | --------------------------------------------------- |
| `<C-h>` `<C-j>` `<C-k>` `<C-l>` | Go to left / down / up / right split (or tmux pane) |
| `<C-w>w`                        | Cycle through splits                                |
| `<C-w>p`                        | Go to previous split                                |

**Resize and arrange**

| Key                      | Action                                        |
| ------------------------ | --------------------------------------------- |
| `<C-Left>` / `<C-Right>` | Narrower / wider                              |
| `<C-Up>` / `<C-Down>`    | Taller / shorter                              |
| `<C-w>=`                 | Make all splits equal                         |
| `<Space>wm`              | Zoom current split (toggle)                   |
| `<C-w>x`                 | Swap with next split                          |
| `<C-w>H` `J` `K` `L`     | Move split to far left / bottom / top / right |
| `<C-w>T`                 | Move split into its own tab                   |

**Close**

| Key                     | Action                 |
| ----------------------- | ---------------------- |
| `<Space>wd` or `<C-w>q` | Close current split    |
| `<C-w>o`                | Close all other splits |

> `<Space>w` + key is the same as `<C-w>` + key.

**Tabs** (a tab holds a whole split layout): `<Space><Tab><Tab>` new, `<Space><Tab>]` / `[` next / prev, `<Space><Tab>d` close.

## 10. Code (LSP)

| Key                     | Action                                           |
| ----------------------- | ------------------------------------------------ |
| `gd`                    | Go to definition                                 |
| `gr`                    | References                                       |
| `gI` / `gy`             | Implementation / type definition                 |
| `gD`                    | (TS) Go to source definition                     |
| `gR`                    | (TS) References to this file                     |
| `K`                     | Hover docs (press again to enter the popup)      |
| `gK` / `<C-k>` (insert) | Signature help                                   |
| `<Space>ca`             | Code action (quick fix)                          |
| `<Space>cr`             | Rename symbol everywhere                         |
| `<Space>cR`             | Rename file (updates imports)                    |
| `<Space>cf`             | Format file or selection                         |
| `<Space>co`             | Organize imports                                 |
| `<Space>cM`             | (TS) Add missing imports                         |
| `<Space>cD`             | (TS) Fix all diagnostics                         |
| `<Space>cs`             | Symbols outline                                  |
| `<Space>ss`             | Jump to symbol in file                           |
| `<Space>cp`             | Markdown preview in the browser (in `.md` files) |
| `<Space>um`             | Toggle in-editor markdown rendering              |

**Reading markdown in nvim:** `.md` files render in place: headings, tables, checkboxes, callouts, code blocks, and (in Ghostty) images and ` ```mermaid ` diagrams drawn inline. The line under the cursor shows raw text, and insert mode shows it all raw for editing. For long docs: `<Space>uz` zen mode, `<Space>us` to hide spell-check squiggles.

**Completion (insert mode):** `<C-n>` / `<C-p>` move, `Enter` accept, `<C-space>` open menu, `<C-e>` close. Copilot ghost text: `Tab` to accept.

**Java (jdtls):** the first open of a project takes a minute while it imports Maven/Gradle. jdtls runs on JDK 25 and the project builds on JDK 21, both from mise (see `lua/plugins/java.lua`).

| Key                         | Action                                                    |
| --------------------------- | --------------------------------------------------------- |
| `<Space>dc`                 | Run/debug: pick a `main` class (or attach on :5005)       |
| `<Space>db`                 | Toggle breakpoint                                         |
| `<Space>tt` / `<Space>tr`   | Run tests in class / nearest test method                  |
| `<Space>tT`                 | Pick a test to run                                        |
| `<Space>cxv` / `<Space>cxc` | Extract variable / constant (`<Space>cxm` visual: method) |
| `<Space>cgs`                | Go to super implementation                                |
| `<Space>cgS`                | Go between test and the class it tests                    |

## 11. Diagnostics (errors and warnings)

| Key                       | Action                           |
| ------------------------- | -------------------------------- |
| `]d` / `[d`               | Next / previous diagnostic       |
| `]e` / `[e`               | Next / previous error            |
| `<Space>cd`               | Show diagnostic for current line |
| `<Space>xx`               | All diagnostics list (Trouble)   |
| `<Space>xX`               | Current file diagnostics         |
| `<Space>xt` / `<Space>st` | TODO / FIXME comments            |

Markdown files have no style checker (markdownlint is off).
| `]q` / `[q`               | Next / previous quickfix item    |

## 12. Git

| Key                         | Action                                                                                       |
| --------------------------- | -------------------------------------------------------------------------------------------- |
| `<Space>gg`                 | **Lazygit** (stage, commit, push, branches, all in one UI)                                   |
| `]h` / `[h`                 | Next / previous changed hunk                                                                 |
| `<Space>ghs` / `<Space>ghr` | Stage / reset hunk                                                                           |
| `<Space>ghp`                | Preview hunk                                                                                 |
| `<Space>gb`                 | Blame current line                                                                           |
| `<Space>gf`                 | History of current file                                                                      |
| `<Space>gs`                 | Git status picker                                                                            |
| `<Space>gd`                 | Diff hunks picker                                                                            |
| `<Space>gv`                 | **Review all changes** side by side (diffview; again or `q` closes) — use after Claude edits |
| `<Space>gm`                 | Review this branch vs main (what the PR will contain)                                        |
| `<Space>gV`                 | Current file's history, commit by commit                                                     |
| `<Space>gp` / `<Space>gi`   | GitHub PRs / issues: details, comments, checks, diff, review, merge (as this repo's account) |

## 13. Terminal

| Key          | Action                                                   |
| ------------ | -------------------------------------------------------- |
| `<C-/>`      | Toggle floating terminal (works inside the terminal too) |
| `<Space>ft`  | Terminal at project root                                 |
| `<C-\><C-n>` | Leave terminal insert mode (to scroll/copy)              |

## 14. AI (Claude / Copilot CLI)

The agent runs in a tmux pane on the right of the current window (one per window). Hiding it keeps the conversation running.

| Key                               | Action                                                                             |
| --------------------------------- | ---------------------------------------------------------------------------------- |
| `<Space>aa` / `<C-a> a`           | Toggle the AI pane (opens `claude --ide` the first time)                           |
| `<Space>aA` / `<C-a> A`           | Pick tool: claude / copilot, new / continue / resume                               |
| `<C-.>`                           | Jump to the AI pane (`<C-h>` back to nvim)                                         |
| `<Space>aw` / `<C-a> W`           | Move the AI pane to its own `ai` window, and back (same conversation)              |
| `<Space>af`                       | Send current file (`@path`)                                                        |
| `<Space>at`                       | Send cursor position (`@path#L42`), or selection in visual                         |
| `<Space>av` (visual)              | Send selection                                                                     |
| `<Space>ap`                       | Pick a prompt: explain, fix, tests, review, diagnostics...                         |
| `<Space>ac` (neo-tree / explorer) | Attach file or folder under cursor to Claude (`Tab` marks several in the explorer) |
| `<A-a>` (in any picker)           | Send the picked / `Tab`-marked files to the AI pane                                |
| `<Space>as`                       | Choose which running AI session sends go to                                        |
| `<Space>ay` / `<Space>an`         | Accept / reject Claude's proposed diff (or `:w` / `:q`)                            |
| `<Space>ar`                       | **Review note** on this line, or on the selection in Visual mode; on a line that has one, edit it |
| `<Space>al` / `<Space>aR`         | List this repo's review notes / **send them all** to Claude as one message         |
| `<C-a> y`                         | Send the last command in this pane and its output (a failing test, a build error)  |
| `<C-a> F`                         | Send the failing CI checks of this project's PR, with their logs                   |
| `Tab` (insert)                    | Accept Copilot inline suggestion                                                   |
| `Tab` (normal)                    | Jump to / apply Copilot next-edit suggestion (`<Space>uN` toggles)                 |

- Claude opened with `<Space>aa` is pinned to _this_ nvim: it sees your open file, live selection and LSP diagnostics, and shows edits as diffs in nvim. Opened any other way (`<C-a> a` from a shell pane, or nvim restarted since), it falls back to `--ide`, which gives up when VS Code or a second nvim has the same repo open; type `/ide` in Claude and pick Neovim.
- Files Claude (or anything else) changes on disk reload in nvim right away, without switching to it first. An open file with unsaved edits asks before reloading.
- Inside the Claude prompt: `@` fuzzy-attaches any file or folder, `Ctrl+V` pastes a screenshot from the clipboard (`Cmd+Ctrl+Shift+4` to grab one), dragging an image file onto the pane attaches it, `!` runs a shell command into context.
- Next-edit suggestions: make a change (e.g. rename a variable), leave insert mode, pause. A diff appears where the follow-up edit belongs; `Tab` jumps there, `Tab` again applies. Uses the same Copilot login as ghost text, nothing to install.
- Status bar: every tab shows its Claude's state: `⟳` working, `●` needs you, `✓` done, `✗` stopped on an error. `✓` and `✗` go away once you look at the window. Other projects that want you show as `● name` bottom-right.
- `<C-a> b` opens the **agent board**: every Claude in every session, needs-you first, with its screen in the preview. `Enter` jumps to it (and brings a hidden AI pane back).
- **Review notes**: while you read Claude's changes (`<Space>gv`), press `<Space>ar` on a line (or a Visual selection) and type or dictate (`Ctrl+d`) what's wrong. `Esc` keeps the note; an empty note deletes it. A pink mark and the note's start show beside the line. Nothing goes to Claude until `<Space>aR`, which sends every note of this repo in one message, each with its file, line and code. Notes work on both sides of a diff, follow the code when you edit, and stay saved per worktree until sent. `<Space>al` lists them; `:ReviewNotesClear` deletes them unsent.
- `<C-a> y` and `<C-a> F` open an editor with exactly what will be sent. Line 1 is for your words (`Ctrl+d` dictates); `Ctrl+s` sends, `Esc` `q` cancels. They go to this window's Claude, else another Claude in this session; with none, Claude opens beside nvim. `<C-a> y` takes the last command and what it printed (long output keeps its last 300 lines).
- The status bar shows this project's PR: `PR #128 ⟳` checks running, `✓` passed, `✗` failed (`<C-a> F` sends them), or merged / closed. It updates about once a minute.
- `<C-a> R` opens **Claude history**: every conversation on this Mac, newest first. Type to search inside all of them; the preview shows the first prompt and the last turns. `Enter` resumes it in the folder it ran in (switching to that project's session, or jumping to it if it is still running); `Ctrl+y` copies its session id.
- **After a restart** (reboot, or the tmux server dying) every Claude comes back on its own conversation, hidden or docked as it was. The list of Claudes is saved with the tmux layout, so it is at most 15 minutes old; `<C-a> <C-s>` saves right now.
- When a Claude finishes or needs you and you aren't looking at it, a sound plays (different for done, needs you, error); a macOS notification fires when Ghostty isn't in front. Silence the sounds: `tmux set -g @ai_sounds off`. The Mac stays awake while any Claude is working. (Copilot CLI has none of this: it only beeps.)
- Hidden AI panes live in a session called `_ai` (scratch popups in `_popup_*`); ignore them in `<C-a> s`.
- Status line under Claude's prompt: model │ folder branch (`*` = uncommitted) │ `ctx N%` — green, yellow from 50%, red from 80% (time to `/compact` or `/clear`) │ `$1.84`, what this conversation has cost so far │ on a Pro/Max plan, `5h 42% →14:30` and `wk 12%`: usage of the 5-hour and weekly limits and when they reset, yellow from 80%. A conversation left idle for about an hour costs more to pick up again: for a new task, `/clear`.
- Claude runs tests, lint, type checks, builds and read-only git/gh commands without asking (allowlist in `claude/settings.json`). It is **blocked** from force-push, `reset --hard`, `clean -f`, `branch -D`, `checkout .`/`restore .` and `stash drop|clear`; normal `git push` still asks.
- Jira / GitHub: run `/mcp` once in Claude and log in to both, then e.g. "implement PROJ-123, then open a PR".
- Parallel agents: `wt <name> -p "task"` per task (shell section), one Claude in each session; `<C-a> f`, `<C-a> s` or `<C-a> b` to hop between them, `wtls` to see them all, `wtrm <name>` (or `wtclean`) when merged. Each worktree has its own `PORT`, so dev servers that read it don't clash.

### Daily AI notes

Every prompt you send to Claude, typed or dictated with `/voice`, is copied into **today's note for that repo**: `~/notes/ai/<repo>/<date>.md`, one `## 14:05 · session` entry each. Worktree sessions share their repo's note. The day starts at **10:00**: a prompt at 01:30 still goes in yesterday's note. Notes wrap long lines. Claude Code's own background messages aren't logged.

| Key                     | Action                                                                                  |
| ----------------------- | --------------------------------------------------------------------------------------- |
| `<C-a> v`               | Popup with a new entry, ready to type or dictate. `Ctrl+s` sends it to this window's Claude |
| `Ctrl+d` (in the popup) | Dictate with vox: speak, `Enter` to stop (words land at the cursor), `Esc` to cancel |
| `Esc` `q` (in the popup) | Close and keep the entry in today's note, marked `not sent`                            |
| `<Space>oo`             | Open today's note for this repo                                                         |
| `<Space>oa` / `<Space>o/` | Today's notes in every repo / search all notes                                        |
| `<Space>os`             | Send the entry under the cursor to Claude, opening Claude if it is closed (the entry moves to the bottom, as sent) |
| `<Space>od`             | Dictate with vox at the cursor, in any file                                             |

**How to remember them:** `<C-a> v` is **v**oice. `<Space>o` is your n**o**tebook, and the next letter says what to do with it:
**o**pen, **a**ll repos, **/** search, **s**end, **d**ictate. The popup uses the same two letters with `Ctrl`:
`Ctrl+s` **s**ends, `Ctrl+d` **d**ictates. So `s` is always send and `d` is always dictate.

**Practice (5 minutes, once a day for a week):**

1. `<C-a> v`, `Ctrl+d`, say "list the files in this repo", `Enter`, `Ctrl+s`.
2. `<C-a> v` again, type a prompt, then `Esc` `q`: it is kept as `not sent`.
3. In nvim: `<Space>oo`, put the cursor on that entry, `<Space>os`: it goes to Claude.
4. `<Space>o/`, type a word from step 1: the entry is there.
5. `<Space>oa`: today's notes for every repo you used.

## 15. Toggles (`<Space>u`)

| Key                       | Toggle                             |
| ------------------------- | ---------------------------------- |
| `<Space>uw`               | Line wrap                          |
| `<Space>us`               | Spell check                        |
| `<Space>ul` / `<Space>uL` | Line numbers / relative numbers    |
| `<Space>uh`               | Inlay type hints                   |
| `<Space>uf`               | Format on save                     |
| `<Space>ud`               | Diagnostics                        |
| `<Space>uz`               | Zen mode (distraction-free)        |
| `<Space>uC`               | Try colorschemes with live preview |

> **Alt/Option keys on macOS:** `<A-j>`, `<A-k>`, `<A-h>`, `<A-i>` use the **left** Option key (`macos-option-as-alt = left` in `ghostty/config`).

## 16. Sessions, scratch and history

| Key         | Action                                             |
| ----------- | -------------------------------------------------- |
| `<Space>qs` | Restore last session for this folder               |
| `<Space>qS` | Pick a session                                     |
| `<Space>qr` | Restart nvim in place (same as `ZR`)               |
| `<Space>.`  | Scratch buffer (quick notes, not saved to project) |
| `<Space>n`  | Notification history                               |
| `<Space>:`  | Command history                                    |

> **Restart** (`<Space>qr`) picks up config changes without losing your place: splits and files come back, the file tree closes (`<Space>e` reopens it). Save first, or it asks. Afterwards Claude has lost its link to nvim: type `/ide` in Claude and pick Neovim.

## 17. Productivity techniques

**Macros:** record once, replay many times.
`qa` start recording into `a` → do the edit → `q` stop → `@a` replay → `@@` replay again → `10@a` replay 10 times.

**Multiple cursors:** put an extra cursor everywhere, then edit once and every cursor does the same.
`zq*` puts a cursor on every match of the word under the cursor → `ciw` + type → `Esc` (cursors stay, so you can keep editing) → `Esc` again drops them. `gQ` brings back the last set.
`Q` adds (or removes) a cursor where you are; `V` + `j` to select lines, then `Q` puts one cursor per line. `u` undoes the edit at all cursors together.

**Edit many lines at once (visual block):**
`<C-v>` → select down with `j` → `I` → type → `Esc`. Text is inserted on every line. Use `A` to append at the end instead (`$A` for ragged lines).

**Run a command on matching lines:**
`:g/console.log/d` deletes every line containing `console.log`.
`:g/TODO/normal A !` appends `!` to every line with TODO.

**Project-wide replace (the Vim way):**
`<Space>/` grep → `<C-q>` send to quickfix → `:cdo s/old/new/g | update`.

**Change surrounding quotes/brackets fast:** `ci"`, `ci(`, `cit` work from anywhere inside them, not only on the character.

**Repeat smarter:** make the edit once, then `n` + `.` to apply it to the next match.

**Registers:** `"ayy` copy line into register `a`, `"ap` paste it. `"+y` copies to the macOS clipboard (already the default here). `<Space>s"` shows all registers.

**Increment a column of numbers:** select lines with `V`, then `g<C-a>` makes them 1, 2, 3...

## 18. tmux (prefix is `<C-a>`)

Ghostty opens straight into tmux. One **session per project**, each with windows `1 code` (nvim), `2 run` (dev server / tests), `3 shell`.

| Key                       | Action                                                                                                               |
| ------------------------- | -------------------------------------------------------------------------------------------------------------------- |
| `<C-a> f` / `t` in shell  | Pick a project → switch to / create its session (`t .` = current dir)                                                |
| `<C-a> s`                 | Session list                                                                                                         |
| `<C-a> S`                 | Last session                                                                                                         |
| `<C-a> 1` `2` `3`         | Go to window                                                                                                         |
| `<C-a> Space`             | Last window                                                                                                          |
| `<C-a> c` / `<C-a> ,`     | New window / rename window                                                                                           |
| `<C-a> g`                 | Lazygit popup                                                                                                        |
| `<C-a> t` / `` Ctrl+` ``  | Scratch shell popup for this project (stays alive; same key hides it)                                                |
| `<C-a> a` / `<C-a> A`     | Toggle AI pane / pick AI tool (see section 14)                                                                       |
| `<C-a> W`                 | AI pane ↔ its own window                                                                                             |
| `<C-a> b`                 | Agent board: every Claude and its state; `Enter` jumps to it                                                         |
| `<C-a> y`                 | Send the last command in this pane and its output to Claude (an editor shows it first)                               |
| `<C-a> F`                 | Send this PR's failing CI checks, with logs, to Claude                                                               |
| `<C-a> R`                 | Claude history: every past conversation, type to search inside them; `Enter` resumes it where it ran                 |
| `<C-a> v`                 | New entry for today's AI note (type or dictate), `Ctrl+s` sends it to this window's Claude (see section 14)          |
| `<C-a> \|` / `<C-a> -`    | Split pane right / below                                                                                             |
| `<C-h> <C-j> <C-k> <C-l>` | Move between panes and nvim splits (no prefix)                                                                       |
| `<C-a> H J K L`           | Resize pane (repeatable)                                                                                             |
| `<C-a> z`                 | Zoom pane                                                                                                            |
| `<C-a> x` / `<C-a> X`     | Kill pane / window                                                                                                   |
| `<C-a> Q`                 | Close project: kill session, then delete its `node_modules` + build output (`.next` `.nx` `dist` `build` `target` …) |
| `<C-a> [`                 | Copy mode (`v` select, `y` copy)                                                                                     |
| `<C-a> d`                 | Detach (everything keeps running)                                                                                    |
| `<C-a> r`                 | Reload tmux config                                                                                                   |

> `<C-a> Q` only deletes folders git ignores, never touches `.claude/worktrees`, and skips the cleanup if another session is still in the project. Preview with `~/.config/tmux/cleanup.sh --dry-run .`; log in `~/.cache/project-cleanup.log`.

> The session pill (bottom-left) turns yellow while the prefix is active. After a reboot tmux restores windows; in nvim press `<Space>qs` to restore buffers.

## 19. Lazygit (`<Space>gg` in nvim, `<C-a> g` in tmux, `lg` in shell)

| Key                | Action                                                               |
| ------------------ | -------------------------------------------------------------------- |
| `1`-`5` / `[` `]`  | Jump to panel (status, files, branches, commits, stash) / switch tab |
| `j` / `k`          | Move                                                                 |
| `Space`            | Stage / unstage file (or hunk/line in the diff view)                 |
| `a`                | Stage / unstage all                                                  |
| `Enter`            | Open file diff to stage individual hunks/lines                       |
| `c`                | Commit                                                               |
| `Ctrl+a`           | **Claude writes the commit message** for what's staged; you edit it in nvim, save and quit to commit (empty cancels). If a hook stops the commit, `s` sends its output to Claude |
| `Ctrl+y`           | Run the pre-commit hook on what's staged; if it fails, send the output to Claude |
| `A`                | Amend last commit                                                    |
| `P` / `p`          | Push / pull                                                          |
| `n` (branches)     | New branch                                                           |
| `Space` (branches) | Checkout branch                                                      |
| `d`                | Discard changes                                                      |
| `s`                | Stash                                                                |
| `e`                | Edit file in nvim                                                    |
| `?`                | All keys for the current panel                                       |
| `q` / `Esc`        | Quit / back                                                          |

## 20. Shell (zsh)

**tmux and tools**

| Command              | Action                                                                                                                                                                                                                       |
| -------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `t` / `t .`          | Pick a project / use the current dir → tmux session (code/run/shell)                                                                                                                                                         |
| `wt <name>`          | Parallel task: fresh worktree off main + its own session `<repo>@<name>` and `PORT`. `--from <ref>` starts elsewhere, `-p "task"` starts Claude on it; gitignored `.env*` etc. copied, the repo's `orca.yaml` setup runs (else `pnpm install`) |
| `wt --pr <n>` / `wt --issue <n>` | Worktree for PR #n (its branch) / for issue #n (Claude starts on it) |
| `wtls`               | Every worktree: branch, changes, ahead / behind, PR, Claude, port |
| `wtrm <name>`        | Task done: archive script, remove the worktree (refuses with uncommitted changes), close its sessions + hidden Claude pane, free its port, delete the branch if merged. Run it from the main repo |
| `wtclean`            | Remove every merged worktree (merged branch or merged PR) after one `y`; keeps those with changes |
| `tls`                | List tmux sessions                                                                                                                                                                                                           |
| `lg`                 | Lazygit                                                                                                                                                                                                                      |
| `z <name>`           | Jump to a frequently used directory (zoxide)                                                                                                                                                                                 |
| `y`                  | Yazi file manager; quitting `cd`s into the last dir                                                                                                                                                                          |
| `ls` `ll` `lt` `llg` | eza: list / long list / tree / long list with git status                                                                                                                                                                     |
| `cat file`           | bat (syntax-highlighted)                                                                                                                                                                                                     |

**Fuzzy finding (fzf)**

| Key / command  | Action                                                    |
| -------------- | --------------------------------------------------------- |
| `<C-t>`        | Insert a file path into the command line                  |
| `<C-r>`        | Search shell history                                      |
| `<A-c>`        | `cd` into a subdirectory (left Option + c)                |
| `fe [query]`   | Find a file and open it in nvim                           |
| `fcd [query]`  | `cd` into a subdirectory                                  |
| `rgs <text>`   | Search file contents, open the match in nvim at that line |
| `fh`           | Pick a history command and copy it                        |
| `fkill`        | Pick a process and stop it (`fkill 9` forces)             |
| `<C-/>` in fzf | Toggle preview                                            |

**Git**

| Alias                 | Command                                                      |
| --------------------- | ------------------------------------------------------------ |
| `zz` / `gd`           | `git status` / `git diff`                                    |
| `gl`                  | Short graph log (last 10)                                    |
| `gco` / `gcb`         | Checkout / checkout new branch                               |
| `gb` / `gc`           | `git branch` / `git commit --verbose`                        |
| `gac [msg]`           | Stage all and commit (default message `WIP`)                 |
| `gcane`               | Amend last commit without editing message                    |
| `gp` / `gpb` / `gpfb` | Push / push current branch / force-with-lease current branch |
| `gpo <branch>`        | Pull from origin                                             |
| `gcnb <name>`         | Update the default branch, then create a new branch          |
| `gum` / `gur`         | Update the default branch, then merge / rebase it into yours |
| `gss` / `gsp` / `gsl` | Stash save / pop / list                                      |
| `gbc`                 | Delete merged local branches                                 |

**Project (pnpm):** `i` install, `pb` build, `pbs` build without nx cache, `bnp` build + pack, `pj` jest, `pc` changeset, `killport <port>`. Work-only aliases live in `~/.zshrc.local` (not in the repo); `oz` opens `~/.zshrc` in nvim.

## 21. Ghostty

| Key / setting                     | What it does                                                                 |
| --------------------------------- | ---------------------------------------------------------------------------- |
| New window                        | Opens straight into tmux (attaches the last session)                         |
| Left Option                       | Sends Alt (`<A-c>`, `<A-j>`...); right Option still types special characters |
| `<Cmd-S-,>`                       | Reload `ghostty/config`                                                      |
| `` Ctrl+` ``                      | Scratch shell popup (sends `<C-a> t` to tmux)                                |
| `<Cmd-+>` / `<Cmd-->` / `<Cmd-0>` | Font bigger / smaller / reset                                                |

Theme is **Eldritch** (near-black, neon accents) in Ghostty, tmux, nvim, the shell prompt and Claude's status line; bat and delta (git diffs) stay TokyoNight Night.
Markdown headings get their own colour per level. To compare with the old look in nvim: `:colorscheme tokyonight-night`.
Wallpaper strength is `background-image-opacity` in `ghostty/config` (0.25); dark, low-contrast images read best.

## 22. Maintenance

| Command                  | What it does                                             |
| ------------------------ | -------------------------------------------------------- |
| `<C-a> I`                | Install tmux plugins (first run on a new machine)        |
| `<C-a> U`                | Update tmux plugins                                      |
| `<C-a> r`                | Reload tmux config                                       |
| `sz`                     | Reload `~/.zshrc`                                        |
| `make check`             | In the dotfiles repo: lint the scripts, test the git guard |
| `make doctor`            | In the dotfiles repo: check the whole setup (links, tools, tmux, Claude hooks, GitHub accounts) |
| `bat cache --build`      | Rebuild bat themes after adding one to `bat/themes`      |
| `:Lazy`                  | Plugin manager (`U` update, `S` sync, `X` clean)         |
| `:Lazy restore`          | Reinstall exact versions from `lazy-lock.json`           |
| `:LazyExtras`            | Enable/disable language packs and features (`x` toggles) |
| `:Mason`                 | Install language servers, formatters, linters            |
| `:checkhealth`           | Diagnose problems                                        |
| `:LspInfo` / `<Space>cl` | Which language servers are attached                      |
| `:lsp restart`           | Restart a stuck language server (e.g. stale TS errors)   |
| `:messages`              | Show recent errors and messages                          |
| `:Tutor`                 | Interactive Vim tutorial                                 |
