#define _POSIX_C_SOURCE 200809L
#include <dirent.h>
#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <sys/wait.h>
#include <unistd.h>

static void fail(const char *operation) {
    perror(operation);
    exit(EXIT_FAILURE);
}

static void list_files(void) {
    DIR *dir = opendir(".");
    if (dir == NULL)
        fail("opendir");

    puts("Directory entries:");
    for (;;) {
        errno = 0;
        struct dirent *entry = readdir(dir);
        if (entry == NULL) {
            if (errno != 0)
                fail("readdir");
            break;
        }

        const char *name = entry->d_name;
        if (strcmp(name, ".") == 0 || strcmp(name, "..") == 0)
            continue;

        struct stat info;
        if (stat(name, &info) == -1)
            fail(name);
        printf("%s (%lld bytes)\n", name, (long long)info.st_size);
    }
    if (closedir(dir) == -1)
        fail("closedir");
}

int main(int argc, char **argv) {
    const char *file = argc > 1 ? argv[1] : "sample.txt";
    int fd = open(file, O_RDONLY);
    if (fd == -1)
        fail(file);
    printf("Opened %s for reading\n", file);
    if (close(fd) == -1)
        fail("close");
    puts("File descriptor closed");

    printf("Parent process ID: %ld\n", (long)getpid());
    fflush(stdout);  /* Do not duplicate the parent's buffered text. */
    pid_t child = fork();
    if (child == -1)
        fail("fork");

    if (child == 0) {
        printf("Child process ID: %ld\n", (long)getpid());
        puts("Child running ls -l");
        fflush(stdout);
        char *args[] = {"ls", "-l", NULL};
        execvp(args[0], args);
        fail("execvp");
    }

    int status;
    pid_t finished;
    do {
        finished = wait(&status);
    } while (finished == -1 && errno == EINTR);
    if (finished == -1)
        fail("wait");
    if (!WIFEXITED(status)) {
        fputs("Child did not exit normally\n", stderr);
        return EXIT_FAILURE;
    }
    printf("Child %ld exited with status %d\n",
           (long)finished, WEXITSTATUS(status));
    if (WEXITSTATUS(status) != 0)
        return EXIT_FAILURE;

    list_files();
    exit(EXIT_SUCCESS);
}
