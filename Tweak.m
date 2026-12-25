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
           "body{margin:0;padding:14px;font-family:-apple-system,sans-serif;background:#f7f5ef;color:#1b1b1b;}"
           ".search{width:100%;box-sizing:border-box;padding:12px;border-radius:12px;border:1px solid #d4cfc3;font-size:16px;background:#fff;margin-bottom:12px;}"
           ".list{display:flex;flex-direction:column;gap:8px;}"
           ".item{display:flex;justify-content:space-between;align-items:center;background:#fff;padding:14px 16px;border-radius:12px;box-shadow:0 1px 4px rgba(0,0,0,.05);cursor:pointer;}"
           ".item:active{background:#ece6d8;}"
           ".num{font-weight:700;color:#2b6cb0;}"
           ".meta{font-size:13px;color:#666;}"
           ".reader{display:none;background:#fff;border-radius:14px;padding:18px;box-shadow:0 2px 10px rgba(0,0,0,.06);}"
           ".back{padding:10px 14px;border:none;border-radius:10px;background:#1f2937;color:#fff;font-size:15px;margin-bottom:14px;cursor:pointer;}"
           ".title{font-size:22px;font-weight:700;text-align:center;margin-bottom:6px;}"
           ".verses{line-height:2.2;font-size:23px;text-align:justify;}"
           "</style></head><body>"
           "<div id='listView'>"
           "<input id='search' class='search' type='search' placeholder='ابحث عن اسم أو رقم سورة...' oninput='renderList()'>"
           "<div id='status' class='meta' style='text-align:center;margin-bottom:10px;'>جاري تحميل السور...</div>"
           "<div id='list' class='list'></div>"
           "</div>"
           "<div id='readerView' class='reader'>"
           "<button class='back' onclick='showList()'>← كل السور</button>"
           "<div id='surahTitle' class='title'></div>"
           "<div id='surahMeta' class='meta' style='text-align:center;margin-bottom:14px;'></div>"
           "<div id='verses' class='verses'></div>"
           "</div>"
           "<script>"
           "let surahs=[];"
           "async function init(){"
           "  try{"
           "    const r=await fetch('https://api.alquran.cloud/v1/surah');"
           "    const j=await r.json();"
           "    surahs=j.data||[];"
           "    document.getElementById('status').textContent='اضغط على أي سورة لقراءتها';"
           "    renderList();"
           "  }catch(e){document.getElementById('status').textContent='تعذر تحميل السور، تأكد من الإنترنت';}"
           "}"
           "function renderList(){"
           "  const q=(document.getElementById('search').value||'').trim().toLowerCase();"
           "  const list=document.getElementById('list');"
           "  const filtered=surahs.filter(s=>String(s.number).includes(q)||s.name.toLowerCase().includes(q)||s.englishName.toLowerCase().includes(q));"
           "  list.innerHTML=filtered.map(s=>`<div class='item' onclick='openSurah(${s.number})'><div><span class='num'>${s.number}.</span> <strong>${s.name}</strong></div><div class='meta'>${s.numberOfAyahs} آية</div></div>`).join('');"
           "}"
           "async function openSurah(num){"
           "  document.getElementById('listView').style.display='none';"
           "  document.getElementById('readerView').style.display='block';"
           "  document.getElementById('surahTitle').textContent='جاري التحميل...';"
           "  document.getElementById('surahMeta').textContent='';"
           "  document.getElementById('verses').textContent='';"
           "  try{"
           "    const r=await fetch(`https://api.alquran.cloud/v1/surah/${num}`);"
           "    const j=await r.json();"
           "    const d=j.data;"
           "    document.getElementById('surahTitle').textContent=d.name;"
           "    document.getElementById('surahMeta').textContent=`رقمها ${d.number} • ${d.numberOfAyahs} آية`;"
           "    document.getElementById('verses').textContent=d.ayahs.map(a=>`${a.text} ﴿${a.numberInSurah}﴾`).join(' ');"
           "    window.scrollTo(0,0);"
           "  }catch(e){document.getElementById('surahTitle').textContent='تعذر فتح السورة';}"
           "}"
           "function showList(){"
           "  document.getElementById('readerView').style.display='none';"
           "  document.getElementById('listView').style.display='block';"
           "  window.scrollTo(0,0);"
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
        initWithTarget:[QuranTapHandler class]
                action:@selector(handleSecretTap)];
    tapGesture.numberOfTapsRequired = 1;
    [titleLabel addGestureRecognizer:tapGesture];
    [headerBar addSubview:titleLabel];

    WKWebViewConfiguration *config = [[WKWebViewConfiguration alloc] init];
    WKWebView *webView = [[WKWebView alloc] initWithFrame:CGRectMake(0, 96, width, height - 96)
                                            configuration:config];
    webView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [webView loadHTMLString:QuranHTMLContent() baseURL:[NSURL URLWithString:@"https://api.alquran.cloud"]];

    [quranVC.view addSubview:webView];
    [quranVC.view addSubview:headerBar];

    [rootVC presentViewController:quranVC animated:NO completion:nil];
}

__attribute__((constructor))
static void QuranTweakInit(void) {
    [[NSNotificationCenter defaultCenter] addObserverForName:UIApplicationDidBecomeActiveNotification
                                                      object:nil
                                                       queue:[NSOperationQueue mainQueue]
                                                  usingBlock:^(NSNotification *note) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.8 * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{
            PresentQuranOverlay();
        });
    }];
}
