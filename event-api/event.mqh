//+------------------------------------------------------------------+
//|                                                        event.mqh |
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

#include <vladefix/fx-api/core-api/metadata.mqh>
#include <vladefix/fx-api/event-api/event-types.mqh>

//+------------------------------------------------------------------+
//+ An event runs its listeners as a chain; at the end of the chain   |
//+  there is a task, written in the EventManager of the event type. |
//+ Every listener answers with one of three generic results:        |
//+  CONTINUE ( 0): run the next listener                            |
//+  ACCEPT   ( 1): stop the chain, the task runs                    |
//+  REJECT   (-1): stop the chain, the task does not run            |
//+ The task runs only on ACCEPT. The bus returns the result that    |
//+  ended the chain, CONTINUE when no listener stopped it.          |
//+ The meaning stays the same for every event type; only the task  |
//+  changes.                                                        |
//+------------------------------------------------------------------+
enum EventResult {
   EVENT_RESULT_REJECT   = -1,
   EVENT_RESULT_CONTINUE = 0,
   EVENT_RESULT_ACCEPT   = 1
};

//+------------------------------------------------------------------+
//+ Something that happened in the program.                          |
//+                                                                  |
//+ It has a type (see event-types.mqh) and carries typed            |
//+  parameters as metadata, e.g. event.getIntValue("reason").       |
//+ Listeners may also write into it to pass data down the chain.    |
//+------------------------------------------------------------------+
class Event : public Metadata {

protected:
   string type;

public:
   Event(string _type) : Metadata() {
      type = _type;
   };
   ~Event() {};

   //+---------------------------------------------------------------+
   //| Type of the event                                             |
   //+---------------------------------------------------------------+
   string getType() {
      return type;
   }
};
