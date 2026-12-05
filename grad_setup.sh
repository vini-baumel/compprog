#!/usr/bin/env bash
# Sets up VS Code for competitive programming (C++) in the current folder.
# No sudo needed. Usage:  bash setup-cp.sh   (run inside your contest folder)

GXX=$(command -v g++)
GDB=$(command -v gdb)
LLDB=$(command -v lldb)

if [ -z "$GXX" ]; then
  echo "ERROR: g++ not found. Nothing to set up."
  exit 1
fi

# Use C++23. Older g++ (before 11) only knows it as c++2b; fall back if needed.
STD="c++23"
if ! echo 'int main(){}' | "$GXX" -std=c++23 -x c++ - -o /dev/null 2>/dev/null; then
  if echo 'int main(){}' | "$GXX" -std=c++2b -x c++ - -o /dev/null 2>/dev/null; then
    STD="c++2b"
  else
    STD="c++20"
    echo "WARNING: this g++ doesn't support C++23. Using C++20 instead."
  fi
fi

# Pick a debugger: gdb, then lldb, then a home-folder gdb (micromamba install)
if [ -n "$GDB" ]; then
  MIMODE="gdb";  DBG="$GDB"
elif [ -n "$LLDB" ]; then
  MIMODE="lldb"; DBG="$LLDB"
elif [ -x "$HOME/cpenv/bin/gdb" ]; then
  MIMODE="gdb";  DBG="$HOME/cpenv/bin/gdb"
else
  MIMODE="gdb";  DBG="/usr/bin/gdb"
  echo "WARNING: no debugger found. Compiling will work, F5 won't."
  echo "         Install gdb without sudo (needs internet):"
  echo "         curl -Ls https://micro.mamba.pm/api/micromamba/linux-64/latest | tar -xvj bin/micromamba"
  echo "         ./bin/micromamba create -p ~/cpenv -c conda-forge gdb"
fi

# Install extensions into the home folder (some labs point VS Code at a
# read-only system extensions folder, so always pass --extensions-dir)
#   ms-vscode.cpptools  -> IntelliSense + debugger
EXTDIR="$HOME/.vscode/extensions"
EXTENSIONS="ms-vscode.cpptools"
if command -v code >/dev/null; then
  mkdir -p "$EXTDIR"
  INSTALLED=$(code --extensions-dir "$EXTDIR" --list-extensions 2>/dev/null)
  for ext in $EXTENSIONS; do
    if ! echo "$INSTALLED" | grep -qix "$ext"; then
      echo "Installing $ext..."
      code --install-extension "$ext" --extensions-dir "$EXTDIR" \
        || echo "WARNING: failed to install $ext (no internet?). Try a .vsix."
    fi
  done
  # Add a 'codecpp' alias that opens VS Code with the home extensions folder
  # (plain 'code' is left untouched)
  if ! grep -q '^alias codecpp=' "$HOME/.bashrc" 2>/dev/null; then
    echo "alias codecpp='code --extensions-dir \"$EXTDIR\"'" >> "$HOME/.bashrc"
    echo "Added a 'codecpp' alias to ~/.bashrc (open a new terminal for it to apply)."
  fi
fi

mkdir -p .vscode

cat > .vscode/c_cpp_properties.json <<EOF
{
  "configurations": [{
    "name": "Linux",
    "compilerPath": "$GXX",
    "cStandard": "c17",
    "cppStandard": "c++23",
    "intelliSenseMode": "linux-gcc-x64"
  }],
  "version": 4
}
EOF

cat > .vscode/tasks.json <<EOF
{
  "version": "2.0.0",
  "tasks": [{
    "label": "build",
    "type": "shell",
    "command": "$GXX",
    "args": ["-std=$STD", "-g", "-O0", "-Wall",
             "-fsanitize=address,undefined", "-D_GLIBCXX_DEBUG",
             "\${file}", "-o", "\${fileDirname}/\${fileBasenameNoExtension}"],
    "group": { "kind": "build", "isDefault": true },
    "problemMatcher": ["\$gcc"]
  }]
}
EOF

cat > .vscode/launch.json <<EOF
{
  "version": "0.2.0",
  "configurations": [{
    "name": "Debug",
    "type": "cppdbg",
    "request": "launch",
    "program": "\${fileDirname}/\${fileBasenameNoExtension}",
    "args": [],
    "cwd": "\${fileDirname}",
    "MIMode": "$MIMODE",
    "miDebuggerPath": "$DBG",
    "preLaunchTask": "build",
    "externalConsole": false
  }]
}
EOF

echo "Done. compiler: $GXX ($STD) | debugger: $DBG ($MIMODE)"
echo "Open with:  codecpp .   (in a new terminal; or: code --extensions-dir \"$EXTDIR\" .)"
echo "Ctrl+Shift+B = build, F5 = debug (type the input in the terminal)"
