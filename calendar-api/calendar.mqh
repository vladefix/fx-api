//+------------------------------------------------------------------+
//|                                                     calendar.mqh |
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

//+------------------------------------------------------------------+
//+ Tells whether trading is allowed at a given time: trading hours, |
//+  economic news, holidays, ...                                    |
//+                                                                  |
//+ The time is passed in, so the same calendar works live and in    |
//+  the Strategy Tester; pass TimeCurrent() for server time.        |
//+ A calendar may cache its state (e.g. refresh news on a timer),   |
//+  but isTradingAllowed() must stay cheap: it runs on every check. |
//+------------------------------------------------------------------+
class Calendar : public Component {

protected:
   string name;

public:
   Calendar(string _name) {
      name = _name;
   };
   ~Calendar() {};

   virtual string getName() {
      return name;
   }

   //+---------------------------------------------------------------+
   //| True if trading is allowed at that time                       |
   //+---------------------------------------------------------------+
   virtual bool isTradingAllowed(datetime time) = 0;

   //+---------------------------------------------------------------+
   //| Why trading is not allowed at that time, for logs and panels  |
   //|  (e.g. "outside 08:00-17:00", "NFP in 10 min")                |
   //+---------------------------------------------------------------+
   virtual string getReason(datetime time) {
      return "";
   }
};
