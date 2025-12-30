import React, { forwardRef, useRef, useImperativeHandle } from 'react';
import { ViewStyle, processColor } from 'react-native';
import CalendarNativeComponent from '../specs/CalendarNativeComponent';
import { Commands, CalendarRef } from '../specs/CalendarNativeComponent';

export interface CalendarProps {
  style?: ViewStyle;
  firstWeekday?: number;
  selectionColor?: string;
  todayColor?: string;
  headerTitleColor?: string;
  weekdayTextColor?: string;
  eventDates?: string[];
  onDateSelected?: (date: string) => void;
  onMonthChanged?: (month: string) => void;
}

const Calendar = forwardRef<CalendarRef, CalendarProps>(({
  style,
  firstWeekday = 1,
  selectionColor = '#000000ff',
  todayColor = 'rgba(107, 235, 255, 1)',
  headerTitleColor = 'rgba(107, 77, 255, 1)',
  weekdayTextColor = 'rgba(0, 0, 0, 1)',
  eventDates = [],
  onDateSelected,
  onMonthChanged,
}, ref) => {
  const nativeRef = useRef(null);

  useImperativeHandle(ref, () => ({
    setCurrentPage: (date: string) => {
      if (nativeRef.current) {
        Commands.setCurrentPage(nativeRef.current, date);
      }
    },
    addEvent: (date: string) => {
      if (nativeRef.current) {
        Commands.addEvent(nativeRef.current, date);
      }
    },
  }));

  return (
    <CalendarNativeComponent
      ref={nativeRef}
      style={style}
      firstWeekday={firstWeekday}
      selectionColor={processColor(selectionColor)}
      todayColor={processColor(todayColor)}
      headerTitleColor={processColor(headerTitleColor)}
      weekdayTextColor={processColor(weekdayTextColor)}
      eventDates={eventDates}
      onDateSelected={(event) => {
        onDateSelected?.(event.nativeEvent.date);
      }}
      onMonthChanged={(event) => {
        onMonthChanged?.(event.nativeEvent.month);
      }}
    />
  );
});

Calendar.displayName = 'Calendar';

export default Calendar;