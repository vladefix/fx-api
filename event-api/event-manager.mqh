//+------------------------------------------------------------------+
//|                                                event-manager.mqh |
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
#property version   "1.00"
#property strict

#include <vladefix/fx-api/core-api/component.mqh>
#include <vladefix/fx-api/core-api/ordered-map.mqh>
#include <vladefix/fx-api/core-api/priority-key.mqh>
#include <vladefix/fx-api/event-api/event-listener.mqh>

//+------------------------------------------------------------------+
//+ The chain of one event type and the task at its end.             |
//+                                                                  |
//+ Listeners run in priority order (at equal priority, in           |
//+  subscription order) and each one answers:                       |
//+   CONTINUE ( 0): run the next listener                           |
//+   ACCEPT   ( 1): stop the chain and run the task, exec(event)    |
//+   REJECT   (-1): stop the chain, the task does not run           |
//+ dispatch() returns the result that ended the chain, CONTINUE if  |
//+  every listener continued (the task does not run).               |
//+                                                                  |
//+ The task is written here, apart from the code that publishes the |
//+  event: subclass EventManager, override exec() and register it   |
//+  on the bus. The base class has no task.                         |
//+                                                                  |
//+ The manager owns its listeners. Keys are                         |
//+  "<priority>-<sequence>", so the map keeps them in order.        |
//+------------------------------------------------------------------+
class EventManager : public Component {

private:
   string type;
   OrderedMap<EventListener>* listeners;
   int sequence;

public:
   EventManager(string _type) {
      type = _type;
      listeners = new OrderedMap<EventListener>();
      sequence = 0;
   };

   ~EventManager() {
      delete listeners;
   };

   virtual string getName() {
      return type;
   }

   string getType() {
      return type;
   }

   //+---------------------------------------------------------------+
   //| The task: runs when a listener answers ACCEPT                 |
   //+---------------------------------------------------------------+
   virtual void exec(Event* event) {
   }

   //+---------------------------------------------------------------+
   //| Runs the chain and, on ACCEPT, the task                       |
   //+---------------------------------------------------------------+
   EventResult dispatch(Event* event) {
      int n = listeners.size();
      for(int i = 0; i < n; i++) {
         EventResult result = get(i).handle(event);
         if(result == EVENT_RESULT_CONTINUE)
            continue;
         if(result == EVENT_RESULT_ACCEPT)
            exec(event);
         return result;
      }
      return EVENT_RESULT_CONTINUE;
   }

   //+---------------------------------------------------------------+
   //| Adds a listener; the manager takes ownership                  |
   //+---------------------------------------------------------------+
   void add(EventListener* listener) {
      listeners.put(PrioritySequenceKey(listener.getPriority(), sequence++), listener);
   }

   int size() {
      return listeners.size();
   }

   EventListener* get(int index) {
      if(index < 0 || index >= listeners.size())
         return NULL;
      return listeners.get(listeners.getByIndex(index));
   }

   //+---------------------------------------------------------------+
   //| Hands every listener, in order, to another manager            |
   //+---------------------------------------------------------------+
   void moveListenersTo(EventManager* target) {
      int n = listeners.size();
      string keys[];
      ArrayResize(keys, n);
      for(int i = 0; i < n; i++)
         keys[i] = listeners.getByIndex(i);
      for(int i = 0; i < n; i++)
         target.add(listeners.remove(keys[i]));
   }
};
