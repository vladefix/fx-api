//+------------------------------------------------------------------+
//|                                           composite-calendar.mqh |
//|                                         Copyright 2025, Vladefix |
//|                                         https://www.vladefix.biz |
//+------------------------------------------------------------------+
//|                                                                  |
//| This file is part of Vladefix's fx-api framework                 |
//|                                                                  |
//| fx-api framework is free software: you can redistribute it and/or|
//| modify it under the terms of the GNU General Public License as   |
//| published by the Free Software Foundation, either version 3 of   |
//| the License, or (at your option) any later version.              |
//|                                                                  |
//| This program is distributed in the hope that it will be useful,  |
//| but WITHOUT ANY WARRANTY; without even the implied warranty of   |
//| MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.             |
//|                                                                  |
//| See the full license at:                                         |
//| https://github.com/vladefix/fx-api/blob/main/LICENSE             |
//|                                                                  |
//+------------------------------------------------------------------+
#property copyright "Copyright 2025, Vladefix"
#property link      "https://www.vladefix.biz"
#property version   "1.00"
#property strict

#include <vladefix/fx-api/core-api/ordered-map.mqh>
#include <vladefix/fx-api/core-api/priority-key.mqh>
#include <vladefix/fx-api/calendar-api/calendar.mqh>

#define FX_CALENDAR_DEFAULT_PRIORITY 100

//+------------------------------------------------------------------+
//+ The calendars of a program, asked together: trading is allowed   |
//+  only if every calendar allows it. With no calendar it is always |
//+  allowed.                                                        |
//+                                                                  |
//+ Calendars are asked in priority order (lower first): put cheap   |
//+  checks first; the first one that blocks gives the reason.       |
//+ Keys are "<priority>-<name>"; names are unique.                  |
//+ Owns the calendars: modules add them when they start and remove  |
//+  them when they stop.                                            |
//+------------------------------------------------------------------+
class CompositeCalendar : public Calendar {

private:
   OrderedMap<Calendar>* calendars;

   Calendar* at(int index) {
      return calendars.get(calendars.getByIndex(index));
   }

   int indexOf(string calendarName) {
      int n = calendars.size();
      for(int i = 0; i < n; i++) {
         if(at(i).getName() == calendarName)
            return i;
      }
      return -1;
   }

public:
   CompositeCalendar() : Calendar("composite-calendar") {
      calendars = new OrderedMap<Calendar>();
   };

   ~CompositeCalendar() {
      delete calendars;
   };

   //+---------------------------------------------------------------+
   //| Adds a calendar; one with the same name is rejected and       |
   //|  deleted. Returns true if added.                              |
   //+---------------------------------------------------------------+
   bool add(Calendar* calendar, int priority = FX_CALENDAR_DEFAULT_PRIORITY) {
      if(calendar == NULL || CheckPointer(calendar) == POINTER_INVALID)
         return false;
      if(contains(calendar.getName())) {
         PrintFormat("%s: calendar '%s' already added", __FUNCTION__, calendar.getName());
         delete calendar;
         return false;
      }
      calendars.put(PriorityKey(priority, calendar.getName()), calendar);
      return true;
   }

   //+---------------------------------------------------------------+
   //| Removes and deletes a calendar; false if not found            |
   //+---------------------------------------------------------------+
   bool remove(string calendarName) {
      int index = indexOf(calendarName);
      if(index < 0)
         return false;
      Calendar* calendar = calendars.remove(calendars.getByIndex(index));
      if(CheckPointer(calendar) == POINTER_DYNAMIC)
         delete calendar;
      return true;
   }

   bool contains(string calendarName) {
      return indexOf(calendarName) >= 0;
   }

   Calendar* get(string calendarName) {
      int index = indexOf(calendarName);
      return index < 0 ? NULL : at(index);
   }

   int size() {
      return calendars.size();
   }

   //+---------------------------------------------------------------+
   //| The first calendar that blocks trading at that time, or NULL  |
   //+---------------------------------------------------------------+
   Calendar* getBlocking(datetime time) {
      int n = calendars.size();
      for(int i = 0; i < n; i++) {
         Calendar* calendar = at(i);
         if(! calendar.isTradingAllowed(time))
            return calendar;
      }
      return NULL;
   }

   virtual bool isTradingAllowed(datetime time) {
      return getBlocking(time) == NULL;
   }

   //+---------------------------------------------------------------+
   //| "<calendar>: <reason>" of the first calendar that blocks      |
   //+---------------------------------------------------------------+
   virtual string getReason(datetime time) {
      Calendar* blocking = getBlocking(time);
      if(blocking == NULL)
         return "";
      string reason = blocking.getReason(time);
      return reason == "" ? blocking.getName() : blocking.getName() + ": " + reason;
   }
};
