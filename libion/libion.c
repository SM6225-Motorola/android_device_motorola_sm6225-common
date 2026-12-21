// SPDX-License-Identifier: GPL-2.0

#include <stdint.h>
#include <stddef.h>

#define EXPORT __attribute__((visibility("default")))
#define O_RDONLY 0
#define O_RDWR 2
#define O_CLOEXEC 02000000
#define ENODEV 19
#define EINVAL 22

typedef int ion_user_handle_t;

struct ion_alloc { uint64_t len; uint32_t heap_mask, flags, fd, unused; };
struct ion_query { uint32_t cnt, reserved0; uint64_t heaps; uint32_t reserved1, reserved2; };
struct heap_alloc { uint64_t len; uint32_t fd, fd_flags; uint64_t heap_flags; };

#define ION_IOC_ALLOC 0xc0184900UL	/* _IOWR('I', 0, struct ion_alloc) */
#define ION_IOC_HEAP_QUERY 0xc0184908UL	/* _IOWR('I', 8, struct ion_query) */
#define HEAP_IOC_ALLOC 0xc0184800UL	/* _IOWR('H', 0, struct heap_alloc) */

_Static_assert(sizeof(struct ion_alloc) == 24, "ion_alloc");
_Static_assert(sizeof(struct ion_query) == 24, "ion_query");
_Static_assert(sizeof(struct heap_alloc) == 24, "heap_alloc");

/* uapi/linux/msm_ion.h del 4.19 */
#define ION_FLAG_CACHED (1u << 0)
#define ION_FLAG_CP_PIXEL (1u << 19)
#define ION_FLAG_CP_NON_PIXEL (1u << 20)
#define ION_FLAG_SECURE (1u << 31)
#define ID_SECURE 9
#define ID_SYSTEM 25

#ifdef ION_TEST
long sys_openat(const char *path, int flags);
long sys_close(int fd);
long sys_ioctl(int fd, unsigned long cmd, void *arg);
#define LOGE(...) ((void)0)
#else
int __android_log_print(int prio, const char *tag, const char *fmt, ...);
#define LOGE(...) __android_log_print(6, "libion-devon", __VA_ARGS__)

#ifdef LIBION_USE_LIBC
int open(const char *path, int flags, ...);
int close(int fd);
int ioctl(int fd, int request, ...);
int *__errno(void);

static long ret_errno(int ret) { return ret < 0 ? -(long)*__errno() : ret; }
static long sys_openat(const char *path, int flags) { return ret_errno(open(path, flags)); }
static long sys_close(int fd) { return ret_errno(close(fd)); }
static long sys_ioctl(int fd, unsigned long cmd, void *arg)
{
	return ret_errno(ioctl(fd, (int)(unsigned int)cmd, arg));
}
#elif defined(__aarch64__)
static long syscall4(long n, long a, long b, long c, long d)
{
	register long x8 __asm__("x8") = n;
	register long x0 __asm__("x0") = a;
	register long x1 __asm__("x1") = b;
	register long x2 __asm__("x2") = c;
	register long x3 __asm__("x3") = d;

	__asm__ volatile("svc #0" : "+r"(x0) : "r"(x8), "r"(x1), "r"(x2), "r"(x3) : "memory", "cc");
	return x0;
}
static long sys_openat(const char *path, int flags) { return syscall4(56, -100, (long)path, flags, 0); }
static long sys_close(int fd) { return syscall4(57, fd, 0, 0, 0); }
static long sys_ioctl(int fd, unsigned long cmd, void *arg) { return syscall4(29, fd, (long)cmd, (long)arg, 0); }
#else
#error "Sin biblioteca C solo se admite arm64: compila con -DLIBION_USE_LIBC"
#endif
#endif

EXPORT int ion_open(void);
EXPORT int ion_close(int fd);
EXPORT int ion_alloc_fd(int fd, size_t len, size_t align, unsigned int heap_mask,
			unsigned int flags, int *handle_fd);
EXPORT int ion_query_heap_cnt(int fd, int *cnt);
EXPORT int ion_query_get_heaps(int fd, int cnt, void *buffers);
EXPORT int ion_is_legacy(int fd);
EXPORT int ion_is_using_modular_heaps(int fd);
EXPORT int ion_sync_fd(int fd, int handle_fd);
EXPORT int ion_free(int fd, ion_user_handle_t h);
EXPORT int ion_share(int fd, ion_user_handle_t h, int *s);
EXPORT int ion_import(int fd, int s, ion_user_handle_t *h);
EXPORT int ion_alloc(int fd, size_t len, size_t align, unsigned int mask, unsigned int flags,
		     ion_user_handle_t *h);
EXPORT int ion_map(int fd, ion_user_handle_t h, size_t len, int prot, int flags, long off,
		   unsigned char **ptr, int *map_fd);

static const char *heap_for(int id, uint32_t flags)
{
	switch (id) {
	case ID_SYSTEM:
		if (flags & ION_FLAG_SECURE)
			return NULL;
		return flags & ION_FLAG_CACHED ? "/dev/dma_heap/qcom,system"
					       : "/dev/dma_heap/qcom,system-uncached";
	case ID_SECURE:
		if (flags & ION_FLAG_CP_PIXEL)
			return "/dev/dma_heap/qcom,secure-pixel";
		if (flags & ION_FLAG_CP_NON_PIXEL)
			return "/dev/dma_heap/qcom,secure-non-pixel";
		return NULL;
	case 10: return "/dev/dma_heap/qcom,secure-display";
	case 14: return "/dev/dma_heap/qcom,secure-cdsp";
	case 19: return "/dev/dma_heap/qcom,qseecom-ta";
	case 26: return "/dev/dma_heap/qcom,user-contig";
	case 27: return "/dev/dma_heap/qcom,qseecom";
	default: break;
	}
	return NULL;
}

EXPORT int ion_open(void)
{
	long fd = sys_openat("/dev/ion", O_RDONLY | O_CLOEXEC);

	if (fd < 0)
		fd = sys_openat("/dev/null", O_RDONLY | O_CLOEXEC);
	if (fd < 0)
		LOGE("ion_open: %ld", fd);
	return (int)fd;
}

EXPORT int ion_close(int fd)
{
	return (int)sys_close(fd);
}

EXPORT int ion_alloc_fd(int fd, size_t len, size_t align, unsigned int heap_mask,
			unsigned int flags, int *handle_fd)
{
	struct ion_alloc ion = { .len = len, .heap_mask = heap_mask, .flags = flags };
	long ret, last = -ENODEV;
	int id;

	(void)align;
	if (!handle_fd || !len)
		return -EINVAL;

	ret = sys_ioctl(fd, ION_IOC_ALLOC, &ion);
	if (ret >= 0) {
		*handle_fd = (int)ion.fd;
		return 0;
	}
	if (ret != -25)
		return (int)ret;

	for (id = 30; id >= 0; id--) {
		struct heap_alloc h = { .len = len, .fd_flags = O_RDWR | O_CLOEXEC };
		const char *path;
		long heap;

		if (!(heap_mask & (1u << id)))
			continue;
		path = heap_for(id, flags);
		if (!path)
			continue;
		heap = sys_openat(path, O_RDONLY | O_CLOEXEC);
		if (heap < 0) {
			last = heap;
			continue;
		}
		ret = sys_ioctl((int)heap, HEAP_IOC_ALLOC, &h);
		sys_close((int)heap);
		if (ret >= 0) {
			*handle_fd = (int)h.fd;
			return 0;
		}
		last = ret;
	}
	LOGE("ion_alloc_fd: len %zu mask 0x%x flags 0x%x: %ld", len, heap_mask, flags, last);
	return (int)last;
}

EXPORT int ion_query_heap_cnt(int fd, int *cnt)
{
	struct ion_query q = { 0 };
	long ret = sys_ioctl(fd, ION_IOC_HEAP_QUERY, &q);

	if (ret < 0)
		return (int)ret;
	*cnt = (int)q.cnt;
	return 0;
}

EXPORT int ion_query_get_heaps(int fd, int cnt, void *buffers)
{
	struct ion_query q = { .cnt = (uint32_t)cnt, .heaps = (uintptr_t)buffers };

	return (int)sys_ioctl(fd, ION_IOC_HEAP_QUERY, &q);
}

EXPORT int ion_is_legacy(int fd) { (void)fd; return 0; }
EXPORT int ion_is_using_modular_heaps(int fd) { (void)fd; return 0; }
EXPORT int ion_sync_fd(int fd, int handle_fd) { (void)fd; (void)handle_fd; return -EINVAL; }
EXPORT int ion_free(int fd, ion_user_handle_t h) { (void)fd; (void)h; return -EINVAL; }
EXPORT int ion_share(int fd, ion_user_handle_t h, int *s) { (void)fd; (void)h; (void)s; return -EINVAL; }
EXPORT int ion_import(int fd, int s, ion_user_handle_t *h) { (void)fd; (void)s; (void)h; return -EINVAL; }
EXPORT int ion_alloc(int fd, size_t len, size_t align, unsigned int mask, unsigned int flags,
		     ion_user_handle_t *h)
{
	(void)fd; (void)len; (void)align; (void)mask; (void)flags; (void)h;
	return -EINVAL;
}
EXPORT int ion_map(int fd, ion_user_handle_t h, size_t len, int prot, int flags, long off,
		   unsigned char **ptr, int *map_fd)
{
	(void)fd; (void)h; (void)len; (void)prot; (void)flags; (void)off; (void)ptr; (void)map_fd;
	return -EINVAL;
}
