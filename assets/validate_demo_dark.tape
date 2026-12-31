# VHS tape file for generating demo gif. Run from repo root with
#    vhs assets/validate_demo_dark.tape
# https://github.com/charmbracelet/vhs

Output assets/validate_demo_dark.gif

Set Shell "bash"
Set FontSize 22
Set Width 1200
Set Height 550
Set Padding 50
Set CursorBlink false
Set Framerate 40
Set TypingSpeed 50ms

Set Theme {
  "background": "#161b22",
  "foreground": "#f1f6fb",
  "cursor": "#f1f6fb",
  "red": "#ee8377"
}

Env PS1 "\[$(tput setaf 1)\]\$ \[$(tput sgr0)\]"

Type "examples/validate -h"
Sleep 200ms
Enter
Sleep 3000ms

Ctrl+l

Type "examples/validate -e one -f bash"
Sleep 200ms
Enter
Sleep 500ms

Type "ENUM_ENV=two examples/validate -f zsh"
Sleep 200ms
Enter
Sleep 500ms

Type "ENUM_ENV=bad-env examples/validate -e three -f dash"
Sleep 200ms
Enter
Sleep 3000ms

Ctrl+l

Type "examples/validate -e bad-enum"
Sleep 200ms
Enter
Sleep 500ms

Type "examples/validate -f bad-shell"
Sleep 200ms
Enter
Sleep 500ms

Type "ENUM_ENV=bad-env examples/validate"
Sleep 200ms
Enter
Sleep 3000ms

Ctrl+l
