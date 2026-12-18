/* 
####################################################
### A G N o S t e p  -  Desktop - by Patrick Cardona
### (c) 2026 - pcardona34 @ Github
### Author: Patrick Cardona
###
### Thanks for the GNUstep Developers Community.
### This application is free software.
### Read complete License in the root directory.
####################################################

####################################################
### Meteo.app: 
### model of AppIcon with features
### <<< Renaissance release >>>
### Implementation: MyDelegate.m
####################################################
*/

#import <AppKit/AppKit.h>
#import "MyDelegate.h"
#import "PreferencesController.h"
#import "PredictionController.h"


@implementation MyDelegate

- (instancetype) init 
{    
  if ((self = [super init])) 
    {        
      currentLocation = nil;
      }    
    return self;
}

- (void) dealloc 
{    
  [currentLocation release];
  [super dealloc];
}


/* ****************************************************************************
 * Setting current location
 * as default
 **************************************************************************** */

- (void) setCurrentLocation: (NSString *)location 
{    
  if (location == currentLocation) 
    return;    
  
  [currentLocation release];
  currentLocation = [location copy];
   
  // Persist to defaults (optional if saved elsewhere)    
  NSUserDefaults *defs = [NSUserDefaults standardUserDefaults];
  [defs setObject:currentLocation forKey: @"LocationName"];    
  [defs synchronize];
  
}

/* **************************************************************************
 * currentLocation
 * 
 ************************************************************************** */

- (NSString *) currentLocation 
{
  return [[currentLocation retain] autorelease];
}

/* ****************************************************************************
 * Action to launch the prefs Panel from menu
 **************************************************************************** */
 
- (IBAction) openPreferences:(id)sender 
{    
  [prefsController showPreferences:sender];
}

/* ****************************************************************************
 * Getting current date
 **************************************************************************** */

- (NSString *) getDate
{
  // We declare an NSCalendarDate to retrieve the current date
     NSCalendarDate *date = [NSCalendarDate calendarDate];
  /* We expect  a date formatted as: '25 mar.' by example
     But this seems buggy...*/
     NSDateFormatter *dateFormat = [[NSDateFormatter alloc] init];
     /* We want a consistent date format with historic Birthday date format
      * Thanks to Richard FM for the following ref:
      * See: https://unicode-org.github.io/icu/userguide/format_parse/datetime/
      * And also: 
      * https://packages.debian.org/en/stable/misc/birthday
     */
     [dateFormat setDateFormat: @"dd/MM"];
     NSString *info = [dateFormat stringFromDate: date];
     [dateFormat release];
      NSLog(@"This is the current date: %@", info);
      return info;
}


/* ****************************************************************************
 * Infos: getting the text to put on the Icon
 * Firstly: getTemp: improved by Luna (GPT-6) AI
 **************************************************************************** */

- (NSString *)getTemp
{
    if ([currentLocation length] == 0) {
        return @"--°";
    }

    // Encode the location so spaces and punctuation are safe in the URL.
    NSString *escapedLocation =
        [currentLocation stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding];

    NSString *urlString =
        [NSString stringWithFormat:@"https://wttr.in/%@?format=%%t",
                                   escapedLocation];

    NSTask *task = [[NSTask alloc] init];
    NSPipe *pipe = [NSPipe pipe];

    [task setLaunchPath:@"/usr/bin/curl"];
    [task setArguments:[NSArray arrayWithObjects:
        @"-fsS",
        @"--connect-timeout", @"5",
        @"--max-time", @"10",
        urlString,
        nil]];
    [task setStandardOutput:pipe];

    NSString *temperature = nil;

    @try {
        [task launch];

        // Read before waiting, so a full pipe cannot block the child process.
        NSData *data = [[pipe fileHandleForReading] readDataToEndOfFile];
        [task waitUntilExit];

        if ([task terminationStatus] == 0 && [data length] > 0) {
            NSString *response =
                [[[NSString alloc] initWithData:data
                                       encoding:NSUTF8StringEncoding] autorelease];

            temperature = [response stringByTrimmingCharactersInSet:
                [NSCharacterSet whitespaceAndNewlineCharacterSet]];

            if ([temperature length] == 0) {
                temperature = nil;
            }
        }
    }
    @catch (NSException *exception) {
        NSLog(@"Could not retrieve weather: %@", [exception reason]);
    }

    [task release];

    if (temperature == nil) {
        NSLog(@"Weather request failed for location: %@", currentLocation);
        return @"--°";
    }

    NSLog(@"Current temperature: %@", temperature);
    return temperature;
}

/* ****************************************************************************
 * Drawing the getted infos on the NSImage representation
 * Imprvoved code suggested by Luna AI
 ****************************************************************************** */

- (void) drawImage
{
    NSLog(@"Enter in drawImage...");
     
    // We retrieve infos
      
    NSString *currentDate = [self getDate];
    NSString *currentTemp = [self getTemp];
    
    NSImage *composedIcon =
    [self iconWithDate:currentDate temperature:currentTemp];

    [[NSApplication sharedApplication] setApplicationIconImage:composedIcon];
       
  NSLog(@"End of drawImage...");
    
}

/* *********************************************************
 * Methods improved by Luna (GPT-6) AI
 * ********************************************************* */
 
- (NSImage *) iconWithDate: (NSString *) date temperature: (NSString *) temperature
{
    NSSize size = NSMakeSize(48, 48);
    NSImage *image = [[NSImage alloc] initWithSize:size];

    [image lockFocus];

    NSImage *baseIcon = [NSImage imageNamed:@"weather.tiff"];
                                 
    if (baseIcon) {
      // Dim the base icon to improve text contrast.
      [[NSColor colorWithCalibratedWhite:0.0 alpha:0.45] set];
      NSRectFillUsingOperation(NSMakeRect(0, 0, size.width, size.height),
                         NSCompositeSourceOver);

      [baseIcon drawInRect:NSMakeRect(0, 0, size.width, size.height)];
    }else{
      // Draw a background first
      [[NSColor darkGrayColor] set];
      NSRectFill(NSMakeRect(0, 0, size.width, size.height));
    }

    NSString *text = [NSString stringWithFormat:@"%@\n%@", date, temperature];
    
    [[NSColor colorWithCalibratedWhite:0.0 alpha:0.5] set];
    NSRectFillUsingOperation(NSMakeRect(0, 0, size.width, size.height),
                         NSCompositeSourceOver);

    NSDictionary *attributes = [NSDictionary dictionaryWithObjectsAndKeys:
	 [NSFont boldSystemFontOfSize:11], NSFontAttributeName, 
    [NSColor whiteColor], NSForegroundColorAttributeName,
		nil];
    
    NSAttributedString *attributedText =
        [[NSAttributedString alloc] initWithString:text attributes:attributes];

    NSSize textSize = [attributedText size];
    NSPoint point = NSMakePoint((size.width - textSize.width) / 2,
                                (size.height - textSize.height) / 2);
    [attributedText drawAtPoint:point];

    [image unlockFocus];
    return [image autorelease]; // Omit/adjust if using ARC.
}

/* **********************************************************
 * End of improved methods
 ************************************************************ */
 

/* **************************************************************************** */
/*
 * showPrediction: performed from menu
 *
 ****************************************************************************** */
 
- (void) showPrediction: (id) sender
{
  [predictionController openPrediction: nil];
}

/* ************************************************************************* */
/*
 * Standard method to prepare the UI 
 * from the delegate: applicationDidFinishLaunching
 *
 **************************************************************************** */

- (void) applicationDidFinishLaunching:(NSNotification *)notification 
{
    // Uncomment to debug
    NSLog(@"Application did finish launching");
  
    prefsController = [[PreferencesController alloc] init];
    predictionController = [PredictionController new];  
  
    // We retrieve default pref: location
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    NSString *location = [defaults stringForKey:@"LocationName"];
      if (location == nil) 
        {
          location = @"Grandrieu"; // default
          [defaults setObject:location forKey:@"LocationName"];
          [defaults synchronize];    
        }    // use location: set model, fetch weather, update UI...    
    [self setCurrentLocation:location];
    
    [self drawImage]; 
 
   // Timer to call drawRepOnIcon every n sec. 
   [NSTimer scheduledTimerWithTimeInterval: 1800.0
                      target: self
                      selector:@selector(drawImage)
                      userInfo: nil 
                      repeats:YES];
                              
   
}

@end
