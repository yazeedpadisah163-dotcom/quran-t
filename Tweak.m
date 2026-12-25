#import <UIKit/UIKit.h>

static int tapCount = 0;
static UIViewController *quranVC = nil;

@interface QuranTap : NSObject
+ (void)handleTap;
@end

@implementation QuranTap
+ (void)handleTap {
    tapCount++;
    if (tapCount >= 5) {
        [quranVC dismissViewControllerAnimated:YES completion:nil];
        tapCount = 0;
    }
}
@end

__attribute__((constructor))
static void init() {
    [[NSNotificationCenter defaultCenter] addObserverForName:UIApplicationDidFinishLaunchingNotification
                                                      object:nil
                                                       queue:[NSOperationQueue mainQueue]
                                                  usingBlock:^(NSNotification *note) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            UIWindow *window = nil;
            for (UIWindowScene *scene in UIApplication.sharedApplication.connectedScenes) {
                if (scene.activationState == UISceneActivationStateForegroundActive) {
                    for (UIWindow *w in scene.windows) {
                        if (w.isKeyWindow) {
                            window = w;
                            break;
                        }
                    }
                    if (!window) window = scene.windows.firstObject;
                }
            }
            if (!window || !window.rootViewController) return;

            quranVC = [[UIViewController alloc] init];
            quranVC.view.backgroundColor = [UIColor systemBackgroundColor];
            quranVC.modalPresentationStyle = UIModalPresentationFullScreen;

            UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(20, 80, window.bounds.size.width - 40, 50)];
            title.text = @"القرآن الكريم";
            title.font = [UIFont boldSystemFontOfSize:28];
            title.textAlignment = NSTextAlignmentCenter;
            title.userInteractionEnabled = YES;
            [title addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:[QuranTap class] action:@selector(handleTap)]];
            [quranVC.view addSubview:title];

            UITextView *text = [[UITextView alloc] initWithFrame:CGRectMake(20, 150, window.bounds.size.width - 40, window.bounds.size.height - 200)];
            text.text = @"الفاتحة\n\nبِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ\nالْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ\nالرَّحْمَٰنِ الرَّحِيمِ\nمَالِكِ يَوْمِ الدِّينِ\nإِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ\nاهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ";
            text.font = [UIFont systemFontOfSize:24];
            text.textAlignment = NSTextAlignmentCenter;
            text.editable = NO;
            [quranVC.view addSubview:text];

            [window.rootViewController presentViewController:quranVC animated:NO completion:nil];
        });
    }];
}
