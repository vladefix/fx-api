//+------------------------------------------------------------------+
//|                                                  trade-event.mqh |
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

#include <vladefix/fx-api/event-api/event.mqh>
#include <vladefix/fx-api/trade-api/trade.mqh>

//+------------------------------------------------------------------+
//+ Event about one trade (the "position.*" events).                 |
//+  The event does not own the trade.                               |
//+  e.g. TradeEvent* te = dynamic_cast<TradeEvent*>(event);         |
//+       if(te != NULL) Trade* trade = te.getTrade();               |
//+------------------------------------------------------------------+
class TradeEvent : public Event {

protected:
   Trade* trade;

public:
   TradeEvent(string _type, Trade* _trade) : Event(_type) {
      trade = _trade;
   };
   ~TradeEvent() {};

   Trade* getTrade() {
      return trade;
   }
};

//+------------------------------------------------------------------+
//+ The trade of an event, or NULL if it is not a TradeEvent         |
//+------------------------------------------------------------------+
Trade* GetEventTrade(Event* event) {
   TradeEvent* tradeEvent = dynamic_cast<TradeEvent*>(event);
   if(tradeEvent == NULL)
      return NULL;
   return tradeEvent.getTrade();
}
