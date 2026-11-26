// Injects a real HID touch inside Spotify's process; used to press Spotify's own controls when no direct activation path exists.
#import <UIKit/UIKit.h>
#import <dlfcn.h>
#import <mach/mach_time.h>

@interface UIApplication (SPPriv) - (void)_enqueueHIDEvent:(void *)e; @end

static void *(*HCreateParent)(CFAllocatorRef, uint64_t, uint32_t, uint32_t, uint32_t, uint32_t, uint32_t, double, double, double, double, double, bool, bool, uint32_t);
static void *(*HCreateFinger)(CFAllocatorRef, uint64_t, uint32_t, uint32_t, uint32_t, double, double, double, double, double, bool, bool, uint32_t);
static void (*HAppend)(void *, void *);
static void (*HSetInt)(void *, uint32_t, int);
static void (*HSetSender)(void *, uint64_t);

static void Send(int phase, CGPoint screenPt) {
  if (!HCreateParent) {
    void *h = dlopen("/System/Library/Frameworks/IOKit.framework/IOKit", RTLD_NOW);
    HCreateParent = dlsym(h, "IOHIDEventCreateDigitizerEvent"); HCreateFinger = dlsym(h, "IOHIDEventCreateDigitizerFingerEvent");
    HAppend = dlsym(h, "IOHIDEventAppendEvent"); HSetInt = dlsym(h, "IOHIDEventSetIntegerValue"); HSetSender = dlsym(h, "IOHIDEventSetSenderID");
    if (!HCreateParent || !HCreateFinger || !HAppend) return;
  }
  UIScreen *s = UIScreen.mainScreen; id<UICoordinateSpace> f = s.fixedCoordinateSpace;
  CGPoint q = [f convertPoint:screenPt fromCoordinateSpace:s.coordinateSpace]; double nx = q.x / f.bounds.size.width, ny = q.y / f.bounds.size.height;
  bool on = phase != 1; uint32_t mask = 0x23; uint64_t t = mach_absolute_time();
  void *par = HCreateParent(kCFAllocatorDefault, t, 3, 0, 0, mask, 0, nx, ny, 0, 0, 0, on, on, 0);
  void *fin = HCreateFinger(kCFAllocatorDefault, t, 1, 2, mask, nx, ny, 0, 0, 0, on, on, 0);
  HAppend(par, fin); if (HSetInt) HSetInt(par, 0xb0019, 1); if (HSetSender) HSetSender(par, 0x8000000817319372ULL);
  [UIApplication.sharedApplication _enqueueHIDEvent:par]; CFRelease(fin); CFRelease(par);
}
// Tap at a point in screen (UIScreen.coordinateSpace) coordinates.
void SPTapScreenPoint(CGPoint p) { Send(0, p); dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 60 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{ Send(1, p); }); }
