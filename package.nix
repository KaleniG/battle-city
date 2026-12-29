{ lib
, stdenvNoCC
, makeWrapper
, makeDesktopItem
, copyDesktopItems
, retroarch
, coreutils
, libnotify
, unzip
  # Where the game is kept, e.g. "$HOME/Games/BattleCity". null: ~/.local/share/battle-city
, gameFolder ? null
}:

let
  # Only for this game; it isn't added to the system and shares no settings with a
  # RetroArch that is.
  emulator = retroarch.withCores (cores: [ cores.mesen ]);

  wrapperArgs = [
    "--set" "BATTLECITY_PACKAGED" "1"
    "--set" "BATTLECITY_CORE" "${emulator}/lib/retroarch/cores/mesen_libretro.so"
    "--set" "RETROARCH" "${emulator}/bin/retroarch"
    "--prefix" "PATH" ":" (lib.makeBinPath [ coreutils libnotify unzip ])
  ] ++ lib.optionals (gameFolder != null) [
    # Double quotes, so that $HOME in it works.
    "--run" ''export BATTLECITY_DIR="''${BATTLECITY_DIR:-${gameFolder}}"''
  ];
in
stdenvNoCC.mkDerivation {
  pname = "battle-city";
  version = "1.1.0";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [ ./battle-city ./icon.png ];
  };

  nativeBuildInputs = [ makeWrapper copyDesktopItems ];
  dontConfigure = true;
  dontBuild = true;

  desktopItems = [
    (makeDesktopItem {
      name = "battle-city";
      desktopName = "Battle City";
      comment = "The tank game from the arcade, 1985";
      exec = "battle-city";
      icon = "battle-city";
      categories = [ "Game" ];
      startupWMClass = "com.libretro.RetroArch";
    })
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 battle-city $out/bin/battle-city
    install -Dm644 icon.png $out/share/icons/hicolor/256x256/apps/battle-city.png
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/battle-city ${lib.escapeShellArgs wrapperArgs}
  '';

  meta = {
    description = "Launcher for the arcade version of Battle City (Namco, 1985), with RetroArch; the game itself is not included";
    homepage = "https://github.com/KaleniG/battle-city";
    license = lib.licenses.mit;
    mainProgram = "battle-city";
    platforms = lib.platforms.linux;
  };
}
