# make check: lint the shell scripts and test the Claude git guard. Run it before a commit.
# make doctor: check this machine's setup is whole (links, tools, tmux, Claude hooks, git, GitHub accounts).
.PHONY: check doctor
check:
	shellcheck setup.sh doctor.sh tmux/*.sh claude/hooks/*.sh claude/statusline.sh ghostty/shuffle-bg.sh
	zsh -n zsh/zshrc
	claude/hooks/test-block-dangerous-git.sh

doctor:
	@./doctor.sh
