hosts:

let
  runners = {
    aarch64-darwin = "macos-latest";
    x86_64-linux = "ubuntu-latest";
  };

  systemFor =
    name:
    if builtins.match "[a-zA-Z0-9][a-zA-Z0-9._-]*" name == null then
      throw "Invalid profile name: ${name}"
    else
      hosts.${name}.system;

  groups = builtins.groupBy systemFor (builtins.attrNames hosts);
in
if hosts == { } then
  throw "No hosts discovered"
else
  {
    include = map (system: {
      inherit system;
      runner = runners.${system} or (throw "Unsupported host system: ${system}");
      profiles = groups.${system};
    }) (builtins.attrNames groups);
  }
