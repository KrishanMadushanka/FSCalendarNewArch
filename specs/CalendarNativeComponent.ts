import type { HostComponent, ViewProps } from 'react-native';
import { codegenNativeComponent, ProcessedColorValue } from 'react-native';
import {
  DirectEventHandler,
  Int32,
} from 'react-native/Libraries/Types/CodegenTypes';
import codegenNativeCommands from 'react-native/Libraries/Utilities/codegenNativeCommands';

type DateSelectedEvent = {
  date: string;
};

type MonthChangedEvent = {
  month: string;
};

export interface NativeProps extends ViewProps {
  // Events
  onDateSelected?: DirectEventHandler<DateSelectedEvent>;
  onMonthChanged?: DirectEventHandler<MonthChangedEvent>;

  // Props
  firstWeekday?: Int32;
  selectionColor?: ProcessedColorValue | null;
  todayColor?: ProcessedColorValue | null;
  headerTitleColor?: ProcessedColorValue | null;
  weekdayTextColor?: ProcessedColorValue | null;
  eventDates?: string[];
}

export interface CalendarRef {
  setCurrentPage: (date: string) => void;
  addEvent: (date: string) => void;
}

export interface NativeCommands {
  setCurrentPage: (viewRef: React.ElementRef<HostComponent<NativeProps>>, date: string) => void;
  addEvent: (viewRef: React.ElementRef<HostComponent<NativeProps>>, date: string) => void;
}

export const Commands: NativeCommands = codegenNativeCommands<NativeCommands>({
  supportedCommands: ['setCurrentPage', 'addEvent'],
});

export default codegenNativeComponent<NativeProps>(
  'CustomCalendar',
) as HostComponent<NativeProps>;