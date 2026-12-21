#!/bin/sh
set -eu
export LC_ALL=C
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
cc -std=c11 -Wall -Wextra -Werror -pedantic src/unix_syscalls.c -o "$work/unix_syscalls"
mkdir "$work/files"
cd "$work/files"
printf 'Operating Systems\n' > sample.txt
printf 'UNIX\n' > notes.txt
../unix_syscalls sample.txt
