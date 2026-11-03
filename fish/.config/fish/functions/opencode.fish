# Keep terminal OpenCode sessions in their own data and state directories, so the terminal's
# background server never resumes sessions owned by another OpenCode server (e.g. OpenChamber's).
function opencode --wraps opencode --description 'OpenCode with its own data and state'
    set -lx XDG_DATA_HOME $HOME/.local/share/opencode-terminal
    set -lx XDG_STATE_HOME $HOME/.local/state/opencode-terminal
    command opencode $argv
end
