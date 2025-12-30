//
//  RCTFSCalendar.mm
//  Demo
//
//  Created by Krishan Madushanka on 2025-12-06.
//

#import "RCTFSCalendar.h"

#import <react/renderer/components/AppSpec/ComponentDescriptors.h>
#import <react/renderer/components/AppSpec/EventEmitters.h>
#import <react/renderer/components/AppSpec/Props.h>
#import <react/renderer/components/AppSpec/RCTComponentViewHelpers.h>
#import <FSCalendar/FSCalendar.h>

using namespace facebook::react;

@interface RCTFSCalendar () <RCTCustomCalendarViewProtocol, FSCalendarDelegate, FSCalendarDataSource>
@end

@implementation RCTFSCalendar {
  FSCalendar *_calendar;
  NSMutableArray<NSString *> *_eventDates;
}

- (instancetype)init
{
  if (self = [super init]) {
    _calendar = [[FSCalendar alloc] initWithFrame:CGRectZero];
    _calendar.delegate = self;
    _calendar.dataSource = self;
    _eventDates = [NSMutableArray array];
    [self addSubview:_calendar];
  }
  return self;
}

- (void)updateProps:(Props::Shared const &)props oldProps:(Props::Shared const &)oldProps
{
  const auto &oldViewProps = *std::static_pointer_cast<CustomCalendarProps const>(_props);
  const auto &newViewProps = *std::static_pointer_cast<CustomCalendarProps const>(props);
  
  // Handle firstWeekday
  if (oldViewProps.firstWeekday != newViewProps.firstWeekday) {
    _calendar.firstWeekday = newViewProps.firstWeekday;
  }
  
  // Handle selectionColor
  if (oldViewProps.selectionColor != newViewProps.selectionColor) {
    _calendar.appearance.selectionColor = [self colorFromSharedColor:newViewProps.selectionColor];
  }
  
  // Handle todayColor
  if (oldViewProps.todayColor != newViewProps.todayColor) {
    _calendar.appearance.todayColor = [self colorFromSharedColor:newViewProps.todayColor];
  }
  
  // Handle headerTitleColor
  if (oldViewProps.headerTitleColor != newViewProps.headerTitleColor) {
    _calendar.appearance.headerTitleColor = [self colorFromSharedColor:newViewProps.headerTitleColor];
  }
  
  // Handle weekdayTextColor
  if (oldViewProps.weekdayTextColor != newViewProps.weekdayTextColor) {
      _calendar.appearance.weekdayTextColor = [self colorFromSharedColor:newViewProps.weekdayTextColor];
  }
  
  // Handle eventDates
  if (oldViewProps.eventDates != newViewProps.eventDates) {
    [_eventDates removeAllObjects];
    for (const auto &dateStr : newViewProps.eventDates) {
      NSString *nsDateStr = [NSString stringWithCString:dateStr.c_str() encoding:NSUTF8StringEncoding];
      [_eventDates addObject:nsDateStr];
    }
    [_calendar reloadData];
  }
  
  [super updateProps:props oldProps:oldProps];
}

- (void)layoutSubviews
{
  [super layoutSubviews];
  _calendar.frame = self.bounds;
}

#pragma mark - RCTCustomCalendarViewProtocol

- (void)handleCommand:(const NSString *)commandName args:(const NSArray *)args
{
  RCTCustomCalendarHandleCommand(self, commandName, args);
}

#pragma mark - Commands

- (void)setCurrentPage:(NSString *)date
{
  NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
  [formatter setDateFormat:@"yyyy-MM-dd"];
  NSDate *targetDate = [formatter dateFromString:date];
  
  if (targetDate) {
    [_calendar setCurrentPage:targetDate animated:YES];
  }
}

- (void)addEvent:(NSString *)date
{
  if (![_eventDates containsObject:date]) {
    [_eventDates addObject:date];
    [_calendar reloadData];
  }
}

#pragma mark - FSCalendarDelegate

- (void)calendar:(FSCalendar *)calendar didSelectDate:(NSDate *)date atMonthPosition:(FSCalendarMonthPosition)monthPosition
{
  NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
  [formatter setDateFormat:@"yyyy-MM-dd"];
  NSString *dateString = [formatter stringFromDate:date];
  
  CustomCalendarEventEmitter::OnDateSelected event = CustomCalendarEventEmitter::OnDateSelected{
    CustomCalendarEventEmitter::OnDateSelected{std::string([dateString UTF8String])}
  };
  self.eventEmitter.onDateSelected(event);
}

- (void)calendarCurrentPageDidChange:(FSCalendar *)calendar
{
  NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
  [formatter setDateFormat:@"yyyy-MM"];
  NSString *monthString = [formatter stringFromDate:calendar.currentPage];
  
  CustomCalendarEventEmitter::OnMonthChanged event = CustomCalendarEventEmitter::OnMonthChanged{
    CustomCalendarEventEmitter::OnMonthChanged{std::string([monthString UTF8String])}
  };
  self.eventEmitter.onMonthChanged(event);
}

#pragma mark - FSCalendarDataSource

- (NSInteger)calendar:(FSCalendar *)calendar numberOfEventsForDate:(NSDate *)date
{
  NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
  [formatter setDateFormat:@"yyyy-MM-dd"];
  NSString *dateString = [formatter stringFromDate:date];
  
  if (_eventDates && [_eventDates containsObject:dateString]) {
    return 1;
  }
  return 0;
}

#pragma mark - Helpers

- (UIColor *)colorFromSharedColor:(const SharedColor &)sharedColor {
    if (!sharedColor) {
        return nil;
    }
    
    auto colorComponents = colorComponentsFromColor(sharedColor);
    
    CGFloat alpha = colorComponents.alpha;
    if (alpha == 0.0) {
        alpha = 1.0;
    }
    
    return [UIColor colorWithRed:colorComponents.red
                           green:colorComponents.green
                            blue:colorComponents.blue
                           alpha:alpha];
}

// Event emitter convenience method
- (const CustomCalendarEventEmitter &)eventEmitter
{
  return static_cast<const CustomCalendarEventEmitter &>(*_eventEmitter);
}

+ (ComponentDescriptorProvider)componentDescriptorProvider
{
  return concreteComponentDescriptorProvider<CustomCalendarComponentDescriptor>();
}

@end