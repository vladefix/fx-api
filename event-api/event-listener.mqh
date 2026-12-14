//+------------------------------------------------------------------+
//|                                               event-listener.mqh |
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
#include <vladefix/fx-api/event-api/event.mqh>

#define FX_EVENT_DEFAULT_PRIORITY 100

//+------------------------------------------------------------------+
//+ Reacts to events of one type.                                    |
//+                                                                  |
//+ Listeners of the same type run in ascending priority order       |
//+  (lower first); listeners with the same priority run in the      |
//+  order they were subscribed.                                     |
//+------------------------------------------------------------------+
class EventListener : public Component {

protected:
   string type;
   string name;
   int priority;

public:
   EventListener(string _type, string _name, int _priority = FX_EVENT_DEFAULT_PRIORITY) {
      type = _type;
      name = _name;
      priority = _priority;
   };
   ~EventListener() {};

   //+---------------------------------------------------------------+
   //| Type of the events this listener reacts to                    |
   //+---------------------------------------------------------------+
   string getType() {
      return type;
   }

   //+---------------------------------------------------------------+
   //| Human readable name, used in logs                             |
   //+---------------------------------------------------------------+
   virtual string getName() {
      return name;
   }

   int getPriority() {
      return priority;
   }

   void setPriority(int _priority) {
      priority = _priority;
   }

   //+---------------------------------------------------------------+
   //| Handles the event; returns CONTINUE or STOP                   |
   //+---------------------------------------------------------------+
   virtual EventResult handle(Event* event) = 0;
};

//+------------------------------------------------------------------+
//+ Signature of a plain function used as listener                   |
//+------------------------------------------------------------------+
typedef EventResult (*EventHookFunction)(Event* event);

//+------------------------------------------------------------------+
//+ Listener that delegates to a plain function: handy for EAs       |
//+  written in procedural style.                                    |
//+------------------------------------------------------------------+
class EventHookListener : public EventListener {

private:
   EventHookFunction hook;

public:
   EventHookListener(string _type, string _name, EventHookFunction _hook, int _priority = FX_EVENT_DEFAULT_PRIORITY)
      : EventListener(_type, _name, _priority) {
      hook = _hook;
   };

   virtual EventResult handle(Event* event) {
      return hook(event);
   }
};
