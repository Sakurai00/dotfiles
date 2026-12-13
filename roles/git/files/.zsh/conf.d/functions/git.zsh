groot() {
  local root
  root=$(git rev-parse --show-toplevel) || return
  builtin cd -- "$root"
}
