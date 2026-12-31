// Copyright (C) 2002-2008 Nikolaus Gebhardt
// Copyright (C) 2008 Redshift Software, Inc.
// Copyright (C) 2012 Patryk Nadrowski
// This file is part of the "Irrlicht Engine".
// For conditions of distribution and use, see copyright notice in irrlicht.h

#include "SDL.h"
#include "SDL_syswm.h"

#import "CIrrDeviceiOS.h"
#import <sys/utsname.h>
#import <Foundation/NSString.h>
#import <Foundation/NSURL.h>
#import <UIKit/UIKit.h>

#if TARGET_OS_TV
#import <AVFoundation/AVFoundation.h>

static void logTVAudioRoute()
{
    AVAudioSession *session = AVAudioSession.sharedInstance;
    for (AVAudioSessionPortDescription *out in session.currentRoute.outputs)
        fprintf(stderr, "STK audio: %s (%s), policy %ld, %.0f Hz\n",
                out.portType.UTF8String, out.portName.UTF8String,
                (long)session.routeSharingPolicy, session.sampleRate);
}

void configureTVAudio()
{
    AVAudioSession *session = AVAudioSession.sharedInstance;
    NSError *error = nil;
    if (![session setCategory:AVAudioSessionCategoryPlayback
                         mode:AVAudioSessionModeDefault
           routeSharingPolicy:AVAudioSessionRouteSharingPolicyLongFormAudio
                      options:0 error:&error] || ![session setActive:YES error:&error])
        fprintf(stderr, "STK audio: %s\n", error.localizedDescription.UTF8String);
    logTVAudioRoute();
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        [NSNotificationCenter.defaultCenter addObserverForName:AVAudioSessionRouteChangeNotification
            object:nil queue:NSOperationQueue.mainQueue usingBlock:^(NSNotification *note) {
                logTVAudioRoute();
            }];
    });
}

@interface STKTVSceneDelegate : UIResponder <UIWindowSceneDelegate>
@property(nonatomic,strong) UIWindow *window;
@end
static UIWindowScene *gameScene;
static UIWindow *gameWindow;
static void attachGameWindow()
{
    if (!gameWindow || !gameScene) return;
    gameWindow.windowScene = gameScene;
    ((STKTVSceneDelegate *)gameScene.delegate).window = gameWindow;
    [gameWindow makeKeyAndVisible];
}
@implementation STKTVSceneDelegate
- (void)scene:(UIScene *)scene willConnectToSession:(UISceneSession *)session
      options:(UISceneConnectionOptions *)options
{
    gameScene = (UIWindowScene *)scene;
    attachGameWindow();
}
- (void)sceneDidDisconnect:(UIScene *)scene
{
    if (gameScene == scene) gameScene = nil;
}
@end
#endif

extern void getConfigForDevice(const char* dev);
extern void override_default_params_for_mobile();
extern int ios_main(int argc, char *argv[]);

std::string irr::CIrrDeviceiOS::getSystemLanguageCode()
{
    NSString* language = [[NSLocale preferredLanguages] firstObject];
    return std::string([language UTF8String]);
}
void irr::CIrrDeviceiOS::openURLiOS(const char* url)
{
    UIApplication* application = [UIApplication sharedApplication];
    NSString* url_nsstring = [NSString stringWithCString:url encoding:NSUTF8StringEncoding];
    NSURL* nsurl_val = [NSURL URLWithString:url_nsstring];
    [application openURL:nsurl_val];
}
void irr::CIrrDeviceiOS::debugPrint(const char* line)
{
    NSString* ns = [NSString stringWithUTF8String:line];
    NSLog(@"%@", ns);
}

extern "C" void init_objc(SDL_SysWMinfo* info, float* top, float* bottom, float* left, float* right)
{
#if TARGET_OS_TV
    gameWindow = info->info.uikit.window;
    attachGameWindow();
#endif
    if (@available(iOS 11.0, *))
    {
        *top = info->info.uikit.window.safeAreaInsets.top,
        *bottom = info->info.uikit.window.safeAreaInsets.bottom,
        *left = info->info.uikit.window.safeAreaInsets.left,
        *right = info->info.uikit.window.safeAreaInsets.right;
    }
}

#ifdef main
#undef main
#endif
int main(int argc, char *argv[])
{
#if TARGET_OS_TV
    // Route gamepad events through SDL only, keeping the remote separate.
    SDL_SetHint(SDL_HINT_AUDIO_CATEGORY, "playback");
    SDL_SetHint(SDL_HINT_APPLE_TV_CONTROLLER_UI_EVENTS, "0");
    SDL_SetHint(SDL_HINT_TV_REMOTE_AS_JOYSTICK, "0");
#endif
    override_default_params_for_mobile();
    struct utsname system_info;
    uname(&system_info);
    NSString* model = [NSString stringWithCString:system_info.machine
        encoding:NSUTF8StringEncoding];
    getConfigForDevice([model UTF8String]);
    return SDL_UIKitRunApp(argc, argv, ios_main);
}
