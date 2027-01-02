// x86Sim: with the live wallpaper off (the default) the Home Screen shows its still, and the
// wallpaper's process is not kept for it.
// SpringBoard (PaperBoardUI) makes a live scene for the last lock screen poster at every boot. The Home Screen mirrors
// that scene, though it has a saved still of it: Apple shows the still at rest only for photo posters
// (-showsSnapshotWhenIdleForMode:). So MercuryPosterExtension stayed for good, 25 MB, with three drawables of the screen's
// size, 12 MB each on an iPhone and 22 on an iPad. Here every poster may show it, and once it does and nothing has
// changed for REST seconds the scene is ended. SpringBoard starts it again by itself: each change that needs it (lock,
// rotation, light / dark, another poster) goes through -_updatePosterScenesForReasons:updater:completion:, which
// activates a scene that is not active. A scene that ends for another reason is connected again, as ever.
// PaperBoardUI has one still for each display (its file is named after the display's identifier) and makes a new one
// after a switch between light and dark and after a rotation. Here the identifier says both too, so each has a still of
// its own, and the one that fits shows at once until the live scene has drawn.
// The boot says so in X86SIM_WALLPAPER_STILL (core mksimdevice.rs): it has no PosterBoard job.
#include <TargetConditionals.h>
#if TARGET_OS_IOS && TARGET_OS_SIMULATOR
#include "simshim_log.h"
#include <dispatch/dispatch.h>
#include <mach-o/dyld.h>
#include <objc/message.h>
#include <objc/runtime.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

enum { REST = 8, kLock = 0, kHome = 1, kMirrorsLock = 1, kActivity = 2 };   // seconds; PaperBoardUI's variants, Home Screen mode, reason of an update

static BOOL is(id o, const char* sel) { return ((BOOL (*)(id, SEL)) objc_msgSend)(o, sel_registerName(sel)); }
static id get(id o, const char* sel) { return ((id (*)(id, SEL)) objc_msgSend)(o, sel_registerName(sel)); }
static id view(id controller, long variant) { return ((id (*)(id, SEL, long)) objc_msgSend)(controller, sel_registerName("_viewControllerForVariant:"), variant); }

static BOOL (*g_idle)(id, SEL, long);
static void (*g_update)(id, SEL, unsigned long, id, id);
static void (*g_ended)(id, SEL, id, id);
static unsigned g_changes;     // (main thread only, like all of these classes)
static pid_t g_process;         // the extension's whose scene is being ended here
static BOOL g_quiet, g_still, g_starting;    // g_still: no scene, the still shows; g_starting: a scene again, which may not have drawn yet
static id g_controller;
static BOOL (*g_can_show)(id, SEL);
static void (*g_caches)(id, SEL);
static id (*g_path)(id, SEL, id, long, id);
static const char* g_want = "", *g_kind = "";   // the Home Screen's appearance and rotation; those of its still, in the file's name

static BOOL shim_wp_idle(id self, SEL sel, long mode)
{
	return mode == kMirrorsLock || g_idle(self, sel, mode);
}

// A scene again that has nothing to show yet
static BOOL starting(void)
{
	if (g_starting && is(g_controller, "_isSceneContentReady")) {
		g_starting = NO;
		dispatch_async(dispatch_get_main_queue(), ^{ get(view(g_controller, kHome), "_setupCachesIfNeeded"); });   // the next still is the new one's
	}
	return g_starting;
}

// The still that fits also shows while the scene that is to replace it has nothing to show
static BOOL shim_wp_can_show(id self, SEL sel)
{
	return g_can_show(self, sel) || (starting() && is(self, "reflectsLock") && is(self, "isSnapshotInCorrectOrientation"));
}

static const char* wanted(id home)
{
	static const char* const kinds[] = {"", "-landscape", "-dark", "-dark-landscape"};
	id settings = get(get(home, "_applicableScene"), "settings");
	if (!settings)
		return g_want;
	const long style = ((long (*)(id, SEL)) objc_msgSend)(settings, sel_registerName("pui_userInterfaceStyle"));
	const long turned = ((long (*)(id, SEL)) objc_msgSend)(settings, sel_registerName("pui_deviceOrientation"));
	return kinds[(style == 2 /* UIUserInterfaceStyleDark */) * 2 + (turned == 3 || turned == 4 /* landscape */)];
}

static void shim_wp_caches(id self, SEL sel)
{
	if (((long (*)(id, SEL)) objc_msgSend)(self, sel_registerName("variant")) == kHome)
		g_want = wanted(self);
	g_caches(self, sel);
}

// Where the Home Screen's still is. One that is not there yet waits for the scene; until then the last one stays
static id shim_wp_path(id self, SEL sel, id instance, long variant, id display)
{
	if (variant != kHome || !display)
		return g_path(self, sel, instance, variant, display);
	id (*with)(id, SEL, id) = (id (*)(id, SEL, id)) objc_msgSend;
	id (*string)(Class, SEL, const char*) = (id (*)(Class, SEL, const char*)) objc_msgSend;
	Class c = object_getClass(self);
	for (const char* kind = g_want;; kind = g_kind, self = get((id) c, "alloc")) {
		self = g_path(self, sel, instance, variant, with(display, sel_registerName("stringByAppendingString:"), string(objc_getClass("NSString"), sel_registerName("stringWithUTF8String:"), kind)));
		const char* file = ((const char* (*)(id, SEL)) objc_msgSend)(get(self, "snapshotURL"), sel_registerName("fileSystemRepresentation"));
		if (kind == g_kind || !starting() || (file && !access(file, R_OK))) {
			g_kind = kind;
			return self;
		}
		get(self, "release");
	}
}

// Whether the Home Screen is there, with a still that fits it
static BOOL still_fits(id controller)
{
	return !starting() && ((long (*)(id, SEL)) objc_msgSend)(controller, sel_registerName("activeVariant")) == kHome &&
	       !is(controller, "isTransitioningActiveVariant") && is(view(controller, kHome), "canShowSnapshot");
}

static void wp_rest_later(id controller);
static void wp_rest(id controller, unsigned changes)
{
	if (changes != g_changes || ((long (*)(id, SEL)) objc_msgSend)(controller, sel_registerName("activeVariant")) != kHome)
		return;   // (each change calls again)
	id home = view(controller, kHome), scene = get(view(controller, kLock), "scene");
	if (!home || !scene || !is(scene, "isActive") || !is(home, "reflectsLock"))
		return;
	if (!still_fits(controller)) {
		wp_rest_later(controller);   // the still is being made
		return;
	}
	get(home, "configureEffectViewForMode");
	id process = get(scene, "clientProcess");
	g_process = process ? ((pid_t (*)(id, SEL)) objc_msgSend)(process, sel_registerName("pid")) : -1;
	((void (*)(id, SEL, id)) objc_msgSend)(scene, sel_registerName("deactivateWithTransitionContext:"), nil);
}

static void wp_rest_later(id controller)
{
	const unsigned changes = g_changes;
	get(controller, "retain");
	dispatch_after(dispatch_time(DISPATCH_TIME_NOW, REST * (int64_t) NSEC_PER_SEC), dispatch_get_main_queue(), ^{
		wp_rest(controller, changes);
		get(controller, "release");
	});
}

static void shim_wp_update(id self, SEL sel, unsigned long reasons, id updater, id completion)
{
	// an app opens or closes: how busy the scene may be changes, and there is none
	if (g_still && reasons == kActivity && !updater && !completion && still_fits(self))
		return;
	g_controller = self;
	g_starting = g_starting || g_still;
	g_still = NO;
	g_update(self, sel, reasons, updater, completion);
	g_changes++;
	id home = view(self, kHome);
	if (home && wanted(home) != g_kind) {   // at once: the next still is the new appearance's, or the new rotation's
		get(home, "_setupCachesIfNeeded");
		get(home, "configureEffectViewForMode");
	}
	wp_rest_later(self);
}

// The scene's end: SpringBoard connects again at once, unless the view is not showing (-_appearState). The process goes
// with it: it keeps the drawables of a scene that ended, and would draw the next one into three more
static void shim_wp_ended(id self, SEL sel, id scene, id error)
{
	const pid_t process = g_process;
	g_process = 0;
	g_quiet = g_still = process != 0;
	g_ended(self, sel, scene, error);
	g_quiet = NO;
	if (process > 0)
		kill(process, SIGKILL);
	if (process)
		shim_logf("simshim: the Home Screen shows the wallpaper's still, its process %d has ended\n", process);
}

static int shim_wp_appear_state(id self, SEL sel)
{
	if (g_quiet)
		return 0;
	struct objc_super up = {self, class_getSuperclass(objc_getClass("PBUIPosterViewController"))};
	return ((int (*)(struct objc_super*, SEL)) objc_msgSendSuper)(&up, sel);
}

static void shim_wp_added(const struct mach_header* mh, intptr_t slide)
{
	(void) mh; (void) slide;
	Class home = objc_getClass("PBUIPosterHomeViewController"), all = objc_getClass("PBUIPosterViewController");
	if (g_idle || !home || !all)
		return;
	struct { Class c; const char* sel; IMP mine; IMP* real; } h[] = {
		{home, "showsSnapshotWhenIdleForMode:", (IMP) shim_wp_idle, (IMP*) &g_idle},
		{home, "canShowSnapshot", (IMP) shim_wp_can_show, (IMP*) &g_can_show},
		{class_getSuperclass(home), "_setupCachesIfNeeded", (IMP) shim_wp_caches, (IMP*) &g_caches},
		{objc_getClass("PBUIPosterVariantPathProvider"), "initWithInstanceURL:variant:hardwareIdentifier:", (IMP) shim_wp_path, (IMP*) &g_path},
		{all, "_updatePosterScenesForReasons:updater:completion:", (IMP) shim_wp_update, (IMP*) &g_update},
		{all, "sceneDidDeactivate:withError:", (IMP) shim_wp_ended, (IMP*) &g_ended},
	};
	Method m[sizeof h / sizeof *h];
	for (unsigned i = 0; i < sizeof h / sizeof *h; i++)
		if (!(m[i] = class_getInstanceMethod(h[i].c, sel_registerName(h[i].sel))))
			return;   // another iOS: the live wallpaper, as before
	if (!class_addMethod(all, sel_registerName("_appearState"), (IMP) shim_wp_appear_state, "i16@0:8"))
		return;
	for (unsigned i = 0; i < sizeof h / sizeof *h; i++)
		*h[i].real = method_setImplementation(m[i], h[i].mine);
}

__attribute__((constructor)) static void shim_wp_init(void)
{
	if (!strcmp(getprogname(), "SpringBoard") && getenv("X86SIM_WALLPAPER_STILL"))
		_dyld_register_func_for_add_image(shim_wp_added);
}
#endif
