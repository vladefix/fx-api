# Calendar API

The calendar API answers one question: **is trading allowed at this time?**
Trading hours, economic news, holidays and similar rules are each a `Calendar`; the program asks all of them together through one `CompositeCalendar`.

It works the same on **MetaTrader 4 (MT4)** and **MetaTrader 5 (MT5)**.

---

## ✨ Features

- `Calendar` interface with `isTradingAllowed(time)` and a reason for logs and panels
- The time is passed in, so a calendar behaves the same live and in the Strategy Tester
- `CompositeCalendar`: allowed only if every calendar allows; always allowed when empty
- Calendars asked in priority order; the first that blocks gives the reason
- Calendars added and removed by modules when they start and stop

---

## 📦 Class Overview

```
class Calendar : public Component {
public:
    Calendar(string name);
    virtual string getName();
    virtual bool   isTradingAllowed(datetime time) = 0;
    virtual string getReason(datetime time);          // default ""
};

class CompositeCalendar : public Calendar {
public:
    bool add(Calendar* calendar, int priority = 100); // owns it; names are unique
    bool remove(string name);                         // deletes it
    bool contains(string name);
    Calendar* get(string name);
    int  size();
    Calendar* getBlocking(datetime time);             // first that blocks, or NULL
    virtual bool   isTradingAllowed(datetime time);   // every calendar allows
    virtual string getReason(datetime time);          // "<name>: <reason>"
};

class CalendarFactory {
public:
    static CompositeCalendar* get();                  // the program calendar
    static void destroy();                            // call from OnDeinit
};
```

---

## 🔢 Order

Calendars are kept in an `OrderedMap` under the key `"<priority>-<name>"` (see `core-api/priority-key.mqh`):

- lower priority is asked first: put cheap checks (hours) before expensive ones (news);
- equal priorities are asked in name order;
- a second calendar with the same name is rejected, so none is replaced by mistake.

---

## Usage

```
class TradingHours : public Calendar {
   int startHour, stopHour;
public:
   TradingHours(int start, int stop) : Calendar("trading-hours") { startHour = start; stopHour = stop; };
   virtual bool isTradingAllowed(datetime time) {
      MqlDateTime t;
      TimeToStruct(time, t);
      return startHour <= stopHour ? (t.hour >= startHour && t.hour < stopHour)
                                   : (t.hour >= startHour || t.hour < stopHour);   // across midnight
   }
   virtual string getReason(datetime time) { return StringFormat("outside %02d:00-%02d:00", startHour, stopHour); }
};

// a module adds its calendar when it starts...
CalendarFactory::get().add(new TradingHours(8, 22), 10);

// ...a filter asks before every opening
EventResult calendarFilter(Event* event) {
   CompositeCalendar* calendar = CalendarFactory::get();
   if(calendar.isTradingAllowed(TimeCurrent()))
      return EVENT_RESULT_CONTINUE;
   PrintFormat("opening blocked: %s", calendar.getReason(TimeCurrent()));
   return EVENT_RESULT_REJECT;
}
EventBusFactory::get().subscribe(new EventHookListener(FX_EVENT_POSITION_BEFORE_OPEN, "calendar-filter", calendarFilter, 5));

// ...and removes it when it stops
CalendarFactory::get().remove("trading-hours");

// OnDeinit
CalendarFactory::destroy();
```
