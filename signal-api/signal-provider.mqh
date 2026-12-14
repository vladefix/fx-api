//+------------------------------------------------------------------+
//|                                              signal-provider.mqh |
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
#include <vladefix/fx-api/settings-api/settings-service.mqh>

//+------------------------------------------------------------------+
//+ What a signal says about the market right now.                   |
//+------------------------------------------------------------------+
enum SignalVote {
   SIGNAL_VOTE_SHORT = -1,
   SIGNAL_VOTE_NONE  = 0,
   SIGNAL_VOTE_LONG  = 1
};

string SignalVoteToString(SignalVote vote) {
   switch(vote) {
      case SIGNAL_VOTE_LONG:  return "long";
      case SIGNAL_VOTE_SHORT: return "short";
   }
   return "none";
}

//+------------------------------------------------------------------+
//+ Timeframe from its name ("M1".."MN1", "current"); unknown names  |
//+  give PERIOD_CURRENT.                                            |
//+------------------------------------------------------------------+
ENUM_TIMEFRAMES ParseTimeframe(string name) {
   string n = name;
   StringToUpper(n);
   if(n == "M1")  return PERIOD_M1;
   if(n == "M5")  return PERIOD_M5;
   if(n == "M15") return PERIOD_M15;
   if(n == "M30") return PERIOD_M30;
   if(n == "H1")  return PERIOD_H1;
   if(n == "H4")  return PERIOD_H4;
   if(n == "D1")  return PERIOD_D1;
   if(n == "W1")  return PERIOD_W1;
   if(n == "MN1") return PERIOD_MN1;
   return PERIOD_CURRENT;
}

//+------------------------------------------------------------------+
//+ One source of votes: an indicator, a price pattern, or a module  |
//+  contributing to the signal (e.g. swing lines).                  |
//+                                                                  |
//+ A provider reports the STATE it sees (e.g. "price above the MA");|
//+  turning a state into a vote that counts only when it changes is |
//+  the job of SignalInput.                                         |
//+                                                                  |
//+ Settings of an input live under "signal.inputs.<id>.":           |
//+   signal.inputs.<id>.timeframe   "M15", "H4", ... (default chart)|
//+   signal.inputs.<id>.<param>     parameters of the provider type |
//+                                                                  |
//+ Lifecycle: bind(settings) -> initialize() -> vote() ... ->       |
//+  destroy(). Every provider must work the same on MT4 and MT5.    |
//+------------------------------------------------------------------+
class SignalProvider : public Component {

protected:
   string id;
   string type;
   SettingsService* settings;
   string symbol;
   ENUM_TIMEFRAMES timeframe;

   //+---------------------------------------------------------------+
   //| Settings key of this input: "signal.inputs.<id>.<suffix>"     |
   //+---------------------------------------------------------------+
   string key(string suffix) {
      return "signal.inputs." + id + "." + suffix;
   }

public:
   SignalProvider(string _type, string _id) {
      type = _type;
      id = _id;
      settings = NULL;
      symbol = _Symbol;
      timeframe = PERIOD_CURRENT;
   };
   ~SignalProvider() {};

   //+---------------------------------------------------------------+
   //| Instance id from the config, e.g. "in-fast"                   |
   //+---------------------------------------------------------------+
   string getId() {
      return id;
   }

   //+---------------------------------------------------------------+
   //| Catalog type, e.g. "supertrend"                               |
   //+---------------------------------------------------------------+
   string getType() {
      return type;
   }

   virtual string getName() {
      return type + ":" + id;
   }

   string getSymbol() {
      return symbol;
   }

   ENUM_TIMEFRAMES getTimeframe() {
      return timeframe;
   }

   //+---------------------------------------------------------------+
   //| Gives the settings and reads the common ones                  |
   //+---------------------------------------------------------------+
   void bind(SettingsService* _settings) {
      settings = _settings;
      timeframe = ParseTimeframe(settings.getValue(key("timeframe"), "current"));
   }

   //+---------------------------------------------------------------+
   //| Reads its parameters, creates indicator handles, ...          |
   //| Returns false if it cannot work (e.g. invalid parameters).    |
   //+---------------------------------------------------------------+
   virtual bool initialize() {
      return true;
   }

   //+---------------------------------------------------------------+
   //| False while the provider has no data to judge (indicator still|
   //|  calculating, not enough bars): its input then neither votes  |
   //|  nor learns a state, so "no data" is never taken for NONE.    |
   //+---------------------------------------------------------------+
   virtual bool isReady() {
      return true;
   }

   //+---------------------------------------------------------------+
   //| The state seen now, on the last closed bar of its timeframe   |
   //|  unless the provider says otherwise                           |
   //+---------------------------------------------------------------+
   virtual SignalVote vote() = 0;

   //+---------------------------------------------------------------+
   //| Releases indicator handles, chart objects, ...                |
   //+---------------------------------------------------------------+
   virtual void destroy() {}
};
