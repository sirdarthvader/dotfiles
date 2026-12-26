# Cheatsheet

This file has two parts:

- **Part 1 is a short course.** Seven lessons, one a day. Each has at most six keys, a two-minute
  exercise, and one line to remember.
- **Part 2 is the reference.** Every key, grouped by tool. Look things up there; don't read it top to bottom.

**Lost?** In nvim, press `Space` and wait: a menu shows every key. `Space s k` searches all of them.

## How keys are written here

| Written      | Press                                                                     |
| ------------ | ------------------------------------------------------------------------- |
| `Space a a`  | Space, then a, then a: one after another                                  |
| `Ctrl+a f`   | Ctrl and a together, let go, then f. Every tmux key starts with `Ctrl+a`  |
| `Ctrl+h`     | Ctrl and h together                                                       |
| `Alt+j`      | The **left** Option key and j                                             |
| `ciw`        | c, then i, then w, in Normal mode (press `Esc` first if unsure)           |

## The picture to keep in mind

Think of the setup as an **office building**.

- **Ghostty** is the front door. Walking in always takes you into tmux.
- Each **project** has its own **room** (a tmux session). A room stays exactly as you left it.
- Each room has three **desks** (tmux windows): `1 code` (nvim), `2 run` (dev server, tests), `3 shell`.
- **Claude** is an assistant at your code desk. Send them out and they keep working.
- A **worktree** is a second room for the same project, so two assistants never touch the same files.
- The **agent board** is the noticeboard in the lobby: which assistant needs you.

---

# Part 1 · Learn it in seven lessons

## Lesson 1 · Walk between rooms

You never close a project. You walk to another room, and the first one waits for you.

| Do this                                | Keys                                         |
| -------------------------------------- | -------------------------------------------- |
| Open a project, or walk into its room  | `Ctrl+a f`, type 3 letters, `Enter`          |
| Go back to the room you just left      | `Ctrl+a S`                                   |
| Pick from all open rooms               | `Ctrl+a s`                                   |
| Go to desk 1 code / 2 run / 3 shell    | `Ctrl+a 1` / `Ctrl+a 2` / `Ctrl+a 3`         |
| Back to the desk you were just at      | `Ctrl+a Space`                               |
| A scratch shell floating over it all   | `` Ctrl+` `` (the same key hides it)         |

**Try it:** open two projects with `Ctrl+a f`. Flip between them with `Ctrl+a S`, three times.
Then go to the run desk with `Ctrl+a 2`, and back with `Ctrl+a Space`.

**Remember:** `Ctrl+a f` goes anywhere; `Ctrl+a S` goes back.

## Lesson 2 · Find and open files

nvim opens files by searching, not by clicking through folders.

| Do this                                 | Keys                      |
| --------------------------------------- | ------------------------- |
| Find a file by its name                 | `Space Space`             |
| Find a word in the whole project        | `Space /`                 |
| Show the file tree (`Esc` closes it)    | `Space e`                 |
| Previous / next open file (top tabs)    | `Shift+h` / `Shift+l`     |
| Save                                    | `Ctrl+s`                  |
| Back to Normal mode, when in doubt      | `Esc`                     |

**Try it:** `Space Space`, type part of a file name, `Enter`. Then `Space /`, type a word you know is in
the project, `Enter` on a result. `Shift+h` takes you back to the first file.

**Remember:** `Space Space` for names, `Space /` for words.

## Lesson 3 · Move and edit

A Vim edit is a tiny sentence: a **verb**, then an **object**.
Verbs: `d` delete, `c` change, `y` copy. Objects: `w` word, `p` paragraph, `"` quotes.

| Do this                             | Keys                                                  |
| ----------------------------------- | ----------------------------------------------------- |
| Go to a line you can see            | its small number on the left, then `j` down or `k` up |
| Jump to any spot you can see        | `s`, two letters from that spot, then its label       |
| Change the word under the cursor    | `ciw`, type the new word, `Esc`                       |
| Delete / copy a line, then paste it | `dd` / `yy`, then `p`                                 |
| Undo / redo                         | `u` / `Ctrl+r`                                        |
| Do the last change again            | `.`                                                   |

**Try it:** put the cursor on a word. `ciw`, type a new word, `Esc`. Move to another word and press `.`:
it changes too. Press `u` twice to undo both.

**Remember:** verb + object (`ciw`, `dap`, `yi"`), and `.` repeats it.

## Lesson 4 · Work with Claude

Claude sits beside your code. You hand them things, and they hand back edits.

| Do this                                       | Keys                                                 |
| --------------------------------------------- | ---------------------------------------------------- |
| Bring Claude in, or send them out             | `Space a a` (they keep working while out)            |
| Move between your code and Claude             | `Ctrl+h` / `Ctrl+l`                                  |
| Hand Claude the lines you selected            | `V`, select with `j`, then `Space a v`               |
| Hand Claude this file                         | `Space a f`                                          |
| Write or dictate a prompt in a popup          | `Ctrl+a v`; `Ctrl+d` to speak, `Ctrl+s` to send      |
| Accept / reject an edit Claude proposes       | `Space a y` / `Space a n`                            |

Each desk's tab shows its assistant: `⟳` working, `●` needs you, `✓` done, `✗` stopped on an error.

**Try it:** `Space a a` and ask "what does this file do?". Then select a function (`V`, some `j`),
`Space a v`, and ask for a test. `Space a a` again: Claude steps out, and the tab turns `✓` when done.

**Remember:** `Space a a` brings Claude in and out; nothing is lost.

## Lesson 5 · Review the work and commit it

Read everything Claude changed, mark it up, send it back once, then commit.

| Do this                                     | Keys                                          |
| ------------------------------------------- | --------------------------------------------- |
| See everything that changed, side by side   | `Space g v` (again closes it)                 |
| Put a note on a line (type or dictate)      | `Space a r`, write, `Esc`                     |
| Send all your notes to Claude at once       | `Space a R`                                   |
| Send a failing test or build to Claude      | `Ctrl+a y`, in the pane that shows it         |
| Open lazygit to commit                      | `Space g g` (`Space` stages a file, `q` quits) |
| Let Claude write the commit message         | `Ctrl+g`, in lazygit's files list             |

**Try it:** after Claude edits something, `Space g v`. Put two notes on lines with `Space a r`. Send them
with `Space a R`. When the tab shows `✓`: `Space g g`, `Space` on a file, `Ctrl+g`, then save and quit (`:wq`).

**Remember:** read it all, note it all, send once.

## Lesson 6 · Several tasks at once

A worktree is a second room for the same project: its own copy of the code, branch, Claude and port.

| Do this                                       | Keys (in a shell, unless shown)                |
| --------------------------------------------- | ---------------------------------------------- |
| New room, with Claude started on a task       | `wt fix-login -p "fix the login redirect"`     |
| A room for a pull request                     | `wt --pr 123`                                  |
| The lobby noticeboard: every Claude           | `Ctrl+a b`, `Enter` goes there                 |
| Every room of this repo, at a glance          | `wtls`                                         |
| Close one room / every merged room            | `wtrm fix-login` / `wtclean`                   |
| Find and resume an old conversation           | `Ctrl+a R`                                     |

**Try it:** `wt try-it -p "list the files in this repo"`. Walk back with `Ctrl+a S`. Open the noticeboard
with `Ctrl+a b` and `Enter` on `try-it`. Then, from the main project's shell: `wtrm try-it`.

**Remember:** one task, one room, one Claude.

## Lesson 7 · Your notebook, and keeping things healthy

Every prompt you send to Claude is written into today's note for that project.

| Do this                                       | Keys                                       |
| --------------------------------------------- | ------------------------------------------ |
| Open today's note for this project            | `Space o o`                                |
| Search every note you ever wrote              | `Space o /`                                |
| Send the note entry under the cursor          | `Space o s`                                |
| Close a project and free its disk space       | `Ctrl+a Q` (deletes `node_modules`, builds) |
| Restart nvim, keeping your files open         | `Space q r`                                |
| Check the whole setup is healthy              | `make doctor`, in the dotfiles repo        |

**Try it:** `Space o o` and find what you asked Claude in lesson 4. Then run `make doctor` in the
dotfiles repo and read the last line.

**Remember:** everything you said to Claude is in your notebook.

## Putting it together: a normal day

1. **Walk in.** Open Ghostty: you are back in the room you left (or a new one called `main`).
2. **Pick a room.** `Ctrl+a f`, a project. Its desks are ready: `1 code` with nvim, `2 run`, `3 shell`.
3. **Work.** Code at desk 1. Check the server or tests at desk 2 (`Ctrl+a 2`), come back (`Ctrl+a Space`).
4. **Ask Claude.** `Space a a`. Hand over code with `Space a v`. Review with `Space g v` and notes.
5. **Commit.** `Space g g` (or `Ctrl+a g` from any desk), `Ctrl+g` for the message, `P` to push.
6. **Go home.** Just close Ghostty. Everything keeps running, and rooms are saved every 15 minutes, so they
   survive a reboot too. After a reboot, `Space q s` in nvim reopens your files.

**House rules:** no Ghostty tabs or splits (tmux does that). Don't quit nvim to run a command: walk to
another desk. Files go in nvim splits; programs go on tmux desks.

---

# Part 2 · Reference

## tmux: rooms and desks

Every key starts with `Ctrl+a`. The room name (bottom left) turns yellow while tmux waits for the next key.

**Rooms and desks**

| Keys                          | What it does                                                 |
| ----------------------------- | ------------------------------------------------------------ |
| `Ctrl+a f` (shell: `t`)       | Pick a project: switch to its room, or create it (`t .` = here). Lists git repos in `~/Documents` and `~/Dev`, plus folders you've visited |
| `Ctrl+a s` / `Ctrl+a S`       | List of rooms / the last room                                |
| `Ctrl+a 1` `2` `3`            | Go to a desk (window)                                        |
| `Ctrl+a Space`                | The last desk                                                |
| `Ctrl+a c` / `Ctrl+a ,`       | New desk / rename this desk                                  |
| `Ctrl+a Q`                    | Close this project: its room, then its `node_modules` and build folders |
| `Ctrl+a d`                    | Detach (everything keeps running)                            |

**Panes inside a desk**

| Keys                                  | What it does                                       |
| ------------------------------------- | -------------------------------------------------- |
| `Ctrl+a \|` / `Ctrl+a -`              | Split right / below                                |
| `Ctrl+h` `Ctrl+j` `Ctrl+k` `Ctrl+l`   | Move between panes and nvim splits (no `Ctrl+a`)   |
| `Ctrl+a H` `J` `K` `L`                | Resize (hold and repeat)                           |
| `Ctrl+a z`                            | Zoom this pane in and out                          |
| `Ctrl+a x` / `Ctrl+a X`               | Close pane / close desk                            |
| `Ctrl+a [`                            | Copy mode: `v` selects, `y` copies                 |

**Popups and Claude**

| Keys                          | What it does                                                 |
| ----------------------------- | ------------------------------------------------------------ |
| `Ctrl+a t` / `` Ctrl+` ``     | Scratch shell for this project (stays alive; same key hides it) |
| `Ctrl+a g`                    | lazygit                                                      |
| `Ctrl+a v`                    | New note entry: type or dictate, `Ctrl+s` sends it to Claude |
| `Ctrl+a a` / `Ctrl+a A`       | Claude pane in or out / pick a tool or an old conversation   |
| `Ctrl+a W`                    | Claude pane to its own desk, and back                        |
| `Ctrl+a b`                    | Agent board: every Claude, those that need you first         |
| `Ctrl+a R`                    | Claude history: search every past conversation, `Enter` resumes it |
| `Ctrl+a y`                    | Send this pane's last command and its output to Claude       |
| `Ctrl+a F`                    | Send this project's failing CI checks, with logs, to Claude  |

**Looking after tmux**

| Keys                          | What it does                                                 |
| ----------------------------- | ------------------------------------------------------------ |
| `Ctrl+a r`                    | Reload the tmux config                                       |
| `Ctrl+a G` / `Ctrl+a B`       | Ghostty: switch look / queue the next wallpaper (`Cmd+Shift+L` / `Cmd+Shift+B` send these) |
| `Ctrl+a Ctrl+s`               | Save all rooms now (it also happens every 15 minutes)        |
| `Ctrl+a I` / `Ctrl+a U`       | Install / update tmux plugins                                |

- `Ctrl+a Q` only deletes folders git ignores, never touches `.claude/worktrees`, and skips the cleanup if
  another room is still in the project. Preview it: `~/.config/tmux/cleanup.sh --dry-run .`
  (log: `~/.cache/project-cleanup.log`)
- Hidden Claude panes live in a room called `_ai`, scratch shells in `_popup_*`: skip them in `Ctrl+a s`.
- A program inside tmux that needs `Ctrl+a` itself (nvim's "add 1 to the number") gets it with `Ctrl+a Ctrl+a`.

## nvim: modes, saving, undo

| Keys                    | What it does                                           |
| ----------------------- | ------------------------------------------------------ |
| `Esc`                   | Back to **Normal** mode (also clears search highlight) |
| `i` / `a`               | Type before / after the cursor                         |
| `I` / `A`               | Type at the start / end of the line                    |
| `o` / `O`               | New line below / above, and type                       |
| `v` / `V` / `Ctrl+v`    | Select characters / lines / a column block             |
| `:`                     | Command line                                           |
| `Ctrl+s`                | Save (any mode)                                        |
| `:w` / `:q` / `:wq`     | Save / close the window / save and close               |
| `:q!`                   | Close without saving                                   |
| `Space q q`             | Quit everything                                        |
| `u` / `Ctrl+r`          | Undo / redo                                            |
| `Space s u`             | Undo tree: browse every past state                     |
| `.`                     | Repeat the last change                                 |

## nvim: moving

| Keys                    | What it does                                                    |
| ----------------------- | --------------------------------------------------------------- |
| `h` `j` `k` `l`         | Left, down, up, right                                           |
| `7j` / `7k`             | 7 lines down / up (the numbers on the left are distances)       |
| `w` / `b` / `e`         | Next word / previous word / end of word                         |
| `0` / `^` / `$`         | Line start / first letter / line end                            |
| `gg` / `G` / `42G`      | Top / bottom / line 42                                          |
| `Ctrl+d` / `Ctrl+u`     | Half a page down / up                                           |
| `{` / `}`               | Previous / next block (blank-line gap)                          |
| `]f` / `[f`             | Next / previous function (`]c` / `[c` class)                    |
| `]]` / `[[`             | Next / previous use of this word (code files)                   |
| `%`                     | Matching bracket                                                |
| `f` + letter / `t` + letter | To / just before that letter on the line (`;` repeats)      |
| `s`                     | Jump anywhere on screen: 2 letters, then the label              |
| `S`                     | Select a whole function or block, by label                      |
| `Ctrl+o` / `Ctrl+i`     | Back / forward through places you jumped (across files)         |
| `g;`                    | Your last edit (again: the one before)                          |
| `zz`                    | Put this line in the middle of the screen                       |
| `ma` / `` `a ``         | Set mark `a` / go to mark `a`                                   |

## nvim: editing

An edit is a **verb** + an **object**, with an optional count first: `d3j` deletes 4 lines,
`y2ap` copies 2 blocks, `ci"` changes the text inside quotes.

| Verb        |                          | Object         |                             |
| ----------- | ------------------------ | -------------- | --------------------------- |
| `d`         | delete                   | `w`            | word                        |
| `c`         | change (delete and type) | `iw` / `aw`    | inner / around word         |
| `y`         | copy ("yank")            | `i"` / `a"`    | inside / around quotes      |
| `>` / `<`   | indent / dedent          | `i(` `i{` `i[` | inside brackets             |
| `gc`        | comment                  | `it`           | inside an HTML or JSX tag   |
| `gU` / `gu` | upper / lower case       | `if` / `af`    | inside / around function    |
|             |                          | `ic` / `ac`    | inside / around class       |
|             |                          | `ia`           | an argument                 |
|             |                          | `ip` / `ap`    | block / block + blank line  |
|             |                          | `ag`           | the whole file              |

Doubled verbs act on the line: `dd` delete, `yy` copy, `cc` change, `>>` indent, `gcc` comment.
`ci"`, `ci(`, `cit` work from anywhere inside the quotes, brackets or tag.

| Keys                         | What it does                                                 |
| ---------------------------- | ------------------------------------------------------------ |
| `yy` / `3yy`                 | Copy this line / 3 lines                                     |
| `p` / `P`                    | Paste after / before                                         |
| `p`, then `[y` / `]y`        | Swap the paste for an older / newer copy                     |
| `Space p`                    | Pick from everything you copied                              |
| `yyp` / `yapP`               | Duplicate this line / this block                             |
| `yaf` / `yag`                | Copy a whole function / the whole file                       |
| `x` / `r` + letter           | Delete one character / replace it                            |
| `J`                          | Join the next line onto this one                             |
| `Alt+j` / `Alt+k`            | Move the line or selection down / up (`3 Alt+j`: 3 lines)    |
| `vap`, then `Alt+j`          | Move a whole block                                           |
| `V` + `j`, then `>`          | Indent the selected lines (`>` again keeps going)            |
| `] Space` / `[ Space`        | Add an empty line below / above, staying in Normal mode      |
| `gco` / `gcO`                | Add a comment below / above                                  |
| `Ctrl+a Ctrl+a` / `Ctrl+x`   | Add / subtract 1 (numbers, true/false, dates)                |

Everything you copy also goes to the macOS clipboard, so `Cmd+V` works in other apps.

## nvim: search and replace

| Keys                            | What it does                                                     |
| ------------------------------- | ---------------------------------------------------------------- |
| `/text` / `?text`               | Search forward / back, then `n` / `N`                            |
| `*`                             | Search the word under the cursor                                 |
| `*`, then `:%s//new/g`          | Replace that word in this file (shows the result as you type)    |
| `:%s/old/new/gc`                | Replace in this file, asking at each one                         |
| `*`, `cgn`, type, `Esc`         | Change one match; then `.` changes the next, `n` skips one       |
| `V` + `j`, then `:s/old/new/g`  | Replace only in the selected lines                               |
| `Space c r`                     | Rename a variable or function in every file (understands code)   |
| `Space s r`                     | Replace across the project (`viw` first to start from a word); `\ r` applies |

- `Space c r` updates imports and skips strings that only look the same. `:%s` is for plain text.
- `Space s r` starts with files like this one (`*.ts`); clear its files box to search everything.

## nvim: finding things

| Keys                    | What it does                                                     |
| ----------------------- | ---------------------------------------------------------------- |
| `Space Space`           | Find a file (from the repo root)                                 |
| `Space f P`             | Find a file in this package (nearest `package.json`)             |
| `Space f i`             | Also gitignored files like `.env.local` (still skips `node_modules`) |
| `Space f d`             | Find a folder and show it in the tree                            |
| `Space f r`             | Recent files                                                     |
| `Space f c`             | An nvim config file                                              |
| `Space /`               | Search text in the project                                       |
| `Space s w`             | Search the word under the cursor (or the selection)              |
| `Space s b`             | Search lines in this file                                        |
| `Space ,`               | Open files                                                       |
| `Space s R`             | Reopen the last search                                           |
| `Space s h`             | Search the help                                                  |

**Inside a search list**

| Keys                  | What it does                              |
| --------------------- | ----------------------------------------- |
| `Ctrl+j` / `Ctrl+k`   | Down / up                                 |
| `Enter`               | Open                                      |
| `Ctrl+v` / `Ctrl+s`   | Open in a split right / below             |
| `Ctrl+t`              | Open in a new tab                         |
| `Tab`                 | Mark several                              |
| `Ctrl+q`              | All results to the quickfix list          |
| `Alt+h` / `Alt+i`     | Show hidden / gitignored files            |
| `Alt+a`               | Send the picked files to Claude           |
| `Esc`                 | Close                                     |

## nvim: the file tree

| Keys                  | What it does                                            |
| --------------------- | ------------------------------------------------------- |
| `Space e` / `Space E` | Tree at the repo root / at this file's folder           |
| `Space g e`           | Changed files                                           |
| `Space b e`           | Open files                                              |

**Inside the tree**

| Keys                  | What it does                                            |
| --------------------- | ------------------------------------------------------- |
| `l` / `Enter`         | Open a file / a folder                                  |
| `h`                   | Close a folder                                          |
| `Ctrl+Enter`          | Open the file **and close the tree**                    |
| `Esc` / `q`           | Close the tree                                          |
| `s` / `S` / `t`       | Open in a split right / below / a tab                   |
| `a` / `A`             | New file / new folder (a name ending in `/` is a folder) |
| `r` / `d`             | Rename / delete                                         |
| `c` / `m`             | Copy / move                                             |
| `y` / `x` / `p`       | Copy / cut / paste files                                |
| `Y`                   | Copy the path                                           |
| `O` / `P`             | Open with the macOS app / preview                       |
| `H`                   | Show or hide dimmed items (gitignored, `node_modules`)  |
| `.` / `Backspace`     | Make this folder the root / go up                       |
| `Space a c`           | Hand this file or folder to Claude (`Tab` marks several) |
| `?`                   | Every tree key                                          |

## nvim: open files, splits, tabs

| Keys                          | What it does                                    |
| ----------------------------- | ----------------------------------------------- |
| `Shift+h` / `Shift+l`         | Previous / next open file                       |
| `Space b b`                   | The last file                                   |
| `Space b j`                   | Pick an open file by its letter                 |
| `Space b d` / `Space b o`     | Close this file / all the others                |
| `Space b p`                   | Pin this file                                   |
| `Space \|` / `Space -`        | Split right / below                             |
| `:vsp file` / `:sp file`      | Open a file in a split right / below            |
| `Ctrl+w w` / `Ctrl+w p`       | Next split / previous split                     |
| `Ctrl+Left` / `Ctrl+Right`    | Narrower / wider                                |
| `Ctrl+Up` / `Ctrl+Down`       | Taller / shorter                                |
| `Ctrl+w =`                    | Make all splits equal                           |
| `Space w m`                   | Zoom this split in and out                      |
| `Ctrl+w x`                    | Swap with the next split                        |
| `Ctrl+w H` `J` `K` `L`        | Move the split far left / bottom / top / right  |
| `Ctrl+w T`                    | Move the split to its own tab                   |
| `Space w d` or `Ctrl+w q`     | Close this split                                |
| `Ctrl+w o`                    | Close all the other splits                      |
| `Space Tab Tab`               | New tab (a tab holds a whole split layout)      |
| `Space Tab ]` / `Space Tab [` | Next / previous tab                             |
| `Space Tab d`                 | Close the tab                                   |

`Space w` + a key does the same as `Ctrl+w` + that key.

## nvim: code

| Keys                    | What it does                                       |
| ----------------------- | -------------------------------------------------- |
| `gd`                    | Go to the definition                               |
| `gr`                    | Every place it's used                              |
| `gI` / `gy`             | Implementation / type definition                   |
| `gD` / `gR`             | (TypeScript) source definition / uses of this file |
| `K`                     | Docs popup (again to step into it)                 |
| `gK` / `Ctrl+k` (typing) | Function signature                                |
| `Space c a`             | Quick fix                                          |
| `Space c r`             | Rename everywhere                                  |
| `Space c R`             | Rename the file (updates imports)                  |
| `Space c f`             | Format the file or the selection                   |
| `Space c o`             | Organize imports                                   |
| `Space c M` / `Space c D` | (TypeScript) add missing imports / fix all errors |
| `Space c s` / `Space s s` | Outline of the file / jump to a symbol           |
| `Space c l` / `:LspInfo` | Which language servers are running                |

**While typing:** `Ctrl+n` / `Ctrl+p` move in the menu, `Enter` takes it, `Ctrl+Space` opens it, `Ctrl+e`
closes it. Copilot's grey text: `Tab` takes it. Copilot's next-edit hint (after you change something
and pause): `Tab` jumps there, `Tab` again applies it (`Space u N` turns it off).

**Java** (the first open takes a minute while Maven or Gradle imports; JDK 21 for the project, 25 for jdtls):

| Keys                          | What it does                                     |
| ----------------------------- | ------------------------------------------------ |
| `Space d c`                   | Run or debug: pick a `main` class (or attach on :5005) |
| `Space d b`                   | Breakpoint on / off                              |
| `Space t t` / `Space t r`     | Tests in this class / the nearest test           |
| `Space t T`                   | Pick a test to run                               |
| `Space c x v` / `Space c x c` | Extract a variable / constant (`Space c x m` on a selection: a method) |
| `Space c g s` / `Space c g S` | The super implementation / between a test and its class |

## nvim: errors and warnings

| Keys                      | What it does                         |
| ------------------------- | ------------------------------------ |
| `]d` / `[d`               | Next / previous problem              |
| `]e` / `[e`               | Next / previous error                |
| `Space c d`               | The problem on this line             |
| `Space x x` / `Space x X` | Every problem / this file's          |
| `Space x t` / `Space s t` | TODO and FIXME comments              |
| `]q` / `[q`               | Next / previous quickfix item        |

## nvim: git

| Keys                          | What it does                                               |
| ----------------------------- | ---------------------------------------------------------- |
| `Space g g`                   | **lazygit**: stage, commit, push, branches                 |
| `Space g v`                   | **Every change, side by side** (again or `q` closes)       |
| `Space g m`                   | This branch against main: what the PR will contain         |
| `Space g V` / `Space g f`     | This file's history, commit by commit / as a list          |
| `]h` / `[h`                   | Next / previous changed piece                              |
| `Space g h s` / `Space g h r` | Stage / undo that piece                                    |
| `Space g h p`                 | Preview that piece                                         |
| `Space g b`                   | Who changed this line (blame)                              |
| `Space g s` / `Space g d`     | Changed files / changed pieces, as a search list           |
| `Space g p` / `Space g i`     | GitHub PRs / issues: comments, checks, diff, review, merge |

## nvim: markdown, toggles, sessions

`.md` files draw themselves: headings, tables, checkboxes, code, images and mermaid diagrams. The line under
the cursor, and Insert mode, show the raw text. Markdown has no style checker.

| Keys                    | What it does                                      |
| ----------------------- | ------------------------------------------------- |
| `Space u m`             | Drawn markdown on / off                           |
| `Space c p`             | Preview markdown in the browser                   |
| `Space u z`             | Zen mode: nothing but the text                    |
| `Space u s`             | Spell check on / off                              |
| `Space u w`             | Line wrap on / off                                |
| `Space u l` / `Space u L` | Line numbers / distance numbers                 |
| `Space u h`             | Type hints on / off                               |
| `Space u f`             | Format on save on / off                           |
| `Space u d`             | Problem markers on / off                          |
| `Space u C`             | Try colour schemes                                |
| `Space q s` / `Space q S` | Reopen this folder's last session / pick one    |
| `Space q r`             | Restart nvim, keeping windows and files (also `ZR`) |
| `Space .`               | Scratch buffer (not saved in the project)         |
| `Space n` / `Space :`   | Message history / command history                 |
| `Ctrl+/`                | Floating terminal                                 |
| `Space f t`             | Terminal at the repo root                         |
| `Ctrl+\ Ctrl+n`         | Leave terminal typing mode (to scroll or copy)    |

After `Space q r`, Claude loses its link to nvim: type `/ide` in Claude and pick Neovim.
Theme: **Eldritch** everywhere: Ghostty, tmux, nvim, the prompt, Claude's status line, bat and git diffs.

## nvim: power moves

- **Macros:** `qa` starts recording into `a`, do the edit, `q` stops. `@a` replays, `@@` again, `10@a` ten times.
- **Many cursors:** `zq*` puts a cursor on every match of this word. `ciw`, type, `Esc` edits them all;
  `Esc` again drops them (`gQ` brings them back). `Q` adds a cursor here; `V` + `j`, then `Q`: one per line.
- **A column of text:** `Ctrl+v`, `j` down, `I`, type, `Esc`: the text goes on every line (`$A` appends).
- **A command on matching lines:** `:g/console.log/d` deletes them; `:g/TODO/normal A !` appends `!`.
- **Replace across files, the Vim way:** `Space /`, `Ctrl+q`, then `:cdo s/old/new/g | update`.
- **Repeat smarter:** make the edit once, then `n` and `.` for each next match.
- **Registers:** `"ayy` copies into `a`, `"ap` pastes it; `Space s "` shows them all. (`"+y`, the macOS
  clipboard, is already where every copy goes.)
- **Count up a column:** select lines with `V`, then `g Ctrl+a Ctrl+a`: they become 1, 2, 3…

## Claude

**The pane**

| Keys                        | What it does                                                    |
| --------------------------- | --------------------------------------------------------------- |
| `Space a a` / `Ctrl+a a`    | Claude in or out (starts it the first time)                     |
| `Space a A` / `Ctrl+a A`    | Pick a tool (Claude or Copilot): new, continue or resume        |
| `Ctrl+.`                    | Jump to Claude (`Ctrl+h` back)                                  |
| `Space a w` / `Ctrl+a W`    | Claude to its own desk, and back (same conversation)            |
| `Space a s`                 | Choose which running Claude your sends go to                    |

**Handing things to Claude**

| Keys                        | What it does                                                    |
| --------------------------- | --------------------------------------------------------------- |
| `Space a v` (selection)     | The selected lines                                              |
| `Space a f`                 | This file                                                       |
| `Space a t`                 | This spot (`@file#L42`), or the selection                       |
| `Space a p`                 | A ready prompt: explain, fix, tests, review, problems           |
| `Space a c` (in the tree)   | A file or folder                                                |
| `@` (in Claude)             | Attach any file or folder by name                               |
| `Ctrl+v` (in Claude)        | Paste a screenshot (`Cmd+Ctrl+Shift+4` takes one)               |
| `!` (in Claude)             | Run a shell command into the conversation                       |
| Drag an image onto Claude   | Attaches it                                                     |

**Checking Claude's work**

| Keys                        | What it does                                                    |
| --------------------------- | --------------------------------------------------------------- |
| `Space a y` / `Space a n`   | Accept / reject the edit Claude proposes (or `:w` / `:q`)       |
| `Space a r`                 | A review note on this line or selection (on a noted line: edit it) |
| `Space a l` / `Space a R`   | List this repo's notes / send them all as one message           |
| `:ReviewNotesClear`         | Delete the notes without sending them                           |
| `Ctrl+a y`                  | Send this pane's last command and its output                    |
| `Ctrl+a F`                  | Send the failing CI checks of this project's PR                 |

**How it behaves**

- **Notes** wait on their lines (a pink mark) until `Space a R`. They work on both sides of a diff,
  move with the code when you edit, and are kept per worktree. An empty note deletes itself.
- **`Ctrl+a y` and `Ctrl+a F`** first show an editor with exactly what will go. Line 1 is for your words
  (`Ctrl+d` dictates); `Ctrl+s` sends, `Esc` `q` cancels. Long output keeps its last 300 lines.
- **Where sends go:** this desk's Claude, else another Claude in this room; with none, Claude opens beside nvim.
- **Tabs** show each Claude: `⟳` working, `●` needs you, `✓` done, `✗` error. `✓` and `✗` clear when you look.
  Another room that wants you shows as `● name`, bottom right.
- **Sounds** play when a Claude you aren't looking at finishes or needs you; a macOS notification too when
  Ghostty is in the back. Silence them: `tmux set -g @ai_sounds off`. The Mac stays awake while any Claude works.
- **The PR** of this project shows bottom right: `PR #128 ⟳` checks running, `✓` passed, `✗` failed.
- **After a restart**, every Claude comes back on its own conversation (the list is at most 15 minutes old).
- **Claude in nvim:** Claude opened with `Space a a` sees your open file, selection and errors, and shows its
  edits as diffs. If it lost the link (nvim restarted), type `/ide` in Claude and pick Neovim.
- **Files Claude changes** reload in nvim at once; a file with unsaved edits asks first.
- **The line under Claude's prompt:** model │ folder and branch (`*` = uncommitted) │ `ctx N%` (yellow from 50%,
  red from 80%: time to `/compact` or `/clear`) │ cost so far │ on Pro or Max, 5-hour and weekly use.
  A new task deserves `/clear`; a conversation idle for an hour costs more to pick up.
- **Allowed without asking:** tests, lint, type checks, builds, read-only git and gh. **Blocked:** force push,
  `reset --hard`, `clean -f`, `branch -D`, `checkout .`, `restore .`, `stash drop` / `clear`. A normal `git push` asks.
- **Jira and GitHub:** run `/mcp` once in Claude and log in; then "implement PROJ-123, then open a PR".

## Daily AI notes

Every prompt you send, typed or dictated (vox, or Claude's own `/voice`), lands in **today's note for that project**:
`~/notes/ai/<repo>/<date>.md`, one `## 14:05 · room` entry each. Worktrees share their project's note.
The day starts at **10:00**, so a prompt at 01:30 still counts as yesterday. Claude's own background
messages are not logged.

| Keys                      | What it does                                                    |
| ------------------------- | --------------------------------------------------------------- |
| `Ctrl+a v`                | A popup with a new entry: type or dictate                       |
| `Ctrl+d` (in the popup)   | Dictate: speak, `Enter` to stop, `Esc` to cancel                |
| `Ctrl+s` (in the popup)   | Send it to this desk's Claude                                   |
| `Esc` `q` (in the popup)  | Close, keeping it in the note as `not sent`                     |
| `Space o o`               | Today's note for this project                                   |
| `Space o a` / `Space o /` | Today's notes in every project / search all notes               |
| `Space o s`               | Send the entry under the cursor (Claude opens if it's closed)   |
| `Space o d`               | Dictate at the cursor, in any file                              |

**To remember them:** `Space o` is your n**o**tebook: **o**pen, **a**ll, **/** search, **s**end, **d**ictate.
In the popup, `Ctrl+s` **s**ends and `Ctrl+d` **d**ictates: `s` is always send, `d` is always dictate.

## lazygit

Open it with `Space g g` in nvim, `Ctrl+a g` in tmux, or `lg` in a shell.

| Keys                  | What it does                                                         |
| --------------------- | -------------------------------------------------------------------- |
| `1`–`5` / `[` `]`     | Jump to a panel (status, files, branches, commits, stash) / its tabs |
| `j` / `k`             | Move                                                                 |
| `Space`               | Stage or unstage a file (or a piece, in the diff)                    |
| `a`                   | Stage or unstage everything                                          |
| `Enter`               | Open the file's diff, to stage single pieces                         |
| `c`                   | Commit                                                               |
| `Ctrl+g`              | **Claude writes the commit message**; edit it, `:wq` commits, `:cq` cancels |
| `Ctrl+y`              | Run the pre-commit hook; if it fails, send its output to Claude      |
| `A`                   | Change the last commit                                               |
| `P` / `p`             | Push / pull                                                          |
| `n` / `Space` (branches) | New branch / switch to it                                         |
| `d` / `s`             | Throw away changes / stash them                                      |
| `e`                   | Edit the file in nvim                                                |
| `?`                   | Every key of this panel                                              |
| `q` / `Esc`           | Quit / back                                                          |

If a git hook stops a `Ctrl+g` commit, press `s` to send the hook's output to Claude. Your message is kept.

## Worktrees

| Command                         | What it does                                                    |
| ------------------------------- | --------------------------------------------------------------- |
| `wt <name>`                     | A new room: worktree off main, session `<repo>@<name>`, its own `PORT` |
| `wt <name> --from <ref>`        | The same, starting from another branch or commit                |
| `wt <name> -p "task"`           | The same, with Claude started on the task                       |
| `wt --pr <n>` / `wt --issue <n>` | A room for PR #n (its branch) / for issue #n (Claude starts on it) |
| `wtls`                          | Every room of this repo: changes, ahead and behind, PR, Claude, port |
| `wtrm <name>`                   | Close a room: remove the worktree, its sessions, port and merged branch |
| `wtclean`                       | Close every merged room, after one `y`                          |
| `wt --help`                     | Every option                                                    |

- A new worktree copies gitignored `.env*`, `.claude/settings.local.json` and what `.worktreeinclude` lists.
- The repo's `orca.yaml` can run a setup script, open tabs and share folders (README, "orca.yaml").
  Without one, `pnpm install` runs when the repo has `pnpm-lock.yaml`.
- `wtrm` refuses while the worktree has uncommitted changes. Run it from the main project, not from inside.

## Shell

| Command                   | What it does                                                  |
| ------------------------- | ------------------------------------------------------------- |
| `t` / `t .`               | Pick a project / this folder → its tmux room                  |
| `tls`                     | List tmux rooms                                               |
| `lg`                      | lazygit                                                       |
| `z <name>`                | Jump to a folder you use often                                |
| `y`                       | yazi file manager; quitting moves you to its folder           |
| `ls` `ll` `lt` `llg`      | List / long list / tree / long list with git status           |
| `cat file`                | Show a file with colours (bat)                                |
| `Ctrl+t`                  | Insert a file path                                            |
| `Ctrl+r`                  | Search your command history                                   |
| `Alt+c`                   | Go into a subfolder                                           |
| `fe` / `fcd` (+ text)     | Find a file and open it in nvim / find a folder and go there  |
| `rgs <text>`              | Search inside files, open the match in nvim at that line      |
| `fh`                      | Pick an old command and copy it                               |
| `fkill`                   | Pick a program and stop it (`fkill 9` forces)                 |
| `Ctrl+/` (in a list)      | Preview on / off                                              |

**Git shortcuts**

| Alias                     | What it does                                                  |
| ------------------------- | ------------------------------------------------------------- |
| `zz` / `gd`               | `git status` / `git diff`                                     |
| `gl`                      | The last 10 commits, as a graph                               |
| `gco` / `gcb`             | Switch branch / new branch                                    |
| `gb` / `gc`               | `git branch` / `git commit --verbose`                         |
| `gac [msg]`               | Stage everything and commit (message `WIP` if none)           |
| `gcane`                   | Add to the last commit, same message                          |
| `gp` / `gpb` / `gpfb`     | Push / push this branch / force-push this branch safely       |
| `gpo <branch>`            | Pull from origin                                              |
| `gcnb <name>`             | Update the main branch, then start a new branch from it       |
| `gum` / `gur`             | Update the main branch, then merge / rebase it into yours     |
| `gss` / `gsp` / `gsl`     | Stash / take back the stash / list stashes                    |
| `gbc`                     | Delete merged local branches                                  |

**Project (pnpm):** `i` install, `pb` build, `pbs` build without the nx cache, `bnp` build and pack, `pj` jest,
`pc` changeset, `killport <port>`. `oz` opens `~/.zshrc` in nvim, `sz` reloads it. Work-only aliases live in
`~/.zshrc.local`, on the work machine only.

## Ghostty

| Keys                          | What it does                                                    |
| ----------------------------- | --------------------------------------------------------------- |
| A new window                  | Opens straight into tmux, in the last room                      |
| Left Option                   | Works as Alt (`Alt+j`, `Alt+c`); the right Option types symbols |
| `Cmd+Shift+,`                 | Reload `ghostty/config`                                         |
| `` Ctrl+` ``                  | The scratch shell popup                                         |
| `Cmd+Shift+L`                 | Switch look: wallpaper (works in full screen) or glass (desktop shows through) |
| `Cmd+Shift+B`                 | The next picture from `~/Wallpapers` (wallpaper look)           |
| `Cmd++` / `Cmd+-` / `Cmd+0`   | Text bigger / smaller / normal                                  |

## Maintenance

| Command               | What it does                                                    |
| --------------------- | --------------------------------------------------------------- |
| `make doctor`         | In the dotfiles repo: check links, tools, tmux, Claude hooks, GitHub accounts |
| `make check`          | In the dotfiles repo: lint the scripts and test the git guard, before a commit |
| `sz`                  | Reload `~/.zshrc`                                               |
| `bat cache --build`   | After adding a theme to `bat/themes`                            |
| `:Lazy`               | nvim plugins: `U` update, `S` sync, `X` clean                   |
| `:Lazy restore`       | Back to the exact versions in `lazy-lock.json`                  |
| `:LazyExtras`         | Turn language packs and features on or off (`x`)                |
| `:Mason`              | Install language servers, formatters, linters                   |
| `:checkhealth`        | Find problems in nvim                                           |
| `:lsp restart`        | Restart a stuck language server (stale TypeScript errors)       |
| `:messages`           | Recent errors and messages                                      |
| `:Tutor`              | The built-in Vim tutorial                                       |
