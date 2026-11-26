#import "Sidebar.h"
#import <objc/runtime.h>
#import <objc/message.h>

NSString *const SPSidebarID = @"SpotifyiPad.sidebar";
void SPLog(NSString *fmt, ...);

UIView *SPFind(UIView *root, NSString *ident) {
  if ([root.accessibilityIdentifier isEqualToString:ident]) return root;
  for (UIView *s in root.subviews) { UIView *r = SPFind(s, ident); if (r) return r; }
  return nil;
}

void SPTapScreenPoint(CGPoint p);
// Press one of Spotify's own tab bar items so navigation stays inside Spotify's real flow.
static BOOL Activate(UIView *v) {
  if (!v) return NO;
  if ([v accessibilityActivate]) { SPLog(@"activate %@ via accessibilityActivate", v.accessibilityIdentifier); return YES; }
  // Preferred path: call the item's own tap handler (found at runtime: UITapGestureRecognizer -> TabBarItemElementUI handleTap).
  for (UIGestureRecognizer *g in v.gestureRecognizers) {
    if (![g isKindOfClass:UITapGestureRecognizer.class] || !g.enabled) continue;
    id arr = nil; @try { arr = [g valueForKey:@"_targets"]; } @catch (id e) {}
    for (id x in (NSArray *)arr) {
      id tg = nil; @try { tg = [x valueForKey:@"_target"]; } @catch (id e) {}
      Ivar iv = class_getInstanceVariable([x class], "_action"); SEL ac = iv ? *(SEL *)((char *)(__bridge void *)x + ivar_getOffset(iv)) : NULL;
      if (!tg || !ac || ![tg respondsToSelector:ac]) continue;
      if ([NSStringFromSelector(ac) hasSuffix:@":"]) ((void (*)(id, SEL, id))objc_msgSend)(tg, ac, g); else ((void (*)(id, SEL))objc_msgSend)(tg, ac);
      SPLog(@"activate %@ via %@ %@", v.accessibilityIdentifier, NSStringFromClass([tg class]), NSStringFromSelector(ac)); return YES;
    }
  }
  for (UIView *c = v; c; c = c.superview) for (UIGestureRecognizer *g in c.gestureRecognizers) {
    NSMutableString *t = [NSMutableString new]; id arr = nil; @try { arr = [g valueForKey:@"_targets"]; } @catch (id e) {}
    for (id x in (NSArray *)arr) { id tg = nil; @try { tg = [x valueForKey:@"_target"]; } @catch (id e) {} SEL ac = NULL; Ivar iv = class_getInstanceVariable([x class], "_action"); if (iv) ac = *(SEL *)((char *)(__bridge void *)x + ivar_getOffset(iv)); [t appendFormat:@" [%@ %@]", tg ? NSStringFromClass([tg class]) : @"nil", ac ? NSStringFromSelector(ac) : @"?"]; }
    SPLog(@"  GR on %@: %@ enabled=%d targets:%@", NSStringFromClass(c.class), NSStringFromClass(g.class), g.enabled, t); }
  SPLog(@"  item frame in window=%@ window=%@ scene=%@", NSStringFromCGRect([v convertRect:v.bounds toView:nil]), NSStringFromCGRect(v.window.frame), NSStringFromCGRect(v.window.windowScene.coordinateSpace.bounds));
  CGPoint c = [v.window convertPoint:CGPointMake(CGRectGetMidX(v.bounds), CGRectGetMidY(v.bounds)) fromView:v];
  CGPoint sp = [v.window convertPoint:c toWindow:nil]; // window -> scene/screen space
  CGPoint scr = [v.window.screen.coordinateSpace convertPoint:sp fromCoordinateSpace:v.window.windowScene.coordinateSpace];
  SPLog(@"activate %@ via HID tap at %@", v.accessibilityIdentifier, NSStringFromCGPoint(scr));
  // The real tab bar is hidden (the sidebar replaces it); a hidden view can't take a touch, so expose it for the instant of the tap.
  UIView *bar = v; while (bar && ![bar.accessibilityIdentifier isEqualToString:@"TabBarContainer.stackView"]) bar = bar.superview;
  extern BOOL gSPTapping; gSPTapping = YES; bar.hidden = NO; bar.alpha = 0.02;
  SPTapScreenPoint(scr);
  dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 350 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{ bar.alpha = 1; bar.hidden = YES; gSPTapping = NO; });
  return YES;
}

static UIView *FindWhere(UIView *root, BOOL (^pred)(UIView *)) {
  if (pred(root)) return root;
  for (UIView *c in root.subviews) { UIView *r = FindWhere(c, pred); if (r) return r; }
  return nil;
}
// Real touch at the centre of a visible view (content rows/chips have no simple handler to call).
static void Probe(UIView *v) {
  int d = 0; for (UIView *c = v; c && d < 8; c = c.superview, d++) {
    NSMutableString *t = [NSMutableString new];
    if ([c isKindOfClass:UIControl.class]) [t appendFormat:@" UIControl targets=%lu", (unsigned long)((UIControl *)c).allTargets.count];
    for (UIGestureRecognizer *g in c.gestureRecognizers) {
      id arr = nil; @try { arr = [g valueForKey:@"_targets"]; } @catch (id e) {}
      for (id x in (NSArray *)arr) { id tg = nil; @try { tg = [x valueForKey:@"_target"]; } @catch (id e) {} Ivar iv = class_getInstanceVariable([x class], "_action"); SEL ac = iv ? *(SEL *)((char *)(__bridge void *)x + ivar_getOffset(iv)) : NULL; [t appendFormat:@" GR:%@->%@ %@", NSStringFromClass(g.class), tg ? NSStringFromClass([tg class]) : @"nil", ac ? NSStringFromSelector(ac) : @"?"]; }
    }
    SPLog(@"  probe[%d] %@ id=%@%@", d, NSStringFromClass(c.class), c.accessibilityIdentifier, t);
  }
}
static BOOL TapView(UIView *v) {
  if (!v || !v.window) return NO;
  // Chips and library rows are collection-view cells: select them through the collection view's own delegate.
  UIView *cell = v; while (cell && ![cell isKindOfClass:UICollectionViewCell.class]) cell = cell.superview;
  UIView *cv = cell; while (cv && ![cv isKindOfClass:UICollectionView.class]) cv = cv.superview;
  if (cell && cv) {
    UICollectionView *c = (UICollectionView *)cv; NSIndexPath *ip = [c indexPathForCell:(UICollectionViewCell *)cell];
    id<UICollectionViewDelegate> d = c.delegate;
    if (ip && [d respondsToSelector:@selector(collectionView:didSelectItemAtIndexPath:)]) { SPLog(@"select item %@ via %@ delegate", ip, NSStringFromClass([(id)d class])); [d collectionView:c didSelectItemAtIndexPath:ip]; return YES; }
    SPLog(@"cell found but no delegate select (ip=%@ delegate=%@)", ip, d);
  }
  Probe(v);
  CGPoint sp = [v convertPoint:CGPointMake(CGRectGetMidX(v.bounds), CGRectGetMidY(v.bounds)) toView:nil];
  CGPoint scr = [v.window.screen.coordinateSpace convertPoint:[v.window convertPoint:sp toWindow:nil] fromCoordinateSpace:v.window.windowScene.coordinateSpace];
  SPLog(@"HID tap %@ at %@", v.accessibilityIdentifier, NSStringFromCGPoint(scr)); SPTapScreenPoint(scr); return YES;
}

@implementation SPSidebar { NSMutableDictionary<NSString *, UIButton *> *_btn; NSString *_cur; }
- (instancetype)initWithFrame:(CGRect)f {
  if (!(self = [super initWithFrame:f])) return nil;
  self.accessibilityIdentifier = SPSidebarID; self.backgroundColor = [UIColor colorWithWhite:0.05 alpha:1]; _btn = [NSMutableDictionary new];
  UILabel *t = [[UILabel alloc] initWithFrame:CGRectMake(20, 36, f.size.width - 24, 30)]; t.text = @"Spotify"; t.textColor = UIColor.whiteColor; t.font = [UIFont boldSystemFontOfSize:22]; t.autoresizingMask = UIViewAutoresizingFlexibleWidth; [self addSubview:t];
  NSArray *items = @[@[@"Home", @"house.fill"], @[@"Search", @"magnifyingglass"], @[@"Your Library", @"books.vertical.fill"], @[@"Premium", @"crown.fill"], @[@"Create", @"plus.circle.fill"]];
  CGFloat y = 90;
  for (NSArray *it in items) {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem]; b.frame = CGRectMake(8, y, f.size.width - 16, 44); b.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    UIButtonConfiguration *c = [UIButtonConfiguration plainButtonConfiguration]; c.title = it[0]; c.image = [UIImage systemImageNamed:it[1]]; c.imagePadding = 12; c.baseForegroundColor = [UIColor colorWithWhite:.7 alpha:1];
    c.contentInsets = NSDirectionalEdgeInsetsMake(0, 12, 0, 8); b.configuration = c; b.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeading; b.layer.cornerRadius = 8; b.accessibilityIdentifier = [@"SpotifyiPad.side." stringByAppendingString:it[0]];
    NSString *name = it[0]; __weak SPSidebar *w = self;
    [b addAction:[UIAction actionWithHandler:^(UIAction *a) { [w selectTab:name]; }] forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:b]; _btn[name] = b; y += 48;
  }
  UILabel *h = [[UILabel alloc] initWithFrame:CGRectMake(20, y + 14, f.size.width - 24, 20)]; h.text = @"LIBRARY"; h.textColor = [UIColor colorWithWhite:.45 alpha:1]; h.font = [UIFont boldSystemFontOfSize:12]; [self addSubview:h]; y += 40;
  for (NSArray *it in @[@[@"Liked Songs", @"heart.fill", @"liked"], @[@"Playlists", @"music.note.list", @"playlists"], @[@"Albums", @"square.stack.fill", @"albums"], @[@"Artists", @"music.mic", @"artists"]]) {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem]; b.frame = CGRectMake(8, y, f.size.width - 16, 40); b.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    UIButtonConfiguration *c = [UIButtonConfiguration plainButtonConfiguration]; c.title = it[0]; c.image = [UIImage systemImageNamed:it[1]]; c.imagePadding = 12; c.baseForegroundColor = [UIColor colorWithWhite:.7 alpha:1]; c.contentInsets = NSDirectionalEdgeInsetsMake(0, 12, 0, 8);
    b.configuration = c; b.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeading; b.layer.cornerRadius = 8; b.accessibilityIdentifier = [@"SpotifyiPad.side." stringByAppendingString:it[0]];
    NSString *key = it[2]; __weak SPSidebar *w = self; [b addAction:[UIAction actionWithHandler:^(UIAction *a) { [w selectLibrary:key]; }] forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:b]; _btn[it[0]] = b; y += 42;
  }
  return self;
}
// Open the Library tab, then press the matching chip/row once Spotify has built the page.
- (void)selectLibrary:(NSString *)key {
  NSDictionary *names = @{@"liked": @"Liked Songs", @"playlists": @"Playlists", @"albums": @"Albums", @"artists": @"Artists"};
  [self selectTab:@"Your Library"]; [self highlight:names[key]];
  __weak SPSidebar *w = self; __block int tries = 0;
  __block void (^attempt)(void) = ^{
    UIView *t = FindWhere(w.root, ^BOOL(UIView *v) { return [key isEqualToString:@"liked"] ? ([v.accessibilityIdentifier isEqualToString:@"Playlist.Row.Library"] && [v.accessibilityLabel hasPrefix:@"Liked Songs"]) : [v.accessibilityIdentifier isEqualToString:key]; });
    if (t && !t.hidden && t.window) { TapView(t); attempt = nil; return; }
    if (++tries < 8) dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 400 * NSEC_PER_MSEC), dispatch_get_main_queue(), attempt); else { SPLog(@"library target %@ not found", key); attempt = nil; }
  };
  dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 700 * NSEC_PER_MSEC), dispatch_get_main_queue(), attempt);
}
- (void)selectTab:(NSString *)name {
  UIView *item = SPFind(self.root, [@"TabBar.Item." stringByAppendingString:name]);
  BOOL ok = Activate(item); SPLog(@"sidebar tap %@ found=%d ok=%d", name, item != nil, ok);
  if (ok) [self highlight:name];
}
- (void)highlight:(NSString *)name {
  _cur = name;
  [_btn enumerateKeysAndObjectsUsingBlock:^(NSString *k, UIButton *b, BOOL *s) {
    BOOL on = [k isEqualToString:name]; b.backgroundColor = on ? [UIColor colorWithWhite:1 alpha:.12] : UIColor.clearColor;
    UIButtonConfiguration *c = b.configuration; c.baseForegroundColor = on ? UIColor.whiteColor : [UIColor colorWithWhite:.7 alpha:1]; b.configuration = c; }];
}
@end
