#import <UIKit/UIKit.h>
extern NSString *const SPSidebarID;
@interface SPSidebar : UIView
@property (nonatomic, weak) UIView *root; // Spotify's chrome view, used to look up the real tab-bar items
- (void)selectTab:(NSString *)name;
- (void)selectLibrary:(NSString *)key;
@end
// Finds a descendant by accessibilityIdentifier.
UIView *SPFind(UIView *root, NSString *ident);
