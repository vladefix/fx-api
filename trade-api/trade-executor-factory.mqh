//+------------------------------------------------------------------+
//|                                       trade-executor-factory.mqh |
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

#ifdef __MQL5__
   #include <vladefix/fx-api/trade-api/platform/mt5-trade-executor.mqh>
#else
   #ifdef __MQL4__
      #include <vladefix/fx-api/trade-api/platform/mt4-trade-executor.mqh>
   #endif
#endif

//+------------------------------------------------------------------+
//+ Holds the TradeExecutor of the platform the program runs on.     |
//+------------------------------------------------------------------+
class TradeExecutorFactory {

private:
   static TradeExecutor* instance;

public:
   //+---------------------------------------------------------------+
   //| Returns the executor, creating it on first use                |
   //+---------------------------------------------------------------+
   static TradeExecutor* get() {
      if(instance == NULL || CheckPointer(instance) == POINTER_INVALID)
         instance = new PlatformTradeExecutor();
      return instance;
   }

   //+---------------------------------------------------------------+
   //| Deletes the executor (call it from OnDeinit)                  |
   //+---------------------------------------------------------------+
   static void destroy() {
      if(instance != NULL && CheckPointer(instance) == POINTER_DYNAMIC)
         delete instance;
      instance = NULL;
   }
};
//+------------------------------------------------------------------+
TradeExecutor* TradeExecutorFactory::instance = NULL;
