# EventBus

The event API lets the parts of a program talk through **events** instead of calling each other.
A component publishes an event; every listener subscribed to that event type handles it, in **priority order**.
Any listener can **stop the chain**: that is how a filter blocks an opening or an exit rule closes a trade.

It works the same on **MetaTrader 4 (MT4)** and **MetaTrader 5 (MT5)**.

---

## ✨ Features

- Events with a type and typed parameters (`Event` is a `Metadata`)
- Listeners ordered by priority (lower first; equal priorities keep subscription order)
- Each event type has an `EventManager`: the chain of its listeners and the task at the end. Three generic results, the same for every event:
  - `CONTINUE` (0): run the next listener
  - `ACCEPT` (1): stop the chain, the task runs
  - `REJECT` (-1): stop the chain, the task does not run

  The task runs only on `ACCEPT`. `publish()` returns the result that ended the chain (`CONTINUE` if none did).
- The task is decoupled from the code that publishes the event: it lives in a subclass of `EventManager` (`exec()`), registered on the bus. A type with no registered manager gets a plain one, with no task.
- Class listeners (`EventListener`) or plain functions (`EventHookListener`)
- Standard event names for program and position lifecycle (`event-types.mqh`)

---

## 📦 Class Overview

```
enum EventResult { EVENT_RESULT_REJECT = -1, EVENT_RESULT_CONTINUE = 0, EVENT_RESULT_ACCEPT = 1 };

class Event : public Metadata {
public:
    Event(string type);
    string getType();
};

class EventListener : public Component {
public:
    EventListener(string type, string name, int priority = 100);
    string getType();
    virtual string getName();
    int  getPriority();
    void setPriority(int priority);
    virtual EventResult handle(Event* event) = 0;
};

typedef EventResult (*EventHookFunction)(Event* event);
class EventHookListener : public EventListener { ... };   // wraps a function

class EventManager : public Component {                  // one per event type
public:
    EventManager(string type);
    string getType();
    virtual void exec(Event* event);                      // the task; none by default
    EventResult dispatch(Event* event);                   // chain, then exec() on ACCEPT
    void add(EventListener* listener);                    // owns the listener
    int size();
};

class EventBus : public Component {
public:
    virtual void subscribe(EventListener* listener) = 0;  // bus owns the listener
    virtual void register(EventManager* manager) = 0;     // replaces the type's manager, keeps its listeners
    virtual EventResult publish(Event* event) = 0;        // caller owns the event
    virtual EventResult publish(string type) = 0;
    virtual int countListeners(string type) = 0;
};

class EventBusFactory {
public:
    static EventBus* get();      // DefaultEventBus, created on first use
    static void destroy();       // deletes the bus and its listeners
};
```

---

## 📅 Standard events

| Constant | Type | When |
|---|---|---|
| `FX_EVENT_ON_INIT` | `on-init` | program start |
| `FX_EVENT_AFTER_INIT` | `after-init` | after every component is set up |
| `FX_EVENT_ON_DEINIT` | `on-deinit` | program stop |
| `FX_EVENT_ON_TICK` | `on-tick` | every tick |
| `FX_EVENT_ON_TIMER` | `on-timer` | every timer call |
| `FX_EVENT_ON_NEW_CANDLE` | `on-new-candle` | a new bar opened |
| `FX_EVENT_ON_CHART_EVENT` | `on-chart-event` | chart interaction |
| `FX_EVENT_POSITION_BEFORE_OPEN` | `position.before-open` | before opening; no task: listeners act before the opening, **REJECT blocks it** (0 and 1 are the same here) |
| `FX_EVENT_POSITION_AFTER_OPEN` | `position.after-open` | after a position opened |
| `FX_EVENT_POSITION_ON_TRADE_TICK` | `position.on-trade-tick` | every tick, per open position |
| `FX_EVENT_POSITION_ON_CHECK_CLOSE` | `position.on-check-close` | exit check; task (trade manager's event manager): **close**, only when an exit condition accepts |
| `FX_EVENT_POSITION_AFTER_CLOSE` | `position.after-close` | after a position closed |

---

## Usage

```
EventResult blockOnWideSpread(Event* event) {
   if(event.getDoubleValue("spread") > 3.0)
      return EVENT_RESULT_REJECT;        // the opening is blocked
   return EVENT_RESULT_CONTINUE;
}

EventBus* bus = EventBusFactory::get();
bus.subscribe(new EventHookListener(FX_EVENT_POSITION_BEFORE_OPEN, "max-spread", blockOnWideSpread, 10));

Event* event = new Event(FX_EVENT_POSITION_BEFORE_OPEN);
event.set("spread", 4.2);
if(bus.publish(event) == EVENT_RESULT_REJECT)
   Print("opening blocked");
delete event;

// A task decoupled from the code that publishes the event
class NotifyManager : public EventManager {
public:
   NotifyManager() : EventManager("spread.alert") {};
   virtual void exec(Event* event) { SendNotification("spread too wide"); }   // runs on ACCEPT
};
bus.register(new NotifyManager());
bus.publish("spread.alert");   // its listeners decide; the manager does the task

// OnDeinit
EventBusFactory::destroy();
```
