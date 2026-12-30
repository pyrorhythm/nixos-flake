{ runCommandCC, pkg-config, gtk3, playerctl, waybar }:

runCommandCC "waybar-island" {
  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ gtk3 playerctl ];
} ''
  mkdir -p "$out/lib"
  $CC -std=c11 -Wall -Werror -fPIC -shared -Wl,-z,defs \
    -I${waybar.src}/resources/custom_modules/cffi_example \
    ${./island.c} -o "$out/lib/island.so" $(pkg-config --cflags --libs gtk+-3.0 playerctl)
''
