// SPDX-License-Identifier: GPL-2.0-or-later
// Native port of the plaintext image mapping in scripts/prepare.py.
// pread works on seekable Android document descriptors without copying the
// collection into app storage. Never give these buffers execute permission.
#define _FILE_OFFSET_BITS 64
#define _POSIX_C_SOURCE 200809L
#include <elf.h>
#include <errno.h>
#include <fcntl.h>
#include <inttypes.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>
#include "squashfuse.h"

typedef struct {
    int fd;
    sqfs *archive;
    sqfs_inode node;
} Reader;

static const char *titles[] = {"eboot.bin", "big2-ps4_Shipping.elf", "big3-ps4_Shipping.elf"};

#if __BYTE_ORDER__ != __ORDER_LITTLE_ENDIAN__
#error Little-endian host required
#endif
enum { MAX_IMAGE = 128 * 1024 * 1024, MAX_HEADERS = 256 };
typedef struct { uint64_t flags, offset, size, unpacked; } Segment;
typedef struct { uint8_t *bytes; size_t length; uint64_t entry; unsigned loads; } Image;

static bool read_at(Reader *source, uint64_t offset, void *target, size_t length) {
    if (offset > INT64_MAX - length) return false;
    if (source->archive) {
        uint64_t size = source->node.xtra.reg.file_size;
        if (offset > size || length > size - offset) return false;
        sqfs_off_t n = length;
        return sqfs_read_range(source->archive, &source->node, offset, &n, target) == SQFS_OK &&
               n == (sqfs_off_t)length;
    }
    while (length) {
        ssize_t got = pread(source->fd, target, length, (off_t)offset);
        if (got < 0 && errno == EINTR) continue;
        if (got <= 0) return false;
        target = (uint8_t *)target + got;
        offset += got;
        length -= got;
    }
    return true;
}

static const char *map_image(Reader *source, Image *result) {
    uint8_t prefix[32];
    if (!read_at(source, 0, prefix, sizeof(prefix))) return "Datei nicht lesbar oder nicht direkt zugreifbar";
    Segment segments[MAX_HEADERS];
    bool self = memcmp(prefix, "\x4f\x15\x3d\x1d", 4) == 0;
    unsigned count = self ? prefix[24] + 256u * prefix[25] : 0;
    if (count > MAX_HEADERS) return "Zu viele Segmente";
    size_t base = self ? 32 + sizeof(Segment) * count : 0;
    if (self && !read_at(source, 32, segments, count * sizeof(Segment))) return "Segmenttabelle fehlt";
    Elf64_Ehdr header;
    Elf64_Phdr ph[MAX_HEADERS];
    if (!read_at(source, base, &header, sizeof(header)) ||
        memcmp(header.e_ident, "\177ELF\002\001\001", 7) || header.e_machine != EM_X86_64 ||
        !header.e_phnum || header.e_phnum >= MAX_HEADERS || header.e_phentsize != sizeof(*ph) ||
        header.e_phoff > MAX_IMAGE || !read_at(source, base + header.e_phoff, ph, header.e_phnum * sizeof(*ph)))
        return "Kein lesbares x86-64-Programm";
    bool present[MAX_HEADERS] = {false};
    uint64_t offsets[MAX_HEADERS] = {0};
    for (unsigned i = 0; i < count; ++i) {
        Segment *s = &segments[i];
        if (!(s->flags & 0x800)) continue;
        if (s->flags & 10) return "Nur unverschlüsselte, entpackte Segmente werden unterstützt";
        unsigned n = (s->flags >> 20) & 4095;
        if (n >= header.e_phnum || present[n] || s->size != s->unpacked || s->size != ph[n].p_filesz)
            return "Ungültige Segmentzuordnung";
        present[n] = true;
        offsets[n] = s->offset;
    }
    bool entry = false;
    size_t total = 0;
    unsigned loads = 0;
    for (unsigned i = 0; i < header.e_phnum; ++i) {
        Elf64_Phdr *p = &ph[i];
        if (p->p_type != PT_LOAD && p->p_type != 0x61000010) continue;
        if (p->p_filesz > p->p_memsz || p->p_vaddr > MAX_IMAGE ||
            p->p_memsz > MAX_IMAGE - p->p_vaddr ||
            (self && p->p_filesz && !present[i])) return "Ungültiger Speicherbereich";
        if (!self) offsets[i] = p->p_offset;
        if ((p->p_flags & PF_X) && header.e_entry >= p->p_vaddr &&
            header.e_entry - p->p_vaddr < p->p_filesz) entry = true;
        if (p->p_vaddr + p->p_memsz > total) total = p->p_vaddr + p->p_memsz;
        loads++;
    }
    if (!entry || !total) return "Kein gültiger Einstiegspunkt";
    uint8_t *image = calloc(1, total);
    if (!image) return "Zu wenig Arbeitsspeicher";
    for (unsigned i = 0; i < header.e_phnum; ++i) {
        Elf64_Phdr *p = &ph[i];
        if (p->p_type != PT_LOAD && p->p_type != 0x61000010) continue;
        if (!read_at(source, offsets[i], image + p->p_vaddr, p->p_filesz)) {
            free(image);
            return "Unvollständige Programmdatei";
        }
    }
    *result = (Image){image, total, header.e_entry, loads};
    return NULL;
}

// index -1 selects a single file, 0..2 select a title in the collection image.
static const char *load(int fd, int index, Image *result) {
    Reader reader = {.fd = fd};
    if (index == -1) return map_image(&reader, result);
    if (index < 0 || index > 2) return "Unbekannter Titel";
    sqfs fs;
    if (sqfs_init(&fs, fd, 0) != SQFS_OK) return "Kein lesbares Zstd-SquashFS";
    reader.archive = &fs;
    bool found = false;
    const char *error = "Programm im Abbild nicht gefunden";
    if (sqfs_inode_get(&fs, &reader.node, sqfs_inode_root(&fs)) == SQFS_OK &&
        sqfs_lookup_path(&fs, &reader.node, titles[index], &found) == SQFS_OK &&
        found && S_ISREG(reader.node.base.mode))
        error = map_image(&reader, result);
    sqfs_destroy(&fs);
    return error;
}

#ifdef __ANDROID__
#include <jni.h>
JNIEXPORT jstring JNICALL Java_org_unchartedlinux_probe_Probe_loadImage(JNIEnv *env, jclass type, jint fd, jint index) {
    (void)type;
    Image image = {0};
    const char *error = load(fd, index, &image);
    if (error) return (*env)->NewStringUTF(env, error);
    char summary[160];
    snprintf(summary, sizeof(summary), "%u Segmente im RAM geprüft · %.1f MiB", image.loads,
             (double)image.length / (1024 * 1024));
    free(image.bytes);
    return (*env)->NewStringUTF(env, summary);
}
#else
// The command-line test streams the mapped bytes for a local digest comparison.
int main(int argc, char **argv) {
    if (argc < 2 || argc > 3) return 2;
    int index = argc == 3 ? atoi(argv[2]) : -1;
    int fd = open(argv[1], O_RDONLY);
    if (fd < 0) return 2;
    Image image = {0};
    const char *error = load(fd, index, &image);
    close(fd);
    if (error) { fprintf(stderr, "%s\n", error); return 1; }
    fprintf(stderr, "%u segments, %zu bytes, entry 0x%" PRIx64 "\n", image.loads, image.length, image.entry);
    bool ok = fwrite(image.bytes, 1, image.length, stdout) == image.length;
    free(image.bytes);
    return ok ? 0 : 1;
}
#endif
