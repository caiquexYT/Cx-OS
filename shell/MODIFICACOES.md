# Modificações em relação ao projeto de origem

Base: Caelestia shell v2.6.0 (https://github.com/caelestia-dots/shell), GPL-3.0-only.
O Cx OS continua sob a GPL-3.0-only (arquivo LICENSE). O histórico do git mostra cada mudança.

Data: 2026-12-24. Mudanças: renomeação para Cx OS, marca e papel de parede próprios,
remoção de imagens sem licença declarada e do empacotamento Nix, comando `cxos`.
Cada arquivo com conteúdo alterado traz um aviso no topo.

## Arquivos novos

- cli/cxos
- plugin/src/CxOS/Config/fontbuilder.hpp
- plugin/src/CxOS/State/CMakeLists.txt

## Arquivos removidos

- .envrc
- .github/CONTRIBUTING.md
- .github/ISSUE_TEMPLATE/config.yml
- .github/ISSUE_TEMPLATE/crash.yml
- .github/ISSUE_TEMPLATE/feature.yml
- .github/ISSUE_TEMPLATE/issue.yml
- .github/actions/verify-checks/action.yml
- .github/scopes.txt
- .github/workflows/build.yml
- .github/workflows/check-format.yml
- .github/workflows/check-issue-title.yml
- .github/workflows/check-pr-title.yml
- .github/workflows/detect-changes.yml
- .github/workflows/lint.yml
- .github/workflows/release.yml
- .github/workflows/update-flake-inputs.yml
- .github/workflows/update-image.yml
- assets/bongocat.gif
- assets/dino.png
- assets/kurukuru.gif
- flake.lock
- flake.nix
- modules/nexus/common/AnimatedLogo.qml
- nix/default.nix
- nix/hm-module.nix
- plugin/src/Caelestia/Config/fontbuilder.hpp
- plugin/src/Caelestia/State/CMakeLists.txt

## Arquivos só movidos (conteúdo igual)

- README.md -> README.upstream.md
- plugin/src/Caelestia/Blobs/shaders/blob.frag -> plugin/src/CxOS/Blobs/shaders/blob.frag
- plugin/src/Caelestia/Blobs/shaders/blob.vert -> plugin/src/CxOS/Blobs/shaders/blob.vert
- plugin/src/Caelestia/Components/shaders/roundedmask.frag -> plugin/src/CxOS/Components/shaders/roundedmask.frag
- plugin/src/Caelestia/Components/shaders/roundedmask.vert -> plugin/src/CxOS/Components/shaders/roundedmask.vert
- plugin/src/Caelestia/Shaders/chromatic-bloom.frag -> plugin/src/CxOS/Shaders/chromatic-bloom.frag
- plugin/src/Caelestia/Shaders/colour-distance.frag -> plugin/src/CxOS/Shaders/colour-distance.frag
- plugin/src/Caelestia/Shaders/crossfade.frag -> plugin/src/CxOS/Shaders/crossfade.frag
- plugin/src/Caelestia/Shaders/crosshatch.frag -> plugin/src/CxOS/Shaders/crosshatch.frag
- plugin/src/Caelestia/Shaders/crosswarp.frag -> plugin/src/CxOS/Shaders/crosswarp.frag
- plugin/src/Caelestia/Shaders/directional-wipe.frag -> plugin/src/CxOS/Shaders/directional-wipe.frag
- plugin/src/Caelestia/Shaders/directional.frag -> plugin/src/CxOS/Shaders/directional.frag
- plugin/src/Caelestia/Shaders/fade-colour.frag -> plugin/src/CxOS/Shaders/fade-colour.frag
- plugin/src/Caelestia/Shaders/glitch-displace.frag -> plugin/src/CxOS/Shaders/glitch-displace.frag
- plugin/src/Caelestia/Shaders/glitch.frag -> plugin/src/CxOS/Shaders/glitch.frag
- plugin/src/Caelestia/Shaders/heat-melt.frag -> plugin/src/CxOS/Shaders/heat-melt.frag
- plugin/src/Caelestia/Shaders/ink-splash.frag -> plugin/src/CxOS/Shaders/ink-splash.frag
- plugin/src/Caelestia/Shaders/inkwell-drop.frag -> plugin/src/CxOS/Shaders/inkwell-drop.frag
- plugin/src/Caelestia/Shaders/iris.frag -> plugin/src/CxOS/Shaders/iris.frag
- plugin/src/Caelestia/Shaders/morph.frag -> plugin/src/CxOS/Shaders/morph.frag
- plugin/src/Caelestia/Shaders/parametric-glitch.frag -> plugin/src/CxOS/Shaders/parametric-glitch.frag
- plugin/src/Caelestia/Shaders/passthrough.vert -> plugin/src/CxOS/Shaders/passthrough.vert
- plugin/src/Caelestia/Shaders/perlin.frag -> plugin/src/CxOS/Shaders/perlin.frag
- plugin/src/Caelestia/Shaders/pixelate.frag -> plugin/src/CxOS/Shaders/pixelate.frag
- plugin/src/Caelestia/Shaders/pixelfade-wave.frag -> plugin/src/CxOS/Shaders/pixelfade-wave.frag
- plugin/src/Caelestia/Shaders/plasma-flow.frag -> plugin/src/CxOS/Shaders/plasma-flow.frag
- plugin/src/Caelestia/Shaders/polka-dots-curtain.frag -> plugin/src/CxOS/Shaders/polka-dots-curtain.frag
- plugin/src/Caelestia/Shaders/puzzle-right.frag -> plugin/src/CxOS/Shaders/puzzle-right.frag
- plugin/src/Caelestia/Shaders/random-squares.frag -> plugin/src/CxOS/Shaders/random-squares.frag
- plugin/src/Caelestia/Shaders/smoke.frag -> plugin/src/CxOS/Shaders/smoke.frag
- plugin/src/Caelestia/Shaders/soft-warp-fade.frag -> plugin/src/CxOS/Shaders/soft-warp-fade.frag
- plugin/src/Caelestia/Shaders/voronoi-shatter.frag -> plugin/src/CxOS/Shaders/voronoi-shatter.frag
- plugin/src/Caelestia/Shaders/zoom-blur-pull.frag -> plugin/src/CxOS/Shaders/zoom-blur-pull.frag

## Alterados sem aviso no próprio arquivo (formato sem comentário ou binário)

- assets/logo.svg
- assets/wallpaper.webp
