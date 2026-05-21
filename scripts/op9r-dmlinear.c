// Minimal static device-mapper linear table creator for Android recovery.
// Usage:
//   op9r-dmlinear <name> <backing_dev> <out_node> <seg_len> <target_start> [<seg_len> <target_start> ...]
// Example:
//   op9r-dmlinear odm_a /dev/block/sda15 /dev/block/dm-odm-a 68608 11466752 314368 1256448 ...
//
// It creates a read-only capable dm-linear device by loading table lines:
//   <logical_start> <seg_len> linear <backing_dev> <target_start>
// Then resumes the device and creates <out_node> with the returned dev major/minor.

#define _GNU_SOURCE
#include <errno.h>
#include <fcntl.h>
#include <linux/dm-ioctl.h>
#include <stdarg.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <sys/stat.h>
#include <sys/sysmacros.h>
#include <sys/types.h>
#include <unistd.h>

#ifndef DM_MAX_TYPE_NAME
#define DM_MAX_TYPE_NAME 16
#endif

static void die(const char *fmt, ...) {
    va_list ap;
    va_start(ap, fmt);
    vfprintf(stderr, fmt, ap);
    va_end(ap);
    if (errno) fprintf(stderr, ": %s", strerror(errno));
    fputc('\n', stderr);
    exit(1);
}

static void *zalloc(size_t n) {
    void *p = calloc(1, n);
    if (!p) die("calloc %zu", n);
    return p;
}

static int open_dm(void) {
    int fd = open("/dev/device-mapper", O_RDWR | O_CLOEXEC);
    if (fd >= 0) return fd;
    mkdir("/dev", 0755);
    mknod("/dev/device-mapper", S_IFCHR | 0600, makedev(10, 236));
    fd = open("/dev/device-mapper", O_RDWR | O_CLOEXEC);
    if (fd < 0) die("open /dev/device-mapper");
    return fd;
}

static void init_ioctl(struct dm_ioctl *dmi, size_t data_size, const char *name) {
    memset(dmi, 0, data_size);
    // OP9R recovery kernel reports device-mapper ioctl version 4.39.0.
    // Building on newer userspace may expose newer headers (e.g. 4.50.0),
    // which kernel rejects with "ioctl interface mismatch". Use the kernel's
    // accepted interface version explicitly.
    dmi->version[0] = 4;
    dmi->version[1] = 39;
    dmi->version[2] = 0;
    dmi->data_size = data_size;
    dmi->data_start = sizeof(struct dm_ioctl);
    if (name) snprintf(dmi->name, sizeof(dmi->name), "%s", name);
}

static int dm_ioctl_simple(int fd, unsigned long req, const char *name, struct dm_ioctl *out, size_t out_sz) {
    struct dm_ioctl local;
    struct dm_ioctl *dmi = out ? out : &local;
    size_t sz = out ? out_sz : sizeof(local);
    init_ioctl(dmi, sz, name);
    return ioctl(fd, req, dmi);
}

int main(int argc, char **argv) {
    if (argc < 6 || ((argc - 4) % 2) != 0) {
        fprintf(stderr, "Usage: %s <name> <backing_dev> <out_node> <seg_len> <target_start> [<seg_len> <target_start> ...]\n", argv[0]);
        return 2;
    }

    const char *name = argv[1];
    const char *backing = argv[2];
    const char *out_node = argv[3];
    int nseg = (argc - 4) / 2;

    int dmfd = open_dm();

    // Remove stale mapper if present; ignore errors.
    dm_ioctl_simple(dmfd, DM_DEV_REMOVE, name, NULL, 0);

    if (dm_ioctl_simple(dmfd, DM_DEV_CREATE, name, NULL, 0) < 0) {
        die("DM_DEV_CREATE %s", name);
    }

    size_t table_sz = sizeof(struct dm_ioctl) + nseg * (sizeof(struct dm_target_spec) + 256) + 4096;
    struct dm_ioctl *dmi = zalloc(table_sz);
    init_ioctl(dmi, table_sz, name);
    dmi->target_count = nseg;

    char *cursor = ((char *)dmi) + dmi->data_start;
    uint64_t logical = 0;
    for (int i = 0; i < nseg; i++) {
        uint64_t len = strtoull(argv[4 + i * 2], NULL, 0);
        uint64_t target = strtoull(argv[5 + i * 2], NULL, 0);
        struct dm_target_spec *spec = (struct dm_target_spec *)cursor;
        spec->sector_start = logical;
        spec->length = len;
        snprintf(spec->target_type, sizeof(spec->target_type), "linear");
        char *params = cursor + sizeof(struct dm_target_spec);
        int plen = snprintf(params, 256, "%s %llu", backing, (unsigned long long)target);
        if (plen < 0 || plen >= 256) die("params too long");
        size_t next = sizeof(struct dm_target_spec) + (size_t)plen + 1;
        next = (next + 7) & ~((size_t)7);
        spec->next = (i == nseg - 1) ? 0 : (uint32_t)next;
        cursor += next;
        logical += len;
    }

    if (ioctl(dmfd, DM_TABLE_LOAD, dmi) < 0) {
        int saved = errno;
        dm_ioctl_simple(dmfd, DM_DEV_REMOVE, name, NULL, 0);
        errno = saved;
        die("DM_TABLE_LOAD %s", name);
    }
    free(dmi);

    struct dm_ioctl info;
    if (dm_ioctl_simple(dmfd, DM_DEV_SUSPEND, name, &info, sizeof(info)) < 0) {
        int saved = errno;
        dm_ioctl_simple(dmfd, DM_DEV_REMOVE, name, NULL, 0);
        errno = saved;
        die("DM_DEV_SUSPEND/resume %s", name);
    }

    unsigned maj = major(info.dev);
    unsigned min = minor(info.dev);
    unlink(out_node);
    if (mknod(out_node, S_IFBLK | 0600, makedev(maj, min)) < 0) {
        die("mknod %s major=%u minor=%u", out_node, maj, min);
    }

    printf("created %s name=%s major=%u minor=%u sectors=%llu segments=%d\n",
           out_node, name, maj, min, (unsigned long long)logical, nseg);
    close(dmfd);
    return 0;
}
