/* 
####################################################
### AGNoStep  -  Applications
### (c) 2026 - Patrick Cardona
### Author: Patrick Cardona
###
### Thanks for the GNUstep Developers Community.
### This application is free software.
### Read complete License in the root directory.
####################################################

####################################################
### Meteo
### Preferences Controller
### Interface
####################################################
*/

#import <AppKit/AppKit.h>

@interface PreferencesController : NSObject


{    
  NSWindow *prefsWindow;    
  NSTextField *locationTextField;
}

- (instancetype) init;
- (IBAction) showPreferences: (id)sender;
- (IBAction) saveLocation: (id)sender;
- (IBAction) cancelPreferences: (id)sender;

@end