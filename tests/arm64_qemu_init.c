#include <stdio.h>
#include <string.h>
#include <sys/reboot.h>
#include <sys/utsname.h>
#include <unistd.h>

int main(void)
{
    struct utsname system_info;

    if (uname(&system_info) != 0) {
        perror("uname");
        return 1;
    }

    if (strcmp(system_info.machine, "aarch64") != 0 ||
        strcmp(system_info.release, "6.18.66") != 0) {
        fprintf(stderr, "[RAJOS] FAIL: machine=%s release=%s\n",
                system_info.machine, system_info.release);
        return 1;
    }

    printf("[RAJOS] PASS: machine=%s release=%s\n",
           system_info.machine, system_info.release);
    fflush(stdout);
    sync();

    if (reboot(RB_POWER_OFF) != 0) {
        perror("reboot");
        return 1;
    }

    return 1;
}
