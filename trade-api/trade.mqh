//+------------------------------------------------------------------+
//|                                                        trade.mqh |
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
#include <vladefix/fx-api/core-api/metadata.mqh>

//+------------------------------------------------------------------+
//+ Direction of a trade; values match OP_BUY/OP_SELL (MT4) and      |
//+  POSITION_TYPE_BUY/POSITION_TYPE_SELL (MT5).                     |
//+------------------------------------------------------------------+
enum TradeDirection {
   TRADE_DIRECTION_BUY  = 0,
   TRADE_DIRECTION_SELL = 1
};

//+------------------------------------------------------------------+
//+ A market position, before it is opened, while it is open and     |
//+  after it is closed.                                             |
//+                                                                  |
//+ Trade is an interface: BasicTrade holds the data, TradeDecorator |
//+  changes the behaviour of a trade by wrapping it.                |
//+                                                                  |
//+ Only what every trade has belongs here. Data of a module         |
//+  (breakeven level, group, recovery step, ...) goes in            |
//+  getProperties() or in the module's own decorator.               |
//+                                                                  |
//+ Setters change the trade object only: sending a change to the    |
//+  broker is the job of the TradeManager.                          |
//+------------------------------------------------------------------+
class Trade : public Component {

public:
   Trade() {};
   ~Trade() {};

   // identity
   virtual long           getTicket() = 0;
   virtual void           setTicket(long ticket) = 0;
   virtual string         getSymbol() = 0;
   virtual TradeDirection getDirection() = 0;
   virtual long           getMagicNumber() = 0;
   virtual void           setMagicNumber(long magic) = 0;
   virtual string         getComment() = 0;
   virtual void           setComment(string comment) = 0;

   // size and levels
   virtual double getVolume() = 0;
   virtual void   setVolume(double volume) = 0;
   virtual double getStopLoss() = 0;
   virtual void   setStopLoss(double price) = 0;
   virtual double getTakeProfit() = 0;
   virtual void   setTakeProfit(double price) = 0;

   // opening
   virtual double   getOpenPrice() = 0;
   virtual void     setOpenPrice(double price) = 0;
   virtual datetime getOpenTime() = 0;
   virtual void     setOpenTime(datetime time) = 0;

   // result: profit includes swap and commission
   virtual double   getProfit() = 0;
   virtual void     setProfit(double profit) = 0;
   virtual double   getClosePrice() = 0;
   virtual void     setClosePrice(double price) = 0;
   virtual datetime getCloseTime() = 0;
   virtual void     setCloseTime(datetime time) = 0;

   // free typed data of modules, e.g. getProperties().getValue("group")
   virtual Metadata* getProperties() = 0;

   //+---------------------------------------------------------------+
   //| True once the broker opened it and until it is closed         |
   //+---------------------------------------------------------------+
   bool isOpen() {
      return getTicket() > 0 && getCloseTime() == 0;
   }

   bool isBuy() {
      return getDirection() == TRADE_DIRECTION_BUY;
   }
};

//+------------------------------------------------------------------+
//+ The plain data of a trade.                                       |
//+------------------------------------------------------------------+
class BasicTrade : public Trade {

protected:
   long           ticket;
   string         symbol;
   TradeDirection direction;
   long           magicNumber;
   string         comment;
   double         volume;
   double         stopLoss;
   double         takeProfit;
   double         openPrice;
   datetime       openTime;
   double         profit;
   double         closePrice;
   datetime       closeTime;
   Metadata*      properties;

public:
   BasicTrade(string _symbol, TradeDirection _direction, double _volume) : Trade() {
      symbol = _symbol;
      direction = _direction;
      volume = _volume;
      ticket = 0;
      magicNumber = 0;
      comment = "";
      stopLoss = 0;
      takeProfit = 0;
      openPrice = 0;
      openTime = 0;
      profit = 0;
      closePrice = 0;
      closeTime = 0;
      properties = new Metadata();
   };

   ~BasicTrade() {
      delete properties;
   };

   virtual string getName() {
      return StringFormat("trade #%I64d %s %s", ticket, symbol, direction == TRADE_DIRECTION_BUY ? "buy" : "sell");
   }

   virtual long           getTicket()                 { return ticket; }
   virtual void           setTicket(long _ticket)     { ticket = _ticket; }
   virtual string         getSymbol()                 { return symbol; }
   virtual TradeDirection getDirection()              { return direction; }
   virtual long           getMagicNumber()            { return magicNumber; }
   virtual void           setMagicNumber(long _magic) { magicNumber = _magic; }
   virtual string         getComment()                { return comment; }
   virtual void           setComment(string _comment) { comment = _comment; }

   virtual double getVolume()                    { return volume; }
   virtual void   setVolume(double _volume)      { volume = _volume; }
   virtual double getStopLoss()                  { return stopLoss; }
   virtual void   setStopLoss(double _price)     { stopLoss = _price; }
   virtual double getTakeProfit()                { return takeProfit; }
   virtual void   setTakeProfit(double _price)   { takeProfit = _price; }

   virtual double   getOpenPrice()               { return openPrice; }
   virtual void     setOpenPrice(double _price)  { openPrice = _price; }
   virtual datetime getOpenTime()                { return openTime; }
   virtual void     setOpenTime(datetime _time)  { openTime = _time; }

   virtual double   getProfit()                  { return profit; }
   virtual void     setProfit(double _profit)    { profit = _profit; }
   virtual double   getClosePrice()              { return closePrice; }
   virtual void     setClosePrice(double _price) { closePrice = _price; }
   virtual datetime getCloseTime()               { return closeTime; }
   virtual void     setCloseTime(datetime _time) { closeTime = _time; }

   virtual Metadata* getProperties()             { return properties; }
};
