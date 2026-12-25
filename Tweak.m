#import <UIKit/UIKit.h>
#import <WebKit/WebKit.h>

static int tapCount = 0;
static UIViewController *quranVC = nil;
static BOOL hasPresentedQuran = NO;

@interface QuranTapHandler : NSObject
+ (void)handleSecretTap;
@end

@implementation QuranTapHandler
+ (void)handleSecretTap {
    tapCount++;
    if (tapCount >= 5) {
        tapCount = 0;
        if (quranVC) {
            [quranVC dismissViewControllerAnimated:YES completion:nil];
        }
    }
}
@end

static UIWindow *QuranActiveWindow(void) {
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if (scene.activationState == UISceneActivationStateForegroundActive &&
            [scene isKindOfClass:[UIWindowScene class]]) {
            UIWindowScene *windowScene = (UIWindowScene *)scene;
            for (UIWindow *window in windowScene.windows) {
                if (window.isKeyWindow) {
                    return window;
                }
            }
            return windowScene.windows.firstObject;
        }
    }
    return nil;
}

static NSString *QuranHTMLContent(void) {
    return @"<!DOCTYPE html><html lang='ar' dir='rtl'><head>"
           "<meta name='viewport' content='width=device-width, initial-scale=1.0, maximum-scale=1.0'>"
           "<style>"
           "body{margin:0;padding:16px;font-family:-apple-system,sans-serif;background:#f7f5ef;color:#1b1b1b;}"
           "h1{margin:0 0 12px;font-size:22px;text-align:center;}"
           ".bar{display:flex;gap:8px;margin-bottom:14px;}"
           "select,input{flex:1;padding:10px;border-radius:10px;border:1px solid #ccc;font-size:15px;background:#fff;}"
           ".card{background:#fff;border-radius:14px;padding:18px;line-height:2.1;font-size:22px;box-shadow:0 2px 10px rgba(0,0,0,.05);}"
           ".meta{font-size:13px;color:#666;margin-bottom:10px;text-align:center;}"
           "</style></head><body>"
           "<h1>القرآن الكريم</h1>"
           "<div class='bar'>"
           "<select id='surahSelect' onchange='loadSurah(this.value)'></select>"
           "<input id='searchInput' type='search' placeholder='ابحث عن سورة...' oninput='filterSurahs(this.value)'>"
           "</div>"
           "<div class='card'><div class='meta' id='status'>جاري تحميل الفهرس...</div><div id='verses'></div></div>"
           "<script>"
           "let surahs=[];"
           "async function init(){"
           "  try{"
           "    const r=await fetch('https://api.alquran.cloud/v1/surah');"
           "    const j=await r.json();"
           "    surahs=j.data||[];"
           "    renderOptions(surahs);"
           "    if(surahs.length)loadSurah(1);"
           "  }catch(e){document.getElementById('status').textContent='تعذر التحميل، تحقق من الاتصال';}"
           "}"
           "function renderOptions(list){"
           "  const s=document.getElementById('surahSelect');"
           "  s.innerHTML=list.map(x=>`<option value='${x.number}'>${x.number}. ${x.name}</option>`).join('');"
           "}"
           "function filterSurahs(q){"
           "  const f=surahs.filter(x=>(x.name+' '+x.englishName).toLowerCase().includes(q.toLowerCase()));"
           "  renderOptions(f.length?f:surahs);"
           "}"
           "async function loadSurah(num){"
           "  document.getElementById('status').textContent='جاري تحميل السورة...';"
           "  try{"
           "    const r=await fetch(`https://api.alquran.cloud/v1/surah/${num}`);"
           "    const j=await r.json();"
           "    const d=j.data;"
           "    document.getElementById('status').textContent=`${d.name} - عدد الآيات: ${d.numberOfAyahs}`;"
           "    document.getElementById('verses').textContent=d.ayahs.map(a=>`${a.text} ﴿${a.numberInSurah}﴾`).join(' ');"
           "  }catch(e){document.getElementById('status').textContent='فشل تحميل السورة';}"
           "}"
           "init();"
           "</script></body></html>";
}

static void PresentQuranOverlay(void) {
    if (hasPresentedQuran) return;

    UIWindow *window = QuranActiveWindow();
    UIViewController *rootVC = window.rootViewController;
    while (rootVC.presentedViewController) {
        rootVC = rootVC.presentedViewController;
    }
    if (!rootVC) return;

    hasPresentedQuran = YES;

    quranVC = [[UIViewController alloc] init];
    quranVC.modalPresentationStyle = UIModalPresentationFullScreen;
    quranVC.view.backgroundColor = [UIColor systemBackgroundColor];

    CGFloat width = quranVC.view.bounds.size.width;
    CGFloat height = quranVC.view.bounds.size.height;

    UIView *headerBar = [[UIView alloc] initWithFrame:CGRectMake(0, 0, width, 96)];
    headerBar.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    headerBar.backgroundColor = [UIColor secondarySystemBackgroundColor];

    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(16, 44, width - 32, 44)];
    titleLabel.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    titleLabel.text = @"القرآن الكريم";
    titleLabel.font = [UIFont boldSystemFontOfSize:22];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    titleLabel.userInteractionEnabled = YES;

    UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc]
