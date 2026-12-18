include $(GNUSTEP_MAKEFILES)/common.make

#
# Application
#
VERSION = 0.4
PACKAGE_NAME = Meteo
APP_NAME = Meteo
Meteo_APPLICATION_ICON = weather.tiff 

#
# Resource files
#
Meteo_RESOURCE_FILES = \
Resources/weather.tiff \
Resources/Menu-GNUstep.gsmarkup \
Resources/Menu-OSX.gsmarkup \
Resources/TargetWindow.gsmarkup

#
# Header files
#
Meteo_HEADER_FILES = \
MyDelegate.h \
PreferencesController.h \
PredictionController.h

#
# Objective-C Class files
#
Meteo_OBJC_FILES = \
MyDelegate.m \
PreferencesController.m \
PredictionController.m

#
# Other sources
#
Meteo_OBJC_FILES += \
Main.m

#
# Localization
#
Meteo_LANGUAGES = English French
Meteo_LOCALIZED_RESOURCE_FILES = \
Localizable.strings \
InfoPlist.strings \
Menu-GNUstep.strings \
Menu-OSX.strings \
TargetWindow.strings

#
#  Lib Renaissance
#
ifeq ($(FOUNDATION_LIB), apple)
  ADDITIONAL_INCLUDE_DIRS += -framework Renaissance
  ADDITIONAL_GUI_LIBS += -framework Renaissance
else
  ADDITIONAL_LIB_DIRS += -L$(GNUSTEP_LOCAL_LIBRARIES)
  ADDITIONAL_GUI_LIBS += -Wl,--no-as-needed -lRenaissance -Wl,--as-needed

endif

#
# Makefiles
#
include $(GNUSTEP_MAKEFILES)/application.make
