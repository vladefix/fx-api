//+------------------------------------------------------------------+
//|                                                    crossover.mqh |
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

#include <vladefix/fx-api/signal-api/line.mqh>

#define CROSSOVER_UP        1
#define CROSSOVER_DOWN     -1
#define CROSSOVER_NONE      0
#define CROSSOVER_UNKNOWN  -2

// how far back trend() looks for a bar where A and B differ
#define CROSSOVER_TREND_LOOKBACK 50

//+------------------------------------------------------------------+
//+ CrossOver: line A against line B.                                |
//+                                                                  |
//+   signal(shift)  +1 A crossed above B on that bar, -1 below,     |
//+                  0 no cross                                      |
//+   trend(shift)   the direction of the last cross: +1 since A     |
//+                  went above B, -1 since it went below (the       |
//+                  remembered result of the crossover, read from   |
//+                  the bars: the same after a restart, with no     |
//+                  blind first call). On a bar where A equals B it |
//+                  keeps the side of the bar before.               |
//+   lastCross(shift, maxBars, barsAgo)  the last cross at or       |
//+                  before shift within maxBars, and how many bars  |
//+                  ago (-1 = none found)                           |
//+                                                                  |
//+ shift 1 = last closed bar of each line's own timeframe: a true   |
//+  cross is judged on closed candles, never inside one.            |
//+ CROSSOVER_UNKNOWN when a value is missing.                       |
//+ The lines stay owned by the caller.                              |
//+------------------------------------------------------------------+
class CrossOver {

private:
   Line* a;
   Line* b;

   //+---------------------------------------------------------------+
   //| +1 A above B, -1 below, 0 equal, CROSSOVER_UNKNOWN no data    |
   //+---------------------------------------------------------------+
   int side(int shift) {
      double va = a.at(shift), vb = b.at(shift);
      if(va == EMPTY_VALUE || vb == EMPTY_VALUE)
         return CROSSOVER_UNKNOWN;
      return va > vb ? 1 : (va < vb ? -1 : 0);
   }

public:
   CrossOver(Line* _a, Line* _b) {
      a = _a;
      b = _b;
   };

   int trend(int shift = 1) {
      for(int s = shift; s < shift + CROSSOVER_TREND_LOOKBACK; s++) {
         int now = side(s);
         if(now != 0)
            return now;
      }
      return CROSSOVER_NONE;
   }

   int signal(int shift = 1) {
      int now = side(shift);
      if(now == CROSSOVER_UNKNOWN)
         return CROSSOVER_UNKNOWN;
      if(now == 0)
         return CROSSOVER_NONE;
      int before = trend(shift + 1);
      if(before == CROSSOVER_UNKNOWN)
         return CROSSOVER_UNKNOWN;
      return before != 0 && before != now ? now : CROSSOVER_NONE;
   }

   int lastCross(int shift, int maxBars, int &barsAgo) {
      barsAgo = -1;
      for(int s = shift; s < shift + maxBars; s++) {
         int cross = signal(s);
         if(cross == CROSSOVER_UNKNOWN)
            return CROSSOVER_UNKNOWN;
         if(cross != CROSSOVER_NONE) {
            barsAgo = s - shift;
            return cross;
         }
      }
      return CROSSOVER_NONE;
   }
};
