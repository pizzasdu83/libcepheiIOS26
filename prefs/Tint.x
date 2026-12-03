#import "UINavigationItem+HBTintAdditions.h"
#import <UIKit/UINavigationBar+Private.h>
#import "CepheiPrefs-Swift.h"
@import CepheiUI;

@interface UINavigationBar (HBTintAdditions)

@property (nonatomic, copy) HBAppearanceSettings *hb_appearanceSettings;

- (void)_hb_updateTintColorsAnimated:(BOOL)animated;

@end

%hook UINavigationBar

%property (nonatomic, copy) HBAppearanceSettings *hb_appearanceSettings;

#pragma mark - Tint color

- (void)_pushNavigationItem:(UINavigationItem *)item transition:(NSInteger)transition {
	%orig;
	[self _hb_updateTintColorsAnimated:transition != 0];
}

- (UINavigationItem *)_popNavigationItemWithTransition:(NSInteger)transition {
	UINavigationItem *item = %orig;
	[self _hb_updateTintColorsAnimated:transition != 0];
	return item;
}

- (UIColor *)_titleTextColor {
	return self.hb_appearanceSettings.navigationBarTitleColor ?: %orig;
}

%new - (void)_hb_updateTintColorsAnimated:(BOOL)animated {
	NSArray *items = [self respondsToSelector:@selector(navigationItems)] ? [self navigationItems] : self.items;
	HBAppearanceSettings *topSettings = ((UINavigationItem *)items.lastObject).hb_appearanceSettings;

	// Barre jamais thémée par Cephei : on n'y touche pas
	if (topSettings == nil && self.hb_appearanceSettings == nil) {
		return;
	}

	HBAppearanceSettings *appearanceSettings = topSettings ?: [[HBAppearanceSettings alloc] init];
	self.hb_appearanceSettings = appearanceSettings;
	self.barTintColor = appearanceSettings.navigationBarBackgroundColor;
	self.tintColor = [appearanceSettings.navigationBarTintColor ?: appearanceSettings.tintColor hb_colorWithDarkInterfaceVariant];
}

- (void)_setItems:(NSArray *)items transition:(NSInteger)transition reset:(BOOL)reset resetOwningRelationship:(BOOL)resetOwningRelationship {
	%orig;
	[self _hb_updateTintColorsAnimated:transition != 0];
}

%end
