# Lattice Radiant container prompt
export PS1='\[\e[1;36m\][radiant]\[\e[0m\] \[\e[1;33m\]\w\[\e[0m\] \$ '
alias ll='ls -la --color=auto'
alias ls='ls --color=auto'

# Software rendering (no GPU in container)
export LIBGL_ALWAYS_SOFTWARE=1
export QT_QUICK_BACKEND=software
export QMLSCENE_DEVICE=softwarecontext

# Source Radiant env if installed
if [ -f ~/lscc/radiant/2025.2/bin/lin64/radiant_env ]; then
    source ~/lscc/radiant/2025.2/bin/lin64/radiant_env
fi
