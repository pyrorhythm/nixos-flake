mode=$1
if [[ $mode == menu ]]; then
  choice=$(printf '%s\n' 'Весь экран' 'Окно' 'Область' | fuzzel --dmenu --index --prompt='Снимок: ') || exit 0
  case $choice in
    0) mode=screen ;;
    1) mode=window ;;
    2) mode=region ;;
    *) exit 0 ;;
  esac
fi

args=()
case $mode in
  screen) ;;
  window)
    # Only offer windows on currently visible workspaces, in logical coordinates.
    monitors=$(hyprctl monitors -j)
    boxes=$(hyprctl clients -j | jq -r --argjson monitors "$monitors" '
      [$monitors[] | .activeWorkspace.id, (.specialWorkspace.id | select(. != 0))] as $visible
      | .[] | select(.mapped and (.hidden | not))
      | select(.workspace.id as $id | $visible | index($id) != null)
      | "\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"')
    [[ -n $boxes ]] || exit 0
    geometry=$(slurp -r <<< "$boxes") || exit 0
    args=(-g "$geometry") ;;
  region)
    geometry=$(slurp) || exit 0
    args=(-g "$geometry") ;;
  *) exit 2 ;;
esac

mkdir -p "$HOME/Pictures/Screenshots"
grim "${args[@]}" - | satty -f -
