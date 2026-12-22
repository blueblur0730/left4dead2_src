/*
 * telemetry_stub.c - project compatibility shim, NOT the RAD Telemetry SDK.
 *
 * The source tree ships the telemetry headers and tier0 enables RAD Telemetry,
 * but does not ship telemetry32.link.lib. This static library implements only
 * the six entry points the linker needs. It deliberately does not load a
 * telemetry DLL, open sockets, capture profiles, or allocate a context.
 *
 * tmStartup/tmInitializeContext report TMERR_DISABLED (1), so tier0's
 * TelemetryInitialize() takes its existing failure path and stops. No API
 * table pointer is returned. tmGetVersion returns 0.
 *
 * Build (x86): cl /nologo /O2 /MT /TC /c telemetry_stub.c
 *              lib /nologo /OUT:telemetry_stub.lib telemetry_stub.obj
 */
#if defined(_M_IX86) || defined(__i386__)
#define GW_STUB_API __stdcall
#else
#define GW_STUB_API
#endif

#define GW_TMERR_DISABLED 1

int GW_STUB_API tmStartup(void)
{
    return GW_TMERR_DISABLED;
}

int GW_STUB_API tmShutdown(void)
{
    return GW_TMERR_DISABLED;
}

unsigned int GW_STUB_API tmGetVersion(void)
{
    return 0;
}

int GW_STUB_API tmInitializeContext(void **context, void *arena, unsigned int arena_size)
{
    (void)arena;
    (void)arena_size;
    if (context)
        *context = (void *)0;
    return GW_TMERR_DISABLED;
}

int GW_STUB_API tmGetPlatformInformation(void *obj, int info, void *dst, unsigned int size)
{
    (void)obj;
    (void)info;
    (void)dst;
    (void)size;
    return GW_TMERR_DISABLED;
}

int GW_STUB_API tmLoadTelemetryEx(int major, int minor, int build, int customization, int use_checked_dll)
{
    (void)major;
    (void)minor;
    (void)build;
    (void)customization;
    (void)use_checked_dll;
    return 0;
}
