# UNIX System Calls

This C program demonstrates file access, process creation, program execution and directory traversal. The parent waits for the child to finish before it reports file sizes.

## Run on Linux

Use a C11 compiler and a POSIX shell. The demo compiles the program and creates two sample files in a temporary directory. Run these commands from the repository root.

```sh
sh src/components/demo.sh
sh src/components/test.sh
```

The same commands are available as `npm start` and `npm test` if npm is installed. No external packages are required.

To try an existing file in the current directory, compile and run the program directly.

```sh
cc -std=c11 -Wall -Wextra -pedantic src/unix_syscalls.c -o unix_syscalls
./unix_syscalls README.md
```

## What happens

1. The program opens the named file for reading and closes its descriptor with `close()`.
2. The parent prints its ID with `getpid()` and calls `fork()`. The child prints its own ID.
3. The child calls `execvp()` to run `ls -l`. The parent calls `wait()` and checks that this child exited normally with status zero.
4. The parent uses `opendir()`, `readdir()` and `stat()` to show the size of each entry except `.` and `..`. It calls `closedir()` and finishes with `exit()`.

## Observations

The child and parent had different process IDs. The ID returned by `wait()` matched the child. The child finished with status 0. The directory scan reported 5 bytes for `notes.txt` and 18 for `sample.txt`, matching the listing from `ls -l`.

[Terminal output](output/run.txt) · [Nine local checks](output/tests.txt) · [C source](src/unix_syscalls.c)

The checks include an empty file, a file name containing a space, a missing file and a failed call to `execvp()`. Process IDs and entry order can vary. The PNGs in `output/` render the recorded terminal output. Open `public/index.html` locally to view it.
