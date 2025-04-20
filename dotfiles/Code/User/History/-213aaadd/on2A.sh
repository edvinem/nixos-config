#!/usr/bin/env bash

declare -A colors=(
  [base00]="222633"
  [base01]="474952"
  [base02]="6c6c70"
  [base03]="918f8f"
  [base04]="b6b2ae"
  [base05]="dbd4cd"
  [base06]="e1dbd4"
  [base07]="e6e1dc"
  [base08]="6f7797"
  [base09]="6777a7"
  [base0A]="5a7d8c"
  [base0B]="76768c"
  [base0C]="687999"
  [base0D]="dcd4cc"
  [base0E]="6b7993"
  [base0F]="6d7991"
)

for name in "${!colors[@]}"; do
  hex=${colors[$name]}
  r=$((16#${hex:0:2}))
  g=$((16#${hex:2:2}))
  b=$((16#${hex:4:2}))
  printf "\e[48;2;%d;%d;%dm  \e[0m %s #%s\n" "$r" "$g" "$b" "$name" "$hex"
done
