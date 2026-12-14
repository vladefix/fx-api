//+------------------------------------------------------------------+
//|                                                 priority-key.mqh |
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
//+ Keys that keep elements in priority order inside an OrderedMap.  |
//+                                                                  |
//+ OrderedMap sorts its keys as strings: a fixed-width, zero-padded |
//+  priority makes string order equal to numeric order. The suffix  |
//+  makes the key unique, so put() never replaces an element that   |
//+  only shares the priority:                                       |
//+    PriorityKey(20, "hedge")   -> "50020-hedge"                   |
//+    PriorityKey(-5, "000003")  -> "49995-000003"                  |
//+                                                                  |
//+ Priorities range from -50000 to 49999 (clamped outside).         |
//+ The suffix is lower-cased, so keys compare the same way whether  |
//+  the map compares with or without case.                          |
//+------------------------------------------------------------------+
#define FX_PRIORITY_KEY_OFFSET 50000

string PriorityKey(int priority, string suffix) {
   int shifted = priority + FX_PRIORITY_KEY_OFFSET;
   if(shifted < 0)
      shifted = 0;
   if(shifted > 99999)
      shifted = 99999;
   string lower = suffix;
   StringToLower(lower);
   return StringFormat("%05d-%s", shifted, lower);
}

//+------------------------------------------------------------------+
//+ Key for elements that, at equal priority, keep insertion order:  |
//+  the suffix is a sequence number.                                |
//+------------------------------------------------------------------+
string PrioritySequenceKey(int priority, int sequence) {
   return PriorityKey(priority, StringFormat("%06d", sequence));
}
