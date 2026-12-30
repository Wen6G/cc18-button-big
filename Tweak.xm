#import <UIKit/UIKit.h>
#import <objc/runtime.h>
@interface CCUIOverlayViewController : UIViewController @end
@interface CCUIModularControlCenterOverlayViewController : UIViewController @end
static const CGFloat kCircleSize = 38.0;
static BOOL isEdgeTopButton(UIView *v) {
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
static BOOL ancestorHasCircle(UIView *v) {
    UIView *p = v.superview;
    while (p) {
        for (UIView *sib in p.subviews) if (sib.tag == 987654) return YES;
        p = p.superview;
    }
    return NO;
}
static void styleView(UIView *view, int depth) {
    if (depth > 10) return;
    for (UIView *sub in view.subviews) {
        if (isEdgeTopButton(sub) && ![sub viewWithTag:987654] && !ancestorHasCircle(sub)) {
            UIView *circle = [[UIView alloc] initWithFrame:CGRectMake(0,0,kCircleSize,kCircleSize)];
            circle.tag = 987654;
            circle.backgroundColor = [UIColor colorWithWhite:0.35 alpha:0.45];
            circle.layer.cornerRadius = kCircleSize/2.0;
            circle.userInteractionEnabled = NO;
            circle.center = CGPointMake(sub.bounds.size.width/2, sub.bounds.size.height/2);
            [sub insertSubview:circle atIndex:0];
            for (UIView *inner in sub.subviews) {
                if (inner.tag != 987654) inner.transform = CGAffineTransformMakeScale(1.4, 1.4);
            }
        }
        styleView(sub, depth + 1);
    }
}
static void fixRoundButtons(UIView *view, int depth) {
    if (depth > 12) return;
    for (UIView *sub in view.subviews) {
        CGFloat w = sub.bounds.size.width, h = sub.bounds.size.height;
        if (w > 40 && w < 90 && fabs(w-h) < 2) {
            NSString *cls = NSStringFromClass([sub class]);
            if ([cls containsString:@"Button"] || [cls containsString:@"Glyph"] || [sub isKindOfClass:[UIButton class]]) {
                sub.layer.cornerRadius = w/2.0;
                sub.layer.masksToBounds = YES;
                sub.clipsToBounds = YES;
                if (sub.layer.mask) sub.layer.mask = nil;
            }
        }
        fixRoundButtons(sub, depth+1);
    }
}
%hook CCUIOverlayViewController
- (void)viewDidLayoutSubviews { %orig; styleView(self.view, 0); fixRoundButtons(self.view, 0); }
%end
%hook CCUIModularControlCenterOverlayViewController
- (void)viewDidLayoutSubviews { %orig; styleView(self.view, 0); fixRoundButtons(self.view, 0); }
%end
%ctor { NSLog(@"[CC18ButtonBig] v8 wifi-round"); }
