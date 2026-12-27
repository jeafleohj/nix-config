{ inputs }:

_final: prev: {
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
