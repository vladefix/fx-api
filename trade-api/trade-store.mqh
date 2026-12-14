//+------------------------------------------------------------------+
//|                                                  trade-store.mqh |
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

#include <vladefix/fx-api/trade-api/trade.mqh>

//+------------------------------------------------------------------+
//+ The open trades handled by a program, in opening order.          |
//+  Owns the trades: remove() deletes them.                         |
//+------------------------------------------------------------------+
class TradeStore {

private:
   Trade* trades[];

public:
   TradeStore() {};

   ~TradeStore() {
      clear();
   };

   void add(Trade* trade) {
      int n = ArraySize(trades);
      ArrayResize(trades, n + 1);
      trades[n] = trade;
   }

   int size() {
      return ArraySize(trades);
   }

   //+---------------------------------------------------------------+
   //| Trade at a position, 0 = first opened                         |
   //+---------------------------------------------------------------+
   Trade* at(int index) {
      if(index < 0 || index >= ArraySize(trades))
         return NULL;
      return trades[index];
   }

   int indexOf(long ticket) {
      int n = ArraySize(trades);
      for(int i = 0; i < n; i++) {
         if(trades[i].getTicket() == ticket)
            return i;
      }
      return -1;
   }

   Trade* get(long ticket) {
      return at(indexOf(ticket));
   }

   //+---------------------------------------------------------------+
   //| Removes and deletes the trade; returns false if not stored    |
   //+---------------------------------------------------------------+
   bool remove(Trade* trade) {
      int n = ArraySize(trades);
      for(int i = 0; i < n; i++) {
         if(trades[i] == trade) {
            for(int j = i; j < n - 1; j++)
               trades[j] = trades[j + 1];
            ArrayResize(trades, n - 1);
            if(CheckPointer(trade) == POINTER_DYNAMIC)
               delete trade;
            return true;
         }
      }
      return false;
   }

   //+---------------------------------------------------------------+
   //| Number of trades in one direction                             |
   //+---------------------------------------------------------------+
   int count(TradeDirection direction) {
      int found = 0;
      int n = ArraySize(trades);
      for(int i = 0; i < n; i++) {
         if(trades[i].getDirection() == direction)
            found++;
      }
      return found;
   }

   //+---------------------------------------------------------------+
   //| Sum of volume, optionally of one direction only               |
   //+---------------------------------------------------------------+
   double totalVolume(int direction = -1) {
      double total = 0;
      int n = ArraySize(trades);
      for(int i = 0; i < n; i++) {
         if(direction < 0 || trades[i].getDirection() == direction)
            total += trades[i].getVolume();
      }
      return total;
   }

   //+---------------------------------------------------------------+
   //| Sum of profit, optionally of one direction only               |
   //+---------------------------------------------------------------+
   double totalProfit(int direction = -1) {
      double total = 0;
      int n = ArraySize(trades);
      for(int i = 0; i < n; i++) {
         if(direction < 0 || trades[i].getDirection() == direction)
            total += trades[i].getProfit();
      }
      return total;
   }

   //+---------------------------------------------------------------+
   //| Deletes every trade                                           |
   //+---------------------------------------------------------------+
   void clear() {
      int n = ArraySize(trades);
      for(int i = 0; i < n; i++) {
         if(CheckPointer(trades[i]) == POINTER_DYNAMIC)
            delete trades[i];
      }
      ArrayFree(trades);
   }
};
