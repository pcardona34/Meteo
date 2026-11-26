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
### Prediction Controller
### Implementation
####################################################
*/

#import <AppKit/AppKit.h>
#import <X11/Xlib.h>
#import <Renaissance/Renaissance.h>
#import "PredictionController.h"

@implementation PredictionController : NSObject

- (BOOL) checkScript 
{
  NSString *meteoScript = @"/usr/local/bin/MeteoLauncher.sh";
  
  NSFileManager *manager = [NSFileManager defaultManager];  
  BOOL exists = [manager fileExistsAtPath: meteoScript];  
  
  if (exists) {  
    return YES;  
  } else {  
    NSAlert *alert = [[[NSAlert alloc] init] autorelease];
    [alert setMessageText: _(@"A script is missing")];
    [alert setInformativeText: [NSString stringWithFormat: _(@"The expected script: %@ was not found."), meteoScript]];
    [alert runModal];
    [NSApp terminate:nil];
    return NO; // this will never be executed  
  } 
}

- (BOOL) checkHelper 
{
  NSString *meteoHelper = @"/usr/local/bin/meteo_prediction_socket";
  
  NSFileManager *manager = [NSFileManager defaultManager];  
  BOOL exists = [manager fileExistsAtPath: meteoHelper];  
  
  if (exists) {  
    return YES;  
  } else {  
    NSAlert *alert = [[[NSAlert alloc] init] autorelease];
    [alert setMessageText: _(@"A Helper is missing")];
    [alert setInformativeText: [NSString stringWithFormat: _(@"The expected helper: %@ was not found."), meteoHelper]];
    [alert runModal];
    [NSApp terminate:nil];
    return NO; // this will never be executed  
  } 
}

- (IBAction) openPrediction: (id)sender
{
	[self performPrediction];
}

- (void) performPrediction
{
  if ( [self checkScript] && [self checkHelper] ){
  
  /* location */
  NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
  NSString *location = [defaults stringForKey:@"LocationName"];
  
  /* Setting language prefix: langOption  */
  NSArray *languages = [[NSUserDefaults standardUserDefaults]   
              stringArrayForKey:@"NSLanguages"];  
  NSString *firstLanguage = [languages firstObject];  
  NSString *languagePrefix = [[firstLanguage substringToIndex: 2] lowercaseString];
  NSLog(@"Prefix Language: %@", languagePrefix);
  //NSString *langOption = [NSString stringWithFormat: @"?lang=%@", languagePrefix];
  
  // Initializing  the Target Window
  [NSBundle loadGSMarkupNamed: @"TargetWindow" owner: self];
  // Ask the backend window for its native X11 window.
  void *ref = [targetWindow windowRef];
  NSString *parentXID = [NSString stringWithFormat:@"%p", ref];
  NSLog(@"Parent XID: %@", parentXID);
  
  bridge = [[NSTask alloc] init];
    [bridge setLaunchPath:@"/usr/local/bin/meteo_prediction_socket"];
    [bridge setArguments:[NSArray arrayWithObjects:
      parentXID, @"0", @"0", @"900", @"600", location, languagePrefix, nil]];
      
      NSMutableDictionary *env = [NSMutableDictionary dictionaryWithDictionary:
        [[NSProcessInfo processInfo] environment]];
    [bridge setEnvironment:env];
      
   @try {
    [bridge launch];
      NSLog(@"Socket helper launched");
      
      /* Monitor the task in the background */
        [self performSelectorInBackground:@selector(waitForHelperAndClose) 
                               withObject:nil];
                               
  	} @catch (NSException *exception) {
    NSLog(@"Could not launch task: %@ — %@",
          [exception name], [exception reason]);
	}
 } // end of if

}


- (void) waitForHelperAndClose
{
    [bridge waitUntilExit];
    NSLog(@"Helper exited with status %d", [bridge terminationStatus]);
    
    [self performSelectorOnMainThread:@selector(closeWindow) 
                            withObject:nil 
                         waitUntilDone:NO];
}

- (void) closeWindow
{
    [targetWindow close];
}

@end
