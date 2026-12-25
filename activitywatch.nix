{
  pkgs,
  inputs,
  ...
}:

let
  # Upstream nixpkgs packages aw-webui inside the ActivityWatch expression
  # without exposing it. Build the same pinned aw-webui with qutebrowser added
  # to its browser allowlist, then point aw-server-rust at it via --webpath.
  mediaSrc = pkgs.fetchFromGitHub {
    owner = "ActivityWatch";
    repo = "media";
    rev = "a45151442aa33ed13d4fff8163bbb9b9e7636cee";
    hash = "sha256-0ZtBlB10iGUkP4IIvq7MUISZ6WX47MLXM63wWIe/Y+Y=";
  };

  awWebui = pkgs.buildNpmPackage {
    pname = "aw-webui-qutebrowser";
    version = "0.14.2";

    src = pkgs.fetchFromGitHub {
      owner = "ActivityWatch";
      repo = "aw-webui";
      rev = "42fe89f07914b8190dc2f0cb59e0df1a976a1261";
      hash = "sha256-8EsTtAINwFrZV3/PaUkJY9VONHLk6Q8McjvMBZuhbWw=";
    };

    nodejs = pkgs.nodejs_22;
    npmDepsHash = "sha256-XJuIBFNdm8he7OF3X6Szxo74/usfIcwtrLPPY3HYnlU=";
    makeCacheWritable = true;
    npmFlags = [ "--legacy-peer-deps" ];

    # The fetched source has no .git, so hardcode the commit hash shown in the
    # developer settings (same substitution as nixpkgs' aw-webui package).
    postPatch = ''
      substituteInPlace vue.config.js \
        --replace-fail "child_process.execSync('git rev-parse --short HEAD').toString().trim()" '"42fe89f07914b8190dc2f0cb59e0df1a976a1261"'
      patch -p1 < ${inputs.quitebrowser-ext}/activitywatch/aw-webui-qutebrowser.patch
    '';

    installPhase = ''
      runHook preInstall
      mv dist $out
      install -Dm644 ${mediaSrc}/logo/logo.png $out/logo.png
      install -Dm644 ${mediaSrc}/logo/logo.svg $out/logo.svg
      runHook postInstall
    '';

    doCheck = true;
    checkPhase = ''
      runHook preCheck
      npm test
      runHook postCheck
    '';
  };
in
{
  services.activitywatch.extraOptions = [
    "--webpath"
    "${awWebui}"
  ];
}
