#import <Foundation/Foundation.h>

#if __has_attribute(swift_private)
#define AC_SWIFT_PRIVATE __attribute__((swift_private))
#else
#define AC_SWIFT_PRIVATE
#endif

/// The resource bundle ID.
static NSString * const ACBundleID AC_SWIFT_PRIVATE = @"com.birinciberke.FitnessTracker";

/// The "AccentColor" asset catalog color resource.
static NSString * const ACColorNameAccentColor AC_SWIFT_PRIVATE = @"AccentColor";

/// The "AccentCyan" asset catalog color resource.
static NSString * const ACColorNameAccentCyan AC_SWIFT_PRIVATE = @"AccentCyan";

#undef AC_SWIFT_PRIVATE
