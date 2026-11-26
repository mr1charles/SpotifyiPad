#import <UIKit/UIKit.h>
#import <notify.h>
#import <objc/runtime.h>
#import "Inspector.h"
#import "Sidebar.h"

static const CGFloat kSideW = 200;
BOOL gSPTapping;
static BOOL gOff; // runtime safety valve (com.mr1charles.spotifyipad.toggle)

void SPLog(NSString *fmt, ...) {
  va_list a; va_start(a, fmt); NSString *s = [[NSString alloc] initWithFormat:fmt arguments:a]; va_end(a);
  FILE *f = fopen([NSTemporaryDirectory() stringByAppendingPathComponent:@"sp_log.txt"].UTF8String, "a"); if (f) { fprintf(f, "%s\n", s.UTF8String); fclose(f); }
}

// Spotify lays itself out from its window size. We shrink Spotify's own window to make room and host the sidebar in a separate window,
// so every Spotify screen (including its two-pane Now Playing logic) sees the real remaining width, exactly like Split View.
@interface SPSideWindow : UIWindow @end
@implementation SPSideWindow
- (UIView *)hitTest:(CGPoint)p withEvent:(UIEvent *)e { UIView *v = [super hitTest:p withEvent:e]; return v == self ? nil : v; }
@end
static SPSideWindow *gSide;
static SPSidebar *gBar;

static void SyncSidebar(UIWindow *main, CGRect sceneB) {
  if (gOff) { gSide.hidden = YES; return; }
  if (!gSide) {
    gSide = [[SPSideWindow alloc] initWithWindowScene:main.windowScene];
    gSide.windowLevel = UIWindowLevelNormal + 1; gSide.backgroundColor = UIColor.clearColor;
    UIViewController *vc = [UIViewController new]; vc.view.backgroundColor = UIColor.clearColor; gSide.rootViewController = vc;
    gBar = [[SPSidebar alloc] initWithFrame:CGRectMake(0, 0, kSideW, sceneB.size.height)]; gBar.autoresizingMask = UIViewAutoresizingFlexibleHeight; [vc.view addSubview:gBar];
    SPLog(@"sidebar window created");
  }
  gBar.root = main; gSide.windowScene = main.windowScene;
  gSide.frame = CGRectMake(0, 0, kSideW, sceneB.size.height); gSide.hidden = NO;
}

%hook MainWin
- (void)setFrame:(CGRect)f {
  UIWindow *w = (UIWindow *)self; CGRect sb = w.windowScene.coordinateSpace.bounds;
  BOOL wide = !gOff && sb.size.width >= 1000 && fabs(f.size.width - sb.size.width) < 1 && f.origin.x == 0;
  if (wide) { f = CGRectMake(kSideW, 0, f.size.width - kSideW, f.size.height); SyncSidebar(w, sb); }
  else if (gSide && sb.size.width < 1000) gSide.hidden = YES;
  %orig(f);
}
%end

%hook TabBarContainer
- (void)viewDidLayoutSubviews {
  %orig;
  if (gOff || !gSide || gSide.hidden || gSPTapping) return;
  UIView *v = ((UIViewController *)self).view;
  SPFind(v, @"TabBarContainer.stackView").hidden = YES; SPFind(v, @"TabBarContainer.TabBarGradientView").hidden = YES;
}
%end

%ctor {
  %init(MainWin = objc_getClass("ContainerUI_RootUIInternalImpl.MainWindow"), TabBarContainer = objc_getClass("NavigationUI_TabBarImpl.TabBarContainerImpl"));
  static int tok;
  notify_register_dispatch("com.mr1charles.spotifyipad.dump", &tok, dispatch_get_main_queue(), ^(int t) { SPDumpHierarchy(); });
  static int tok2;
  notify_register_dispatch("com.mr1charles.spotifyipad.toggle", &tok2, dispatch_get_main_queue(), ^(int t) { gOff = !gOff; SPLog(@"toggle gOff=%d", gOff); });
}
