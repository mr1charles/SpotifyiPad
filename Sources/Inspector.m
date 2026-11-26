#import "Inspector.h"
#import <objc/runtime.h>

static void Walk(UIView *v, int d, int max, NSMutableString *o) {
  if (d > max) return;
  NSString *lbl = v.accessibilityLabel ?: @"";
  if ([v isKindOfClass:UILabel.class]) lbl = ((UILabel *)v).text ?: lbl;
  [o appendFormat:@"%*s%@ %@ hid=%d a=%.1f id=%@ lbl=%@\n", d * 2, "", NSStringFromClass(v.class), NSStringFromCGRect(v.frame), v.hidden, v.alpha, v.accessibilityIdentifier ?: @"", lbl];
  for (UIView *s in v.subviews) Walk(s, d + 1, max, o);
}
static void VCTree(UIViewController *vc, int d, NSMutableString *o) {
  [o appendFormat:@"%*sVC %@ view=%@\n", d * 2, "", NSStringFromClass(vc.class), NSStringFromCGRect(vc.view.frame)];
  for (UIViewController *c in vc.childViewControllers) VCTree(c, d + 1, o);
  if (vc.presentedViewController) VCTree(vc.presentedViewController, d + 1, o);
}
void SPDumpHierarchy(void) {
  NSMutableString *o = [NSMutableString new];
  [o appendFormat:@"screen %@ idiom=%ld\n", NSStringFromCGRect(UIScreen.mainScreen.bounds), (long)UIDevice.currentDevice.userInterfaceIdiom];
  for (UIScene *s in UIApplication.sharedApplication.connectedScenes) {
    if (![s isKindOfClass:UIWindowScene.class]) continue;
    for (UIWindow *w in ((UIWindowScene *)s).windows) {
      [o appendFormat:@"\n=== WINDOW %@ %@ level=%g key=%d\n", NSStringFromClass(w.class), NSStringFromCGRect(w.frame), w.windowLevel, w.isKeyWindow];
      if (w.rootViewController) VCTree(w.rootViewController, 0, o);
      Walk(w, 0, 32, o);
    }
  }
  NSString *p = [NSTemporaryDirectory() stringByAppendingPathComponent:@"sp_inspect.txt"];
  [o writeToFile:p atomically:YES encoding:NSUTF8StringEncoding error:nil];
}
