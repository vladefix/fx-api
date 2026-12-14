//+------------------------------------------------------------------+
//|                                                trade-manager.mqh |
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

#include <vladefix/fx-api/event-api/event-bus.mqh>
#include <vladefix/fx-api/trade-api/trade-event.mqh>
#include <vladefix/fx-api/trade-api/trade-store.mqh>
#include <vladefix/fx-api/trade-api/trade-executor.mqh>
#include <vladefix/fx-api/trade-api/trade-decorator-factory.mqh>

class TradeManager;

//+------------------------------------------------------------------+
//+ Event manager of "position.on-check-close": its task closes the  |
//+  trade of the event when an exit condition answers ACCEPT.       |
//+------------------------------------------------------------------+
class TradeCloseEventManager : public EventManager {

private:
   TradeManager* manager;

public:
   TradeCloseEventManager(TradeManager* _manager) : EventManager(FX_EVENT_POSITION_ON_CHECK_CLOSE) {
      manager = _manager;
   };

   virtual void exec(Event* event);
};

//+------------------------------------------------------------------+
//+ Runs the life of the trades of a program.                        |
//+                                                                  |
//+  newTrade()  a BasicTrade with the manager's magic number        |
//+  open()      decorators -> "position.before-open" (REJECT       |
//+              blocks it)                                          |
//+              -> broker -> store -> "position.after-open"         |
//+  modify()    sets stops through the decorators, then the broker  |
//+  close()     broker -> "position.after-close" -> removed         |
//+  onTick()    per trade: refresh from broker (closed by broker -> |
//+              "position.after-close"), "position.on-trade-tick",  |
//+              "position.on-check-close" (its event manager closes |
//+              the trade on ACCEPT)                                |
//+  restore()   loads open positions after a restart (decorated,    |
//+              no before/after-open)                               |
//+                                                                  |
//+ Owns its store and decorator chain; bus and executor are shared. |
//+------------------------------------------------------------------+
class TradeManager : public Component {

private:
   EventBus* bus;
   TradeExecutor* executor;
   TradeStore* store;
   TradeDecoratorChain* decorators;
   long magicNumber;

   EventResult publish(string type, Trade* trade) {
      TradeEvent* event = new TradeEvent(type, trade);
      EventResult result = bus.publish(event);
      delete event;
      return result;
   }

   void closed(Trade* trade) {
      publish(FX_EVENT_POSITION_AFTER_CLOSE, trade);
      store.remove(trade);
   }

public:
   TradeManager(EventBus* _bus, TradeExecutor* _executor) {
      bus = _bus;
      executor = _executor;
      store = new TradeStore();
      decorators = new TradeDecoratorChain();
      magicNumber = 0;
      bus.register(new TradeCloseEventManager(GetPointer(this)));
   };

   ~TradeManager() {
      // the close task must not outlive the manager: back to a plain manager, listeners kept
      if(CheckPointer(bus) != POINTER_INVALID)
         bus.register(new EventManager(FX_EVENT_POSITION_ON_CHECK_CLOSE));
      delete store;
      delete decorators;
   };

   virtual string getName() {
      return "trade-manager";
   }

   void setMagicNumber(long magic) {
      magicNumber = magic;
   }

   long getMagicNumber() {
      return magicNumber;
   }

   TradeStore* getStore() {
      return store;
   }

   //+---------------------------------------------------------------+
   //| Adds a decorator factory; the manager owns it                 |
   //+---------------------------------------------------------------+
   bool registerDecorator(TradeDecoratorFactory* factory) {
      return decorators.add(factory);
   }

   //+---------------------------------------------------------------+
   //| New, not yet opened trade; the caller owns it until open()    |
   //+---------------------------------------------------------------+
   Trade* newTrade(string symbol, TradeDirection direction, double volume) {
      Trade* trade = new BasicTrade(symbol, direction, volume);
      trade.setMagicNumber(magicNumber);
      return trade;
   }

   //+---------------------------------------------------------------+
   //| Opens the trade. Always takes ownership of it.                |
   //| Returns the stored (decorated) trade, or NULL if blocked or   |
   //|  refused: then the trade is deleted. Use the returned pointer.|
   //+---------------------------------------------------------------+
   Trade* open(Trade* trade) {
      if(trade == NULL || CheckPointer(trade) == POINTER_INVALID)
         return NULL;
      trade = decorators.apply(trade);
      // before-open has no task: listeners act before the opening or block it (-1)
      if(publish(FX_EVENT_POSITION_BEFORE_OPEN, trade) == EVENT_RESULT_REJECT) {
         PrintFormat("%s: opening of %s blocked", __FUNCTION__, trade.getName());
         delete trade;
         return NULL;
      }
      if(! executor.open(trade)) {
         delete trade;
         return NULL;
      }
      store.add(trade);
      publish(FX_EVENT_POSITION_AFTER_OPEN, trade);
      return trade;
   }

   //+---------------------------------------------------------------+
   //| Sets stop loss and take profit (0 = none) and sends them.     |
   //| Decorators may change or ignore them: the broker gets what    |
   //|  the trade holds afterwards.                                  |
   //+---------------------------------------------------------------+
   bool modify(Trade* trade, double stopLoss, double takeProfit) {
      double prevStopLoss = trade.getStopLoss();
      double prevTakeProfit = trade.getTakeProfit();
      trade.setStopLoss(stopLoss);
      trade.setTakeProfit(takeProfit);
      if(trade.getStopLoss() == prevStopLoss && trade.getTakeProfit() == prevTakeProfit)
         return true;
      if(! trade.isOpen())
         return true;
      return executor.modify(trade);
   }

   //+---------------------------------------------------------------+
   //| Closes the trade; on success the trade is deleted             |
   //+---------------------------------------------------------------+
   bool close(Trade* trade, string reason = "") {
      if(! executor.close(trade))
         return false;
      if(reason != "")
         PrintFormat("%s closed: %s", trade.getName(), reason);
      closed(trade);
      return true;
   }

   //+---------------------------------------------------------------+
   //| Closes every trade, or only those of one direction            |
   //+---------------------------------------------------------------+
   int closeAll(string reason = "", int direction = -1) {
      int done = 0;
      for(int i = store.size() - 1; i >= 0; i--) {
         Trade* trade = store.at(i);
         if(direction >= 0 && trade.getDirection() != direction)
            continue;
         if(close(trade, reason))
            done++;
      }
      return done;
   }

   //+---------------------------------------------------------------+
   //| Call it from OnTick, after publishing "on-tick"               |
   //+---------------------------------------------------------------+
   void onTick() {
      for(int i = store.size() - 1; i >= 0; i--) {
         Trade* trade = store.at(i);
         if(! executor.refresh(trade)) {
            closed(trade);
            continue;
         }
         publish(FX_EVENT_POSITION_ON_TRADE_TICK, trade);
         // the event manager closes the trade if an exit condition accepts
         publish(FX_EVENT_POSITION_ON_CHECK_CLOSE, trade);
      }
   }

   //+---------------------------------------------------------------+
   //| Takes over the open positions of the symbol with the manager's|
   //|  magic number; returns how many                               |
   //+---------------------------------------------------------------+
   int restore(string symbol) {
      Trade* found[];
      int n = executor.loadOpenTrades(symbol, magicNumber, found);
      for(int i = 0; i < n; i++) {
         if(store.indexOf(found[i].getTicket()) >= 0) {
            delete found[i];
            continue;
         }
         store.add(decorators.apply(found[i]));
      }
      return n;
   }
};

//+------------------------------------------------------------------+
void TradeCloseEventManager::exec(Event* event) {
   Trade* trade = GetEventTrade(event);
   if(trade != NULL)
      manager.close(trade, "exit condition");
}
