{ pkgs, lib, config, inputs, ... }:

{
  enterShell = ''
    clear
    if [ ! -d node_modules ]; then npm ci; fi
  '';
  languages.javascript = {
    enable = true;
    npm.enable = true;
  };
  packages = with pkgs; [
    pre-commit
    biome
  ] ++ lib.optionals (!pkgs.stdenv.isDarwin) [
    # Chromium for the screenshot helper. The script auto-detects this binary
    # from PATH, so no browser download is needed in this shell. nixpkgs
    # doesn't support Chromium on darwin, so this is Linux-only; on macOS the
    # screenshot script falls back to a local Playwright-managed Chromium.
    chromium
  ];
  scripts = {
    check.exec = ''
      pre-commit run --all-files
    '';
    dev.exec = ''
      npm run dev
    '';
    screenshot.exec = ''
      node scripts/screenshot.mjs "$@"
    '';
  };
}
