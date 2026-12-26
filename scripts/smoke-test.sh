#!/usr/bin/env bash
# Builds the site, serves it, and checks in a browser that every page in the
# sitemap is displayed: the style sheet, the images, the math and the diagrams.
# Run it in the shell which has the tools it needs:
#   nix develop .#smoke-test --command scripts/smoke-test.sh
set -euo pipefail
cd "$(dirname "$0")/.."

port=8798
origin="http://127.0.0.1:$port"
export AGENT_BROWSER_SESSION=blog-smoke-test
export AGENT_BROWSER_DEFAULT_TIMEOUT=10000
# The Chrome which agent-browser downloads does not run on NixOS.
if [ -z "${AGENT_BROWSER_EXECUTABLE_PATH:-}" ] && chrome=$(command -v google-chrome); then
  export AGENT_BROWSER_EXECUTABLE_PATH=$chrome
fi

tmp=$(mktemp -d)
server=
# shellcheck disable=SC2329 # called by the trap
cleanup() {
  agent-browser close >/dev/null 2>&1 || true
  if [ -n "$server" ]; then kill "$server" 2>/dev/null || true; fi
  rm -rf "$tmp"
}
trap cleanup EXIT

# An older server left on the port would be tested in place of this build.
if curl --silent --output /dev/null "$origin"; then
  echo "port $port is already in use" >&2
  exit 1
fi

# The URLs of the style sheet and the images contain the base URL, so a build
# for production would load them from the live site.
zola build --base-url "$origin" --output-dir "$tmp/public"
# It would read the config.toml of Zola in this directory as its own.
(cd "$tmp" && exec static-web-server --host 127.0.0.1 --port "$port" \
  --root "$tmp/public" --page404 "$tmp/public/404.html" --log-level error) &
server=$!
curl --silent --output /dev/null --retry 20 --retry-delay 1 --retry-connrefused "$origin"

failed=0
report() { # <ok or not> <what>
  if [ "$1" = 0 ]; then echo "OK   $2"; else echo "FAIL $2"; failed=1; fi
}

respond() { # <path> <status> <text in the body>
  local status ok=0
  status=$(curl --silent --output "$tmp/body" --write-out '%{http_code}' "$origin$1")
  [ "$status" = "$2" ] && grep -qF -- "$3" "$tmp/body" || ok=1
  report "$ok" "$1 -> $status (expected $2)"
}
respond / 200 'きりのはのべる'
respond /smoke-test-not-found 404 '存在しないかすでに削除されたページです。'
respond /rss.xml 200 '<rss'
respond /robots.txt 200 'Sitemap:'

# What is wrong with the open page, one problem a line. Images outside of this
# site are left out, because they can fail for reasons unrelated to the change.
problems='(() => {
  const found = [];
  const css = [...document.styleSheets].find((s) => s.href === location.origin + "/base.css");
  if (!css || css.cssRules.length === 0) found.push("base.css is not loaded");
  for (const image of document.images) {
    image.loading = "eager";
    if (new URL(image.src, location.href).origin !== location.origin) continue;
    if (!image.complete || image.naturalWidth === 0) found.push("image is not loaded: " + image.src);
  }
  // KaTeX leaves math as it is written if it has an error.
  const texts = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT);
  while (texts.nextNode()) {
    const text = texts.currentNode;
    if (text.data.includes("$$") && !text.parentElement.closest("pre, code, script, style"))
      found.push("math is not drawn: " + text.data.trim().slice(0, 80));
  }
  for (const diagram of document.querySelectorAll("pre.mermaid"))
    if (!diagram.querySelector("svg:not([aria-roledescription=error])"))
      found.push("diagram is not drawn: " + diagram.textContent.trim().slice(0, 80));
  if (location.pathname === "/sample/") {
    if (!document.querySelector(".katex")) found.push("no math on the page");
    if (!document.querySelector("pre.mermaid")) found.push("no diagram on the page");
  }
  return found.join("\n");
})()'

browse() { # <url>
  agent-browser open "$1" >/dev/null && agent-browser wait --fn "$problems === ''" >/dev/null
}

# Keep the visits of this test out of Google Analytics. The font is not needed.
agent-browser open about:blank >/dev/null
agent-browser network route '**googletagmanager.com**' --abort >/dev/null
agent-browser network route '**fonts.googleapis.com**' --abort >/dev/null

grep -oP '<loc>\K[^<]+' "$tmp/public/sitemap.xml" >"$tmp/pages"
grep -qxF "$origin/sample/" "$tmp/pages" # the page which has math and a diagram
while read -r page; do
  ok=0
  # KaTeX and mermaid come from a CDN: try once more before giving up.
  browse "$page" </dev/null || browse "$page" </dev/null || ok=1
  report "$ok" "$page in the browser"
  if [ "$ok" != 0 ]; then
    agent-browser eval "$problems" </dev/null || true
    agent-browser errors </dev/null || true
  fi
done <"$tmp/pages"

exit "$failed"
