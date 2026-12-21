#!/bin/sh
set -eu
export LC_ALL=C
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
cc -std=c11 -Wall -Wextra -Werror -pedantic src/unix_syscalls.c -o "$work/unix_syscalls"
echo 'PASS Compile with strict warnings'
mkdir "$work/files"
cd "$work/files"
printf 'Operating Systems\n' > sample.txt
printf 'UNIX\n' > notes.txt
: > 'empty file'
../unix_syscalls > ../log
grep -qx 'File descriptor closed' ../log
echo 'PASS Open and close the sample file'
parent=$(awk '/^Parent process ID:/ {print $4}' ../log)
child=$(awk '/^Child process ID:/ {print $4}' ../log)
test "$parent" -gt 0 && test "$child" -gt 0 && test "$child" -ne "$parent" || exit 1
echo 'PASS Parent and child have different process IDs'
grep -q '^[-rwx]* .*sample.txt$' ../log
echo 'PASS The child runs ls -l'
grep -qx "Child $child exited with status 0" ../log
awk '/exited with status 0/ {ok=1} /^Directory entries:/ {if(ok) found=1} END {exit !found}' ../log
echo 'PASS The parent waits for that child before listing files'
grep -Fqx 'sample.txt (18 bytes)' ../log
grep -Fqx 'notes.txt (5 bytes)' ../log
echo 'PASS Report exact file sizes using stat'
grep -Fqx 'empty file (0 bytes)' ../log
echo 'PASS Handle an empty file with a space in its name'
if ../unix_syscalls missing.txt > ../log 2>&1; then exit 1; fi
grep -q '^missing.txt:' ../log
echo 'PASS Report a missing file'
if PATH="$work/files" ../unix_syscalls > ../log 2>&1; then exit 1; fi
grep -q '^execvp:' ../log
grep -Eq 'exited with status [1-9]' ../log
echo 'PASS Propagate a failed exec through the child exit status'
