# Usage: bash tests/node-wrapper.sh WRAPPER_TEMPLATE
# Check that only files outside LOCAL_ROOT bypass Docker.
set -euo pipefail

directory=$(mktemp -d)
trap 'rm -rf "$directory"' EXIT
mkdir -p "$directory/bin" "$directory/app" "$directory/app-old"
touch "$directory/app/.env" "$directory/app/a.js" "$directory/app-old/a.js"
sed 's/__TARGET_CMD__/node/' "$1" > "$directory/wrapper"
for command in docker node; do
  printf '#!%s\necho "%s $*"\n' "$BASH" "$command" > "$directory/bin/$command"
done
chmod +x "$directory/bin/"*

expect() {
  local output
  output=$(cd "$directory/app" && PATH="$directory/bin:$PATH" LOCAL_ROOT="$1" bash "$directory/wrapper" "$2")
  [[ "$output" == "$3 "* ]] || { echo "FAILED: root=$1 argument=$2: $output" >&2; exit 1; }
}

expect "$directory/app" "$directory/app/a.js" docker
expect "$directory/app" "$directory/app" docker
expect "$directory/app/" "$directory/app/a.js" docker
expect "$directory/app" "$directory/app-old/a.js" node
echo "node-wrapper checks passed"
