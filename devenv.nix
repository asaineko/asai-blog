{ inputs, pkgs, ... }:

let
  nodePkgs = inputs.node-nixpkgs.legacyPackages.${pkgs.stdenv.hostPlatform.system};
  nodejs = nodePkgs.nodejs_24;
in
{
  env = pkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
    LANG = "en_US.UTF-8";
    LC_ALL = "en_US.UTF-8";
    LOCALE_ARCHIVE = "${pkgs.glibcLocales}/lib/locale/locale-archive";
    CHROMIUM_PATH = pkgs.lib.getExe pkgs.chromium;
    MINIFLARE_WORKERD_PATH = toString (
      pkgs.writeShellScript "asai-workerd" ''
        set -e
        workerd_path=$(${nodejs}/bin/node --input-type=module -e '
          import { createRequire } from "node:module";
          const fromPlugin = createRequire(import.meta.resolve("@cloudflare/vite-plugin"));
          const fromMiniflare = createRequire(fromPlugin.resolve("miniflare"));
          process.stdout.write(fromMiniflare("workerd").default);
        ')
        # workerd would otherwise re-exec /proc/self/exe, which points to the Nix loader.
        export GLIBC_TUNABLES="''${GLIBC_TUNABLES:+$GLIBC_TUNABLES:}glibc.pthread.rseq=0"
        exec ${pkgs.stdenv.cc.bintools.dynamicLinker} \
          "$workerd_path" "$@"
      ''
    );
  };

  packages =
    with pkgs;
    [
      just
      poppler-utils
      yaml-language-server
      package-version-server
      vscode-css-languageserver
      vscode-json-languageserver
    ]
    ++ lib.optional (lib.meta.availableOn stdenv.hostPlatform nodePkgs.cf) nodePkgs.cf;

  languages = {
    elm = {
      enable = true;
      lsp.enable = true;
    };
    haskell = {
      enable = true;
      package = pkgs.haskellPackages.ghcWithPackages (p: [
        p.hakyll
        p.pandoc
        p.aeson
        p.blaze-html
        p.clay
      ]);
      cabal.enable = true;
      lsp.enable = true;
      stack.enable = true;
    };
    javascript = {
      enable = true;
      package = nodejs;
      corepack.enable = true;
    };
    python = {
      enable = true;
      package = pkgs.python314.withPackages (p: [
        p.fonttools
        p.brotli
        p.pytest
        p.pytest-playwright
        p.pytest-xdist
      ]);
      lsp.enable = true;
    };
  };

  git-hooks = {
    enable = true;
    hooks = {
      convco.enable = true;
      ruff.enable = true;
      shfmt = {
        enable = true;
        settings = {
          indent = 2;
          case-indent = true;
        };
      };
      nixfmt.enable = true;
      ormolu.enable = true;
      pyright.enable = true;
      shellcheck.enable = true;
      elm-format.enable = true;
    };
  };
}
