#define _GNU_SOURCE

#include <errno.h>
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <unistd.h>

#define THREAD_COUNT 4
#define INCREMENTS_PER_THREAD 10000

struct thread_state {
    int error;
};

static pthread_mutex_t counter_lock = PTHREAD_MUTEX_INITIALIZER;
static unsigned long protected_counter;

static int print_child_status(pid_t child)
{
    char path[64];
    char line[256];
    FILE *status_file;
    int path_length;
    int found_state = 0;

    path_length = snprintf(path, sizeof(path), "/proc/%ld/status", (long)child);
    if (path_length < 0 || (size_t)path_length >= sizeof(path)) {
        fprintf(stderr, "child status path is too long\n");
        return -1;
    }

    status_file = fopen(path, "r");
    if (status_file == NULL) {
        perror("fopen child status");
        return -1;
    }

    while (fgets(line, sizeof(line), status_file) != NULL) {
        if (strncmp(line, "Name:", 5) == 0 ||
            strncmp(line, "State:", 6) == 0 ||
            strncmp(line, "PPid:", 5) == 0) {
            fputs(line, stdout);
            if (strncmp(line, "State:", 6) == 0)
                found_state = 1;
        }
    }

    if (ferror(status_file)) {
        perror("read child status");
        fclose(status_file);
        return -1;
    }
    fclose(status_file);

    if (!found_state) {
        fprintf(stderr, "child state was not present in %s\n", path);
        return -1;
    }
    return 0;
}

static int process_memory_demo(void)
{
    const char child_message[] = "child: changed its private mapping\n";
    char *mapping = MAP_FAILED;
    long page_size;
    int gate[2] = { -1, -1 };
    char token = 'x';
    pid_t child = -1;
    int status;
    int result = EXIT_FAILURE;

    page_size = sysconf(_SC_PAGESIZE);
    if (page_size <= 0) {
        fprintf(stderr, "could not determine the page size\n");
        goto out;
    }

    mapping = mmap(NULL, (size_t)page_size, PROT_READ | PROT_WRITE,
                   MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    if (mapping == MAP_FAILED) {
        perror("mmap");
        goto out;
    }
    strcpy(mapping, "parent");

    if (pipe(gate) != 0) {
        perror("pipe");
        goto out;
    }

    child = fork();
    if (child < 0) {
        perror("fork");
        goto out;
    }
    if (child == 0) {
        close(gate[1]);
        if (read(gate[0], &token, 1) != 1)
            _exit(2);
        strcpy(mapping, "child");
        if (write(STDOUT_FILENO, child_message,
                  sizeof(child_message) - 1) !=
            (ssize_t)(sizeof(child_message) - 1))
            _exit(3);
        close(gate[0]);
        _exit(0);
    }

    close(gate[0]);
    gate[0] = -1;
    printf("fork: child pid=%ld; child waits on a pipe\n", (long)child);
    if (print_child_status(child) != 0)
        goto out;

    if (write(gate[1], &token, 1) != 1) {
        perror("release child");
        goto out;
    }
    close(gate[1]);
    gate[1] = -1;

    while (waitpid(child, &status, 0) < 0) {
        if (errno == EINTR)
            continue;
        perror("waitpid");
        goto out;
    }
    child = -1;
    if (!WIFEXITED(status) || WEXITSTATUS(status) != 0) {
        fprintf(stderr, "child did not exit successfully\n");
        goto out;
    }

    printf("waitpid: child exited; parent mapping is \"%s\"\n", mapping);
    if (strcmp(mapping, "parent") != 0) {
        fprintf(stderr, "child's private write changed the parent mapping\n");
        goto out;
    }
    puts("PASS: forked process retained a private copy-on-write mapping");
    result = EXIT_SUCCESS;

out:
    if (child > 0) {
        pid_t waited;

        if (gate[1] >= 0)
            close(gate[1]);
        do {
            waited = waitpid(child, NULL, 0);
        } while (waited < 0 && errno == EINTR);
        if (waited < 0)
            perror("waitpid during cleanup");
    }
    if (gate[0] >= 0)
        close(gate[0]);
    if (gate[1] >= 0)
        close(gate[1]);
    if (mapping != MAP_FAILED && munmap(mapping, (size_t)page_size) != 0) {
        perror("munmap");
        result = EXIT_FAILURE;
    }
    return result;
}

static void *increment_counter(void *argument)
{
    struct thread_state *state = argument;
    unsigned int i;

    for (i = 0; i < INCREMENTS_PER_THREAD; i++) {
        state->error = pthread_mutex_lock(&counter_lock);
        if (state->error != 0)
            return NULL;
        protected_counter++;
        state->error = pthread_mutex_unlock(&counter_lock);
        if (state->error != 0)
            return NULL;
    }
    return NULL;
}

static int mutex_demo(void)
{
    pthread_t threads[THREAD_COUNT];
    struct thread_state states[THREAD_COUNT] = { { 0 } };
    unsigned int created = 0;
    unsigned int i;
    int error;
    int result = EXIT_FAILURE;

    for (i = 0; i < THREAD_COUNT; i++) {
        error = pthread_create(&threads[i], NULL, increment_counter,
                               &states[i]);
        if (error != 0) {
            fprintf(stderr, "pthread_create: %s\n", strerror(error));
            goto join_threads;
        }
        created++;
    }

    result = EXIT_SUCCESS;
join_threads:
    for (i = 0; i < created; i++) {
        error = pthread_join(threads[i], NULL);
        if (error != 0) {
            fprintf(stderr, "pthread_join: %s\n", strerror(error));
            result = EXIT_FAILURE;
        }
        if (states[i].error != 0) {
            fprintf(stderr, "thread lock operation: %s\n",
                    strerror(states[i].error));
            result = EXIT_FAILURE;
        }
    }

    if (result == EXIT_SUCCESS) {
        unsigned long expected =
            (unsigned long)THREAD_COUNT * INCREMENTS_PER_THREAD;

        if (protected_counter != expected) {
            fprintf(stderr, "counter mismatch: got %lu, expected %lu\n",
                    protected_counter, expected);
            result = EXIT_FAILURE;
        } else {
            printf("PASS: mutex-protected counter = %lu\n", protected_counter);
        }
    }

    error = pthread_mutex_destroy(&counter_lock);
    if (error != 0) {
        fprintf(stderr, "pthread_mutex_destroy: %s\n", strerror(error));
        result = EXIT_FAILURE;
    }
    return result;
}

int main(void)
{
    if (process_memory_demo() != EXIT_SUCCESS)
        return EXIT_FAILURE;
    if (mutex_demo() != EXIT_SUCCESS)
        return EXIT_FAILURE;
    return EXIT_SUCCESS;
}
