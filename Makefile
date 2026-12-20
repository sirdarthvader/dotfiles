# make check: lint the shell scripts and test the Claude git guard. Run it before a commit.
.PHONY: check
check:
	shellcheck setup.sh tmux/*.sh claude/hooks/*.sh claude/statusline.sh ghostty/shuffle-bg.sh
	zsh -n zsh/zshrc
	claude/hooks/test-block-dangerous-git.sh
