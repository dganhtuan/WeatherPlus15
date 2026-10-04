#import <Foundation/Foundation.h>
#import "WPPRootListController.h"
#import <spawn.h>

@implementation WPPRootListController

- (NSArray *)specifiers {
	if (!_specifiers) {
		_specifiers = [self loadSpecifiersFromPlistName:@"Root" target:self];
	}
	return _specifiers;
}

- (void)killWeather {
    pid_t pid;
    const char* args[] = {"killall", "-9", "Weather", NULL};
    posix_spawn(&pid, "/var/jb/usr/bin/killall", NULL, NULL, (char* const*)args, NULL);
}
@end