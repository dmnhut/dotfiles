#
# ~/.bash_profile
#

[[ -f ~/.bashrc ]] && . ~/.bashrc

# Disable the Linux virtual-console bell before starting the graphical session.
if [ -t 1 ] && command -v setterm >/dev/null 2>&1; then
    setterm --blength 0 >/dev/tty 2>/dev/null || true
fi
