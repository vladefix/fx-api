//+------------------------------------------------------------------+
//|                                           mt5-trade-executor.mqh |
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

#include <Trade/Trade.mqh>
#include <vladefix/fx-api/trade-api/trade-executor.mqh>

//+------------------------------------------------------------------+
//+ MT5 implementation: positions, through the standard CTrade.      |
//+  The ticket of a trade is the position ticket.                   |
//+------------------------------------------------------------------+
class PlatformTradeExecutor : public TradeExecutor {

private:
   CTrade broker;

   // fills close data from the deals of a closed position
   bool readClosed(Trade* trade) {
      long position = trade.getTicket();
      if(! HistorySelectByPosition(position))
         return false;
      double profit = 0;
      bool closed = false;
      int deals = HistoryDealsTotal();
      for(int i = 0; i < deals; i++) {
         ulong deal = HistoryDealGetTicket(i);
         profit += HistoryDealGetDouble(deal, DEAL_PROFIT)
                 + HistoryDealGetDouble(deal, DEAL_SWAP)
                 + HistoryDealGetDouble(deal, DEAL_COMMISSION);
         ENUM_DEAL_ENTRY entry = (ENUM_DEAL_ENTRY)HistoryDealGetInteger(deal, DEAL_ENTRY);
         if(entry == DEAL_ENTRY_OUT || entry == DEAL_ENTRY_OUT_BY) {
            trade.setClosePrice(HistoryDealGetDouble(deal, DEAL_PRICE));
            trade.setCloseTime((datetime)HistoryDealGetInteger(deal, DEAL_TIME));
            closed = true;
         }
      }
      trade.setProfit(profit);
      return closed;
   }

   void readOpen(Trade* trade) {
      trade.setOpenPrice(PositionGetDouble(POSITION_PRICE_OPEN));
      trade.setOpenTime((datetime)PositionGetInteger(POSITION_TIME));
      trade.setVolume(PositionGetDouble(POSITION_VOLUME));
      trade.setProfit(PositionGetDouble(POSITION_PROFIT) + PositionGetDouble(POSITION_SWAP));
   }

public:
   PlatformTradeExecutor() : TradeExecutor() {};
   ~PlatformTradeExecutor() {};

   virtual bool open(Trade* trade) {
      string symbol = trade.getSymbol();
      broker.SetExpertMagicNumber((ulong)trade.getMagicNumber());
      broker.SetDeviationInPoints((ulong)deviation);
      bool sent = trade.isBuy()
                  ? broker.Buy(trade.getVolume(), symbol, 0.0, 0.0, 0.0, trade.getComment())
                  : broker.Sell(trade.getVolume(), symbol, 0.0, 0.0, 0.0, trade.getComment());
      if(! sent || (broker.ResultRetcode() != TRADE_RETCODE_DONE && broker.ResultRetcode() != TRADE_RETCODE_PLACED)) {
         PrintFormat("%s: cannot open %s: retcode %u %s", __FUNCTION__, trade.getName(), broker.ResultRetcode(), broker.ResultRetcodeDescription());
         return false;
      }
      // the position ticket is the position id of the opening deal
      long position = 0;
      ulong deal = broker.ResultDeal();
      if(deal > 0 && HistoryDealSelect(deal))
         position = HistoryDealGetInteger(deal, DEAL_POSITION_ID);
      if(position == 0)
         position = (long)broker.ResultOrder();
      trade.setTicket(position);
      if(PositionSelectByTicket((ulong)position))
         readOpen(trade);
      else {
         trade.setOpenPrice(broker.ResultPrice());
         trade.setOpenTime(TimeCurrent());
      }
      if(trade.getStopLoss() > 0 || trade.getTakeProfit() > 0)
         modify(trade);
      return true;
   }

   virtual bool close(Trade* trade) {
      ulong position = (ulong)trade.getTicket();
      if(! PositionSelectByTicket(position)) {
         PrintFormat("%s: %s is not open", __FUNCTION__, trade.getName());
         return false;
      }
      broker.SetDeviationInPoints((ulong)deviation);
      if(! broker.PositionClose(position) || broker.ResultRetcode() != TRADE_RETCODE_DONE) {
         PrintFormat("%s: cannot close %s: retcode %u %s", __FUNCTION__, trade.getName(), broker.ResultRetcode(), broker.ResultRetcodeDescription());
         return false;
      }
      if(! readClosed(trade)) {
         trade.setClosePrice(broker.ResultPrice());
         trade.setCloseTime(TimeCurrent());
      }
      return true;
   }

   virtual bool modify(Trade* trade) {
      ulong position = (ulong)trade.getTicket();
      if(! PositionSelectByTicket(position))
         return false;
      string symbol = PositionGetString(POSITION_SYMBOL);
      double stopLoss = normalizePrice(symbol, trade.getStopLoss());
      double takeProfit = normalizePrice(symbol, trade.getTakeProfit());
      if(stopLoss == PositionGetDouble(POSITION_SL) && takeProfit == PositionGetDouble(POSITION_TP))
         return true;
      if(! broker.PositionModify(position, stopLoss, takeProfit) || broker.ResultRetcode() != TRADE_RETCODE_DONE) {
         PrintFormat("%s: cannot modify %s: retcode %u %s", __FUNCTION__, trade.getName(), broker.ResultRetcode(), broker.ResultRetcodeDescription());
         return false;
      }
      return true;
   }

   virtual bool refresh(Trade* trade) {
      if(PositionSelectByTicket((ulong)trade.getTicket())) {
         trade.setProfit(PositionGetDouble(POSITION_PROFIT) + PositionGetDouble(POSITION_SWAP));
         trade.setVolume(PositionGetDouble(POSITION_VOLUME));
         return true;
      }
      if(! readClosed(trade))
         trade.setCloseTime(TimeCurrent());
      return false;
   }

   virtual int loadOpenTrades(string symbol, long magic, Trade* &found[]) {
      int loaded = 0;
      for(int i = 0; i < PositionsTotal(); i++) {
         ulong position = PositionGetTicket(i);
         if(position == 0 || ! PositionSelectByTicket(position))
            continue;
         if(PositionGetString(POSITION_SYMBOL) != symbol)
            continue;
         if(magic != 0 && PositionGetInteger(POSITION_MAGIC) != magic)
            continue;
         TradeDirection direction = PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY ? TRADE_DIRECTION_BUY : TRADE_DIRECTION_SELL;
         Trade* trade = new BasicTrade(symbol, direction, PositionGetDouble(POSITION_VOLUME));
         trade.setTicket((long)position);
         trade.setMagicNumber(PositionGetInteger(POSITION_MAGIC));
         trade.setComment(PositionGetString(POSITION_COMMENT));
         trade.setStopLoss(PositionGetDouble(POSITION_SL));
         trade.setTakeProfit(PositionGetDouble(POSITION_TP));
         readOpen(trade);
         addTo(found, trade);
         loaded++;
      }
      return loaded;
   }
};
