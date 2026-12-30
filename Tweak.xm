#import <UIKit/UIKit.h>
#import <objc/runtime.h>
@interface CCUIOverlayViewController : UIViewController @end
@interface CCUIModularControlCenterOverlayViewController : UIViewController @end
static const CGFloat kCircleSize = 50.0;
static BOOL looksLikeTopButton(UIView *v) {
    if (v.bounds.size.width <= 0 || v.bounds.size.width > 70) return NO;
    if (v.bounds.size.height <= 0 || v.bounds.size.height > 70) return NO;
    UIWindow *win = v.window;
    if (!win) return NO;
    CGRect r = [v convertRect:v.bounds toView:win];
    if (r.origin.y > 140) return NO;
    CGFloat w = win.bounds.size.width;
    if (r.origin.x > 80 && r.origin.x < w - 120) return NO;
    NSString *cls = NSStringFromClass([v class]);
    return [cls containsString:@"Button"] || [v isKindOfClass:[UIButton class]] || [cls containsString:@"Glyph"] || [cls containsString:@"Round"];
}
static void styleView(UIView *view, int depth) {
    if (depth > 10) return;
    for (UIView *sub in view.subviews) {
        if (looksLikeTopButton(sub)) {
            UIView *parent = sub.superview;
            if (parent && ![sub viewWithTag:987654]) {
                UIView *circle = [[UIView alloc] initWithFrame:CGRectMake(0,0,kCircleSize,kCircleSize)];
                circle.tag = 987654;
                circle.backgroundColor = [UIColor colorWithWhite:0.55 alpha:0.35];
                circle.layer.cornerRadius = kCircleSize/2.0;
                circle.userInteractionEnabled = NO;
                circle.center = CGPointMake(sub.bounds.size.width/2, sub.bounds.size.height/2);
                [sub insertSubview:circle atIndex:0];
            }
            for (UIView *inner in sub.subviews) {
                if (inner.tag != 987654) inner.transform = CGAffineTransformMakeScale(1.4, 1.4);
            }
        }
        styleView(sub, depth + 1);
    }
}
%hook CCUIOverlayViewController
- (void)viewDidLayoutSubviews { %orig; styleView(self.view, 0); }
%end
%hook CCUIModularControlCenterOverlayViewController
- (void)viewDidLayoutSubviews { %orig; styleView(self.view, 0); }
%end
%ctor { NSLog(@"[CC18ButtonBig] v5 loaded"); }
