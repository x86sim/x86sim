// x86Sim: how a surface its program marked volatile loses its memory. iosurfaced knows the mark and the use count; metalhostd
// reaches mtlvk, whose imports pin the pages. metalhostd sends iosurfaced IOSURF_PURGE_SERVE over com.apple.IOSurface.Remote;
// iosurfaced then sends it {SurfaceID, MemoryObject} for each surface to empty, and gets IOSURF_PURGED {SurfaceID, Answer} back.
#ifndef X86SIM_IOSURFPURGE_H
#define X86SIM_IOSURFPURGE_H

// methods of com.apple.IOSurface.Remote that only metalhostd sends, without a reply (Apple's end at 26)
#define IOSURF_PURGE_SERVE 1000
#define IOSURF_PURGED 1001

// answers (vkmtl_proto.h, VKMTL_SURF_PARK)
#define IOSURF_PURGE_BUSY 0
#define IOSURF_PURGE_GONE 1
#define IOSURF_PURGE_STAYS 2
#endif
