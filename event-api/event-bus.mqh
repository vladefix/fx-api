//+------------------------------------------------------------------+
//|                                                    event-bus.mqh |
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

#include <vladefix/fx-api/core-api/component.mqh>
#include <vladefix/fx-api/core-api/ordered-map.mqh>
#include <vladefix/fx-api/event-api/event-manager.mqh>

//+------------------------------------------------------------------+
//+ Delivers each event to the EventManager of its type, which runs  |
//+  the chain of listeners and, on ACCEPT, its task.                |
//+                                                                  |
//+ Contract:                                                        |
//+  - subscribe(): the listener joins the manager of its type (a    |
//+    plain manager, with no task, is created on first use); the    |
//+    bus owns listeners and managers;                              |
//+  - register(): sets the manager of a type; it replaces the       |
//+    current one and takes over its listeners;                     |
//+  - publish(event): returns the result that ended the chain       |
//+    (CONTINUE when nobody stopped it); the caller keeps ownership |
//+    of the event;                                                 |
//+  - publish(type): same, with an empty event created and deleted  |
//+    by the bus.                                                   |
//+------------------------------------------------------------------+
class EventBus : public Component {

public:
   EventBus() {};
   ~EventBus() {};

   virtual string getName() {
      return "event-bus";
   }

   virtual void subscribe(EventListener* listener) = 0;

   virtual void register(EventManager* manager) = 0;

   virtual EventResult publish(Event* event) = 0;

   virtual EventResult publish(string type) = 0;

   //+---------------------------------------------------------------+
   //| Number of listeners subscribed to a type                      |
   //+---------------------------------------------------------------+
   virtual int countListeners(string type) = 0;
};

//+------------------------------------------------------------------+
//+ Default, synchronous implementation of the EventBus.             |
//+------------------------------------------------------------------+
class DefaultEventBus : public EventBus {

private:
   OrderedMap<EventManager>* managers;

public:
   DefaultEventBus() : EventBus() {
      managers = new OrderedMap<EventManager>();
   };

   ~DefaultEventBus() {
      delete managers;
   };

   virtual void subscribe(EventListener* listener) {
      if(listener == NULL || CheckPointer(listener) == POINTER_INVALID)
         return;
      EventManager* manager = managers.get(listener.getType());
      if(manager == NULL)
         manager = managers.put(listener.getType(), new EventManager(listener.getType()));
      manager.add(listener);
   }

   virtual void register(EventManager* manager) {
      if(manager == NULL || CheckPointer(manager) == POINTER_INVALID)
         return;
      EventManager* current = managers.get(manager.getType());
      if(current == manager)
         return;
      if(current != NULL)
         current.moveListenersTo(manager);
      managers.put(manager.getType(), manager);    // the map deletes the old, now empty, manager
   }

   virtual EventResult publish(Event* event) {
      if(event == NULL || CheckPointer(event) == POINTER_INVALID)
         return EVENT_RESULT_CONTINUE;
      EventManager* manager = managers.get(event.getType());
      if(manager == NULL)
         return EVENT_RESULT_CONTINUE;
      return manager.dispatch(event);
   }

   virtual EventResult publish(string type) {
      Event* event = new Event(type);
      EventResult result = publish(event);
      delete event;
      return result;
   }

   virtual int countListeners(string type) {
      EventManager* manager = managers.get(type);
      if(manager == NULL)
         return 0;
      return manager.size();
   }
};
