#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <unistd.h>

#include "../drivers/memdev/rajos_memdev.h"

#define DEVICE_PATH "/dev/" RAJOS_MEMDEV_NAME

static int fail(const char *message)
{
    fprintf(stderr, "FAIL: %s\n", message);
    return EXIT_FAILURE;
}

int main(void)
{
    const char message[] = "hello from RAJOS";
    char received[sizeof(message)] = { 0 };
    char oversized[RAJOS_MEMDEV_BUFFER_SIZE + 1];
    void *inaccessible_memory;
    ssize_t result;
    int fd;

    fd = open(DEVICE_PATH, O_RDWR);
    if (fd < 0) {
        perror("open " DEVICE_PATH);
        return EXIT_FAILURE;
    }

    result = write(fd, message, sizeof(message) - 1);
    if (result != (ssize_t)(sizeof(message) - 1)) {
        perror("write");
        close(fd);
        return fail("write did not store the complete message");
    }

    if (lseek(fd, 0, SEEK_SET) != 0) {
        perror("lseek");
        close(fd);
        return fail("could not rewind before reading");
    }

    result = read(fd, received, sizeof(message) - 1);
    if (result != (ssize_t)(sizeof(message) - 1) ||
        memcmp(received, message, sizeof(message) - 1) != 0) {
        close(fd);
        return fail("read did not return the written message");
    }
    puts("PASS: bounded read/write round trip");

    if (read(fd, received, 1) != 0) {
        close(fd);
        return fail("read at end of data did not return EOF");
    }
    puts("PASS: read returns EOF at the end of data");

    if (lseek(fd, 0, SEEK_SET) != 0) {
        perror("lseek");
        close(fd);
        return fail("could not rewind before invalid-pointer checks");
    }
    inaccessible_memory = mmap(NULL, 4096, PROT_NONE,
                               MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    if (inaccessible_memory == MAP_FAILED) {
        perror("mmap");
        close(fd);
        return EXIT_FAILURE;
    }
    errno = 0;
    if (read(fd, inaccessible_memory, 1) != -1 || errno != EFAULT) {
        close(fd);
        return fail("read with an invalid user pointer did not return EFAULT");
    }
    errno = 0;
    if (write(fd, inaccessible_memory, 1) != -1 || errno != EFAULT) {
        close(fd);
        return fail("write with an invalid user pointer did not return EFAULT");
    }
    if (munmap(inaccessible_memory, 4096) != 0) {
        perror("munmap");
        close(fd);
        return EXIT_FAILURE;
    }

    if (lseek(fd, 0, SEEK_SET) != 0 ||
        read(fd, received, sizeof(message) - 1) !=
            (ssize_t)(sizeof(message) - 1) ||
        memcmp(received, message, sizeof(message) - 1) != 0) {
        close(fd);
        return fail("invalid-pointer write changed the stored data");
    }
    puts("PASS: invalid user pointers return EFAULT without changing data");

    if (lseek(fd, (off_t)sizeof(message), SEEK_SET) !=
        (off_t)sizeof(message)) {
        perror("lseek");
        close(fd);
        return fail("could not seek past the stored data");
    }
    errno = 0;
    if (write(fd, "x", 1) != -1 || errno != EINVAL) {
        close(fd);
        return fail("write beyond the current end did not return EINVAL");
    }
    puts("PASS: writes cannot create gaps in the stored data");

    memset(oversized, 'x', sizeof(oversized));
    if (lseek(fd, 0, SEEK_SET) != 0) {
        perror("lseek");
        close(fd);
        return fail("could not rewind before the capacity check");
    }
    result = write(fd, oversized, sizeof(oversized));
    if (result != RAJOS_MEMDEV_BUFFER_SIZE) {
        close(fd);
        return fail("oversized write was not limited to the buffer capacity");
    }
    errno = 0;
    if (write(fd, "x", 1) != -1 || errno != ENOSPC) {
        close(fd);
        return fail("write beyond capacity did not return ENOSPC");
    }
    puts("PASS: oversized writes are bounded and further writes return ENOSPC");

    if (close(fd) != 0) {
        perror("close");
        return EXIT_FAILURE;
    }
    puts("All character-device checks passed");
    return EXIT_SUCCESS;
}
