//+------------------------------------------------------------------+
//|                                               trade-executor.mqh |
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
#include <vladefix/fx-api/trade-api/trade.mqh>

//+------------------------------------------------------------------+
//+ Sends trades to the broker; one implementation per platform      |
//+  (platform/mt4-trade-executor.mqh, platform/mt5-trade-executor). |
//+                                                                  |
//+ It works on market positions only (buy/sell, no pending orders). |
//+ Every method writes what the broker answered back into the trade.|
//+------------------------------------------------------------------+
class TradeExecutor : public Component {

protected:
   int deviation;   // max slippage in points

public:
   TradeExecutor() {
      deviation = 10;
   };
   ~TradeExecutor() {};

   virtual string getName() {
      return "trade-executor";
   }

   void setDeviation(int points) {
      deviation = points;
   }

   int getDeviation() {
      return deviation;
   }

   //+---------------------------------------------------------------+
   //| Opens at market. On success sets ticket, open price and time, |
   //|  then sends stop loss and take profit if set.                 |
   //+---------------------------------------------------------------+
   virtual bool open(Trade* trade) = 0;

   //+---------------------------------------------------------------+
   //| Closes at market. On success sets close price, time, profit   |
   //+---------------------------------------------------------------+
   virtual bool close(Trade* trade) = 0;

   //+---------------------------------------------------------------+
   //| Sends the stop loss and take profit of the trade              |
   //+---------------------------------------------------------------+
   virtual bool modify(Trade* trade) = 0;

   //+---------------------------------------------------------------+
   //| Updates profit; if the broker closed the trade (stop loss,    |
   //|  take profit, manual close) fills the close data and returns  |
   //|  false. Returns true while the trade is open.                 |
   //+---------------------------------------------------------------+
   virtual bool refresh(Trade* trade) = 0;

   //+---------------------------------------------------------------+
   //| Creates a BasicTrade for every open position of the symbol    |
   //|  and magic number (magic 0 = any). Used to resume after a     |
   //|  restart. Returns how many were found; the caller owns them.  |
   //+---------------------------------------------------------------+
   virtual int loadOpenTrades(string symbol, long magic, Trade* &found[]) = 0;

protected:
   double normalizePrice(string symbol, double price) {
      if(price <= 0)
         return 0;
      return NormalizeDouble(price, (int)SymbolInfoInteger(symbol, SYMBOL_DIGITS));
   }

   void addTo(Trade* &found[], Trade* trade) {
      int n = ArraySize(found);
      ArrayResize(found, n + 1);
      found[n] = trade;
   }
};
