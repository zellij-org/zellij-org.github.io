{ lib
, stdenv
, fetchurl
, autoPatchelfHook
, glibc
}:

let
  system = stdenv.hostPlatform.system;
  target = {
    x86_64-linux = "x86_64-unknown-linux-gnu";
    aarch64-linux = "aarch64-unknown-linux-gnu";
  }.${system} or (throw "mdbook-llms: unsupported platform ${system}");
  hashes = {
    x86_64-linux = "sha256-HmZqaZaxqsthQUt6yFJSG0VPinO/mgxB8LX9oBoDGIs=";
    aarch64-linux = "sha256-MSARMDhUkAX3OtWMiqCaoAQ60JGcsNvwga0ctRsXO9E=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "mdbook-llms";
  version = "0.4.1";

  src = fetchurl {
    url = "https://github.com/ttdonovan/mdbook-llms/releases/download/v${finalAttrs.version}/mdbook-llms-v${finalAttrs.version}-${target}.tar.gz";
    hash = hashes.${system};
  };

  sourceRoot = "mdbook-llms-v${finalAttrs.version}-${target}";

  nativeBuildInputs = [ autoPatchelfHook ];
  buildInputs = [ (lib.getLib glibc) stdenv.cc.cc.lib ];

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 mdbook-llms $out/bin/mdbook-llms
    install -Dm755 mdbook-strip-frontmatter $out/bin/mdbook-strip-frontmatter
    runHook postInstall
  '';

  meta = {
    description = "mdBook 0.5 renderer that generates llms.txt, llms-full.txt and per-page Markdown";
    homepage = "https://github.com/ttdonovan/mdbook-llms";
    license = lib.licenses.mit;
    mainProgram = "mdbook-llms";
    platforms = [ "x86_64-linux" "aarch64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
