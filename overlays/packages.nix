{ inputs }:

_final: prev: {
  # Only replace the insecure pnpm pin while Vue still requests it.
  vue-language-server =
    let
      vue = prev.vue-language-server;
    in
    if (prev.lib.functionArgs vue.override) ? pnpm_11_27_0 then
      (vue.override { pnpm_11_27_0 = prev.pnpm_11; }).overrideAttrs (old: {
        # pnpm 11.29 checks workspace links during prune. Keep packages visible.
        preInstall = prev.lib.replaceStrings
          [ "mv packages packages.dontpruneme" "mv packages.dontpruneme packages" ]
          [ "" "" ]
          old.preInstall;
      })
    else
      vue;

  pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
    (_pyFinal: pyPrev: {
      # Remove once nixpkgs includes 3447c9dfb9f4 (flit-core 4.2 compatibility).
      flask-principal =
        let
          pkg = pyPrev.flask-principal;
        in
        if pkg.version == "0.5.0" && !(pkg ? postPatch) then
          pkg.overridePythonAttrs (_: {
            postPatch = ''
              substituteInPlace pyproject.toml \
              --replace-fail 'author = [{ name = "Ali Afshar" }]' 'authors = [{ name = "Ali Afshar" }]' \
              --replace-fail 'requires = ["flit_core<4"]' 'requires = ["flit_core"]'
            '';
          })
        else
          pkg;
    })
  ];
}
