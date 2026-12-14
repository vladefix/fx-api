//+------------------------------------------------------------------+
//|                                                         line.mqh |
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

//+------------------------------------------------------------------+
//+ A line: a value on every bar, as an indicator buffer, a price or |
//+  a fixed level. at(shift) reads the bar at shift of the line's   |
//+  own timeframe (0 = current, 1 = last closed); EMPTY_VALUE when  |
//+  there is no data.                                               |
//+                                                                  |
//+ Indicators implement it in the program; the framework compares   |
//+  lines (CrossOver) without knowing what they are.                |
//+------------------------------------------------------------------+
class Line {

public:
   Line() {};
   virtual ~Line() {};

   virtual double at(int shift) = 0;
};

//+------------------------------------------------------------------+
//+ The same level on every bar (RSI 30, 0 for a direction, ...)     |
//+------------------------------------------------------------------+
class FixedLine : public Line {

private:
   double level;

public:
   FixedLine(double _level = 0) {
      level = _level;
   };

   void setLevel(double _level) {
      level = _level;
   }

   double getLevel() {
      return level;
   }

   virtual double at(int shift) {
      return level;
   }
};
