//+------------------------------------------------------------------+
//|                                           mt4-trade-executor.mqh |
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

#include <vladefix/fx-api/trade-api/trade-executor.mqh>

//+------------------------------------------------------------------+
//+ MT4 implementation: orders of type OP_BUY / OP_SELL.             |
//+------------------------------------------------------------------+
class PlatformTradeExecutor : public TradeExecutor {

private:
   // copies close data of the order currently selected
   void readClosed(Trade* trade) {
      trade.setClosePrice(OrderClosePrice());
      trade.setCloseTime(OrderCloseTime());
      trade.setProfit(OrderProfit() + OrderSwap() + OrderCommission());
   }

public:
   PlatformTradeExecutor() : TradeExecutor() {};
   ~PlatformTradeExecutor() {};

   virtual bool open(Trade* trade) {
      string symbol = trade.getSymbol();
      int cmd = trade.isBuy() ? OP_BUY : OP_SELL;
      double price = trade.isBuy() ? SymbolInfoDouble(symbol, SYMBOL_ASK) : SymbolInfoDouble(symbol, SYMBOL_BID);
      ResetLastError();
      int ticket = OrderSend(symbol, cmd, trade.getVolume(), normalizePrice(symbol, price), deviation,
                             0, 0, trade.getComment(), (int)trade.getMagicNumber(), 0, clrNONE);
      if(ticket <= 0) {
         PrintFormat("%s: cannot open %s: error %d", __FUNCTION__, trade.getName(), GetLastError());
         return false;
      }
      trade.setTicket(ticket);
      if(OrderSelect(ticket, SELECT_BY_TICKET)) {
         trade.setOpenPrice(OrderOpenPrice());
         trade.setOpenTime(OrderOpenTime());
         trade.setVolume(OrderLots());
      } else {
         trade.setOpenPrice(price);
         trade.setOpenTime(TimeCurrent());
      }
      // stops are sent after opening: some brokers refuse them in OrderSend
      if(trade.getStopLoss() > 0 || trade.getTakeProfit() > 0)
         modify(trade);
      return true;
   }

   virtual bool close(Trade* trade) {
      int ticket = (int)trade.getTicket();
      if(! OrderSelect(ticket, SELECT_BY_TICKET, MODE_TRADES) || OrderCloseTime() > 0) {
         PrintFormat("%s: %s is not open", __FUNCTION__, trade.getName());
         return false;
      }
      double price = OrderType() == OP_BUY ? SymbolInfoDouble(OrderSymbol(), SYMBOL_BID) : SymbolInfoDouble(OrderSymbol(), SYMBOL_ASK);
      ResetLastError();
      if(! OrderClose(ticket, OrderLots(), normalizePrice(OrderSymbol(), price), deviation, clrNONE)) {
         PrintFormat("%s: cannot close %s: error %d", __FUNCTION__, trade.getName(), GetLastError());
         return false;
      }
      if(OrderSelect(ticket, SELECT_BY_TICKET, MODE_HISTORY))
         readClosed(trade);
      else {
         trade.setClosePrice(price);
         trade.setCloseTime(TimeCurrent());
      }
      return true;
   }

   virtual bool modify(Trade* trade) {
      int ticket = (int)trade.getTicket();
      if(! OrderSelect(ticket, SELECT_BY_TICKET, MODE_TRADES))
         return false;
      double stopLoss = normalizePrice(OrderSymbol(), trade.getStopLoss());
      double takeProfit = normalizePrice(OrderSymbol(), trade.getTakeProfit());
      if(stopLoss == OrderStopLoss() && takeProfit == OrderTakeProfit())
         return true;
      ResetLastError();
      if(! OrderModify(ticket, OrderOpenPrice(), stopLoss, takeProfit, 0, clrNONE)) {
         PrintFormat("%s: cannot modify %s: error %d", __FUNCTION__, trade.getName(), GetLastError());
         return false;
      }
      return true;
   }

   virtual bool refresh(Trade* trade) {
      if(! OrderSelect((int)trade.getTicket(), SELECT_BY_TICKET))
         return false;
      if(OrderCloseTime() > 0) {
         readClosed(trade);
         return false;
      }
      trade.setProfit(OrderProfit() + OrderSwap() + OrderCommission());
      return true;
   }

   virtual int loadOpenTrades(string symbol, long magic, Trade* &found[]) {
      int loaded = 0;
      for(int i = 0; i < OrdersTotal(); i++) {
         if(! OrderSelect(i, SELECT_BY_POS, MODE_TRADES))
            continue;
         if(OrderType() > OP_SELL || OrderSymbol() != symbol)
            continue;
         if(magic != 0 && OrderMagicNumber() != magic)
            continue;
         Trade* trade = new BasicTrade(symbol, OrderType() == OP_BUY ? TRADE_DIRECTION_BUY : TRADE_DIRECTION_SELL, OrderLots());
         trade.setTicket(OrderTicket());
         trade.setMagicNumber(OrderMagicNumber());
         trade.setComment(OrderComment());
         trade.setOpenPrice(OrderOpenPrice());
         trade.setOpenTime(OrderOpenTime());
         trade.setStopLoss(OrderStopLoss());
         trade.setTakeProfit(OrderTakeProfit());
         trade.setProfit(OrderProfit() + OrderSwap() + OrderCommission());
         addTo(found, trade);
         loaded++;
      }
      return loaded;
   }
};
