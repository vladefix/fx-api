//+------------------------------------------------------------------+
//|                                      trade-decorator-factory.mqh |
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

#include <vladefix/fx-api/trade-api/trade-decorator.mqh>
#include <vladefix/fx-api/core-api/ordered-map.mqh>
#include <vladefix/fx-api/core-api/priority-key.mqh>

#define FX_TRADE_DECORATOR_DEFAULT_PRIORITY 100

//+------------------------------------------------------------------+
//+ Wraps the trades it applies to with one kind of decorator.       |
//+                                                                  |
//+ Priority: lower wraps first, so it sits closer to the data;      |
//+  higher wraps last, so it sees every call first and can stop it  |
//+  (e.g. hedging, which must ignore any stop set by others).       |
//+ applies(): which trades get the decorator; it is checked when    |
//+  the trade is opened or restored, after its properties are set.  |
//+------------------------------------------------------------------+
class TradeDecoratorFactory : public Component {

protected:
   string name;
   int priority;

public:
   TradeDecoratorFactory(string _name, int _priority = FX_TRADE_DECORATOR_DEFAULT_PRIORITY) {
      name = _name;
      priority = _priority;
   };
   ~TradeDecoratorFactory() {};

   virtual string getName() {
      return name;
   }

   int getPriority() {
      return priority;
   }

   //+---------------------------------------------------------------+
   //| True if this trade must be decorated (default: every trade)   |
   //+---------------------------------------------------------------+
   virtual bool applies(Trade* trade) {
      return true;
   }

   //+---------------------------------------------------------------+
   //| Returns a new decorator wrapping the trade                    |
   //+---------------------------------------------------------------+
   virtual TradeDecorator* decorate(Trade* trade) = 0;
};

//+------------------------------------------------------------------+
//+ The decorator factories of a program, kept in priority order.    |
//+  Keys are "<priority>-<name>": equal priorities apply in name     |
//+  order. Owns the factories.                                      |
//+------------------------------------------------------------------+
class TradeDecoratorChain {

private:
   OrderedMap<TradeDecoratorFactory>* factories;

   TradeDecoratorFactory* at(int index) {
      return factories.get(factories.getByIndex(index));
   }

public:
   TradeDecoratorChain() {
      factories = new OrderedMap<TradeDecoratorFactory>();
   };

   ~TradeDecoratorChain() {
      delete factories;
   };

   //+---------------------------------------------------------------+
   //| Adds a factory; one with the same name is rejected and deleted|
   //+---------------------------------------------------------------+
   bool add(TradeDecoratorFactory* factory) {
      if(factory == NULL || CheckPointer(factory) == POINTER_INVALID)
         return false;
      if(contains(factory.getName())) {
         PrintFormat("%s: trade decorator '%s' already registered", __FUNCTION__, factory.getName());
         delete factory;
         return false;
      }
      factories.put(PriorityKey(factory.getPriority(), factory.getName()), factory);
      return true;
   }

   bool contains(string name) {
      int n = factories.size();
      for(int i = 0; i < n; i++) {
         if(at(i).getName() == name)
            return true;
      }
      return false;
   }

   //+---------------------------------------------------------------+
   //| Wraps the trade with every factory that applies to it and     |
   //|  returns the outermost decorator (or the trade itself).       |
   //+---------------------------------------------------------------+
   Trade* apply(Trade* trade) {
      Trade* subject = trade;
      int n = factories.size();
      for(int i = 0; i < n; i++) {
         TradeDecoratorFactory* factory = at(i);
         if(factory.applies(subject))
            subject = factory.decorate(subject);
      }
      return subject;
   }

   int size() {
      return factories.size();
   }
};
