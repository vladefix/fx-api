//+------------------------------------------------------------------+
//|                                              trade-decorator.mqh |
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
//+ Changes the behaviour of a trade by wrapping it.                 |
//+                                                                  |
//+ Every call goes to the wrapped trade unless the decorator         |
//+  overrides it: a hedging module can ignore setStopLoss(), a      |
//+  virtual stop module can keep the stop away from the broker,     |
//+  a recovery module can add its own state.                        |
//+                                                                  |
//+ A decorator has no data of its own besides what it adds: it      |
//+  never copies the fields of the trade it wraps.                  |
//+ It owns the wrapped trade and deletes it.                        |
//+------------------------------------------------------------------+
class TradeDecorator : public Trade {

protected:
   Trade* inner;

public:
   TradeDecorator(Trade* _inner) : Trade() {
      inner = _inner;
   };

   ~TradeDecorator() {
      if(CheckPointer(inner) == POINTER_DYNAMIC)
         delete inner;
   };

   //+---------------------------------------------------------------+
   //| The wrapped trade                                             |
   //+---------------------------------------------------------------+
   Trade* getInner() {
      return inner;
   }

   virtual string getName() { return inner.getName(); }

   virtual long           getTicket()                { return inner.getTicket(); }
   virtual void           setTicket(long ticket)     { inner.setTicket(ticket); }
   virtual string         getSymbol()                { return inner.getSymbol(); }
   virtual TradeDirection getDirection()             { return inner.getDirection(); }
   virtual long           getMagicNumber()           { return inner.getMagicNumber(); }
   virtual void           setMagicNumber(long magic) { inner.setMagicNumber(magic); }
   virtual string         getComment()               { return inner.getComment(); }
   virtual void           setComment(string comment) { inner.setComment(comment); }

   virtual double getVolume()                  { return inner.getVolume(); }
   virtual void   setVolume(double volume)     { inner.setVolume(volume); }
   virtual double getStopLoss()                { return inner.getStopLoss(); }
   virtual void   setStopLoss(double price)    { inner.setStopLoss(price); }
   virtual double getTakeProfit()              { return inner.getTakeProfit(); }
   virtual void   setTakeProfit(double price)  { inner.setTakeProfit(price); }

   virtual double   getOpenPrice()              { return inner.getOpenPrice(); }
   virtual void     setOpenPrice(double price)  { inner.setOpenPrice(price); }
   virtual datetime getOpenTime()               { return inner.getOpenTime(); }
   virtual void     setOpenTime(datetime time)  { inner.setOpenTime(time); }

   virtual double   getProfit()                 { return inner.getProfit(); }
   virtual void     setProfit(double profit)    { inner.setProfit(profit); }
   virtual double   getClosePrice()             { return inner.getClosePrice(); }
   virtual void     setClosePrice(double price) { inner.setClosePrice(price); }
   virtual datetime getCloseTime()              { return inner.getCloseTime(); }
   virtual void     setCloseTime(datetime time) { inner.setCloseTime(time); }

   virtual Metadata* getProperties()            { return inner.getProperties(); }
};

//+------------------------------------------------------------------+
//+ Finds the decorator of type W around a trade, or NULL.           |
//+  e.g. HedgeTrade* hedge = TradeLayer<HedgeTrade>::find(trade);   |
//+------------------------------------------------------------------+
template <typename W>
class TradeLayer {

public:
   static W* find(Trade* trade) {
      Trade* current = trade;
      while(current != NULL && CheckPointer(current) != POINTER_INVALID) {
         W* layer = dynamic_cast<W*>(current);
         if(layer != NULL)
            return layer;
         TradeDecorator* decorator = dynamic_cast<TradeDecorator*>(current);
         if(decorator == NULL)
            return NULL;
         current = decorator.getInner();
      }
      return NULL;
   }
};
